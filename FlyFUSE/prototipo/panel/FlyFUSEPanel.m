/* FlyFUSE - panel de Preferencias del Sistema: activar y desactivar cada formato (GPL 2 o posterior). macOS 10.14 en adelante.
 * Escribe ajustes.txt, el mismo fichero y formato que en el G5. El sondeo (flyfuse_X.util) lo mira cada vez que se conecta un disco. */
#import <Cocoa/Cocoa.h>
#import <PreferencePanes/PreferencePanes.h>
static NSString *RUTA(void){ return NSProcessInfo.processInfo.environment[@"FLYFUSE_AJUSTES"]?:@"/Library/Application Support/FlyFUSE/ajustes.txt"; }
static NSTextField *texto(NSString *s, CGFloat t, BOOL gris){ NSTextField *l=[NSTextField wrappingLabelWithString:s]; l.font=[NSFont systemFontOfSize:t]; l.selectable=NO; l.preferredMaxLayoutWidth=560; if(gris) l.textColor=NSColor.secondaryLabelColor; return l; }
@interface FlyFUSEPanel : NSPreferencePane @end
@implementation FlyFUSEPanel { NSMutableDictionary<NSString *,NSButton *> *_b; NSMutableDictionary<NSString *,NSTextField *> *_e; NSTextField *_aviso; NSButton *_abrir; }
- (NSString *)lee { return [NSString stringWithContentsOfFile:RUTA() encoding:NSUTF8StringEncoding error:NULL]?:@""; }
- (NSString *)valor:(NSString *)que en:(NSString *)t { NSString *v=nil; for(NSString *l in [t componentsSeparatedByString:@"\n"]){ NSMutableArray *p=[[l componentsSeparatedByCharactersInSet:NSCharacterSet.whitespaceCharacterSet] mutableCopy]; [p removeObject:@""]; if(p.count==3&&[[NSString stringWithFormat:@"%@ %@",p[0],p[1]].lowercaseString isEqual:que]) v=[p[2] lowercaseString]; } return v; }
/* Cambia solo esa línea; lo demás del fichero (exFAT, comentarios) se queda como estaba */
- (BOOL)pon:(NSString *)que si:(BOOL)si {
	NSMutableArray *s=[NSMutableArray array]; BOOL hecho=NO; NSString *n=[NSString stringWithFormat:@"%@ %@",que,si?@"si":@"no"], *t=[self lee]; while([t hasSuffix:@"\n"]) t=[t substringToIndex:t.length-1];
	for(NSString *l in t.length?[t componentsSeparatedByString:@"\n"]:@[]){ if([self valor:que en:l]){ if(!hecho) [s addObject:n]; hecho=YES; } else [s addObject:l]; } if(!hecho) [s addObject:n];
	return [[[s componentsJoinedByString:@"\n"] stringByAppendingString:@"\n"] writeToFile:RUTA() atomically:NO encoding:NSUTF8StringEncoding error:NULL]; }      /* en el sitio: conserva dueño y permisos */
- (NSButton *)casilla:(NSString *)t clave:(NSString *)k { NSButton *b=[NSButton checkboxWithTitle:t target:self action:@selector(toca:)]; b.identifier=k; _b[k]=b; return b; }
- (NSView *)loadMainView {
	_b=[NSMutableDictionary new]; _e=[NSMutableDictionary new]; NSMutableArray *v=[NSMutableArray array];
	[v addObject:texto(@"Discos que abre FlyFUSE",15,NO)]; [v addObject:texto(@"Vale para todos los usuarios de este Mac y para el próximo disco que conectes. Los que ya están abiertos siguen como están.",12,YES)];
	for(NSArray *f in @[@[@"ntfs",@"NTFS (Windows)",@"Desactivado: macOS lo abre solo para leer."],@[@"ext",@"ext2, ext3 y ext4 (Linux)",@"Desactivado: lo abre otro programa, si lo hay."]]){
		NSButton *a=[self casilla:f[1] clave:[f[0] stringByAppendingString:@" activo"]], *w=[self casilla:@"Permitir escribir" clave:[f[0] stringByAppendingString:@" escritura"]]; a.font=[NSFont boldSystemFontOfSize:13]; NSTextField *e=texto(f[2],11,YES); _e[f[0]]=e;
		NSStackView *d=[NSStackView stackViewWithViews:@[w,e]]; d.orientation=NSUserInterfaceLayoutOrientationVertical; d.alignment=NSLayoutAttributeLeading; d.spacing=4; d.edgeInsets=NSEdgeInsetsMake(0,20,8,0); [v addObject:a]; [v addObject:d]; }
	_aviso=texto(@"",11,YES); _abrir=[NSButton buttonWithTitle:@"Abrir Ajustes del Sistema…" target:self action:@selector(abre:)]; _abrir.hidden=YES; [v addObject:_aviso]; [v addObject:_abrir];
	[v addObject:texto(@"Para formatear, verificar o reparar, usa la Utilidad de Discos.",12,YES)];
	NSStackView *p=[NSStackView stackViewWithViews:v]; p.orientation=NSUserInterfaceLayoutOrientationVertical; p.alignment=NSLayoutAttributeLeading; p.spacing=10; p.edgeInsets=NSEdgeInsetsMake(20,24,20,24);
	p.frame=NSMakeRect(0,0,640,p.fittingSize.height+40); self.mainView=p; [self pinta]; return p; }
- (void)willSelect { [self pinta]; }
- (void)pinta {
	NSString *t=[self lee]; BOOL ok=[NSFileManager.defaultManager isWritableFileAtPath:RUTA()];
	for(NSString *k in _b){ NSString *x=[self valor:k en:t]; _b[k].state=[x?:([k hasSuffix:@"escritura"]?@"si":@"no") isEqual:@"si"]; _b[k].enabled=ok; }
	for(NSString *f in @[@"ntfs",@"ext"]){ BOOL a=_b[[f stringByAppendingString:@" activo"]].state; _b[[f stringByAppendingString:@" escritura"]].enabled=ok&&a; if(a) _e[f].stringValue=_b[[f stringByAppendingString:@" escritura"]].state?@"FlyFUSE lo abre para leer y escribir.":@"FlyFUSE lo abre solo para leer."; else _e[f].stringValue=[f isEqual:@"ntfs"]?@"Desactivado: macOS lo abre solo para leer.":@"Desactivado: lo abre otro programa, si lo hay."; }
	_aviso.stringValue=ok?@"":@"Solo un administrador de este Mac puede cambiar estos ajustes."; if(ok) [self extensiones]; }
/* Desde macOS 15.4 cada formato es además una extensión, que solo la persona puede activar en Ajustes. macOS no deja saber desde aquí si ya
 * lo está (FSClient solo enseña las de Apple a los demás programas): se recuerda siempre. Se activa por usuario; a quien no lo haga se le abre por NFS. */
- (void)extensiones { if(@available(macOS 15.4,*)){ BOOL a=_b[@"ntfs activo"].state||_b[@"ext activo"].state; _abrir.hidden=!a; _aviso.stringValue=a?@"Opcional: cada usuario puede activar los módulos de FlyFUSE en Ajustes → General → Ítems de inicio y extensiones → Extensiones del sistema de archivos. Sin activarlos, los discos también se abren y se escriben.":@""; } }
- (void)abre:(id)s { [NSWorkspace.sharedWorkspace openURL:[NSURL URLWithString:@"x-apple.systempreferences:com.apple.LoginItems-Settings.extension"]]; }
- (void)toca:(NSButton *)b { if(![self pon:b.identifier si:b.state]) NSBeep(); [self pinta]; }
@end
