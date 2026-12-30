// ¿Retrocede mach_absolute_time? 1) un hilo; 2) ocho hilos; 3) un hilo que recibe SIGPROF cada 1 ms de otro, como hace el perfilador de V8 (--prof).
// reloj [segundos por caso] [modo de la señal, como en senales970.c]
#include <mach/mach_time.h>
#include <pthread.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
static double seg; static struct mach_timebase_info tb; static volatile int fin; static volatile long senales;
static double us(uint64_t t) { return (double)t * tb.numer / tb.denom / 1000; }
static void al(int s) { senales++; }
static void al1(int s, siginfo_t *i, void *c) { senales++; }
static void *mira(void *x) {
  uint64_t a = mach_absolute_time(), tope = a + (uint64_t)(seg * 1e9 * tb.denom / tb.numer), b; long n = 0, mal = 0;
  do { b = mach_absolute_time(); n++;
    if (b < a) { if (mal++ < 3) printf("  RETROCEDE: %llu -> %llu (%.0f us)\n", (unsigned long long)a, (unsigned long long)b, us(b) - us(a)); }
    else { if (b - a > tb.denom * 1000000000ULL / tb.numer * 5) { printf("  SALTO: %llu -> %llu\n", (unsigned long long)a, (unsigned long long)b); mal++; } a = b; }
  } while (a < tope && mal < 1000);
  printf("  %ld lecturas, %ld mal\n", n, mal); return (void *)mal;
}
static void *avisa(void *h) { while (!fin) { pthread_kill(*(pthread_t *)h, SIGPROF); usleep(1000); } return 0; }
int main(int c, char **v) {
  int i; long mal = 0; void *r; pthread_t h[8], yo = pthread_self(), k; seg = c > 1 ? atof(v[1]) : 10; mach_timebase_info(&tb);
  printf("base %u/%u; encendido hace %.0f s\n", tb.numer, tb.denom, us(mach_absolute_time()) / 1e6); setvbuf(stdout, 0, _IOLBF, 0);
  puts("un hilo"); mal += (long)mira(0);
  puts("ocho hilos"); for (i = 0; i < 8; i++) pthread_create(h + i, 0, mira, 0); for (i = 0; i < 8; i++) { pthread_join(h[i], &r); mal += (long)r; }
  puts("con SIGPROF"); struct sigaction s = {0}; s.sa_handler = al; int modo = c > 2 ? atoi(v[2]) : 0;
  s.sa_flags = SA_RESTART | (modo ? SA_SIGINFO : 0) | (modo == 2 ? 0x200 /* SA_64REGSET, solo PowerPC */ : 0); if (modo) s.sa_sigaction = al1; sigaction(SIGPROF, &s, 0);
  pthread_create(&k, 0, avisa, &yo); mal += (long)mira(0); fin = 1; pthread_join(k, 0); printf("  %ld señales\n", senales);
  printf(mal ? "RELOJ MAL: %ld\n" : "el reloj no retrocede (%ld mal)\n", mal); return mal != 0;
}
