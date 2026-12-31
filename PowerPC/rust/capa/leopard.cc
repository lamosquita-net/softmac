// Lo que la biblioteca estándar de Rust pide y Leopard (10.5) no tiene. Débil: si FlyWeb trae ya su propia versión, gana la otra.
#include <dirent.h>
#include <errno.h>
#include <stdlib.h>
#include <unistd.h>
#undef dirfd
#define DEBIL extern "C" __attribute__((weak, visibility("hidden")))

DEBIL int dirfd(DIR *d) { return d->__dd_fd; }

// En Leopard solo se puede poner nombre a un hilo desde 10.6; es para depurar.
DEBIL int pthread_setname_np(const char *) { return 0; }

// malloc de Leopard alinea a 16 y valloc a una página (4096); lo de los dos se suelta con free. Más de una página: no hay memoria.
DEBIL int posix_memalign(void **p, size_t alineado, size_t n) {
  if (alineado < sizeof(void *) || (alineado & (alineado - 1))) return EINVAL;
  if (alineado > (size_t)getpagesize()) return ENOMEM;
  void *q = alineado <= 16 ? malloc(n ? n : 1) : valloc(n ? n : 1);
  if (!q) return ENOMEM;
  *p = q;
  return 0;
}
