/*
 * Centinela G5: lector de la fase 1. Se conecta al control de la kext (hace falta root) y escribe una línea por
 * conexión saliente: hora, programa (ruta completa si sigue vivo), pid, protocolo y destino.
 *   sudo centinela-lector                 → a la pantalla
 *   sudo centinela-lector -o fichero      → añade al fichero (legible por todos: 0644)
 *   sudo centinela-lector -e              → solo el estado de la kext
 * Ctrl-C o kill lo cierran; la kext no se puede descargar mientras está conectado.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <signal.h>
#include <time.h>
#include <errno.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <sys/ioctl.h>
#include <sys/sys_domain.h>
#include <sys/kern_control.h>
#include <sys/stat.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <libproc.h>
#include "../comun/centinela.h"

static volatile sig_atomic_t seguir = 1;
static void parar(int s) { (void)s; seguir = 0; }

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
        if (errno == EPERM || errno == EACCES) fprintf(stderr, "Hace falta root: sudo %s\n", "centinela-lector");
        else perror("connect");
        close(s);
        return -1;
    }
    return s;
}

static int estado(int s, struct cen_estado *e)
{
    socklen_t n = sizeof(*e);
    return getsockopt(s, SYSPROTO_CONTROL, CEN_OPT_ESTADO, e, &n) == 0 && n == sizeof(*e);
}

static void escribir(FILE *f, const struct cen_conexion *c)
{
    char hora[16], dir[INET6_ADDRSTRLEN], ruta[PROC_PIDPATHINFO_MAXSIZE];
    time_t t = (time_t)c->segundos;
    struct tm tm;
    char nombre[sizeof(c->nombre) + 1];

    localtime_r(&t, &tm);
    strftime(hora, sizeof(hora), "%H:%M:%S", &tm);
    if (!inet_ntop(c->familia, c->dir, dir, sizeof(dir))) strcpy(dir, "?");
    memcpy(nombre, c->nombre, sizeof(c->nombre));
    nombre[sizeof(c->nombre)] = 0;
    if (proc_pidpath(c->pid, ruta, sizeof(ruta)) <= 0) snprintf(ruta, sizeof(ruta), "%s (ya cerrado)", nombre);
    fprintf(f, "%s  %-4s %s%s%s:%u  pid %d  %s\n", hora, c->proto == IPPROTO_TCP ? "TCP" : "UDP",
            c->familia == AF_INET6 ? "[" : "", dir, c->familia == AF_INET6 ? "]" : "",
            (unsigned)c->puerto, (int)c->pid, ruta);
}

int main(int argc, char **argv)
{
    const char *salida = NULL;
    int solo_estado = 0, o, s;
    FILE *f = stdout;
    struct cen_estado e;
    uint32_t perdidas_vistas;
    static struct cen_conexion buf[64];

    while ((o = getopt(argc, argv, "o:eh")) != -1) {
        if (o == 'o') salida = optarg;
        else if (o == 'e') solo_estado = 1;
        else { fprintf(stderr, "Uso: sudo %s [-o fichero] [-e]\n", argv[0]); return 2; }
    }
    if ((s = conectar()) < 0) return 1;
    if (!estado(s, &e)) { fprintf(stderr, "La kext no contesta al estado.\n"); return 1; }
    if (solo_estado) {
        printf("Centinela G5 %u.%u: %u conexiones anotadas, %u perdidas, %u sockets vigilados\n",
               (e.version >> 8) & 0xff, e.version & 0xff, e.anotadas, e.perdidas, e.sockets);
        return 0;
    }
    if (salida) {
        umask(022);
        if (!(f = fopen(salida, "a"))) { perror(salida); return 1; }
    }
    signal(SIGINT, parar);
    signal(SIGTERM, parar);
    signal(SIGHUP, parar);
    fprintf(f, "# Centinela G5 lector %s: empieza (kext: %u anotadas, %u sockets vigilados)\n",
            CEN_VERSION, e.anotadas, e.sockets);
    fflush(f);
    perdidas_vistas = e.perdidas;

    while (seguir) {
        socklen_t n = sizeof(buf);
        size_t i, k;
        if (getsockopt(s, SYSPROTO_CONTROL, CEN_OPT_LEER, buf, &n) != 0) {
            if (errno == EINTR) continue;
            fprintf(f, "# la kext ya no contesta (%s); termino\n", strerror(errno));
            break;
        }
        k = n / sizeof(buf[0]);
        for (i = 0; i < k; i++) escribir(f, &buf[i]);
        if (estado(s, &e) && e.perdidas != perdidas_vistas) {
            fprintf(f, "# se perdieron %u conexiones (el anillo se llenó)\n", e.perdidas - perdidas_vistas);
            perdidas_vistas = e.perdidas;
        }
        if (k) fflush(f);
        if (k < sizeof(buf) / sizeof(buf[0])) usleep(500000);
    }
    fprintf(f, "# lector cerrado\n");
    fclose(f);
    close(s);
    return 0;
}
