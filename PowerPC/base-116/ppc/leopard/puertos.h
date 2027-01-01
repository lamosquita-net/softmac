// Esperar en un conjunto de puertos sin sacar el mensaje. El núcleo de 10.5.8 declara EVFILT_MACHPORT pero siempre
// contesta ENOTSUP (medido en el G5), así que kevent64.c y dispatch.c esperan con mach_msg.
#include <mach/mach.h>
#pragma GCC visibility push(hidden)
int flyweb_tiene(mach_port_t puerto);                      // ¿hay algún mensaje en la cola?
void flyweb_espera(mach_port_t conjunto, int64_t ms);      // hasta que llegue algo o pasen ms (-1: sin plazo)
mach_port_t flyweb_conjunto(mach_port_t *aviso);           // conjunto nuevo con un puerto propio para despertar a quien espera
void flyweb_avisa(mach_port_t aviso);
void flyweb_calla(mach_port_t aviso);                      // vacía los avisos
void flyweb_suelta(mach_port_t conjunto, mach_port_t aviso);
int flyweb_mete(mach_port_t puerto, mach_port_t conjunto); // 0 si va bien
#pragma GCC visibility pop
