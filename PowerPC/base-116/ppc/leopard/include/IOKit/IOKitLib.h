#include_next <IOKit/IOKitLib.h>
#ifndef FLYWEB_IOKITLIB_H_
#define FLYWEB_IOKITLIB_H_
// 10.5 no da un identificador a cada entrada del registro (10.6). Falla siempre: WebUSB, WebHID y Web Serial no ven ningún aparato.
static inline kern_return_t IORegistryEntryGetRegistryEntryID(io_registry_entry_t e, uint64_t* id) { (void)e; *id = 0; return kIOReturnUnsupported; }
static inline CFMutableDictionaryRef IORegistryEntryIDMatching(uint64_t id) { (void)id; return NULL; }
#ifndef kIOHIDReportDescriptorKey
#define kIOHIDReportDescriptorKey "ReportDescriptor"
#endif
#ifndef kUSBProductString
#define kUSBProductString "USB Product Name"
#endif
#ifndef kUSBVendorString
#define kUSBVendorString "USB Vendor Name"
#endif
#ifndef kUSBSerialNumberString
#define kUSBSerialNumberString "USB Serial Number"
#endif
#ifndef kIOPSIsChargedKey
#define kIOPSIsChargedKey "Is Charged"
#endif
#endif
