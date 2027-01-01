// IOSurface es de 10.6. Aquí es memoria compartida con una cabecera; lo que Chromium usa de él está en iosurface.c.
#ifndef FLYWEB_IOSURFACE_IOSURFACEREF_H_
#define FLYWEB_IOSURFACE_IOSURFACEREF_H_
#include <ApplicationServices/ApplicationServices.h>
#include <IOKit/IOReturn.h>
#include <mach/mach.h>
#ifdef __cplusplus
extern "C" {
#endif
typedef struct __IOSurface* IOSurfaceRef;
typedef uint32_t IOSurfaceID;
typedef uint32_t IOSurfaceLockOptions;
enum { kIOSurfaceLockReadOnly = 1, kIOSurfaceLockAvoidSync = 2 };
#define kIOSurfaceAllocSize CFSTR("IOSurfaceAllocSize")
#define kIOSurfaceWidth CFSTR("IOSurfaceWidth")
#define kIOSurfaceHeight CFSTR("IOSurfaceHeight")
#define kIOSurfaceBytesPerRow CFSTR("IOSurfaceBytesPerRow")
#define kIOSurfaceBytesPerElement CFSTR("IOSurfaceBytesPerElement")
#define kIOSurfacePixelFormat CFSTR("IOSurfacePixelFormat")
#define kIOSurfacePlaneInfo CFSTR("IOSurfacePlaneInfo")
#define kIOSurfacePlaneWidth CFSTR("IOSurfacePlaneWidth")
#define kIOSurfacePlaneHeight CFSTR("IOSurfacePlaneHeight")
#define kIOSurfacePlaneBytesPerRow CFSTR("IOSurfacePlaneBytesPerRow")
#define kIOSurfacePlaneBytesPerElement CFSTR("IOSurfacePlaneBytesPerElement")
#define kIOSurfacePlaneOffset CFSTR("IOSurfacePlaneOffset")
#define kIOSurfacePlaneSize CFSTR("IOSurfacePlaneSize")

CFTypeID IOSurfaceGetTypeID(void);
IOSurfaceRef IOSurfaceCreate(CFDictionaryRef propiedades);
size_t IOSurfaceAlignProperty(CFStringRef propiedad, size_t valor);
// El puerto da acceso a la memoria de la superficie, como el de verdad.
mach_port_t IOSurfaceCreateMachPort(IOSurfaceRef s);
IOSurfaceRef IOSurfaceLookupFromMachPort(mach_port_t p);
IOReturn IOSurfaceLock(IOSurfaceRef s, IOSurfaceLockOptions o, uint32_t* semilla);
IOReturn IOSurfaceUnlock(IOSurfaceRef s, IOSurfaceLockOptions o, uint32_t* semilla);
IOSurfaceID IOSurfaceGetID(IOSurfaceRef s);
size_t IOSurfaceGetAllocSize(IOSurfaceRef s);
size_t IOSurfaceGetWidth(IOSurfaceRef s);
size_t IOSurfaceGetHeight(IOSurfaceRef s);
size_t IOSurfaceGetBytesPerRow(IOSurfaceRef s);
size_t IOSurfaceGetBytesPerElement(IOSurfaceRef s);
// La memoria compartida de 10.5 no se puede marcar como desechable: se queda, que solo cuesta memoria.
static inline kern_return_t IOSurfaceSetPurgeable(IOSurfaceRef s, uint32_t nuevo, uint32_t* viejo) {
  (void)s; (void)nuevo;
  if (viejo) *viejo = 0;
  return KERN_SUCCESS;
}
OSType IOSurfaceGetPixelFormat(IOSurfaceRef s);
void* IOSurfaceGetBaseAddress(IOSurfaceRef s);
size_t IOSurfaceGetPlaneCount(IOSurfaceRef s);
size_t IOSurfaceGetWidthOfPlane(IOSurfaceRef s, size_t i);
size_t IOSurfaceGetHeightOfPlane(IOSurfaceRef s, size_t i);
size_t IOSurfaceGetBytesPerRowOfPlane(IOSurfaceRef s, size_t i);
void* IOSurfaceGetBaseAddressOfPlane(IOSurfaceRef s, size_t i);
void IOSurfaceIncrementUseCount(IOSurfaceRef s);
void IOSurfaceDecrementUseCount(IOSurfaceRef s);
Boolean IOSurfaceIsInUse(IOSurfaceRef s);
// Sin efecto: el espacio de color no viaja, y los fotogramas se enseñan en el de la pantalla.
void IOSurfaceSetValue(IOSurfaceRef s, CFStringRef clave, CFTypeRef valor);

// No es de Apple: una imagen BGRA que lee la memoria de la superficie, sin copiarla, y la da por usada mientras existe.
CGImageRef FlyWebIOSurfaceCreateImage(IOSurfaceRef s);
#ifdef __cplusplus
}
#endif
#endif
