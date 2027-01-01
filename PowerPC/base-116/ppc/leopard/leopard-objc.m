// Métodos de Foundation posteriores a 10.5. Se enlaza como fichero suelto: una categoría dentro de una .a no se carga sola.
#import <AppKit/AppKit.h>
#import <Foundation/Foundation.h>
#import <objc/message.h>
#import <objc/runtime.h>
#include <Block.h>
#include <pthread.h>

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

// --- Lo de Foundation que declara appkit.h ---
@implementation NSArray (FlyWebLeopard)
- (id)firstObject { return [self count] ? [self objectAtIndex:0] : nil; }
- (void)enumerateObjectsUsingBlock:(void (^)(id, NSUInteger, BOOL*))b {
  BOOL para = NO;
  NSUInteger i = 0;
  for (id x in self) { b(x, i++, &para); if (para) break; }
}
@end
@implementation NSDictionary (FlyWebLeopard)
- (void)enumerateKeysAndObjectsUsingBlock:(void (^)(id, id, BOOL*))b {
  BOOL para = NO;
  for (id k in self) { b(k, [self objectForKey:k], &para); if (para) break; }
}
@end

// El centro de avisos no retiene a quien se apunta: los nuestros viven aquí hasta que los quitan con removeObserver:.
@interface FlyWebAvisado : NSObject {
 @public
  void (^bloque)(NSNotification*);
}
@end
static NSMutableArray* avisados;
@implementation FlyWebAvisado
- (void)avisa:(NSNotification*)n { bloque(n); }
@end
static void (*quita_observador)(id, SEL, id);
static void quita_observador_y_suelta(id self, SEL s, id o) {
  quita_observador(self, s, o);
  if (object_getClass(o) == [FlyWebAvisado class]) @synchronized(avisados) { [avisados removeObjectIdenticalTo:o]; }
}
@implementation NSNotificationCenter (FlyWebLeopard)
// El bloque se ejecuta en el hilo que manda el aviso: Chromium solo pide la cola principal para avisos que ya llegan por ella.
- (id)addObserverForName:(NSString*)n object:(id)o queue:(NSOperationQueue*)q usingBlock:(void (^)(NSNotification*))b {
  FlyWebAvisado* x = [[FlyWebAvisado alloc] init];
  x->bloque = [b copy];
  @synchronized([FlyWebAvisado class]) {
    if (!avisados) {
      avisados = [[NSMutableArray alloc] init];
      Method m = class_getInstanceMethod([NSNotificationCenter class], @selector(removeObserver:));
      quita_observador = (void (*)(id, SEL, id))method_setImplementation(m, (IMP)quita_observador_y_suelta);
    }
  }
  @synchronized(avisados) { [avisados addObject:x]; }
  [self addObserver:x selector:@selector(avisa:) name:n object:o];
  return x;
}
@end

@implementation NSAttributedString (FlyWebLeopard)
- (void)enumerateAttributesInRange:(NSRange)r options:(NSUInteger)o usingBlock:(void (^)(NSDictionary*, NSRange, BOOL*))b {
  BOOL para = NO;
  while (r.length && !para) {
    BOOL alreves = (o & NSAttributedStringEnumerationReverse) != 0;
    NSRange t;
    NSDictionary* d = [self attributesAtIndex:alreves ? NSMaxRange(r) - 1 : r.location longestEffectiveRange:&t inRange:r];
    b(d, t, &para);
    r.length -= t.length;
    if (!alreves) r.location = NSMaxRange(t);
  }
}
@end
@implementation NSUUID {
  NSString* _texto;
}
+ (instancetype)UUID {
  NSUUID* x = [[self alloc] init];
  CFUUIDRef u = CFUUIDCreate(NULL);
  x->_texto = (__bridge_transfer NSString*)CFUUIDCreateString(NULL, u);
  CFRelease(u);
  return x;
}
- (NSString*)UUIDString { return _texto; }
@end
@implementation NSOperationQueue (FlyWebLeopard)
+ (NSOperationQueue*)mainQueue { return nil; }
@end
@implementation NSLocale (FlyWebLeopard)
+ (instancetype)localeWithLocaleIdentifier:(NSString*)s { return [[self alloc] initWithLocaleIdentifier:s]; }
+ (NSString*)canonicalLanguageIdentifierFromString:(NSString*)s {
  return s ? (__bridge_transfer NSString*)CFLocaleCreateCanonicalLanguageIdentifierFromString(NULL, (__bridge CFStringRef)s) : nil;
}
+ (NSLocaleLanguageDirection)characterDirectionForLanguage:(NSString*)s {
  NSString* l = [[[s lowercaseString] componentsSeparatedByCharactersInSet:[NSCharacterSet characterSetWithCharactersInString:@"-_"]] firstObject];
  if (![l length]) return NSLocaleLanguageDirectionUnknown;
  return [@[ @"ar", @"ckb", @"dv", @"fa", @"he", @"iw", @"ks", @"ps", @"sd", @"syr", @"ug", @"ur", @"yi" ] containsObject:l]
             ? NSLocaleLanguageDirectionRightToLeft : NSLocaleLanguageDirectionLeftToRight;
}
@end

CFTypeRef CFAutorelease(CFTypeRef x) { return x ? ((CFTypeRef (*)(CFTypeRef, SEL))objc_msgSend)(x, sel_registerName("autorelease")) : NULL; }

// Un temporizador ya vencido: se ejecuta en la siguiente vuelta del bucle, en ese modo.
static const void* copia_bloque(const void* b) { return Block_copy(b); }
static void suelta_bloque(const void* b) { Block_release(b); }
static void ejecuta_bloque(CFRunLoopTimerRef t, void* b) { ((__bridge void (^)(void))b)(); }
void CFRunLoopPerformBlock(CFRunLoopRef r, CFTypeRef modo, void (^b)(void)) {
  CFRunLoopTimerContext c = {0, (__bridge void*)b, copia_bloque, suelta_bloque, NULL};
  CFRunLoopTimerRef t = CFRunLoopTimerCreate(NULL, CFAbsoluteTimeGetCurrent(), 0, 0, 0, ejecuta_bloque, &c);
  if (CFGetTypeID(modo) == CFArrayGetTypeID())
    for (CFIndex i = 0; i < CFArrayGetCount(modo); i++) CFRunLoopAddTimer(r, t, (CFStringRef)CFArrayGetValueAtIndex(modo, i));
  else
    CFRunLoopAddTimer(r, t, (CFStringRef)modo);
  CFRelease(t);
}

// --- Objetos asociados, de 10.6 ---
// Por objeto, un diccionario de clave a valor; se suelta cuando el objeto llega a -[NSObject dealloc].
static pthread_mutex_t cerrojo_asociados = PTHREAD_MUTEX_INITIALIZER;
static CFMutableDictionaryRef asociados;
static void (*dealloc_original)(void*, SEL);
static void dealloc_con_asociados(void* o, SEL s) {
  pthread_mutex_lock(&cerrojo_asociados);
  CFTypeRef d = CFDictionaryGetValue(asociados, o);
  if (d) { CFRetain(d); CFDictionaryRemoveValue(asociados, o); }
  pthread_mutex_unlock(&cerrojo_asociados);
  if (d) CFRelease(d);   // fuera del cerrojo: los valores pueden tener los suyos
  dealloc_original(o, s);
}
void objc_setAssociatedObject(id o, const void* k, id v, uintptr_t modo) {
  if (!o) return;
  const void* clave = (__bridge const void*)o;
  // Siempre se retiene menos con ASSIGN (0); con COPY (3 y 0303) se guarda una copia.
  id x = (modo & 0xff) == 3 ? [v copy] : v;
  pthread_mutex_lock(&cerrojo_asociados);
  if (!asociados) {
    asociados = CFDictionaryCreateMutable(NULL, 0, NULL, &kCFTypeDictionaryValueCallBacks);
    dealloc_original = (void (*)(void*, SEL))method_setImplementation(
        class_getInstanceMethod([NSObject class], sel_registerName("dealloc")), (IMP)dealloc_con_asociados);
  }
  CFMutableDictionaryRef d = (CFMutableDictionaryRef)CFDictionaryGetValue(asociados, clave);
  if (!d && x) {
    d = CFDictionaryCreateMutable(NULL, 0, NULL, &kCFTypeDictionaryValueCallBacks);
    CFDictionarySetValue(asociados, clave, d);
    CFRelease(d);
  }
  CFTypeRef viejo = d ? CFDictionaryGetValue(d, k) : NULL;
  if (viejo) CFRetain(viejo);
  // ASSIGN guarda el puntero dentro de un NSValue, sin retenerlo.
  if (d && x) CFDictionarySetValue(d, k, (__bridge const void*)((modo & 0xff) ? x : [NSValue valueWithNonretainedObject:x]));
  else if (d) CFDictionaryRemoveValue(d, k);
  pthread_mutex_unlock(&cerrojo_asociados);
  if (viejo) CFRelease(viejo);
}
id objc_getAssociatedObject(id o, const void* k) {
  if (!o) return nil;
  pthread_mutex_lock(&cerrojo_asociados);
  CFDictionaryRef d = asociados ? CFDictionaryGetValue(asociados, (__bridge const void*)o) : NULL;
  id x = d ? (__bridge id)CFDictionaryGetValue(d, k) : nil;   // retenido antes de abrir el cerrojo
  pthread_mutex_unlock(&cerrojo_asociados);
  return [x isKindOfClass:[NSValue class]] && ![x isKindOfClass:[NSNumber class]] && !strcmp([x objCType], @encode(void*))
             ? [x nonretainedObjectValue] : x;
}

static void falla_url(NSError* __autoreleasing* e, OSStatus s) {
  if (e) *e = [NSError errorWithDomain:NSOSStatusErrorDomain code:s userInfo:nil];
}
@implementation NSURL (FlyWebLeopard)
- (NSString*)lastPathComponent { return [[self path] lastPathComponent]; }
- (NSString*)pathExtension { return [[self path] pathExtension]; }
- (NSURL*)filePathURL { return [self isFileURL] ? self : nil; }
- (BOOL)checkResourceIsReachableAndReturnError:(NSError* __autoreleasing*)e {
  BOOL si = [self isFileURL] && [[NSFileManager defaultManager] fileExistsAtPath:[self path]];
  if (!si) falla_url(e, fnfErr);
  return si;
}
// Una clave que no se conoce falla, no se calla: NSURLContentTypeKey es de 11.0.
- (BOOL)getResourceValue:(out id __autoreleasing*)v forKey:(NSString*)k error:(NSError* __autoreleasing*)e {
  NSFileManager* g = [NSFileManager defaultManager];
  *v = nil;
  FSRef f;
  if (![self isFileURL] || !CFURLGetFSRef((__bridge CFURLRef)self, &f)) { falla_url(e, fnfErr); return NO; }
  if ([k isEqualToString:NSURLLocalizedNameKey]) { *v = [g displayNameAtPath:[self path]]; return YES; }
  if ([k isEqualToString:NSURLFileSizeKey]) {
    *v = [[g attributesOfItemAtPath:[[self path] stringByResolvingSymlinksInPath] error:e] objectForKey:NSFileSize];
    return *v != nil;
  }
  OSStatus s = paramErr;
  if ([k isEqualToString:NSURLHasHiddenExtensionKey]) {
    LSItemInfoRecord i;
    s = LSCopyItemInfoForRef(&f, kLSRequestBasicFlagsOnly, &i);
    if (s == noErr) *v = [NSNumber numberWithBool:(i.flags & kLSItemInfoExtensionIsHidden) != 0];
  } else {
    CFStringRef c = [k isEqualToString:NSURLTypeIdentifierKey] ? kLSItemContentType
                  : [k isEqualToString:NSURLQuarantinePropertiesKey] ? kLSItemQuarantineProperties : NULL;
    CFTypeRef x = NULL;
    if (c) s = LSCopyItemAttribute(&f, kLSRolesAll, c, &x);
    if (c && s == kLSAttributeNotFoundErr) return YES;   // no lo tiene: no es un fallo
    if (x) *v = (__bridge_transfer id)x;
  }
  if (s != noErr) falla_url(e, s);
  return s == noErr;
}
- (NSDictionary*)resourceValuesForKeys:(NSArray*)l error:(NSError* __autoreleasing*)e {
  NSMutableDictionary* r = [NSMutableDictionary dictionary];
  for (NSString* k in l) {
    id v = nil;
    if (![self getResourceValue:&v forKey:k error:e]) return nil;
    if (v) [r setObject:v forKey:k];
  }
  return r;
}
- (BOOL)setResourceValue:(id)v forKey:(NSString*)k error:(NSError* __autoreleasing*)e {
  FSRef f;
  OSStatus s = paramErr;
  if (![self isFileURL] || !CFURLGetFSRef((__bridge CFURLRef)self, &f)) s = fnfErr;
  else if ([k isEqualToString:NSURLQuarantinePropertiesKey]) s = LSSetItemAttribute(&f, kLSRolesAll, kLSItemQuarantineProperties, (__bridge CFTypeRef)v);
  if (s != noErr) falla_url(e, s);
  return s == noErr;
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

// En 10.5, parar un diálogo modal desde un temporizador o una tarea no lo cierra hasta que llega otro evento: se le manda uno vacío.
// Las clases se buscan al arrancar para no obligar a enlazar AppKit a quien no lo usa.
static void (*para_modal)(id, SEL, NSInteger);
static void para_modal_y_despierta(NSApplication* self, SEL s, NSInteger codigo) {
  para_modal(self, s, codigo);
  NSEvent* e = [NSClassFromString(@"NSEvent") otherEventWithType:NSApplicationDefined location:NSZeroPoint modifierFlags:0 timestamp:0
                                                     windowNumber:0 context:nil subtype:0 data1:0 data2:0];
  [self postEvent:e atStart:NO];
}
__attribute__((constructor)) static void prepara_modal(void) {
  Method m = class_getInstanceMethod(objc_getClass("NSApplication"), @selector(stopModalWithCode:));
  if (m) para_modal = (void (*)(id, SEL, NSInteger))method_setImplementation(m, (IMP)para_modal_y_despierta);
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
