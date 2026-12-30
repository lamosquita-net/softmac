/* Qué se estropea tras una señal, según las opciones de sigaction, si el hilo ya ha usado AltiVec y si el manejador lo usa. Cada casilla, en un hilo nuevo.
   senales-opciones [segundos por casilla] */
#include <mach/mach.h>
#include <mach/mach_time.h>
#include <mach/semaphore.h>
#include <pthread.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/time.h>
#include <unistd.h>
/* v0-v31 y VRSAVE: carga, gira y guarda. */
#define T(o) o(0) o(1) o(2) o(3) o(4) o(5) o(6) o(7) o(8) o(9) o(10) o(11) o(12) o(13) o(14) o(15) o(16) o(17) o(18) o(19) o(20) o(21) o(22) o(23) o(24) o(25) o(26) o(27) o(28) o(29) o(30) o(31)
#define C(n) "lvx v" #n ",0,r3\naddi r3,r3,16\n"
#define G(n) "stvx v" #n ",0,r4\naddi r4,r4,16\n"
void giraVMX(const void *in, void *out, unsigned n, unsigned vrsave);
asm(".machine ppc970\n.text\n.align 2\n.globl _giraVMX\n_giraVMX:\nstwu r1,-640(r1)\nmfspr r12,256\nmtspr 256,r6\nmr r11,r4\naddi r4,r1,64\n"
    T(G) "mr r4,r11\nmtctr r5\n" T(C) "1: bdnz 1b\n" T(G) "mfspr r0,256\nstw r0,0(r4)\naddi r3,r1,64\n" T(C) "mtspr 256,r12\naddi r1,r1,640\nblr\n");
/* r0 y r5-r9 con 64 bits, como en senales970.c */
static __attribute__((noinline)) void gira64(unsigned long long *v, unsigned n) {
  asm volatile(".machine ppc970\nld r5,0(%0)\n ld r6,8(%0)\n ld r7,16(%0)\n ld r8,24(%0)\n ld r9,32(%0)\n ld r0,40(%0)\n mtctr %1\n1: bdnz 1b\n"
               "std r5,48(%0)\n std r6,56(%0)\n std r7,64(%0)\n std r8,72(%0)\n std r9,80(%0)\n std r0,88(%0)"
               :: "b"(v), "r"(n) : "r5", "r6", "r7", "r8", "r9", "r0", "ctr", "memory");
}
static unsigned char a[262144 + 64] __attribute__((aligned(16))), b[262144 + 64] __attribute__((aligned(16))), h1[4096] __attribute__((aligned(16))), h2[4096] __attribute__((aligned(16)));
static volatile int fin; static volatile long senales; static int usa, previo, seg = 1, que; static long vueltas, malas;
static void hace(void) { senales++; if (usa) memcpy(h2, h1, 2100); }
static void m0(int s) { hace(); }
static void m1(int s, siginfo_t *i, void *c) { hace(); }
static void *avisa(void *h) { while (!fin) { pthread_kill(*(pthread_t *)h, SIGPROF); usleep(300); } return 0; }
static long prueba(int q, long n) {
  unsigned vi[128] __attribute__((aligned(16))), vo[132] __attribute__((aligned(16))); unsigned long long r[12] __attribute__((aligned(16))); unsigned i, j; long mal = 0;
  switch (q) {
    case 0: for (i = 0; i < 6; i++) r[i] = (0x123456789abcdef1ull + n) * (i + 3); gira64(r, 100000); for (i = 0; i < 6; i++) mal += r[i] != r[i + 6]; return mal;
    case 1: for (j = 0; j < 2000; j++) { a[n % 100] ^= 0x5a; memcpy(b, a, 100); for (i = 0; i < 100; i += 4) if (*(unsigned *)(a + i) != *(unsigned *)(b + i)) { mal++; break; } } return mal;
    case 2: { uint64_t t = mach_absolute_time(), u; for (i = 0; i < 20000; i++) { u = mach_absolute_time(); mal += u < t || u - t > 333306900; t = u; } return mal; }
    case 3: for (i = 0; i < 128; i++) vi[i] = i * 0x01010101u + n; giraVMX(vi, vo, 100000, 0xffffffffu); for (i = 0; i < 128; i++) mal += vi[i] != vo[i]; return mal;
    default: a[n % 262144] ^= 0x5a; memcpy(b + n % 16, a, 262144); return memcmp(b + n % 16, a, 262144) != 0;
  }
}
static void *hilo(void *x) {
  pthread_t yo = pthread_self(), k; struct timeval t0, t1; stack_t p;
  p.ss_sp = malloc(262144); p.ss_size = 262144; p.ss_flags = 0; sigaltstack(&p, 0);
  if (previo) { unsigned vi[132] __attribute__((aligned(16))), vo[132] __attribute__((aligned(16))); memset(vi, 1, sizeof vi); giraVMX(vi, vo, 10, 0xffffffffu); }
  vueltas = malas = senales = 0; fin = 0; pthread_create(&k, 0, avisa, &yo); gettimeofday(&t0, 0);
  do { malas += prueba(que, vueltas++) != 0; gettimeofday(&t1, 0); } while ((t1.tv_sec - t0.tv_sec) * 1000000L + t1.tv_usec - t0.tv_usec < seg * 1000000L);
  fin = 1; pthread_join(k, 0); return 0;
}
int main(int c, char **v) {
  static const struct { const char *n; int f; } F[] = {{"sencilla", 0}, {"ONSTACK", SA_ONSTACK}, {"SIGINFO", SA_SIGINFO}, {"SIGINFO|ONSTACK", SA_SIGINFO | SA_ONSTACK}, {"SIGINFO|64REGSET", SA_SIGINFO | 0x200}, {"SIGINFO|ONSTACK|64REGSET", SA_SIGINFO | SA_ONSTACK | 0x200}};
  static const char *Q[] = {"64 bits", "memcpy 100", "reloj", "v0-v31", "memcpy 256K"}; int f, i; pthread_t h; if (c > 1) seg = atoi(v[1]);
  for (i = 0; i < (int)sizeof a; i++) a[i] = i * 31 + (i >> 8);
  printf("Casillas: vueltas con error / vueltas (señales)\n%-26s %-8s %-9s", "opciones", "AltiVec", "manejador"); for (i = 0; i < 5; i++) printf(" %-22s", Q[i]); puts("");
  for (f = 0; f < 6; f++) for (previo = 0; previo < 2; previo++) for (usa = 0; usa < 2; usa++) {
    struct sigaction sa; memset(&sa, 0, sizeof sa); sa.sa_flags = SA_RESTART | F[f].f; if (F[f].f & SA_SIGINFO) sa.sa_sigaction = m1; else sa.sa_handler = m0; sigaction(SIGPROF, &sa, 0);
    printf("%-26s %-8s %-9s", F[f].n, previo ? "usado" : "no", usa ? "memcpy" : "vacio");
    for (que = 0; que < 5; que++) { char z[60]; pthread_create(&h, 0, hilo, 0); pthread_join(h, 0); usleep(2000); sprintf(z, "%s%ld/%ld (%ld)", malas ? "MAL " : "", malas, vueltas, senales); printf(" %-22s", z); fflush(stdout); }
    puts("");
  }
  return 0;
}
