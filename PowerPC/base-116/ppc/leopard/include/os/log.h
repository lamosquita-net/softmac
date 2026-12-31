// os_log es de 10.12: aquí va a syslog, que también se ve en Consola.
#ifndef FLYWEB_OS_LOG_H_
#define FLYWEB_OS_LOG_H_
#include <syslog.h>
typedef struct flyweb_os_log* os_log_t;
typedef int os_log_type_t;
#define OS_LOG_DEFAULT ((os_log_t)0)
#define OS_LOG_TYPE_DEFAULT LOG_WARNING
#define OS_LOG_TYPE_INFO LOG_INFO
#define OS_LOG_TYPE_DEBUG LOG_DEBUG
#define OS_LOG_TYPE_ERROR LOG_ERR
#define OS_LOG_TYPE_FAULT LOG_CRIT
#define os_log_create(s, c) ((void)(s), OS_LOG_DEFAULT)
#define os_release(o) ((void)(o))
// Chromium solo usa el formato "%{public}s" con un texto.
#define os_log_with_type(l, t, f, s) ((void)(l), syslog(t, "%s", s))
#endif
