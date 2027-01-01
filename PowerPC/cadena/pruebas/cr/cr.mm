// cr2, cr3 y cr4. Dos reglas a la vez:
//  A. Lo nuestro no guarda nada en ellos: si el sistema (o APE) los cambia durante una llamada, no pasa nada.
//  B. Lo nuestro los devuelve intactos a quien nos llama, también con excepciones de C++ y con ensamblador que los pisa.
#import <Cocoa/Cocoa.h>
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <functional>
#include <iomanip>
#include <mutex>
#include <ostream>
#include <stdexcept>
#include <streambuf>
#include <string>
#include <vector>
#ifdef __BLOCKS__
#include <Block.h>
#endif

extern "C" int llama_vigilada(int (*f)(int), int dato, unsigned valores, int *vuelta);
extern "C" void como_ape(void);
extern "C" { unsigned valor_ape = 0x00400000; }  // cr2: «mayor»
#define APARTE __attribute__((noinline))

static int fallos, casos;
static void mira(const char *que, bool bien) { casos++; if (!bien) fallos++; printf("%s  %s\n", bien ? "BIEN " : "FALLO", que); fflush(stdout); }
static void vigila(const char *que, int (*f)(int), int dato, int esperado) {
  bool bien = true;
  for (unsigned v : {0u, 0x00fff000u, 0x00a5a000u, 0x005a5000u, 0x00124000u, 0x00842000u}) {
    int r = 0, cambiado = llama_vigilada(f, dato, v, &r);
    if (cambiado || r != esperado) { bien = false; printf("       valores %08x: cambiados %08x, da %d y se esperaba %d\n", v, cambiado, r, esperado); }
  }
  mira(que, bien);
}

// --- A. Condiciones vivas a través de llamadas que cambian cr2
APARTE static int condiciones(int a, int b, int c, int n) {
  bool x = a < b, y = b < c, z = (a ^ c) & 1, t = a == c;
  int r = 0;
  for (int i = 0; i < n; i++) {
    como_ape(); if (x) r += 1;
    como_ape(); if (y) r += 100;
    como_ape(); if (z) r += 10000;
    como_ape(); if (t) r += 1000000;
  }
  return r;
}
APARTE static int condiciones64(unsigned long long a, unsigned long long b, int n) {
  int r = 0; bool m = a < b, g = a > b + 5;
  while (n--) { como_ape(); r += m ? 3 : 5; como_ape(); if (g) r += 7; como_ape(); }
  return r;
}
struct Salida : std::streambuf {  // libstdc++ llama aquí desde dentro de operator<<
  std::string todo;
  int overflow(int c) override { como_ape(); todo += char(c); return c; }
  std::streamsize xsputn(const char *s, std::streamsize n) override { como_ape(); todo.append(s, n); como_ape(); return n; }
  int sync() override { como_ape(); return 0; }
};
struct Entrada : std::streambuf {
  const char *p; char c; explicit Entrada(const char *s) : p(s) {}
  int underflow() override { como_ape(); if (!*p) return -1; c = *p++; setg(&c, &c, &c + 1); como_ape(); return (unsigned char)c; }
};

// --- B. Funciones que llama «el sistema»
struct Testigo { int &n; explicit Testigo(int &m) : n(m) {} ~Testigo() { n++; como_ape(); } };
APARTE static int hondo(int n, int &cuenta) {
  Testigo t(cuenta);
  bool par = n & 1, mucho = n > 5;
  if (n == 0) throw std::runtime_error("fondo");
  int r = hondo(n - 1, cuenta);
  return r + (par ? 1 : 2) + (mucho ? 4 : 8);
}
APARTE static int sin_ape(int n) { if (n == 0) throw 7; bool p = n & 1; int r = sin_ape(n - 1); return p ? r + 1 : r + 2; }
static int excepcion(int n) { bool grande = n > 3, par = !(n & 1); int r = 0; try { r = sin_ape(n); } catch (int e) { r = e * 100; } return r + (grande ? 1 : 2) + (par ? 10 : 20); }
static int relanza(int n) { int r = 0; try { try { sin_ape(n); } catch (int e) { r += e; throw; } } catch (...) { r += 1000; } return r; }
static int pisa_cr(int n) { __asm__ volatile("crnor 8,8,8\n\tcrset 13\n\tcrnor 19,19,19" ::: "cr2", "cr3", "cr4"); return n + 1; }
static int pisa_y_lanza(int n) {
  int r = 0;
  try { __asm__ volatile("crnor 8,8,8\n\tcrnor 12,12,12\n\tcrnor 16,16,16" ::: "cr2", "cr3", "cr4"); r = excepcion(n); sin_ape(n); } catch (int e) { r += e; }
  return r;
}
static int ordena(int n) {
  std::vector<int> v; for (int i = 0; i < n; i++) v.push_back((i * 7919) % 1009);
  std::stable_sort(v.begin(), v.end()); std::function<int(int)> f = [&](int i) { return v[i]; };
  for (int i = 1; i < n; i++) if (f(i - 1) > f(i)) return -1;
  return n;
}

// qsort es del sistema y nos llama: dentro se lanza y se recoge una excepción.
static int comparadas;
static int compara(const void *a, const void *b) {
  int x = *(const int *)a, y = *(const int *)b; comparadas++;
  try { sin_ape(3); } catch (int e) { if (e != 7) abort(); }
  return x < y ? -1 : x > y;
}
static NSInteger compara_objetos(id a, id b, void *) { try { sin_ape(2); } catch (int) {} return [a compare:b]; }

@interface Vista : NSView { @public int dibujadas, cuenta; } @end
@implementation Vista
- (void)drawRect:(NSRect)r {  // la llama AppKit
  bool ancha = r.size.width > 10, alta = r.size.height > 1000;
  try { hondo(8, cuenta); } catch (const std::exception &) { dibujadas += ancha ? 1 : 1000; }
  if (alta) dibujadas += 1000;
  [[NSColor redColor] set]; NSRectFill(r);
}
@end
@interface Lanza : NSObject { @public int veces; } @end
@implementation Lanza
- (void)objeto { veces++; if (veces == 3) [NSException raise:@"prueba" format:@"desde dentro"]; }
- (void)cplus { veces++; try { int c = 0; hondo(5, c); } catch (const std::runtime_error &) { veces += 100; } }
- (void)cruza { throw 42; }
@end

// Aparte: en cada @try, clang pasa todas las variables de la función a un ensamblador, y con muchas se queda sin registros.
APARTE static int nsexception(NSArray *a) {
  volatile int antes = 5; int visto = 0;
  @try { [a makeObjectsPerformSelector:@selector(objeto)]; } @catch (NSException *e) { visto = [[e name] isEqual:@"prueba"] ? 10 : 0; }
  return visto + antes;
}

static void casos_a() {
  mira("A condiciones en un bucle", condiciones(1, 2, 3, 9) == 9 * 101 && condiciones(3, 2, 2, 9) == 9 * 10000 && condiciones(5, 9, 5, 4) == 4 * 1000001);
  mira("A condiciones de 64 bits", condiciones64(1, 1ull << 33, 6) == 18 && condiciones64(1ull << 40, 1, 6) == 72);
  { Salida s; std::ostream o(&s); o << std::left << std::setw(12) << "abc" << '|' << std::right << std::setw(8) << 42 << '|' << std::hex << std::showbase << 255 << std::dec << '|' << 1.5 << '|' << true << std::endl;
    mira("A libstdc++ escribiendo", s.todo == "abc         |      42|0xff|1.5|1\n"); if (s.todo != "abc         |      42|0xff|1.5|1\n") printf("       «%s»\n", s.todo.c_str()); }
  { Entrada e("  12 palabra 7.25 xxxxZ9\nlinea entera\n"); std::istream i(&e); int n = 0; std::string p, l; double d = 0; char c = 0; i >> n >> p >> d; i.ignore(50, 'Z'); i >> c; i.ignore(9, '\n'); std::getline(i, l);
    mira("A libstdc++ leyendo", n == 12 && p == "palabra" && d == 7.25 && c == '9' && l == "linea entera"); }
  { int n = 0; std::once_flag f; for (int i = 0; i < 3; i++) std::call_once(f, [&] { como_ape(); n++; }); mira("A call_once", n == 1); }
  { int c = 0; bool bien = false; try { hondo(12, c); } catch (const std::exception &e) { bien = std::string(e.what()) == "fondo"; } mira("A excepción con destructores que cambian cr2", bien && c == 13); }
#ifdef __BLOCKS__
  { struct Copia { int *n; explicit Copia(int *m) : n(m) {} Copia(const Copia &o) : n(o.n) { ++*n; como_ape(); } ~Copia() { como_ape(); } };
    int n = 0; Copia c(&n); __block int k = 1; int (^b)(int) = Block_copy(^(int x) { como_ape(); k += x; return k + (c.n ? 0 : 99); }); int r = b(4); int (^b2)(int) = Block_copy(b); r += b2(5); Block_release(b2); Block_release(b);
    mira("A bloques", r == 15 && k == 10 && n >= 1); }
#endif
}

int main(int argc, char **argv) {
  NSAutoreleasePool *pool = [NSAutoreleasePool new];
  if (argc > 1) {  // Excepción de C++ que atraviesa Foundation. Aparte: depende de que Leopard traiga datos para ello.
    bool a = argc == 2, b = argv[1][0] == 'c'; int r = 0;
    try { [[NSArray arrayWithObject:[[Lanza new] autorelease]] makeObjectsPerformSelector:@selector(cruza)]; } catch (int e) { r = e; }
    printf("CRUZA Foundation: %s\n", r == 42 && a && b ? "BIEN" : "FALLO"); return r != 42;
  }
  // Con «menor», «mayor» e «igual», toda condición guardada en cr2 sale mal al menos en una pasada.
  for (unsigned v : {0x00800000u, 0x00400000u, 0x00200000u}) { valor_ape = v; printf("-- cr2 pasa a valer %x\n", v >> 20); casos_a(); }
  vigila("B excepción recogida", excepcion, 6, 711);
  vigila("B excepción relanzada", relanza, 4, 1007);
  vigila("B ensamblador que pisa los tres", pisa_cr, 4, 5);
  vigila("B ensamblador que los pisa y excepción", pisa_y_lanza, 5, 728);
  vigila("B ordenar y std::function", ordena, 500, 500);
  { std::vector<int> v; for (int i = 0; i < 3000; i++) v.push_back((i * 7919) % 3001); qsort(v.data(), v.size(), sizeof(int), compara);
    mira("B qsort del sistema con excepciones dentro", std::is_sorted(v.begin(), v.end()) && comparadas > 3000); }
  { NSMutableArray *a = [NSMutableArray array]; for (int i = 0; i < 400; i++) [a addObject:[NSNumber numberWithInt:(i * 7919) % 401]];
    NSArray *o = [a sortedArrayUsingFunction:compara_objetos context:NULL]; bool bien = [o count] == 400;
    for (int i = 1; i < 400; i++) bien = bien && [[o objectAtIndex:i - 1] intValue] <= [[o objectAtIndex:i] intValue]; mira("B Foundation ordenando con excepciones dentro", bien); }
  { Lanza *l = [[Lanza new] autorelease]; NSArray *a = [NSArray arrayWithObjects:l, l, l, l, nil]; 
    mira("B NSException que atraviesa Foundation", nsexception(a) == 15 && l->veces == 3); l->veces = 0;
    [a makeObjectsPerformSelector:@selector(cplus)]; mira("B excepción de C++ dentro de un método llamado por Foundation", l->veces == 404); l->veces = 0;
    [l performSelector:@selector(cplus) withObject:nil afterDelay:0]; [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.2]]; mira("B desde el bucle de eventos", l->veces == 101); }
  { [NSApplication sharedApplication];  // ventana fuera de la pantalla y nunca puesta delante
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(-5000, -5000, 200, 100) styleMask:NSBorderlessWindowMask backing:NSBackingStoreBuffered defer:NO];
    Vista *v = [[Vista alloc] initWithFrame:NSMakeRect(0, 0, 200, 100)]; [w setContentView:v]; for (int i = 0; i < 20; i++) { [v setNeedsDisplay:YES]; [w display]; }
    mira("B drawRect: llamado por AppKit", v->dibujadas >= 20 && v->dibujadas < 1000 && v->cuenta == v->dibujadas * 9); if (v->dibujadas < 20) printf("       dibujadas %d\n", v->dibujadas); [v release]; [w release]; }
  printf("RESULTADO: %s (%d casos, %d fallos)\n", fallos ? "MAL" : "BIEN", casos, fallos); [pool release]; return fallos != 0;
}
