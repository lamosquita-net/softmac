#include_next <pthread.h>
#ifndef FLYWEB_PTHREAD_H_
#define FLYWEB_PTHREAD_H_
#include <pthread/qos.h>
#include <stddef.h>
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif
int pthread_threadid_np(pthread_t t, uint64_t* id);
int pthread_setname_np(const char* name);
int pthread_getname_np(pthread_t t, char* buf, size_t n);
#ifdef __cplusplus
}
#endif
#endif
