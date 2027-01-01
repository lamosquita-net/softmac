// Los componentes de sonido de 10.6 son los de Component Manager con otro nombre: misma estructura y mismo resultado.
#include_next <AudioUnit/AudioUnit.h>
#ifndef FLYWEB_AUDIOUNIT_H_
#define FLYWEB_AUDIOUNIT_H_
#include <CoreServices/CoreServices.h>
#include <CoreAudio/CoreAudio.h>
typedef Component AudioComponent;
typedef ComponentDescription AudioComponentDescription;
#define AudioComponentFindNext(c, d) FindNextComponent((c), const_cast<ComponentDescription*>(d))
#define AudioComponentInstanceNew(c, i) OpenAComponent((c), (i))
#define AudioComponentInstanceDispose(i) CloseComponent(i)
#define kAudioUnitSubType_VoiceProcessingIO 'vpio'   // 10.5 no lo tiene: la busqueda no da nada
#endif
