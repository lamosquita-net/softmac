/* ¿Conserva Leopard los 64 bits de los registros en un proceso de 32 bits, con señales y cambios de proceso?
   Uso: ./senales970 segundos [modo]. Modo 0: manejador sencillo; 1: SA_SIGINFO; 2: SA_SIGINFO | SA_64REGSET. Un temporizador interrumpe el bucle y el manejador ensucia los registros; otros hilos compiten por la CPU.
   Ojo: aquí nadie usa AltiVec, y sin AltiVec el modo 1 no falla. La prueba completa es senales-contexto.c. */
#include <pthread.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/time.h>
#include <sys/ucontext.h>
typedef unsigned long long u64;
static volatile sig_atomic_t senales; static volatile int fin;
static void *volatile pc32, *volatile pc64;
static void maneja(int s) {
  senales++;
  asm volatile("li r0,-1\n sldi r0,r0,13\n li r5,-1\n li r6,-1\n li r7,-1\n li r8,-1\n li r9,-1\n li r10,-1\n li r11,-1\n sldi r5,r5,13\n sldi r6,r6,14" ::: "r0", "r5", "r6", "r7", "r8", "r9", "r10", "r11");
}
static void maneja1(int s, siginfo_t *i, void *c) { pc32 = (void *)((ucontext_t *)c)->uc_mcontext->__ss.__srr0; maneja(s); }
static void maneja2(int s, siginfo_t *i, void *c) { pc64 = (void *)(unsigned)((ucontext64_t *)c)->uc_mcontext64->__ss.__srr0; maneja(s); }
/* Carga seis registros de 64 bits (r5 a r9 y r0, que usa V8; r10 se probó antes), gira n vueltas sin tocar memoria y los guarda. */
static void gira(u64 *v, unsigned n) {
  asm volatile("ld r5,0(%0)\n ld r6,8(%0)\n ld r7,16(%0)\n ld r8,24(%0)\n ld r9,32(%0)\n ld r0,40(%0)\n mtctr %1\n"
               "1: addi r5,r5,0\n xor r6,r6,r7\n xor r6,r6,r7\n bdnz 1b\n"
               "std r5,48(%0)\n std r6,56(%0)\n std r7,64(%0)\n std r8,72(%0)\n std r9,80(%0)\n std r0,88(%0)"
               :: "b"(v), "r"(n) : "r5", "r6", "r7", "r8", "r9", "r0", "ctr", "memory");
}
struct r { long vueltas, malas; u64 primera[2]; };
static void *hilo(void *p) {
  struct r *r = p; u64 v[12] __attribute__((aligned(16))); unsigned k = (unsigned)(size_t)p; int i;
  while (!fin) {
    for (i = 0; i < 6; i++) { k = k * 1664525u + 1013904223u; v[i] = (u64)k << 32; k = k * 1664525u + 1013904223u; v[i] |= k; }
    gira(v, 200000); r->vueltas++;
    for (i = 0; i < 6; i++) if (v[i] != v[i + 6]) { if (!r->malas++) { r->primera[0] = v[i]; r->primera[1] = v[i + 6]; } }
  }
  return 0;
}
int main(int c, char **a) {
  int s = c > 1 ? atoi(a[1]) : 10, modo = c > 2 ? atoi(a[2]) : 0, conSenales, h, malasTotal = 0;
  for (conSenales = 0; conSenales < 2; conSenales++) for (h = 1; h <= 8; h *= 8) {
    struct r r[8]; pthread_t t[8]; int i; long v = 0, m = 0; struct itimerval it; struct timespec ts = {0, 50000000};
    struct timeval t0, t1; memset(r, 0, sizeof r); fin = 0; senales = 0;
    struct sigaction sa; memset(&sa, 0, sizeof sa); sa.sa_handler = maneja; sa.sa_flags = SA_RESTART | (modo ? SA_SIGINFO : 0) | (modo == 2 ? SA_64REGSET : 0);
    if (modo) sa.sa_sigaction = modo == 1 ? maneja1 : maneja2;
    sigaction(SIGALRM, &sa, 0); sigaction(SIGPROF, &sa, 0);
    memset(&it, 0, sizeof it); if (conSenales) it.it_interval.tv_usec = it.it_value.tv_usec = 500;
    for (i = 0; i < h; i++) pthread_create(&t[i], 0, hilo, &r[i]);
    setitimer(ITIMER_REAL, &it, 0); setitimer(ITIMER_PROF, &it, 0);
    gettimeofday(&t0, 0); do { nanosleep(&ts, 0);
      if (conSenales) for (i = 0; i < h; i++) pthread_kill(t[i], SIGALRM);
      gettimeofday(&t1, 0); } while (t1.tv_sec - t0.tv_sec < s);
    memset(&it, 0, sizeof it); setitimer(ITIMER_REAL, &it, 0); setitimer(ITIMER_PROF, &it, 0); fin = 1;
    for (i = 0; i < h; i++) { pthread_join(t[i], 0); v += r[i].vueltas; m += r[i].malas; if (r[i].malas) printf("  hilo %d: era %016llx, sale %016llx\n", i, r[i].primera[0], r[i].primera[1]); }
    printf("%d hilos, %s: %ld vueltas, %d señales, %ld registros estropeados\n", h, conSenales ? "con señales" : "sin señales", v, (int)senales, m); fflush(stdout);
    malasTotal += m != 0;
  }
  printf("gira en %p; última interrupción en: %p (32), %p (64)\n", (void *)gira, pc32, pc64);
  puts(malasTotal ? "RESULTADO: se pierden bits" : "RESULTADO: los 64 bits se conservan"); return malasTotal != 0;
}
