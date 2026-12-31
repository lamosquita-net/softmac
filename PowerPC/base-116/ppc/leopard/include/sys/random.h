#ifndef FLYWEB_SYS_RANDOM_H_
#define FLYWEB_SYS_RANDOM_H_
#include <stddef.h>
#ifdef __cplusplus
extern "C"
#endif
int getentropy(void* p, size_t n);  // De 10.12. Lee /dev/urandom.
#endif
