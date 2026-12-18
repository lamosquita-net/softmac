/* Datos de módulo que en Xcode genera el proyecto de kext (MODULE_NAME, MODULE_START, MODULE_STOP). */
#include <mach/mach_types.h>

extern kern_return_t _start(kmod_info_t *ki, void *data);
extern kern_return_t _stop(kmod_info_t *ki, void *data);
__private_extern__ kern_return_t Sentinel_start(kmod_info_t *ki, void *data);
__private_extern__ kern_return_t Sentinel_stop(kmod_info_t *ki, void *data);

KMOD_EXPLICIT_DECL(net.softmac.sentinel, "0.3.0", _start, _stop)
__private_extern__ kmod_start_func_t *_realmain = Sentinel_start;
__private_extern__ kmod_stop_func_t *_antimain = Sentinel_stop;
__private_extern__ int _kext_apple_cc = __APPLE_CC__;
