// Llama a todas las funciones de genera.py con valores en los bordes del acarreo y otros repartidos, y resume cada una en un número.
// Sin -DREFERENCIA compara con referencia.h, que sale de ejecutar esto mismo en la 7,1 (Intel, clang de Apple).
#include <stdint.h>
#include <stdio.h>
typedef uint64_t (*funcion)(uint64_t, uint32_t, uint32_t);
extern const funcion funciones[];
extern const int cuantas;
#ifndef REFERENCIA
static const uint64_t buenos[] = {
#include "referencia.h"
};
#endif
static uint64_t azar = 88172645463325252ULL;
static uint64_t otro(void) { azar ^= azar << 13; azar ^= azar >> 7; azar ^= azar << 17; return azar; }
int main(void) {
  static const uint32_t borde[] = {0, 1, 2, 0x7fffffffu, 0x80000000u, 0xfffffffeu, 0xffffffffu};
  enum { B = sizeof borde / sizeof *borde };
  int n, i, j, k, l, mal = 0;
  for (n = 0; n < cuantas; n++) {
    uint64_t h = 14695981039346656037ULL;
#define PRUEBA(x, a, b) (h = (h ^ funciones[n]((x), (a), (b))) * 1099511628211ULL, h ^= h >> 29)
    for (i = 0; i < B; i++) for (j = 0; j < B; j++) for (k = 0; k < B; k++) for (l = 0; l < B; l++)
      PRUEBA((uint64_t)borde[i] << 32 | borde[j], borde[k], borde[l]);
    for (i = 0; i < 2000; i++) {
      uint64_t x = otro(), y = otro();
      uint32_t a = (uint32_t)y, b = (uint32_t)(y >> 32);
      if (i & 1) a = (uint32_t)x + (i % 7) - 3;  // cerca de la mitad baja de x
      PRUEBA(x, a, b);
    }
#ifdef REFERENCIA
    printf("0x%016llxULL,\n", (unsigned long long)h);
#else
    if (h != buenos[n]) { mal++; if (mal <= 10) printf("FALLO f%d: %016llx, se esperaba %016llx\n", n, (unsigned long long)h, (unsigned long long)buenos[n]); }
#endif
  }
#ifndef REFERENCIA
  printf("RESULTADO: %s (%d funciones, %d distintas)\n", mal ? "MAL" : "BIEN", cuantas, mal);
#endif
  return mal != 0;
}
