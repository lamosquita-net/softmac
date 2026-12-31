// Referencias __weak con muchos hilos: unos sueltan la última referencia mientras otros leen la débil. Con objetos nuestros, con
// objetos de CoreFoundation y con variables __weak que varios hilos cambian a la vez. Segundos de cada prueba: $1 (20).
#import <Foundation/Foundation.h>
#include <cstdio>
#include <cstdlib>
#include <libkern/OSAtomic.h>
#include <pthread.h>
#include <sys/time.h>
static volatile int32_t vivos, muertos_usados, leidas, nulas, vueltas; static int mal; static double segundos = 20;
static void mira(const char *que, long hay, long debe) { bool b = hay == debe; mal += !b; printf("%s %s: %ld (debe %ld)\n", b ? "BIEN " : "FALLO", que, hay, debe); }
static double ahora() { timeval t; gettimeofday(&t, 0); return t.tv_sec + t.tv_usec / 1e6; }
enum { SANO = 0x5a5a1234, MUERTO = 0x0badc0de };
@interface Cosa : NSObject { @public volatile int sello; } @end
@implementation Cosa
- (id)init { if ((self = [super init])) { sello = SANO; OSAtomicIncrement32(&vivos); } return self; }
- (void)dealloc { if (sello != SANO) OSAtomicIncrement32(&muertos_usados); sello = MUERTO; OSAtomicDecrement32(&vivos); }
@end
enum { SITIOS = 8 };
static __strong id fuerte[SITIOS]; static pthread_mutex_t cierre[SITIOS]; static __weak id debil[SITIOS]; static volatile bool para; static int modo;
static id nuevo(int i) {
  if (modo == 0) return [[Cosa alloc] init];
  switch (i % 4) { case 0: return [[NSMutableString alloc] initWithFormat:@"texto %d", i]; case 1: return [[NSMutableArray alloc] initWithObjects:@"a", [[Cosa alloc] init], nil];
    case 2: return [[NSMutableDictionary alloc] initWithObjectsAndKeys:[[Cosa alloc] init], @"k", nil]; default: return (__bridge_transfer id)CFDataCreateMutable(0, 0); }
}
static bool sana(id o) {
  if (modo == 0) return ((Cosa *)o)->sello == SANO;
  if ([o isKindOfClass:[NSString class]]) return [o hasPrefix:@"texto "];
  if ([o isKindOfClass:[NSArray class]]) return [o count] == 2 && ((Cosa *)[o objectAtIndex:1])->sello == SANO;
  if ([o isKindOfClass:[NSDictionary class]]) return ((Cosa *)[o objectForKey:@"k"])->sello == SANO;
  return [o length] == 0;
}
static void *escribe(void *x) { unsigned s = (unsigned)(long)x + 1; while (!para) @autoreleasepool { for (int k = 0; k < 50; k++) { int i = rand_r(&s) % SITIOS; id n = nuevo(rand_r(&s)), v; debil[i] = n;
  pthread_mutex_lock(&cierre[i]); v = fuerte[i]; fuerte[i] = n; pthread_mutex_unlock(&cierre[i]); n = nil; v = nil; OSAtomicIncrement32(&vueltas); } } return 0; }
static void *lee(void *x) { unsigned s = (unsigned)(long)x + 77; int l = 0, z = 0; while (!para) @autoreleasepool { for (int k = 0; k < 50; k++) { int i = rand_r(&s) % SITIOS; __strong id o = debil[i];
  if (!o) { z++; continue; } l++; if (!sana(o)) OSAtomicIncrement32(&muertos_usados); if (k % 7 == 0) { __weak id otra = o; __strong id p = otra; if (p != o) OSAtomicIncrement32(&muertos_usados); } } }
  OSAtomicAdd32(l, &leidas); OSAtomicAdd32(z, &nulas); return 0; }
int main(int c, char **v) {
  if (c > 1) segundos = atof(v[1]); for (int i = 0; i < SITIOS; i++) pthread_mutex_init(&cierre[i], 0);
  for (modo = 0; modo < 2; modo++) {
    para = false; leidas = nulas = vueltas = 0; printf("== %s\n", modo ? "objetos de CoreFoundation" : "objetos nuestros"); fflush(stdout);
    pthread_t h[12]; for (long i = 0; i < 12; i++) pthread_create(&h[i], 0, i % 2 ? escribe : lee, (void *)i);
    double fin = ahora() + segundos; while (ahora() < fin) usleep(50000); para = true; for (auto t : h) pthread_join(t, 0);
    @autoreleasepool { for (auto &f : fuerte) f = nil; }
    int n = 0; for (auto &d : debil) { __strong id o = d; n += o != nil; }
    mira("objetos muertos leidos", muertos_usados, 0); mira("sin liberar", vivos, 0); mira("debiles sin poner a nil", n, 0);
    printf("dato: %d creados, %d lecturas con objeto, %d con nil\n", (int)vueltas, (int)leidas, (int)nulas); mal += leidas < 1000 || nulas < 1 || vueltas < 1000;
  }
  printf("RESULTADO: %s\n", mal ? "FALLO" : "BIEN"); return mal != 0;
}
