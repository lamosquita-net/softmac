/* Prueba 0: la grande en C puro, sin GCC 15. Ejecuta todos los saltos y puentes y compara el total. */
#include <stdio.h>
typedef unsigned (*Fn)(unsigned);
extern Fn *const tablas[]; extern const unsigned esperado, llamadas; extern Fn const lejana;
int main(void){ unsigned r=1; int j; Fn *f; printf("main en %p, función lejana en %p\n",(void*)main,(void*)lejana);
  for(j=0;tablas[j];j++) for(f=tablas[j];*f;f++) r=(*f)(r);
  printf("%u llamadas, total %08x, esperado %08x\nRESULTADO 0-grande: %s\n",llamadas,r,esperado,r==esperado?"BIEN":"FALLO"); return r!=esperado; }
