#include_next <servers/bootstrap.h>
#ifndef BOOTSTRAP_NO_CHILDREN
#define BOOTSTRAP_NO_CHILDREN 1106
#endif
#if defined(__cplusplus) && !defined(FLYWEB_BOOTSTRAP_CXX_)
#define FLYWEB_BOOTSTRAP_CXX_
// En 10.5 el nombre no es const. El núcleo copia siempre 128 letras, así que va en una copia de ese tamaño.
#include <string.h>
#include <mach/mach.h>
static inline kern_return_t flyweb_check_in(mach_port_t bp, const char *service_name, mach_port_t *sp) {
  name_t n;
  strncpy(n, service_name, sizeof n);
  kern_return_t k = bootstrap_check_in(bp, n, sp);
  if (k != BOOTSTRAP_UNKNOWN_SERVICE) return k;
  // 10.5 solo deja recoger los nombres que declaró launchd; los demás se registran. launchd copia el derecho de envío.
  mach_port_t p, yo = mach_task_self();
  if ((k = mach_port_allocate(yo, MACH_PORT_RIGHT_RECEIVE, &p))) return k;
  if (!(k = mach_port_insert_right(yo, p, p, MACH_MSG_TYPE_MAKE_SEND))) {
    k = bootstrap_register(bp, n, p);
    mach_port_deallocate(yo, p);
  }
  if (k) mach_port_mod_refs(yo, p, MACH_PORT_RIGHT_RECEIVE, -1);
  else *sp = p;
  return k;
}
static inline kern_return_t flyweb_look_up(mach_port_t bp, const char *service_name, mach_port_t *sp) {
  name_t n;
  strncpy(n, service_name, sizeof n);
  return bootstrap_look_up(bp, n, sp);
}
// Con macros y no sobrecargando: quien pasa un char* elegiría la original.
#define bootstrap_check_in flyweb_check_in
#define bootstrap_look_up flyweb_look_up
#endif
