// Ajuste privado de los cerrojos, posterior a 10.5. Solo cambia el turno de los que esperan: sin él, funcionan igual.
#ifndef FLYWEB_PTHREAD_SPIS_H_
#define FLYWEB_PTHREAD_SPIS_H_
#include <pthread.h>
#define _PTHREAD_MUTEX_POLICY_FAIRSHARE 1
#define _PTHREAD_MUTEX_POLICY_FIRSTFIT 2
static inline int pthread_mutexattr_setpolicy_np(pthread_mutexattr_t *a, int p) { (void)a; (void)p; return 0; }
#endif
