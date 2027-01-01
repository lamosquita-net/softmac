// Lo de Cocoa que llegó después de 10.5 y nombra Chromium. Lo que se puede imitar es una categoría de leopard-objc.m;
// lo que no, se parchea en su fichero con FLYWEB_LEOPARD.
#ifndef FLYWEB_PREVIO_OBJC_H_
#define FLYWEB_PREVIO_OBJC_H_
#ifdef __OBJC__
#import <Cocoa/Cocoa.h>
#include <dispatch/dispatch.h>
// Aquí NSApp es «id» y no admite la sintaxis de propiedades.
#define NSApp (*(__kindof NSApplication* __strong*)&NSApp)
// Nombres de 10.12.
#define NSEventMaskAny NSAnyEventMask
#define NSEventTypeApplicationDefined NSApplicationDefined
#define NSWindowStyleMaskBorderless NSBorderlessWindowMask
#define NSWindowStyleMaskTitled NSTitledWindowMask
#define NSWindowStyleMaskClosable NSClosableWindowMask
#define NSWindowStyleMaskMiniaturizable NSMiniaturizableWindowMask
#define NSWindowStyleMaskResizable NSResizableWindowMask
#define kLSSharedFileListLoginItemHidden CFSTR("com.apple.loginitem.HideOnLaunch")
#ifdef __cplusplus
#undef nil
#define nil nullptr   // como los SDK modernos
#endif
#define CFRunLoopTimerSetTolerance(t, s) ((void)(t), (void)(s))

typedef struct { NSInteger majorVersion, minorVersion, patchVersion; } NSOperatingSystemVersion;
typedef NSUInteger NSPropertyListReadOptions, NSPropertyListWriteOptions;
@class NSRunningApplication;

@interface NSProcessInfo (FlyWebLeopard)
@property(readonly) NSOperatingSystemVersion operatingSystemVersion;
@end
typedef CFStringRef CFRunLoopMode;
// El método existe; falta la propiedad.
@interface NSApplication (FlyWebLeopard)
@property(readonly, getter=isRunning) BOOL running;
@end
@interface NSBundle (FlyWebLeopard)
@property(readonly) NSURL* bundleURL;
+ (NSBundle*)bundleWithURL:(NSURL*)u;
@end
@interface NSThread (FlyWebLeopard)
- (double)threadPriority;
@end
@interface NSPropertyListSerialization (FlyWebLeopard)
+ (id)propertyListWithData:(NSData*)d options:(NSPropertyListReadOptions)o format:(NSPropertyListFormat*)f error:(NSError* __autoreleasing*)e;
+ (NSData*)dataWithPropertyList:(id)p format:(NSPropertyListFormat)f options:(NSPropertyListWriteOptions)o error:(NSError* __autoreleasing*)e;
@end
#endif
#endif
