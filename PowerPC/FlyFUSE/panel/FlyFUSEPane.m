/* FlyFUSE-ppc.prefPane: los ajustes de todo el sistema. Qué formatos monta FlyFUSE y si se puede escribir en ellos.
 * Mac OS X 10.5 PowerPC, sin nib. Los guarda ajustes.sh, como administrador; aplicar.sh vuelve a montar los discos. */
#import <PreferencePanes/PreferencePanes.h>
#import <Security/Authorization.h>
#include <sys/wait.h>

#define AJUSTES @"/Library/Application Support/FlyFUSE/ajustes.txt"
enum { EXFAT_CARGAR, EXFAT_ESCRITURA, NTFS_CARGAR, NTFS_ESCRITURA, EXT4_CARGAR, N };
static const char *formato[N] = { "exfat", "exfat", "ntfs", "ntfs", "ext4" },
    *clave[N] = { "cargar", "escritura", "cargar", "escritura", "cargar" };
/* «cargar» no depende de otro ajuste, y sin su línea vale que sí */
#define CARGAR(i) (clave[i][0] == 'c')

@interface FlyFUSEPane : NSPreferencePane {
    NSButton *b[N];
    NSProgressIndicator *rueda;
    AuthorizationRef permiso;       /* mientras el panel está abierto: así no pide la contraseña en cada cambio */
    int cambiado;
}
- (void)lee;
@end

@implementation FlyFUSEPane

- (NSTextField *)rotulo:(NSString *)t en:(NSRect)r negrita:(BOOL)n
{
    NSTextField *l = [[[NSTextField alloc] initWithFrame:r] autorelease];
    [l setStringValue:t];
    [l setBezeled:NO];
    [l setDrawsBackground:NO];
    [l setEditable:NO];
    [l setSelectable:NO];
    [l setFont:n ? [NSFont boldSystemFontOfSize:13] : [NSFont systemFontOfSize:11]];
    [[self mainView] addSubview:l];
    return l;
}

- (void)casilla:(int)i titulo:(NSString *)t en:(NSPoint)p
{
    b[i] = [[[NSButton alloc] initWithFrame:NSMakeRect(p.x, p.y, 450, 20)] autorelease];
    [b[i] setButtonType:NSSwitchButton];
    [b[i] setTitle:t];
    [b[i] setTag:i];
    [b[i] setTarget:self];
    [b[i] setAction:@selector(cambia:)];
    [[self mainView] addSubview:b[i]];
}

- (NSView *)loadMainView
{
    NSButton *a;
    [self setMainView:[[[NSView alloc] initWithFrame:NSMakeRect(0, 0, 595, 374)] autorelease]];
    [self rotulo:@"Discos exFAT" en:NSMakeRect(37, 334, 400, 20) negrita:YES];
    [self casilla:EXFAT_CARGAR titulo:@"Montar los discos exFAT" en:NSMakePoint(38, 308)];
    [self casilla:EXFAT_ESCRITURA titulo:@"Permitir escribir en ellos" en:NSMakePoint(58, 284)];
    [self rotulo:@"Discos NTFS" en:NSMakeRect(37, 246, 400, 20) negrita:YES];
    [self casilla:NTFS_CARGAR titulo:@"Montar los discos NTFS con FlyFUSE-ppc" en:NSMakePoint(38, 220)];
    [self casilla:NTFS_ESCRITURA titulo:@"Permitir escribir en ellos" en:NSMakePoint(58, 196)];
    [self rotulo:@"Si quitas la primera marca, los monta Leopard, solo para leer." en:NSMakeRect(57, 174, 500, 17) negrita:NO];
    [self rotulo:@"Discos de Linux" en:NSMakeRect(37, 136, 400, 20) negrita:YES];
    [self casilla:EXT4_CARGAR titulo:@"Montar los discos ext2, ext3 y ext4" en:NSMakePoint(38, 110)];
    [self rotulo:@"Solo para leer: FlyFUSE-ppc no escribe nada en ellos." en:NSMakeRect(57, 88, 500, 17) negrita:NO];
    [self rotulo:@"Para impedir la escritura en un solo disco, usa la app FlyFUSE-ppc." en:NSMakeRect(37, 28, 370, 17) negrita:NO];
    a = [[[NSButton alloc] initWithFrame:NSMakeRect(420, 18, 150, 32)] autorelease];
    [a setTitle:@"Abrir FlyFUSE-ppc"];
    [a setBezelStyle:NSRoundedBezelStyle];
    [a setTarget:self];
    [a setAction:@selector(abre:)];
    [[self mainView] addSubview:a];
    rueda = [[[NSProgressIndicator alloc] initWithFrame:NSMakeRect(541, 336, 16, 16)] autorelease];
    [rueda setStyle:NSProgressIndicatorSpinningStyle];
    [rueda setControlSize:NSSmallControlSize];
    [rueda setDisplayedWhenStopped:NO];
    [[self mainView] addSubview:rueda];
    [self lee];
    return [self mainView];
}

- (void)willSelect { [self lee]; }
- (void)didUnselect
{
    if (permiso) AuthorizationFree(permiso, kAuthorizationFlagDestroyRights);
    permiso = NULL;
}

/* Sin la línea «cargar», se monta; sin la de «escritura», solo se lee: igual que mount_exfat y mount_ntfs-3g */
- (BOOL)ajuste:(int)i
{
    NSString *t = [[NSString stringWithContentsOfFile:AJUSTES encoding:NSUTF8StringEncoding error:NULL] lowercaseString];
    NSArray *l = [t componentsSeparatedByString:@"\n"];
    NSString *s = [NSString stringWithFormat:@"%s %s ", formato[i], clave[i]];
    if (CARGAR(i)) return ![l containsObject:[s stringByAppendingString:@"no"]];
    return [l containsObject:[s stringByAppendingString:@"si"]];
}

- (void)lee
{
    int i;
    for (i = 0; i < N; i++) {
        [b[i] setState:[self ajuste:i] ? NSOnState : NSOffState];
        [b[i] setEnabled:CARGAR(i) || [self ajuste:i - 1]];
    }
}

- (void)di:(NSString *)titulo texto:(NSString *)t
{
    NSBeginAlertSheet(titulo, nil, nil, nil, [[self mainView] window], nil, NULL, NULL, NULL, @"%@", t);
}

- (void)cambia:(id)x
{
    int i = [x tag];
    BOOL quiere = [x state] == NSOnState;
    char *a[] = { (char *)formato[i], (char *)clave[i], quiere ? "si" : "no", NULL };
    NSString *g = [[self bundle] pathForResource:@"ajustes" ofType:@"sh"];
    FILE *h = NULL;
    char l[256];
    OSStatus e = permiso ? noErr : AuthorizationCreate(NULL, kAuthorizationEmptyEnvironment, kAuthorizationFlagDefaults, &permiso);
    if (e == noErr) e = AuthorizationExecuteWithPrivileges(permiso, [g fileSystemRepresentation], kAuthorizationFlagDefaults, a, &h);
    if (e == noErr) { while (fgets(l, sizeof l, h)) ; fclose(h); wait(NULL); }
    [self lee];
    if (e == errAuthorizationCanceled) return;
    if (e != noErr || [self ajuste:i] != quiere) {
        [self di:@"No se ha podido cambiar" texto:@"El ajuste sigue como estaba."];
        return;
    }
    cambiado = i;
    NSBeginAlertSheet(@"Ajuste guardado", @"Aplicar ahora", nil, @"Más tarde", [[self mainView] window], self, NULL,
        @selector(aplica:codigo:info:), NULL, @"Para aplicarlo ahora a los discos %@ conectados, hay que desmontarlos y volver a "
        @"montarlos. Si no, valdrá la próxima vez que los conectes.", i < NTFS_CARGAR ? @"exFAT" : i < EXT4_CARGAR ? @"NTFS" : @"de Linux");
}

- (void)aplica:(NSWindow *)v codigo:(int)c info:(void *)n
{
    NSTask *t;
    NSPipe *p = [NSPipe pipe];
    int i;
    if (c != NSAlertDefaultReturn) return;
    t = [[[NSTask alloc] init] autorelease];
    [t setLaunchPath:[[self bundle] pathForResource:@"aplicar" ofType:@"sh"]];
    [t setArguments:[NSArray arrayWithObjects:@"formato", [NSString stringWithUTF8String:formato[cambiado]],
        [NSString stringWithUTF8String:clave[cambiado]], nil]];
    [t setStandardOutput:p];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(aplicado:)
        name:NSFileHandleReadToEndOfFileCompletionNotification object:[p fileHandleForReading]];
    [[p fileHandleForReading] readToEndOfFileInBackgroundAndNotify];
    for (i = 0; i < N; i++) [b[i] setEnabled:NO];
    [rueda startAnimation:nil];
    [t launch];
}

- (void)aplicado:(NSNotification *)n
{
    NSString *s = [[[NSString alloc] initWithData:[[n userInfo] objectForKey:NSFileHandleNotificationDataItem]
        encoding:NSUTF8StringEncoding] autorelease];
    [[NSNotificationCenter defaultCenter] removeObserver:self name:[n name] object:[n object]];
    [rueda stopAnimation:nil];
    [self lee];
    if ([s length]) [self di:@"Hay discos en uso" texto:[NSString stringWithFormat:@"Siguen como estaban:\n%@\nCierra lo que los "
        @"esté usando, expúlsalos y vuelve a conectarlos.", s]];
}

- (void)abre:(id)x { [[NSWorkspace sharedWorkspace] launchApplication:@"/Applications/FlyFUSE-ppc.app"]; }
@end
