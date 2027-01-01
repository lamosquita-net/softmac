// Biblioteca de ARC para Leopard de 32 bits: lo que clang pide y libobjc de 10.5 no tiene. Se compila SIN ARC.
//
// Referencias débiles con varios hilos. El peligro: un hilo suelta la última referencia mientras otro lee la débil.
// En Leopard, -[NSObject release] es «si NSDecrementExtraRefCountWasZero(self), [self dealloc]» (visto en su código, en el G5). Aquí se cambia y,
// cuando la cuenta llega a cero, se cierra la tabla del objeto y se mira otra vez:
//   - si otro hilo lo ha retenido por una débil, aunque ya no exista, la cuenta no es cero: se le resta la nuestra y el objeto sigue vivo;
//   - si no, se ponen a nil sus débiles con la tabla cerrada y después se destruye. Desde ahí nadie puede encontrarlo.
// Un objeto sin referencias débiles solo paga, al morir, cerrar y abrir su tabla.
//
// Los objetos de CoreFoundation (NSCFString, NSCFArray…) no pasan por -release: se cuentan dentro de CFRelease, que llama a la
// función «finalize» de su tipo cuando queda una referencia y después vuelve a mirar la cuenta. Se cambia esa función en los
// tipos que lleguen a tener una débil.
//
// No admiten débiles, y se para con un mensaje: los bloques y los objetos que no descienden de NSObject (NSProxy).
// Aviso: una clase con su propia cuenta de referencias, que no llame a [super release], queda a nil en su dealloc, pero la lectura
// desde otro hilo en ese instante no está protegida.
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern void *_Block_copy(const void *);
extern void _Block_release(const void *);
extern void _Block_use_RR(void (*)(const void *), void (*)(const void *));
extern void *_NSConcreteStackBlock[32], *_NSConcreteMallocBlock[32], *_NSConcreteGlobalBlock[32];

// ---------------------------------------------------------------- tabla de débiles
typedef struct Entrada { id objeto; id **sitios; unsigned n, cap; struct Entrada *sig; } Entrada;
typedef struct { pthread_mutex_t cierre; volatile unsigned objetos; unsigned cubos; Entrada **cubo; } Tabla;
enum { TABLAS = 64 };
static Tabla tablas[TABLAS];
static pthread_once_t una_vez = PTHREAD_ONCE_INIT;
static IMP retain_de_nsobject, dealloc_de_nsobject;
static Class clase_nsobject;

static inline unsigned mezcla(const void *p) { unsigned long v = (unsigned long)p >> 4; return (unsigned)(v ^ (v >> 7) ^ (v >> 15)); }
static inline Tabla *tabla_de(id o) { return &tablas[mezcla(o) % TABLAS]; }   // nil también tiene la suya
static void cierra(Tabla *t) { pthread_mutex_lock(&t->cierre); }
static void abre(Tabla *t) { pthread_mutex_unlock(&t->cierre); }
static void *pide(size_t n) { void *p = calloc(1, n); if (!p) { fputs("arc: sin memoria\n", stderr); abort(); } return p; }

static Entrada **busca(Tabla *t, id o) {
  if (!t->cubos) return NULL;
  Entrada **e = &t->cubo[(mezcla(o) / TABLAS) % t->cubos];
  while (*e && (*e)->objeto != o) e = &(*e)->sig;
  return *e ? e : NULL;
}
static void apunta(Tabla *t, id o, id *sitio) {
  Entrada **p = busca(t, o), *e;
  if (p) e = *p;
  else {
    if (t->objetos >= t->cubos) {
      unsigned n = t->cubos ? t->cubos * 2 : 16, i; Entrada **c = pide(n * sizeof *c);
      for (i = 0; i < t->cubos; i++) for (e = t->cubo[i]; e;) { Entrada *s = e->sig; unsigned k = (mezcla(e->objeto) / TABLAS) % n; e->sig = c[k]; c[k] = e; e = s; }
      free(t->cubo); t->cubo = c; t->cubos = n;
    }
    unsigned k = (mezcla(o) / TABLAS) % t->cubos;
    e = pide(sizeof *e); e->objeto = o; e->sig = t->cubo[k]; t->cubo[k] = e; t->objetos++;
  }
  if (e->n == e->cap) {
    e->cap = e->cap ? e->cap * 2 : 2; e->sitios = realloc(e->sitios, e->cap * sizeof *e->sitios);
    if (!e->sitios) { fputs("arc: sin memoria\n", stderr); abort(); }
  }
  e->sitios[e->n++] = sitio;
}
static void quita_entrada(Tabla *t, Entrada **p) { Entrada *e = *p; *p = e->sig; free(e->sitios); free(e); t->objetos--; }
static void borra(Tabla *t, id o, id *sitio) {
  Entrada **p = busca(t, o); if (!p) return;
  Entrada *e = *p; unsigned i;
  for (i = e->n; i--;) if (e->sitios[i] == sitio) { e->sitios[i] = e->sitios[--e->n]; break; }
  if (!e->n) quita_entrada(t, p);
}
static void pon_a_nil(Tabla *t, id o) {
  Entrada **p = busca(t, o); if (!p) return;
  unsigned i; for (i = 0; i < (*p)->n; i++) if (*(*p)->sitios[i] == o) *(*p)->sitios[i] = nil;
  quita_entrada(t, p);
}

// ---------------------------------------------------------------- objetos normales
static void release_nuestro(id o, SEL c) {
  if (!NSDecrementExtraRefCountWasZero(o)) return;
  // Se cierra siempre, aunque ya no tenga débiles: entre la línea de arriba y esta, otro hilo ha podido cogerlo por una débil y un tercero
  // quitarla. Con la tabla cerrada, si vuelve a dar cero nadie más lo tiene ni lo puede coger. Prueba: pruebas/arc/carrera.mm.
  Tabla *t = tabla_de(o); cierra(t);
  if (!NSDecrementExtraRefCountWasZero(o)) { abre(t); return; }   // lo ha cogido otro hilo: se resta la nuestra
  pon_a_nil(t, o); abre(t);
  [o dealloc];
}
static void dealloc_nuestro(id o, SEL c) {   // débiles creadas durante el propio dealloc, y clases con su propia cuenta
  Tabla *t = tabla_de(o);
  if (t->objetos) { cierra(t); pon_a_nil(t, o); abre(t); }
  ((void (*)(id, SEL))dealloc_de_nsobject)(o, c);
}

// ---------------------------------------------------------------- objetos de CoreFoundation
typedef struct { CFIndex version; const char *nombre; void (*init)(CFTypeRef); CFTypeRef (*copy)(CFAllocatorRef, CFTypeRef); void (*finalize)(CFTypeRef); } ClaseCF;   // principio de CFRuntimeClass, público en CF-Lite
extern ClaseCF *_CFRuntimeGetClassWithTypeID(CFTypeID);
enum { TIPOS = 1024 };
static void (*finalize_original[TIPOS])(CFTypeRef);
static volatile char tipo_cambiado[TIPOS];
static pthread_mutex_t cierre_tipos = PTHREAD_MUTEX_INITIALIZER;

static void finalize_nuestro(CFTypeRef cf) {
  id o = (id)cf; Tabla *t = tabla_de(o);
  cierra(t);   // siempre, como en release_nuestro
  if (CFGetRetainCount(cf) > 1) {
    // Lo ha cogido otro hilo. CFRelease volverá a mirar la cuenta y restará la suya; la que se añade aquí garantiza que no vea un 1
    // si ese hilo lo suelta antes, y se devuelve al vaciar la «autorelease pool».
    CFRetain(cf); abre(t); [o autorelease]; return;
  }
  pon_a_nil(t, o); abre(t);
  void (*f)(CFTypeRef) = finalize_original[CFGetTypeID(cf)];
  if (f) f(cf);
}
static BOOL es_de_cf(Class k) { for (; k; k = class_getSuperclass(k)) if (!strncmp(class_getName(k), "NSCF", 4)) return YES; return NO; }
static void prepara_cf(id o) {
  CFTypeID n = CFGetTypeID((CFTypeRef)o);
  if (n >= TIPOS) { fprintf(stderr, "arc: tipo de CoreFoundation %lu fuera de la tabla\n", (unsigned long)n); abort(); }
  if (tipo_cambiado[n]) return;
  pthread_mutex_lock(&cierre_tipos);
  if (!tipo_cambiado[n]) { ClaseCF *k = _CFRuntimeGetClassWithTypeID(n); finalize_original[n] = k->finalize; __sync_synchronize(); k->finalize = finalize_nuestro; tipo_cambiado[n] = 1; }
  pthread_mutex_unlock(&cierre_tipos);
}
static void admite_debil(id o) {
  Class k = object_getClass(o), r = k;
  if (es_de_cf(k)) { prepara_cf(o); return; }
  while (class_getSuperclass(r)) r = class_getSuperclass(r);
  if (r == clase_nsobject && (void *)k != (void *)_NSConcreteStackBlock && (void *)k != (void *)_NSConcreteMallocBlock && (void *)k != (void *)_NSConcreteGlobalBlock) return;
  fprintf(stderr, "arc: la clase %s no admite referencias __weak\n", class_getName(k)); abort();
}

// ---------------------------------------------------------------- bloques como objetos
@interface FlyWebBloque : NSObject @end
@implementation FlyWebBloque
+ (id)alloc { return nil; }
- (id)copy { return (id)_Block_copy(self); }
- (id)copyWithZone:(NSZone *)z { return (id)_Block_copy(self); }
- (id)retain { return (void *)object_getClass(self) == (void *)_NSConcreteStackBlock ? self : (id)_Block_copy(self); }   // en la pila no se cuenta, como en el Mac moderno
- (oneway void)release { if ((void *)object_getClass(self) == (void *)_NSConcreteMallocBlock) _Block_release(self); }
- (id)autorelease { if ((void *)object_getClass(self) == (void *)_NSConcreteMallocBlock) [NSAutoreleasePool addObject:self]; return self; }
- (NSUInteger)retainCount { return 1; }
- (void)dealloc { if (0) [super dealloc]; }
@end
static void retiene(const void *o) { [(id)o retain]; }
static void suelta(const void *o) { [(id)o release]; }

static void prepara(void) {
  unsigned i; pthread_mutexattr_t a; pthread_mutexattr_init(&a); pthread_mutexattr_settype(&a, PTHREAD_MUTEX_RECURSIVE);
  for (i = 0; i < TABLAS; i++) pthread_mutex_init(&tablas[i].cierre, &a);
  clase_nsobject = objc_getClass("NSObject");
  retain_de_nsobject = class_getMethodImplementation(clase_nsobject, @selector(retain));
  dealloc_de_nsobject = method_setImplementation(class_getInstanceMethod(clase_nsobject, @selector(dealloc)), (IMP)dealloc_nuestro);
  method_setImplementation(class_getInstanceMethod(clase_nsobject, @selector(release)), (IMP)release_nuestro);
  // La clase de un bloque es la dirección de estas tablas: se copia dentro la clase de verdad. Se hace antes de que ninguna
  // instancia reciba un mensaje, cuando la caché de métodos es aún la vacía, común a todas; cada copia tendrá después la suya.
  enum { TAMANO = 48 };   // sizeof(struct objc_class)
  Class k = [FlyWebBloque class];
  memcpy(_NSConcreteStackBlock, k, TAMANO); memcpy(_NSConcreteMallocBlock, k, TAMANO); memcpy(_NSConcreteGlobalBlock, k, TAMANO);
  _Block_use_RR(retiene, suelta);
}
__attribute__((constructor)) static void al_arrancar(void) { pthread_once(&una_vez, prepara); }

// ---------------------------------------------------------------- lo que llama clang
id objc_retain(id o) { return [o retain]; }
void objc_release(id o) { [o release]; }
id objc_autorelease(id o) { return [o autorelease]; }
id objc_autoreleaseReturnValue(id o) { return [o autorelease]; }
id objc_retainAutorelease(id o) { return [[o retain] autorelease]; }
id objc_retainAutoreleaseReturnValue(id o) { return [[o retain] autorelease]; }
id objc_retainAutoreleasedReturnValue(id o) { return [o retain]; }
id objc_unsafeClaimAutoreleasedReturnValue(id o) { return o; }
id objc_retainBlock(id o) { return (id)_Block_copy(o); }
void objc_storeStrong(id *p, id n) { id v = *p; if (v == n) return; [n retain]; *p = n; [v release]; }
void *objc_autoreleasePoolPush(void) { return [[NSAutoreleasePool alloc] init]; }
void objc_autoreleasePoolPop(void *p) { [(NSAutoreleasePool *)p drain]; }

id objc_storeWeak(id *p, id n) {
  pthread_once(&una_vez, prepara);
  if (n) admite_debil(n);
  for (;;) {
    id v = *(id volatile *)p; Tabla *a = tabla_de(v), *b = tabla_de(n), *x = a < b ? a : b, *y = a < b ? b : a;
    cierra(x); if (x != y) cierra(y);
    BOOL vale = *(id volatile *)p == v;
    if (vale) { if (v) borra(a, v, p); if (n) apunta(b, n, p); *(id volatile *)p = n; }
    if (x != y) abre(y);
    abre(x);
    if (vale) return n;
  }
}
id objc_initWeak(id *p, id n) { *p = nil; return n ? objc_storeWeak(p, n) : nil; }
void objc_destroyWeak(id *p) { if (*(id volatile *)p) objc_storeWeak(p, nil); }
id objc_loadWeakRetained(id *p) {
  for (;;) {
    id o = *(id volatile *)p; if (!o) return nil;
    Tabla *t = tabla_de(o); cierra(t);
    if (*(id volatile *)p == o) {   // con la tabla cerrada, el objeto no puede morir
      if (class_getMethodImplementation(object_getClass(o), @selector(retain)) == retain_de_nsobject) NSIncrementExtraRefCount(o); else [o retain];
      abre(t); return o;
    }
    abre(t);
  }
}
id objc_loadWeak(id *p) { return [objc_loadWeakRetained(p) autorelease]; }
void objc_copyWeak(id *a, id *de) { id o = objc_loadWeakRetained(de); objc_initWeak(a, o); [o release]; }
void objc_moveWeak(id *a, id *de) { objc_copyWeak(a, de); objc_destroyWeak(de); }

// ---------------------------------------------------------------- subíndices
#import "leopard-objc.h"
@implementation NSArray (FlyWebIndices) - (id)objectAtIndexedSubscript:(NSUInteger)i { return [self objectAtIndex:i]; } @end
@implementation NSMutableArray (FlyWebIndices)
- (void)setObject:(id)o atIndexedSubscript:(NSUInteger)i { if (i == [self count]) [self addObject:o]; else [self replaceObjectAtIndex:i withObject:o]; }
@end
@implementation NSDictionary (FlyWebIndices) - (id)objectForKeyedSubscript:(id)k { return [self objectForKey:k]; } @end
@implementation NSMutableDictionary (FlyWebIndices)
- (void)setObject:(id)o forKeyedSubscript:(id)k { if (o) [self setObject:o forKey:k]; else [self removeObjectForKey:k]; }
@end
