// Solo para las pruebas: con DYLD_INSERT_LIBRARIES, el programa cree que arranca en FECHA_FALSA (segundos desde 1970).
// Separa lo que falla porque los certificados y las claves fijadas de las pruebas han caducado de lo que falla de verdad.
// Basta con gettimeofday: CoreFoundation y base::Time pasan por ella. Los relojes de intervalos (mach) no se tocan.
#include <stdlib.h>
#include <sys/time.h>
#include <time.h>

static time_t salto;

__attribute__((constructor)) static void prepara(void) {
  const char* f = getenv("FECHA_FALSA");
  struct timeval t;
  if (f && gettimeofday(&t, 0) == 0) salto = (time_t)strtol(f, 0, 10) - t.tv_sec;
}

static int falsa(struct timeval* t, void* zona) {
  int r = gettimeofday(t, zona);
  if (r == 0 && t) t->tv_sec += salto;
  return r;
}

static time_t falsa_time(time_t* donde) {
  struct timeval t;
  falsa(&t, 0);
  if (donde) *donde = t.tv_sec;
  return t.tv_sec;
}

__attribute__((used, section("__DATA,__interpose"))) static const struct { const void *nueva, *vieja; } cambios[] = {
  {(const void*)falsa, (const void*)gettimeofday},
  {(const void*)falsa_time, (const void*)time},
};
