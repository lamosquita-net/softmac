// Lo que falta en Leopard 10.5 y usa Chromium. Lo de V8 (reloj, posix_memalign, arc4random_buf) está en PowerPC/v8/guiones/compat.
#include <Availability.h>
#include <dirent.h>
#include <CoreServices/CoreServices.h>
#include <errno.h>
#include <fcntl.h>
#include <mach/mach.h>
#include <mach/thread_switch.h>
#include <os/lock.h>
#include <pthread.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/syscall.h>
#include <unistd.h>

int pthread_threadid_np(pthread_t t, uint64_t* id) {
  // El puerto Mach del hilo es único mientras el hilo vive.
  *id = pthread_mach_thread_np(t ? t : pthread_self());
  return 0;
}
// En 10.5 es solo una macro; la biblioteca de Rust la llama como función.
#undef dirfd
int dirfd(DIR* d) { return d->__dd_fd; }
int pthread_setname_np(const char* name) { (void)name; return 0; }
int pthread_getname_np(pthread_t t, char* b, size_t n) { (void)t; if (n) b[0] = 0; return 0; }

kern_return_t mach_port_construct(mach_port_t task, mach_port_options_t* o, uint64_t ctx, mach_port_t* name) {
  kern_return_t k = mach_port_allocate(task, MACH_PORT_RIGHT_RECEIVE, name);
  (void)ctx;
  if (k) return k;
  if (o->mpl.mpl_qlimit) k = mach_port_set_attributes(task, *name, MACH_PORT_LIMITS_INFO, (mach_port_info_t)&o->mpl, MACH_PORT_LIMITS_INFO_COUNT);
  if (!k && (o->flags & MPO_INSERT_SEND_RIGHT)) k = mach_port_insert_right(task, *name, *name, MACH_MSG_TYPE_MAKE_SEND);
  if (k) mach_port_mod_refs(task, *name, MACH_PORT_RIGHT_RECEIVE, -1);
  return k;
}

kern_return_t mach_port_peek(mach_port_t task, mach_port_t name, unsigned tr, mach_port_seqno_t* seq, mach_msg_size_t* size,
                             mach_msg_id_t* id, mach_msg_trailer_info_t info, mach_msg_type_number_t* n) {
  // Con MACH_RCV_LARGE y sin sitio, el mensaje se queda en la cola.
  mach_msg_empty_rcv_t m;
  mach_msg_return_t r;
  (void)task; (void)tr; (void)seq; (void)size; (void)id; (void)info; (void)n;
  memset(&m, 0, sizeof m);
  r = mach_msg(&m.header, MACH_RCV_MSG | MACH_RCV_LARGE | MACH_RCV_TIMEOUT, 0, 0, name, 0, MACH_PORT_NULL);
  if (r == MACH_RCV_TOO_LARGE) return KERN_SUCCESS;
  return r == MACH_RCV_TIMED_OUT ? KERN_FAILURE : r;
}

// Lo que clang llama para __builtin_available.
int32_t __isPlatformVersionAtLeast(uint32_t p, uint32_t mayor, uint32_t menor, uint32_t sub) {
  static SInt32 v[3];
  (void)p;
  if (!v[0]) {
    SInt32 a = 10, b = 5, c = 0;
    Gestalt(gestaltSystemVersionMinor, &b);
    Gestalt(gestaltSystemVersionBugFix, &c);
    Gestalt(gestaltSystemVersionMajor, &a);
    v[2] = c; v[1] = b; v[0] = a;
  }
  if ((uint32_t)v[0] != mayor) return (uint32_t)v[0] > mayor;
  if ((uint32_t)v[1] != menor) return (uint32_t)v[1] > menor;
  return (uint32_t)v[2] >= sub;
}
int32_t __isOSVersionAtLeast(int32_t a, int32_t b, int32_t c) { return __isPlatformVersionAtLeast(1, a, b, c); }

// De 10.12, con las llamadas al sistema que 10.5 ya tenía.
int pthread_chdir_np(const char* d) { return syscall(SYS___pthread_chdir, d); }
int pthread_fchdir_np(int fd) { return syscall(SYS___pthread_fchdir, fd); }

int getentropy(void* p, size_t n) {
  int f = open("/dev/urandom", O_RDONLY), g;
  char* d = p;
  if (f < 0) return -1;
  while (n) {
    ssize_t k = read(f, d, n);
    if (k < 0 && errno == EINTR) continue;
    if (k <= 0) break;
    d += k;
    n -= k;
  }
  g = errno;
  close(f);
  errno = g;
  return n ? -1 : 0;
}

void flyweb_unfair_lock_slow(os_unfair_lock_t l) {
  // SWITCH_OPTION_DEPRESS baja la prioridad un momento, para que corra quien tiene el cerrojo.
  for (int i = 0; !os_unfair_lock_trylock(l); i++) thread_switch(MACH_PORT_NULL, i < 8 ? SWITCH_OPTION_NONE : SWITCH_OPTION_DEPRESS, 1);
}

// ---- Tipos de fichero (10.10) ----
#include <CoreServices/CoreServices.h>
CFArrayRef UTTypeCopyAllTagsWithClass(CFStringRef uti, CFStringRef clase) {
  CFDictionaryRef d = uti ? UTTypeCopyDeclaration(uti) : NULL;
  if (!d) return NULL;
  CFArrayRef r = NULL;
  CFDictionaryRef tags = CFDictionaryGetValue(d, kUTTypeTagSpecificationKey);
  CFTypeRef v = tags && CFGetTypeID(tags) == CFDictionaryGetTypeID() ? CFDictionaryGetValue(tags, clase) : NULL;
  if (v && CFGetTypeID(v) == CFArrayGetTypeID()) r = CFRetain(v);
  else if (v && CFGetTypeID(v) == CFStringGetTypeID()) r = CFArrayCreate(NULL, &v, 1, &kCFTypeArrayCallBacks);
  CFRelease(d);
  return r;
}

// ---- Descriptores guardados (10.9) ----
// 10.5 no los tiene: el descriptor queda sin guarda, y cerrar es cerrar.
#include <errno.h>
#include <fcntl.h>
#include <unistd.h>
int change_fdguard_np(int fd, const uint64_t *guard, unsigned flags, const uint64_t *nguard, unsigned nflags, int *fdflags) {
  const int f = fcntl(fd, F_GETFD);
  if (f == -1) return -1;
  if (fdflags) *fdflags = f;
  return 0;
}
int guarded_close_np(int fd, const uint64_t *guard) { return close(fd); }

// Lo llama la zona protegida cuando no puede seguir. El de Apple deja el texto en el informe de fallos; aquí sale por la salida de errores.
void abort_report_np(const char* f, ...) {
  va_list a;
  va_start(a, f);
  vfprintf(stderr, f, a);
  va_end(a);
  fputc('\n', stderr);
  abort();
}
