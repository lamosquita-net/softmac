#include_next <servers/bootstrap.h>
#ifndef BOOTSTRAP_NO_CHILDREN
#define BOOTSTRAP_NO_CHILDREN 1106
#endif
#if defined(__cplusplus) && !defined(FLYWEB_BOOTSTRAP_CXX_)
#define FLYWEB_BOOTSTRAP_CXX_
// En 10.5 el nombre no es const. El núcleo copia siempre 128 letras, así que va en una copia de ese tamaño.
#include <string.h>
static inline kern_return_t bootstrap_check_in(mach_port_t bp, const char *service_name, mach_port_t *sp) {
  name_t n;
  strncpy(n, service_name, sizeof n);
  return bootstrap_check_in(bp, n, sp);
}
static inline kern_return_t bootstrap_look_up(mach_port_t bp, const char *service_name, mach_port_t *sp) {
  name_t n;
  strncpy(n, service_name, sizeof n);
  return bootstrap_look_up(bp, n, sp);
}
#endif
