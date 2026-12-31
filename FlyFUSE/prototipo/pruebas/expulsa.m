/* Expulsa como el Finder: NSWorkspace sobre la carpeta del volumen. «mira» solo dice qué cree el gestor de discos; «da» usa DADiskUnmount entero. */
#import <AppKit/AppKit.h>
#import <DiskArbitration/DiskArbitration.h>
#include <sys/mount.h>
static void ya(DADiskRef d, DADissenterRef n, void *x){ printf("  DA contesta: %s 0x%x %s\n",n?"NO":"sí",n?DADissenterGetStatus(n):0,n&&DADissenterGetStatusString(n)?[(__bridge NSString*)DADissenterGetStatusString(n) UTF8String]:""); CFRunLoopStop(CFRunLoopGetCurrent()); }
int main(int c, char **a){ @autoreleasepool { NSURL *u=[NSURL fileURLWithPath:@(a[2])]; struct statfs s; statfs(a[2],&s); printf("  de «%s» tipo %s en %s\n",s.f_mntfromname,s.f_fstypename,s.f_mntonname);
	DASessionRef k=DASessionCreate(NULL); DASessionScheduleWithRunLoop(k,CFRunLoopGetCurrent(),kCFRunLoopDefaultMode); DADiskRef d=DADiskCreateFromVolumePath(NULL,k,(__bridge CFURLRef)u); const char *n=d?DADiskGetBSDName(d):NULL; NSDictionary *q=d?CFBridgingRelease(DADiskCopyDescription(d)):nil;
	printf("  DA: disco %s, bsd %s, descripción %lu claves, carpeta %s, nombre %s\n",d?"sí":"NO",n?n:"-",(unsigned long)q.count,[[q[@"DAVolumePath"] path] UTF8String]?:"-",[q[@"DAVolumeName"] UTF8String]?:"-");
	NSNumber *e,*r,*l,*in; [u getResourceValue:&e forKey:NSURLVolumeIsEjectableKey error:nil]; [u getResourceValue:&r forKey:NSURLVolumeIsRemovableKey error:nil]; [u getResourceValue:&l forKey:NSURLVolumeIsLocalKey error:nil]; [u getResourceValue:&in forKey:NSURLVolumeIsInternalKey error:nil]; NSString *nv; [u getResourceValue:&nv forKey:NSURLVolumeNameKey error:nil]; printf("  Finder: nombre %s expulsable %s extraíble %s local %s interno %s\n",nv.UTF8String,e.description.UTF8String,r.description.UTF8String,l.description.UTF8String,in.description.UTF8String);
	NSDate *t=[NSDate date]; if(!strcmp(a[1],"mira")) return 0;
	if(!strcmp(a[1],"da")){ if(!d) return 1; DADiskUnmount(d,kDADiskUnmountOptionWhole,ya,NULL); CFRunLoopRunInMode(kCFRunLoopDefaultMode,60,NO); }
	else { NSError *x=nil; BOOL b=[NSWorkspace.sharedWorkspace unmountAndEjectDeviceAtURL:u error:&x]; printf("  expulsar: %s %s\n",b?"SÍ":"NO",x.description.UTF8String?:""); }
	printf("  %.0f ms\n",-t.timeIntervalSinceNow*1000); struct statfs m; statfs(a[2],&m); printf("  sigue montado: %s\n",strcmp(m.f_mntonname,s.f_mntonname)?"no":"SÍ"); return 0; } }
