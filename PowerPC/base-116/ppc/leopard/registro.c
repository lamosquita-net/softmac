// Aparte, para que las macros de syslog.h no lleguen a Chromium: su LOG_INFO vale 6 y el de Chromium, 0.
#include <syslog.h>
void flyweb_syslog(int nivel, const char* t) { syslog(nivel, "%s", t); }
