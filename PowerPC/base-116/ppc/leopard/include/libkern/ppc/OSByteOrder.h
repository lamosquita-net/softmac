// FlyWeb: el de 10.5 usa una restricción de ensamblador que clang escribe mal. Mismas funciones, sin ensamblador.
#ifndef _OS_OSBYTEORDERPPC_H
#define _OS_OSBYTEORDERPPC_H
#include <stdint.h>
#if !defined(OS_INLINE)
#define OS_INLINE static inline
#endif
#define FLYWEB_SWAP(n)                                                                       \
  OS_INLINE uint##n##_t OSReadSwapInt##n(const volatile void* b, uintptr_t o) {              \
    return __builtin_bswap##n(*(const volatile uint##n##_t*)((uintptr_t)b + o));             \
  }                                                                                          \
  OS_INLINE void OSWriteSwapInt##n(volatile void* b, uintptr_t o, uint##n##_t d) {           \
    *(volatile uint##n##_t*)((uintptr_t)b + o) = __builtin_bswap##n(d);                      \
  }                                                                                          \
  OS_INLINE uint##n##_t _OSSwapInt##n(uint##n##_t d) { return __builtin_bswap##n(d); }
FLYWEB_SWAP(16)
FLYWEB_SWAP(32)
FLYWEB_SWAP(64)
#undef FLYWEB_SWAP
#endif
