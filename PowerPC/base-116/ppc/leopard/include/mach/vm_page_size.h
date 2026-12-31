#ifndef FLYWEB_VM_PAGE_SIZE_H_
#define FLYWEB_VM_PAGE_SIZE_H_
#include <mach/mach_init.h>
#ifdef __cplusplus
extern "C" {
#endif
// En 10.5 solo existe vm_page_size. En PowerPC la página es siempre de 4 KB.
#define vm_page_shift 12
#define vm_page_mask (vm_page_size - 1)
#ifdef __cplusplus
}
#endif
#endif
