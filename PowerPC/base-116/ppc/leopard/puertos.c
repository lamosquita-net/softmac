#include "puertos.h"
#include <string.h>

typedef union { mach_msg_header_t h; char hueco[sizeof(mach_msg_header_t) + MAX_TRAILER_SIZE]; } carta;

// Sin sitio y con MACH_RCV_LARGE, mach_msg vuelve con MACH_RCV_TOO_LARGE y el mensaje se queda en la cola.
// No vale mirar mps_msgcount: sube un instante antes de que el mensaje se pueda sacar.
int flyweb_tiene(mach_port_t puerto) {
  carta m;
  return mach_msg(&m.h, MACH_RCV_MSG | MACH_RCV_LARGE | MACH_RCV_TIMEOUT, 0, 0, puerto, 0, MACH_PORT_NULL) == MACH_RCV_TOO_LARGE;
}

void flyweb_espera(mach_port_t conjunto, int64_t ms) {
  carta m;
  if (ms > INT32_MAX) ms = INT32_MAX;
  mach_msg(&m.h, MACH_RCV_MSG | MACH_RCV_LARGE | (ms < 0 ? 0 : MACH_RCV_TIMEOUT), 0, 0, conjunto, ms < 0 ? 0 : (mach_msg_timeout_t)ms, MACH_PORT_NULL);
}

mach_port_t flyweb_conjunto(mach_port_t *aviso) {
  mach_port_t yo = mach_task_self(), c;
  if (mach_port_allocate(yo, MACH_PORT_RIGHT_PORT_SET, &c)) return MACH_PORT_NULL;
  if (mach_port_allocate(yo, MACH_PORT_RIGHT_RECEIVE, aviso)) { mach_port_mod_refs(yo, c, MACH_PORT_RIGHT_PORT_SET, -1); return MACH_PORT_NULL; }
  if (mach_port_move_member(yo, *aviso, c)) { flyweb_suelta(c, *aviso); return MACH_PORT_NULL; }
  return c;
}

void flyweb_avisa(mach_port_t aviso) {
  mach_msg_header_t h;
  memset(&h, 0, sizeof h);
  h.msgh_bits = MACH_MSGH_BITS(MACH_MSG_TYPE_MAKE_SEND_ONCE, 0);
  h.msgh_size = sizeof h;
  h.msgh_remote_port = aviso;
  // Si la cola está llena ya hay avisos de sobra.
  if (mach_msg(&h, MACH_SEND_MSG | MACH_SEND_TIMEOUT, sizeof h, 0, MACH_PORT_NULL, 0, MACH_PORT_NULL)) mach_msg_destroy(&h);
}

void flyweb_calla(mach_port_t aviso) {
  carta m;
  while (!mach_msg(&m.h, MACH_RCV_MSG | MACH_RCV_TIMEOUT, 0, sizeof m, aviso, 0, MACH_PORT_NULL)) mach_msg_destroy(&m.h);
}

void flyweb_suelta(mach_port_t conjunto, mach_port_t aviso) {
  mach_port_mod_refs(mach_task_self(), aviso, MACH_PORT_RIGHT_RECEIVE, -1);
  mach_port_mod_refs(mach_task_self(), conjunto, MACH_PORT_RIGHT_PORT_SET, -1);
}

int flyweb_mete(mach_port_t puerto, mach_port_t conjunto) {
  kern_return_t e = mach_port_insert_member(mach_task_self(), puerto, conjunto);
  return e != KERN_SUCCESS && e != KERN_ALREADY_IN_SET;
}
