#import <Cocoa/Cocoa.h>
@interface Del : NSObject @end
@implementation Del
- (void)applicationDidFinishLaunching:(NSNotification*)n {
  NSWindow *w=[[NSWindow alloc] initWithContentRect:NSMakeRect(80,80,360,90) styleMask:NSTitledWindowMask backing:NSBackingStoreBuffered defer:NO];
  [w setTitle:@"codeG5"]; [w setLevel:NSFloatingWindowLevel];
  NSTextField *t=[[NSTextField alloc] initWithFrame:NSMakeRect(20,30,320,24)];
  [t setStringValue:@"Hola desde Cocoa en el G5"]; [t setBezeled:NO]; [t setEditable:NO]; [t setDrawsBackground:NO];
  [[w contentView] addSubview:t]; [w orderFrontRegardless];
  NSString *s=[NSString stringWithFormat:@"Cocoa OK: AppKit %.1f, %d bits, ventana %@\n", NSAppKitVersionNumber, (int)sizeof(void*)*8, [w isVisible]?@"visible":@"NO visible"];
  [s writeToFile:[[[NSFileManager defaultManager] currentDirectoryPath] stringByAppendingPathComponent:@"cocoa.log"] atomically:YES encoding:NSUTF8StringEncoding error:NULL];
  [NSApp performSelector:@selector(terminate:) withObject:nil afterDelay:3.0];
}
@end
int main(int c,const char**v){ NSAutoreleasePool*p=[NSAutoreleasePool new]; [NSApplication sharedApplication]; [NSApp setDelegate:[Del new]]; [NSApp run]; [p release]; return 0; }
