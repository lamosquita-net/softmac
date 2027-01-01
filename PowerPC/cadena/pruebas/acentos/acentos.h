// Cadenas CFSTR con acentos en dos ficheros: clang -O2 junta sus textos en un símbolo y ld no debe confundirlas.
#include <CoreFoundation/CoreFoundation.h>
#include <stdio.h>
struct caso { CFStringRef cadena; const char *utf8; };
extern const struct caso otros[]; extern const int cuantos_otros;
#define CASO(t) {CFSTR(t), t}
