/* Qué se estropea según qué se interrumpe y qué hace el manejador de la señal. Señales SA_SIGINFO|SA_ONSTACK con pthread_kill, como el perfilador de V8.
   senales-matriz [segundos por casilla] */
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
static unsigned char a[262144 + 64] __attribute__((aligned(16))), b[262144 + 64] __attribute__((aligned(16))), h1[4096] __attribute__((aligned(16))), h2[4096] __attribute__((aligned(16)));
static semaphore_t sem; static volatile int fin, todofin; static volatile long senales; static int caso; static volatile uint64_t hora; static volatile double d = 1.5;
static void maneja(int s, siginfo_t *i, void *c) {
  senales++;
  if (caso == 1 || caso == 5) memcpy(h2, h1, 2100);
  if (caso == 2 || caso == 5) semaphore_signal(sem);
  if (caso == 3 || caso == 5) hora = mach_absolute_time();
  if (caso == 4 || caso == 5) { int k; for (k = 0; k < 20; k++) d = d * 0.99 + 0.5; }
}
static void *come(void *x) { while (!todofin) semaphore_wait(sem); return 0; }
static void *avisa(void *h) { while (!fin) { pthread_kill(*(pthread_t *)h, SIGPROF); usleep(300); } return 0; }
static long prueba(int q, long n) {
  static unsigned vi[128] __attribute__((aligned(16))), vo[132] __attribute__((aligned(16))); unsigned i, m; long mal = 0;
  switch (q) {
    case 0: case 1: m = q ? 0xffffffffu : 0; for (i = 0; i < 128; i++) vi[i] = i * 0x01010101u + n; giraVMX(vi, vo, 100000, m); if (q) for (i = 0; i < 128; i++) mal += vi[i] != vo[i]; return mal + (vo[128] != m);
    case 2: case 3: { unsigned l = q == 2 ? 262144 : 100, r = q == 2 ? 1 : 2000; while (r--) { a[n % l] ^= 0x5a; memcpy(b + (q == 2 ? n % 16 : 0), a, l); for (i = 0; i < l; i += 4) if (*(unsigned *)(a + i) != *(unsigned *)(b + (q == 2 ? n % 16 : 0) + i)) { mal++; break; } } return mal; }
    case 4: { memset(b, n | 1, 262144); for (i = 0; i < 262144; i++) if (b[i] != (unsigned char)(n | 1)) return 1; return 0; }
    default: { uint64_t t = mach_absolute_time(), u; for (i = 0; i < 20000; i++) { u = mach_absolute_time(); mal += u < t || u - t > 333306900; t = u; } return mal; }
  }
}
int main(int c, char **v) {
  static const char *H[] = {"vacío", "memcpy", "semáforo", "reloj", "coma flotante", "todo"}, *Q[] = {"VRSAVE=0", "v0-v31", "memcpy 256K", "memcpy 100", "memset 256K", "reloj"};
  int seg = c > 1 ? atoi(v[1]) : 2, q, total = 0; unsigned i; pthread_t yo = pthread_self(), k, s; struct sigaction sa; memset(&sa, 0, sizeof sa);
  for (i = 0; i < sizeof a; i++) a[i] = i * 31 + (i >> 8);
  semaphore_create(mach_task_self(), &sem, SYNC_POLICY_FIFO, 0); pthread_create(&s, 0, come, 0); sa.sa_flags = SA_RESTART | SA_SIGINFO | SA_ONSTACK; sa.sa_sigaction = maneja; sigaction(SIGPROF, &sa, 0);
  for (caso = 0; caso < 6; caso++) for (q = 0; q < 6; q++) {
    struct timeval t0, t1; long n = 0, mal = 0; fin = 0; senales = 0; pthread_create(&k, 0, avisa, &yo); gettimeofday(&t0, 0);
    do { mal += prueba(q, n++) != 0; gettimeofday(&t1, 0); } while (t1.tv_sec - t0.tv_sec < seg);
    fin = 1; pthread_join(k, 0); printf("manejador %-14s se interrumpe %-12s %7ld vueltas %6ld señales %6ld MAL\n", H[caso], Q[q], n, senales, mal); fflush(stdout); total += mal != 0;
  }
  todofin = 1; semaphore_signal(sem); printf("RESULTADO: %d casillas mal\n", total); return total != 0;
}
