// Métodos de Foundation posteriores a 10.5. Se enlaza como fichero suelto: una categoría dentro de una .a no se carga sola.
#import <Foundation/Foundation.h>

@implementation NSProcessInfo (FlyWebLeopard)
- (NSOperatingSystemVersion)operatingSystemVersion {
  SInt32 a = 10, b = 5, c = 0;
  Gestalt(gestaltSystemVersionMajor, &a);
  Gestalt(gestaltSystemVersionMinor, &b);
  Gestalt(gestaltSystemVersionBugFix, &c);
  NSOperatingSystemVersion v = {a, b, c};
  return v;
}
@end

@implementation NSBundle (FlyWebLeopard)
- (NSURL*)bundleURL { return [NSURL fileURLWithPath:[self bundlePath] isDirectory:YES]; }
+ (NSBundle*)bundleWithURL:(NSURL*)u { return [self bundleWithPath:[u path]]; }
- (NSURL*)URLForResource:(NSString*)n withExtension:(NSString*)x {
  NSString* p = [self pathForResource:n ofType:x];
  return p ? [NSURL fileURLWithPath:p] : nil;
}
@end

// Lo usa base/mac/call_with_eh_frame.cc: una excepción de Objective-C no sale de aquí hacia el bucle de Cocoa.
void FlyWebCallNoExceptions(void (^b)(void)) {
  @try {
    b();
  } @catch (NSException* e) {
    fprintf(stderr, "Excepcion sin recoger: %s: %s\n", [[e name] UTF8String], [[e reason] UTF8String]);
    abort();
  }
}

@implementation NSThread (FlyWebLeopard)
- (double)threadPriority { return self == [NSThread currentThread] ? [NSThread threadPriority] : 0.5; }
@end

static void falla(NSError* __autoreleasing* e, NSString* t) {
  if (e) *e = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFormattingError userInfo:@{NSLocalizedDescriptionKey : t ? t : @""}];
}

@implementation NSPropertyListSerialization (FlyWebLeopard)
+ (id)propertyListWithData:(NSData*)d options:(NSPropertyListReadOptions)o format:(NSPropertyListFormat*)f error:(NSError* __autoreleasing*)e {
  NSString* t = nil;
  id r = d ? [self propertyListFromData:d mutabilityOption:o format:f errorDescription:&t] : nil;
  if (!r) falla(e, t);
  return r;
}
+ (NSData*)dataWithPropertyList:(id)p format:(NSPropertyListFormat)f options:(NSPropertyListWriteOptions)o error:(NSError* __autoreleasing*)e {
  NSString* t = nil;
  NSData* r = [self dataFromPropertyList:p format:f errorDescription:&t];
  if (!r) falla(e, t);
  return r;
}
@end
