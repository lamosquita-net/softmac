// La carrera de las __weak que se veía pocas veces en «hilos»: el hilo A suelta la última referencia; R lo recupera por la débil antes de que A
// cierre la tabla, y S quita esa débil. A no encontraba ya la débil y destruía el objeto con R usándolo. Aquí se fuerza el orden: «Lenta» duerme
// dentro de -retain, con la tabla cerrada, y los otros tres esperan en fila. Se compila SIN ARC y se llama a la biblioteca a mano.
#import <Foundation/Foundation.h>
#include <cstdio>
#include <libkern/OSAtomic.h>
#include <pthread.h>
#include <unistd.h>
extern "C" { id objc_initWeak(id *, id); void objc_destroyWeak(id *); id objc_loadWeakRetained(id *); }
static volatile int32_t muertas; static volatile bool dormir;
@interface Cosa : NSObject @end
@implementation Cosa
- (void)dealloc { OSAtomicIncrement32(&muertas); [super dealloc]; }
@end
@interface Lenta : NSObject @end
@implementation Lenta
- (id)retain { if (dormir) usleep(400000); return [super retain]; }
@end
static unsigned tabla(id p) { unsigned long v = (unsigned long)p >> 4; return (unsigned)(v ^ (v >> 7) ^ (v >> 15)) % 64; }   // la de arc.m
static id objeto, cogido, lenta, debil_objeto, debil_lenta;
static void *cierra(void *) { NSAutoreleasePool *p = [NSAutoreleasePool new]; [objc_loadWeakRetained(&debil_lenta) release]; [p drain]; return 0; }
static void *recupera(void *) { NSAutoreleasePool *p = [NSAutoreleasePool new]; usleep(100000); cogido = objc_loadWeakRetained(&debil_objeto); [p drain]; return 0; }
static void *quita(void *) { NSAutoreleasePool *p = [NSAutoreleasePool new]; usleep(200000); objc_destroyWeak(&debil_objeto); [p drain]; return 0; }
static void *suelta(void *) { NSAutoreleasePool *p = [NSAutoreleasePool new]; usleep(300000); [objeto release]; [p drain]; return 0; }
int main() {
  [[NSThread new] start]; int mal = 0;
  for (int cf = 0; cf < 2; cf++) { int bien = 0, destruido = 0, perdido = 0, sin = 0;
    for (int n = 0; n < 10; n++) { NSAutoreleasePool *p = [NSAutoreleasePool new]; id otras[2000]; int k = 0; muertas = 0; cogido = nil; dormir = false;
      if (cf) { Cosa *c = [Cosa new]; objeto = [[NSMutableArray alloc] initWithObjects:c, nil]; [c release]; } else objeto = [Cosa new];
      while (k < 2000 && tabla(lenta = [Lenta new]) != tabla(objeto)) otras[k++] = lenta;
      objc_initWeak(&debil_objeto, objeto); objc_initWeak(&debil_lenta, lenta); dormir = true;
      pthread_t h[4]; void *(*f[4])(void *) = {cierra, recupera, quita, suelta}; for (int i = 0; i < 4; i++) pthread_create(&h[i], 0, f[i], 0); for (auto t : h) pthread_join(t, 0);
      dormir = false; if (!cogido) sin++; else if (muertas) destruido++; else { [cogido release]; if (muertas == 1) bien++; else perdido++; }
      objc_destroyWeak(&debil_lenta); [lenta release]; while (k) [otras[--k] release]; [p drain]; }
    printf("%s %s: %d bien, %d destruidos mientras se usaban, %d sin liberar, %d sin llegar a la carrera\n", bien >= 5 && !destruido && !perdido ? "BIEN " : "FALLO", cf ? "objeto de CoreFoundation" : "objeto nuestro", bien, destruido, perdido, sin); mal += !(bien >= 5 && !destruido && !perdido); }
  printf("RESULTADO: %s\n", mal ? "FALLO" : "BIEN"); return mal != 0; }
