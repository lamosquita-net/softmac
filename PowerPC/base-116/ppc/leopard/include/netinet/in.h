#include_next <netinet/in.h>
#ifndef FLYWEB_IN_H_
#define FLYWEB_IN_H_
#ifndef IP_DONTFRAG
#define IP_DONTFRAG 28       // De 11.0
#endif
#ifndef IPV6_DONTFRAG
#define IPV6_DONTFRAG 62     // De 11.0
#endif
#ifndef IPV6_TCLASS
#define IPV6_TCLASS 36       // Un sistema que no la conozca devuelve error, y se atiende
#endif
#endif
