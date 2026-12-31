// SOLO PARA LA PRUEBA: lo mínimo que ARC pide y Leopard no tiene. Se compila SIN ARC. No es la biblioteca definitiva: las
// referencias débiles no aguantan varios hilos ni los objetos de CoreFoundation, y no hay bloques.
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <map>
typedef std::multimap<id, id *> Debiles;
static Debiles &tabla() { static Debiles *t = new Debiles; return *t; }
static void (*dealloc_original)(id, SEL);
static void dealloc_nuestro(id s, SEL c) {
  std::pair<Debiles::iterator, Debiles::iterator> r = tabla().equal_range(s);
  for (Debiles::iterator i = r.first; i != r.second; ++i) *i->second = nil;
  tabla().erase(r.first, r.second); dealloc_original(s, c);
}
__attribute__((constructor)) static void pon() { dealloc_original = (void (*)(id, SEL))method_setImplementation(class_getInstanceMethod(objc_getClass("NSObject"), @selector(dealloc)), (IMP)dealloc_nuestro); }
extern "C" {
id objc_retain(id o) { return [o retain]; }
void objc_release(id o) { [o release]; }
id objc_autorelease(id o) { return [o autorelease]; }
id objc_autoreleaseReturnValue(id o) { return [o autorelease]; }
id objc_retainAutoreleaseReturnValue(id o) { return [[o retain] autorelease]; }
id objc_retainAutorelease(id o) { return [[o retain] autorelease]; }
id objc_retainAutoreleasedReturnValue(id o) { return [o retain]; }
void objc_storeStrong(id *p, id n) { id v = *p; if (v == n) return; [n retain]; *p = n; [v release]; }
void *objc_autoreleasePoolPush(void) { return [[NSAutoreleasePool alloc] init]; }
void objc_autoreleasePoolPop(void *p) { [(NSAutoreleasePool *)p drain]; }
void objc_destroyWeak(id *p) { if (!*p) return; std::pair<Debiles::iterator, Debiles::iterator> r = tabla().equal_range(*p); for (Debiles::iterator i = r.first; i != r.second; ++i) if (i->second == p) { tabla().erase(i); break; } *p = nil; }
id objc_initWeak(id *p, id o) { *p = o; if (o) tabla().insert(std::make_pair(o, p)); return o; }
id objc_storeWeak(id *p, id o) { objc_destroyWeak(p); return objc_initWeak(p, o); }
id objc_loadWeakRetained(id *p) { return [*p retain]; }
id objc_loadWeak(id *p) { return [[*p retain] autorelease]; }
void objc_copyWeak(id *a, id *de) { objc_initWeak(a, *de); }
void objc_moveWeak(id *a, id *de) { objc_initWeak(a, *de); objc_destroyWeak(de); }
}
