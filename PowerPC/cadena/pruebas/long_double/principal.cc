// Compara cada caso de clang con el de GCC, bit a bit, y el de GCC con el de Intel. Los «*» usan el azar de cada biblioteca: solo entre los dos.
// Hay funciones de Leopard que, en su versión de 128 bits, solo aciertan como un double (erfl, cabsl, cargl, clogl, cpowl, catanl...): a esas se les pide eso.
// std::arg es el único caso en que los dos no llaman a lo mismo: clang, a cargl; GCC la cambia por atan2l, más exacta.
#include "casos.h"
#include "referencia.h"
#include <cmath>
#include <cstdio>
#include <cstring>
static Caso g[MAX], k[MAX]; static int mal;
static bool floja(const char* q) { static const char* l[] = {"std::erf", "__builtin_erfl", "std::erfc", "__builtin_erfcl", "std::abs", "std::arg", "std::log z", "std::log10 z", "std::pow z", "std::atan z", "std::atanh z"}; for (const char* x : l) if (!strcmp(x, q)) return true; return false; }
static bool cerca(long double v, const double* r, bool f) { long double e = (long double)r[0] + r[1], d = v - e; if (d < 0) d = -d; if (e < 0) e = -e; return d <= (f ? 1e-15L : 2e-18L) * (e > 1 ? e : 1); }
static void mira(const char* q, int (*f)(Caso*), int n) { int m = f(k), antes = mal; if (m != n) mal++;
  for (int i = 0; i < n; i++) if (strcmp(g[i].q, "std::arg") ? memcmp(&g[i].x, &k[i].x, 2 * sizeof(long double)) != 0 : !cerca(k[i].x, referencia[i], true)) { mal++; printf("  MAL %s: %-24s %.17g %.17g, GCC %.17g %.17g\n", q, g[i].q, (double)k[i].x, (double)k[i].y, (double)g[i].x, (double)g[i].y); }
  printf("%-28s %d casos, %d mal\n", q, n, mal - antes); }
int main() { int n = de_gcc(g);
  for (int i = 0; i < n; i++) if (g[i].q[0] != '*' && !(cerca(g[i].x, referencia[i], floja(g[i].q)) && cerca(g[i].y, referencia[i] + 2, floja(g[i].q)))) { mal++; printf("  MAL GCC: %-24s %.17g %.17g, Intel %.17g %.17g\n", g[i].q, (double)g[i].x, (double)g[i].y, referencia[i][0], referencia[i][2]); }
  printf("%-28s %d casos, %d mal\n", "GCC frente a Intel", n, mal);
  mira("clang -O2", de_clang, n); mira("clang -O2 -fmath-errno", de_clang_errno, n); mira("clang -O0", de_clang_O0, n);
  printf(mal ? "MAL: %d\n" : "BIEN\n", mal); return mal != 0; }
