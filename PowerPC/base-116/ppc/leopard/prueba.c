// Prueba de la capa. Cada bloque va en un proceso aparte, con un minuto de plazo: si uno falla, los demás siguen.
// Termina con 0 y «TODO bien» si todo va. «prueba <bloque>» ejecuta uno solo.
#include <dispatch/dispatch.h>
#include <mach/mach.h>
#include <pthread.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/event.h>
#include <sys/time.h>
#include <sys/wait.h>
#include <spawn.h>
#include <unistd.h>
#define SI(x) do { if (!(x)) { printf("MAL linea %d: %s\n", __LINE__, #x); fflush(stdout); exit(1); } } while (0)

static mach_port_t puerto(void) {
  mach_port_options_t o;
  mach_port_t n;
  memset(&o, 0, sizeof o);
  o.flags = MPO_INSERT_SEND_RIGHT | MPO_QLIMIT;
  o.mpl.mpl_qlimit = 1;
  SI(!mach_port_construct(mach_task_self(), &o, 0, &n));
  return n;
}
static void manda(mach_port_t p) {
  mach_msg_empty_send_t m;
  mach_msg_return_t r;
  memset(&m, 0, sizeof m);
  m.header.msgh_bits = MACH_MSGH_BITS_REMOTE(MACH_MSG_TYPE_COPY_SEND);
  m.header.msgh_remote_port = p;
  r = mach_msg(&m.header, MACH_SEND_MSG | MACH_SEND_TIMEOUT, sizeof m, 0, 0, 0, 0);
  SI(!r || r == MACH_SEND_TIMED_OUT);
}
static int saca(mach_port_t p) {
  mach_msg_empty_rcv_t m;
  mach_msg_return_t r = mach_msg(&m.header, MACH_RCV_MSG | MACH_RCV_TIMEOUT, 0, sizeof m, p, 0, 0);
  if (r && r != MACH_RCV_TIMED_OUT) printf("saca: %x\n", r);
  return !r;
}
static int mira(mach_port_t p) {
  mach_port_seqno_t s = 0; mach_msg_size_t t; mach_msg_id_t i; char x[8]; mach_msg_type_number_t n = 8;
  return !mach_port_peek(mach_task_self(), p, 0, &s, &t, &i, x, &n);
}
static void* luego(void* p) { usleep(100000); manda((mach_port_t)(uintptr_t)p); return 0; }

kern_return_t fileport_makeport(int fd, mach_port_t *p);
int fileport_makefd(mach_port_t p);
#include <fcntl.h>
static mach_msg_type_number_t nombres(void) {
  mach_port_name_array_t a; mach_port_type_array_t b; mach_msg_type_number_t n, k;
  SI(!mach_port_names(mach_task_self(), &a, &n, &b, &k));
  vm_deallocate(mach_task_self(), (vm_address_t)a, n * sizeof *a);
  vm_deallocate(mach_task_self(), (vm_address_t)b, k * sizeof *b);
  return n;
}
// Un descriptor pasa a este mismo proceso y a un hijo; al soltar el puerto no queda nada abierto.
static void vuelta(int cuenta) {
  int t[2], v, estado; char c = 0; mach_port_t p;
  // En 10.5 confstr pregunta por el puerto de arranque, que aquí se cambia. Pedida antes, la carpeta queda guardada y
  // el hijo la hereda.
  char carpeta[1024]; SI(confstr(_CS_DARWIN_USER_TEMP_DIR, carpeta, sizeof carpeta));
  SI(!pipe(t));
  SI(!fileport_makeport(t[1], &p));
  mach_msg_type_number_t antes = nombres();
  v = fileport_makefd(p); SI(v >= 0 && (fcntl(v, F_GETFD) & FD_CLOEXEC));
  SI(write(v, "a", 1) == 1 && read(t[0], &c, 1) == 1 && c == 'a'); close(v);
  mach_port_t arranque; SI(!task_get_bootstrap_port(mach_task_self(), &arranque));
  SI(!task_set_bootstrap_port(mach_task_self(), p));  // El hijo lo hereda
  pid_t hijo = fork(); SI(hijo >= 0);
  if (!hijo) {  // Solo tiene el puerto: los descriptores heredados se cierran.
    mach_port_t a;
    close(t[0]); close(t[1]);
    mach_task_self_ = task_self_trap();
    if (task_get_bootstrap_port(mach_task_self(), &a) || !a) _exit(2);
    for (int i = 0; i < 50; i++) { v = fileport_makefd(a); if (v < 0) { perror("fileport_makefd"); _exit(3); } if (write(v, "b", 1) != 1) _exit(4); close(v); }
    _exit(fileport_makefd(MACH_PORT_NULL) == -1 ? 0 : 5);
  }
  SI(!task_set_bootstrap_port(mach_task_self(), arranque));
  SI(waitpid(hijo, &estado, 0) == hijo); if (estado) printf("hijo: %x\n", estado); SI(!estado);
  for (int i = 0; i < 50; i++) SI(read(t[0], &c, 1) == 1 && c == 'b');
  close(t[1]); SI(!mach_port_deallocate(mach_task_self(), p));
  SI(read(t[0], &c, 1) == 0);  // Fin de fichero: la copia del hilo se ha cerrado.
  close(t[0]); usleep(100000); if (cuenta) SI(nombres() < antes);
}
static void descriptores(void) {
  vuelta(0);  // La primera crea puertos que se quedan, como el de respuesta del hilo que atiende
  vuelta(1);
}

static void puertos(void) {
  // Un puerto con hueco para un mensaje: segundo envío, se descarta
  mach_port_t p = puerto();
  SI(!mira(p)); manda(p); manda(p); SI(mira(p)); SI(mira(p)); SI(saca(p)); SI(!saca(p)); SI(!mira(p));
}

static void eventos(void) {
  mach_port_t p = puerto(), q = puerto();
  // kevent64: puerto que no se vacía, puerto que sí, tubo y reloj
  int k = kqueue(), t[2];
  struct kevent64_s e[4], o[4];
  mach_msg_empty_rcv_t buf;
  EV_SET64(&e[0], p, EVFILT_MACHPORT, EV_ADD, 0, 0, 7, 0, 0);
  EV_SET64(&e[1], q, EVFILT_MACHPORT, EV_ADD, MACH_RCV_MSG, 0, 8, (uintptr_t)&buf, sizeof buf);
  SI(!kevent64(k, e, 2, 0, 0, 0, 0));
  SI(kevent64(k, 0, 0, o, 4, KEVENT_FLAG_IMMEDIATE, 0) == 0);
  manda(p);
  SI(kevent64(k, 0, 0, o, 4, 0, 0) == 1 && o[0].ident == p && o[0].udata == 7 && o[0].filter == EVFILT_MACHPORT);
  SI(kevent64(k, 0, 0, o, 4, KEVENT_FLAG_IMMEDIATE, 0) == 1);  // sigue ahí hasta que se saca
  SI(saca(p));
  SI(kevent64(k, 0, 0, o, 4, KEVENT_FLAG_IMMEDIATE, 0) == 0);
  manda(q);
  SI(kevent64(k, 0, 0, o, 4, 0, 0) == 1 && o[0].ident == q && o[0].udata == 8);
  SI(kevent64(k, 0, 0, o, 4, KEVENT_FLAG_IMMEDIATE, 0) == 0);  // vaciado al avisar
  pthread_t h;
  pthread_create(&h, 0, luego, (void*)(uintptr_t)p);
  SI(kevent64(k, 0, 0, o, 4, 0, 0) == 1 && o[0].ident == p); SI(saca(p));
  pthread_join(h, 0);
  e[0].flags = EV_DELETE;
  SI(!kevent64(k, e, 1, 0, 0, 0, 0)); SI(kevent64(k, e, 1, 0, 0, 0, 0) == -1);
  manda(p); SI(kevent64(k, 0, 0, o, 4, KEVENT_FLAG_IMMEDIATE, 0) == 0); SI(saca(p));
  pipe(t);
  EV_SET64(&e[0], t[0], EVFILT_READ, EV_ADD | EV_ONESHOT, 0, 0, 0x55, 0, 0);
  SI(!kevent64(k, e, 1, 0, 0, 0, 0)); write(t[1], "x", 1);
  SI(kevent64(k, 0, 0, o, 4, 0, 0) == 1 && o[0].ident == (unsigned)t[0] && o[0].udata == 0x55 && (o[0].flags & EV_ONESHOT));
  struct timeval a, b;
  gettimeofday(&a, 0);
  EV_SET64(&e[0], 0, EVFILT_TIMER, EV_ADD | EV_ONESHOT, NOTE_USECONDS, 50000, 0, 0, 0);
  SI(!kevent64(k, e, 1, 0, 0, 0, 0));
  SI(kevent64(k, 0, 0, o, 4, 0, 0) == 1 && o[0].filter == EVFILT_TIMER);
  gettimeofday(&b, 0);
  long us = (b.tv_sec - a.tv_sec) * 1000000 + (b.tv_usec - a.tv_usec);
  printf("reloj de 50 ms: %ld us\n", us);
  SI(us >= 45000 && us < 500000);
  flyweb_kevent64_forget(k); close(k);
}

static void colas(void) {
  // Colas en orden, síncronas, y soltarlas con trabajo pendiente
  for (int v = 0; v < 200; v++) {
    __block int n = 0, orden = 1;
    dispatch_queue_t c = dispatch_queue_create("prueba", DISPATCH_QUEUE_SERIAL);
    for (int i = 0; i < 50; i++) dispatch_async(c, ^{ if (n != i) orden = 0; n++; });
    dispatch_sync(c, ^{ if (n != 50) orden = 0; });
    SI(orden && n == 50);
    dispatch_semaphore_t s = dispatch_semaphore_create(0);
    dispatch_async(c, ^{ dispatch_semaphore_signal(s); });
    dispatch_release(c);
    SI(!dispatch_semaphore_wait(s, DISPATCH_TIME_FOREVER));
    SI(dispatch_semaphore_wait(s, dispatch_time(DISPATCH_TIME_NOW, 1000000)));
    dispatch_release(s);
  }
}

static void fuentes_puerto(void) {
  mach_port_t p = puerto();
  // Fuente de puerto: avisa, cancela y no vuelve a llamar después de cancelada
  for (int v = 0; v < 200; v++) {
    __block int veces = 0, cancelada = 0, tarde = 0;
    dispatch_queue_t c = dispatch_queue_create("prueba", DISPATCH_QUEUE_SERIAL);
    dispatch_semaphore_t s = dispatch_semaphore_create(0), fin = dispatch_semaphore_create(0);
    dispatch_source_t f = dispatch_source_create(DISPATCH_SOURCE_TYPE_MACH_RECV, p, 0, c);
    dispatch_source_set_event_handler(f, ^{ if (cancelada) tarde = 1; if (saca(p)) { veces++; dispatch_semaphore_signal(s); } });
    dispatch_source_set_cancel_handler(f, ^{ cancelada = 1; dispatch_semaphore_signal(fin); });
    dispatch_resume(f);
    for (int i = 0; i < 3; i++) { manda(p); SI(!dispatch_semaphore_wait(s, dispatch_time(DISPATCH_TIME_NOW, 5000000000ll))); }
    if (v & 1) manda(p);  // con un aviso en vuelo
    dispatch_source_cancel(f); SI(dispatch_source_testcancel(f)); dispatch_release(f);
    SI(!dispatch_semaphore_wait(fin, dispatch_time(DISPATCH_TIME_NOW, 5000000000ll)));
    dispatch_sync(c, ^{});
    SI(!tarde && veces >= 3 && veces <= 4);
    saca(p);
    dispatch_release(c); dispatch_release(s); dispatch_release(fin);
  }
}

static void fuentes_proceso(void) {
  // Fin de un proceso, vivo y ya terminado
  for (int v = 0; v < 2; v++) {
    pid_t h = fork();
    if (!h) { if (!v) usleep(200000); _exit(0); }
    if (v) usleep(200000);
    dispatch_semaphore_t s = dispatch_semaphore_create(0);
    dispatch_source_t f = dispatch_source_create(DISPATCH_SOURCE_TYPE_PROC, h, DISPATCH_PROC_EXIT, dispatch_get_global_queue(0, 0));
    dispatch_source_set_event_handler(f, ^{ dispatch_semaphore_signal(s); });
    dispatch_resume(f);
    SI(!dispatch_semaphore_wait(s, dispatch_time(DISPATCH_TIME_NOW, 5000000000ll)));
    dispatch_release(f); waitpid(h, 0, 0);
  }
}

static void hilos(void) {
  char nombre[8]; uint64_t id = 0;
  pthread_setname_np("x"); pthread_getname_np(pthread_self(), nombre, 8); SI(!pthread_threadid_np(0, &id) && id);
}

extern char **environ;
int main(int n, char **v) {
  static const struct { const char *nombre; void (*f)(void); } b[] = {{"puertos", puertos}, {"kevent64", eventos}, {"colas", colas},
    {"fuentes_puerto", fuentes_puerto}, {"fuentes_proceso", fuentes_proceso}, {"hilos", hilos}, {"descriptores", descriptores}};
  int mal = 0, visto = 0;
  for (unsigned i = 0; i < sizeof b / sizeof *b; i++) {
    if (n > 1) {
      if (!strcmp(v[1], b[i].nombre)) { visto = 1; alarm(60); b[i].f(); }
      continue;
    }
    char *a[] = {v[0], (char *)b[i].nombre, 0}; pid_t h; int e = -1;
    if (!posix_spawn(&h, v[0], 0, 0, a, environ)) waitpid(h, &e, 0);
    if (e) mal++;
    if (e && e != -1 && WIFSIGNALED(e)) printf("%s: MAL, señal %d%s\n", b[i].nombre, WTERMSIG(e), WTERMSIG(e) == SIGALRM ? " (un minuto sin acabar)" : "");
    else printf("%s: %s\n", b[i].nombre, e ? "MAL" : "bien");
    fflush(stdout);
  }
  if (n > 1) return !visto;
  printf(mal ? "%d bloques MAL\n" : "TODO bien\n", mal);
  return !!mal;
}
