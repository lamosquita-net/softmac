// La parte de libdispatch (10.6) que usa Chromium, para 10.5, con hilos y CFRunLoop. No es la de Apple ni la copia.
// - Cola en serie: un hilo con su CFRunLoop. La principal usa el CFRunLoop del hilo principal. La global lanza un hilo por tarea.
// - Fuente: un hilo que espera el suceso, pasa el manejador a su cola y no vuelve a mirar hasta que termina.
#include <Block.h>
#include <CoreFoundation/CoreFoundation.h>
#include <dispatch/dispatch.h>
#include <errno.h>
#include <libkern/OSAtomic.h>
#include <pthread.h>
#include <stdlib.h>
#include <sys/event.h>
#include <sys/time.h>
#include <unistd.h>
#include "puertos.h"

struct tarea { struct tarea* sig; dispatch_function_t f; void* ctx; dispatch_semaphore_t fin; };
enum clase { SERIE, PRINCIPAL, GLOBAL, SEMAFORO, FUENTE };

struct flyweb_dispatch_object {
  enum clase clase;
  volatile int32_t refs;    // de fuera
  pthread_mutex_t m;
  pthread_cond_t c;
  // cola
  struct tarea *pri, *ult;
  CFRunLoopRef bucle;
  CFRunLoopSourceRef aviso;
  // semáforo
  long valor;
  // fuente
  volatile int32_t internas, cancelada;
  int tipo, corriendo, tubo[2];
  uintptr_t que;
  mach_port_t conjunto, despierta;  // de una fuente de puerto
  dispatch_queue_t cola;
  dispatch_block_t suceso, cancela;
};

static dispatch_object_t nuevo(enum clase c) {
  dispatch_object_t o = calloc(1, sizeof *o);
  if (!o) abort();
  o->clase = c;
  o->refs = 1;
  pthread_mutex_init(&o->m, 0);
  pthread_cond_init(&o->c, 0);
  return o;
}

static void destruye(dispatch_object_t o) {
  pthread_mutex_destroy(&o->m);
  pthread_cond_destroy(&o->c);
  free(o);
}

static void hilo(void* (*f)(void*), void* p) {
  pthread_t t;
  pthread_attr_t a;
  pthread_attr_init(&a);
  pthread_attr_setdetachstate(&a, PTHREAD_CREATE_DETACHED);
  if (pthread_create(&t, &a, f, p)) abort();
  pthread_attr_destroy(&a);
}

static void corre(struct tarea* t) {
  t->f(t->ctx);
  if (t->fin) dispatch_semaphore_signal(t->fin);
  free(t);
}
static void* corre_hilo(void* t) { corre(t); return 0; }

// --- Colas
static void vacia(void* p) {
  dispatch_queue_t q = p;
  for (;;) {
    struct tarea* t;
    pthread_mutex_lock(&q->m);
    t = q->pri;
    if (t && !(q->pri = t->sig)) q->ult = 0;
    pthread_mutex_unlock(&q->m);
    if (!t) return;
    corre(t);
  }
}

static void prepara(dispatch_queue_t q, CFRunLoopRef b) {
  CFRunLoopSourceContext c = {0};
  c.info = q;
  c.perform = vacia;
  q->aviso = CFRunLoopSourceCreate(0, 0, &c);
  CFRunLoopAddSource(b, q->aviso, kCFRunLoopCommonModes);
  q->bucle = (CFRunLoopRef)CFRetain(b);
}

static void* hilo_cola(void* p) {
  dispatch_queue_t q = p;
  CFRunLoopRef b = CFRunLoopGetCurrent();
  pthread_mutex_lock(&q->m);
  prepara(q, b);
  pthread_cond_broadcast(&q->c);
  pthread_mutex_unlock(&q->m);
  CFRunLoopRun();  // hasta la última referencia
  CFRunLoopRemoveSource(b, q->aviso, kCFRunLoopCommonModes);
  CFRelease(q->aviso);
  CFRelease(q->bucle);
  destruye(q);
  return 0;
}

dispatch_queue_t dispatch_queue_create(const char* l, dispatch_queue_attr_t a) {
  dispatch_queue_t q = nuevo(SERIE);
  (void)l; (void)a;
  hilo(hilo_cola, q);
  pthread_mutex_lock(&q->m);
  while (!q->bucle) pthread_cond_wait(&q->c, &q->m);
  pthread_mutex_unlock(&q->m);
  return q;
}

static dispatch_queue_t principal, global_;
static pthread_once_t una = PTHREAD_ONCE_INIT;
static void fijas(void) {
  principal = nuevo(PRINCIPAL);
  prepara(principal, CFRunLoopGetMain());
  global_ = nuevo(GLOBAL);
}
dispatch_queue_t dispatch_get_main_queue(void) { pthread_once(&una, fijas); return principal; }
dispatch_queue_t dispatch_get_global_queue(long p, unsigned long f) { (void)p; (void)f; pthread_once(&una, fijas); return global_; }
void* flyweb_dispatch_queue_runloop(dispatch_queue_t q) { return q->bucle; }

static void mete(dispatch_queue_t q, dispatch_function_t f, void* ctx, dispatch_semaphore_t fin) {
  struct tarea* t = calloc(1, sizeof *t);
  if (!t) abort();
  t->f = f; t->ctx = ctx; t->fin = fin;
  if (q->clase == GLOBAL) { hilo(corre_hilo, t); return; }
  pthread_mutex_lock(&q->m);
  if (q->ult) q->ult->sig = t; else q->pri = t;
  q->ult = t;
  CFRunLoopSourceSignal(q->aviso);
  CFRunLoopWakeUp(q->bucle);
  pthread_mutex_unlock(&q->m);
}

void dispatch_async_f(dispatch_queue_t q, void* ctx, dispatch_function_t f) { mete(q, f, ctx, 0); }
void dispatch_sync_f(dispatch_queue_t q, void* ctx, dispatch_function_t f) {
  dispatch_semaphore_t s;
  if (q->clase == GLOBAL) { f(ctx); return; }
  s = dispatch_semaphore_create(0);
  mete(q, f, ctx, s);
  dispatch_semaphore_wait(s, DISPATCH_TIME_FOREVER);
  dispatch_release(s);
}
static void bloque(void* p) { ((dispatch_block_t)p)(); }
static void bloque_y_suelta(void* p) { ((dispatch_block_t)p)(); Block_release((dispatch_block_t)p); }
void dispatch_async(dispatch_queue_t q, dispatch_block_t b) { mete(q, bloque_y_suelta, (void*)Block_copy(b), 0); }
void dispatch_sync(dispatch_queue_t q, dispatch_block_t b) { dispatch_sync_f(q, (void*)b, bloque); }

void dispatch_once(dispatch_once_t* t, dispatch_block_t b) {
  static pthread_mutex_t m = PTHREAD_MUTEX_INITIALIZER;
  static pthread_cond_t c = PTHREAD_COND_INITIALIZER;
  if (__atomic_load_n(t, __ATOMIC_ACQUIRE) == 2) return;
  pthread_mutex_lock(&m);
  if (*t == 0) {
    *t = 1;
    pthread_mutex_unlock(&m);
    b();
    pthread_mutex_lock(&m);
    __atomic_store_n(t, 2, __ATOMIC_RELEASE);
    pthread_cond_broadcast(&c);
  }
  while (*t != 2) pthread_cond_wait(&c, &m);
  pthread_mutex_unlock(&m);
}

// --- Semáforos. El tiempo es el de gettimeofday, en nanosegundos.
static uint64_t ahora(void) {
  struct timeval v;
  gettimeofday(&v, 0);
  return (uint64_t)v.tv_sec * 1000000000u + (uint64_t)v.tv_usec * 1000u;
}
dispatch_time_t dispatch_time(dispatch_time_t w, int64_t d) {
  if (w == DISPATCH_TIME_FOREVER) return w;
  return (w ? w : ahora()) + (uint64_t)d;
}
// Un hilo que duerme por cada aplazado: se usan pocos y cortos.
struct aplazado { dispatch_time_t t; dispatch_queue_t q; dispatch_block_t b; };
static void* espera_y_mete(void* v) {
  struct aplazado* a = v;
  for (uint64_t n; (n = ahora()) < a->t;) {
    struct timespec d = {(time_t)((a->t - n) / 1000000000ull), (long)((a->t - n) % 1000000000ull)};
    nanosleep(&d, 0);
  }
  mete(a->q, bloque_y_suelta, (void*)a->b, 0);
  dispatch_release(a->q);
  free(a);
  return 0;
}
void dispatch_after(dispatch_time_t t, dispatch_queue_t q, dispatch_block_t b) {
  if (t == DISPATCH_TIME_FOREVER) return;
  struct aplazado* a = malloc(sizeof *a);
  a->t = t ? t : ahora(); a->q = q; a->b = Block_copy(b);
  dispatch_retain(q);
  pthread_attr_t x;
  pthread_attr_init(&x);
  pthread_attr_setdetachstate(&x, PTHREAD_CREATE_DETACHED);
  pthread_t h;
  if (pthread_create(&h, &x, espera_y_mete, a)) espera_y_mete(a);
  pthread_attr_destroy(&x);
}
dispatch_semaphore_t dispatch_semaphore_create(long v) { dispatch_semaphore_t s = nuevo(SEMAFORO); s->valor = v; return s; }
long dispatch_semaphore_signal(dispatch_semaphore_t s) {
  // Una referencia mientras dura: quien espera puede soltar el semáforo en cuanto despierta.
  dispatch_retain(s);
  pthread_mutex_lock(&s->m);
  s->valor++;
  pthread_cond_signal(&s->c);
  pthread_mutex_unlock(&s->m);
  dispatch_release(s);
  return 0;
}
long dispatch_semaphore_wait(dispatch_semaphore_t s, dispatch_time_t t) {
  long r = 0;
  if (t == DISPATCH_TIME_NOW) t = 1;
  pthread_mutex_lock(&s->m);
  while (s->valor <= 0 && !r) {
    if (t == DISPATCH_TIME_FOREVER) {
      pthread_cond_wait(&s->c, &s->m);
    } else {
      struct timespec e = {(time_t)(t / 1000000000u), (long)(t % 1000000000u)};
      r = pthread_cond_timedwait(&s->c, &s->m, &e) == ETIMEDOUT;
    }
  }
  if (s->valor > 0) { s->valor--; r = 0; }
  pthread_mutex_unlock(&s->m);
  return r;
}

// --- Fuentes
static void fuente_suelta(dispatch_source_t s) {
  if (OSAtomicDecrement32Barrier(&s->internas)) return;
  if (s->suceso) Block_release(s->suceso);
  if (s->cancela) Block_release(s->cancela);
  if (s->conjunto) flyweb_suelta(s->conjunto, s->despierta);
  else { close(s->tubo[0]); close(s->tubo[1]); }
  dispatch_release(s->cola);
  destruye(s);
}
static void da_suceso(void* p) {
  dispatch_source_t s = p;
  if (!s->cancelada && s->suceso) s->suceso();
}
static void da_cancela(void* p) {
  dispatch_source_t s = p;
  if (s->cancela) s->cancela();
  fuente_suelta(s);
}
static void espera_puerto(dispatch_source_t s) {
  while (!s->cancelada) {
    if (flyweb_tiene((mach_port_t)s->que)) dispatch_sync_f(s->cola, s, da_suceso);
    else flyweb_espera(s->conjunto, -1);
  }
}
static void espera_proceso(dispatch_source_t s) {
  struct kevent k[2];
  int kq = kqueue();
  int vive = 1;
  EV_SET(&k[0], s->tubo[0], EVFILT_READ, EV_ADD, 0, 0, 0);
  kevent(kq, k, 1, 0, 0, 0);
  EV_SET(&k[0], s->que, EVFILT_PROC, EV_ADD | EV_ONESHOT, NOTE_EXIT, 0, 0);
  if (kevent(kq, k, 1, 0, 0, 0) < 0) dispatch_sync_f(s->cola, s, da_suceso);  // ya había terminado
  while (vive && !s->cancelada) {
    int n = kevent(kq, 0, 0, k, 2, 0);
    if (n < 0 && errno != EINTR) break;
    for (int i = 0; i < n; i++) {
      if (k[i].filter == EVFILT_READ) vive = 0;
      else if (!s->cancelada) dispatch_sync_f(s->cola, s, da_suceso);
    }
  }
  close(kq);
}
static void* hilo_fuente(void* p) {
  dispatch_source_t s = p;
  if (s->conjunto) espera_puerto(s); else espera_proceso(s);
  dispatch_async_f(s->cola, s, da_cancela);  // suelta la referencia de este hilo
  return 0;
}

dispatch_source_t dispatch_source_create(dispatch_source_type_t t, uintptr_t h, unsigned long mask, dispatch_queue_t q) {
  dispatch_source_t s = nuevo(FUENTE);
  (void)mask;
  s->internas = 1;
  s->tipo = t;
  s->que = h;
  s->cola = q;
  dispatch_retain(q);
  if (t == DISPATCH_SOURCE_TYPE_MACH_RECV) {
    if (!(s->conjunto = flyweb_conjunto(&s->despierta)) || flyweb_mete((mach_port_t)h, s->conjunto)) abort();
  } else if (pipe(s->tubo)) {
    abort();
  }
  return s;
}
void dispatch_source_set_event_handler(dispatch_source_t s, dispatch_block_t b) {
  if (s->suceso) Block_release(s->suceso);
  s->suceso = b ? Block_copy(b) : 0;
}
void dispatch_source_set_cancel_handler(dispatch_source_t s, dispatch_block_t b) {
  if (s->cancela) Block_release(s->cancela);
  s->cancela = b ? Block_copy(b) : 0;
}
void dispatch_source_cancel(dispatch_source_t s) {
  if (OSAtomicCompareAndSwap32Barrier(0, 1, (int32_t*)&s->cancelada)) {
    if (s->conjunto) flyweb_avisa(s->despierta); else (void)!write(s->tubo[1], "", 1);
  }
}
long dispatch_source_testcancel(dispatch_source_t s) { return s->cancelada; }

void dispatch_resume(dispatch_object_t s) {
  int arranca;
  if (s->clase != FUENTE) return;
  pthread_mutex_lock(&s->m);
  arranca = !s->corriendo;
  s->corriendo = 1;
  pthread_mutex_unlock(&s->m);
  if (arranca) { OSAtomicIncrement32Barrier(&s->internas); hilo(hilo_fuente, s); }
}

// --- Referencias
void dispatch_retain(dispatch_object_t o) { OSAtomicIncrement32Barrier(&o->refs); }
static void para(void* p) { CFRunLoopStop(((dispatch_queue_t)p)->bucle); }
void dispatch_release(dispatch_object_t o) {
  if (o->clase == PRINCIPAL || o->clase == GLOBAL || OSAtomicDecrement32Barrier(&o->refs)) return;
  if (o->clase == SERIE) dispatch_async_f(o, o, para);  // detrás de lo pendiente
  else if (o->clase == FUENTE) { dispatch_source_cancel(o); fuente_suelta(o); }
  else destruye(o);
}
