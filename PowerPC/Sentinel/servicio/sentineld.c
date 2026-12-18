/*
 * Sentinel: servicio (root). Contesta a la kext permitir o denegar según un fichero de reglas, y escribe una
 * línea por conexión saliente con su veredicto. Si ninguna regla encaja y la app de la barra de menús (Sentinel.app,
 * en la sesión de quien está delante) está conectada, se lo pregunta a la persona; si no contesta en 55 s, o no hay
 * app, se permite una vez.
 *
 *   sudo sentineld -r reglas.txt [-a ajustes.txt] [-k Sentinel.kext] [-o registro.txt]
 *                                                     aplica las reglas (-k: carga antes la kext si no lo está;
 *                                                     -a: ajustes que se cambian desde la app; el registro se rota a 1 MB)
 *   sudo sentineld [-o registro.txt]                  solo observa (la kext lo permite todo, como en la fase 1)
 *   sudo sentineld -e                                 estado de la kext
 *   sentineld -p reglas.txt                           comprueba el fichero de reglas y sale (no hace falta root)
 *   sudo kill -HUP <pid>                               vuelve a leer las reglas (si tienen errores, sigue con las de antes)
 * Con -r abre además el socket SOCK_APP para la app de la barra de menús (ver más abajo).
 * Si el servicio se cierra o se cuelga, la kext lo permite todo.
 *
 * Reglas, una por línea («#» comenta):
 *   acción  [destino]  ruta
 *   acción:  permitir | denegar
 *   destino: *  |  1.2.3.4[/bits]  |  [2001:db8::1][/bits], cada uno con «:puerto» opcional (*:443 = cualquiera, puerto 443)
 *   ruta:    ruta completa del ejecutable, con espacios y sin comillas; «*» al final = todo lo que empiece así
 * Gana la primera regla que encaja. Si ninguna encaja: se pregunta (con la app) o se permite (sin ella), sin caché.
 * Desde la app se pueden añadir, cambiar, borrar y reordenar reglas: el servicio reescribe el fichero conservando los
 * comentarios, y cambia los ajustes (qué hacer si nadie contesta a un aviso).
 */
#include <stdio.h>
#include <stdarg.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <signal.h>
#include <time.h>
#include <errno.h>
#include <sys/types.h>
#include <sys/time.h>
#include <sys/socket.h>
#include <sys/select.h>
#include <sys/ioctl.h>
#include <sys/sys_domain.h>
#include <sys/kern_control.h>
#include <sys/stat.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <sys/un.h>
#include <sys/wait.h>
#include <fcntl.h>
#include <libproc.h>
#include "../comun/sentinel.h"

/* ---------- reglas ---------- */

struct regla {
    int deniega;              /* 1 denegar, 0 permitir */
    int con_destino;          /* 0: cualquier destino */
    int familia;              /* AF_INET, AF_INET6 o 0 (cualquiera) */
    uint8_t red[16];
    int bits;
    unsigned puerto;          /* 0 = cualquiera */
    int prefijo;              /* la ruta acababa en «*» */
    char ruta[PROC_PIDPATHINFO_MAXSIZE];
    int linea;
};

static struct regla *reglas;
static int nreglas;

static int leer_numero(const char *s, long min, long max, long *v)
{
    char *fin;
    if (*s == 0) return 0;
    *v = strtol(s, &fin, 10);
    return *fin == 0 && *v >= min && *v <= max;
}

/* «*», «*:443», «1.2.3.4», «1.2.3.0/24:443», «[2001:db8::]/32:443» */
static int leer_destino(char *t, struct regla *r)
{
    char *resto;
    long v;

    r->con_destino = 1;
    if (t[0] == '*') {
        r->familia = 0;
        resto = t + 1;
    } else if (t[0] == '[') {
        char *c = strchr(t, ']');
        if (!c) return 0;
        *c = 0;
        if (inet_pton(AF_INET6, t + 1, r->red) != 1) return 0;
        r->familia = AF_INET6;
        r->bits = 128;
        resto = c + 1;
        if (*resto == '/') {
            char *fin;
            v = strtol(resto + 1, &fin, 10);
            if (fin == resto + 1 || v < 0 || v > 128) return 0;
            r->bits = (int)v;
            resto = fin;
        }
    } else {
        char *dp = strchr(t, ':'), *barra;
        if (dp) *dp = 0;
        r->familia = AF_INET;
        r->bits = 32;
        if ((barra = strchr(t, '/')) != NULL) {
            *barra = 0;
            if (!leer_numero(barra + 1, 0, 32, &v)) return 0;
            r->bits = (int)v;
        }
        if (inet_pton(AF_INET, t, r->red) != 1) return 0;
        if (!dp) return 1;
        if (!leer_numero(dp + 1, 1, 65535, &v)) return 0;
        r->puerto = (unsigned)v;
        return 1;
    }
    if (*resto == 0) return 1;
    if (*resto != ':' || !leer_numero(resto + 1, 1, 65535, &v)) return 0;
    r->puerto = (unsigned)v;
    return 1;
}

/* Una línea del fichero. 1 = regla (en *r), 0 = vacía o comentario, -1 = error (en *error). Modifica la línea. */
static int leer_regla(char *p, struct regla *r, const char **error)
{
    char *accion, *t;
    size_t l = strlen(p);

    while (l && (p[l - 1] == '\n' || p[l - 1] == '\r' || p[l - 1] == ' ' || p[l - 1] == '\t')) p[--l] = 0;
    while (*p == ' ' || *p == '\t') p++;
    if (*p == 0 || *p == '#') return 0;
    memset(r, 0, sizeof(*r));
    accion = p;
    while (*p && *p != ' ' && *p != '\t') p++;
    if (*p) *p++ = 0;
    while (*p == ' ' || *p == '\t') p++;
    if (strcmp(accion, "permitir") == 0) r->deniega = 0;
    else if (strcmp(accion, "denegar") == 0) r->deniega = 1;
    else { *error = "acción desconocida (permitir o denegar)"; return -1; }
    if (*p && *p != '/') {
        t = p;
        while (*p && *p != ' ' && *p != '\t') p++;
        if (*p) *p++ = 0;
        while (*p == ' ' || *p == '\t') p++;
        if (!leer_destino(t, r)) { *error = "destino no válido"; return -1; }
    }
    if (*p != '/') { *error = "falta la ruta completa del programa"; return -1; }
    l = strlen(p);
    if (l >= sizeof(r->ruta)) { *error = "ruta demasiado larga"; return -1; }
    if (p[l - 1] == '*') { r->prefijo = 1; p[--l] = 0; }
    memcpy(r->ruta, p, l + 1);
    return 1;
}

/* Devuelve el número de reglas, o -1 si el fichero falta o tiene errores (entonces no cambia las reglas en uso). */
static int cargar_reglas(const char *fichero, FILE *errores_a)
{
    FILE *f = fopen(fichero, "r");
    char linea[2048];
    int n = 0, cap = 0, cuantas = 0, errores = 0, k;
    struct regla *nuevas = NULL, r;
    const char *error = "";

    if (!f) { fprintf(errores_a, "# %s: %s\n", fichero, strerror(errno)); return -1; }
    while (fgets(linea, sizeof(linea), f)) {
        n++;
        if ((k = leer_regla(linea, &r, &error)) == 0) continue;
        if (k < 0) { fprintf(errores_a, "# %s:%d: %s\n", fichero, n, error); errores++; continue; }
        r.linea = n;
        if (cuantas == cap) {
            struct regla *m = realloc(nuevas, sizeof(*nuevas) * (size_t)(cap = cap ? cap * 2 : 32));
            if (!m) { fprintf(errores_a, "# sin memoria\n"); errores++; break; }
            nuevas = m;
        }
        nuevas[cuantas++] = r;
    }
    fclose(f);
    if (errores) { free(nuevas); return -1; }
    free(reglas);
    reglas = nuevas;
    nreglas = cuantas;
    return cuantas;
}

static int casa_red(const struct regla *r, const struct cen_conexion *c)
{
    int bytes, resto;
    if (r->familia == 0) return 1;
    if (r->familia != c->familia) return 0;
    bytes = r->bits / 8;
    resto = r->bits % 8;
    if (memcmp(r->red, c->dir, (size_t)bytes) != 0) return 0;
    if (resto) {
        uint8_t m = (uint8_t)(0xff << (8 - resto));
        if ((r->red[bytes] & m) != (c->dir[bytes] & m)) return 0;
    }
    return 1;
}

static int casa_ruta(const struct regla *r, const char *ruta)
{
    return r->prefijo ? strncmp(ruta, r->ruta, strlen(r->ruta)) == 0 : strcmp(ruta, r->ruta) == 0;
}

/* Veredicto para una conexión. *para_todo = 1 si vale para cualquier destino de ese proceso (ninguna regla con
   destino afecta a su ruta), y entonces la kext lo guarda y no vuelve a preguntar. */
static uint8_t decidir(const struct cen_conexion *c, const char *ruta, uint8_t *para_todo, int *casada)
{
    int i;
    *para_todo = 1;
    *casada = 1;
    if (ruta == NULL) { *para_todo = 0; return CEN_PERMITE; }   /* proceso ya cerrado: se permite */
    for (i = 0; i < nreglas; i++) {
        const struct regla *r = &reglas[i];
        if (!casa_ruta(r, ruta)) continue;
        if (r->con_destino) {
            *para_todo = 0;
            if (!casa_red(r, c) || (r->puerto && r->puerto != c->puerto)) continue;
        }
        return r->deniega ? CEN_DENIEGA : CEN_PERMITE;
    }
    *casada = 0;          /* ninguna regla: se pregunta a la app si está; si no, se permite (sin guardar en caché) */
    *para_todo = 0;
    return CEN_PERMITE;
}

/* ¿Hay alguna regla con destino para esta ruta? Entonces una respuesta no puede valer para todo el proceso. */
static int hay_reglas_con_destino(const char *ruta)
{
    int i;
    for (i = 0; i < nreglas; i++) if (reglas[i].con_destino && casa_ruta(&reglas[i], ruta)) return 1;
    return 0;
}

/* ---------- kext ---------- */

static volatile sig_atomic_t seguir = 1, recargar = 0;
static void parar(int s) { (void)s; seguir = 0; }
static void releer(int s) { (void)s; recargar = 1; }

static int conectar(void)
{
    struct ctl_info info;
    struct sockaddr_ctl sc;
    int s = socket(PF_SYSTEM, SOCK_DGRAM, SYSPROTO_CONTROL);
    if (s < 0) { perror("socket"); return -1; }
    memset(&info, 0, sizeof(info));
    strncpy(info.ctl_name, CEN_CTL_NOMBRE, sizeof(info.ctl_name));
    if (ioctl(s, CTLIOCGINFO, &info) < 0) {
        fprintf(stderr, "La kext no está cargada (no encuentro el control %s).\n", CEN_CTL_NOMBRE);
        close(s);
        return -1;
    }
    memset(&sc, 0, sizeof(sc));
    sc.sc_len = sizeof(sc);
    sc.sc_family = AF_SYSTEM;
    sc.ss_sysaddr = AF_SYS_CONTROL;
    sc.sc_id = info.ctl_id;
    sc.sc_unit = 0;
    if (connect(s, (struct sockaddr *)&sc, sizeof(sc)) < 0) {
        if (errno == EPERM || errno == EACCES) fprintf(stderr, "Hace falta root: sudo sentineld\n");
        else perror("connect");
        close(s);
        return -1;
    }
    return s;
}

/* ¿Está cargada la kext? */
static int hay_kext(void)
{
    struct ctl_info info;
    int s = socket(PF_SYSTEM, SOCK_DGRAM, SYSPROTO_CONTROL), ok;
    if (s < 0) return 0;
    memset(&info, 0, sizeof(info));
    strncpy(info.ctl_name, CEN_CTL_NOMBRE, sizeof(info.ctl_name));
    ok = ioctl(s, CTLIOCGINFO, &info) == 0;
    close(s);
    return ok;
}

static void cargar_kext(const char *kext)
{
    int st;
    pid_t p = fork();
    if (p == 0) { execl("/sbin/kextload", "kextload", kext, (char *)NULL); _exit(127); }
    if (p > 0) waitpid(p, &st, 0);
}

static int estado(int s, struct cen_estado *e)
{
    socklen_t n = sizeof(*e);
    memset(e, 0, sizeof(*e));
    return getsockopt(s, SYSPROTO_CONTROL, CEN_OPT_ESTADO, e, &n) == 0 && n >= 16;
}

/* Rutas recientes (pid → ruta): el registro se escribe después de contestar, y para entonces el programa puede haber
 * acabado (curl, nc, dig). Se recuerdan las últimas 64 para que el registro siga diciendo qué programa era. */
#define RECIENTES 64
static struct { int32_t pid; char ruta[PROC_PIDPATHINFO_MAXSIZE]; } recientes[RECIENTES];
static unsigned prox_reciente;

static const char *ruta_de(int32_t pid, char *buf, size_t n)
{
    unsigned i;
    if (proc_pidpath(pid, buf, (uint32_t)n) > 0) {
        for (i = 0; i < RECIENTES; i++) if (recientes[i].pid == pid) break;
        if (i == RECIENTES) i = prox_reciente++ % RECIENTES;
        recientes[i].pid = pid;
        strlcpy(recientes[i].ruta, buf, sizeof(recientes[i].ruta));
        return buf;
    }
    for (i = 0; i < RECIENTES; i++)
        if (recientes[i].pid == pid && recientes[i].pid != 0) { strlcpy(buf, recientes[i].ruta, n); return buf; }
    return NULL;
}

static void escribir(FILE *f, const struct cen_conexion *c)
{
    static const char *motivos[] = { " (sin servicio)", "", " (caché)", " (sin respuesta: permitida)", " (propia)", " (cola llena: permitida)" };
    char hora[16], dir[INET6_ADDRSTRLEN], ruta[PROC_PIDPATHINFO_MAXSIZE], nombre[sizeof(c->nombre) + 1];
    time_t t = (time_t)c->segundos;
    struct tm tm;

    localtime_r(&t, &tm);
    strftime(hora, sizeof(hora), "%H:%M:%S", &tm);
    if (!inet_ntop(c->familia, c->dir, dir, sizeof(dir))) strcpy(dir, "?");
    memcpy(nombre, c->nombre, sizeof(c->nombre));
    nombre[sizeof(c->nombre)] = 0;
    if (!ruta_de(c->pid, ruta, sizeof(ruta))) snprintf(ruta, sizeof(ruta), "%s (ya cerrado)", nombre);
    fprintf(f, "%s  %s  %-3s %s%s%s:%u  pid %d  %s%s\n", hora,
            c->veredicto == CEN_DENIEGA ? "DENIEGA" : "permite", c->proto == IPPROTO_TCP ? "TCP" : "UDP",
            c->familia == AF_INET6 ? "[" : "", dir, c->familia == AF_INET6 ? "]" : "",
            (unsigned)c->puerto, (int)c->pid, ruta, c->motivo < 6 ? motivos[c->motivo] : "");
}

static void responder(int s, uint32_t id, uint8_t veredicto, uint8_t para_todo)
{
    struct cen_respuesta r;
    memset(&r, 0, sizeof(r));
    r.id = id;
    r.veredicto = veredicto;
    r.para_todo = para_todo;
    setsockopt(s, SYSPROTO_CONTROL, CEN_OPT_RESPUESTA, &r, sizeof(r));   /* si llega tarde, la kext ya permitió */
}

/* ---------- la app de la barra de menús ----------
 * Socket local SOCK_APP, una línea de texto por mensaje (UTF-8; la ruta va siempre al final de la línea).
 *   servicio → app (campos separados por tabuladores):  HOLA <versión> <registro> <reglas>      PREGUNTA <id> <pid> <TCP|UDP> <dirección> <puerto> <ruta>
 *                    CADUCADA <id>      DENEGADA <ruta>      PAUSA <segundos que quedan; 0 = hasta reactivar>    ACTIVO
 *                    AJUSTES <configurado si|no> <sin respuesta: permitir|denegar>
 *                    REGLAS_INICIO, REGLA <texto> (una por regla, en orden), REGLAS_FIN      ERROR <texto para la persona>
 *   app → servicio:  RESPUESTA <id> permitir|denegar no|todo|destino      PAUSA <segundos; 0 = hasta reactivar>    REANUDAR
 *                    REGLAS      AJUSTE <clave> <valor>      con tabuladores, i = número de regla desde 0:
 *                    BORRAR i <texto>   CAMBIAR i <texto> <nuevo>   ANADIR i <nuevo> (i fuera de rango = al final)
 *                    MOVER i <texto> arriba|abajo        (<texto> es la regla tal como la ve la app: si no coincide, no se toca;
 *                    tras sus cambios, la app pide REGLAS para ver cómo han quedado)
 * Solo se acepta a root o al dueño de la consola (quien está delante), y una app a la vez (la última que llega). */
#define SOCK_APP        "/var/run/sentinel.sock"
#define ESPERA_APP_MS   60000   /* lo que la kext espera con la app conectada */
#define CADUCA_SEG      55      /* antes de que se acabe la espera de la kext, el servicio permite una vez */
#define GRUPOS          16      /* programas con el aviso abierto a la vez */
#define POR_GRUPO       24      /* conexiones de un programa esperando la misma respuesta */

static int escucha = -1, app = -1;
static char app_buf[8192];
static size_t app_len;
static const char *fichero_reglas, *fichero_ajustes, *salida;
static FILE *registro;
static int deniega_sin_respuesta, configurado;   /* ajustes: qué hacer si nadie contesta; ¿ya pasó la bienvenida? */
static int en_pausa;
static time_t fin_pausa;             /* 0 = hasta reactivar */
static uint32_t ultimo_grupo;

static struct grupo {
    int usado;
    uint32_t id;
    time_t desde;
    struct cen_conexion c;            /* la primera conexión, la que se enseña */
    char ruta[PROC_PIDPATHINFO_MAXSIZE];
    uint32_t pregunta[POR_GRUPO];      /* ids de la kext */
    int n;
} grupos[GRUPOS];

static void a_la_app(const char *fmt, ...) __attribute__((format(printf, 1, 2)));
static void cerrar_app(int s, const char *por_que);

static void a_la_app(const char *fmt, ...)
{
    char l[PROC_PIDPATHINFO_MAXSIZE + 256];
    va_list ap;
    int n;
    if (app < 0) return;
    va_start(ap, fmt);
    n = vsnprintf(l, sizeof(l) - 1, fmt, ap);
    va_end(ap);
    if (n < 0 || n >= (int)sizeof(l) - 1) return;
    l[n++] = '\n';
    if (send(app, l, (size_t)n, MSG_DONTWAIT) != n) cerrar_app(-1, "no recibe");  /* colgada: se suelta */
}

static void soltar_grupo(int s, struct grupo *g, uint8_t veredicto, uint8_t para_todo)
{
    int i;
    for (i = 0; i < g->n; i++) if (s >= 0) responder(s, g->pregunta[i], veredicto, para_todo);
    g->usado = 0;
}

static void soltar_todos(int s)
{
    int i;
    for (i = 0; i < GRUPOS; i++) if (grupos[i].usado) soltar_grupo(s, &grupos[i], CEN_PERMITE, 0);
}

static int kext_s = -1;   /* el socket de control, para poder contestar desde cerrar_app */

static void cerrar_app(int s, const char *por_que)
{
    uint32_t ms = CEN_ESPERA_MS;
    if (app < 0) return;
    close(app);
    app = -1;
    app_len = 0;
    if (s < 0) s = kext_s;
    soltar_todos(s);                                   /* lo pendiente se permite una vez */
    setsockopt(s, SYSPROTO_CONTROL, CEN_OPT_ESPERA, &ms, sizeof(ms));
    if (registro) { fprintf(registro, "# app de la barra de menús desconectada (%s)\n", por_que); fflush(registro); }
}

/* Una ruta con caracteres de control (un salto de línea, por ejemplo) podría colar líneas falsas en el protocolo o
   en el fichero de reglas: a la app va con «?» en su lugar, y nunca se guarda como regla. */
static int ruta_limpia(const char *r)
{
    for (; *r; r++) if ((unsigned char)*r < 0x20 || *r == 0x7f) return 0;
    return 1;
}

static void sin_control(const char *r, char *buf, size_t n)
{
    size_t i;
    for (i = 0; r[i] && i + 1 < n; i++) buf[i] = ((unsigned char)r[i] < 0x20 || r[i] == 0x7f) ? '?' : r[i];
    buf[i] = 0;
}

static void destino_texto(const struct cen_conexion *c, char *buf, size_t n)
{
    if (!inet_ntop(c->familia, c->dir, buf, (socklen_t)n)) strlcpy(buf, "?", n);
}

/* La encola para preguntar a la persona. 0 si no se puede (y entonces se contesta como siempre). */
static int encolar(const struct cen_pregunta *p, const char *ruta)
{
    int i, libre = -1;
    char dir[INET6_ADDRSTRLEN];
    if (app < 0 || en_pausa) return 0;
    for (i = 0; i < GRUPOS; i++) {
        if (grupos[i].usado && strcmp(grupos[i].ruta, ruta) == 0) {
            if (grupos[i].n == POR_GRUPO) return 0;
            grupos[i].pregunta[grupos[i].n++] = p->id;
            return 1;
        }
        if (!grupos[i].usado && libre < 0) libre = i;
    }
    if (libre < 0) return 0;
    grupos[libre].usado = 1;
    grupos[libre].id = ++ultimo_grupo;
    grupos[libre].desde = time(NULL);
    grupos[libre].c = p->c;
    strlcpy(grupos[libre].ruta, ruta, sizeof(grupos[libre].ruta));
    grupos[libre].pregunta[0] = p->id;
    grupos[libre].n = 1;
    destino_texto(&p->c, dir, sizeof(dir));
    {
        char limpia[PROC_PIDPATHINFO_MAXSIZE];
        sin_control(ruta, limpia, sizeof(limpia));
        a_la_app("PREGUNTA\t%u\t%d\t%s\t%s\t%u\t%s", grupos[libre].id, (int)p->c.pid, p->c.proto == IPPROTO_TCP ? "TCP" : "UDP",
                 dir, (unsigned)p->c.puerto, limpia);
    }
    if (app < 0) return 1;   /* la app se cayó al enviarla: cerrar_app ya lo soltó todo */
    return 1;
}

static void contestar(int s, const struct cen_pregunta *p)
{
    char ruta[PROC_PIDPATHINFO_MAXSIZE];
    const char *r = ruta_de(p->c.pid, ruta, sizeof(ruta));
    uint8_t v, para_todo;
    int casada;
    if (en_pausa) { responder(s, p->id, CEN_PERMITE, 0); return; }
    v = decidir(&p->c, r, &para_todo, &casada);
    if (!casada && r && encolar(p, r)) return;
    responder(s, p->id, v, para_todo);
}

/* Añade al fichero la regla que pidió la persona y lo vuelve a leer. */
static void guardar_regla(int s, const struct grupo *g, int deniega, int con_destino)
{
    FILE *f;
    char dir[INET6_ADDRSTRLEN], dest[INET6_ADDRSTRLEN + 16] = "";
    int ult;
    if (!fichero_reglas || !ruta_limpia(g->ruta) || !(f = fopen(fichero_reglas, "a+"))) return;
    if (fseek(f, -1, SEEK_END) == 0 && (ult = fgetc(f)) != EOF && ult != '\n') fputc('\n', f);
    if (con_destino) {
        destino_texto(&g->c, dir, sizeof(dir));
        snprintf(dest, sizeof(dest), g->c.familia == AF_INET6 ? "[%s]:%u " : "%s:%u ", dir, (unsigned)g->c.puerto);
    }
    fprintf(f, "%s %s%s\n", deniega ? "denegar" : "permitir", dest, g->ruta);
    fclose(f);
    if (cargar_reglas(fichero_reglas, registro ? registro : stderr) >= 0)
        setsockopt(s, SYSPROTO_CONTROL, CEN_OPT_OLVIDAR, NULL, 0);
    if (registro) fprintf(registro, "# regla nueva desde el aviso: %s %s%s\n", deniega ? "denegar" : "permitir", dest, g->ruta);
}

/* ---------- cambios desde la app: reglas y ajustes ---------- */

static int ruta_limpia(const char *r);

/* Escribe un fichero entero de forma atómica (uno nuevo al lado y rename), con los permisos de siempre (root, 0644). */
static int escribir_atomico(const char *fichero, char **ls, int n)
{
    char tmp[1100];
    FILE *f;
    int i, ok = 1;
    if (snprintf(tmp, sizeof(tmp), "%s.nuevo", fichero) >= (int)sizeof(tmp)) return 0;
    if (!(f = fopen(tmp, "w"))) return 0;
    for (i = 0; i < n; i++) if (fprintf(f, "%s\n", ls[i]) < 0) ok = 0;
    if (fflush(f) != 0 || fsync(fileno(f)) != 0) ok = 0;
    fchmod(fileno(f), 0644);
    if (fclose(f) != 0) ok = 0;
    return ok && rename(tmp, fichero) == 0;
}

/* El fichero de reglas como líneas sin el salto final. Devuelve cuántas, o -1. */
static int leer_lineas(const char *fichero, char ***ls)
{
    FILE *f = fopen(fichero, "r");
    char l[2048];
    int n = 0, cap = 0;
    *ls = NULL;
    if (!f) return -1;
    while (fgets(l, sizeof(l), f)) {
        size_t k = strlen(l);
        while (k && (l[k - 1] == '\n' || l[k - 1] == '\r')) l[--k] = 0;
        if (n == cap) {
            char **m = realloc(*ls, sizeof(char *) * (size_t)(cap = cap ? cap * 2 : 64));
            if (!m) break;
            *ls = m;
        }
        (*ls)[n++] = strdup(l);
    }
    fclose(f);
    return n;
}

static void liberar_lineas(char **ls, int n)
{
    int i;
    for (i = 0; i < n; i++) free(ls[i]);
    free(ls);
}

/* El texto de una línea sin espacios al principio ni al final: así se enseña y así se compara */
static void recortar(const char *l, char *buf, size_t n)
{
    size_t k;
    while (*l == ' ' || *l == '\t') l++;
    strlcpy(buf, l, n);
    k = strlen(buf);
    while (k && (buf[k - 1] == ' ' || buf[k - 1] == '\t' || buf[k - 1] == '\r')) buf[--k] = 0;
}

static int es_regla(const char *l)
{
    char b[2048];
    struct regla r;
    const char *e;
    strlcpy(b, l, sizeof(b));
    return leer_regla(b, &r, &e) == 1;
}

/* Línea del fichero que corresponde a la regla número i (contando desde 0), o -1 */
static int linea_de(char **ls, int n, int i)
{
    int k;
    for (k = 0; k < n; k++) if (es_regla(ls[k]) && i-- == 0) return k;
    return -1;
}

static void enviar_reglas(void)
{
    char **ls, b[2048], limpia[2048];
    int n = fichero_reglas ? leer_lineas(fichero_reglas, &ls) : -1, k;
    if (n < 0) { a_la_app("ERROR\tNo puedo leer el fichero de reglas."); return; }
    a_la_app("REGLAS_INICIO");
    for (k = 0; k < n && app >= 0; k++) {
        if (!es_regla(ls[k])) continue;
        recortar(ls[k], b, sizeof(b));
        sin_control(b, limpia, sizeof(limpia));
        a_la_app("REGLA\t%s", limpia);
    }
    a_la_app("REGLAS_FIN");
    liberar_lineas(ls, n);
}

/* Comprueba el texto de una regla que llega de la app. NULL si vale, o el motivo. */
static const char *regla_valida(const char *texto)
{
    char b[2048];
    struct regla r;
    const char *e = "";
    int k;
    if (!ruta_limpia(texto)) return "la regla tiene caracteres de control";
    if (strlen(texto) >= sizeof(b)) return "la regla es demasiado larga";
    strlcpy(b, texto, sizeof(b));
    k = leer_regla(b, &r, &e);
    return k == 1 ? NULL : k == 0 ? "la regla está vacía" : e;
}

/* BORRAR i viejo | CAMBIAR i viejo nuevo | ANADIR i nuevo | MOVER i viejo arriba|abajo   (campos con tabuladores) */
static void cambiar_reglas(int s, char *op)
{
    char *campo[5], **ls, actual[2048], *p = op;
    const char *error = NULL;
    int nc = 0, n, i, k = -1, k2;

    while (nc < 5 && p) { campo[nc++] = p; if ((p = strchr(p, '\t')) != NULL) *p++ = 0; }
    if (!fichero_reglas || (n = leer_lineas(fichero_reglas, &ls)) < 0) { a_la_app("ERROR\tNo puedo leer el fichero de reglas."); return; }
    i = nc > 1 ? atoi(campo[1]) : -1;
    if (strcmp(campo[0], "ANADIR") != 0) {
        if (nc < 3 || (k = linea_de(ls, n, i)) < 0) error = "esa regla ya no está";
        else {
            recortar(ls[k], actual, sizeof(actual));
            if (strcmp(actual, campo[2]) != 0) error = "las reglas han cambiado mientras tanto";
        }
    }
    if (!error && strcmp(campo[0], "BORRAR") == 0) {
        if (registro) fprintf(registro, "# regla borrada desde la app: %s\n", ls[k]);
        free(ls[k]);
        memmove(ls + k, ls + k + 1, sizeof(char *) * (size_t)(n - k - 1));
        n--;
    } else if (!error && strcmp(campo[0], "CAMBIAR") == 0) {
        if (nc < 4) error = "falta la regla nueva";
        else if ((error = regla_valida(campo[3])) == NULL) {
            if (registro) fprintf(registro, "# regla cambiada desde la app: %s → %s\n", ls[k], campo[3]);
            free(ls[k]);
            ls[k] = strdup(campo[3]);
        }
    } else if (!error && strcmp(campo[0], "ANADIR") == 0) {
        char **m;
        if (nc < 3) error = "falta la regla nueva";
        else if ((error = regla_valida(campo[2])) == NULL) {
            if ((k = linea_de(ls, n, i)) < 0) k = n;                  /* después de la última */
            if ((m = realloc(ls, sizeof(char *) * (size_t)(n + 1))) == NULL) error = "sin memoria";
            else {
                ls = m;
                memmove(ls + k + 1, ls + k, sizeof(char *) * (size_t)(n - k));
                ls[k] = strdup(campo[2]);
                n++;
                if (registro) fprintf(registro, "# regla añadida desde la app: %s\n", campo[2]);
            }
        }
    } else if (!error && strcmp(campo[0], "MOVER") == 0) {
        int arriba = nc > 3 && strcmp(campo[3], "arriba") == 0;
        if ((k2 = linea_de(ls, n, arriba ? i - 1 : i + 1)) < 0 || i - (arriba ? 1 : 0) < 0) error = "ya está en el extremo";
        else { char *t = ls[k]; ls[k] = ls[k2]; ls[k2] = t; }
    } else if (!error) {
        error = "orden desconocida";
    }
    if (!error && !escribir_atomico(fichero_reglas, ls, n)) error = "no puedo escribir el fichero de reglas";
    liberar_lineas(ls, n);
    if (error) a_la_app("ERROR\tNo se ha cambiado: %s.", error);
    else if (cargar_reglas(fichero_reglas, registro ? registro : stderr) >= 0) setsockopt(s, SYSPROTO_CONTROL, CEN_OPT_OLVIDAR, NULL, 0);
    if (registro) fflush(registro);
    /* La lista no se manda sola: la app la pide (REGLAS) al acabar sus cambios, que pueden ser muchos seguidos */
}

static void leer_ajustes(void)
{
    FILE *f;
    char l[256], clave[64], valor[64];
    deniega_sin_respuesta = 0;
    configurado = 0;
    if (!fichero_ajustes || !(f = fopen(fichero_ajustes, "r"))) return;
    while (fgets(l, sizeof(l), f)) {
        if (sscanf(l, "%63s %63s", clave, valor) != 2 || clave[0] == '#') continue;
        if (strcmp(clave, "sin_respuesta") == 0) deniega_sin_respuesta = strcmp(valor, "denegar") == 0;
        else if (strcmp(clave, "configurado") == 0) configurado = strcmp(valor, "si") == 0;
    }
    fclose(f);
}

static void enviar_ajustes(void)
{
    a_la_app("AJUSTES\t%s\t%s", configurado ? "si" : "no", deniega_sin_respuesta ? "denegar" : "permitir");
}

/* AJUSTE clave valor */
static void cambiar_ajuste(char *op)
{
    char *clave = strchr(op, '\t'), *valor;
    char l1[64], l2[64], *ls[3];
    if (!clave || !(valor = strchr(++clave, '\t'))) return;
    *valor++ = 0;
    if (strcmp(clave, "sin_respuesta") == 0 && (strcmp(valor, "permitir") == 0 || strcmp(valor, "denegar") == 0))
        deniega_sin_respuesta = valor[0] == 'd';
    else if (strcmp(clave, "configurado") == 0 && strcmp(valor, "si") == 0)
        configurado = 1;
    else { a_la_app("ERROR\tAjuste desconocido."); return; }
    snprintf(l1, sizeof(l1), "sin_respuesta %s", deniega_sin_respuesta ? "denegar" : "permitir");
    snprintf(l2, sizeof(l2), "configurado %s", configurado ? "si" : "no");
    ls[0] = "# Sentinel: ajustes (los cambia Sentinel.app)";
    ls[1] = l1;
    ls[2] = l2;
    if (!fichero_ajustes || !escribir_atomico(fichero_ajustes, ls, 3)) a_la_app("ERROR\tNo puedo guardar los ajustes.");
    if (registro) { fprintf(registro, "# ajuste desde la app: %s %s\n", clave, valor); fflush(registro); }
    enviar_ajustes();
}

static void pausar(int s, long seg)
{
    en_pausa = 1;
    fin_pausa = seg > 0 ? time(NULL) + seg : 0;
    soltar_todos(s);
    setsockopt(s, SYSPROTO_CONTROL, CEN_OPT_OLVIDAR, NULL, 0);   /* fuera denegaciones guardadas en la kext */
    a_la_app("PAUSA\t%ld", seg > 0 ? seg : 0L);
    if (registro) fprintf(registro, "# en pausa %s: se permite todo\n", seg > 0 ? "un rato" : "hasta reactivar");
}

static void reanudar(int s)
{
    en_pausa = 0;
    setsockopt(s, SYSPROTO_CONTROL, CEN_OPT_OLVIDAR, NULL, 0);
    a_la_app("ACTIVO");
    if (registro) fprintf(registro, "# se reanuda: se aplican las reglas\n");
}

static void linea_de_la_app(int s, char *l)
{
    unsigned id;
    char accion[16], recordar[16];
    long seg;
    int i;
    if (sscanf(l, "RESPUESTA %u %15s %15s", &id, accion, recordar) == 3) {
        int deniega = strcmp(accion, "denegar") == 0;
        for (i = 0; i < GRUPOS; i++) {
            struct grupo *g = &grupos[i];
            if (!g->usado || g->id != id) continue;
            if (strcmp(recordar, "todo") == 0) guardar_regla(s, g, deniega, 0);
            else if (strcmp(recordar, "destino") == 0) guardar_regla(s, g, deniega, 1);
            soltar_grupo(s, g, deniega ? CEN_DENIEGA : CEN_PERMITE,
                         strcmp(recordar, "todo") == 0 && !hay_reglas_con_destino(g->ruta));
            break;
        }
    } else if (sscanf(l, "PAUSA %ld", &seg) == 1) {
        pausar(s, seg);
    } else if (strcmp(l, "REANUDAR") == 0) {
        if (en_pausa) reanudar(s);
    } else if (strcmp(l, "REGLAS") == 0) {
        enviar_reglas();
    } else if (strncmp(l, "AJUSTE\t", 7) == 0) {
        cambiar_ajuste(l);
    } else if (!strncmp(l, "BORRAR\t", 7) || !strncmp(l, "CAMBIAR\t", 8) || !strncmp(l, "ANADIR\t", 7) || !strncmp(l, "MOVER\t", 6)) {
        cambiar_reglas(s, l);
    }
}

static uid_t dueno_consola(void)
{
    struct stat st;
    return stat("/dev/console", &st) == 0 ? st.st_uid : 0;
}

static void aceptar_app(int s)
{
    int c = accept(escucha, NULL, NULL);
    uid_t uid;
    gid_t gid;
    uint32_t ms = ESPERA_APP_MS;
    if (c < 0) return;
    if (getpeereid(c, &uid, &gid) != 0 || (uid != 0 && uid != dueno_consola())) { close(c); return; }
    if (app >= 0) cerrar_app(s, "llega otra");
    app = c;
    app_len = 0;
    {
        int b = 256 * 1024;     /* la lista de reglas va de golpe: que quepa sin bloquear */
        setsockopt(c, SOL_SOCKET, SO_SNDBUF, &b, sizeof(b));
    }
    setsockopt(s, SYSPROTO_CONTROL, CEN_OPT_ESPERA, &ms, sizeof(ms));
    a_la_app("HOLA\t%s\t%s\t%s", CEN_VERSION, salida ? salida : "-", fichero_reglas ? fichero_reglas : "-");
    enviar_ajustes();
    if (en_pausa) a_la_app("PAUSA\t%ld", fin_pausa ? (long)(fin_pausa - time(NULL)) : 0L);
    if (registro) { fprintf(registro, "# app de la barra de menús conectada (uid %d)\n", (int)uid); fflush(registro); }
}

static void leer_app(int s)
{
    ssize_t n = recv(app, app_buf + app_len, sizeof(app_buf) - 1 - app_len, 0);
    char *ini, *fin;
    if (n <= 0) { cerrar_app(s, "se ha cerrado"); return; }
    app_len += (size_t)n;
    app_buf[app_len] = 0;
    ini = app_buf;
    while ((fin = strchr(ini, '\n')) != NULL) {
        *fin = 0;
        linea_de_la_app(s, ini);
        if (app < 0) return;
        ini = fin + 1;
    }
    app_len -= (size_t)(ini - app_buf);
    memmove(app_buf, ini, app_len);
    if (app_len == sizeof(app_buf) - 1) cerrar_app(s, "línea demasiado larga");
}

static int abrir_escucha(void)
{
    struct sockaddr_un a;
    struct stat st;
    int e = socket(AF_UNIX, SOCK_STREAM, 0);
    if (e < 0) return -1;
    memset(&a, 0, sizeof(a));
    a.sun_family = AF_UNIX;
    strlcpy(a.sun_path, SOCK_APP, sizeof(a.sun_path));
    /* Un socket que dejó un servicio anterior (solo si es un socket de root) se sustituye */
    if (lstat(SOCK_APP, &st) == 0 && S_ISSOCK(st.st_mode) && st.st_uid == 0) unlink(SOCK_APP);
    if (bind(e, (struct sockaddr *)&a, (socklen_t)SUN_LEN(&a)) != 0 || chmod(SOCK_APP, 0666) != 0 || listen(e, 4) != 0) {
        close(e);
        return -1;
    }
    fcntl(e, F_SETFL, O_NONBLOCK);
    return e;
}

/* Lo que caduca: avisos sin respuesta y el final de una pausa */
static void caducar(int s)
{
    time_t ahora = time(NULL);
    int i;
    for (i = 0; i < GRUPOS; i++) {
        if (grupos[i].usado && ahora - grupos[i].desde >= CADUCA_SEG) {
            a_la_app("CADUCADA\t%u", grupos[i].id);
            if (registro) fprintf(registro, "# aviso sin respuesta en %d s: se %s esta vez a %s\n", CADUCA_SEG,
                                  deniega_sin_respuesta ? "deniega" : "permite", grupos[i].ruta);
            soltar_grupo(s, &grupos[i], deniega_sin_respuesta ? CEN_DENIEGA : CEN_PERMITE, 0);
        }
    }
    if (en_pausa && fin_pausa && ahora >= fin_pausa) reanudar(s);
}

int main(int argc, char **argv)
{
    const char *probar = NULL, *kext = NULL;
    int solo_estado = 0, o, s, n, maxfd;
    FILE *f = stdout;
    struct cen_estado e;
    uint32_t perdidas_vistas;
    static struct cen_conexion buf[64];

    while ((o = getopt(argc, argv, "o:r:a:k:p:eh")) != -1) {
        if (o == 'o') salida = optarg;
        else if (o == 'a') fichero_ajustes = optarg;
        else if (o == 'k') kext = optarg;
        else if (o == 'r') fichero_reglas = optarg;
        else if (o == 'p') probar = optarg;
        else if (o == 'e') solo_estado = 1;
        else { fprintf(stderr, "Uso: sudo %s [-r reglas] [-a ajustes] [-k kext] [-o registro] | -e | -p reglas\n", argv[0]); return 2; }
    }
    if (probar) {
        int i;
        if ((n = cargar_reglas(probar, stderr)) < 0) return 1;
        printf("%s: %d reglas válidas\n", probar, n);
        for (i = 0; i < nreglas; i++) {
            char red[INET6_ADDRSTRLEN] = "*";
            if (reglas[i].familia) inet_ntop(reglas[i].familia, reglas[i].red, red, sizeof(red));
            printf("  línea %d: %s %s", reglas[i].linea, reglas[i].deniega ? "denegar " : "permitir", reglas[i].ruta);
            if (reglas[i].prefijo) printf("*");
            if (reglas[i].con_destino) {
                printf("  → %s", red);
                if (reglas[i].familia) printf("/%d", reglas[i].bits);
                if (reglas[i].puerto) printf(" puerto %u", reglas[i].puerto);
            }
            printf("\n");
        }
        return 0;
    }
    if (fichero_reglas && cargar_reglas(fichero_reglas, stderr) < 0) return 1;
    leer_ajustes();
    if (kext && !hay_kext()) cargar_kext(kext);
    if ((s = conectar()) < 0) return 1;
    if (!estado(s, &e)) { fprintf(stderr, "La kext no contesta al estado.\n"); return 1; }
    if (solo_estado) {
        printf("Sentinel kext %u.%u: %u conexiones anotadas, %u denegadas, %u sin respuesta, %u perdidas, "
               "%u sockets vigilados, servicio %s, espera %u ms\n", (e.version >> 8) & 0xff, e.version & 0xff, e.anotadas,
               e.denegadas, e.sin_respuesta, e.perdidas, e.sockets, e.servicio ? "conectado" : "no conectado", e.espera_ms);
        return 0;
    }
    if (fichero_reglas && e.version < CEN_VERSION_NUM) {
        fprintf(stderr, "La kext cargada es anterior a la %s y no sabe aplicar reglas.\n", CEN_VERSION);
        return 1;
    }
    if (fichero_reglas && setsockopt(s, SYSPROTO_CONTROL, CEN_OPT_SERVICIO, NULL, 0) != 0) {
        fprintf(stderr, errno == EBUSY ? "Ya hay otro sentineld aplicando reglas.\n" : "La kext no acepta el servicio: %s\n",
                strerror(errno));
        return 1;
    }
    if (salida) {
        umask(022);
        if (!(f = fopen(salida, "a"))) { perror(salida); return 1; }
    }
    registro = f;
    kext_s = s;
    if (fichero_reglas && (escucha = abrir_escucha()) < 0)
        fprintf(f, "# no puedo abrir %s (%s): sin avisos, se permite lo que no tenga regla\n", SOCK_APP, strerror(errno));
    signal(SIGINT, parar);
    signal(SIGTERM, parar);
    signal(SIGHUP, fichero_reglas ? releer : parar);
    signal(SIGPIPE, SIG_IGN);
    fprintf(f, "# Sentinel servicio %s (pid %d): empieza; %s\n", CEN_VERSION, (int)getpid(),
            fichero_reglas ? "aplica las reglas" : "solo observa");
    if (fichero_reglas) fprintf(f, "# %d reglas de %s; sin respuesta a un aviso: %s\n", nreglas, fichero_reglas,
                                deniega_sin_respuesta ? "se deniega" : "se permite");
    fflush(f);
    perdidas_vistas = e.perdidas;

    while (seguir) {
        fd_set lect;
        struct timeval tv = { 0, 500000 };
        size_t i, k = 0;

        if (recargar) {
            recargar = 0;
            if ((n = cargar_reglas(fichero_reglas, f)) >= 0) {
                setsockopt(s, SYSPROTO_CONTROL, CEN_OPT_OLVIDAR, NULL, 0);
                fprintf(f, "# reglas leídas de nuevo: %d\n", n);
            } else {
                fprintf(f, "# las reglas nuevas tienen errores: sigo con las de antes (%d)\n", nreglas);
            }
            fflush(f);
        }

        FD_ZERO(&lect);
        FD_SET(s, &lect);
        maxfd = s;
        if (escucha >= 0) { FD_SET(escucha, &lect); if (escucha > maxfd) maxfd = escucha; }
        if (app >= 0) { FD_SET(app, &lect); if (app > maxfd) maxfd = app; }
        n = select(maxfd + 1, &lect, NULL, NULL, &tv);
        if (n < 0 && errno != EINTR) { fprintf(f, "# select: %s; termino\n", strerror(errno)); break; }
        if (n > 0) {
            struct cen_pregunta p;
            ssize_t r;
            if (FD_ISSET(s, &lect)) {
                while ((r = recv(s, &p, sizeof(p), MSG_DONTWAIT)) == (ssize_t)sizeof(p)) contestar(s, &p);
                if (r == 0) { fprintf(f, "# la kext ha cerrado la conexión; termino\n"); break; }
            }
            if (escucha >= 0 && FD_ISSET(escucha, &lect)) aceptar_app(s);
            if (app >= 0 && FD_ISSET(app, &lect)) leer_app(s);
        }
        caducar(s);

        /* Registro: recoger todo lo anotado */
        do {
            socklen_t len = sizeof(buf);
            if (getsockopt(s, SYSPROTO_CONTROL, CEN_OPT_LEER, buf, &len) != 0) {
                if (errno == EINTR) break;
                fprintf(f, "# la kext ya no contesta (%s); termino\n", strerror(errno));
                seguir = 0;
                break;
            }
            k = len / sizeof(buf[0]);
            for (i = 0; i < k; i++) {
                escribir(f, &buf[i]);
                if (buf[i].veredicto == CEN_DENIEGA && app >= 0) {
                    char ruta[PROC_PIDPATHINFO_MAXSIZE], nombre[sizeof(buf[i].nombre) + 1];
                    memcpy(nombre, buf[i].nombre, sizeof(buf[i].nombre));
                    nombre[sizeof(buf[i].nombre)] = 0;
                    char limpia[PROC_PIDPATHINFO_MAXSIZE];
                    sin_control(ruta_de(buf[i].pid, ruta, sizeof(ruta)) ? ruta : nombre, limpia, sizeof(limpia));
                    a_la_app("DENEGADA\t%s", limpia);
                }
            }
        } while (k == sizeof(buf) / sizeof(buf[0]));
        if (estado(s, &e) && e.perdidas != perdidas_vistas) {
            fprintf(f, "# se perdieron %u anotaciones (el anillo se llenó)\n", e.perdidas - perdidas_vistas);
            perdidas_vistas = e.perdidas;
        }
        fflush(f);
        /* Rotación: a 1 MB, el registro pasa a «.1» (sustituye al anterior) y se empieza otro */
        if (salida && ftell(f) > 1024 * 1024) {
            char viejo[1100];
            FILE *nuevo;
            snprintf(viejo, sizeof(viejo), "%s.1", salida);
            if (rename(salida, viejo) == 0 && (nuevo = fopen(salida, "a")) != NULL) {
                fclose(f);
                f = registro = nuevo;
                fprintf(f, "# registro anterior en %s\n", viejo);
            }
        }
    }
    soltar_todos(s);
    if (app >= 0) close(app);
    if (escucha >= 0) close(escucha);     /* el fichero del socket se queda; el próximo servicio lo sustituye */
    fprintf(f, "# servicio cerrado: la kext vuelve a permitirlo todo\n");
    fclose(f);
    close(s);
    return 0;
}
