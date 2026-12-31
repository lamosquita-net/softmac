#include_next <malloc/malloc.h>
#ifndef FLYWEB_MALLOC_H_
#define FLYWEB_MALLOC_H_
// De 10.6.
static inline malloc_zone_t* malloc_default_purgeable_zone(void) { return 0; }
#endif
