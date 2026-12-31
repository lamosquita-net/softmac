// kevent64 (10.6) sobre el kevent de 10.5, que no sabe vigilar puertos Mach. Los puertos de cada kqueue van en un conjunto:
// - antes de esperar se miran uno a uno, así que el aviso se repite mientras quede un mensaje, como en el de verdad;
// - si no hay descriptores ni relojes, se espera en el conjunto con mach_msg;
// - si hay además descriptores o relojes, se espera en kevent, y un hilo que espera en el conjunto lo despierta por un tubo.
// Solo admite un hilo a la vez esperando en el mismo kqueue. Cualquiera puede cambiar lo que se vigila mientras tanto.
#include <errno.h>
#include <fcntl.h>
#include <mach/mach_time.h>
#include <pthread.h>
#include <signal.h>
#include <stdlib.h>
#include <sys/event.h>
#include <sys/time.h>
#include <sys/types.h>
#include <unistd.h>
#include "puertos.h"

void flyweb_kevent64_forget(int kq);

struct puerto {
  struct puerto* sig;
  mach_port_t puerto;
  int una;          // EV_ONESHOT
  uint32_t recibe;  // con MACH_RCV_MSG: vacía el mensaje en buf
  void* buf;
  mach_msg_size_t tam;
  uint64_t udata;
};
struct cola {
  struct cola* sig;
  int kq;
  mach_port_t conjunto, aviso;
  struct puerto* puertos;
  int otros;    // también hay descriptores, relojes…
  int dentro;   // hay alguien esperando
  int hay_hilo, armado, fin, tubo[2];
  pthread_t hilo;
  pthread_cond_t c;
};
static struct cola* lista;
static pthread_mutex_t cerrojo = PTHREAD_MUTEX_INITIALIZER;
static pthread_once_t una_vez = PTHREAD_ONCE_INIT;

// Un hijo de fork no hereda ni los kqueue, ni los puertos, ni los hilos.
static void en_el_hijo(void) {
  lista = 0;
  pthread_mutex_init(&cerrojo, 0);
}
static void prepara(void) { pthread_atfork(0, 0, en_el_hijo); }

static struct cola* busca(int kq) {  // esta y las siguientes, con el cerrojo
  struct cola* c = lista;
  while (c && c->kq != kq) c = c->sig;
  return c;
}
static struct cola* cola_de(int kq) {
  struct cola* c = busca(kq);
  if (c || !(c = calloc(1, sizeof *c))) return c;
  c->kq = kq;
  pthread_cond_init(&c->c, 0);
  c->sig = lista;
  return lista = c;
}

static void* vigila(void* x) {
  struct cola* c = x;
  pthread_mutex_lock(&cerrojo);
  for (;;) {
    while (!c->armado && !c->fin) pthread_cond_wait(&c->c, &cerrojo);
    if (c->fin) break;
    pthread_mutex_unlock(&cerrojo);
    flyweb_espera(c->conjunto, -1);
    pthread_mutex_lock(&cerrojo);
    c->armado = 0;
    while (write(c->tubo[1], "", 1) < 0 && errno == EINTR) {}
  }
  pthread_mutex_unlock(&cerrojo);
  return 0;
}

static int pon_hilo(struct cola* c) {  // 0 si va bien
  struct kevent k;
  sigset_t todas, antes;
  int e = 0;
  if (c->hay_hilo || !c->otros || !c->puertos) return 0;
  if (pipe(c->tubo)) return -1;
  for (int i = 0; i < 2; i++) { fcntl(c->tubo[i], F_SETFD, FD_CLOEXEC); fcntl(c->tubo[i], F_SETFL, O_NONBLOCK); }
  EV_SET(&k, c->tubo[0], EVFILT_READ, EV_ADD, 0, 0, 0);
  if (kevent(c->kq, &k, 1, 0, 0, 0) < 0) {
    e = errno;
  } else {
    sigfillset(&todas);
    pthread_sigmask(SIG_SETMASK, &todas, &antes);
    e = pthread_create(&c->hilo, 0, vigila, c);
    pthread_sigmask(SIG_SETMASK, &antes, 0);
  }
  if (e) { close(c->tubo[0]); close(c->tubo[1]); errno = e; return -1; }
  c->hay_hilo = 1;
  (void)!write(c->tubo[1], "", 1);  // por si alguien espera ya en este kqueue
  return 0;
}

void flyweb_kevent64_forget(int kq) {
  pthread_mutex_lock(&cerrojo);
  struct cola **cc = &lista, *c;
  while (*cc && (*cc)->kq != kq) cc = &(*cc)->sig;
  if ((c = *cc)) {
    *cc = c->sig;
    c->fin = 1;
    pthread_cond_signal(&c->c);
  }
  pthread_mutex_unlock(&cerrojo);
  if (!c) return;
  if (c->hay_hilo) {
    flyweb_avisa(c->aviso);
    pthread_join(c->hilo, 0);
    close(c->tubo[0]);
    close(c->tubo[1]);
  }
  if (c->conjunto) flyweb_suelta(c->conjunto, c->aviso);
  for (struct puerto *p = c->puertos, *s; p; p = s) { s = p->sig; free(p); }
  pthread_cond_destroy(&c->c);
  free(c);
}

static void quita(struct puerto** pp) {
  struct puerto* p = *pp;
  *pp = p->sig;
  free(p);
}

static int cambia_puerto(int kq, const struct kevent64_s* e) {
  mach_port_t puerto = (mach_port_t)e->ident;
  int r = 0;
  pthread_mutex_lock(&cerrojo);
  struct cola* c = e->flags & EV_ADD ? cola_de(kq) : busca(kq);
  struct puerto** pp = c ? &c->puertos : 0;
  while (pp && *pp && (*pp)->puerto != puerto) pp = &(*pp)->sig;
  if (e->flags & EV_DELETE) {
    if (pp && *pp) {
      mach_port_extract_member(mach_task_self(), puerto, c->conjunto);  // falla si el puerto ya no existe: da igual
      quita(pp);
    } else {
      r = ENOENT;
    }
  } else if (!(e->flags & EV_ADD)) {
    r = EINVAL;
  } else if (!c || (!c->conjunto && !(c->conjunto = flyweb_conjunto(&c->aviso)))) {
    r = ENOMEM;
  } else if (flyweb_mete(puerto, c->conjunto)) {
    r = ENOTSUP;
    if (*pp) quita(pp);
  } else {
    int nuevo = !*pp;
    if (nuevo && !(*pp = calloc(1, sizeof **pp))) abort();
    struct puerto* p = *pp;
    p->puerto = puerto;
    p->una = e->flags & EV_ONESHOT;
    p->recibe = e->fflags & MACH_RCV_MSG;
    p->buf = (void*)(uintptr_t)e->ext[0];
    p->tam = (mach_msg_size_t)e->ext[1];
    p->udata = e->udata;
    if (pon_hilo(c)) {
      r = errno;
      mach_port_extract_member(mach_task_self(), puerto, c->conjunto);
      quita(pp);
    } else if (c->dentro) {
      flyweb_avisa(c->aviso);
    }
  }
  pthread_mutex_unlock(&cerrojo);
  if (r) errno = r;
  return r ? -1 : 0;
}

static int cambia(int kq, const struct kevent64_s* e) {
  struct kevent k;
  int64_t d = e->data;
  uint32_t ff = e->fflags;
  if (e->filter == EVFILT_MACHPORT) return cambia_puerto(kq, e);
  if (e->filter == EVFILT_TIMER && (e->flags & EV_ADD)) {
    if (d < 1) d = 1;
    // En 32 bits los microsegundos solo llegan a 35 minutos.
    if ((ff & NOTE_USECONDS) && d > INT32_MAX) { d /= 1000; ff &= ~NOTE_USECONDS; }
    if (d > INT32_MAX) d = INT32_MAX;
  }
  EV_SET(&k, (uintptr_t)e->ident, e->filter, e->flags, ff, (intptr_t)d, (void*)(uintptr_t)e->udata);
  if (kevent(kq, &k, 1, 0, 0, 0) < 0) return -1;
  if (e->flags & EV_ADD) {
    int r = 0;
    pthread_mutex_lock(&cerrojo);
    struct cola* c = cola_de(kq);
    if (!c) { r = ENOMEM; }
    else if (!c->otros) {
      c->otros = 1;
      if (pon_hilo(c)) { r = errno; c->otros = 0; }
      else if (c->dentro && c->conjunto) flyweb_avisa(c->aviso);
    }
    pthread_mutex_unlock(&cerrojo);
    if (r) { errno = r; return -1; }
  }
  return 0;
}

static uint64_t ahora(void) {  // nanosegundos, sin saltos si se cambia la hora
  static mach_timebase_info_data_t b;
  if (!b.denom) { mach_timebase_info_data_t x; mach_timebase_info(&x); b.numer = x.numer; __sync_synchronize(); b.denom = x.denom; }
  uint64_t t = mach_absolute_time();
  return t / b.denom * b.numer + t % b.denom * b.numer / b.denom;
}

static void pasa(const struct kevent* k, struct kevent64_s* o) {
  o->ident = k->ident;
  o->filter = k->filter;
  o->flags = k->flags;
  o->fflags = k->fflags;
  o->data = k->data;
  o->udata = (uintptr_t)k->udata;
  o->ext[0] = o->ext[1] = 0;
}

static int da_puertos(struct cola* c, struct kevent64_s* out, int nout) {
  int m = 0;
  for (struct puerto** pp = &c->puertos; *pp && m < nout;) {
    struct puerto* p = *pp;
    if (p->recibe ? !mach_msg((mach_msg_header_t*)p->buf, MACH_RCV_MSG | MACH_RCV_TIMEOUT, 0, p->tam, p->puerto, 0, MACH_PORT_NULL)
                  : flyweb_tiene(p->puerto)) {
      struct kevent64_s* o = &out[m++];
      o->ident = p->puerto;
      o->filter = EVFILT_MACHPORT;
      o->flags = EV_ADD | p->una;
      o->fflags = 0;
      o->data = 0;
      o->udata = p->udata;
      o->ext[0] = (uintptr_t)p->buf;
      o->ext[1] = p->tam;
      if (p->una) {
        mach_port_extract_member(mach_task_self(), p->puerto, c->conjunto);
        quita(pp);
        continue;
      }
    }
    pp = &p->sig;
  }
  return m;
}

int kevent64(int kq, const struct kevent64_s* in, int nin, struct kevent64_s* out, int nout, unsigned flags, const struct timespec* t) {
  static const struct timespec cero;
  struct kevent pila[16], *k = pila;
  int n, m = 0, vencido = flags & KEVENT_FLAG_IMMEDIATE || (t && !t->tv_sec && !t->tv_nsec);
  uint64_t fin = 0;
  pthread_once(&una_vez, prepara);
  for (int i = 0; i < nin; i++)
    if (cambia(kq, &in[i]) < 0) return -1;
  if (nout <= 0) return 0;
  if (nout > 16 && !(k = malloc(nout * sizeof *k))) { errno = ENOMEM; return -1; }
  if (t && !vencido) fin = ahora() + (uint64_t)t->tv_sec * 1000000000u + (uint64_t)t->tv_nsec;

  n = kevent(kq, 0, 0, k, nout, &cero);
  while (n >= 0) {
    int directo = 0;
    struct timespec queda = {0, 0};
    pthread_mutex_lock(&cerrojo);
    struct cola* c = busca(kq);
    for (int i = 0; i < n; i++) {
      if (c && c->hay_hilo && k[i].filter == EVFILT_READ && k[i].ident == (uintptr_t)c->tubo[0]) {
        char x[16];
        while (read(c->tubo[0], x, sizeof x) > 0) {}
      } else {
        pasa(&k[i], &out[m++]);
      }
    }
    if (c && c->conjunto) {
      flyweb_calla(c->aviso);
      m += da_puertos(c, out + m, nout - m);
    }
    if (m || vencido) { pthread_mutex_unlock(&cerrojo); break; }
    if (t) {
      uint64_t a = ahora(), d = a < fin ? fin - a : 0;
      queda.tv_sec = (time_t)(d / 1000000000u);
      queda.tv_nsec = (long)(d % 1000000000u);
    }
    // Sin nada que vigilar también se espera en el conjunto: otro hilo puede añadir algo.
    if (!c) c = cola_de(kq);
    if (c && !c->otros && !c->conjunto) c->conjunto = flyweb_conjunto(&c->aviso);
    if (c) {
      c->dentro = 1;
      directo = !c->otros && c->conjunto;
      if (c->puertos && !directo && !c->armado) { c->armado = 1; pthread_cond_signal(&c->c); }
    }
    pthread_mutex_unlock(&cerrojo);

    if (directo) {
      flyweb_espera(c->conjunto, t ? (int64_t)queda.tv_sec * 1000 + (queda.tv_nsec + 999999) / 1000000 : -1);
      n = kevent(kq, 0, 0, k, nout, &cero);
    } else {
      n = kevent(kq, 0, 0, k, nout, t ? &queda : 0);
    }
    if (c) { int g = errno; pthread_mutex_lock(&cerrojo); c->dentro = 0; pthread_mutex_unlock(&cerrojo); errno = g; }
    if (t && ahora() >= fin) vencido = 1;
  }
  if (k != pila) { int g = errno; free(k); errno = g; }
  return n < 0 ? n : m;
}
