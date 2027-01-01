// IOSurface para 10.5: memoria que se pasa de un proceso a otro con un puerto de Mach. IOSurfaceRef es un CFData cuyos bytes son la ficha
// de la superficie en este proceso. En la memoria compartida, delante de los píxeles, va una página con las medidas.
// Quien recibe el puerto no se fía: copia las medidas una vez, las comprueba y no vuelve a leerlas.
#include <IOSurface/IOSurfaceRef.h>
#include <libkern/OSAtomic.h>
#include <mach/mach.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define kMarca 0x46576966  // «FWif»
#define kPlanos 4

typedef struct { uint32_t ancho, alto, fila, elemento, desde; } plano_t;
typedef struct {
  uint32_t marca, id, bytes, formato, planos;  // «bytes», sin la cabecera; «planos», 0 si no los declaró
  plano_t p[kPlanos];
} medidas_t;
typedef struct { medidas_t m; volatile int32_t usos; } cabecera_t;
typedef struct { medidas_t m; cabecera_t *c; mach_port_t puerto; } ficha_t;

static vm_size_t total(const medidas_t *m) { return round_page(m->bytes) + vm_page_size; }
static ficha_t *de(IOSurfaceRef s) { return (ficha_t *)CFDataGetBytePtr((CFDataRef)s); }
static const plano_t *plano(IOSurfaceRef s, size_t i) {
  ficha_t *f = de(s);
  if (i >= (f->m.planos ? f->m.planos : 1)) abort();
  return &f->m.p[i];
}

static Boolean valen(const medidas_t *m) {
  if (m->marca != kMarca || !m->bytes || m->bytes > 0x40000000 || m->planos > kPlanos) return 0;
  for (uint32_t i = 0; i < (m->planos ? m->planos : 1); i++) {
    const plano_t *p = &m->p[i];
    if (!p->ancho || !p->alto || !p->elemento || p->elemento > 16) return 0;
    if ((uint64_t)p->ancho * p->elemento > p->fila) return 0;
    if ((uint64_t)p->desde + (uint64_t)p->fila * p->alto > m->bytes) return 0;
  }
  return 1;
}

static void suelta(void *x, void *info) {
  ficha_t *f = x;
  vm_deallocate(mach_task_self(), (vm_address_t)f->c, total(&f->m));
  mach_port_deallocate(mach_task_self(), f->puerto);
  free(f);
}
static IOSurfaceRef envuelve(const medidas_t *m, cabecera_t *c, mach_port_t puerto) {
  ficha_t *f = malloc(sizeof *f);
  CFAllocatorContext x = {.deallocate = suelta};
  CFAllocatorRef a = f ? CFAllocatorCreate(NULL, &x) : NULL;
  if (!a) { free(f); return NULL; }
  *f = (ficha_t){*m, c, puerto};
  CFDataRef d = CFDataCreateWithBytesNoCopy(NULL, (const UInt8 *)f, sizeof *f, a);
  CFRelease(a);
  if (!d) free(f);
  return (IOSurfaceRef)d;
}

static uint32_t numero(CFDictionaryRef d, CFStringRef k, uint32_t si_no) {
  CFNumberRef n = CFDictionaryGetValue(d, k);
  int64_t v;
  if (!n) return si_no;
  return CFNumberGetValue(n, kCFNumberSInt64Type, &v) && v >= 0 && v <= 0x7fffffff ? (uint32_t)v : 0;
}

IOSurfaceRef IOSurfaceCreate(CFDictionaryRef d) {
  static volatile int32_t cuenta;
  medidas_t m = {.marca = kMarca};
  m.formato = numero(d, kIOSurfacePixelFormat, 0);
  CFNumberRef n = CFDictionaryGetValue(d, kIOSurfacePixelFormat);
  if (n) { int32_t v = 0; CFNumberGetValue(n, kCFNumberSInt32Type, &v); m.formato = v; }  // Cuatro letras: puede pasar de 0x7fffffff
  m.p[0].ancho = numero(d, kIOSurfaceWidth, 0);
  m.p[0].alto = numero(d, kIOSurfaceHeight, 0);
  CFArrayRef planos = CFDictionaryGetValue(d, kIOSurfacePlaneInfo);
  uint64_t bytes = 0;
  if (planos) {
    CFIndex c = CFArrayGetCount(planos);
    if (c < 1 || c > kPlanos) return NULL;
    m.planos = c;
    for (CFIndex i = 0; i < c; i++) {
      CFDictionaryRef q = CFArrayGetValueAtIndex(planos, i);
      plano_t *p = &m.p[i];
      p->ancho = numero(q, kIOSurfacePlaneWidth, 0);
      p->alto = numero(q, kIOSurfacePlaneHeight, 0);
      p->elemento = numero(q, kIOSurfacePlaneBytesPerElement, 1);
      p->fila = numero(q, kIOSurfacePlaneBytesPerRow, 0);
      p->desde = numero(q, kIOSurfacePlaneOffset, 0);
      uint64_t fin = (uint64_t)p->desde + (uint64_t)p->fila * p->alto;
      if (fin > bytes) bytes = fin;
    }
  } else {
    m.p[0].elemento = numero(d, kIOSurfaceBytesPerElement, 1);
    uint64_t justa = IOSurfaceAlignProperty(kIOSurfaceBytesPerRow, (size_t)m.p[0].ancho * m.p[0].elemento);
    m.p[0].fila = numero(d, kIOSurfaceBytesPerRow, justa);
    bytes = (uint64_t)m.p[0].fila * m.p[0].alto;
  }
  if (bytes > 0x40000000) return NULL;
  m.bytes = numero(d, kIOSurfaceAllocSize, bytes);
  m.id = ((uint32_t)getpid() << 16) ^ (uint32_t)OSAtomicIncrement32(&cuenta);
  if (!valen(&m)) return NULL;

  vm_address_t a = 0;
  memory_object_size_t t = total(&m);
  mach_port_t puerto = MACH_PORT_NULL;
  if (vm_allocate(mach_task_self(), &a, t, VM_FLAGS_ANYWHERE)) return NULL;
  kern_return_t e = mach_make_memory_entry_64(mach_task_self(), &t, a, VM_PROT_READ | VM_PROT_WRITE, &puerto, MACH_PORT_NULL);
  if (!e && t < total(&m)) { mach_port_deallocate(mach_task_self(), puerto); e = KERN_FAILURE; }
  if (e) { vm_deallocate(mach_task_self(), a, total(&m)); return NULL; }
  ((cabecera_t *)a)->m = m;
  IOSurfaceRef s = envuelve(&m, (cabecera_t *)a, puerto);
  if (!s) { vm_deallocate(mach_task_self(), a, total(&m)); mach_port_deallocate(mach_task_self(), puerto); }
  return s;
}

mach_port_t IOSurfaceCreateMachPort(IOSurfaceRef s) {
  mach_port_t p = de(s)->puerto;
  return mach_port_mod_refs(mach_task_self(), p, MACH_PORT_RIGHT_SEND, 1) ? MACH_PORT_NULL : p;
}
// Si la memoria es menor de lo que dice su cabecera, el segundo vm_map falla.
IOSurfaceRef IOSurfaceLookupFromMachPort(mach_port_t p) {
  const vm_prot_t lee = VM_PROT_READ, todo = VM_PROT_READ | VM_PROT_WRITE;
  vm_address_t a = 0;
  medidas_t m;
  if (!MACH_PORT_VALID(p) || vm_map(mach_task_self(), &a, vm_page_size, 0, VM_FLAGS_ANYWHERE, p, 0, FALSE, lee, lee, VM_INHERIT_NONE)) return NULL;
  memcpy(&m, (void *)a, sizeof m);
  vm_deallocate(mach_task_self(), a, vm_page_size);
  a = 0;
  if (!valen(&m) || vm_map(mach_task_self(), &a, total(&m), 0, VM_FLAGS_ANYWHERE, p, 0, FALSE, todo, todo, VM_INHERIT_NONE)) return NULL;
  IOSurfaceRef s = mach_port_mod_refs(mach_task_self(), p, MACH_PORT_RIGHT_SEND, 1) ? NULL : envuelve(&m, (cabecera_t *)a, p);
  if (!s) vm_deallocate(mach_task_self(), a, total(&m));
  return s;
}

CFTypeID IOSurfaceGetTypeID(void) { return CFDataGetTypeID(); }
size_t IOSurfaceAlignProperty(CFStringRef k, size_t v) {
  Boolean fila = CFEqual(k, kIOSurfaceBytesPerRow) || CFEqual(k, kIOSurfacePlaneBytesPerRow) || CFEqual(k, kIOSurfacePlaneOffset);
  return fila ? (v + 63) & ~(size_t)63 : v;
}
// No hay copia en la tarjeta gráfica con la que ponerse de acuerdo: basta con que lo escrito se vea en orden.
IOReturn IOSurfaceLock(IOSurfaceRef s, IOSurfaceLockOptions o, uint32_t *n) { OSMemoryBarrier(); if (n) *n = 0; return kIOReturnSuccess; }
IOReturn IOSurfaceUnlock(IOSurfaceRef s, IOSurfaceLockOptions o, uint32_t *n) { OSMemoryBarrier(); if (n) *n = 0; return kIOReturnSuccess; }
IOSurfaceID IOSurfaceGetID(IOSurfaceRef s) { return de(s)->m.id; }
size_t IOSurfaceGetAllocSize(IOSurfaceRef s) { return de(s)->m.bytes; }
size_t IOSurfaceGetWidth(IOSurfaceRef s) { return plano(s, 0)->ancho; }
size_t IOSurfaceGetHeight(IOSurfaceRef s) { return plano(s, 0)->alto; }
size_t IOSurfaceGetBytesPerRow(IOSurfaceRef s) { return plano(s, 0)->fila; }
size_t IOSurfaceGetBytesPerElement(IOSurfaceRef s) { return plano(s, 0)->elemento; }
OSType IOSurfaceGetPixelFormat(IOSurfaceRef s) { return de(s)->m.formato; }
void *IOSurfaceGetBaseAddress(IOSurfaceRef s) { return (char *)de(s)->c + vm_page_size; }
size_t IOSurfaceGetPlaneCount(IOSurfaceRef s) { return de(s)->m.planos; }
size_t IOSurfaceGetWidthOfPlane(IOSurfaceRef s, size_t i) { return plano(s, i)->ancho; }
size_t IOSurfaceGetHeightOfPlane(IOSurfaceRef s, size_t i) { return plano(s, i)->alto; }
size_t IOSurfaceGetBytesPerRowOfPlane(IOSurfaceRef s, size_t i) { return plano(s, i)->fila; }
void *IOSurfaceGetBaseAddressOfPlane(IOSurfaceRef s, size_t i) { return (char *)IOSurfaceGetBaseAddress(s) + plano(s, i)->desde; }
void IOSurfaceIncrementUseCount(IOSurfaceRef s) { OSAtomicIncrement32Barrier(&de(s)->c->usos); }
void IOSurfaceDecrementUseCount(IOSurfaceRef s) { OSAtomicDecrement32Barrier(&de(s)->c->usos); }
Boolean IOSurfaceIsInUse(IOSurfaceRef s) { return de(s)->c->usos > 0; }
void IOSurfaceSetValue(IOSurfaceRef s, CFStringRef k, CFTypeRef v) {}

static void suelta_imagen(void *s, const void *d, size_t n) { IOSurfaceDecrementUseCount(s); CFRelease(s); }
CGImageRef FlyWebIOSurfaceCreateImage(IOSurfaceRef s) {
  if (IOSurfaceGetPixelFormat(s) != 'BGRA' || IOSurfaceGetBytesPerElement(s) != 4) return NULL;
  size_t alto = IOSurfaceGetHeight(s), fila = IOSurfaceGetBytesPerRow(s);
  CFRetain(s);
  IOSurfaceIncrementUseCount(s);
  CGDataProviderRef p = CGDataProviderCreateWithData(s, IOSurfaceGetBaseAddress(s), fila * alto, suelta_imagen);
  if (!p) { suelta_imagen(s, NULL, 0); return NULL; }
  CGColorSpaceRef e = CGDisplayCopyColorSpace(CGMainDisplayID());
  if (!e) e = CGColorSpaceCreateDeviceRGB();
  CGImageRef i = CGImageCreate(IOSurfaceGetWidth(s), alto, 8, 32, fila, e, kCGImageAlphaPremultipliedFirst | kCGBitmapByteOrder32Little, p, NULL,
                               0, kCGRenderingIntentDefault);
  CGColorSpaceRelease(e);
  CGDataProviderRelease(p);
  return i;
}
