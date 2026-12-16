/* Datos de módulo que en Xcode genera el proyecto de kext (MODULE_NAME, MODULE_START, MODULE_STOP). */
#include <mach/mach_types.h>

extern kern_return_t _start(kmod_info_t *ki, void *data);
extern kern_return_t _stop(kmod_info_t *ki, void *data);
__private_extern__ kern_return_t CentinelaG5_start(kmod_info_t *ki, void *data);
__private_extern__ kern_return_t CentinelaG5_stop(kmod_info_t *ki, void *data);

KMOD_EXPLICIT_DECL(net.softmac.centinelag5, "0.1.0", _start, _stop)
__private_extern__ kmod_start_func_t *_realmain = CentinelaG5_start;
__private_extern__ kmod_stop_func_t *_antimain = CentinelaG5_stop;
__private_extern__ int _kext_apple_cc = __APPLE_CC__;
