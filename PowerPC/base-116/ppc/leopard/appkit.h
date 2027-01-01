// Nombres, tipos y métodos de AppKit, Foundation y CoreGraphics posteriores a 10.5. Lo incluye previo-objc.h; las categorías y las clases
// están en appkit.m. Los nombres nuevos de algo que ya existía son solo otro nombre.
#ifndef FLYWEB_APPKIT_H_
#define FLYWEB_APPKIT_H_
#include <IOKit/pwr_mgt/IOPMLib.h>

// --- Eventos ---
#define NSEventTypeLeftMouseDown NSLeftMouseDown
#define NSEventTypeLeftMouseUp NSLeftMouseUp
#define NSEventTypeRightMouseDown NSRightMouseDown
#define NSEventTypeRightMouseUp NSRightMouseUp
#define NSEventTypeMouseMoved NSMouseMoved
#define NSEventTypeLeftMouseDragged NSLeftMouseDragged
#define NSEventTypeRightMouseDragged NSRightMouseDragged
#define NSEventTypeMouseEntered NSMouseEntered
#define NSEventTypeMouseExited NSMouseExited
#define NSEventTypeKeyDown NSKeyDown
#define NSEventTypeKeyUp NSKeyUp
#define NSEventTypeFlagsChanged NSFlagsChanged
#define NSEventTypeAppKitDefined NSAppKitDefined
#define NSEventTypeSystemDefined NSSystemDefined
#define NSEventTypeApplicationDefined NSApplicationDefined
#define NSEventTypePeriodic NSPeriodic
#define NSEventTypeCursorUpdate NSCursorUpdate
#define NSEventTypeScrollWheel NSScrollWheel
#define NSEventTypeTabletPoint NSTabletPoint
#define NSEventTypeTabletProximity NSTabletProximity
#define NSEventTypeOtherMouseDown NSOtherMouseDown
#define NSEventTypeOtherMouseUp NSOtherMouseUp
#define NSEventTypeOtherMouseDragged NSOtherMouseDragged
// 10.5 no manda nunca estos.
enum { NSEventTypeRotate = 18, NSEventTypeBeginGesture = 19, NSEventTypeEndGesture = 20, NSEventTypeGesture = 29, NSEventTypeMagnify = 30,
       NSEventTypeSwipe = 31, NSEventTypeSmartMagnify = 32, NSEventTypeQuickLook = 33, NSEventTypePressure = 34 };
#define NSEventMaskLeftMouseDown NSLeftMouseDownMask
#define NSEventMaskLeftMouseUp NSLeftMouseUpMask
#define NSEventMaskRightMouseDown NSRightMouseDownMask
#define NSEventMaskRightMouseUp NSRightMouseUpMask
#define NSEventMaskMouseMoved NSMouseMovedMask
#define NSEventMaskLeftMouseDragged NSLeftMouseDraggedMask
#define NSEventMaskRightMouseDragged NSRightMouseDraggedMask
#define NSEventMaskMouseEntered NSMouseEnteredMask
#define NSEventMaskMouseExited NSMouseExitedMask
#define NSEventMaskKeyDown NSKeyDownMask
#define NSEventMaskKeyUp NSKeyUpMask
#define NSEventMaskFlagsChanged NSFlagsChangedMask
#define NSEventMaskScrollWheel NSScrollWheelMask
#define NSEventMaskOtherMouseDown NSOtherMouseDownMask
#define NSEventMaskOtherMouseUp NSOtherMouseUpMask
#define NSEventMaskOtherMouseDragged NSOtherMouseDraggedMask
#define NSEventMaskAny NSAnyEventMask
#define NSEventModifierFlagCapsLock NSAlphaShiftKeyMask
#define NSEventModifierFlagShift NSShiftKeyMask
#define NSEventModifierFlagControl NSControlKeyMask
#define NSEventModifierFlagOption NSAlternateKeyMask
#define NSEventModifierFlagCommand NSCommandKeyMask
#define NSEventModifierFlagNumericPad NSNumericPadKeyMask
#define NSEventModifierFlagHelp NSHelpKeyMask
#define NSEventModifierFlagFunction NSFunctionKeyMask
#define NSEventModifierFlagDeviceIndependentFlagsMask NSDeviceIndependentModifierFlagsMask
typedef NSUInteger NSEventMask, NSEventModifierFlags, NSEventPhase;
enum { NSEventPhaseNone = 0, NSEventPhaseBegan = 1, NSEventPhaseStationary = 2, NSEventPhaseChanged = 4, NSEventPhaseEnded = 8,
       NSEventPhaseCancelled = 16, NSEventPhaseMayBegin = 32 };
enum { kCGScrollWheelEventScrollPhase = 99, kCGScrollWheelEventMomentumPhase = 123, kCGMouseEventWindowUnderMousePointer = 91,
       kCGMouseEventWindowUnderMousePointerThatCanHandleThisEvent = 92 };
typedef uint32_t CGScrollPhase, CGMomentumScrollPhase;
enum { kCGScrollPhaseBegan = 1, kCGScrollPhaseChanged = 2, kCGScrollPhaseEnded = 4, kCGScrollPhaseCancelled = 8, kCGScrollPhaseMayBegin = 128 };
enum { kCGMomentumScrollPhaseNone = 0, kCGMomentumScrollPhaseBegin = 1, kCGMomentumScrollPhaseContinue = 2, kCGMomentumScrollPhaseEnd = 3 };
@interface NSEvent (FlyWebLeopard)
@property(readonly, getter=isARepeat) BOOL ARepeat;
@property(readonly) NSEventPhase phase, momentumPhase;
@property(readonly) BOOL hasPreciseScrollingDeltas;
@property(readonly) CGFloat scrollingDeltaX, scrollingDeltaY, magnification;
@property(readonly) NSInteger stage;
+ (id)addLocalMonitorForEventsMatchingMask:(NSEventMask)m handler:(NSEvent* (^)(NSEvent*))b;
+ (id)addGlobalMonitorForEventsMatchingMask:(NSEventMask)m handler:(void (^)(NSEvent*))b;   // solo ratón
+ (void)removeMonitor:(id)m;
+ (NSEventModifierFlags)modifierFlags;
+ (NSUInteger)pressedMouseButtons;
@end

// --- Ventanas, pantallas y aplicaciones ---
// A cero: 10.5 no los conoce, así que ni se los pasamos ni los da nunca por puestos.
enum { NSWindowCollectionBehaviorFullScreenPrimary = 0, NSWindowCollectionBehaviorFullScreenAuxiliary = 0, NSWindowCollectionBehaviorManaged = 0,
       NSWindowCollectionBehaviorTransient = 0, NSWindowCollectionBehaviorParticipatesInCycle = 0, NSWindowCollectionBehaviorPrimary = 0 };
enum { NSWindowAnimationBehaviorDefault = 0, NSWindowAnimationBehaviorNone = 2, NSWindowAnimationBehaviorDocumentWindow = 3 };
enum { NSWindowTitleVisible = 0, NSWindowTitleHidden = 1 };
enum { NSWindowOcclusionStateVisible = 1 << 1 };
typedef NSInteger NSWindowAnimationBehavior, NSWindowTitleVisibility;
typedef NSUInteger NSWindowOcclusionState;
enum { NSUserInterfaceLayoutDirectionLeftToRight = 0, NSUserInterfaceLayoutDirectionRightToLeft = 1 };
typedef NSInteger NSUserInterfaceLayoutDirection;
#define NSBezelStyleSmallSquare NSSmallSquareBezelStyle
@class NSTouchBar;   // solo el nombre: no hay barra táctil
enum { NSWindowStyleMaskFullScreen = 1 << 14, NSWindowStyleMaskFullSizeContentView = 1 << 15 };   // ninguna ventana de 10.5 los lleva
#define NSWindowStyleMaskTexturedBackground NSTexturedBackgroundWindowMask
#define NSWindowStyleMaskUtilityWindow NSUtilityWindowMask
#define NSWindowStyleMaskNonactivatingPanel NSNonactivatingPanelMask
typedef NSUInteger NSWindowStyleMask;
typedef NSInteger NSModalResponse;
#define NSModalResponseStop NSRunStoppedResponse
#define NSModalResponseAbort NSRunAbortedResponse
#define NSModalResponseContinue NSRunContinuesResponse
#define NSModalResponseOK NSOKButton
#define NSModalResponseCancel NSCancelButton
typedef NSInteger NSScrollerStyle;
enum { NSScrollerStyleLegacy = 0, NSScrollerStyleOverlay = 1 };
@protocol NSWindowDelegate <NSObject> @end
@protocol NSMenuDelegate <NSObject> @end
@protocol NSAlertDelegate <NSObject> @end
@protocol NSSpeechSynthesizerDelegate <NSObject> @end
@interface NSWindow (FlyWebLeopard)
@property(readonly, getter=isVisible) BOOL visible;
@property(readonly, getter=isSheet) BOOL sheet;
@property(readonly, getter=isOnActiveSpace) BOOL onActiveSpace;
@property(readonly) CGFloat backingScaleFactor;
+ (NSInteger)windowNumberAtPoint:(NSPoint)p belowWindowWithWindowNumber:(NSInteger)n;
- (NSRect)convertRectToScreen:(NSRect)r;
- (NSRect)convertRectFromScreen:(NSRect)r;
- (NSPoint)convertPointToScreen:(NSPoint)p;
- (NSPoint)convertPointFromScreen:(NSPoint)p;
@end
@interface NSWindow (FlyWebLeopardVarios)
// 10.5 no avisa de qué ventanas quedan tapadas: solo deja de estar visible la que está en el Dock.
@property(readonly) NSWindowOcclusionState occlusionState;
@property NSWindowAnimationBehavior animationBehavior;   // siempre None: aparecen y se van sin animación
@property NSWindowTitleVisibility titleVisibility;
@property BOOL titlebarAppearsTransparent;
@property(getter=isMovable) BOOL movable;
@property(readonly) NSWindow* sheetParent;
@property(readonly) NSArray* sheets;
@property(readonly) NSUserInterfaceLayoutDirection windowTitlebarLayoutDirection;
- (void)setStyleMask:(NSWindowStyleMask)m;   // 10.5 no puede cambiarlo: no hace nada
- (void)toggleFullScreen:(id)x;              // pendiente: no hace nada
- (void)performWindowDragWithEvent:(NSEvent*)e;
@end
// Métodos que existen; falta el tipo.
@interface NSWindow (FlyWebLeopardTipos)
@property(strong) __kindof NSView* contentView;
@end
@interface NSScreen (FlyWebLeopard)
@property(readonly) CGFloat backingScaleFactor, maximumExtendedDynamicRangeColorComponentValue,
    maximumPotentialExtendedDynamicRangeColorComponentValue;
@property(readonly) NSColorSpace* colorSpace;
@property(readonly) NSString* localizedName;
@end
@interface NSScroller (FlyWebLeopard)
+ (NSScrollerStyle)preferredScrollerStyle;
@end
@interface NSCursor (FlyWebLeopard)
+ (NSCursor*)currentSystemCursor;
+ (NSCursor*)IBeamCursorForVerticalLayout;
+ (NSCursor*)contextualMenuCursor;
+ (NSCursor*)operationNotAllowedCursor;
+ (NSCursor*)dragCopyCursor;
+ (NSCursor*)dragLinkCursor;
@end
#define NSControlStateValueOn NSOnState
#define NSControlStateValueOff NSOffState
#define NSControlStateValueMixed NSMixedState
@interface NSSpeechSynthesizer (FlyWebLeopard)
@property(readonly, getter=isSpeaking) BOOL speaking;
@end
@interface NSAlert (FlyWebLeopard)
- (void)beginSheetModalForWindow:(NSWindow*)w completionHandler:(void (^)(NSModalResponse))b;
@end
typedef NSInteger NSApplicationActivationPolicy;
enum { NSApplicationActivationPolicyRegular = 0, NSApplicationActivationPolicyAccessory = 1, NSApplicationActivationPolicyProhibited = 2 };
@interface NSApplication (FlyWebLeopardActivacion)
@property(readonly) NSApplicationActivationPolicy activationPolicy;
@property(readonly) id accessibilityFocusedWindow;
- (BOOL)setActivationPolicy:(NSApplicationActivationPolicy)p;
@end
@interface NSMenu (FlyWebLeopard)
@property(readonly) NSSize size;   // aproximado: lo que ocupan sus títulos
- (void)setMinimumWidth:(CGFloat)a;
- (void)setUserInterfaceLayoutDirection:(NSUserInterfaceLayoutDirection)d;
- (BOOL)popUpMenuPositioningItem:(NSMenuItem*)i atLocation:(NSPoint)p inView:(NSView*)v;
@end
@interface NSControl (FlyWebLeopard)
@property(strong) __kindof NSCell* cell;
@end
@interface NSCell (FlyWebLeopard)
- (void)setUserInterfaceLayoutDirection:(NSUserInterfaceLayoutDirection)d;
@end
@interface NSTextField (FlyWebLeopard)
+ (instancetype)labelWithString:(NSString*)s;
@end
@interface NSView (FlyWebLeopardVarios)
- (void)showDefinitionForAttributedString:(NSAttributedString*)s atPoint:(NSPoint)p;
@end
// La tiene AppKit de 10.5 sin declararla.
@interface NSView (FlyWebLeopardTipos)
@property(getter=isHidden) BOOL hidden;
- (id)inputContext;
@end
@interface NSResponder (FlyWebLeopard)
- (void)magnifyWithEvent:(NSEvent*)e;   // solo el nombre: la tiene la vista que la usa
@end
@interface NSAnimationContext (FlyWebLeopard)
+ (void)runAnimationGroup:(void (^)(NSAnimationContext*))b completionHandler:(void (^)(void))f;
@end
@protocol NSAnimationDelegate <NSObject> @end
@protocol NSOpenSavePanelDelegate <NSObject> @end
// Se guardan la carpeta y el nombre, y se dan al abrir el panel, que es como lo quiere 10.5.
@interface NSSavePanel (FlyWebLeopard)
- (void)setDirectoryURL:(NSURL*)u;
- (void)setNameFieldStringValue:(NSString*)n;
- (void)beginSheetModalForWindow:(NSWindow*)w completionHandler:(void (^)(NSInteger))b;
@end
@interface NSSpellChecker (FlyWebLeopard)
@property(class, readonly, getter=isAutomaticTextReplacementEnabled) BOOL automaticTextReplacementEnabled;
@property(class, readonly, getter=isAutomaticQuoteSubstitutionEnabled) BOOL automaticQuoteSubstitutionEnabled;
@property(class, readonly, getter=isAutomaticDashSubstitutionEnabled) BOOL automaticDashSubstitutionEnabled;
@end
@class NSRunningApplication;
enum { NSApplicationActivateAllWindows = 1, NSApplicationActivateIgnoringOtherApps = 2 };
@interface NSWorkspace (FlyWebLeopard)
@property(readonly) BOOL accessibilityDisplayShouldReduceTransparency, accessibilityDisplayShouldIncreaseContrast,
    accessibilityDisplayShouldReduceMotion, accessibilityDisplayShouldDifferentiateWithoutColor, accessibilityDisplayShouldInvertColors;
@property(readonly) NSRunningApplication *frontmostApplication, *menuBarOwningApplication;
@end
@interface NSRunningApplication : NSObject
@property(readonly) pid_t processIdentifier;
@property(readonly) NSString* bundleIdentifier;
+ (NSRunningApplication*)runningApplicationWithProcessIdentifier:(pid_t)p;
+ (NSRunningApplication*)currentApplication;
- (BOOL)activateWithOptions:(NSUInteger)o;
@end
typedef NSString* NSAppearanceName;
@interface NSAppearance : NSObject
@property(readonly) NSAppearanceName name;
+ (NSAppearance*)appearanceNamed:(NSAppearanceName)n;
+ (NSAppearance*)currentAppearance;
+ (void)setCurrentAppearance:(NSAppearance*)a;
- (NSAppearanceName)bestMatchFromAppearancesWithNames:(NSArray*)n;
- (void)performAsCurrentDrawingAppearance:(void (^)(void))b;
@end
@interface NSView (FlyWebLeopard)
@property(strong) NSAppearance* appearance;
@property(readonly) NSAppearance* effectiveAppearance;
@end
@interface NSApplication (FlyWebLeopardAspecto)
@property(readonly, getter=isFullKeyboardAccessEnabled) BOOL fullKeyboardAccessEnabled;
@property(strong) NSAppearance* appearance;
@property(readonly) NSAppearance* effectiveAppearance;
@end
@interface NSTextInputContext : NSObject
+ (NSTextInputContext*)currentInputContext;
- (void)discardMarkedText;
- (void)invalidateCharacterCoordinates;
@end

typedef short NSEventSubtype;
#define NSEventSubtypeTabletPoint NSTabletPointEventSubtype
#define NSEventSubtypeTabletProximity NSTabletProximityEventSubtype
#define NSPointingDeviceTypeEraser NSEraserPointingDevice
#define NSPointingDeviceTypePen NSPenPointingDevice
#define NSPointingDeviceTypeCursor NSCursorPointingDevice

// --- Letra, color e imágenes ---
#define NSTextAlignmentLeft NSLeftTextAlignment
#define NSTextAlignmentRight NSRightTextAlignment
#define NSTextAlignmentCenter NSCenterTextAlignment
#define NSWritingDirectionAttributeName @"NSWritingDirection"   // 10.5 no le hace caso
enum { NSWritingDirectionEmbedding = 0, NSWritingDirectionOverride = 1 << 1 };
typedef CGFloat NSFontWeight;
#define NSFontWeightUltraLight ((CGFloat)-0.8)
#define NSFontWeightThin ((CGFloat)-0.6)
#define NSFontWeightLight ((CGFloat)-0.4)
#define NSFontWeightRegular ((CGFloat)0)
#define NSFontWeightMedium ((CGFloat)0.23)
#define NSFontWeightSemibold ((CGFloat)0.3)
#define NSFontWeightBold ((CGFloat)0.4)
#define NSFontWeightHeavy ((CGFloat)0.56)
#define NSFontWeightBlack ((CGFloat)0.62)
#define NSBitmapImageFileTypePNG NSPNGFileType
#define NSBitmapImageFileTypeJPEG NSJPEGFileType
#define NSBitmapImageFileTypeTIFF NSTIFFFileType
@interface NSFont (FlyWebLeopard)
+ (NSFont*)systemFontOfSize:(CGFloat)s weight:(NSFontWeight)w;
@end
@interface NSImage (FlyWebLeopard)
- (CGImageRef)CGImageForProposedRect:(NSRect*)r context:(NSGraphicsContext*)c hints:(NSDictionary*)h CF_RETURNS_NOT_RETAINED;
- (instancetype)initWithCGImage:(CGImageRef)i size:(NSSize)s;
+ (NSImage*)imageWithSize:(NSSize)s flipped:(BOOL)f drawingHandler:(BOOL (^)(NSRect))b;
@end
@interface NSBitmapImageRep (FlyWebLeopard)
@property(readonly) NSColorSpace* colorSpace;
- (NSBitmapImageRep*)bitmapImageRepByRetaggingWithColorSpace:(NSColorSpace*)s;
@end
@interface NSColor (FlyWebLeopardTabla)
@property(class, readonly) NSArray* alternatingContentBackgroundColors;
@property(class, readonly) NSColor *controlAccentColor, *unemphasizedSelectedContentBackgroundColor, *secondaryLabelColor;
@end

// --- Portapapeles y arrastre ---
typedef NSString* NSPasteboardType;
typedef NSString* NSPasteboardName;
typedef NSUInteger NSPasteboardWritingOptions, NSPasteboardReadingOptions;
enum { NSPasteboardWritingPromised = 1 << 9 };
#define NSPasteboardTypeString NSStringPboardType
#define NSPasteboardTypeRTF NSRTFPboardType
#define NSPasteboardTypeTIFF NSTIFFPboardType
#define NSPasteboardTypeHTML NSHTMLPboardType
#define NSPasteboardTypeURL NSURLPboardType
#define NSPasteboardTypeFileURL NSFilenamesPboardType
#define NSPasteboardTypePNG @"public.png"
#define NSPasteboardNameGeneral NSGeneralPboard
#define NSPasteboardNameFind NSFindPboard
#define NSPasteboardNameDrag NSDragPboard
@protocol NSPasteboardWriting <NSObject>
- (NSArray*)writableTypesForPasteboard:(NSPasteboard*)p;
- (id)pasteboardPropertyListForType:(NSString*)t;
@optional
- (NSPasteboardWritingOptions)writingOptionsForType:(NSString*)t pasteboard:(NSPasteboard*)p;
@end
// En un elemento, las direcciones son texto, como en los sistemas modernos; al escribirlo o leerlo se pasa al formato de 10.5, que para
// los ficheros es una lista de rutas y para las direcciones lo que hace NSURL.
@interface NSPasteboardItem : NSObject <NSPasteboardWriting>
@property(readonly) NSArray* types;
- (BOOL)setData:(NSData*)d forType:(NSString*)t;
- (BOOL)setString:(NSString*)s forType:(NSString*)t;
- (BOOL)setPropertyList:(id)p forType:(NSString*)t;
- (NSData*)dataForType:(NSString*)t;
- (NSString*)stringForType:(NSString*)t;
- (id)propertyListForType:(NSString*)t;
@end
@interface NSPasteboard (FlyWebLeopard)
@property(readonly) NSArray* pasteboardItems;
- (NSInteger)clearContents;
- (BOOL)writeObjects:(NSArray*)o;
- (NSArray*)readObjectsForClasses:(NSArray*)c options:(NSDictionary*)o;
@end
typedef NSInteger NSDraggingContext;
enum { NSDraggingContextOutsideApplication = 0, NSDraggingContextWithinApplication = 1 };
@interface NSDraggingItem : NSObject
@property(readonly, strong) id item;
@property NSRect draggingFrame;
- (instancetype)initWithPasteboardWriter:(id<NSPasteboardWriting>)e;
- (void)setDraggingFrame:(NSRect)r contents:(id)imagen;
@end
@interface NSDraggingSession : NSObject
@property(readonly) NSPasteboard* draggingPasteboard;
@property(readonly) NSInteger draggingSequenceNumber;
@property(readonly) NSPoint draggingLocation;
@end
@protocol NSDraggingSource <NSObject>
- (NSDragOperation)draggingSession:(NSDraggingSession*)s sourceOperationMaskForDraggingContext:(NSDraggingContext)c;
@optional
- (void)draggingSession:(NSDraggingSession*)s willBeginAtPoint:(NSPoint)p;
- (void)draggingSession:(NSDraggingSession*)s movedToPoint:(NSPoint)p;
- (void)draggingSession:(NSDraggingSession*)s endedAtPoint:(NSPoint)p operation:(NSDragOperation)o;
@end
@protocol NSDraggingDestination <NSObject>
@optional
- (NSDragOperation)draggingEntered:(id<NSDraggingInfo>)i;
- (NSDragOperation)draggingUpdated:(id<NSDraggingInfo>)i;
- (void)draggingExited:(id<NSDraggingInfo>)i;
- (BOOL)prepareForDragOperation:(id<NSDraggingInfo>)i;
- (BOOL)performDragOperation:(id<NSDraggingInfo>)i;
- (void)concludeDragOperation:(id<NSDraggingInfo>)i;
- (void)draggingEnded:(id<NSDraggingInfo>)i;
@end
@interface NSView (FlyWebLeopardArrastre)
// Hecho con dragImage:at:…, que no vuelve hasta soltar: empieza en la siguiente vuelta del bucle, como si fuera asíncrono.
- (NSDraggingSession*)beginDraggingSessionWithItems:(NSArray*)i event:(NSEvent*)e source:(id<NSDraggingSource>)o;
@end

// --- Accesibilidad ---
@protocol NSServicesMenuRequestor <NSObject>
@optional
- (BOOL)writeSelectionToPasteboard:(NSPasteboard*)p types:(NSArray*)t;
- (BOOL)readSelectionFromPasteboard:(NSPasteboard*)p;
@end
#define NSAccessibilitySelectedChildrenMovedNotification @"AXSelectedChildrenMoved"
#define NSAccessibilityUnitsChangedNotification @"AXUnitsChanged"
#define NSAccessibilityRequiredAttribute @"AXRequired"
#define NSAccessibilitySelectedCellsChangedNotification @"AXSelectedCellsChanged"
typedef void (*AXObserverCallbackWithInfo)(AXObserverRef o, AXUIElementRef e, CFStringRef n, CFDictionaryRef d, void* r);
// Solo la usa el registrador de las pruebas: aquí siempre falla.
static inline AXError AXObserverCreateWithInfoCallback(pid_t p, AXObserverCallbackWithInfo f, AXObserverRef* o) {
  (void)p; (void)f; *o = 0;
  return kAXErrorNotImplemented;
}
// Las funciones están en 10.5, sin cabecera.
#ifdef __cplusplus
extern "C" {
#endif
typedef const struct __AXTextMarker* AXTextMarkerRef;
typedef const struct __AXTextMarkerRange* AXTextMarkerRangeRef;
CFTypeID AXTextMarkerGetTypeID(void);
AXTextMarkerRef AXTextMarkerCreate(CFAllocatorRef a, const UInt8* b, CFIndex n) CF_RETURNS_RETAINED;
CFIndex AXTextMarkerGetLength(AXTextMarkerRef m);
const UInt8* AXTextMarkerGetBytePtr(AXTextMarkerRef m);
CFTypeID AXTextMarkerRangeGetTypeID(void);
AXTextMarkerRangeRef AXTextMarkerRangeCreate(CFAllocatorRef a, AXTextMarkerRef i, AXTextMarkerRef f) CF_RETURNS_RETAINED;
AXTextMarkerRef AXTextMarkerRangeCopyStartMarker(AXTextMarkerRangeRef r) CF_RETURNS_RETAINED;
AXTextMarkerRef AXTextMarkerRangeCopyEndMarker(AXTextMarkerRangeRef r) CF_RETURNS_RETAINED;
#ifdef __cplusplus
}
#endif
typedef NSString *NSAccessibilityRole, *NSAccessibilitySubrole;
typedef NSInteger NSAccessibilityPriorityLevel;
enum { NSAccessibilityPriorityLow = 10, NSAccessibilityPriorityMedium = 50, NSAccessibilityPriorityHigh = 90 };
#define NSAccessibilityAnnouncementKey @"AXAnnouncementKey"
#define NSAccessibilityPriorityKey @"AXPriorityKey"
#define NSAccessibilityCellRole @"AXCell"
#define NSAccessibilityLevelIndicatorRole @"AXLevelIndicator"
#define NSAccessibilityDefinitionListSubrole @"AXDefinitionList"
#define NSAccessibilityContentListSubrole @"AXContentList"
#define NSAccessibilityColumnIndexRangeAttribute @"AXColumnIndexRange"
#define NSAccessibilityRowIndexRangeAttribute @"AXRowIndexRange"
#define NSAccessibilityRowHeaderUIElementsAttribute @"AXRowHeaderUIElements"
#define NSAccessibilityVisibleCellsAttribute @"AXVisibleCells"
#define NSAccessibilityPlaceholderValueAttribute @"AXPlaceholderValue"
#define NSAccessibilityMarkedMisspelledTextAttribute @"AXMarkedMisspelled"
#define NSAccessibilityCellForColumnAndRowParameterizedAttribute @"AXCellForColumnAndRow"
// 10.5 avisa sin datos añadidos.
static inline void NSAccessibilityPostNotificationWithUserInfo(id e, NSString* n, NSDictionary* d) {
  (void)d;
  if (e) NSAccessibilityPostNotification(e, n);
}
@protocol NSAccessibility <NSObject>
@optional
@property(copy) NSString *accessibilityRole, *accessibilitySubrole, *accessibilityTitle, *accessibilityLabel;
@property(readonly) id accessibilityFocusedUIElement;
@property(weak) id accessibilityParent;
@property(copy) NSArray* accessibilityChildren;
@property NSRect accessibilityFrame;
@end
@interface NSAccessibilityElement : NSObject <NSAccessibility> {
  @private id __weak _padre; NSArray* __strong _hijos;   // a la vista: las hijas llevan fijo el sitio de las suyas
}
- (BOOL)isAccessibilitySelectorAllowed:(SEL)s;
@end
// Lo que AppKit de 10.5 sabe decir con su forma antigua (accessibilityAttributeValue:).
@interface NSView (FlyWebLeopardAccesibilidad) <NSAccessibility>
@end
@interface NSWindow (FlyWebLeopardAccesibilidad) <NSAccessibility>
@end
#define kAXValueTypeCFRange ((AXValueType)kAXValueCFRangeType)
#define NSAccessibilityRowExpandedNotification @"AXRowExpanded"
#define NSAccessibilityRowCollapsedNotification @"AXRowCollapsed"
#define NSAccessibilityLayoutChangedNotification @"AXLayoutChanged"
#define NSAccessibilityColumnHeaderUIElementsAttribute @"AXColumnHeaderUIElements"
#define NSAccessibilityAnnouncementRequestedNotification @"AXAnnouncementRequested"

// --- Foundation ---
#ifndef NSEC_PER_MSEC
#define NSEC_PER_MSEC 1000000ull
#endif
NS_INLINE CFTypeRef CFBridgingRetain(id x) CF_RETURNS_RETAINED;
NS_INLINE CFTypeRef CFBridgingRetain(id x) { return (__bridge_retained CFTypeRef)x; }
NS_INLINE id CFBridgingRelease(CFTypeRef CF_CONSUMED x) { return (__bridge_transfer id)x; }
#ifdef __cplusplus
extern "C" {
#endif
CFTypeRef CFAutorelease(CFTypeRef CF_CONSUMED x);
void CFRunLoopPerformBlock(CFRunLoopRef r, CFTypeRef modo, void (^b)(void));
#ifdef __cplusplus
}
#endif
// Como en 10.6, pero aquí son nuestras.
enum { OBJC_ASSOCIATION_ASSIGN = 0, OBJC_ASSOCIATION_RETAIN_NONATOMIC = 1, OBJC_ASSOCIATION_COPY_NONATOMIC = 3, OBJC_ASSOCIATION_RETAIN = 01401,
       OBJC_ASSOCIATION_COPY = 01403 };
#ifdef __cplusplus
extern "C" {
#endif
void objc_setAssociatedObject(id o, const void* k, id v, uintptr_t modo);
id objc_getAssociatedObject(id o, const void* k);
#ifdef __cplusplus
}
#endif
enum { NSAttributedStringEnumerationReverse = 2, NSAttributedStringEnumerationLongestEffectiveRangeNotRequired = 1 << 20 };
@interface NSAttributedString (FlyWebLeopard)
- (void)enumerateAttributesInRange:(NSRange)r options:(NSUInteger)o usingBlock:(void (^)(NSDictionary* a, NSRange r, BOOL* para))b;
@end
@interface NSOperationQueue (FlyWebLeopard)
+ (NSOperationQueue*)mainQueue;   // nil: solo sirve para decir «en el mismo hilo» al apuntarse a un aviso
@end
#define NSCalendarIdentifierGregorian NSGregorianCalendar
enum { NSLocaleLanguageDirectionUnknown = 0, NSLocaleLanguageDirectionLeftToRight = 1, NSLocaleLanguageDirectionRightToLeft = 2 };
typedef NSUInteger NSLocaleLanguageDirection;
@interface NSLocale (FlyWebLeopard)
+ (instancetype)localeWithLocaleIdentifier:(NSString*)s;
+ (NSString*)canonicalLanguageIdentifierFromString:(NSString*)s;
+ (NSLocaleLanguageDirection)characterDirectionForLanguage:(NSString*)s;
@end
@interface NSArray FW_O (FlyWebLeopard)
@property(readonly) FW_OBJ firstObject;
- (void)enumerateObjectsUsingBlock:(void (^)(FW_OBJ o, NSUInteger i, BOOL* para))b;
@end
@interface NSDictionary (FlyWebLeopard)
- (void)enumerateKeysAndObjectsUsingBlock:(void (^)(id k, id o, BOOL* para))b;
@end
@interface NSNotificationCenter (FlyWebLeopard)
- (id)addObserverForName:(NSString*)n object:(id)o queue:(NSOperationQueue*)q usingBlock:(void (^)(NSNotification*))b;
@end
typedef NSString* NSURLResourceKey;
#define NSURLFileSizeKey @"NSURLFileSizeKey"
#define NSURLLocalizedNameKey @"NSURLLocalizedNameKey"
#define NSURLHasHiddenExtensionKey @"NSURLHasHiddenExtensionKey"
#define NSURLTypeIdentifierKey @"NSURLTypeIdentifierKey"
#define NSURLContentTypeKey @"NSURLContentTypeKey"
#define NSURLQuarantinePropertiesKey @"NSURLQuarantinePropertiesKey"
@interface NSURL (FlyWebLeopard)
@property(readonly) NSString *lastPathComponent, *pathExtension;
@property(readonly) NSURL* filePathURL;
- (BOOL)checkResourceIsReachableAndReturnError:(NSError* __autoreleasing*)e;
- (BOOL)getResourceValue:(out id __autoreleasing*)v forKey:(NSString*)k error:(NSError* __autoreleasing*)e;
- (NSDictionary*)resourceValuesForKeys:(NSArray*)k error:(NSError* __autoreleasing*)e;
- (BOOL)setResourceValue:(id)v forKey:(NSString*)k error:(NSError* __autoreleasing*)e;
@end
@interface NSUUID : NSObject
@property(readonly) NSString* UUIDString;
+ (instancetype)UUID;
@end
#define kUTTypeInternetLocation CFSTR("com.apple.internet-location")
#define kUTTypeScalableVectorGraphics CFSTR("public.svg-image")

// Avisos que 10.5 no manda: quien se apunta no recibe nada.
#define NSWorkspaceDidActivateApplicationNotification @"NSWorkspaceDidActivateApplicationNotification"
#define NSWorkspaceActiveSpaceDidChangeNotification @"NSWorkspaceActiveSpaceDidChangeNotification"
#define NSWorkspaceAccessibilityDisplayOptionsDidChangeNotification @"NSWorkspaceAccessibilityDisplayOptionsDidChangeNotification"
#define NSWindowWillStartLiveResizeNotification @"NSWindowWillStartLiveResizeNotification"
#define NSWindowDidEndLiveResizeNotification @"NSWindowDidEndLiveResizeNotification"
#define NSWindowDidChangeBackingPropertiesNotification @"NSWindowDidChangeBackingPropertiesNotification"
#define NSWindowWillEnterFullScreenNotification @"NSWindowWillEnterFullScreenNotification"
#define NSWindowDidEnterFullScreenNotification @"NSWindowDidEnterFullScreenNotification"
#define NSWindowWillExitFullScreenNotification @"NSWindowWillExitFullScreenNotification"
#define NSWindowDidExitFullScreenNotification @"NSWindowDidExitFullScreenNotification"
#define NSWorkspaceScreensDidSleepNotification @"NSWorkspaceScreensDidSleepNotification"
#define NSWorkspaceScreensDidWakeNotification @"NSWorkspaceScreensDidWakeNotification"
#define kCTFontManagerRegisteredFontsChangedNotification CFSTR("CTFontManagerFontChangedNotification")
// Este lo manda la capa, al ir una ventana al Dock y al volver.
#define NSWindowDidChangeOcclusionStateNotification @"NSWindowDidChangeOcclusionStateNotification"
#define NSWorkspaceApplicationKey @"NSWorkspaceApplicationKey"
#define NSPreferredScrollerStyleDidChangeNotification @"NSPreferredScrollerStyleDidChangeNotification"
#define NSScreenColorSpaceDidChangeNotification @"NSScreenColorSpaceDidChangeNotification"
#define NSTextInputContextKeyboardSelectionDidChangeNotification @"NSTextInputContextKeyboardSelectionDidChangeNotification"
#define NSAppearanceNameAqua @"NSAppearanceNameAqua"
#define NSAppearanceNameDarkAqua @"NSAppearanceNameDarkAqua"
#define NSAppearanceNameAccessibilityHighContrastAqua @"NSAppearanceNameAccessibilityHighContrastAqua"
#define NSAppearanceNameAccessibilityHighContrastDarkAqua @"NSAppearanceNameAccessibilityHighContrastDarkAqua"

// --- CoreGraphics, CoreText e IOKit ---
#ifdef __cplusplus
extern "C" {
#endif
typedef const struct FlyWebDisplayMode* CGDisplayModeRef;
CGDisplayModeRef CGDisplayCopyDisplayMode(CGDirectDisplayID d) CF_RETURNS_RETAINED;
CFArrayRef CGDisplayCopyAllDisplayModes(CGDirectDisplayID d, CFDictionaryRef o) CF_RETURNS_RETAINED;
size_t CGDisplayModeGetWidth(CGDisplayModeRef m);
size_t CGDisplayModeGetHeight(CGDisplayModeRef m);
double CGDisplayModeGetRefreshRate(CGDisplayModeRef m);
CGDisplayModeRef CGDisplayModeRetain(CGDisplayModeRef m);
void CGDisplayModeRelease(CGDisplayModeRef m);
CGImageRef CGDisplayCreateImage(CGDirectDisplayID d) CF_RETURNS_RETAINED;
bool CGPreflightScreenCaptureAccess(void);
bool CGRequestScreenCaptureAccess(void);
CFArrayRef CTFontCopyDefaultCascadeListForLanguages(CTFontRef f, CFArrayRef l) CF_RETURNS_RETAINED;
bool CTFontDescriptorIsSystemUIFont(CTFontDescriptorRef d);
IOReturn IOPMAssertionCreateWithName(CFStringRef t, IOPMAssertionLevel l, CFStringRef n, IOPMAssertionID* i);
#ifdef __cplusplus
}
#endif
#define kCTFontManagerScopeProcess 1
enum { kCGEventUnacceleratedPointerMovementX = 170, kCGEventUnacceleratedPointerMovementY = 171 };   // 10.5 da siempre 0
#define kIOHIDTransportUSBValue "USB"
#define kIOHIDTransportBluetoothValue "Bluetooth"
#define kIOHIDTransportBluetoothLowEnergyValue "BluetoothLowEnergy"
#endif
