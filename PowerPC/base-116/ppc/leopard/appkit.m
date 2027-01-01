// Lo que declara appkit.h. Solo se enlaza en los programas que llevan AppKit (lo decide herramientas/clang).
#import <Carbon/Carbon.h>
#import <objc/message.h>
#import <objc/runtime.h>
#import <Accessibility/Accessibility.h>

static CFTypeRef suelta(CFTypeRef x) { return x ? ((CFTypeRef (*)(CFTypeRef, SEL))objc_msgSend)(x, sel_registerName("autorelease")) : NULL; }

// --- Color y gráficos ---
@implementation NSColor (FlyWebLeopard)
- (CGColorRef)CGColor {
  NSColor* c = [self colorUsingColorSpace:[NSColorSpace genericRGBColorSpace]];
  CGFloat v[4] = {0, 0, 0, 1};
  if (c) [c getComponents:v];  // getRed:… lanza una excepción según el espacio de color
  CGColorSpaceRef s = CGColorSpaceCreateWithName(kCGColorSpaceGenericRGB);
  CGColorRef r = CGColorCreate(s, v);
  CGColorSpaceRelease(s);
  return (CGColorRef)suelta(r);
}
+ (NSColor*)colorWithCGColor:(CGColorRef)c {
  const CGFloat* v = c ? CGColorGetComponents(c) : NULL;
  if (!v) return nil;
  size_t n = CGColorGetNumberOfComponents(c);
  if (n == 2) return [NSColor colorWithCalibratedWhite:v[0] alpha:v[1]];
  if (n != 4) return nil;
  NSColorSpace* s = [[NSColorSpace alloc] initWithCGColorSpace:CGColorGetColorSpace(c)];
  return s ? [NSColor colorWithColorSpace:s components:v count:4] : nil;
}
@end
@implementation NSColor (FlyWebLeopardTabla)
+ (NSArray*)alternatingContentBackgroundColors { return [NSColor controlAlternatingRowBackgroundColors]; }
+ (NSColor*)controlAccentColor { return [NSColor alternateSelectedControlColor]; }
+ (NSColor*)unemphasizedSelectedContentBackgroundColor { return [NSColor secondarySelectedControlColor]; }
+ (NSColor*)secondaryLabelColor { return [NSColor disabledControlTextColor]; }
@end

@implementation NSGraphicsContext (FlyWebLeopard)
- (CGContextRef)CGContext { return (CGContextRef)[self graphicsPort]; }
+ (NSGraphicsContext*)graphicsContextWithCGContext:(CGContextRef)c flipped:(BOOL)f {
  return [self graphicsContextWithGraphicsPort:c flipped:f];
}
@end

@implementation NSFont (FlyWebLeopard)
// Lucida Grande solo tiene normal y negrita.
+ (NSFont*)systemFontOfSize:(CGFloat)s weight:(NSFontWeight)w {
  return w >= NSFontWeightSemibold ? [NSFont boldSystemFontOfSize:s] : [NSFont systemFontOfSize:s];
}
@end

@implementation NSImage (FlyWebLeopard)
// Como en los sistemas modernos, la imagen que se devuelve la suelta el autorelease.
- (CGImageRef)CGImageForProposedRect:(NSRect*)r context:(NSGraphicsContext*)c hints:(NSDictionary*)h {
  NSSize m = r ? r->size : [self size];
  NSBitmapImageRep* mejor = nil;
  for (NSImageRep* x in [self representations]) {
    if (![x isKindOfClass:[NSBitmapImageRep class]]) continue;
    NSBitmapImageRep* b = (NSBitmapImageRep*)x;
    // La más pequeña que no haya que ampliar; si no hay, la mayor.
    if (!mejor || ([mejor pixelsWide] < m.width ? [b pixelsWide] > [mejor pixelsWide]
                                               : [b pixelsWide] >= m.width && [b pixelsWide] < [mejor pixelsWide]))
      mejor = b;
  }
  if (!mejor && m.width >= 1 && m.height >= 1) {
    mejor = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:ceil(m.width) pixelsHigh:ceil(m.height) bitsPerSample:8
                                               samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSCalibratedRGBColorSpace
                                                   bytesPerRow:0 bitsPerPixel:0];
    NSGraphicsContext* g = mejor ? [NSGraphicsContext graphicsContextWithBitmapImageRep:mejor] : nil;
    if (!g) return NULL;
    [NSGraphicsContext saveGraphicsState];
    [NSGraphicsContext setCurrentContext:g];
    [self drawInRect:NSMakeRect(0, 0, m.width, m.height) fromRect:NSZeroRect operation:NSCompositeCopy fraction:1];
    [NSGraphicsContext restoreGraphicsState];
  }
  CGImageRef i = [mejor CGImage];
  return (CGImageRef)suelta(CGImageRetain(i));
}
// Se dibuja una vez y al momento, no cada vez que se pinta.
+ (NSImage*)imageWithSize:(NSSize)s flipped:(BOOL)f drawingHandler:(BOOL (^)(NSRect))b {
  NSImage* i = [[NSImage alloc] initWithSize:s];
  if (s.width < 1 || s.height < 1) return i;
  [i setFlipped:f];
  [i lockFocus];
  b(NSMakeRect(0, 0, s.width, s.height));
  [i unlockFocus];
  [i setFlipped:NO];
  return i;
}
- (instancetype)initWithCGImage:(CGImageRef)i size:(NSSize)s {
  if (!i) return nil;
  if (s.width == 0 || s.height == 0) s = NSMakeSize(CGImageGetWidth(i), CGImageGetHeight(i));
  self = [self initWithSize:s];
  NSBitmapImageRep* b = self ? [[NSBitmapImageRep alloc] initWithCGImage:i] : nil;
  if (!b) return self;
  [b setSize:s];
  [self addRepresentation:b];
  return self;
}
@end

@implementation NSBitmapImageRep (FlyWebLeopard)
- (NSColorSpace*)colorSpace {
  CGColorSpaceRef s = CGImageGetColorSpace([self CGImage]);
  return s ? [[NSColorSpace alloc] initWithCGColorSpace:s] : nil;
}
- (NSBitmapImageRep*)bitmapImageRepByRetaggingWithColorSpace:(NSColorSpace*)s {
  CGImageRef i = CGImageCreateCopyWithColorSpace([self CGImage], [s CGColorSpace]);
  if (!i) return nil;
  NSBitmapImageRep* r = [[NSBitmapImageRep alloc] initWithCGImage:i];
  CGImageRelease(i);
  [r setSize:[self size]];
  return r;
}
@end

// --- Eventos ---
@interface FlyWebVigia : NSObject {
 @public
  NSEventMask mascara;
  NSEvent* (^bloque)(NSEvent*);
}
@end
@implementation FlyWebVigia
@end
// Los botones que se pulsan en otros programas, que es lo que necesita un menú abierto para cerrarse.
@interface FlyWebVigiaFuera : NSObject {
  EventHandlerRef _manejador;
  NSEventMask _mascara;
  void (^_bloque)(NSEvent*);
}
- (id)initConMascara:(NSEventMask)m bloque:(void (^)(NSEvent*))b;
- (void)quita;
@end
@implementation FlyWebVigiaFuera
- (void)avisa:(EventRef)c {
  NSEvent* e = [NSEvent eventWithEventRef:c];
  if (e && (_mascara & NSEventMaskFromType([e type]))) _bloque(e);
}
static OSStatus pulsado_fuera(EventHandlerCallRef l, EventRef e, void* x) {
  FlyWebVigiaFuera* v = (__bridge FlyWebVigiaFuera*)x;   // el bloque puede quitar la vigía
  [v avisa:e];
  return eventNotHandledErr;
}
- (id)initConMascara:(NSEventMask)m bloque:(void (^)(NSEvent*))b {
  if (!(self = [super init])) return nil;
  _mascara = m;
  _bloque = [b copy];
  const EventTypeSpec t[] = {{kEventClassMouse, kEventMouseDown}, {kEventClassMouse, kEventMouseUp}};
  InstallEventHandler(GetEventMonitorTarget(), pulsado_fuera, 2, t, (__bridge void*)self, &_manejador);
  return self;
}
- (void)quita {
  if (_manejador) RemoveEventHandler(_manejador);
  _manejador = NULL;
}
- (void)dealloc { [self quita]; }
@end
static NSMutableArray* vigias;
static void (*send_event)(id, SEL, NSEvent*);
static void send_event_vigilado(id self, SEL s, NSEvent* e) {
  for (FlyWebVigia* v in [vigias copy]) {
    if (!(v->mascara & NSEventMaskFromType([e type]))) continue;
    e = v->bloque(e);
    if (!e) return;
  }
  send_event(self, s, e);
}
@implementation NSEvent (FlyWebLeopard)
// 10.5 no da fases: cada paso de la rueda o del panel es un evento suelto.
- (NSEventPhase)phase { return NSEventPhaseNone; }
- (NSEventPhase)momentumPhase { return NSEventPhaseNone; }
- (CGFloat)magnification { return 0; }
- (NSInteger)stage { return 0; }
- (BOOL)hasPreciseScrollingDeltas {
  CGEventRef e = [self type] == NSScrollWheel ? [self CGEvent] : NULL;
  return e && CGEventGetIntegerValueField(e, kCGScrollWheelEventIsContinuous) != 0;
}
- (CGFloat)scrollingDeltaX {
  return [self hasPreciseScrollingDeltas] ? CGEventGetIntegerValueField([self CGEvent], kCGScrollWheelEventPointDeltaAxis2) : [self deltaX];
}
- (CGFloat)scrollingDeltaY {
  return [self hasPreciseScrollingDeltas] ? CGEventGetIntegerValueField([self CGEvent], kCGScrollWheelEventPointDeltaAxis1) : [self deltaY];
}
// Se ven los eventos que pasan por -[NSApplication sendEvent:].
+ (id)addLocalMonitorForEventsMatchingMask:(NSEventMask)m handler:(NSEvent* (^)(NSEvent*))b {
  if (!vigias) {
    vigias = [[NSMutableArray alloc] init];
    Method x = class_getInstanceMethod([NSApplication class], @selector(sendEvent:));
    send_event = (void (*)(id, SEL, NSEvent*))method_setImplementation(x, (IMP)send_event_vigilado);
  }
  FlyWebVigia* v = [[FlyWebVigia alloc] init];
  v->mascara = m;
  v->bloque = [b copy];
  [vigias addObject:v];
  return v;
}
+ (void)removeMonitor:(id)m {
  if ([m isKindOfClass:[FlyWebVigiaFuera class]]) [m quita];
  else if (m) [vigias removeObjectIdenticalTo:m];
}
+ (id)addGlobalMonitorForEventsMatchingMask:(NSEventMask)m handler:(void (^)(NSEvent*))b {
  return [[FlyWebVigiaFuera alloc] initConMascara:m bloque:b];
}
+ (NSEventModifierFlags)modifierFlags {
  // Los bits de CoreGraphics y los de AppKit son los mismos.
  return (NSEventModifierFlags)CGEventSourceFlagsState(kCGEventSourceStateCombinedSessionState) & NSDeviceIndependentModifierFlagsMask;
}
+ (NSUInteger)pressedMouseButtons { return GetCurrentButtonState(); }
@end

// --- Ventanas, pantallas y aplicaciones ---
@implementation NSWindow (FlyWebLeopard)
- (CGFloat)backingScaleFactor { return 1; }
- (NSPoint)convertPointToScreen:(NSPoint)p { return [self convertBaseToScreen:p]; }
- (NSPoint)convertPointFromScreen:(NSPoint)p { return [self convertScreenToBase:p]; }
- (NSRect)convertRectToScreen:(NSRect)r { r.origin = [self convertBaseToScreen:r.origin]; return r; }
- (NSRect)convertRectFromScreen:(NSRect)r { r.origin = [self convertScreenToBase:r.origin]; return r; }
- (BOOL)isOnActiveSpace {
  CFArrayRef l = CGWindowListCopyWindowInfo(kCGWindowListOptionOnScreenOnly, kCGNullWindowID);
  BOOL si = NO;
  for (NSDictionary* d in (__bridge NSArray*)l)
    if ([[d objectForKey:(__bridge id)kCGWindowNumber] integerValue] == [self windowNumber]) si = YES;
  if (l) CFRelease(l);
  return si;
}
+ (NSInteger)windowNumberAtPoint:(NSPoint)p belowWindowWithWindowNumber:(NSInteger)n {
  NSArray* pantallas = [NSScreen screens];
  if (![pantallas count]) return 0;
  CGPoint q = CGPointMake(p.x, NSMaxY([(NSScreen*)[pantallas objectAtIndex:0] frame]) - p.y);
  CFArrayRef l = CGWindowListCopyWindowInfo(kCGWindowListOptionOnScreenOnly | (n > 0 ? kCGWindowListOptionOnScreenBelowWindow : 0),
                                            n > 0 ? (CGWindowID)n : kCGNullWindowID);
  NSInteger r = 0;
  for (NSDictionary* d in (__bridge NSArray*)l) {
    CGRect m;
    if ([[d objectForKey:(__bridge id)kCGWindowAlpha] doubleValue] <= 0 ||
        !CGRectMakeWithDictionaryRepresentation((__bridge CFDictionaryRef)[d objectForKey:(__bridge id)kCGWindowBounds], &m) ||
        !CGRectContainsPoint(m, q)) continue;
    r = [[d objectForKey:(__bridge id)kCGWindowNumber] integerValue];
    break;
  }
  if (l) CFRelease(l);
  return r;
}
@end

@interface FlyWebOclusion : NSObject
@end
@implementation FlyWebOclusion
+ (void)cambia:(NSNotification*)n {
  [[NSNotificationCenter defaultCenter] postNotificationName:NSWindowDidChangeOcclusionStateNotification object:[n object]];
}
+ (void)initialize {
  if (self != [FlyWebOclusion class]) return;
  NSNotificationCenter* c = [NSNotificationCenter defaultCenter];
  [c addObserver:self selector:@selector(cambia:) name:NSWindowDidMiniaturizeNotification object:nil];
  [c addObserver:self selector:@selector(cambia:) name:NSWindowDidDeminiaturizeNotification object:nil];
}
@end
@implementation NSWindow (FlyWebLeopardVarios)
- (NSWindowOcclusionState)occlusionState {
  [FlyWebOclusion class];
  return [self isMiniaturized] ? 0 : NSWindowOcclusionStateVisible;
}
- (NSWindowAnimationBehavior)animationBehavior { return NSWindowAnimationBehaviorNone; }
- (void)setAnimationBehavior:(NSWindowAnimationBehavior)b {}
- (NSWindowTitleVisibility)titleVisibility { return NSWindowTitleVisible; }
- (void)setTitleVisibility:(NSWindowTitleVisibility)v {}
- (BOOL)titlebarAppearsTransparent { return NO; }
- (void)setTitlebarAppearsTransparent:(BOOL)t {}
- (BOOL)isMovable { return YES; }
- (void)setMovable:(BOOL)m {}
- (void)setStyleMask:(NSWindowStyleMask)m {}
- (void)toggleFullScreen:(id)x {}
- (NSUserInterfaceLayoutDirection)windowTitlebarLayoutDirection { return NSUserInterfaceLayoutDirectionLeftToRight; }
- (NSArray*)sheets { return [self attachedSheet] ? [NSArray arrayWithObject:[self attachedSheet]] : [NSArray array]; }
- (NSWindow*)sheetParent {
  for (NSWindow* w in [NSApp windows]) if ([w attachedSheet] == self) return w;
  return nil;
}
- (void)performWindowDragWithEvent:(NSEvent*)e {
  NSPoint raton = [NSEvent mouseLocation], origen = [self frame].origin;
  while ((e = [self nextEventMatchingMask:NSLeftMouseDraggedMask | NSLeftMouseUpMask]) && [e type] != NSLeftMouseUp) {
    NSPoint p = [NSEvent mouseLocation];
    [self setFrameOrigin:NSMakePoint(origen.x + p.x - raton.x, origen.y + p.y - raton.y)];
  }
}
@end

@implementation NSApplication (FlyWebLeopardActivacion)
- (NSApplicationActivationPolicy)activationPolicy {
  ProcessSerialNumber n = {0, kCurrentProcess};
  ProcessInfoRec i = {sizeof i};
  if (GetProcessInformation(&n, &i) != noErr) return NSApplicationActivationPolicyProhibited;
  return i.processMode & modeOnlyBackground ? NSApplicationActivationPolicyProhibited : NSApplicationActivationPolicyRegular;
}
// 10.5 solo sabe pasar de «sin ventanas» a programa normal.
- (BOOL)setActivationPolicy:(NSApplicationActivationPolicy)p {
  ProcessSerialNumber n = {0, kCurrentProcess};
  if (p == [self activationPolicy]) return YES;
  return p == NSApplicationActivationPolicyRegular && TransformProcessType(&n, kProcessTransformToForegroundApplication) == noErr;
}
- (id)accessibilityFocusedWindow { return [self keyWindow]; }
@end

@implementation NSMenu (FlyWebLeopard)
- (NSSize)size {
  NSDictionary* a = [NSDictionary dictionaryWithObject:[NSFont menuFontOfSize:0] forKey:NSFontAttributeName];
  CGFloat ancho = 0, alto = 8;
  for (NSMenuItem* i in [self itemArray]) {
    alto += [i isSeparatorItem] ? 12 : 18;
    ancho = MAX(ancho, [[i title] sizeWithAttributes:a].width + 21 * [i indentationLevel]);
  }
  return NSMakeSize(ceil(ancho) + 42, alto);
}
- (void)setMinimumWidth:(CGFloat)a {}
- (void)setUserInterfaceLayoutDirection:(NSUserInterfaceLayoutDirection)d {}
- (BOOL)popUpMenuPositioningItem:(NSMenuItem*)i atLocation:(NSPoint)p inView:(NSView*)v {
  if (i && v) {
    // Como un menú desplegable: el elemento queda sobre el punto pedido.
    NSPopUpButtonCell* c = [[NSPopUpButtonCell alloc] initTextCell:@"" pullsDown:NO];
    [c setMenu:self];
    [c selectItem:i];
    NSRect r = NSMakeRect(p.x, [v isFlipped] ? p.y : p.y - 18, MAX([v bounds].size.width, 1), 18);
    [c performClickWithFrame:r inView:v];
    return YES;
  }
  NSWindow* w = v ? [v window] : [NSApp keyWindow];
  if (!w) return NO;
  NSPoint q = v ? [v convertPoint:p toView:nil] : [w convertScreenToBase:p];
  NSEvent* e = [NSEvent mouseEventWithType:NSRightMouseDown location:q modifierFlags:0 timestamp:[[NSApp currentEvent] timestamp]
                              windowNumber:[w windowNumber] context:nil eventNumber:0 clickCount:1 pressure:1];
  [NSMenu popUpContextMenu:self withEvent:e forView:v ? v : [w contentView]];
  return YES;
}
@end
@implementation NSCell (FlyWebLeopard)
- (void)setUserInterfaceLayoutDirection:(NSUserInterfaceLayoutDirection)d {}
@end
@implementation NSTextField (FlyWebLeopard)
+ (instancetype)labelWithString:(NSString*)s {
  NSTextField* t = [[self alloc] initWithFrame:NSZeroRect];
  [t setStringValue:s ? s : @""];
  [t setEditable:NO];
  [t setSelectable:NO];
  [t setBezeled:NO];
  [t setDrawsBackground:NO];
  [t sizeToFit];
  return t;
}
@end
static id sin_contexto(id self, SEL s) { return nil; }
@implementation NSView (FlyWebLeopardVarios)
+ (void)load {
  if (![NSView instancesRespondToSelector:@selector(inputContext)]) class_addMethod([NSView class], @selector(inputContext), (IMP)sin_contexto, "@8@0:4");
}
- (void)showDefinitionForAttributedString:(NSAttributedString*)s atPoint:(NSPoint)p {
  if (![s length] || ![self window] || ![[NSScreen screens] count]) return;
  NSPoint q = [[self window] convertBaseToScreen:[self convertPoint:p toView:nil]];
  CGPoint o = CGPointMake(q.x, NSMaxY([(NSScreen*)[[NSScreen screens] objectAtIndex:0] frame]) - q.y);
  HIDictionaryWindowShow(NULL, (__bridge CFTypeRef)s, CFRangeMake(0, [s length]), NULL, o, false, NULL);
}
@end
@implementation NSAnimationContext (FlyWebLeopard)
+ (void)runAnimationGroup:(void (^)(NSAnimationContext*))b completionHandler:(void (^)(void))f {
  [NSAnimationContext beginGrouping];
  NSAnimationContext* c = [NSAnimationContext currentContext];
  if (b) b(c);
  NSTimeInterval t = [c duration];
  [NSAnimationContext endGrouping];
  if (f) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(t * NSEC_PER_SEC)), dispatch_get_main_queue(), f);
}
@end
@implementation NSSpellChecker (FlyWebLeopard)
+ (BOOL)isAutomaticTextReplacementEnabled { return NO; }
+ (BOOL)isAutomaticQuoteSubstitutionEnabled { return NO; }
+ (BOOL)isAutomaticDashSubstitutionEnabled { return NO; }
@end

static char clave_carpeta, clave_nombre;
@interface FlyWebFinDePanel : NSObject {
 @public
  void (^bloque)(NSInteger);
}
@end
@implementation FlyWebFinDePanel
- (void)panelDidEnd:(NSSavePanel*)p returnCode:(int)c contextInfo:(void*)x {
  FlyWebFinDePanel* yo = (__bridge_transfer FlyWebFinDePanel*)x;
  if (yo->bloque) yo->bloque(c);
}
@end
@implementation NSSavePanel (FlyWebLeopard)
- (void)setDirectoryURL:(NSURL*)u { objc_setAssociatedObject(self, &clave_carpeta, [u path], OBJC_ASSOCIATION_RETAIN); }
- (void)setNameFieldStringValue:(NSString*)n { objc_setAssociatedObject(self, &clave_nombre, n, OBJC_ASSOCIATION_RETAIN); }
- (void)beginSheetModalForWindow:(NSWindow*)w completionHandler:(void (^)(NSInteger))b {
  FlyWebFinDePanel* f = [[FlyWebFinDePanel alloc] init];
  f->bloque = [b copy];
  NSString *carpeta = objc_getAssociatedObject(self, &clave_carpeta), *nombre = objc_getAssociatedObject(self, &clave_nombre);
  SEL s = @selector(panelDidEnd:returnCode:contextInfo:);
  void* x = (__bridge_retained void*)f;
  if ([self isKindOfClass:[NSOpenPanel class]])
    [(NSOpenPanel*)self beginSheetForDirectory:carpeta file:nombre types:[self allowsOtherFileTypes] ? nil : [self allowedFileTypes]
                                modalForWindow:w modalDelegate:f didEndSelector:s contextInfo:x];
  else
    [self beginSheetForDirectory:carpeta file:nombre modalForWindow:w modalDelegate:f didEndSelector:s contextInfo:x];
}
@end

@implementation NSView (FlyWebLeopardAccesibilidad)
- (id)accessibilityParent { return [self accessibilityAttributeValue:NSAccessibilityParentAttribute]; }
- (NSArray*)accessibilityChildren { return [self accessibilityAttributeValue:NSAccessibilityChildrenAttribute]; }
@end
@implementation NSWindow (FlyWebLeopardAccesibilidad)
- (NSString*)accessibilityRole { return [self accessibilityAttributeValue:NSAccessibilityRoleAttribute]; }
- (NSString*)accessibilityTitle { return [self accessibilityAttributeValue:NSAccessibilityTitleAttribute]; }
- (void)setAccessibilityLabel:(NSString*)s { [self accessibilitySetOverrideValue:s forAttribute:NSAccessibilityDescriptionAttribute]; }
@end

@implementation NSScreen (FlyWebLeopard)
- (CGFloat)backingScaleFactor { return 1; }
- (CGFloat)maximumExtendedDynamicRangeColorComponentValue { return 1; }
- (CGFloat)maximumPotentialExtendedDynamicRangeColorComponentValue { return 1; }
- (NSString*)localizedName { return @""; }
- (NSColorSpace*)colorSpace {
  CGDirectDisplayID d = [[[self deviceDescription] objectForKey:@"NSScreenNumber"] unsignedIntValue];
  CGColorSpaceRef s = CGDisplayCopyColorSpace(d);
  NSColorSpace* r = s ? [[NSColorSpace alloc] initWithCGColorSpace:s] : nil;
  CGColorSpaceRelease(s);
  return r ? r : [NSColorSpace genericRGBColorSpace];
}
@end

@implementation NSScroller (FlyWebLeopard)
+ (NSScrollerStyle)preferredScrollerStyle { return NSScrollerStyleLegacy; }
@end
@implementation NSCursor (FlyWebLeopard)
+ (NSCursor*)currentSystemCursor { return [NSCursor currentCursor]; }
// 10.5 dibuja él estos cursores al arrastrar, pero no los da: flecha y barra normales.
+ (NSCursor*)IBeamCursorForVerticalLayout { return [NSCursor IBeamCursor]; }
+ (NSCursor*)contextualMenuCursor { return [NSCursor arrowCursor]; }
+ (NSCursor*)operationNotAllowedCursor { return [NSCursor arrowCursor]; }
+ (NSCursor*)dragCopyCursor { return [NSCursor arrowCursor]; }
+ (NSCursor*)dragLinkCursor { return [NSCursor arrowCursor]; }
@end

@interface FlyWebFinDeAlerta : NSObject {
 @public
  void (^bloque)(NSModalResponse);
}
@end
@implementation FlyWebFinDeAlerta
- (void)alertDidEnd:(NSAlert*)a returnCode:(NSInteger)c contextInfo:(void*)x {
  FlyWebFinDeAlerta* yo = (__bridge_transfer FlyWebFinDeAlerta*)x;
  if (yo->bloque) yo->bloque(c);
}
@end
@implementation NSAlert (FlyWebLeopard)
- (void)beginSheetModalForWindow:(NSWindow*)w completionHandler:(void (^)(NSModalResponse))b {
  FlyWebFinDeAlerta* f = [[FlyWebFinDeAlerta alloc] init];
  f->bloque = [b copy];
  [self beginSheetModalForWindow:w modalDelegate:f didEndSelector:@selector(alertDidEnd:returnCode:contextInfo:)
                     contextInfo:(__bridge_retained void*)f];
}
@end

@implementation NSRunningApplication {
  pid_t _pid;
}
- (pid_t)processIdentifier { return _pid; }
+ (NSRunningApplication*)runningApplicationWithProcessIdentifier:(pid_t)p {
  ProcessSerialNumber n;
  if (GetProcessForPID(p, &n) != noErr) return nil;
  NSRunningApplication* r = [[NSRunningApplication alloc] init];
  r->_pid = p;
  return r;
}
+ (NSRunningApplication*)currentApplication { return [self runningApplicationWithProcessIdentifier:getpid()]; }
- (NSString*)bundleIdentifier {
  ProcessSerialNumber n;
  if (GetProcessForPID(_pid, &n) != noErr) return nil;
  NSDictionary* d = (__bridge_transfer NSDictionary*)ProcessInformationCopyDictionary(&n, kProcessDictionaryIncludeAllInformationMask);
  return [d objectForKey:(__bridge id)kCFBundleIdentifierKey];
}
- (BOOL)activateWithOptions:(NSUInteger)o {
  ProcessSerialNumber n;
  return GetProcessForPID(_pid, &n) == noErr &&
         SetFrontProcessWithOptions(&n, o & NSApplicationActivateAllWindows ? 0 : kSetFrontProcessFrontWindowOnly) == noErr;
}
@end

// 10.5 no tiene estos ajustes de accesibilidad.
@implementation NSWorkspace (FlyWebLeopard)
- (BOOL)accessibilityDisplayShouldReduceTransparency { return NO; }
- (BOOL)accessibilityDisplayShouldIncreaseContrast { return NO; }
- (BOOL)accessibilityDisplayShouldReduceMotion { return NO; }
- (BOOL)accessibilityDisplayShouldDifferentiateWithoutColor { return NO; }
- (BOOL)accessibilityDisplayShouldInvertColors { return NO; }
- (NSRunningApplication*)frontmostApplication {
  ProcessSerialNumber n;
  pid_t p;
  if (GetFrontProcess(&n) != noErr || GetProcessPID(&n, &p) != noErr) return nil;
  return [NSRunningApplication runningApplicationWithProcessIdentifier:p];
}
- (NSRunningApplication*)menuBarOwningApplication { return [self frontmostApplication]; }
@end

// 10.5 solo tiene un aspecto.
@implementation NSAppearance
- (NSAppearanceName)name { return NSAppearanceNameAqua; }
+ (NSAppearance*)currentAppearance {
  static NSAppearance* unica;
  @synchronized(self) { if (!unica) unica = [[NSAppearance alloc] init]; }
  return unica;
}
+ (NSAppearance*)appearanceNamed:(NSAppearanceName)n { return [self currentAppearance]; }
+ (void)setCurrentAppearance:(NSAppearance*)a {}
- (NSAppearanceName)bestMatchFromAppearancesWithNames:(NSArray*)n {
  return [n containsObject:NSAppearanceNameAqua] ? NSAppearanceNameAqua : nil;
}
- (void)performAsCurrentDrawingAppearance:(void (^)(void))b { b(); }
@end
@implementation NSView (FlyWebLeopard)
- (NSAppearance*)appearance { return nil; }
- (void)setAppearance:(NSAppearance*)a {}
- (NSAppearance*)effectiveAppearance { return [NSAppearance currentAppearance]; }
@end

@implementation NSApplication (FlyWebLeopard)
- (BOOL)isFullKeyboardAccessEnabled {
  Boolean hay = 0;
  CFIndex v = CFPreferencesGetAppIntegerValue(CFSTR("AppleKeyboardUIMode"), kCFPreferencesCurrentApplication, &hay);
  return hay && (v & 2);
}
- (NSAppearance*)appearance { return nil; }
- (void)setAppearance:(NSAppearance*)a {}
- (NSAppearance*)effectiveAppearance { return [NSAppearance currentAppearance]; }
@end

@implementation NSTextInputContext
+ (NSTextInputContext*)currentInputContext {
  static NSTextInputContext* unico;
  if (!unico) unico = [[NSTextInputContext alloc] init];
  return [NSInputManager currentInputManager] ? unico : nil;
}
- (void)discardMarkedText {
  NSInputManager* m = [NSInputManager currentInputManager];
  [m markedTextAbandoned:[[NSApp keyWindow] firstResponder]];
}
- (void)invalidateCharacterCoordinates {}
@end

@implementation NSAccessibilityElement
@synthesize accessibilityParent = _padre, accessibilityChildren = _hijos;
- (BOOL)isAccessibilitySelectorAllowed:(SEL)s { return YES; }
@end

// --- Portapapeles ---
static BOOL es_direccion(NSString* t) { return [t isEqualToString:NSPasteboardTypeURL] || [t isEqualToString:NSPasteboardTypeFileURL]; }

@implementation NSPasteboardItem {
  NSMutableArray* _tipos;
  NSMutableDictionary* _datos;   // NSData; las direcciones, como texto UTF-8
}
- (id)init {
  if ((self = [super init])) {
    _tipos = [[NSMutableArray alloc] init];
    _datos = [[NSMutableDictionary alloc] init];
  }
  return self;
}
- (NSArray*)types { return [_tipos copy]; }
- (BOOL)setData:(NSData*)d forType:(NSString*)t {
  if (!d || !t) return NO;
  if (![_tipos containsObject:t]) [_tipos addObject:t];
  [_datos setObject:[d copy] forKey:t];
  return YES;
}
- (BOOL)setString:(NSString*)s forType:(NSString*)t { return [self setData:[s dataUsingEncoding:NSUTF8StringEncoding] forType:t]; }
- (BOOL)setPropertyList:(id)p forType:(NSString*)t {
  if (!p) return NO;
  return [self setData:[NSPropertyListSerialization dataFromPropertyList:p format:NSPropertyListXMLFormat_v1_0 errorDescription:NULL] forType:t];
}
- (NSData*)dataForType:(NSString*)t { return t ? [_datos objectForKey:t] : nil; }
- (NSString*)stringForType:(NSString*)t {
  NSData* d = [self dataForType:t];
  return d ? [[NSString alloc] initWithData:d encoding:NSUTF8StringEncoding] : nil;
}
- (id)propertyListForType:(NSString*)t {
  NSData* d = [self dataForType:t];
  return d ? [NSPropertyListSerialization propertyListFromData:d mutabilityOption:NSPropertyListImmutable format:NULL errorDescription:NULL]
           : nil;
}
- (NSArray*)writableTypesForPasteboard:(NSPasteboard*)p { return [self types]; }
- (id)pasteboardPropertyListForType:(NSString*)t { return [self dataForType:t]; }
@end

static NSString* texto(id x) {
  if ([x isKindOfClass:[NSData class]]) return [[NSString alloc] initWithData:x encoding:NSUTF8StringEncoding];
  return [x isKindOfClass:[NSString class]] ? x : nil;
}

// 10.5 pide declarar el tipo antes de escribirlo. Desde 10.6 basta con escribir, y Chromium cuenta con ello al arrastrar.
static void declara(NSPasteboard* p, NSString* t) {
  NSArray* hay = [p types];
  if (!t || [hay containsObject:t]) return;
  NSArray* uno = [NSArray arrayWithObject:t];
  if ([hay count]) [p addTypes:uno owner:nil]; else [p declareTypes:uno owner:nil];
}
static BOOL (*pon_datos)(id, SEL, NSData*, NSString*);
static BOOL (*pon_texto)(id, SEL, NSString*, NSString*);
static BOOL (*pon_lista)(id, SEL, id, NSString*);
static BOOL pon_datos_declarado(id self, SEL s, NSData* d, NSString* t) { declara(self, t); return pon_datos(self, s, d, t); }
static BOOL pon_texto_declarado(id self, SEL s, NSString* d, NSString* t) { declara(self, t); return pon_texto(self, s, d, t); }
static BOOL pon_lista_declarada(id self, SEL s, id d, NSString* t) { declara(self, t); return pon_lista(self, s, d, t); }

// Sin esto, writeObjects: rechaza una imagen, y «Copiar imagen» no copia nada.
@implementation NSImage (FlyWebLeopardPortapapeles)
- (NSArray*)writableTypesForPasteboard:(NSPasteboard*)p { return [NSArray arrayWithObject:NSPasteboardTypeTIFF]; }
- (id)pasteboardPropertyListForType:(NSString*)t { return [t isEqualToString:NSPasteboardTypeTIFF] ? [self TIFFRepresentation] : nil; }
@end

@implementation NSPasteboard (FlyWebLeopard)
+ (void)load {
  Class k = [NSPasteboard class];
  pon_datos = (BOOL (*)(id, SEL, NSData*, NSString*))method_setImplementation(class_getInstanceMethod(k, @selector(setData:forType:)), (IMP)pon_datos_declarado);
  pon_texto = (BOOL (*)(id, SEL, NSString*, NSString*))method_setImplementation(class_getInstanceMethod(k, @selector(setString:forType:)), (IMP)pon_texto_declarado);
  pon_lista = (BOOL (*)(id, SEL, id, NSString*))method_setImplementation(class_getInstanceMethod(k, @selector(setPropertyList:forType:)), (IMP)pon_lista_declarada);
}
- (NSInteger)clearContents { return [self declareTypes:[NSArray array] owner:nil]; }
// 10.5 guarda un solo elemento: manda el primero que trae cada tipo, y los ficheros de todos van juntos en su lista.
- (BOOL)writeObjects:(NSArray*)o {
  NSMutableArray* tipos = [NSMutableArray array];
  NSMutableDictionary* valores = [NSMutableDictionary dictionary];
  NSMutableArray* ficheros = [NSMutableArray array];
  for (id x in o) {
    if ([x isKindOfClass:[NSString class]]) {
      if (![valores objectForKey:NSPasteboardTypeString]) { [tipos addObject:NSPasteboardTypeString]; [valores setObject:x forKey:NSPasteboardTypeString]; }
      continue;
    }
    if (![x respondsToSelector:@selector(writableTypesForPasteboard:)]) return NO;
    for (NSString* t in [x writableTypesForPasteboard:self]) {
      if ([t isEqualToString:NSPasteboardTypeFileURL]) {
        NSString* s = texto([x pasteboardPropertyListForType:t]);
        NSString* ruta = s ? [[NSURL URLWithString:s] path] : nil;
        if (ruta) [ficheros addObject:ruta];
      } else if (![valores objectForKey:t]) {
        id v = [x pasteboardPropertyListForType:t];
        if (v) { [tipos addObject:t]; [valores setObject:v forKey:t]; }
      }
    }
  }
  if ([ficheros count]) { [tipos addObject:NSPasteboardTypeFileURL]; [valores setObject:ficheros forKey:NSPasteboardTypeFileURL]; }
  if (![tipos count]) return NO;
  [self addTypes:tipos owner:nil];
  BOOL bien = YES;
  for (NSString* t in tipos) {
    id v = [valores objectForKey:t];
    if ([t isEqualToString:NSPasteboardTypeURL]) {
      NSString* s = texto(v);
      NSURL* u = s ? [NSURL URLWithString:s] : nil;
      if (u) [u writeToPasteboard:self]; else bien = NO;
    } else if ([t isEqualToString:NSPasteboardTypeString]) {
      bien &= [self setString:texto(v) forType:t];
    } else if ([v isKindOfClass:[NSData class]]) {
      bien &= [self setData:v forType:t];
    } else {
      bien &= [self setPropertyList:v forType:t];
    }
  }
  return bien;
}
// Un elemento con todo lo que hay, y uno más por cada fichero a partir del segundo.
- (NSArray*)pasteboardItems {
  NSArray* tipos = [self types];
  if (![tipos count]) return [NSArray array];
  NSPasteboardItem* uno = [[NSPasteboardItem alloc] init];
  NSMutableArray* r = [NSMutableArray arrayWithObject:uno];
  NSArray* ficheros = [tipos containsObject:NSPasteboardTypeFileURL] ? [self propertyListForType:NSPasteboardTypeFileURL] : nil;
  if ([ficheros isKindOfClass:[NSArray class]]) {
    for (NSUInteger i = 0; i < [ficheros count]; i++) {
      if (i) [r addObject:[[NSPasteboardItem alloc] init]];
      [(NSPasteboardItem*)[r lastObject] setString:[[NSURL fileURLWithPath:[ficheros objectAtIndex:i]] absoluteString] forType:NSPasteboardTypeFileURL];
    }
  }
  for (NSString* t in tipos) {
    if ([t isEqualToString:NSPasteboardTypeURL]) {
      // Con ficheros, 10.5 añade también la dirección del primero: no es una dirección aparte.
      NSURL* u = [NSURL URLFromPasteboard:self];
      if (u && !([ficheros count] && [u isFileURL])) [uno setString:[u absoluteString] forType:t];
    } else if ([t isEqualToString:NSPasteboardTypeString]) {
      [uno setString:[self stringForType:t] forType:t];
    } else if (!es_direccion(t)) {
      [uno setData:[self dataForType:t] forType:t];
    }
  }
  return r;
}
- (NSArray*)readObjectsForClasses:(NSArray*)clases options:(NSDictionary*)o {
  for (Class c in clases) {
    if (c == [NSString class] && [[self types] containsObject:NSPasteboardTypeString]) return [NSArray arrayWithObject:[self stringForType:NSPasteboardTypeString]];
    if (c == [NSImage class] && [NSImage canInitWithPasteboard:self]) {
      NSImage* i = [[NSImage alloc] initWithPasteboard:self];
      if (i) return [NSArray arrayWithObject:i];
    }
    if (c == [NSURL class]) {
      NSMutableArray* r = [NSMutableArray array];
      for (NSPasteboardItem* x in [self pasteboardItems]) {
        NSString* s = [x stringForType:NSPasteboardTypeFileURL];
        if (!s) s = [x stringForType:NSPasteboardTypeURL];
        NSURL* u = s ? [NSURL URLWithString:s] : nil;
        if (u) [r addObject:u];
      }
      if ([r count]) return r;
    }
  }
  return [NSArray array];
}
@end

// --- Accesibilidad de macOS 11 ---
@implementation AXCustomContent
@synthesize label = _label, value = _value, importance = _importance;
+ (instancetype)customContentWithLabel:(NSString*)l value:(NSString*)v {
  AXCustomContent* c = [[self alloc] init];
  c->_label = [l copy];
  c->_value = [v copy];
  return c;
}
@end

// --- Arrastre ---
@implementation NSDraggingItem {
 @public
  NSImage* _imagen;
}
@synthesize item = _item, draggingFrame = _marco;
- (instancetype)initWithPasteboardWriter:(id<NSPasteboardWriting>)e {
  if ((self = [super init])) _item = e;
  return self;
}
- (void)setDraggingFrame:(NSRect)r contents:(id)i {
  _marco = r;
  _imagen = [i isKindOfClass:[NSImage class]] ? i : nil;
}
@end

static NSInteger arrastres;
@implementation NSDraggingSession {
 @public
  id<NSDraggingSource> _origen;
  NSArray* _elementos;
  NSView* _vista;
  NSEvent* _evento;
  NSInteger _numero;
}
- (NSPasteboard*)draggingPasteboard { return [NSPasteboard pasteboardWithName:NSDragPboard]; }
- (NSInteger)draggingSequenceNumber { return _numero; }
- (NSPoint)draggingLocation { return [NSEvent mouseLocation]; }
- (NSDragOperation)draggingSourceOperationMaskForLocal:(BOOL)dentro {
  return [_origen draggingSession:self sourceOperationMaskForDraggingContext:dentro ? NSDraggingContextWithinApplication
                                                                                     : NSDraggingContextOutsideApplication];
}
- (void)draggedImage:(NSImage*)i beganAt:(NSPoint)p {
  if ([_origen respondsToSelector:@selector(draggingSession:willBeginAtPoint:)]) [_origen draggingSession:self willBeginAtPoint:[NSEvent mouseLocation]];
}
- (void)draggedImage:(NSImage*)i movedTo:(NSPoint)p {
  if ([_origen respondsToSelector:@selector(draggingSession:movedToPoint:)]) [_origen draggingSession:self movedToPoint:[NSEvent mouseLocation]];
}
- (void)draggedImage:(NSImage*)i endedAt:(NSPoint)p operation:(NSDragOperation)o {
  if ([_origen respondsToSelector:@selector(draggingSession:endedAtPoint:operation:)])
    [_origen draggingSession:self endedAtPoint:[NSEvent mouseLocation] operation:o];
}
- (void)arrastra {
  NSPasteboard* p = [self draggingPasteboard];
  [p clearContents];
  NSMutableArray* o = [NSMutableArray array];
  for (NSDraggingItem* x in _elementos) if ([x item]) [o addObject:[x item]];
  NSDraggingItem* uno = [_elementos count] ? [_elementos objectAtIndex:0] : nil;
  NSImage* i = uno ? uno->_imagen : nil;
  if (!i) i = [[NSImage alloc] initWithSize:NSMakeSize(1, 1)];
  NSRect m = uno ? [uno draggingFrame] : NSZeroRect;
  // Si no hay nada que llevar o la vista ya no está en una ventana, el origen se entera de que ha terminado.
  if (![p writeObjects:o] || ![_vista window]) { [self draggedImage:i endedAt:NSZeroPoint operation:NSDragOperationNone]; return; }
  NSPoint q = [_vista isFlipped] ? NSMakePoint(NSMinX(m), NSMaxY(m)) : m.origin;
  [_vista dragImage:i at:q offset:NSZeroSize event:_evento pasteboard:p source:self slideBack:YES];
}
@end
@implementation NSView (FlyWebLeopardArrastre)
- (NSDraggingSession*)beginDraggingSessionWithItems:(NSArray*)i event:(NSEvent*)e source:(id<NSDraggingSource>)o {
  NSDraggingSession* s = [[NSDraggingSession alloc] init];
  s->_origen = o;
  s->_elementos = [i copy];
  s->_vista = self;
  s->_evento = e;
  s->_numero = ++arrastres;
  [s performSelector:@selector(arrastra) withObject:nil afterDelay:0];
  return s;
}
@end

// --- CoreGraphics, CoreText e IOKit: los modos de pantalla de 10.5 son diccionarios ---
static size_t numero(CGDisplayModeRef m, CFStringRef k) {
  CFNumberRef n = m ? CFDictionaryGetValue((CFDictionaryRef)m, k) : NULL;
  long v = 0;
  if (n) CFNumberGetValue(n, kCFNumberLongType, &v);
  return v;
}
CGDisplayModeRef CGDisplayCopyDisplayMode(CGDirectDisplayID d) { return CGDisplayModeRetain((CGDisplayModeRef)CGDisplayCurrentMode(d)); }
CFArrayRef CGDisplayCopyAllDisplayModes(CGDirectDisplayID d, CFDictionaryRef o) {
  CFArrayRef a = CGDisplayAvailableModes(d);
  return a ? CFRetain(a) : NULL;
}
size_t CGDisplayModeGetWidth(CGDisplayModeRef m) { return numero(m, kCGDisplayWidth); }
size_t CGDisplayModeGetHeight(CGDisplayModeRef m) { return numero(m, kCGDisplayHeight); }
double CGDisplayModeGetRefreshRate(CGDisplayModeRef m) { return numero(m, kCGDisplayRefreshRate); }
CGDisplayModeRef CGDisplayModeRetain(CGDisplayModeRef m) { return m ? CFRetain(m) : NULL; }
void CGDisplayModeRelease(CGDisplayModeRef m) { if (m) CFRelease(m); }
CGImageRef CGDisplayCreateImage(CGDirectDisplayID d) {
  return CGWindowListCreateImage(CGDisplayBounds(d), kCGWindowListOptionOnScreenOnly, kCGNullWindowID, kCGWindowImageDefault);
}
bool CGPreflightScreenCaptureAccess(void) { return true; }
bool CGRequestScreenCaptureAccess(void) { return true; }

CFArrayRef CTFontCopyDefaultCascadeListForLanguages(CTFontRef f, CFArrayRef l) {
  CFTypeRef a = CTFontCopyAttribute(f, kCTFontCascadeListAttribute);
  return a ? a : CFArrayCreate(NULL, NULL, 0, &kCFTypeArrayCallBacks);
}
bool CTFontDescriptorIsSystemUIFont(CTFontDescriptorRef d) {
  CFTypeRef n = CTFontDescriptorCopyAttribute(d, kCTFontFamilyNameAttribute);
  bool si = n && CFEqual(n, CFSTR("Lucida Grande"));
  if (n) CFRelease(n);
  return si;
}
IOReturn IOPMAssertionCreateWithName(CFStringRef t, IOPMAssertionLevel l, CFStringRef n, IOPMAssertionID* i) { return IOPMAssertionCreate(t, l, i); }

// Accesibilidad entre procesos (10.7). Sin ella no hay elemento remoto: la ficha va vacía y quien la recibe ya lo admite.
@interface NSAccessibilityRemoteUIElement : NSObject
@end
@implementation NSAccessibilityRemoteUIElement
+ (NSData*)remoteTokenForLocalUIElement:(id)e { return [NSData data]; }
- (id)initWithRemoteToken:(NSData*)d { return nil; }
@end
