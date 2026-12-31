#include_next <sys/event.h>
#ifndef FLYWEB_SYS_EVENT_H_
#define FLYWEB_SYS_EVENT_H_
#include <stdint.h>
// kevent64 es de 10.6. Código en ../../kevent64.c.
struct kevent64_s {
  uint64_t ident;
  int16_t filter;
  uint16_t flags;
  uint32_t fflags;
  int64_t data;
  uint64_t udata;
  uint64_t ext[2];
};
#define KEVENT_FLAG_IMMEDIATE 1
#define EV_SET64(k, a, b, c, d, e, f, g, h) \
  do { struct kevent64_s* k__ = (k); k__->ident = (a); k__->filter = (b); k__->flags = (c); k__->fflags = (d); \
       k__->data = (e); k__->udata = (f); k__->ext[0] = (g); k__->ext[1] = (h); } while (0)
#ifdef __cplusplus
extern "C" {
#endif
int kevent64(int kq, const struct kevent64_s* in, int nin, struct kevent64_s* out, int nout, unsigned flags, const struct timespec* t);
// Antes de cerrar un kqueue en el que se vigilaron puertos Mach.
void flyweb_kevent64_forget(int kq);
#ifdef __cplusplus
}
#endif
#endif
