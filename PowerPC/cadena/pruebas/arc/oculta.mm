// Lo que antes no compilaba en Leopard: variables fuera de @interface, propiedades automáticas, bloques, subíndices y clases con
// parámetros. Se compila con ARC y se enlaza con libarc.a.
#import <Foundation/Foundation.h>
#include <cstdio>
#include <functional>
#include <map>
#include <string>
#include <vector>
static int vivos, mal;
static void mira(const char *que, long hay, long debe) { bool b = hay == debe; mal += !b; printf("%s %s: %ld (debe %ld)\n", b ? "BIEN " : "FALLO", que, hay, debe); }
@interface Cosa : NSObject { @public int n; } + (Cosa *)con:(int)n; @end
@implementation Cosa
+ (Cosa *)con:(int)n { Cosa *c = [[Cosa alloc] init]; c->n = n; return c; }
- (id)init { if ((self = [super init])) vivos++; return self; }
- (void)dealloc { vivos--; }
@end

@protocol Avisa - (int)avisa; @end
@interface Caja : NSObject { @public int declarada; bool b; }
@property(nonatomic, strong) Cosa *automatica; @property(nonatomic, weak) id<Avisa> delegado; @property(nonatomic, copy) NSString *texto;
@property(nonatomic, assign) bool encendida; @property(nonatomic, readonly) double doble; @property(atomic, strong) NSArray<Cosa *> *cosas; @property(nonatomic, copy) int (^cuenta)(int);
- (long)suma; - (void)rellena; - (long)huecos; @end
// Usa la clase antes de que aparezcan las variables ocultas: las declaradas no pueden moverse.
static int antes(Caja *c) { return c->declarada * 2 + c->b; }
@interface Caja () { @public std::vector<int> v_; Cosa *extension_; __weak Cosa *debil_; char letra_; }
@property(nonatomic, strong) Cosa *privada; @end
static size_t tamano_a_medias(Caja *c) { return c->v_.size() + c->letra_; }
@implementation Caja { std::string s_; bool flags_[3]; std::map<int, Cosa *> mapa_; long long grande_; unsigned bit_ : 3; }
@synthesize texto = _otroNombre;
- (id)init { if ((self = [super init])) { _doble = 2.5; grande_ = 1LL << 40; bit_ = 5; flags_[1] = true; } return self; }
- (void)rellena { declarada = 21; b = true; letra_ = 'a'; v_ = {1, 2, 3}; s_ = "una cadena larga que no cabe dentro del propio objeto"; extension_ = [Cosa con:4]; debil_ = extension_; mapa_[7] = [Cosa con:7];
  self.automatica = [Cosa con:1]; self.privada = [Cosa con:2]; _otroNombre = @"hola"; _encendida = true; self.cosas = @[ [Cosa con:10], [Cosa con:20] ]; Cosa *k = [Cosa con:100]; self.cuenta = ^(int x) { return x + k->n; }; }
- (long)suma { return declarada + b + letra_ + (long)v_.size() + (long)s_.size() + extension_->n + [self debil] + mapa_[7]->n + _automatica->n + _privada->n + (long)[_otroNombre length] + _encendida + (long)(_doble * 2) + (long)(grande_ >> 40) + bit_ + flags_[1] + self.cosas[1]->n + self.cuenta(5); }
- (int)debil { __strong Cosa *z = debil_; return z->n; }
- (long)huecos { char *a = (char *)(__bridge void *)self; std::map<char *, size_t> m;
#define P(x) m[(char *)&x] = sizeof(x);
  P(declarada) P(b) P(v_) P(letra_) P(s_) P(flags_) P(mapa_) P(grande_) P(_encendida) P(_doble)
  long solapes = 0; char *fin = a + 4; for (auto &p : m) { solapes += p.first < fin; fin = p.first + p.second; } return solapes; }
@end
// Una hija en el mismo fichero, después de la @implementation de la madre: ve todas sus variables.
@interface CajaHija : Caja <Avisa> { @public int suya; } @property(nonatomic, strong) Cosa *otra; @end
@implementation CajaHija { bool mia_; } - (int)avisa { mia_ = !mia_; return suya + mia_ + _otra->n; } @end

typedef int (^Suma)(int);
static Suma hace(int n) { __block int total = n; Cosa *c = [Cosa con:n]; return ^(int x) { total += x; return total + (c->n - n); }; }

int main() {
  @autoreleasepool {
    CajaHija *c = [[CajaHija alloc] init]; [c rellena]; c->suya = 1000; c.otra = [Cosa con:50]; c.delegado = c;
    mira("variables ocultas", [c suma], 21 + 1 + 'a' + 3 + 53 + 4 + 4 + 7 + 1 + 2 + 4 + 1 + 5 + 1 + 5 + 1 + 20 + 105);
    mira("sin solapes", [c huecos], 0); mira("declaradas, vistas antes", antes(c), 43); mira("a medias", (long)tamano_a_medias(c), 3 + 'a');
    mira("hija y propiedad weak", [c.delegado avisa], 1051); mira("la madre sigue igual", [c suma], 21 + 1 + 'a' + 3 + 53 + 4 + 4 + 7 + 1 + 2 + 4 + 1 + 5 + 1 + 5 + 1 + 20 + 105);
    mira("vivos", vivos, 9 - 1);
  }
  mira("liberadas (.cxx_destruct)", vivos, 0);
  @autoreleasepool {
    Suma s = hace(10); mira("bloque con __block", s(1) * 100 + s(2), 1113);
    NSMutableArray *a = [NSMutableArray array]; for (int i = 0; i < 5; i++) { Cosa *k = [Cosa con:i]; [a addObject:[^(int x) { return k->n * x; } copy]]; }
    int t = 0; for (Suma b in a) t += b(10); mira("bloques en un NSArray", t, 100); mira("los bloques retienen", vivos, 6);
    mira("un bloque es un NSObject", [a[0] isKindOfClass:[NSObject class]] && [a containsObject:a[3]], 1);
    std::function<int(int)> f = hace(3); mira("en std::function", f(4), 7);
    __weak Cosa *w; { Cosa *k __attribute__((objc_precise_lifetime)) = [Cosa con:9]; w = k; int (^q)() = ^{ __strong Cosa *z = w; return z ? z->n : -1; }; mira("weak dentro de un bloque", q(), 9); }
  }
  mira("bloques liberados", vivos, 0);
  @autoreleasepool {
    NSMutableDictionary<NSString *, NSNumber *> *d = [NSMutableDictionary dictionary]; d[@"a"] = @3; d[@"b"] = @YES; d[@"c"] = @2.5; mira("diccionario", [d[@"a"] intValue] + [d[@"b"] boolValue] + (int)([d[@"c"] doubleValue] * 2), 9);
    [d removeObjectForKey:@"a"]; mira("sin clave", d[@"a"] == nil && [d count] == 2, 1);
    NSMutableArray<NSString *> *a = [@[ @"x", @"y" ] mutableCopy]; a[1] = @"z"; a[2] = @"w"; mira("lista", [[a componentsJoinedByString:@""] isEqualToString:@"xzw"], 1);
    NSDictionary<NSString *, NSArray<NSNumber *> *> *n = @{ @"k" : @[ @1, @2 ] }; mira("literales anidados", [n[@"k"][1] intValue], 2);
  }
  printf("RESULTADO: %s\n", mal ? "FALLO" : "BIEN"); return mal != 0;
}
