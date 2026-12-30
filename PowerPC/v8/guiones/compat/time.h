// De 10.5: clock_gettime y sus relojes llegaron en 10.12. Código en compat.c.
#include_next <time.h>
#if !defined(G5_COMPAT_TIME)
#define G5_COMPAT_TIME
typedef int clockid_t;
#define CLOCK_REALTIME 0
#define CLOCK_MONOTONIC 6
#ifdef __cplusplus
extern "C"
#endif
int clock_gettime(clockid_t c, struct timespec* t);
#endif
