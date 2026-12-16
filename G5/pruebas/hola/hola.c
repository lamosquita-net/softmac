#include <stdio.h>
int main(void){ unsigned x=1; printf("Hola desde C en el G5 (%s, %lu bits, %s-endian)\n",
#ifdef __ppc64__
"ppc64",
#else
"ppc",
#endif
(unsigned long)sizeof(void*)*8, *(char*)&x ? "little":"big"); return 0; }
