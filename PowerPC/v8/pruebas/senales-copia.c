/* Se estropea memcpy (Altivec, en la commpage) cuando lo interrumpe una senal? copia SEGUNDOS
   manejador: 0 vacio; 1 hace un memcpy; 2 ensucia v0-v31. reparto: setitimer o pthread_kill desde otro hilo cada ms. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <signal.h>
#include <pthread.h>
#include <unistd.h>
#include <sys/time.h>
#include <altivec.h>
#define N 257232
static volatile int modo, sigue; static volatile unsigned long sen; static char ha[4096], hb[4096]; static pthread_t yo;
static void ensucia(void) {
  asm volatile("mfspr r11,256\n li r12,-1\n mtspr 256,r12\n vspltisb v0,-3\n vspltisb v1,-3\n vspltisb v2,-3\n vspltisb v3,-3\n vspltisb v4,-3\n vspltisb v5,-3\n vspltisb v6,-3\n vspltisb v7,-3\n vspltisb v8,-3\n vspltisb v9,-3\n vspltisb v10,-3\n vspltisb v11,-3\n vspltisb v12,-3\n vspltisb v13,-3\n vspltisb v14,-3\n vspltisb v15,-3\n vspltisb v16,-3\n vspltisb v17,-3\n vspltisb v18,-3\n vspltisb v19,-3\n mtspr 256,r11\n" : : : "r11", "r12");
}
static void h(int s, siginfo_t *i, void *c) { sen++; if (modo == 1) memcpy(hb, ha, sizeof ha); if (modo == 2) ensucia(); }
static void *hilo(void *x) { while (sigue) { usleep(1000); pthread_kill(yo, SIGPROF); } return 0; }
int main(int c, char **v) {
  int seg = c > 1 ? atoi(v[1]) : 4, r, f; char *a = malloc(N + 64), *b = malloc(N + 64); long i; yo = pthread_self(); memset(ha, 0xfd, sizeof ha);
  for (i = 0; i < N + 64; i++) a[i] = (char)(i * 31 + (i >> 8) * 7 + 1);
  for (f = 0; f < 4; f++) for (r = 0; r < 2; r++) for (modo = 0; modo < 3; modo++) {
    struct sigaction s; struct itimerval t = {{0, 1000}, {0, 1000}}, z = {{0, 0}, {0, 0}}; pthread_t p; unsigned long vu = 0, mal = 0, bytes = 0; long pr = -1; int des = (f & 2) ? 5 : 0;
    memset(&s, 0, sizeof s); s.sa_sigaction = h; s.sa_flags = SA_RESTART | ((f & 1) ? SA_SIGINFO : 0); sigaction(SIGPROF, &s, 0); sen = 0; sigue = 1;
    if (r) pthread_create(&p, 0, hilo, 0); else setitimer(ITIMER_PROF, &t, 0);
    time_t fin = time(0) + seg;
    while (time(0) < fin) { memset(b, 0x11, N + 64); memcpy(b + 8, a + des, N); vu++; if (memcmp(b + 8, a + des, N)) { mal++; for (i = 0; i < N; i++) if (b[8 + i] != a[des + i]) { bytes++; if (pr < 0) pr = i; } if (mal == 1) { i = pr & ~15; int k; printf("   primer fallo en %ld:", pr); for (k = 0; k < 32; k++) printf(" %02x", (unsigned char)b[8 + pr + k]); printf("\n"); } } }
    sigue = 0; if (r) pthread_join(p, 0); else setitimer(ITIMER_PROF, &z, 0); usleep(5000);
    printf("%s%s, %s, manejador %s: %lu copias, %lu senales, %lu copias mal, %lu bytes\n", (f & 1) ? "SA_SIGINFO" : "sencillo", des ? " desalineado" : "", r ? "pthread_kill" : "setitimer", modo == 0 ? "vacio" : modo == 1 ? "con memcpy" : "ensucia v0-v19", vu, sen, mal, bytes); fflush(stdout);
  }
  return 0;
}
