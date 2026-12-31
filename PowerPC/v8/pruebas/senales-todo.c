/* ¿Devuelve Leopard TODOS los registros, y los 224 bytes de debajo de la pila, tras una señal? Señales con pthread_kill desde otro hilo, como el perfilador de V8.
   senales-todo [segundos]. Prueba el manejador sencillo, SA_SIGINFO y SA_SIGINFO | SA_ONSTACK sin y con pila aparte. */
#include <pthread.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/time.h>
#include <unistd.h>
#define S(x) #x
#define X(x) S(x)
/* Memoria de gira: 0-31 r0-r31 (r1 no), 32 CR, 33 XER, 34 LR, 36-99 f0-f31, 100-155 zona bajo la pila. */
#define N 156
void gira(const unsigned *in, unsigned *out, unsigned n);
#define T13(o) o(13) o(14) o(15) o(16) o(17) o(18) o(19) o(20) o(21) o(22) o(23) o(24) o(25) o(26) o(27) o(28) o(29) o(30) o(31)
#define T4(o) o(4) o(5) o(6) o(7) o(8) o(9) o(10) o(11) o(12)
#define F14(o) o(14) o(15) o(16) o(17) o(18) T18(o)
#define T18(o) o(19) o(20) o(21) o(22) o(23) o(24) o(25) o(26) o(27) o(28) o(29) o(30) o(31)
#define F0(o) o(0) o(1) o(2) o(3) o(4) o(5) o(6) o(7) o(8) o(9) o(10) o(11) o(12) o(13)
#define GG(n) "stw r" #n ",64+4*" #n "(r1)\n"
#define CG(n) "lwz r" #n ",64+4*" #n "(r1)\n"
#define GF(n) "stfd f" #n ",192+8*" #n "(r1)\n"
#define CF(n) "lfd f" #n ",192+8*" #n "(r1)\n"
#define EG(n) "lwz r" #n ",4*" #n "(r3)\n"
#define SG(n) "stw r" #n ",512+4*" #n "(r1)\n"
#define EF(n) "lfd f" #n ",144+8*" #n "(r3)\n"
#define SF(n) "stfd f" #n ",656+8*" #n "(r1)\n"
asm(".text\n.align 2\n.globl _gira\n_gira:\nmflr r0\nstw r0,8(r1)\nmfcr r0\nstw r0,4(r1)\nstwu r1,-1536(r1)\n" T13(GG) F14(GF) "stw r4,56(r1)\nmtctr r5\n"
    F0(EF) F14(EF) "lwz r0,128(r3)\nmtcrf 0xff,r0\nlwz r0,132(r3)\nmtxer r0\nlwz r0,136(r3)\nmtlr r0\n"
    "li r6,56\naddi r7,r3,396\naddi r8,r1,-228\nmfctr r9\nmtctr r6\n1: lwzu r0,4(r7)\nstwu r0,4(r8)\nbdnz 1b\nmtctr r9\n"
    "lwz r0,0(r3)\nlwz r2,8(r3)\n" T4(EG) T13(EG) "lwz r3,12(r3)\n"
    "2: bdnz 2b\n"
    "stw r0,512(r1)\nstw r2,520(r1)\nstw r3,524(r1)\n" T4(SG) T13(SG) F0(SF) F14(SF) "mfcr r0\nstw r0,640(r1)\nmfxer r0\nstw r0,644(r1)\nmflr r0\nstw r0,648(r1)\n"
    "li r6,56\nmtctr r6\naddi r7,r1,-228\naddi r8,r1,908\n3: lwzu r0,4(r7)\nstwu r0,4(r8)\nbdnz 3b\n"
    "li r6,156\nmtctr r6\naddi r7,r1,508\nlwz r8,56(r1)\naddi r8,r8,-4\n4: lwzu r0,4(r7)\nstwu r0,4(r8)\nbdnz 4b\n"
    T13(CG) F14(CF) "addi r1,r1,1536\nlwz r0,4(r1)\nmtcrf 0xff,r0\nlwz r0,8(r1)\nmtlr r0\nblr\n");
static volatile long senales; static volatile int fin; static volatile double d = 1.5;
static __attribute__((noinline)) int hondo(int n) { volatile char b[700]; memset((void *)b, 0, sizeof b); return n ? hondo(n - 1) + b[n] : b[0]; }
static void ensucia(void) {
  int i; senales++; for (i = 0; i < 20; i++) d = d * 1.01 + 0.5; hondo(5);
  asm volatile("li r0,0\nli r2,0\nli r3,0\nli r4,0\nli r5,0\nli r6,0\nli r7,0\nli r8,0\nli r9,0\nli r10,0\nli r11,0\nli r12,0\nmtctr r0\nmtcrf 0xff,r0\nmtxer r0\n"
               "fsub f0,f0,f0\nfmr f1,f0\nfmr f2,f0\nfmr f3,f0\nfmr f4,f0\nfmr f5,f0\nfmr f6,f0\nfmr f7,f0\nfmr f8,f0\nfmr f9,f0\nfmr f10,f0\nfmr f11,f0\nfmr f12,f0\nfmr f13,f0"
               ::: "r0", "r2", "r3", "r4", "r5", "r6", "r7", "r8", "r9", "r10", "r11", "r12", "ctr", "cr0", "cr1", "cr2", "cr3", "cr4", "cr5", "cr6", "cr7", "xer",
               "fr0", "fr1", "fr2", "fr3", "fr4", "fr5", "fr6", "fr7", "fr8", "fr9", "fr10", "fr11", "fr12", "fr13");
}
static void m0(int s) { ensucia(); }
static void m1(int s, siginfo_t *i, void *c) { ensucia(); }
static void *avisa(void *h) { while (!fin) { pthread_kill(*(pthread_t *)h, SIGPROF); usleep(500); } return 0; }
int main(int c, char **v) {
  static const char *q[] = {"sencillo", "SA_SIGINFO", "SA_SIGINFO|SA_ONSTACK sin pila aparte", "SA_SIGINFO|SA_ONSTACK con pila aparte"};
  static unsigned in[N] __attribute__((aligned(8))), out[N] __attribute__((aligned(8))); int seg = c > 1 ? atoi(v[1]) : 5, m, i, total = 0; pthread_t yo = pthread_self(), k;
  for (m = 0; m < 4; m++) {
    struct sigaction s; struct timeval t0, t1; long n = 0, mal[N], suma = 0; memset(mal, 0, sizeof mal); memset(&s, 0, sizeof s);
    s.sa_flags = SA_RESTART | (m ? SA_SIGINFO : 0) | (m > 1 ? SA_ONSTACK : 0); if (m) s.sa_sigaction = m1; else s.sa_handler = m0;
    if (m == 3) { stack_t p; p.ss_sp = malloc(262144); p.ss_size = 262144; p.ss_flags = 0; if (sigaltstack(&p, 0)) perror("sigaltstack"); }
    sigaction(SIGPROF, &s, 0); senales = 0; fin = 0; pthread_create(&k, 0, avisa, &yo); gettimeofday(&t0, 0);
    do {
      for (i = 0; i < N; i++) in[i] = (0x40000000u + i * 0x00101010u + n * 7) | 1; in[33] = 0x20000000;
      gira(in, out, 100000); n++;
      for (i = 0; i < N; i++) if (i != 1 && i != 35 && in[i] != out[i]) { if (mal[i]++ < 2) printf("  %s[%d]: era %08x, sale %08x\n", i < 32 ? "r" : i < 35 ? "cr/xer/lr" : i < 100 ? "f (mitad)" : "bajo la pila", i, in[i], out[i]); suma++; }
      gettimeofday(&t1, 0);
    } while (t1.tv_sec - t0.tv_sec < seg);
    fin = 1; pthread_join(k, 0); printf("%s: %ld vueltas, %ld señales, %ld valores estropeados\n", q[m], n, senales, suma); fflush(stdout); total += suma != 0;
  }
  puts(total ? "RESULTADO: MAL" : "RESULTADO: todo se conserva"); return total;
}
