// os_log es de 10.12: aquí va a syslog, que también se ve en Consola.
#ifndef FLYWEB_OS_LOG_H_
#define FLYWEB_OS_LOG_H_
// No incluye syslog.h: sus macros LOG_INFO, LOG_WARNING... pisarían las constantes de base/logging.h.
#ifdef __cplusplus
extern "C"
#endif
void flyweb_syslog(int nivel, const char* t);
typedef struct flyweb_os_log* os_log_t;
typedef int os_log_type_t;
#define OS_LOG_DEFAULT ((os_log_t)0)
#define OS_LOG_TYPE_DEFAULT 4
#define OS_LOG_TYPE_INFO 6
#define OS_LOG_TYPE_DEBUG 7
#define OS_LOG_TYPE_ERROR 3
#define OS_LOG_TYPE_FAULT 2
#define os_log_create(s, c) ((void)(s), OS_LOG_DEFAULT)
#define os_release(o) ((void)(o))
// Chromium solo usa el formato "%{public}s" con un texto.
#define os_log_with_type(l, t, f, s) ((void)(l), flyweb_syslog(t, s))
#endif
