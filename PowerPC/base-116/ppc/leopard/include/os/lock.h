// os_unfair_lock es de 10.12. Aquí: comparar y cambiar; con contención, ceder el procesador (código en ../../leopard.c).
#ifndef FLYWEB_OS_LOCK_H_
#define FLYWEB_OS_LOCK_H_
#include <stdbool.h>
#include <stdint.h>
typedef struct { uint32_t v; } os_unfair_lock, *os_unfair_lock_t;
#define OS_UNFAIR_LOCK_INIT {0}
#ifdef __cplusplus
extern "C" {
#endif
void flyweb_unfair_lock_slow(os_unfair_lock_t l);
static inline bool os_unfair_lock_trylock(os_unfair_lock_t l) {
  uint32_t cero = 0;
  return __atomic_compare_exchange_n(&l->v, &cero, 1, 0, __ATOMIC_ACQUIRE, __ATOMIC_RELAXED);
}
static inline void os_unfair_lock_lock(os_unfair_lock_t l) { if (!os_unfair_lock_trylock(l)) flyweb_unfair_lock_slow(l); }
static inline void os_unfair_lock_unlock(os_unfair_lock_t l) { __atomic_store_n(&l->v, 0, __ATOMIC_RELEASE); }
#ifdef __cplusplus
}
#endif
#endif
