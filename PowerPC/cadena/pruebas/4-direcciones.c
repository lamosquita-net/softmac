/* PR97497 de GCC: con -mcpu=970 en 32 bits, PRE perdía la parte alta de la dirección de algunas constantes.
   normal() es el caso de G5-V8; constante() es el mismo fallo con llamadas a funciones «const», que el arreglo oficial no cubre. */
#include <stdio.h>
#define APARTE __attribute__((noipa))
static double salida[3]; static int n, veces;
APARTE double g(void) { return 40.0 + veces++ % 3; }
APARTE void p(double x) { salida[n++] = x; }
APARTE void q(void) { }
#define M { double m = 1e9; int v; for (v = 0; v < 3; v++) { double t = g(); if (t < m) m = t; } p(m * 1e6 / 1e7); }
APARTE void normal(void) { M q(); M q(); M }

APARTE __attribute__((const)) double k(double x) { return x + 1; }
APARTE __attribute__((const)) int h(int i) { return i + 1; }
APARTE double constante(double x, int i)
{
  if (h(i) > 3) x = k(x * 7.0f); else x = k(x + 7.0f);
  x = k(x * 1e6);
  if (h(i + 1) > 3) x = k(x * 7.0f) + x; else x = k(x * 1e6) + x;
  x = k(x * 7.0f);
  return k(x * 1e6);
}
int main(void)
{
  normal();
  int mal = n != 3 || salida[0] != 4 || salida[1] != 4 || salida[2] != 4;
  double c = constante(2, 5), e = ((((15 * 1e6 + 1) * 7 + 1 + (15 * 1e6 + 1)) * 7 + 1) * 1e6) + 1;
  mal |= c != e;
  printf("normal %g %g %g; constante %.17g, esperado %.17g\nRESULTADO: %s\n", salida[0], salida[1], salida[2], c, e, mal ? "FALLO" : "BIEN");
  return mal;
}
