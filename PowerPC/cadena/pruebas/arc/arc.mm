// ARC con el entorno Objective-C antiguo de 32 bits. Se compila con ARC; la biblioteca que falta en 10.5 es ../../arc/arc.m.
#import <Foundation/Foundation.h>
#include <cstdio>
#include <stdexcept>
#include <vector>
static int vivos, mal;
static void mira(const char *que, long hay, long debe) { bool b = hay == debe; mal += !b; printf("%s %s: %ld (debe %ld)\n", b ? "BIEN " : "FALLO", que, hay, debe); }

@interface Cosa : NSObject { @public int n; } + (Cosa *)con:(int)n; - (id)copiaNueva; @end
@implementation Cosa
- (id)init { if ((self = [super init])) vivos++; return self; }
+ (Cosa *)con:(int)n { Cosa *c = [[Cosa alloc] init]; c->n = n; return c; }
- (id)copiaNueva { return [Cosa con:n + 1]; }
- (void)dealloc { vivos--; }
@end

struct Par { Cosa *a; std::vector<Cosa *> v; };
@interface Caja : NSObject { @public Cosa *fuerte; Par par; __weak Cosa *debil; __unsafe_unretained Cosa *suelta; Cosa *_prop; }
@property(nonatomic, strong) Cosa *prop; @end
@implementation Caja @synthesize prop = _prop; @end
@interface CajaHija : Caja { @public Cosa *otra; } @end
@implementation CajaHija @end

__attribute__((noinline)) static Cosa *devuelve(int n) { return [Cosa con:n]; }
__attribute__((noinline)) static void lanza_objc() { Cosa *c __attribute__((objc_precise_lifetime)) = devuelve(1); [NSException raise:@"prueba" format:@"%d", c->n]; }
__attribute__((noinline)) static void lanza_cpp() { Cosa *c __attribute__((objc_precise_lifetime)) = devuelve(2); throw std::runtime_error(c->n == 2 ? "dos" : "?"); }

int main() {
  @autoreleasepool { Cosa *c = devuelve(7); Cosa *d = [c copiaNueva]; mira("valores", c->n * 10 + d->n, 78); }
  mira("locales liberados", vivos, 0);
  @autoreleasepool {
    CajaHija *h = [[CajaHija alloc] init];
    // El «pool» de dentro: sin el atajo de los sistemas modernos, lo que devuelve una función sigue vivo hasta que se vacía.
    @autoreleasepool { h->fuerte = devuelve(1); h->otra = devuelve(2); h.prop = devuelve(3); h->par.a = devuelve(4);
    for (int i = 0; i < 50; i++) h->par.v.push_back(devuelve(i)); }
    h->suelta = h->fuerte; h->debil = h->otra;
    mira("dentro de la caja", vivos, 54);
    @autoreleasepool { h.prop = devuelve(5); h->fuerte = nil; }
    mira("al cambiar", vivos, 53);
  }
  mira("ivars liberadas (.cxx_destruct)", vivos, 0);
  @autoreleasepool {
    Caja *k = [[Caja alloc] init];
    @autoreleasepool { Cosa *c __attribute__((objc_precise_lifetime)) = devuelve(9); k->debil = c; Cosa *x = k->debil; mira("debil viva", x ? x->n : -1, 9); }
    mira("debil a nil", k->debil == nil, 1);
  }
  @autoreleasepool { std::vector<Par> v; for (int i = 0; i < 100; i++) { Par p; p.a = devuelve(i); p.v.push_back(p.a); v.push_back(p); } v.erase(v.begin(), v.begin() + 40); mira("structs de C++", vivos >= 60, 1); }
  mira("structs liberados", vivos, 0);
  int cogidas = 0;
  @autoreleasepool { for (int i = 0; i < 20; i++) { @try { lanza_objc(); } @catch (NSException *e) { cogidas += [[e reason] intValue]; } @finally { cogidas += 100; } } }
  mira("@try", cogidas, 2020);
  printf("dato: objetos sin liberar tras 20 @throw: %d\n", vivos); int antes = vivos;
  @autoreleasepool { for (int i = 0; i < 20; i++) { try { lanza_cpp(); } catch (const std::exception &e) { cogidas += e.what()[0] == 'd'; } } }
  mira("try de C++", cogidas, 2040); mira("liberados tras throw de C++", vivos - antes, 0);
  @autoreleasepool { NSString *s = [[NSString alloc] initWithFormat:@"%d", 123456]; CFStringRef c = (__bridge_retained CFStringRef)s; s = nil; NSString *t = (__bridge_transfer NSString *)c; mira("puentes con CF", [t intValue], 123456); }
  for (int i = 0; i < 200000; i++) @autoreleasepool { Cosa *c = devuelve(i); cogidas ^= [c copiaNueva] != nil; }
  mira("200.000 vueltas", vivos - antes, 0);
  printf("RESULTADO: %s\n", mal ? "FALLO" : "BIEN");
  return mal != 0;
}
