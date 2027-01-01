// FlyWeb: la parte de libdispatch que usa Chromium, para 10.5. Código en ../../dispatch.c. No es la de Apple.
#ifndef FLYWEB_DISPATCH_H_
#define FLYWEB_DISPATCH_H_
#include <mach/mach.h>
#include <stdint.h>
#include <sys/types.h>
#include <time.h>
#ifdef __cplusplus
extern "C" {
#endif
typedef struct flyweb_dispatch_object* dispatch_object_t;
typedef dispatch_object_t dispatch_queue_t;
typedef dispatch_object_t dispatch_source_t;
typedef dispatch_object_t dispatch_semaphore_t;
typedef dispatch_object_t dispatch_queue_attr_t;
typedef dispatch_queue_t dispatch_queue_global_t, dispatch_queue_main_t, dispatch_queue_serial_t;
typedef void (^dispatch_block_t)(void);
typedef void (*dispatch_function_t)(void*);
typedef uint64_t dispatch_time_t;
typedef long dispatch_once_t;
typedef int dispatch_source_type_t;

#define DISPATCH_TIME_NOW 0ull
#define DISPATCH_TIME_FOREVER (~0ull)
#define DISPATCH_QUEUE_SERIAL ((dispatch_queue_attr_t)0)
#define DISPATCH_QUEUE_PRIORITY_HIGH 2
#define DISPATCH_QUEUE_PRIORITY_DEFAULT 0
#define DISPATCH_QUEUE_PRIORITY_LOW (-2)
#define DISPATCH_QUEUE_PRIORITY_BACKGROUND INT16_MIN
#define DISPATCH_SOURCE_TYPE_MACH_RECV 1
#define DISPATCH_SOURCE_TYPE_PROC 2
#define DISPATCH_PROC_EXIT 0x80000000ul

void dispatch_retain(dispatch_object_t o);
void dispatch_release(dispatch_object_t o);
void dispatch_resume(dispatch_object_t o);

dispatch_queue_t dispatch_queue_create(const char* label, dispatch_queue_attr_t attr);
dispatch_queue_t dispatch_get_main_queue(void);
dispatch_queue_t dispatch_get_global_queue(long priority, unsigned long flags);
void dispatch_async(dispatch_queue_t q, dispatch_block_t b);
void dispatch_sync(dispatch_queue_t q, dispatch_block_t b);
void dispatch_after(dispatch_time_t t, dispatch_queue_t q, dispatch_block_t b);
void dispatch_async_f(dispatch_queue_t q, void* ctx, dispatch_function_t f);
void dispatch_sync_f(dispatch_queue_t q, void* ctx, dispatch_function_t f);
void dispatch_once(dispatch_once_t* t, dispatch_block_t b);

dispatch_time_t dispatch_time(dispatch_time_t when, int64_t delta);
dispatch_semaphore_t dispatch_semaphore_create(long value);
long dispatch_semaphore_signal(dispatch_semaphore_t s);
long dispatch_semaphore_wait(dispatch_semaphore_t s, dispatch_time_t t);

dispatch_source_t dispatch_source_create(dispatch_source_type_t type, uintptr_t handle, unsigned long mask, dispatch_queue_t q);
void dispatch_source_set_event_handler(dispatch_source_t s, dispatch_block_t b);
void dispatch_source_set_cancel_handler(dispatch_source_t s, dispatch_block_t b);
void dispatch_source_cancel(dispatch_source_t s);
long dispatch_source_testcancel(dispatch_source_t s);
// El CFRunLoopRef del hilo de una cola en serie o de la principal.
void* flyweb_dispatch_queue_runloop(dispatch_queue_t q);
#ifdef __cplusplus
}
#endif
#endif
