#include_next <mach/mach.h>
#ifndef FLYWEB_MACH_MACH_H_
#define FLYWEB_MACH_MACH_H_
#include <mach/mach_port.h>
// De 10.7 o posterior. Código en ../../leopard.c.
typedef char* mach_msg_trailer_info_t;
#include <mach/mach_vm.h>
#ifndef MACH_RCV_LARGE_IDENTITY
#define MACH_RCV_LARGE_IDENTITY 0x8   // solo lo nombra una rama que no se usa
#endif
#ifndef VM_PROT_IS_MASK
#define VM_PROT_IS_MASK 0
#endif
#define MPO_QLIMIT 0x02
#define MPO_INSERT_SEND_RIGHT 0x10
typedef struct mach_port_options {
  uint32_t flags;
  mach_port_limits_t mpl;
  uint64_t reserved[2];
} mach_port_options_t;
#ifdef __cplusplus
extern "C" {
#endif
kern_return_t mach_port_construct(mach_port_t task, mach_port_options_t* o, uint64_t ctx, mach_port_t* name);
// Solo dice si hay un mensaje esperando: no rellena nada más.
kern_return_t mach_port_peek(mach_port_t task, mach_port_t name, unsigned trailer, mach_port_seqno_t* seq, mach_msg_size_t* size,
                             mach_msg_id_t* id, mach_msg_trailer_info_t info, mach_msg_type_number_t* n);
#ifdef __cplusplus
}
#endif
#endif
#ifndef TASK_POWER_INFO   // De 10.9. El núcleo de 10.5 contesta con un error.
#define TASK_POWER_INFO 21
struct task_power_info {
  uint64_t total_user, total_system, task_interrupt_wakeups, task_platform_idle_wakeups, task_timer_wakeups_bin_1, task_timer_wakeups_bin_2;
};
typedef struct task_power_info task_power_info_data_t;
#define TASK_POWER_INFO_COUNT ((mach_msg_type_number_t)(sizeof(task_power_info_data_t) / sizeof(natural_t)))
#endif
