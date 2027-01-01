// Lo de Cocoa que llegó después de 10.5 y nombra Chromium. Lo que se puede imitar es una categoría de leopard-objc.m;
// lo que no, se parchea en su fichero con FLYWEB_LEOPARD.
#ifndef FLYWEB_PREVIO_OBJC_H_
#define FLYWEB_PREVIO_OBJC_H_
#ifdef __OBJC__
// El compilador entra con NS_BUILD_32_LIKE_64: NSRect, NSSize y NSPoint son los CGRect, CGSize y CGPoint, y NSInteger es long, como en los
// SDK modernos.
#import <Cocoa/Cocoa.h>
#include <dispatch/dispatch.h>
// Aquí NSApp es «id» y no admite la sintaxis de propiedades.
#define NSApp (*(__kindof NSApplication* __strong*)&NSApp)
// Nombres de 10.12.
#define NSCompositingOperationCopy NSCompositeCopy
#define NSCompositingOperationSourceOver NSCompositeSourceOver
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

#ifdef __cplusplus
extern "C" {
#endif
CGColorRef CGColorCreateCopyByMatchingToColorSpace(CGColorSpaceRef s, CGColorRenderingIntent i, CGColorRef c, CFDictionaryRef o);
#ifdef __cplusplus
}
#endif

typedef struct { NSInteger majorVersion, minorVersion, patchVersion; } NSOperatingSystemVersion;
typedef NSUInteger NSPropertyListReadOptions, NSPropertyListWriteOptions;

@interface NSProcessInfo (FlyWebLeopard)
@property(readonly) NSOperatingSystemVersion operatingSystemVersion;
@end
typedef CFStringRef CFRunLoopMode;
// El método existe; falta la propiedad.
@interface NSApplication (FlyWebLeopard)
@property(readonly, getter=isRunning) BOOL running;
@end
@interface NSColor (FlyWebLeopard)
@property(readonly) CGColorRef CGColor;
+ (NSColor*)colorWithCGColor:(CGColorRef)c;
@end
@interface NSGraphicsContext (FlyWebLeopard)
@property(readonly) CGContextRef CGContext;
+ (NSGraphicsContext*)graphicsContextWithCGContext:(CGContextRef)c flipped:(BOOL)f;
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
#include "appkit.h"
#endif
#endif
