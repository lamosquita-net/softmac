// kevent64 (10.6) sobre el kevent de 10.5. Lo que cambia de verdad son los puertos Mach: en 10.5 EVFILT_MACHPORT solo admite
// conjuntos de puertos y no recibe el mensaje. Aquí cada puerto vigilado tiene su conjunto.
#include <errno.h>
#include <mach/mach.h>
#include <pthread.h>
#include <stdlib.h>
#include <sys/event.h>
#include <sys/time.h>
#include <sys/types.h>

struct puerto {
  struct puerto* sig;
  int kq;
  mach_port_t puerto, conjunto;
  uint32_t recibe;  // con MACH_RCV_MSG: vacía el mensaje en buf
  void* buf;
  mach_msg_size_t tam;
};
static struct puerto* lista;
static pthread_mutex_t cerrojo = PTHREAD_MUTEX_INITIALIZER;

static void suelta(struct puerto** pp) {  // con el cerrojo
  struct puerto* p = *pp;
  *pp = p->sig;
  mach_port_mod_refs(mach_task_self(), p->conjunto, MACH_PORT_RIGHT_PORT_SET, -1);
  free(p);
}

static struct puerto** busca(int kq, mach_port_t puerto) {
  struct puerto** pp = &lista;
  while (*pp && ((*pp)->kq != kq || (*pp)->puerto != puerto)) pp = &(*pp)->sig;
  return pp;
}

void flyweb_kevent64_forget(int kq) {
  pthread_mutex_lock(&cerrojo);
  for (struct puerto** pp = &lista; *pp;)
    if ((*pp)->kq == kq) suelta(pp); else pp = &(*pp)->sig;
  pthread_mutex_unlock(&cerrojo);
}

static int cambia_puerto(int kq, const struct kevent64_s* e) {
  struct kevent k;
  struct puerto **pp, *p;
  mach_port_t puerto = (mach_port_t)e->ident;
  int r = 0;
  pthread_mutex_lock(&cerrojo);
  pp = busca(kq, puerto);
  if (e->flags & EV_DELETE) {
    if (!*pp) {
      errno = ENOENT;
      r = -1;
    } else {
      EV_SET(&k, (*pp)->conjunto, EVFILT_MACHPORT, EV_DELETE, 0, 0, 0);
      r = kevent(kq, &k, 1, 0, 0, 0);
      suelta(pp);
    }
  } else {
    if (*pp) suelta(pp);
    p = calloc(1, sizeof *p);
    p->kq = kq;
    p->puerto = puerto;
    p->recibe = e->fflags & MACH_RCV_MSG;
    p->buf = (void*)(uintptr_t)e->ext[0];
    p->tam = (mach_msg_size_t)e->ext[1];
    if (mach_port_allocate(mach_task_self(), MACH_PORT_RIGHT_PORT_SET, &p->conjunto)) {
      free(p);
      errno = ENOMEM;
      r = -1;
    } else {
      p->sig = lista;
      lista = p;
      if (mach_port_insert_member(mach_task_self(), puerto, p->conjunto)) {
        errno = ENOTSUP;
        r = -1;
      } else {
        EV_SET(&k, p->conjunto, EVFILT_MACHPORT, EV_ADD | (e->flags & EV_ONESHOT), 0, 0, (void*)(uintptr_t)e->udata);
        r = kevent(kq, &k, 1, 0, 0, 0);
      }
      if (r < 0) {
        int g = errno;
        suelta(&lista);
        errno = g;
      }
    }
  }
  pthread_mutex_unlock(&cerrojo);
  return r;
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
  return kevent(kq, &k, 1, 0, 0, 0);
}

int kevent64(int kq, const struct kevent64_s* in, int nin, struct kevent64_s* out, int nout, unsigned flags, const struct timespec* t) {
  static const struct timespec cero;
  struct kevent pila[16], *k = pila;
  int i, n, m = 0;
  for (i = 0; i < nin; i++)
    if (cambia(kq, &in[i]) < 0) return -1;
  if (!nout) return 0;
  if (nout > 16 && !(k = malloc(nout * sizeof *k))) { errno = ENOMEM; return -1; }
  if (flags & KEVENT_FLAG_IMMEDIATE) t = &cero;
  n = kevent(kq, 0, 0, k, nout, t);
  for (i = 0; i < n; i++) {
    struct kevent64_s* o = &out[m];
    o->ident = k[i].ident;
    o->filter = k[i].filter;
    o->flags = k[i].flags;
    o->fflags = k[i].fflags;
    o->data = k[i].data;
    o->udata = (uintptr_t)k[i].udata;
    o->ext[0] = o->ext[1] = 0;
    if (k[i].filter == EVFILT_MACHPORT) {
      struct puerto* p;
      pthread_mutex_lock(&cerrojo);
      for (p = lista; p && (p->kq != kq || p->conjunto != k[i].ident); p = p->sig) {}
      if (p) {
        o->ident = p->puerto;
        if (p->recibe) mach_msg((mach_msg_header_t*)p->buf, MACH_RCV_MSG | MACH_RCV_TIMEOUT, 0, p->tam, p->puerto, 0, MACH_PORT_NULL);
      }
      pthread_mutex_unlock(&cerrojo);
      if (!p) continue;  // dejó de vigilarse entre medias
    }
    m++;
  }
  if (k != pila) { int g = errno; free(k); errno = g; }
  return n < 0 ? n : m;
}
