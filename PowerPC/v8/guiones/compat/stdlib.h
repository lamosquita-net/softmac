// De 10.5: arc4random_buf llegó en 10.7 y posix_memalign en 10.6. Código en compat.c.
#include_next <stdlib.h>
#ifndef G5_COMPAT_STDLIB
#define G5_COMPAT_STDLIB
#include <stddef.h>
#ifdef __cplusplus
extern "C" {
#endif
void arc4random_buf(void* p, size_t n);
int posix_memalign(void** p, size_t a, size_t n);
#ifdef __cplusplus
}
#endif
#endif
