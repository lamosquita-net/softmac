/* mira diskNsM: tras formatear, pide a macOS que vuelva a mirar qué hay en la partición. No escribe nada.  «-p»: con la función privada de DiskArbitration (solo para pruebas). */
#include <DiskArbitration/DiskArbitration.h>
#include <IOKit/IOKitLib.h>
#include <IOKit/IOBSD.h>
#include <dlfcn.h>
#include <stdio.h>
int main(int c,char**a){ if(c<2) return 2; __block int r=-1; const char*n=a[c-1]; DASessionRef s=DASessionCreate(NULL); DADiskRef d=DADiskCreateFromBSDName(NULL,s,n); if(!d) return 1;
	if(c>2){ DASessionScheduleWithRunLoop(s,CFRunLoopGetCurrent(),kCFRunLoopDefaultMode); void (*f)(DADiskRef,void(^)(DADiskRef,DADissenterRef))=dlsym(RTLD_DEFAULT,"DADiskProbeWithBlock"); if(!f) return 3;
		f(d,^(DADiskRef x,DADissenterRef m){ (void)x; r=m?(int)DADissenterGetStatus(m):0; CFRunLoopStop(CFRunLoopGetCurrent()); }); CFRunLoopRunInMode(kCFRunLoopDefaultMode,40,false); }
	else { io_service_t o=IOServiceGetMatchingService(0,IOBSDNameMatching(0,0,n)); r=o?IOServiceRequestProbe(o,0):-2; CFRunLoopRunInMode(kCFRunLoopDefaultMode,5,false); }
	CFDictionaryRef i=DADiskCopyDescription(d); CFStringRef k=i?CFDictionaryGetValue(i,kDADiskDescriptionVolumeKindKey):NULL; char b[64]="nada"; if(k) CFStringGetCString(k,b,64,kCFStringEncodingUTF8); printf("respuesta %x; macOS ve: %s\n",r,b); return r!=0; }
