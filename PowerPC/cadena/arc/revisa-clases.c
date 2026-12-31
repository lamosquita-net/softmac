// Lo mismo que revisa-clases.py, al arrancar y contando también las madres del sistema. Para versiones de laboratorio: basta con
// enlazar revisa-clases.o. Para el programa si una clase nuestra empieza antes de donde acaba su madre.
#include <objc/runtime.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static int primera(Class k) { unsigned n, i; int m = -1; Ivar *v = class_copyIvarList(k, &n); for (i = 0; i < n; i++) { int o = (int)ivar_getOffset(v[i]); if (m < 0 || o < m) m = o; } free(v); return m; }
static int ultima(Class k) { unsigned n, i; int m = -1; Ivar *v = class_copyIvarList(k, &n); for (i = 0; i < n; i++) { int o = (int)ivar_getOffset(v[i]); if (o > m) m = o; } free(v); return m; }
__attribute__((constructor)) static void revisa(void) {
  int n = objc_getClassList(NULL, 0), i, malas = 0, vistas = 0; Class *k = malloc((n + 1) * sizeof *k); n = objc_getClassList(k, n);
  for (i = 0; i < n; i++) {
    const char *f = class_getImageName(k[i]); Class m = class_getSuperclass(k[i]);
    if (!m || (f && (!strncmp(f, "/System/", 8) || !strncmp(f, "/usr/lib/", 9)))) continue;
    int tam = (int)class_getInstanceSize(k[i]), mtam = (int)class_getInstanceSize(m), o = primera(k[i]); vistas++;
    if (tam < mtam || (o >= 0 && (o < mtam - 3 || o <= ultima(m)))) { malas++; fprintf(stderr, "revisa-clases: %s (empieza en %d, ocupa %d) pisa a %s (ocupa %d)\n", class_getName(k[i]), o, tam, class_getName(m), mtam); }
  }
  free(k); if (malas) abort();
  if (getenv("FLYWEB_REVISA_CLASES")) fprintf(stderr, "revisa-clases: %d clases nuestras, bien\n", vistas);
}
