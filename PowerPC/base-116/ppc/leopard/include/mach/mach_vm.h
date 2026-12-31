#include_next <mach/mach_vm.h>
#ifndef mach_vm_round_page
#include <mach/vm_param.h>
#define mach_vm_round_page(x) (((mach_vm_offset_t)(x) + PAGE_MASK) & ~((mach_vm_offset_t)PAGE_MASK))
#define mach_vm_trunc_page(x) ((mach_vm_offset_t)(x) & ~((mach_vm_offset_t)PAGE_MASK))
#endif
