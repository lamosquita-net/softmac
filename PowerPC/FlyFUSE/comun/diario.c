/* FlyFUSE: diario de los ficheros que se están escribiendo en un disco externo.
 *
 * Está en el disco del Mac, uno por volumen: así se puede leer aunque el disco externo se quite de golpe. Un fichero
 * se apunta con su primera escritura y se tacha cuando se ha cerrado y además todos sus datos han llegado al disco
 * (no basta con cerrarlo: las escrituras salen con un par de segundos de retraso). Al expulsar bien, se vacía. Si al
 * montar hay algo sin tachar, esos ficheros se quedaron a medias, y sistema/cortados.c los marca y avisa.
 *
 * Formato: registros «+ruta\0» y «-ruta\0». El primero, «=nombre del volumen\0», dice que el disco está montado para escribir: si sigue
 * ahí al volver a montar, no se expulsó bien, y sistema/mount_ntfs-3g sabe que puede repararlo. */
#include "diario.h"
#include "flyio.h"
#include <errno.h>
#include <fcntl.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

#define CARPETA "/Library/Application Support/FlyFUSE/diario"
#define CORTADOS "/Library/Filesystems/fusefs.fs/Contents/Resources/cortados"

struct apunte { struct apunte *sig; time_t cerrado; /* 0: abierto */ char ruta[1]; };
static struct apunte *lista; /* el más reciente, primero */
static pthread_mutex_t cerrojo = PTHREAD_MUTEX_INITIALIZER;
static int fd = -1;
static time_t repasado;
static char volumen[256];

static void anota(char signo, const char *ruta)
{
    size_t n = strlen(ruta) + 2;
    char b[n];
    b[0] = signo;
    memcpy(b + 1, ruta, n - 1);
    if (write(fd, b, n) != (ssize_t) n) { /* sin sitio en el Mac: seguir sin diario, no estorbar */
        close(fd);
        fd = -1;
    }
}

static struct apunte **busca(const char *ruta)
{
    struct apunte **p;
    for (p = &lista; *p; p = &(*p)->sig)
        if (!strcmp((*p)->ruta, ruta)) break;
    return p;
}

static void apunta(const char *ruta, time_t cerrado)
{
    struct apunte *a = malloc(sizeof *a + strlen(ruta));
    if (!a) return;
    strcpy(a->ruta, ruta);
    a->cerrado = cerrado;
    a->sig = lista;
    lista = a;
    anota('+', ruta);
}

static void tacha(struct apunte **p)
{
    struct apunte *a = *p;
    *p = a->sig;
    if (fd != -1) anota('-', a->ruta);
    free(a);
}

/* Tacha los cerrados que ya están en el disco. El momento se pregunta con el cerrojo echado: todo lo que ahora
 * figure como cerrado se escribió antes de preguntar. */
static void repasa(void)
{
    struct apunte **p = &lista;
    time_t hasta;
    if (fd == -1 || !lista) return;
    hasta = flyio_saved_until();
    while (*p)
        if ((*p)->cerrado && (*p)->cerrado < hasta) tacha(p);
        else p = &(*p)->sig;
    if (!lista && fd != -1 && ftruncate(fd, 0) == 0) anota('=', volumen);
}

static void ocioso(void)
{
    pthread_mutex_lock(&cerrojo);
    repasa();
    pthread_mutex_unlock(&cerrojo);
}

/* Lo que el sistema escribe por su cuenta (._nombre, .DS_Store, el índice de Spotlight) no interesa a nadie. */
static int interesa(const char *ruta) { return fd != -1 && ruta && !strstr(ruta, "/."); }

void diario_escribe(const char *ruta)
{
    struct apunte **p;
    if (!interesa(ruta)) return;
    pthread_mutex_lock(&cerrojo);
    if (fd != -1) {
        p = busca(ruta);
        if (*p) (*p)->cerrado = 0;
        else apunta(ruta, 0);
        /* También aquí: en una copia larga el disco no descansa nunca, y lo que se terminó antes seguiría apuntado */
        if (time(NULL) != repasado) {
            repasado = time(NULL);
            repasa();
        }
    }
    pthread_mutex_unlock(&cerrojo);
}

void diario_cierra(const char *ruta)
{
    struct apunte **p;
    time_t t = time(NULL);
    if (!interesa(ruta)) return;
    pthread_mutex_lock(&cerrojo);
    if (*(p = busca(ruta))) (*p)->cerrado = t;
    if (t != repasado) {
        repasado = t;
        repasa();
    }
    pthread_mutex_unlock(&cerrojo);
}

void diario_quita(const char *ruta)
{
    struct apunte **p;
    if (!interesa(ruta)) return;
    pthread_mutex_lock(&cerrojo);
    if (*(p = busca(ruta))) tacha(p);
    pthread_mutex_unlock(&cerrojo);
}

void diario_renombra(const char *de, const char *a)
{
    struct apunte **p, *mover = NULL, *m;
    size_t n;
    if (fd == -1 || !de || !a) return;
    n = strlen(de);
    pthread_mutex_lock(&cerrojo);
    if (*(p = busca(a))) tacha(p); /* el que había con ese nombre deja de existir */
    for (p = &lista; *p; )
        if (!strncmp((*p)->ruta, de, n) && ((*p)->ruta[n] == 0 || (*p)->ruta[n] == '/')) {
            m = *p;
            *p = m->sig;
            m->sig = mover;
            mover = m;
        } else p = &(*p)->sig;
    while ((m = mover)) {
        char nueva[strlen(a) + strlen(m->ruta) + 1];
        mover = m->sig;
        strcpy(nueva, a);
        strcat(nueva, m->ruta + n);
        /* primero el nombre nuevo: si se corta justo aquí, mejor apuntado dos veces que ninguna */
        if (fd != -1 && !strstr(nueva, "/.")) apunta(nueva, m->cerrado ? time(NULL) : 0);
        if (fd != -1) anota('-', m->ruta);
        free(m);
    }
    pthread_mutex_unlock(&cerrojo);
}

void diario_fin(int todo_guardado)
{
    pthread_mutex_lock(&cerrojo);
    flyio_idle = NULL;
    if (fd != -1) {
        if (todo_guardado) ftruncate(fd, 0);
        close(fd);
        fd = -1;
    }
    pthread_mutex_unlock(&cerrojo);
}

void diario_abrir(const char *disco, const char *montaje, const char *nombre, int solo_leer)
{
    const char *carpeta = getenv("FLYFUSE_DIARIO"), *cortados = getenv("FLYFUSE_CORTADOS"); /* solo para pruebas */
    char ruta[1024], aviso[1100];
    unsigned char s[512], *n;
    struct stat st;
    int d, l;
    if (geteuid() == 0 || !carpeta) carpeta = CARPETA;
    if (geteuid() == 0 || !cortados) cortados = CORTADOS;
    /* El número de serie que lleva cada volumen en su primer sector */
    if ((d = open(disco, O_RDONLY)) == -1) return;
    l = read(d, s, 512);
    close(d);
    if (l != 512) return;
    mkdir(carpeta, 0700);
    if (!memcmp(s + 3, "EXFAT   ", 8)) {
        n = s + 0x64;
        l = snprintf(ruta, sizeof ruta, "%s/exfat-%02x%02x%02x%02x", carpeta, n[3], n[2], n[1], n[0]);
    } else {
        n = s + 0x48;
        l = snprintf(ruta, sizeof ruta, "%s/ntfs-%02x%02x%02x%02x%02x%02x%02x%02x", carpeta, n[7], n[6], n[5], n[4],
                     n[3], n[2], n[1], n[0]);
    }
    if (l >= (int) sizeof ruta) return;
    if (stat(ruta, &st) == 0 && st.st_size > 0) {
        /* Con otro nombre, la lista conserva su fecha: la de la última escritura antes del corte */
        snprintf(aviso, sizeof aviso, "%s.aviso", ruta);
        if (rename(ruta, aviso) == 0) {
            pid_t p = fork();
            if (p == 0) {
                if (fork() == 0) {
                    for (l = 3; l < 256; l++) close(l);
                    execl(cortados, cortados, montaje, aviso, (char *) NULL);
                }
                _exit(0);
            }
            if (p > 0) waitpid(p, NULL, 0);
        }
    }
    if (solo_leer) return;
    snprintf(volumen, sizeof volumen, "%s", nombre ? nombre : "");
    fd = open(ruta, O_WRONLY | O_CREAT | O_TRUNC | O_APPEND, 0600);
    if (fd != -1) {
        fcntl(fd, F_SETFD, FD_CLOEXEC);
        anota('=', volumen);
        flyio_idle = ocioso;
    }
}
