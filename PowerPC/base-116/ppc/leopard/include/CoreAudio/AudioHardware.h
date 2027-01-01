// Nombres de CoreAudio posteriores a 10.5.
#include_next <CoreAudio/AudioHardware.h>
#ifndef FLYWEB_AUDIOHARDWARE_H_
#define FLYWEB_AUDIOHARDWARE_H_
#define kAudioObjectPropertyElementMain kAudioObjectPropertyElementMaster
#define kAudioObjectPropertyScopeInput kAudioDevicePropertyScopeInput
#define kAudioObjectPropertyScopeOutput kAudioDevicePropertyScopeOutput
typedef UInt32 AudioFormatFlags, AudioFormatID, AudioChannelFlags;
enum FlyWebTransporte { kAudioDeviceTransportTypeUnknown = 0, kAudioDeviceTransportTypeBuiltIn = 'bltn', kAudioDeviceTransportTypeVirtual = 'virt',
       kAudioDeviceTransportTypePCI = 'pci ', kAudioDeviceTransportTypeUSB = 'usb ', kAudioDeviceTransportTypeFireWire = '1394',
       kAudioDeviceTransportTypeBluetooth = 'blue', kAudioDeviceTransportTypeBluetoothLE = 'blea', kAudioDeviceTransportTypeHDMI = 'hdmi',
       kAudioDeviceTransportTypeDisplayPort = 'dprt', kAudioDeviceTransportTypeAirPlay = 'airp', kAudioDeviceTransportTypeAVB = 'eavb',
       kAudioDeviceTransportTypeThunderbolt = 'thun' };
#endif
