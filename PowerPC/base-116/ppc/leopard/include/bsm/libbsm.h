#include_next <bsm/libbsm.h>
#ifndef FLYWEB_LIBBSM_H_
#define FLYWEB_LIBBSM_H_
#include <mach/message.h>
// De 10.6. El orden de los campos es el de audit_token_to_au32, y así no hace falta -lbsm.
static inline pid_t audit_token_to_pid(audit_token_t t) { return (pid_t)t.val[5]; }
#endif
