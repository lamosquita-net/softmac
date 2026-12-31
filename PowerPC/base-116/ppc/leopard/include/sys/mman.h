#include_next <sys/mman.h>
#ifndef MAP_ANONYMOUS
#define MAP_ANONYMOUS MAP_ANON
#endif
#ifndef MADV_FREE_REUSABLE   // De 10.6. MADV_FREE ya suelta las páginas; volver a usarlas no necesita aviso.
#define MADV_FREE_REUSABLE MADV_FREE
#define MADV_FREE_REUSE MADV_NORMAL
#endif
