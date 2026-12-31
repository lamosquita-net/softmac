#include_next <fcntl.h>
#ifndef O_CLOEXEC
// 10.5 no lo tiene. Los descriptores ajenos los cierra el lanzador de procesos (launch_mac.cc).
#define O_CLOEXEC 0
#endif
