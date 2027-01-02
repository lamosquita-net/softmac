// Lo que falta en Leopard 10.5 y usa V8. Nada de aquí depende de PowerPC ni de los 32 bits.
#include <errno.h>
#include <mach/mach_time.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <sys/time.h>
#include <time.h>

void arc4random_buf(void* p, size_t n) {
  unsigned char* d = p;
  while (n) {
    uint32_t r = arc4random();
    size_t k = n < sizeof r ? n : sizeof r;
    memcpy(d, &r, k);
    d += k;
    n -= k;
  }
}

// malloc alinea a 16 y valloc a página; los dos se liberan con free.
// Más de una página no se admite: falla en vez de devolver algo mal alineado.
int posix_memalign(void** p, size_t a, size_t n) {
  if (a > 4096) return ENOMEM;
  *p = a <= 16 ? malloc(n) : valloc(n);
  return *p ? 0 : ENOMEM;
}

int clock_gettime(clockid_t c, struct timespec* t) {
  if (c == CLOCK_REALTIME) {
    struct timeval v;
    if (gettimeofday(&v, 0)) return -1;
    t->tv_sec = v.tv_sec;
    t->tv_nsec = v.tv_usec * 1000;
    return 0;
  }
  // 8 es CLOCK_UPTIME_RAW: es el que pide Rust en Instant::now, que sin él se cierra. En time.h no está, para no cambiar lo que compila Chromium.
  if (c == CLOCK_MONOTONIC || c == 8) {
    // En PowerPC numer/denom es 1000000000/33333333: multiplicar todo de golpe desborda 64 bits.
    mach_timebase_info_data_t b;
    uint64_t a = mach_absolute_time(), n;
    mach_timebase_info(&b);
    n = a / b.denom * b.numer + a % b.denom * b.numer / b.denom;
    t->tv_sec = (time_t)(n / 1000000000u);
    t->tv_nsec = (long)(n % 1000000000u);
    return 0;
  }
  errno = EINVAL;
  return -1;
}
