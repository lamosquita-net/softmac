// fileport_makeport y fileport_makefd: un descriptor abierto que viaja en un mensaje de Mach. Son de 10.6.
// Aquí el puerto lo atiende un hilo del proceso que envía. Quien lo recibe le pide el descriptor por el puerto, y
// llega por un socket Unix, que en 10.5 es la única forma de pasarlo.
// Diferencia con la de verdad: si quien envía termina antes de que se pida, el descriptor se pierde.
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <mach/mach.h>
#include <mach/notify.h>
#include <poll.h>
#include <pthread.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/random.h>
#include <sys/socket.h>
#include <sys/time.h>
#include <sys/un.h>
#include <unistd.h>

#define kPide 0x66647271  // «fdrq»
#define kEspera 5000      // Milisegundos
#define HUECO 32          // CMSG_SPACE(sizeof(int)) no es constante en 10.5; esto le sobra

typedef struct {
  mach_msg_header_t h;
  char ruta[sizeof(((struct sockaddr_un *)0)->sun_path)];
  uint8_t clave[16];
} pide_t;

typedef struct uno {
  struct uno *sig;
  mach_port_t puerto;
  int fd;
} uno_t;

static pthread_mutex_t cerrojo = PTHREAD_MUTEX_INITIALIZER;
static pthread_once_t una_vez = PTHREAD_ONCE_INIT;
static uno_t *lista;
static pid_t dueno;         // Tras un fork, ni el hilo ni los puertos son del hijo
static mach_port_t grupo;  // MACH_PORT_NULL si no se pudo arrancar el hilo

static int copia(int fd) {
  int n = dup(fd);
  if (n >= 0) fcntl(n, F_SETFD, FD_CLOEXEC);
  return n;
}

static int busca(mach_port_t p) {  // Una copia, o -1 si el puerto no es de este proceso.
  int fd = -1;
  if (dueno != getpid()) return -1;
  pthread_mutex_lock(&cerrojo);
  for (uno_t *u = lista; u; u = u->sig)
    if (u->puerto == p) { fd = copia(u->fd); break; }
  pthread_mutex_unlock(&cerrojo);
  return fd;
}

static void envia(int fd, pide_t *m) {
  struct sockaddr_un a;
  memset(&a, 0, sizeof a);
  a.sun_family = AF_UNIX;
  memcpy(a.sun_path, m->ruta, sizeof a.sun_path);
  a.sun_path[sizeof a.sun_path - 1] = 0;
  a.sun_len = SUN_LEN(&a);
  union { struct cmsghdr c; char hueco[HUECO]; } u;
  memset(&u, 0, sizeof u);
  struct iovec v = {m->clave, sizeof m->clave};
  struct msghdr h;
  memset(&h, 0, sizeof h);
  h.msg_name = &a; h.msg_namelen = a.sun_len;
  h.msg_iov = &v; h.msg_iovlen = 1;
  h.msg_control = &u; h.msg_controllen = CMSG_LEN(sizeof(int));
  struct cmsghdr *c = CMSG_FIRSTHDR(&h);
  c->cmsg_level = SOL_SOCKET; c->cmsg_type = SCM_RIGHTS; c->cmsg_len = CMSG_LEN(sizeof(int));
  memcpy(CMSG_DATA(c), &fd, sizeof fd);
  int s = socket(AF_UNIX, SOCK_DGRAM, 0);
  if (s < 0) return;
  while (sendmsg(s, &h, MSG_DONTWAIT) < 0 && errno == EINTR) {}
  close(s);
}

static void cierra(mach_port_t p) {
  mach_port_status_t e;
  mach_msg_type_number_t n = MACH_PORT_RECEIVE_STATUS_COUNT;
  // Quien tiene el puerto podría falsificar el aviso: solo vale si de verdad no queda nadie.
  if (mach_port_get_attributes(mach_task_self(), p, MACH_PORT_RECEIVE_STATUS, (mach_port_info_t)&e, &n) || e.mps_srights)
    return;
  pthread_mutex_lock(&cerrojo);
  for (uno_t **q = &lista; *q; q = &(*q)->sig)
    if ((*q)->puerto == p) {
      uno_t *u = *q;
      *q = u->sig;
      close(u->fd);
      free(u);
      mach_port_mod_refs(mach_task_self(), p, MACH_PORT_RIGHT_RECEIVE, -1);
      break;
    }
  pthread_mutex_unlock(&cerrojo);
}

static void *atiende(void *x) {
  union { mach_msg_header_t h; pide_t pide; char hueco[sizeof(pide_t) + MAX_TRAILER_SIZE]; } m;
  for (;;) {
    if (mach_msg(&m.h, MACH_RCV_MSG, 0, sizeof m, grupo, MACH_MSG_TIMEOUT_NONE, MACH_PORT_NULL)) continue;
    if (m.h.msgh_id == MACH_NOTIFY_NO_SENDERS) {
      cierra(m.h.msgh_local_port);
    } else if (m.h.msgh_id == kPide && m.h.msgh_size == sizeof(pide_t) && !(m.h.msgh_bits & MACH_MSGH_BITS_COMPLEX)) {
      int fd = busca(m.h.msgh_local_port);
      if (fd >= 0) { envia(fd, &m.pide); close(fd); }
    }
    mach_msg_destroy(&m.h);
  }
  return x;
}

static void arranca(void) {
  mach_port_t g;
  pthread_t t;
  sigset_t todas, antes;
  if (mach_port_allocate(mach_task_self(), MACH_PORT_RIGHT_PORT_SET, &g)) return;
  grupo = g;
  dueno = getpid();
  sigfillset(&todas);
  pthread_sigmask(SIG_SETMASK, &todas, &antes);
  if (pthread_create(&t, NULL, atiende, NULL)) grupo = MACH_PORT_NULL;
  else pthread_detach(t);
  pthread_sigmask(SIG_SETMASK, &antes, NULL);
}

kern_return_t fileport_makeport(int fd, mach_port_t *puerto) {
  mach_port_t yo = mach_task_self(), p, antes = MACH_PORT_NULL;
  *puerto = MACH_PORT_NULL;
  pthread_once(&una_vez, arranca);
  if (!grupo || dueno != getpid()) return KERN_RESOURCE_SHORTAGE;
  uno_t *u = malloc(sizeof *u);
  if (!u) return KERN_RESOURCE_SHORTAGE;
  if ((u->fd = copia(fd)) < 0) { free(u); return KERN_INVALID_ARGUMENT; }
  kern_return_t e = mach_port_allocate(yo, MACH_PORT_RIGHT_RECEIVE, &p);
  if (e) { close(u->fd); free(u); return e; }
  u->puerto = p;
  e = mach_port_insert_right(yo, p, p, MACH_MSG_TYPE_MAKE_SEND);
  if (!e) e = mach_port_request_notification(yo, p, MACH_NOTIFY_NO_SENDERS, 0, p, MACH_MSG_TYPE_MAKE_SEND_ONCE, &antes);
  if (!e) {
    pthread_mutex_lock(&cerrojo);
    u->sig = lista;
    lista = u;
    pthread_mutex_unlock(&cerrojo);
    e = mach_port_move_member(yo, p, grupo);
    if (!e) { *puerto = p; return KERN_SUCCESS; }
    pthread_mutex_lock(&cerrojo);
    for (uno_t **q = &lista; *q; q = &(*q)->sig) if (*q == u) { *q = u->sig; break; }
    pthread_mutex_unlock(&cerrojo);
  }
  mach_port_mod_refs(yo, p, MACH_PORT_RIGHT_RECEIVE, -1);
  mach_port_deallocate(yo, p);
  close(u->fd);
  free(u);
  return e;
}

static int64_t ahora(void) { struct timeval t; gettimeofday(&t, NULL); return (int64_t)t.tv_sec * 1000 + t.tv_usec / 1000; }

// Espera el mensaje que traiga la clave. Lo que llegue sin ella se cierra y no cuenta.
static int recibe(int s, const uint8_t *clave) {
  const int64_t fin = ahora() + kEspera;
  for (;;) {
    int64_t queda = fin - ahora();
    if (queda <= 0 || queda > kEspera) { errno = ETIMEDOUT; return -1; }
    struct pollfd p = {s, POLLIN, 0};
    int n = poll(&p, 1, (int)queda);
    if (n < 0 && errno != EINTR) return -1;
    if (n <= 0) continue;
    uint8_t llega[16];
    union { struct cmsghdr c; char hueco[HUECO]; } u;
    struct iovec v = {llega, sizeof llega};
    struct msghdr h;
    memset(&h, 0, sizeof h);
    h.msg_iov = &v; h.msg_iovlen = 1;
    h.msg_control = &u; h.msg_controllen = sizeof u;
    ssize_t l = recvmsg(s, &h, MSG_DONTWAIT);
    int fd = -1;
    struct cmsghdr *c = l >= 0 ? CMSG_FIRSTHDR(&h) : NULL;
    if (c && c->cmsg_level == SOL_SOCKET && c->cmsg_type == SCM_RIGHTS && c->cmsg_len >= CMSG_LEN(sizeof(int)))
      memcpy(&fd, CMSG_DATA(c), sizeof fd);
    if (fd < 0) continue;
    if (l == sizeof llega && !memcmp(llega, clave, sizeof llega)) { fcntl(fd, F_SETFD, FD_CLOEXEC); return fd; }
    close(fd);
  }
}

int fileport_makefd(mach_port_t puerto) {
  int fd = busca(puerto), s, e;
  if (fd >= 0) return fd;
  pide_t m;
  memset(&m, 0, sizeof m);
  uint8_t azar[8];
  if (getentropy(m.clave, sizeof m.clave) || getentropy(azar, sizeof azar)) return -1;
  // La carpeta temporal del usuario: nadie más puede entrar en ella. En 10.5 confstr necesita el puerto de arranque de
  // siempre: un proceso que lo cambie tiene que haberla pedido antes.
  char carpeta[PATH_MAX];
  size_t n = confstr(_CS_DARWIN_USER_TEMP_DIR, carpeta, sizeof carpeta);
  if (!n || n > sizeof carpeta) { errno = ENOENT; return -1; }
  int l = snprintf(m.ruta, sizeof m.ruta, "%s/fp%02x%02x%02x%02x%02x%02x%02x%02x", carpeta, azar[0], azar[1], azar[2],
                   azar[3], azar[4], azar[5], azar[6], azar[7]);
  if (l < 0 || (size_t)l >= sizeof m.ruta) { errno = ENAMETOOLONG; return -1; }
  struct sockaddr_un a;
  memset(&a, 0, sizeof a);
  a.sun_family = AF_UNIX;
  memcpy(a.sun_path, m.ruta, sizeof a.sun_path);
  a.sun_len = SUN_LEN(&a);
  if ((s = socket(AF_UNIX, SOCK_DGRAM, 0)) < 0) return -1;
  fcntl(s, F_SETFD, FD_CLOEXEC);
  if (bind(s, (struct sockaddr *)&a, a.sun_len)) { e = errno; close(s); errno = e; return -1; }
  m.h.msgh_bits = MACH_MSGH_BITS(MACH_MSG_TYPE_COPY_SEND, 0);
  m.h.msgh_size = sizeof m;
  m.h.msgh_remote_port = puerto;
  m.h.msgh_id = kPide;
  if (mach_msg(&m.h, MACH_SEND_MSG | MACH_SEND_TIMEOUT, sizeof m, 0, MACH_PORT_NULL, kEspera, MACH_PORT_NULL)) errno = EINVAL;
  else fd = recibe(s, m.clave);
  e = errno;
  unlink(m.ruta);
  close(s);
  errno = e;
  return fd;
}
