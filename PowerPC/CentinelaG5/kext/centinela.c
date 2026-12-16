/*
 * Centinela G5 0.1, fase 1: SOLO OBSERVA.
 *
 * Filtro de sockets global (KPI sflt, Tiger y Leopard) para TCP y UDP en IPv4 e IPv6. Anota qué proceso abre cada
 * conexión saliente y a qué destino, en un anillo de memoria fija que el lector recoge por un control del kernel.
 * NUNCA BLOQUEA: todas las funciones del filtro devuelven 0 y no tocan los datos.
 *
 * Reglas de seguridad de este código (va dentro del kernel):
 *  - Nada de memoria dinámica en el camino de las conexiones: el anillo es estático.
 *  - Un solo cerrojo, que solo protege copiar unos bytes; nunca se duerme con él cogido.
 *  - No se llama a otros sockets desde las funciones del filtro (el lector pregunta; la kext no envía).
 *  - Si algo falla al cargar, la kext queda inactiva pero cargada, para descargarla con seguridad.
 *  - La descarga se niega (y se puede repetir) mientras el lector esté conectado o queden sockets enganchados.
 */
#include <mach/mach_types.h>
#include <sys/types.h>
#include <sys/systm.h>
#include <sys/time.h>
#include <sys/errno.h>
#include <sys/socket.h>
#include <sys/kpi_socket.h>
#include <sys/kpi_socketfilter.h>
#include <sys/kern_control.h>
#include <sys/proc.h>
#include <netinet/in.h>
#include <kern/locks.h>
#include <libkern/OSAtomic.h>
#include "../comun/centinela.h"

#define CEN_LOG "CentinelaG5: "

/* Identificadores de filtro: únicos en el sistema ('CnG1'..'CnG4') */
enum { F_TCP4, F_UDP4, F_TCP6, F_UDP6, F_N };
static const sflt_handle cen_handle[F_N] = { 0x436E4731, 0x436E4732, 0x436E4733, 0x436E4734 };

static struct {
    int registrado;               /* sflt_register fue bien */
    int pedida_baja;              /* ya se llamó a sflt_unregister */
    volatile int baja_hecha;      /* el kernel llamó a sf_unregistered */
} cen_filtro[F_N];

static lck_grp_t *cen_grupo;
static lck_mtx_t *cen_cerrojo;
static kern_ctl_ref cen_ctl;
static volatile SInt32 cen_sockets;

/* Anillo: lo protege cen_cerrojo */
static struct cen_conexion cen_anillo[CEN_ANILLO];
static uint32_t cen_escribe, cen_lee, cen_cuantas;   /* índices y ocupación */
static uint32_t cen_seq, cen_perdidas;

/* ---------- anotar ---------- */

static int destino(const struct sockaddr *to, struct cen_conexion *c)
{
    if (to == NULL) return 0;
    if (to->sa_family == AF_INET && to->sa_len >= sizeof(struct sockaddr_in)) {
        const struct sockaddr_in *s = (const struct sockaddr_in *)to;
        c->familia = AF_INET;
        c->puerto = ntohs(s->sin_port);
        bcopy(&s->sin_addr, c->dir, 4);
        return 1;
    }
    if (to->sa_family == AF_INET6 && to->sa_len >= sizeof(struct sockaddr_in6)) {
        const struct sockaddr_in6 *s = (const struct sockaddr_in6 *)to;
        c->familia = AF_INET6;
        c->puerto = ntohs(s->sin6_port);
        bcopy(&s->sin6_addr, c->dir, 16);
        return 1;
    }
    return 0;
}

/* repetida: en UDP sin connect() cada envío pasa por aquí; se anota una vez por minuto y destino */
static int repetida(const struct cen_conexion *c)
{
    /* Mira las 32 últimas escritas, aunque el lector ya las haya recogido (siguen en el anillo). */
    uint32_t i, k = cen_seq < 32 ? cen_seq : 32;
    uint32_t pos = cen_escribe;
    for (i = 0; i < k; i++) {
        const struct cen_conexion *a;
        pos = (pos + CEN_ANILLO - 1) % CEN_ANILLO;
        a = &cen_anillo[pos];
        if (a->pid == c->pid && a->proto == c->proto && a->familia == c->familia && a->puerto == c->puerto &&
            bcmp(a->dir, c->dir, 16) == 0 && c->segundos - a->segundos < 60)
            return 1;
    }
    return 0;
}

static void anotar(const struct sockaddr *to, uint8_t proto, int quitar_repetidas)
{
    struct cen_conexion c;
    struct timeval ahora;

    bzero(&c, sizeof(c));
    if (!destino(to, &c)) return;
    c.proto = proto;
    c.pid = proc_selfpid();
    proc_selfname(c.nombre, sizeof(c.nombre));
    c.nombre[sizeof(c.nombre) - 1] = 0;
    microtime(&ahora);
    c.segundos = (uint32_t)ahora.tv_sec;

    lck_mtx_lock(cen_cerrojo);
    if (!(quitar_repetidas && repetida(&c))) {
        c.seq = ++cen_seq;
        cen_anillo[cen_escribe] = c;
        cen_escribe = (cen_escribe + 1) % CEN_ANILLO;
        if (cen_cuantas == CEN_ANILLO) {              /* lleno: se pierde la más antigua */
            cen_lee = (cen_lee + 1) % CEN_ANILLO;
            cen_perdidas++;
        } else {
            cen_cuantas++;
        }
    }
    lck_mtx_unlock(cen_cerrojo);
}

/* ---------- funciones del filtro (todas dejan pasar) ---------- */

static void cen_unregistered(sflt_handle h)
{
    int i;
    for (i = 0; i < F_N; i++)
        if (cen_handle[i] == h) cen_filtro[i].baja_hecha = 1;
}

static errno_t cen_attach(void **cookie, socket_t so)
{
    (void)so;
    *cookie = NULL;
    OSIncrementAtomic(&cen_sockets);
    return 0;
}

static void cen_detach(void *cookie, socket_t so)
{
    (void)cookie; (void)so;
    OSDecrementAtomic(&cen_sockets);
}

static errno_t cen_connect_tcp(void *cookie, socket_t so, const struct sockaddr *to)
{
    (void)cookie; (void)so;
    anotar(to, IPPROTO_TCP, 0);
    return 0;
}

static errno_t cen_connect_udp(void *cookie, socket_t so, const struct sockaddr *to)
{
    (void)cookie; (void)so;
    anotar(to, IPPROTO_UDP, 1);
    return 0;
}

static errno_t cen_data_out_udp(void *cookie, socket_t so, const struct sockaddr *to,
                                mbuf_t *data, mbuf_t *control, sflt_data_flag_t flags)
{
    (void)cookie; (void)so; (void)data; (void)control; (void)flags;
    if (to != NULL) anotar(to, IPPROTO_UDP, 1);      /* sendto() sin connect(); con connect() ya se anotó */
    return 0;
}

/* ---------- control del kernel: el lector pregunta ---------- */

static errno_t cen_ctl_connect(kern_ctl_ref r, struct sockaddr_ctl *sac, void **unitinfo)
{
    (void)r; (void)sac;
    *unitinfo = NULL;
    return 0;
}

static errno_t cen_ctl_disconnect(kern_ctl_ref r, u_int32_t unit, void *unitinfo)
{
    (void)r; (void)unit; (void)unitinfo;
    return 0;
}

static errno_t cen_ctl_getopt(kern_ctl_ref r, u_int32_t unit, void *unitinfo, int opt, void *data, size_t *len)
{
    (void)r; (void)unit; (void)unitinfo;
    if (opt == CEN_OPT_ESTADO) {
        struct cen_estado e;
        if (data == NULL) { *len = sizeof(e); return 0; }
        if (*len < sizeof(e)) return EINVAL;
        e.version = 0x00000100;
        lck_mtx_lock(cen_cerrojo);
        e.anotadas = cen_seq;
        e.perdidas = cen_perdidas;
        lck_mtx_unlock(cen_cerrojo);
        e.sockets = (uint32_t)cen_sockets;
        bcopy(&e, data, sizeof(e));
        *len = sizeof(e);
        return 0;
    }
    if (opt == CEN_OPT_LEER) {
        size_t cabe, n = 0;
        if (data == NULL) { *len = sizeof(struct cen_conexion) * CEN_ANILLO; return 0; }
        cabe = *len / sizeof(struct cen_conexion);
        lck_mtx_lock(cen_cerrojo);
        while (n < cabe && cen_cuantas > 0) {
            bcopy(&cen_anillo[cen_lee], (struct cen_conexion *)data + n, sizeof(struct cen_conexion));
            cen_lee = (cen_lee + 1) % CEN_ANILLO;
            cen_cuantas--;
            n++;
        }
        lck_mtx_unlock(cen_cerrojo);
        *len = n * sizeof(struct cen_conexion);
        return 0;
    }
    return ENOTSUP;
}

/* ---------- carga y descarga ---------- */

static void dar_de_baja_filtros(void)
{
    int i;
    for (i = 0; i < F_N; i++) {
        if (cen_filtro[i].registrado && !cen_filtro[i].pedida_baja) {
            cen_filtro[i].pedida_baja = 1;
            sflt_unregister(cen_handle[i]);
        }
    }
}

static int registrar(int i, int dominio, int tipo, int proto)
{
    struct sflt_filter f;
    errno_t e;

    bzero(&f, sizeof(f));
    f.sf_handle = cen_handle[i];
    f.sf_flags = SFLT_GLOBAL;
    f.sf_name = (char *)"CentinelaG5";
    f.sf_unregistered = cen_unregistered;
    f.sf_attach = cen_attach;
    f.sf_detach = cen_detach;
    if (proto == IPPROTO_TCP) {
        f.sf_connect_out = cen_connect_tcp;
    } else {
        f.sf_connect_out = cen_connect_udp;
        f.sf_data_out = cen_data_out_udp;
    }
    e = sflt_register(&f, dominio, tipo, proto);
    if (e != 0) {
        printf(CEN_LOG "no se pudo registrar el filtro %d (error %d)\n", i, e);
        return 0;
    }
    cen_filtro[i].registrado = 1;
    return 1;
}

kern_return_t CentinelaG5_start(kmod_info_t *ki, void *d);
kern_return_t CentinelaG5_stop(kmod_info_t *ki, void *d);

kern_return_t CentinelaG5_start(kmod_info_t *ki, void *d)
{
    struct kern_ctl_reg reg;
    errno_t e;
    (void)ki; (void)d;

    cen_grupo = lck_grp_alloc_init("net.softmac.centinelag5", LCK_GRP_ATTR_NULL);
    if (cen_grupo == NULL) return KERN_RESOURCE_SHORTAGE;
    cen_cerrojo = lck_mtx_alloc_init(cen_grupo, LCK_ATTR_NULL);
    if (cen_cerrojo == NULL) {
        lck_grp_free(cen_grupo);
        return KERN_RESOURCE_SHORTAGE;
    }

    /* El control va primero: si falla, aún no hay filtros y se puede abortar la carga sin riesgo. */
    bzero(&reg, sizeof(reg));
    strncpy(reg.ctl_name, CEN_CTL_NOMBRE, sizeof(reg.ctl_name));
    reg.ctl_flags = CTL_FLAG_PRIVILEGED;          /* solo root puede leer las conexiones */
    reg.ctl_connect = cen_ctl_connect;
    reg.ctl_disconnect = cen_ctl_disconnect;
    reg.ctl_getopt = cen_ctl_getopt;
    e = ctl_register(&reg, &cen_ctl);
    if (e != 0) {
        printf(CEN_LOG "no se pudo registrar el control (error %d); no se carga\n", e);
        cen_ctl = NULL;
        lck_mtx_free(cen_cerrojo, cen_grupo);
        lck_grp_free(cen_grupo);
        return KERN_FAILURE;
    }

    /* A partir de aquí no se aborta la carga: si un filtro falla, se dan de baja todos y la kext queda
       inactiva, para que la descarga espere a que el kernel confirme cada baja. */
    if (!(registrar(F_TCP4, PF_INET, SOCK_STREAM, IPPROTO_TCP) &&
          registrar(F_UDP4, PF_INET, SOCK_DGRAM, IPPROTO_UDP) &&
          registrar(F_TCP6, PF_INET6, SOCK_STREAM, IPPROTO_TCP) &&
          registrar(F_UDP6, PF_INET6, SOCK_DGRAM, IPPROTO_UDP))) {
        dar_de_baja_filtros();
        printf(CEN_LOG CEN_VERSION " cargada pero INACTIVA (fallo al registrar filtros); se puede descargar\n");
        return KERN_SUCCESS;
    }
    printf(CEN_LOG CEN_VERSION " cargada: fase 1, solo observa (no bloquea nada)\n");
    return KERN_SUCCESS;
}

kern_return_t CentinelaG5_stop(kmod_info_t *ki, void *d)
{
    int i;
    (void)ki; (void)d;

    if (cen_ctl != NULL) {
        if (ctl_deregister(cen_ctl) != 0) {
            printf(CEN_LOG "no se descarga: el lector sigue conectado (ciérralo y repite)\n");
            return KERN_FAILURE;
        }
        cen_ctl = NULL;
    }
    dar_de_baja_filtros();
    for (i = 0; i < F_N; i++) {
        if (cen_filtro[i].registrado && !cen_filtro[i].baja_hecha) {
            printf(CEN_LOG "no se descarga todavía: el filtro %d sigue enganchado (repite en unos segundos)\n", i);
            return KERN_FAILURE;
        }
    }
    lck_mtx_free(cen_cerrojo, cen_grupo);
    lck_grp_free(cen_grupo);
    printf(CEN_LOG "descargada\n");
    return KERN_SUCCESS;
}
