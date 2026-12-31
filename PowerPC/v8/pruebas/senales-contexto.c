/* 1) ¿Recibe el contexto (pc, sp) un manejador instalado sin SA_SIGINFO? 2) ¿Qué hace que SA_SIGINFO pierda la mitad alta: la pila de señales, AltiVec, el hilo?
   senales-contexto sencilla|siginfo altstack(0|1) altivec(0|1) hilo(0 principal|1 nuevo) */
#include <pthread.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/time.h>
#include <sys/ucontext.h>
#include <unistd.h>
static __attribute__((noinline)) void gira64(unsigned long long *v, unsigned n) {
  asm volatile(".machine ppc970\nld r5,0(%0)\n ld r6,8(%0)\n ld r7,16(%0)\n ld r8,24(%0)\n ld r9,32(%0)\n ld r0,40(%0)\n mtctr %1\n.globl _bucle\n_bucle: bdnz _bucle\n"
               "std r5,48(%0)\n std r6,56(%0)\n std r7,64(%0)\n std r8,72(%0)\n std r9,80(%0)\n std r0,88(%0)"
               :: "b"(v), "r"(n) : "r5", "r6", "r7", "r8", "r9", "r0", "ctr", "memory");
}
extern char bucle[]; static char *pila; static volatile int fin; static int alt, av, sig;
static volatile long senales, sinctx, dentro, spbien, es64, tam;
static void m(int s, siginfo_t *i, void *c) {
  ucontext_t *u = c; char aqui; senales++;
  if ((unsigned)(size_t)c < 0x1000 || ((unsigned)(size_t)c & 3) || (size_t)c - (size_t)&aqui > 65536) { sinctx++; return; }   /* el contexto está en la pila, justo encima */
  if (!u->uc_mcontext || (size_t)u->uc_mcontext - (size_t)&aqui > 65536) { sinctx++; return; }
  tam = u->uc_mcsize; unsigned pc = u->uc_mcontext->__ss.__srr0, sp = u->uc_mcontext->__ss.__r1;
  _STRUCT_MCONTEXT64 *g = (void *)u->uc_mcontext;
  if (tam == sizeof *g || tam == sizeof *g - sizeof g->__vs) { es64++; pc = g->__ss.__srr0; sp = g->__ss.__r1; }
  dentro += pc == (unsigned)(size_t)bucle; spbien += (size_t)(pila - (char *)(size_t)sp) < 4096;
}
static void *avisa(void *h) { while (!fin) { pthread_kill(*(pthread_t *)h, SIGPROF); usleep(500); } return 0; }
static void *trabaja(void *x) {
  pthread_t yo = pthread_self(), k; struct timeval t0, t1; long n = 0, mal = 0; int i; unsigned long long r[12] __attribute__((aligned(16))); char fondo[16]; pila = fondo + 2048;
  if (alt) { stack_t p; p.ss_sp = malloc(262144); p.ss_size = 262144; p.ss_flags = 0; sigaltstack(&p, 0); }
  if (av) { unsigned v[8] __attribute__((aligned(16))) = {1}; asm volatile(".machine ppc970\nlvx v5,0,%0\nstvx v5,0,%1" :: "r"(v), "r"(v + 4) : "memory"); }
  pthread_create(&k, 0, avisa, &yo); gettimeofday(&t0, 0);
  do { for (i = 0; i < 6; i++) r[i] = (0x123456789abcdef1ull + n) * (i + 3); gira64(r, 100000); n++; for (i = 0; i < 6; i++) if (r[i] != r[i + 6]) { mal++; break; } gettimeofday(&t1, 0); } while (t1.tv_sec - t0.tv_sec < 2);
  fin = 1; pthread_join(k, 0);
  printf("%-8s altstack %d altivec %d hilo %d: %ld/%ld mal; %ld señales, %ld sin contexto, pc en el bucle %ld, sp en su sitio %ld, contexto de 64 bits %ld (tamaño %ld; 32: %d o %d, 64: %d o %d)\n", sig ? "siginfo" : "sencilla", alt, av, x != 0, mal, n, senales, sinctx, dentro, spbien, es64, tam, (int)sizeof(_STRUCT_MCONTEXT), (int)(sizeof(_STRUCT_MCONTEXT) - sizeof(_STRUCT_PPC_VECTOR_STATE)), (int)sizeof(_STRUCT_MCONTEXT64), (int)(sizeof(_STRUCT_MCONTEXT64) - sizeof(_STRUCT_PPC_VECTOR_STATE))); return 0;
}
int main(int c, char **v) {
  struct sigaction s; pthread_t h; if (c < 5) return 2; sig = v[1][1] == 'i'; alt = atoi(v[2]); av = atoi(v[3]); memset(&s, 0, sizeof s);
  s.sa_flags = SA_RESTART | (sig ? SA_SIGINFO : 0); if (sig) s.sa_sigaction = m; else s.sa_handler = (void (*)(int))m; sigaction(SIGPROF, &s, 0);
  if (atoi(v[4])) { pthread_create(&h, 0, trabaja, &h); pthread_join(h, 0); } else trabaja(0); return 0;
}
