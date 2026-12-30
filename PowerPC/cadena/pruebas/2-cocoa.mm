// Prueba 2: ventana Cocoa con el entorno Objective-C antiguo de 32 bits, mezclada con C++20 (CoreFoundation arrastra
// la libstdc++ vieja de Apple). Dibuja con Quartz, relee los píxeles y sale sola a los 4 s. LSUIElement: no roba el foco.
#import <Cocoa/Cocoa.h>
#include <objc/objc-runtime.h>
#include <format>
#include <stdexcept>
#include <string>
#include <thread>
#include <vector>
static int fallos;
#define VER(c) do{ bool ok_=(c); printf("%s %s\n",ok_?"BIEN ":"FALLO",#c); if(!ok_) fallos++; }while(0)
@protocol Saluda - (NSString*)saludo; @end
@interface Vista : NSView { int veces; std::string *nombre; } - (int)veces; @end   // variables a la vista: lo exige el entorno antiguo
@implementation Vista
- (id)initWithFrame:(NSRect)r { if((self=[super initWithFrame:r])) nombre=new std::string("FlyWeb"); return self; }
- (void)dealloc { delete nombre; [super dealloc]; }
- (int)veces { return veces; }
- (void)drawRect:(NSRect)r { veces++;
  CGContextRef c=(CGContextRef)[[NSGraphicsContext currentContext] graphicsPort];
  CGContextSetRGBFillColor(c,1,0,0,1); CGContextFillRect(c,NSRectToCGRect([self bounds]));
  CGContextSetRGBFillColor(c,0,0,1,1); CGContextFillRect(c,CGRectMake(0,0,NSWidth([self bounds])/2,NSHeight([self bounds])));
  [[NSString stringWithUTF8String:std::format("{} en el G5",*nombre).c_str()] drawAtPoint:NSMakePoint(20,20) withAttributes:nil]; }
@end
@interface Vista (Extra) <Saluda> @end
@implementation Vista (Extra) - (NSString*)saludo { return @"hola"; } @end
// En funciones separadas: GCC 15 se cierra si una sola mezcla @try con try (objc_eh_runtime_type), porque el entorno antiguo usa setjmp.
static int excepcion_objc(){ int n=0; @try{ [NSException raise:@"MiExcepcion" format:@"num %d",7]; }@catch(NSException *e){ n=[[e name] isEqualToString:@"MiExcepcion"]; }@finally{ n+=10; } return n; }
static void lanza(int k){ @try{ if(k) [NSException raise:@"Dentro" format:@"%d",k]; }@finally{ if(k>1) [NSException raise:@"Finally" format:@"x"]; } }
static int objc_anidada(){ volatile int n=0; for(int k=0;k<1000;k++){ @try{ @try{ lanza(k%3); n+=1; }@catch(NSException *e){ if(k%3==2&&[[e name] isEqualToString:@"Finally"]) n+=10; @throw; } }@catch(id e){ n+=100; } } return n; }  // 334*1 + 666*100 + 333*10
static int excepcion_cpp(){ int m=0; try{ throw std::runtime_error("cpp"); }catch(const std::exception&e){ m=std::string(e.what())=="cpp"; } return m; }
@interface Jefe : NSObject { Vista *vista; NSWindow *ventana; } @end
@implementation Jefe
- (void)applicationDidFinishLaunching:(NSNotification*)n {
  ventana=[[NSWindow alloc] initWithContentRect:NSMakeRect(200,200,400,200) styleMask:NSTitledWindowMask backing:NSBackingStoreBuffered defer:NO];
  [ventana setTitle:@"Prueba 2 del bloque 1"]; [ventana setLevel:NSFloatingWindowLevel];
  vista=[[[Vista alloc] initWithFrame:NSMakeRect(0,0,400,200)] autorelease]; [ventana setContentView:vista]; [ventana orderFrontRegardless]; [ventana display];
  [self performSelector:@selector(mira) withObject:nil afterDelay:1.0]; }
- (void)mira {
  VER([ventana isVisible]); VER([vista veces]>0); VER([[vista saludo] isEqualToString:@"hola"]); VER([vista conformsToProtocol:@protocol(Saluda)]);
  [vista lockFocus]; NSBitmapImageRep *b=[[[NSBitmapImageRep alloc] initWithFocusedViewRect:[vista bounds]] autorelease]; [vista unlockFocus];
  NSColor *i=[[b colorAtX:50 y:20] colorUsingColorSpaceName:NSDeviceRGBColorSpace],*d=[[b colorAtX:350 y:20] colorUsingColorSpaceName:NSDeviceRGBColorSpace];
  printf("píxel izquierdo %.2f %.2f %.2f, derecho %.2f %.2f %.2f\n",[i redComponent],[i greenComponent],[i blueComponent],[d redComponent],[d greenComponent],[d blueComponent]);
  VER([i blueComponent]>.7&&[i redComponent]<.4); VER([d redComponent]>.7&&[d blueComponent]<.4);
  VER(excepcion_objc()==11); VER(objc_anidada()==70264); VER(excepcion_cpp()==1);
  std::vector<std::string> v; std::thread t([&]{ NSAutoreleasePool *p=[NSAutoreleasePool new]; for(int k=0;k<1000;k++) v.push_back([[NSString stringWithFormat:@"%d",k] UTF8String]); [p release]; }); t.join(); VER(v.size()==1000&&v[999]=="999");
  NSRect r=[[vista valueForKey:@"frame"] rectValue]; VER(r.size.width==400);
  [self performSelector:@selector(fin) withObject:nil afterDelay:3.0]; }
- (void)fin { printf("RESULTADO 2-cocoa: %s (%d fallos)\n",fallos?"FALLO":"BIEN",fallos); fflush(stdout); exit(fallos!=0); }
@end
int main(){ setvbuf(stdout,NULL,_IOLBF,0); NSAutoreleasePool *p=[NSAutoreleasePool new];
  printf("sizeof(void*)=%zu AppKit %.1f\n",sizeof(void*),NSAppKitVersionNumber);
  VER(objc_getClass("Vista")!=nil);
  [NSApplication sharedApplication]; [NSApp setDelegate:[Jefe new]]; [NSApp run]; [p release]; return 1; }
