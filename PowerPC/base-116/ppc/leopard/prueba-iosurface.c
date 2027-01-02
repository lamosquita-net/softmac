// IOSurface entre dos procesos: el padre crea la superficie y pasa su puerto a un hijo aparte, que la abre, la lee y dibuja en ella.
// También lo que no se puede aceptar de otro proceso: memoria corta, marca falsa y medidas cambiadas después de abrirla.
// Sin ventanas. Uso: prueba-iosurface   (acaba con «IOSURFACE: n bien, 0 mal»)
#include <ApplicationServices/ApplicationServices.h>
#include <IOSurface/IOSurfaceRef.h>
#include <mach/mach.h>
#include <servers/bootstrap.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;
extern CGImageRef FlyWebIOSurfaceCreateImage(IOSurfaceRef);
static int bien, mal;
static const char *quien = "padre";
#define SI(c) do { if (c) bien++; else { mal++; printf("MAL %s, línea %d: %s\n", quien, __LINE__, #c); } } while (0)
enum { HOLA = 1, DIBUJA, PLANOS, CORTA, FALSA, CAMBIA, CAMBIADA, SUELTA, VUELTAS, ADIOS, HECHO = 100 };
enum { ANCHO = 37, ALTO = 21 };  // impares: la fila no acaba justo

typedef struct { mach_msg_header_t h; mach_msg_body_t b; mach_msg_port_descriptor_t p; int32_t orden, valor; } carta_t;
typedef struct { carta_t c; mach_msg_trailer_t t; char hueco[64]; } buzon_t;

static void manda(mach_port_t a, int orden, int valor, mach_port_t lleva, int como) {
  carta_t c; memset(&c, 0, sizeof c);
  c.h.msgh_bits = MACH_MSGH_BITS(MACH_MSG_TYPE_COPY_SEND, 0) | MACH_MSGH_BITS_COMPLEX;
  c.h.msgh_size = sizeof c; c.h.msgh_remote_port = a; c.b.msgh_descriptor_count = 1;
  c.p.name = lleva; c.p.disposition = como; c.p.type = MACH_MSG_PORT_DESCRIPTOR; c.orden = orden; c.valor = valor;
  kern_return_t e = mach_msg(&c.h, MACH_SEND_MSG | MACH_SEND_TIMEOUT, sizeof c, 0, MACH_PORT_NULL, 20000, MACH_PORT_NULL);
  if (e) { printf("MAL %s: no se manda %d: %x\n", quien, orden, e); exit(2); }
}
static int recibe(mach_port_t en, int *valor, mach_port_t *trae) {
  buzon_t z; memset(&z, 0, sizeof z);
  kern_return_t e = mach_msg(&z.c.h, MACH_RCV_MSG | MACH_RCV_TIMEOUT, 0, sizeof z, en, 60000, MACH_PORT_NULL);
  if (e) { printf("MAL %s: no llega nada: %x\n", quien, e); exit(3); }
  if (valor) *valor = z.c.valor;
  if (trae) *trae = z.c.p.name; else if (MACH_PORT_VALID(z.c.p.name)) mach_port_deallocate(mach_task_self(), z.c.p.name);
  return z.c.orden;
}
static uint8_t muestra(int x, int y, int k) { return (uint8_t)(x * 7 + y * 13 + k * 61 + 5); }
static int puertos(void) {
  mach_port_name_array_t n; mach_port_type_array_t t; mach_msg_type_number_t cn, ct;
  if (mach_port_names(mach_task_self(), &n, &cn, &t, &ct)) return -1;
  vm_deallocate(mach_task_self(), (vm_address_t)n, cn * sizeof *n); vm_deallocate(mach_task_self(), (vm_address_t)t, ct * sizeof *t);
  return cn;
}
static long memoria(void) {  // tamaño virtual: lo que se queda sin soltar se ve aunque no se toque
  struct task_basic_info i; mach_msg_type_number_t n = TASK_BASIC_INFO_COUNT;
  return task_info(mach_task_self(), TASK_BASIC_INFO, (task_info_t)&i, &n) ? -1 : (long)(i.virtual_size >> 10);
}
static IOSurfaceRef crea(int ancho, int alto) {
  int32_t v[] = {ancho, alto, 4, 'BGRA'};
  const void *k[] = {kIOSurfaceWidth, kIOSurfaceHeight, kIOSurfaceBytesPerElement, kIOSurfacePixelFormat}; const void *n[4];
  for (int i = 0; i < 4; i++) n[i] = CFNumberCreate(NULL, kCFNumberSInt32Type, &v[i]);
  CFDictionaryRef d = CFDictionaryCreate(NULL, k, n, 4, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
  for (int i = 0; i < 4; i++) CFRelease(n[i]);
  IOSurfaceRef s = IOSurfaceCreate(d); CFRelease(d); return s;
}
static IOSurfaceRef crea_planos(void) {
  int32_t v[2][4] = {{ANCHO, ALTO, 64, 0}, {19, 11, 64, 64 * ALTO}}; int32_t f = '420v';
  const void *k[] = {kIOSurfacePlaneWidth, kIOSurfacePlaneHeight, kIOSurfacePlaneBytesPerRow, kIOSurfacePlaneOffset, kIOSurfacePlaneBytesPerElement};
  const void *q[2];
  for (int j = 0; j < 2; j++) {
    int32_t e = j + 1; const void *n[5];
    for (int i = 0; i < 4; i++) n[i] = CFNumberCreate(NULL, kCFNumberSInt32Type, &v[j][i]);
    n[4] = CFNumberCreate(NULL, kCFNumberSInt32Type, &e);
    q[j] = CFDictionaryCreate(NULL, k, n, 5, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    for (int i = 0; i < 5; i++) CFRelease(n[i]);
  }
  int32_t a = ANCHO, h = ALTO;
  const void *kk[] = {kIOSurfaceWidth, kIOSurfaceHeight, kIOSurfacePixelFormat, kIOSurfacePlaneInfo};
  const void *nn[] = {CFNumberCreate(NULL, kCFNumberSInt32Type, &a), CFNumberCreate(NULL, kCFNumberSInt32Type, &h), CFNumberCreate(NULL, kCFNumberSInt32Type, &f),
                      CFArrayCreate(NULL, q, 2, &kCFTypeArrayCallBacks)};
  CFDictionaryRef d = CFDictionaryCreate(NULL, kk, nn, 4, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
  for (int i = 0; i < 4; i++) CFRelease(nn[i]);
  CFRelease(q[0]); CFRelease(q[1]);
  IOSurfaceRef s = IOSurfaceCreate(d); CFRelease(d); return s;
}
static CGContextRef lienzo(void *b, size_t fila, CGColorSpaceRef e) {
  return CGBitmapContextCreate(b, ANCHO, ALTO, 8, fila, e, kCGImageAlphaPremultipliedFirst | kCGBitmapByteOrder32Little);
}
static CGColorSpaceRef pantalla(void) { CGColorSpaceRef e = CGDisplayCopyColorSpace(CGMainDisplayID()); return e ? e : CGColorSpaceCreateDeviceRGB(); }

static int hijo(const char *nombre) {
  quien = "hijo"; mach_port_t padre = 0, yo = 0, p; IOSurfaceRef s = NULL; int v, orden;
  if (bootstrap_look_up(bootstrap_port, (char *)nombre, &padre)) { printf("MAL hijo: no encuentra al padre\n"); return 4; }
  SI(!mach_port_allocate(mach_task_self(), MACH_PORT_RIGHT_RECEIVE, &yo));
  manda(padre, HOLA, getpid(), yo, MACH_MSG_TYPE_MAKE_SEND);
  int p0 = 0; long m0 = 0;
  while ((orden = recibe(yo, &v, &p)) != ADIOS) {
    int antes = mal, da = 0;
    switch (orden) {
      case DIBUJA: {
        s = IOSurfaceLookupFromMachPort(p); SI(s); if (!s) break;
        SI((int)IOSurfaceGetID(s) == v); SI(IOSurfaceGetWidth(s) == ANCHO); SI(IOSurfaceGetHeight(s) == ALTO);
        SI(IOSurfaceGetBytesPerElement(s) == 4); SI(IOSurfaceGetPixelFormat(s) == 'BGRA'); SI(IOSurfaceGetPlaneCount(s) == 0);
        size_t fila = IOSurfaceGetBytesPerRow(s); uint8_t *b = IOSurfaceGetBaseAddress(s); int dif = 0;
        SI(fila == ((ANCHO * 4 + 63) & ~63u));
        IOSurfaceLock(s, 0, NULL);
        for (int y = 0; y < ALTO; y++) for (int x = 0; x < ANCHO * 4; x++) dif += b[y * fila + x] != muestra(x, y, 0);
        SI(dif == 0);
        CGColorSpaceRef e = pantalla(); CGContextRef c = lienzo(b, fila, e); SI(c); if (!c) break;
        const CGFloat azul[] = {0, 0, 1, 1}, rojo[] = {1, 0, 0, 1};
        CGContextSetFillColorSpace(c, e); CGContextSetFillColor(c, azul); CGContextFillRect(c, CGRectMake(0, 0, ANCHO, ALTO));
        CGContextSetFillColor(c, rojo); CGContextFillRect(c, CGRectMake(0, ALTO - 5, 10, 5));  // arriba a la izquierda: CoreGraphics cuenta desde abajo
        CGContextFlush(c); CGContextRelease(c); CGColorSpaceRelease(e);
        IOSurfaceUnlock(s, 0, NULL); IOSurfaceIncrementUseCount(s);
        break;
      }
      case SUELTA: IOSurfaceDecrementUseCount(s); CFRelease(s); s = NULL; break;
      case PLANOS: {
        IOSurfaceRef q = IOSurfaceLookupFromMachPort(p); SI(q); if (!q) break;
        SI(IOSurfaceGetPlaneCount(q) == 2); SI(IOSurfaceGetPixelFormat(q) == '420v');
        SI(IOSurfaceGetWidthOfPlane(q, 1) == 19); SI(IOSurfaceGetHeightOfPlane(q, 1) == 11); int dif = 0;
        for (int k = 0; k < 2; k++) {
          uint8_t *b = IOSurfaceGetBaseAddressOfPlane(q, k); size_t f = IOSurfaceGetBytesPerRowOfPlane(q, k); SI(f == 64);
          for (size_t y = 0; y < IOSurfaceGetHeightOfPlane(q, k); y++) for (size_t x = 0; x < IOSurfaceGetWidthOfPlane(q, k) * (k + 1); x++) dif += b[y * f + x] != muestra(x, y, k);
        }
        SI(dif == 0); CFRelease(q); break;
      }
      case CORTA: case FALSA: { IOSurfaceRef q = IOSurfaceLookupFromMachPort(p); SI(!q); if (q) CFRelease(q); break; }
      case CAMBIA: s = IOSurfaceLookupFromMachPort(p); SI(s); break;
      case CAMBIADA:  // el padre ha escrito medidas enormes en la cabecera: aquí siguen las que se comprobaron
        SI(s && IOSurfaceGetWidth(s) == ANCHO && IOSurfaceGetHeight(s) == ALTO && IOSurfaceGetAllocSize(s) < 65536);
        if (s) CFRelease(s); s = NULL; break;
      case VUELTAS: {
        IOSurfaceRef q = IOSurfaceLookupFromMachPort(p); SI(q);
        if (q) { ((uint8_t *)IOSurfaceGetBaseAddress(q))[v] = (uint8_t)(v + 1); CFRelease(q); }
        if (v == 20) { p0 = puertos(); m0 = memoria(); }
        if (v == 499) { int d = puertos() - p0; long m = memoria() - m0; printf("hijo: en 480 vueltas, %d puertos y %ld KB de más\n", d, m); SI(d <= 2); SI(m < 1900); }
        break;
      }
      default: SI(!"orden conocida");
    }
    if (MACH_PORT_VALID(p)) mach_port_deallocate(mach_task_self(), p);
    da = mal - antes; manda(padre, HECHO, da, MACH_PORT_NULL, MACH_MSG_TYPE_COPY_SEND);
  }
  printf("hijo: %d bien, %d mal\n", bien, mal); fflush(stdout); return mal ? 1 : 0;
}

static mach_port_t yo, suyo;
static void pide(int orden, int valor, mach_port_t lleva) {
  int v = -1; manda(suyo, orden, valor, lleva, MACH_MSG_TYPE_COPY_SEND); SI(recibe(yo, &v, NULL) == HECHO); SI(v == 0);
}
static mach_port_t entrada(const void *cabecera, uint32_t marca) {  // una sola página, con la cabecera de una superficie mayor
  vm_address_t a = 0; mach_port_t p = MACH_PORT_NULL; memory_object_size_t t = vm_page_size;
  if (vm_allocate(mach_task_self(), &a, t, VM_FLAGS_ANYWHERE)) return p;
  memcpy((void *)a, cabecera, 256); if (marca) *(uint32_t *)a = marca;
  mach_make_memory_entry_64(mach_task_self(), &t, a, VM_PROT_READ | VM_PROT_WRITE, &p, MACH_PORT_NULL);
  return p;
}
int main(int c, char **v) {
  setvbuf(stdout, NULL, _IOLBF, 0);
  if (c == 3 && !strcmp(v[1], "hijo")) return hijo(v[2]);
  char nombre[64]; snprintf(nombre, sizeof nombre, "net.flyweb.prueba.iosurface.%d", getpid());
  SI(!mach_port_allocate(mach_task_self(), MACH_PORT_RIGHT_RECEIVE, &yo)); SI(!mach_port_insert_right(mach_task_self(), yo, yo, MACH_MSG_TYPE_MAKE_SEND));
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
  kern_return_t e = bootstrap_register(bootstrap_port, nombre, yo); if (e) { printf("MAL: bootstrap_register: %d\n", e); return 5; }
  pid_t h; char *a[] = {v[0], "hijo", nombre, NULL}; if (posix_spawn(&h, v[0], NULL, NULL, a, environ)) { printf("MAL: no arranca el hijo\n"); return 6; }
  int w; SI(recibe(yo, &w, &suyo) == HOLA); SI(w == h);

  IOSurfaceRef s = crea(ANCHO, ALTO); SI(s); if (!s) return 7;
  size_t fila = IOSurfaceGetBytesPerRow(s); uint8_t *b = IOSurfaceGetBaseAddress(s);
  for (int y = 0; y < ALTO; y++) for (int x = 0; x < ANCHO * 4; x++) b[y * fila + x] = muestra(x, y, 0);
  mach_port_t p = IOSurfaceCreateMachPort(s); SI(MACH_PORT_VALID(p)); SI(!IOSurfaceIsInUse(s));
  pide(DIBUJA, IOSurfaceGetID(s), p); mach_port_deallocate(mach_task_self(), p);
  SI(IOSurfaceIsInUse(s));  // lo ha marcado el otro proceso
  const uint8_t azul[] = {255, 0, 0, 255}, rojo[] = {0, 0, 255, 255}; int dif = 0;  // en memoria, B G R A
  for (int y = 0; y < ALTO; y++) for (int x = 0; x < ANCHO; x++) dif += !!memcmp(b + y * fila + x * 4, x < 10 && y < 5 ? rojo : azul, 4);
  SI(dif == 0);
  CGImageRef i = FlyWebIOSurfaceCreateImage(s); SI(i);
  uint8_t *o = calloc(ALTO, ANCHO * 4); CGColorSpaceRef cs = pantalla();  // y por la vía de la ventana: otro lienzo, con el orden del procesador
  CGContextRef x = CGBitmapContextCreate(o, ANCHO, ALTO, 8, ANCHO * 4, cs, kCGImageAlphaPremultipliedFirst | kCGBitmapByteOrder32Host); SI(x);
  CGContextDrawImage(x, CGRectMake(0, 0, ANCHO, ALTO), i); CGContextFlush(x); dif = 0;
  for (int k = 0; k < ALTO * ANCHO; k++) dif += ((uint32_t *)o)[k] != (k % ANCHO < 10 && k / ANCHO < 5 ? 0xffff0000u : 0xff0000ffu);
  SI(dif == 0); CGContextRelease(x); CGColorSpaceRelease(cs); CGImageRelease(i); free(o);
  pide(SUELTA, 0, MACH_PORT_NULL); SI(!IOSurfaceIsInUse(s));

  IOSurfaceRef q = crea_planos(); SI(q); if (!q) return 8;
  for (int k = 0; k < 2; k++) for (size_t y = 0; y < IOSurfaceGetHeightOfPlane(q, k); y++) for (size_t n = 0; n < IOSurfaceGetWidthOfPlane(q, k) * (k + 1); n++)
    ((uint8_t *)IOSurfaceGetBaseAddressOfPlane(q, k))[y * 64 + n] = muestra(n, y, k);
  p = IOSurfaceCreateMachPort(q); pide(PLANOS, 0, p); mach_port_deallocate(mach_task_self(), p); CFRelease(q);

  p = entrada(b - vm_page_size, 0); SI(MACH_PORT_VALID(p)); pide(CORTA, 0, p); mach_port_deallocate(mach_task_self(), p);
  p = entrada(b - vm_page_size, 0x12345678); SI(MACH_PORT_VALID(p)); pide(FALSA, 0, p); mach_port_deallocate(mach_task_self(), p);
  pide(CORTA, 0, yo);  // un puerto que no es memoria
  p = IOSurfaceCreateMachPort(s); pide(CAMBIA, 0, p); mach_port_deallocate(mach_task_self(), p);
  uint32_t *m = (uint32_t *)(b - vm_page_size); for (int k = 1; k < 10; k++) m[k] = 0x7fffffff;
  pide(CAMBIADA, 0, MACH_PORT_NULL); SI(IOSurfaceGetWidth(s) == ANCHO); CFRelease(s);

  int p0 = 0; long m0 = 0;
  for (int n = 0; n < 500; n++) {
    IOSurfaceRef r = crea(200, 200); SI(r); if (!r) break;
    p = IOSurfaceCreateMachPort(r); pide(VUELTAS, n, p); mach_port_deallocate(mach_task_self(), p);
    SI(((uint8_t *)IOSurfaceGetBaseAddress(r))[n] == (uint8_t)(n + 1)); CFRelease(r);
    if (n == 20) { p0 = puertos(); m0 = memoria(); }
  }
  int d = puertos() - p0; long k = memoria() - m0; printf("padre: en 480 vueltas, %d puertos y %ld KB de más\n", d, k); SI(d <= 2); SI(k < 1900);
  manda(suyo, ADIOS, 0, MACH_PORT_NULL, MACH_MSG_TYPE_COPY_SEND); int st = -1; SI(waitpid(h, &st, 0) == h); SI(WIFEXITED(st) && WEXITSTATUS(st) == 0);
  printf("IOSURFACE: %d bien, %d mal\n", bien, mal); return mal != 0;
}
