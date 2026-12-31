/* FlyFUSE-ppc.app: los discos exFAT, NTFS y de Linux conectados, si se puede escribir en cada uno, y los ficheros que se quedaron a medio
 * copiar. Los ajustes de todo el sistema están en el panel (panel/). Mac OS X 10.5 PowerPC, sin nib. No formatea ni borra nada: para formatear abre la Utilidad de Discos.
 * Verificar y reparar lo hace diskutil, que llama a sistema/fsck_flyfuse. */
#import <Cocoa/Cocoa.h>
#import <DiskArbitration/DiskArbitration.h>
#include <pwd.h>
#include <sys/mount.h>
#include <sys/stat.h>
#include <sys/xattr.h>

#define CARPETA @"/Library/Application Support/FlyFUSE"

@interface App : NSObject {
    NSWindow *ventana;
    NSTableView *tDiscos, *tFicheros;
    NSMutableArray *discos, *ficheros;
    NSButton *verificar, *reparar, *escribir, *mostrar;
    NSTextField *porque;
    NSProgressIndicator *rueda;
    NSTextView *texto;
    NSTask *tarea;
    NSString *enMarcha;      /* el disco de la tarea */
    BOOL estabaMontado, reparando;
}
- (void)refrescar;
- (void)leeFicheros;
- (void)escrituraDe:(NSDictionary *)d;
- (void)pideRefrescar;
@end

static void cambio(DADiskRef d, void *yo) { [(App *)yo pideRefrescar]; }
static void cambio2(DADiskRef d, CFArrayRef claves, void *yo) { [(App *)yo pideRefrescar]; }

/* ¿Sigue con la etiqueta roja que le puso sistema/cortados.c? */
static BOOL rojo(NSString *f)
{
    unsigned char i[32];
    return getxattr([f fileSystemRepresentation], XATTR_FINDERINFO_NAME, i, 32, 0, XATTR_NOFOLLOW) == 32 && ((i[9] >> 1) & 7) == 6;
}

static NSString *tamano(unsigned long long b)
{
    double g = b / 1073741824.0;
    NSString *s = g >= 1 ? [NSString stringWithFormat:@"%.1f GB", g] : [NSString stringWithFormat:@"%.0f MB", b / 1048576.0];
    return [s stringByReplacingOccurrencesOfString:@"." withString:@","];
}

/* Los discos ext2, ext3 y ext4 solo se leen: ni escritura, ni verificar, ni reparar */
static BOOL deLinux(NSDictionary *d) { return [[d objectForKey:@"formato"] isEqual:@"Linux"]; }

@implementation App

- (NSButton *)boton:(NSString *)t en:(NSRect)r accion:(SEL)a tipo:(int)tipo
{
    NSButton *b = [[[NSButton alloc] initWithFrame:r] autorelease];
    [b setTitle:t];
    if (tipo) [b setButtonType:NSSwitchButton];
    else [b setBezelStyle:NSRoundedBezelStyle];
    [b setTarget:self];
    [b setAction:a];
    [[ventana contentView] addSubview:b];
    return b;
}

- (NSTextField *)rotulo:(NSString *)t en:(NSRect)r pequeno:(BOOL)p
{
    NSTextField *l = [[[NSTextField alloc] initWithFrame:r] autorelease];
    [l setStringValue:t];
    [l setBezeled:NO];
    [l setDrawsBackground:NO];
    [l setEditable:NO];
    [l setSelectable:NO];
    [l setFont:p ? [NSFont systemFontOfSize:11] : [NSFont boldSystemFontOfSize:13]];
    [[ventana contentView] addSubview:l];
    return l;
}

- (NSScrollView *)marco:(NSRect)r con:(NSView *)v
{
    NSScrollView *s = [[[NSScrollView alloc] initWithFrame:r] autorelease];
    [s setBorderType:NSBezelBorder];
    [s setHasVerticalScroller:YES];
    [s setDocumentView:v];
    [[ventana contentView] addSubview:s];
    return s;
}

- (NSTableView *)tabla:(NSRect)r columnas:(NSArray *)c
{
    NSTableView *t = [[[NSTableView alloc] initWithFrame:r] autorelease];
    unsigned i;
    for (i = 0; i + 2 < [c count]; i += 3) {
        NSTableColumn *k = [[[NSTableColumn alloc] initWithIdentifier:[c objectAtIndex:i]] autorelease];
        [[k headerCell] setStringValue:[c objectAtIndex:i + 1]];
        [k setWidth:[[c objectAtIndex:i + 2] floatValue]];
        [k setEditable:NO];
        [t addTableColumn:k];
    }
    [t setDataSource:self];
    [t setDelegate:self];
    [t setUsesAlternatingRowBackgroundColors:YES];
    [self marco:r con:t];
    return t;
}

- (void)applicationDidFinishLaunching:(NSNotification *)n
{
    NSSize e;
    DASessionRef s = DASessionCreate(NULL);
    discos = [[NSMutableArray alloc] init];
    ficheros = [[NSMutableArray alloc] init];
    ventana = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 620, 560)
        styleMask:NSTitledWindowMask | NSClosableWindowMask | NSMiniaturizableWindowMask backing:NSBackingStoreBuffered defer:NO];
    [ventana setTitle:@"FlyFUSE-ppc"];
    [ventana setReleasedWhenClosed:NO];
    [self rotulo:@"Discos exFAT, NTFS y de Linux" en:NSMakeRect(17, 527, 300, 20) pequeno:NO];
    tDiscos = [self tabla:NSMakeRect(20, 407, 580, 115) columnas:[NSArray arrayWithObjects:@"nombre", @"Nombre", @"190",
        @"formato", @"Formato", @"65", @"tamano", @"Tamaño", @"75", @"estado", @"Estado", @"225", nil]];
    verificar = [self boton:@"Verificar" en:NSMakeRect(14, 370, 110, 32) accion:@selector(verifica:) tipo:0];
    reparar = [self boton:@"Reparar…" en:NSMakeRect(124, 370, 110, 32) accion:@selector(repara:) tipo:0];
    [self boton:@"Formatear en Utilidad de Discos" en:NSMakeRect(356, 370, 250, 32) accion:@selector(formatea:) tipo:0];
    rueda = [[[NSProgressIndicator alloc] initWithFrame:NSMakeRect(242, 379, 16, 16)] autorelease];
    [rueda setStyle:NSProgressIndicatorSpinningStyle];
    [rueda setControlSize:NSSmallControlSize];
    [rueda setDisplayedWhenStopped:NO];
    [[ventana contentView] addSubview:rueda];
    texto = [[[NSTextView alloc] initWithFrame:NSMakeRect(0, 0, 563, 78)] autorelease];
    [texto setEditable:NO];
    [texto setFont:[NSFont systemFontOfSize:11]];
    [texto setString:@"Elige un disco para verificarlo o repararlo."];
    [self marco:NSMakeRect(20, 284, 580, 80) con:texto];
    e = [ventana frame].size;
    [self rotulo:@"Escritura" en:NSMakeRect(17, 251, 300, 20) pequeno:NO];
    escribir = [self boton:@"Permitir escribir en el disco elegido" en:NSMakeRect(18, 228, 330, 20) accion:@selector(escritura:) tipo:1];
    [self boton:@"Ajustes de FlyFUSE-ppc…" en:NSMakeRect(416, 220, 190, 32) accion:@selector(panel:) tipo:0];
    porque = [self rotulo:@"" en:NSMakeRect(17, 206, 586, 17) pequeno:YES];
    [self rotulo:@"Ficheros que se quedaron a medio copiar" en:NSMakeRect(17, 175, 400, 20) pequeno:NO];
    tFicheros = [self tabla:NSMakeRect(20, 55, 580, 115) columnas:[NSArray arrayWithObjects:@"fichero", @"Fichero", @"215",
        @"disco", @"Disco", @"120", @"donde", @"Carpeta", @"220", nil]];
    mostrar = [self boton:@"Mostrar en el Finder" en:NSMakeRect(14, 16, 180, 32) accion:@selector(muestra:) tipo:0];
    [self rotulo:@"Cópialos otra vez encima: salen de la lista solos." en:NSMakeRect(200, 22, 400, 17) pequeno:YES];
    DARegisterDiskAppearedCallback(s, NULL, cambio, self);
    DARegisterDiskDisappearedCallback(s, NULL, cambio, self);
    DARegisterDiskDescriptionChangedCallback(s, NULL, NULL, cambio2, self);
    DASessionScheduleWithRunLoop(s, CFRunLoopGetMain(), kCFRunLoopCommonModes);
    [self refrescar];
    [ventana center];
    [ventana makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];
}

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)a { return tarea == nil; }
- (void)applicationDidBecomeActive:(NSNotification *)n { if (ventana) [self refrescar]; }

- (NSApplicationTerminateReply)applicationShouldTerminate:(NSApplication *)a
{
    if (!tarea) return NSTerminateNow;
    NSBeginAlertSheet(@"Espera a que termine", nil, nil, nil, ventana, nil, NULL, NULL, NULL,
        @"FlyFUSE-ppc está trabajando con un disco. Cortarlo ahora podría dejarlo a medias.");
    return NSTerminateCancel;
}

/* DiskArbitration avisa muchas veces seguidas: se junta todo en una sola lectura */
- (void)pideRefrescar
{
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(refrescar) object:nil];
    [self performSelector:@selector(refrescar) withObject:nil afterDelay:0.4];
}

- (NSDictionary *)elegido
{
    int f = [tDiscos selectedRow];
    return f >= 0 && f < (int)[discos count] ? [discos objectAtIndex:f] : nil;
}

- (void)botones
{
    BOOL hay = [self elegido] != nil && !tarea && !deLinux([self elegido]);
    [verificar setEnabled:hay];
    [reparar setEnabled:hay];
    [mostrar setEnabled:[tFicheros selectedRow] >= 0];
    [self escrituraDe:[self elegido]];
}

- (void)refrescar
{
    NSString *antes = [[[self elegido] objectForKey:@"bsd"] retain], *f;
    NSEnumerator *e = [[[NSFileManager defaultManager] directoryContentsAtPath:@"/dev"] objectEnumerator];
    DASessionRef s = DASessionCreate(NULL);
    unsigned i;
    [discos removeAllObjects];
    while ((f = [e nextObject])) {
        DADiskRef d;
        NSDictionary *k;
        NSString *tipo, *nombre, *ruta, *estado;
        struct statfs sf;
        if (![f hasPrefix:@"disk"] || !(d = DADiskCreateFromBSDName(NULL, s, [f UTF8String]))) continue;
        k = [(NSDictionary *)DADiskCopyDescription(d) autorelease];
        CFRelease(d);
        tipo = [k objectForKey:(id)kDADiskDescriptionVolumeKindKey];
        if (![tipo isEqual:@"exfat"] && ![tipo isEqual:@"ntfs-3g"] && ![tipo isEqual:@"ext4"]) continue;
        nombre = [k objectForKey:(id)kDADiskDescriptionVolumeNameKey];
        ruta = [[k objectForKey:(id)kDADiskDescriptionVolumePathKey] path];
        if (!ruta) estado = @"Sin montar";
        else if (statfs([ruta fileSystemRepresentation], &sf) == 0 && (sf.f_flags & MNT_RDONLY)) estado = @"Solo lectura";
        else estado = @"Lectura y escritura";
        [discos addObject:[NSDictionary dictionaryWithObjectsAndKeys:f, @"bsd", nombre ? nombre : f, @"nombre",
            [tipo isEqual:@"exfat"] ? @"exFAT" : [tipo isEqual:@"ext4"] ? @"Linux" : @"NTFS", @"formato",
            tamano([[k objectForKey:(id)kDADiskDescriptionMediaSizeKey] unsignedLongLongValue]), @"tamano",
            estado, @"estado", ruta ? ruta : @"", @"ruta", nil]];
    }
    CFRelease(s);
    [tDiscos reloadData];
    [tDiscos deselectAll:nil];
    for (i = 0; i < [discos count]; i++)
        if ([[[discos objectAtIndex:i] objectForKey:@"bsd"] isEqual:antes])
            [tDiscos selectRowIndexes:[NSIndexSet indexSetWithIndex:i] byExtendingSelection:NO];
    if (!antes) [tDiscos scrollRowToVisible:0];
    [antes release];
    [self leeFicheros];
    [self botones];
}

/* El fichero que quita la escritura a un disco: su nombre es el formato y la serie, que mount_exfat y mount_ntfs-3g dejan en
 * /var/run/flyfuse al montarlo. Con el disco sin montar, esa serie podría ser la de otro anterior: no se usa. */
- (NSString *)marcaDe:(NSDictionary *)d
{
    NSString *s;
    if (![[d objectForKey:@"ruta"] length]) return nil;
    s = [NSString stringWithContentsOfFile:[@"/var/run/flyfuse/" stringByAppendingString:[d objectForKey:@"bsd"]]
        encoding:NSUTF8StringEncoding error:NULL];
    s = [s stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if ([s length] < 8 || [s rangeOfString:@"/"].length) return nil;
    return [CARPETA @"/solo-lectura/" stringByAppendingString:s];
}

/* La casilla de escritura, para el disco elegido */
- (void)escrituraDe:(NSDictionary *)d
{
    NSString *m = deLinux(d) ? nil : [self marcaDe:d];
    NSString *t = deLinux(d) ? @"Los discos de Linux se montan siempre solo para leer." : @"Elige un disco montado.";
    NSString *a = [[NSString stringWithContentsOfFile:CARPETA @"/ajustes.txt" encoding:NSUTF8StringEncoding error:NULL] lowercaseString];
    BOOL general = d && [[a componentsSeparatedByString:@"\n"] containsObject:
        [[d objectForKey:@"formato"] isEqual:@"exFAT"] ? @"exfat escritura si" : @"ntfs escritura si"];
    BOOL marcado = m && [[NSFileManager defaultManager] fileExistsAtPath:m];
    if (m && !general) t = [NSString stringWithFormat:@"La escritura en todos los discos %@ está quitada en los ajustes de FlyFUSE-ppc.",
        [d objectForKey:@"formato"]];
    else if (marcado) t = @"Has quitado la escritura solo en este disco. Se recuerda para la próxima vez que lo conectes.";
    else if (m && [[d objectForKey:@"estado"] isEqual:@"Solo lectura"]) t = @"FlyFUSE-ppc lo ha montado solo para leer porque no está limpio.";
    else if (m) t = @"Para cambiarlo, el disco se desmonta y se vuelve a montar.";
    [escribir setState:m && general && !marcado ? NSOnState : NSOffState];
    [escribir setEnabled:m && general && !tarea];
    [porque setStringValue:t];
}

/* La lista la escribe sistema/cortados.c: montaje y ruta, separados por ceros. Aquí se enseñan los que siguen en rojo */
- (void)leeFicheros
{
    NSData *d = [NSData dataWithContentsOfFile:[NSString stringWithFormat:CARPETA @"/a-medias-%d.txt", getuid()]];
    const char *p = [d bytes], *fin = p + [d length];
    NSMutableSet *vistos = [NSMutableSet set];
    [ficheros removeAllObjects];
    while (p && p < fin) {
        const char *m = p, *r = memchr(m, 0, fin - m);
        NSString *montaje, *ruta, *todo;
        if (!r || !(p = memchr(r + 1, 0, fin - r - 1))) break;
        p++;
        montaje = [NSString stringWithUTF8String:m];
        ruta = [NSString stringWithUTF8String:r + 1];
        if (!montaje || !ruta) continue;
        todo = [montaje stringByAppendingString:ruta];
        if ([vistos containsObject:todo] || !rojo(todo)) continue;
        [vistos addObject:todo];
        [ficheros addObject:[NSDictionary dictionaryWithObjectsAndKeys:[ruta lastPathComponent], @"fichero",
            [montaje lastPathComponent], @"disco", [ruta stringByDeletingLastPathComponent], @"donde", todo, @"ruta", nil]];
    }
    [tFicheros reloadData];
}

- (int)numberOfRowsInTableView:(NSTableView *)t { return [t == tDiscos ? discos : ficheros count]; }
- (id)tableView:(NSTableView *)t objectValueForTableColumn:(NSTableColumn *)c row:(int)f
{
    return [[(t == tDiscos ? discos : ficheros) objectAtIndex:f] objectForKey:[c identifier]];
}
- (void)tableViewSelectionDidChange:(NSNotification *)n { [self botones]; }

- (void)lanza:(NSString *)verbo rotulo:(NSString *)r
{
    NSDictionary *d = [self elegido];
    NSPipe *p = [NSPipe pipe];
    if (!d || tarea) return;
    enMarcha = [[d objectForKey:@"bsd"] retain];
    reparando = [verbo isEqual:@"repairVolume"];
    estabaMontado = [[d objectForKey:@"ruta"] length] > 0;
    [texto setString:[NSString stringWithFormat:@"%@ «%@»…\n", r, [d objectForKey:@"nombre"]]];
    tarea = [[NSTask alloc] init];
    [tarea setLaunchPath:@"/usr/sbin/diskutil"];
    [tarea setArguments:[NSArray arrayWithObjects:verbo, enMarcha, nil]];
    [tarea setStandardOutput:p];
    [tarea setStandardError:p];
    [tarea setStandardInput:[NSFileHandle fileHandleWithNullDevice]];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(acaba:)
        name:NSFileHandleReadToEndOfFileCompletionNotification object:[p fileHandleForReading]];
    [[p fileHandleForReading] readToEndOfFileInBackgroundAndNotify];
    [tarea launch];
    [rueda startAnimation:nil];
    [self botones];
}

- (void)acaba:(NSNotification *)n
{
    NSData *b = [[n userInfo] objectForKey:NSFileHandleNotificationDataItem];
    NSString *s = [[[NSString alloc] initWithData:b encoding:NSUTF8StringEncoding] autorelease], *l, *fin;
    NSMutableString *t = [NSMutableString string];
    NSEnumerator *e = [[s componentsSeparatedByString:@"\n"] objectEnumerator];
    struct statfs *m;
    BOOL mal = NO, montado = NO;
    int i, k;
    [[NSNotificationCenter defaultCenter] removeObserver:self name:[n name] object:[n object]];
    [tarea waitUntilExit];
    [tarea release];
    tarea = nil;
    /* diskutil puede salir con 0 aunque falle: manda lo que dice */
    while ((l = [e nextObject])) {
        if ([l rangeOfString:@"Error detected"].length) mal = YES;
        else if ([l length] && ![l hasPrefix:@"Started "] && ![l hasPrefix:@"Finished "]) [t appendFormat:@"%@\n", l];
    }
    if (!s || ![s rangeOfString:@"Finished"].length) mal = YES;
    fin = mal ? @"Hay errores sin arreglar. Copia lo que puedas a otro disco y revísalo en Windows o en un Mac actual."
              : @"Terminado, sin errores pendientes.";
    [texto setString:[NSString stringWithFormat:@"%@\n\n%@", fin, t]];
    [texto scrollRangeToVisible:NSMakeRange(0, 0)];
    /* diskutil lo desmonta para revisarlo, y si encuentra errores no lo vuelve a montar. Reparado, se monta siempre */
    k = getmntinfo(&m, MNT_NOWAIT);
    for (i = 0; i < k; i++)
        if ([[NSString stringWithUTF8String:m[i].f_mntfromname] isEqual:[@"/dev/" stringByAppendingString:enMarcha]]) montado = YES;
    if ((estabaMontado || (reparando && !mal)) && !montado)
        [NSTask launchedTaskWithLaunchPath:@"/usr/sbin/diskutil" arguments:[NSArray arrayWithObjects:@"mount", enMarcha, nil]];
    [enMarcha release];
    enMarcha = nil;
    [rueda stopAnimation:nil];
    [self refrescar];
}

- (void)verifica:(id)x { [self lanza:@"verifyVolume" rotulo:@"Verificando"]; }

- (void)repara:(id)x
{
    NSDictionary *d = [self elegido];
    if (!d) return;
    NSBeginAlertSheet([NSString stringWithFormat:@"¿Reparar «%@»?", [d objectForKey:@"nombre"]], @"Cancelar", nil, @"Reparar", ventana,
        self, NULL, @selector(repara:codigo:info:), NULL, @"%@", [[d objectForKey:@"formato"] isEqual:@"NTFS"] ?
        @"Se arregla lo justo para poder montarlo; la revisión completa la hace Windows. No lo hagas si el disco viene de un Windows "
        @"hibernado: arranca antes ese Windows y apágalo del todo. Si te importa lo que contiene, haz copia primero." :
        @"Se corrigen los errores que encuentre. Si te importa lo que contiene, haz copia primero.");
}
- (void)repara:(NSWindow *)h codigo:(int)c info:(void *)i
{
    if (c == NSAlertOtherReturn) [self lanza:@"repairVolume" rotulo:@"Reparando"];
}

- (void)formatea:(id)x
{
    [[NSWorkspace sharedWorkspace] launchApplication:@"/Applications/Utilities/Disk Utility.app"];
}

- (void)muestra:(id)x
{
    int f = [tFicheros selectedRow];
    if (f >= 0) [[NSWorkspace sharedWorkspace] selectFile:[[ficheros objectAtIndex:f] objectForKey:@"ruta"] inFileViewerRootedAtPath:@""];
}

- (void)panel:(id)x { [[NSWorkspace sharedWorkspace] openFile:@"/Library/PreferencePanes/FlyFUSE-ppc.prefPane"]; }

/* Quita o devuelve la escritura en un solo disco y lo vuelve a montar. La carpeta es de los administradores: sin contraseña */
- (void)escritura:(id)x
{
    NSFileManager *f = [NSFileManager defaultManager];
    NSDictionary *d = [self elegido];
    NSString *m = [self marcaDe:d];
    BOOL quiere = [x state] == NSOnState, hecho;
    NSPipe *p = [NSPipe pipe];
    if (!m || tarea) { [self botones]; return; }
    hecho = quiere ? ![f fileExistsAtPath:m] || [f removeFileAtPath:m handler:nil] : [f createFileAtPath:m contents:[NSData data] attributes:nil];
    if (!hecho) {
        [self botones];
        NSBeginAlertSheet(@"No se ha podido cambiar", nil, nil, nil, ventana, nil, NULL, NULL, NULL,
            @"Solo puede hacerlo un usuario administrador de este Mac.");
        return;
    }
    tarea = [[NSTask alloc] init];
    [tarea setLaunchPath:[[NSBundle mainBundle] pathForResource:@"aplicar" ofType:@"sh"]];
    [tarea setArguments:[NSArray arrayWithObjects:@"disco", [d objectForKey:@"bsd"], nil]];
    [tarea setStandardOutput:p];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(remontado:)
        name:NSFileHandleReadToEndOfFileCompletionNotification object:[p fileHandleForReading]];
    [[p fileHandleForReading] readToEndOfFileInBackgroundAndNotify];
    [tarea launch];
    [rueda startAnimation:nil];
    [self botones];
}

- (void)remontado:(NSNotification *)n
{
    BOOL enUso = [[[n userInfo] objectForKey:NSFileHandleNotificationDataItem] length] > 0;
    [[NSNotificationCenter defaultCenter] removeObserver:self name:[n name] object:[n object]];
    [tarea waitUntilExit];
    [tarea release];
    tarea = nil;
    [rueda stopAnimation:nil];
    [self refrescar];
    if (enUso) NSBeginAlertSheet(@"El disco está en uso", nil, nil, nil, ventana, nil, NULL, NULL, NULL,
        @"El cambio está guardado, pero no se ha podido desmontar. Cierra lo que lo esté usando, expúlsalo y vuelve a conectarlo.");
}
@end

int main(void)
{
    NSAutoreleasePool *p = [[NSAutoreleasePool alloc] init];
    NSMenu *barra = [[NSMenu alloc] init], *m = [[NSMenu alloc] initWithTitle:@"FlyFUSE-ppc"], *ed = [[NSMenu alloc] initWithTitle:@"Edición"];
    NSMenuItem *i = [barra addItemWithTitle:@"FlyFUSE-ppc" action:NULL keyEquivalent:@""];
    [NSApplication sharedApplication];
    [m addItemWithTitle:@"Acerca de FlyFUSE-ppc" action:@selector(orderFrontStandardAboutPanel:) keyEquivalent:@""];
    [m addItem:[NSMenuItem separatorItem]];
    [m addItemWithTitle:@"Ocultar FlyFUSE-ppc" action:@selector(hide:) keyEquivalent:@"h"];
    [m addItemWithTitle:@"Salir de FlyFUSE-ppc" action:@selector(terminate:) keyEquivalent:@"q"];
    [barra setSubmenu:m forItem:i];
    i = [barra addItemWithTitle:@"Edición" action:NULL keyEquivalent:@""];
    [ed addItemWithTitle:@"Copiar" action:@selector(copy:) keyEquivalent:@"c"];
    [ed addItemWithTitle:@"Seleccionar todo" action:@selector(selectAll:) keyEquivalent:@"a"];
    [barra setSubmenu:ed forItem:i];
    [NSApp setMainMenu:barra];
    [NSApp performSelector:@selector(setAppleMenu:) withObject:m];
    [NSApp setDelegate:[[App alloc] init]];
    [NSApp run];
    [p release];
    return 0;
}
