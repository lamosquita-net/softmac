// «bool» de 1 byte entre GCC, clang, libstdc++ y Leopard.
#include "comun.h"
#include <ApplicationServices/ApplicationServices.h>
#include <cstdio>
#include <mach-o/dyld.h>
#include <mach-o/dyld_images.h>
#include <iostream>
#include <sstream>
static int mal;
static void mira(const char *q, long hay, long debe) { bool b = hay == debe; mal += !b; printf("%s %s: %ld (debe %ld)\n", b ? "BIEN " : "FALLO", q, hay, debe); }
#define CRUZA(X, Y) { A a; B b; X::llena(a, b); mira(#X " -> " #Y, Y::mira(a, b), 1); Chica c = Y::por_valor({true, false}, a, true, b, true); mira("  por valor", c.a * 2 + c.b, 3); \
  c = Y::por_valor({true, false}, a, false, b, false); mira("  por valor, falsos", c.a * 2 + c.b, 0); Todo t; X::todo(t); mira("  biblioteca", Y::mira_todo(t), 1); \
  Virtual *v = X::nuevo(); bool p = false; mira("  virtual", v->si(true, &p) * 4 + p * 2 + v->guardado, 6); delete v; bool q = true, r = false; mira("  punteros", Y::vuelta(&q, r) * 4 + q * 2 + r, 5); \
  mira("  varargs", Y::varios(5, true, false, true, q, r), 21); }
int main() {
  unsigned g[32], c[32], n = de_gcc::medidas(g), k = de_clang::medidas(c); mira("sizeof(bool)", g[0], 1); mira("medidas", n, k);
  for (unsigned i = 0; i < n; i++) mira("  GCC y clang", g[i], c[i]);
  CRUZA(de_gcc, de_clang) CRUZA(de_clang, de_gcc) CRUZA(de_gcc, de_gcc) CRUZA(de_clang, de_clang)
  std::stringstream s; bool b = false; s << std::boolalpha << true << ' ' << false; std::string x; std::getline(s, x); mira("iostream escribe", x == "true false", 1); s.clear(); s.str("true"); s >> std::boolalpha >> b; mira("iostream lee", b, 1);
  // El sistema: por valor y en una estructura de dyld (el SDK retocado la lee con 4 bytes).
  mira("CFBooleanGetValue", CFBooleanGetValue(kCFBooleanTrue) * 2 + CFBooleanGetValue(kCFBooleanFalse), 2);
  mira("sizeof(dyld_all_image_infos)", sizeof(dyld_all_image_infos), 20); mira("sizeof(CGEventTapInformation)", sizeof(CGEventTapInformation), 44);
  CGPathRef r = CGPathCreateMutable(), r2 = CGPathCreateMutable(); mira("CoreGraphics devuelve bool", CGPathEqualToPath(r, r2) * 2 + CGPathIsEmpty(r), 3); CGPathAddRect((CGMutablePathRef)r2, 0, CGRectMake(0, 0, 9, 9)); mira("  y falso", CGPathEqualToPath(r, r2) * 2 + CGPathIsEmpty(r2), 0);
  mira("CoreGraphics recibe bool", CGPathContainsPoint(r2, 0, CGPointMake(4, 4), true) * 2 + CGPathContainsPoint(r2, 0, CGPointMake(44, 4), false), 2);
  printf("RESULTADO: %s\n", mal ? "FALLO" : "BIEN"); return mal != 0;
}
