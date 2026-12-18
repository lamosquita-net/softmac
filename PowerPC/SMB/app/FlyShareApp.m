/*
 * FlyShare PPC: navegar, subir y bajar ficheros de servidores y NAS actuales (SMB 2.0.2 a 3.1.1) desde Mac OS X 10.5
 * PowerPC, con libsmb2. Sin nib: todo se construye en código. No instala nada en el sistema.
 *
 * Hilos: la interfaz va en el hilo principal; cada operación de red va en un hilo aparte, y cada servidor protege sus
 * contextos de libsmb2 con @synchronized (libsmb2 no es seguro entre hilos, pero sí usado de uno en uno).
 * «Eliminar» no borra: mueve a la carpeta «Papelera de FlyShare» de la raíz de la compartida.
 */
#import <Cocoa/Cocoa.h>
#import <Security/Security.h>
#include <stdint.h>
#include <fcntl.h>
#include <netdb.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include "smb2.h"
#include "libsmb2.h"
#include "libsmb2-raw.h"
#include "libsmb2-share-enum.h"

#define PAPELERA     @"Papelera de FlyShare"
#define PREF_RECIENTES @"ServidoresRecientes"
#define TROZO_MAX    (1024 * 1024)

/* ---------- Utilidades ---------- */

static NSString *texto_dialecto(uint16_t d)
{
    switch (d) {
    case 0x0202: return @"SMB 2.0.2"; case 0x0210: return @"SMB 2.1";
    case 0x0300: return @"SMB 3.0"; case 0x0302: return @"SMB 3.0.2"; case 0x0311: return @"SMB 3.1.1";
    }
    return @"SMB 2";
}

static BOOL ipv4_de(const char *n, char *buf, size_t tam)
{
    struct addrinfo h, *r = NULL;
    memset(&h, 0, sizeof h); h.ai_socktype = SOCK_STREAM; h.ai_family = AF_INET;
    if (getaddrinfo(n, "445", &h, &r) != 0) return NO;
    snprintf(buf, tam, "%s", inet_ntoa(((struct sockaddr_in *)r->ai_addr)->sin_addr));
    freeaddrinfo(r);
    return YES;
}

/* Nombre → IPv4: DNS; si no, Bonjour (nombre.local); si no, NetBIOS con nmblookup (el Samba de Leopard).
 * Siempre IPv4: con la IPv6 de enlace local de Bonjour, el servidor cortaba la conexión. */
static NSString *direccion(NSString *nombre)
{
    char buf[256], orden[300], linea[300];
    const char *n = [nombre UTF8String];
    unsigned a, b, c, d;
    FILE *f;
    if (ipv4_de(n, buf, sizeof buf)) return [NSString stringWithUTF8String:buf];
    if (!strchr(n, '.')) {
        snprintf(orden, sizeof orden, "%s.local", n);
        if (ipv4_de(orden, buf, sizeof buf)) return [NSString stringWithUTF8String:buf];
    }
    if (strlen(n) > 63 || strspn(n, "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_") != strlen(n))
        return nil;
    snprintf(orden, sizeof orden, "/usr/bin/nmblookup '%s' 2>/dev/null", n);
    if ((f = popen(orden, "r")) == NULL) return nil;
    buf[0] = 0;
    while (fgets(linea, sizeof linea, f))
        if (!buf[0] && strstr(linea, "<00>") && sscanf(linea, "%u.%u.%u.%u", &a, &b, &c, &d) == 4)
            snprintf(buf, sizeof buf, "%u.%u.%u.%u", a, b, c, d);
    pclose(f);
    return buf[0] ? [NSString stringWithUTF8String:buf] : nil;
}

static NSString *tamano_legible(unsigned long long t)
{
    if (t < 1024) return [NSString stringWithFormat:@"%llu bytes", t];
    if (t < 1024 * 1024) return [NSString stringWithFormat:@"%.1f KB", t / 1024.0];
    if (t < 1024ULL * 1024 * 1024) return [NSString stringWithFormat:@"%.1f MB", t / (1024.0 * 1024)];
    return [NSString stringWithFormat:@"%.2f GB", t / (1024.0 * 1024 * 1024)];
}

static NSString *unir(NSString *carpeta, NSString *nombre)
{
    return [carpeta length] ? [NSString stringWithFormat:@"%@/%@", carpeta, nombre] : nombre;
}

/* El Llavero: contraseña de Internet con protocolo SMB, por servidor y usuario */
static NSString *clave_del_llavero(NSString *servidor, NSString *usuario)
{
    UInt32 largo = 0; void *datos = NULL; NSString *s = nil;
    const char *sv = [servidor UTF8String], *us = [usuario UTF8String];
    if (SecKeychainFindInternetPassword(NULL, strlen(sv), sv, 0, NULL, strlen(us), us, 0, NULL, 0,
            kSecProtocolTypeSMB, kSecAuthenticationTypeDefault, &largo, &datos, NULL) == noErr) {
        s = [[[NSString alloc] initWithBytes:datos length:largo encoding:NSUTF8StringEncoding] autorelease];
        SecKeychainItemFreeContent(NULL, datos);
    }
    return s;
}

static void guardar_en_llavero(NSString *servidor, NSString *usuario, NSString *clave)
{
    const char *sv = [servidor UTF8String], *us = [usuario UTF8String], *cl = [clave UTF8String];
    SecKeychainItemRef item = NULL;
    if (SecKeychainFindInternetPassword(NULL, strlen(sv), sv, 0, NULL, strlen(us), us, 0, NULL, 0,
            kSecProtocolTypeSMB, kSecAuthenticationTypeDefault, NULL, NULL, &item) == noErr) {
        SecKeychainItemModifyAttributesAndData(item, NULL, strlen(cl), cl);
        CFRelease(item);
    } else {
        SecKeychainAddInternetPassword(NULL, strlen(sv), sv, 0, NULL, strlen(us), us, 0, NULL, 0,
            kSecProtocolTypeSMB, kSecAuthenticationTypeDefault, strlen(cl), cl, NULL);
    }
}

static NSButton *boton(NSRect r, NSString *t, id destino, SEL accion)
{
    NSButton *b = [[[NSButton alloc] initWithFrame:r] autorelease];
    [b setTitle:t]; [b setBezelStyle:NSRoundedBezelStyle]; [b setTarget:destino]; [b setAction:accion];
    return b;
}

static NSTextField *etiqueta(NSRect r, NSString *t)
{
    NSTextField *e = [[[NSTextField alloc] initWithFrame:r] autorelease];
    [e setStringValue:t]; [e setBezeled:NO]; [e setDrawsBackground:NO]; [e setEditable:NO]; [e setSelectable:NO];
    return e;
}

/* ---------- Servidor: los contextos de libsmb2, uno por compartida ---------- */

@interface Servidor : NSObject {
@public
    NSString *nombre, *ip, *usuario, *clave;
    NSMutableDictionary *contextos;     /* compartida → NSValue(struct smb2_context *) */
    uint16_t dialecto;
}
- (id)initConNombre:(NSString *)n ip:(NSString *)i usuario:(NSString *)u clave:(NSString *)c;
- (struct smb2_context *)contexto:(NSString *)compartida error:(NSString **)error;
- (void)olvidar:(NSString *)compartida;
@end

@implementation Servidor
- (id)initConNombre:(NSString *)n ip:(NSString *)i usuario:(NSString *)u clave:(NSString *)c
{
    if ((self = [super init])) {
        nombre = [n copy]; ip = [i copy]; usuario = [u copy]; clave = [c copy];
        contextos = [[NSMutableDictionary alloc] init];
    }
    return self;
}

/* Se llama dentro de @synchronized(self) */
- (struct smb2_context *)contexto:(NSString *)compartida error:(NSString **)error
{
    NSValue *v = [contextos objectForKey:compartida];
    struct smb2_context *s;
    if (v) return [v pointerValue];
    if ((s = smb2_init_context()) == NULL) { *error = @"Sin memoria"; return NULL; }
    smb2_set_security_mode(s, SMB2_NEGOTIATE_SIGNING_ENABLED);
    smb2_set_timeout(s, 30);
    smb2_set_user(s, [usuario UTF8String]);
    smb2_set_password(s, [clave UTF8String]);
    if (smb2_connect_share(s, [ip UTF8String], [compartida UTF8String], [usuario UTF8String]) < 0) {
        *error = [NSString stringWithUTF8String:smb2_get_error(s)];
        smb2_destroy_context(s);
        return NULL;
    }
    dialecto = smb2_get_dialect(s);
    [contextos setObject:[NSValue valueWithPointer:s] forKey:compartida];
    return s;
}

/* Tras un error de conexión: la próxima operación vuelve a conectar */
- (void)olvidar:(NSString *)compartida
{
    NSValue *v = [contextos objectForKey:compartida];
    if (!v) return;
    smb2_destroy_context([v pointerValue]);
    [contextos removeObjectForKey:compartida];
}

- (void)dealloc
{
    for (NSString *k in [contextos allKeys]) [self olvidar:k];
    [contextos release]; [nombre release]; [ip release]; [usuario release]; [clave release];
    [super dealloc];
}
@end

@interface NSDictionary (FlyShare)
- (NSComparisonResult)compararEntrada:(NSDictionary *)o;
@end

/* ---------- Ventana de un servidor ---------- */

@interface Navegador : NSObject {
    Servidor *servidor;
    NSWindow *ventana;
    NSTableView *tabla;
    NSPopUpButton *ruta;
    NSTextField *estado;
    NSButton *bAtras;
    NSMutableArray *entradas;          /* NSDictionary: nombre, carpeta, tamano, fecha */
    NSString *compartida, *carpeta;    /* compartida nil = lista de compartidas */
    /* Progreso */
    NSPanel *hoja;
    NSTextField *hojaTexto;
    NSProgressIndicator *barra;
    volatile BOOL cancelar;
    BOOL ocupado;
    unsigned long long hechos, total;
    NSString *actual;
}
- (id)initConServidor:(Servidor *)s;
- (void)mostrar;
- (void)irA:(NSString *)c carpeta:(NSString *)p;
- (void)bajarSeleccion:(id)sender;
- (void)bajar:(NSArray *)nombres a:(NSString *)destino;
- (void)subir:(NSArray *)locales;
- (void)lanzar:(SEL)hilo con:(id)arg texto:(NSString *)texto total:(unsigned long long)t;
@end

@interface FlyShare : NSObject {
    NSWindow *conectar;
    NSComboBox *cServidor;
    NSTextField *cUsuario;
    NSSecureTextField *cClave;
    NSButton *cLlavero, *cBoton;
    NSProgressIndicator *cGira;
    NSMutableArray *navegadores;
}
- (void)cerrado:(Navegador *)n;
- (void)rellenarDe:(NSDictionary *)r;
@end

static FlyShare *app;

@implementation Navegador

- (id)initConServidor:(Servidor *)s
{
    NSScrollView *sv;
    NSTableColumn *c;
    NSView *v;
    NSRect r = NSMakeRect(0, 0, 640, 440);
    if (!(self = [super init])) return nil;
    servidor = [s retain];
    entradas = [[NSMutableArray alloc] init];
    ventana = [[NSWindow alloc] initWithContentRect:r
        styleMask:NSTitledWindowMask | NSClosableWindowMask | NSMiniaturizableWindowMask | NSResizableWindowMask
        backing:NSBackingStoreBuffered defer:NO];
    [ventana setTitle:[NSString stringWithFormat:@"%@ — FlyShare PPC", s->nombre]];
    [ventana setReleasedWhenClosed:NO];
    [ventana setDelegate:self];
    [ventana setMinSize:NSMakeSize(520, 300)];
    [ventana setFrameAutosaveName:@"Navegador"];
    v = [ventana contentView];

    bAtras = boton(NSMakeRect(12, 400, 40, 28), @"◀", self, @selector(subirNivel:));
    [bAtras setAutoresizingMask:NSViewMinYMargin];
    [v addSubview:bAtras];
    ruta = [[[NSPopUpButton alloc] initWithFrame:NSMakeRect(56, 402, 200, 26) pullsDown:NO] autorelease];
    [ruta setTarget:self]; [ruta setAction:@selector(irARuta:)];
    [ruta setAutoresizingMask:NSViewMinYMargin];
    [v addSubview:ruta];
    {
        NSButton *b;
        b = boton(NSMakeRect(264, 400, 100, 28), @"Montar", self, @selector(montar:));
        [b setToolTip:@"Montar la compartida como disco del Finder (MacFUSE)"];
        [b setAutoresizingMask:NSViewMinYMargin | NSViewMinXMargin]; [v addSubview:b];
        b = boton(NSMakeRect(364, 400, 90, 28), @"Subir…", self, @selector(subirFicheros:));
        [b setAutoresizingMask:NSViewMinYMargin | NSViewMinXMargin]; [v addSubview:b];
        b = boton(NSMakeRect(454, 400, 90, 28), @"Bajar…", self, @selector(bajarSeleccion:));
        [b setAutoresizingMask:NSViewMinYMargin | NSViewMinXMargin]; [v addSubview:b];
        b = boton(NSMakeRect(544, 400, 90, 28), @"Actualizar", self, @selector(actualizar:));
        [b setAutoresizingMask:NSViewMinYMargin | NSViewMinXMargin]; [v addSubview:b];
    }

    sv = [[[NSScrollView alloc] initWithFrame:NSMakeRect(12, 34, 616, 360)] autorelease];
    [sv setHasVerticalScroller:YES]; [sv setBorderType:NSBezelBorder];
    [sv setAutoresizingMask:NSViewWidthSizable | NSViewHeightSizable];
    tabla = [[[NSTableView alloc] initWithFrame:[[sv contentView] bounds]] autorelease];
    c = [[[NSTableColumn alloc] initWithIdentifier:@"icono"] autorelease];
    [c setDataCell:[[[NSImageCell alloc] init] autorelease]]; [c setWidth:20]; [c setEditable:NO];
    [[c headerCell] setStringValue:@""];
    [tabla addTableColumn:c];
    c = [[[NSTableColumn alloc] initWithIdentifier:@"nombre"] autorelease];
    [[c headerCell] setStringValue:@"Nombre"]; [c setWidth:340]; [c setEditable:YES];
    [tabla addTableColumn:c];
    c = [[[NSTableColumn alloc] initWithIdentifier:@"tamano"] autorelease];
    [[c headerCell] setStringValue:@"Tamaño"]; [c setWidth:90]; [c setEditable:NO];
    [[c dataCell] setAlignment:NSRightTextAlignment];
    [tabla addTableColumn:c];
    c = [[[NSTableColumn alloc] initWithIdentifier:@"fecha"] autorelease];
    [[c headerCell] setStringValue:@"Modificado"]; [c setWidth:140]; [c setEditable:NO];
    [tabla addTableColumn:c];
    [tabla setDataSource:self]; [tabla setDelegate:self];
    [tabla setAllowsMultipleSelection:YES];
    [tabla setUsesAlternatingRowBackgroundColors:YES];
    [tabla setTarget:self]; [tabla setDoubleAction:@selector(abrir:)];
    [tabla registerForDraggedTypes:[NSArray arrayWithObject:NSFilenamesPboardType]];
    [tabla setDraggingSourceOperationMask:NSDragOperationCopy forLocal:NO];
    [sv setDocumentView:tabla];
    [v addSubview:sv];

    estado = etiqueta(NSMakeRect(12, 8, 616, 18), @"");
    [estado setFont:[NSFont systemFontOfSize:11]];
    [estado setAutoresizingMask:NSViewWidthSizable];
    [v addSubview:estado];
    return self;
}

- (void)mostrar
{
    [ventana center];
    [ventana makeKeyAndOrderFront:nil];
    [self irA:nil carpeta:@""];
}

- (void)dealloc
{
    [servidor release]; [ventana release]; [entradas release];
    [compartida release]; [carpeta release]; [hoja release]; [actual release];
    [super dealloc];
}

- (void)windowWillClose:(NSNotification *)n { cancelar = YES; [app cerrado:self]; }

/* ----- Errores y estado ----- */

- (void)avisar:(NSString *)texto
{
    NSBeginAlertSheet(@"No se ha podido", @"Aceptar", nil, nil, ventana, nil, NULL, NULL, NULL, @"%@", texto);
}

- (void)ponerEstado:(NSString *)t { [estado setStringValue:t]; }

/* ----- Ruta y navegación ----- */

- (void)pintarRuta
{
    NSArray *partes = [carpeta length] ? [carpeta componentsSeparatedByString:@"/"] : [NSArray array];
    NSUInteger i;
    [ruta removeAllItems];
    [ruta addItemWithTitle:servidor->nombre];
    if (compartida) {
        [ruta addItemWithTitle:compartida];
        for (i = 0; i < [partes count]; i++) [ruta addItemWithTitle:[partes objectAtIndex:i]];
    }
    [ruta selectItemAtIndex:[ruta numberOfItems] - 1];
    [bAtras setEnabled:compartida != nil];
}

- (void)irA:(NSString *)c carpeta:(NSString *)p
{
    if (ocupado) return;
    [compartida release]; compartida = [c copy];
    [carpeta release]; carpeta = [p copy];
    [self pintarRuta];
    [entradas removeAllObjects];
    [tabla reloadData];
    [self ponerEstado:@"Leyendo…"];
    ocupado = YES;
    [NSThread detachNewThreadSelector:@selector(hiloListar:) toTarget:self
        withObject:[NSArray arrayWithObjects:c ? c : @"", p, nil]];
}

- (void)irARuta:(id)sender
{
    NSInteger i = [ruta indexOfSelectedItem], k;
    NSString *p = @"";
    if (i == 0) { [self irA:nil carpeta:@""]; return; }
    for (k = 2; k <= i; k++) p = unir(p, [[ruta itemAtIndex:k] title]);
    [self irA:compartida carpeta:p];
}

- (void)subirNivel:(id)sender
{
    NSRange r;
    if (!compartida) return;
    if (![carpeta length]) { [self irA:nil carpeta:@""]; return; }
    r = [carpeta rangeOfString:@"/" options:NSBackwardsSearch];
    [self irA:compartida carpeta:r.location == NSNotFound ? @"" : [carpeta substringToIndex:r.location]];
}

- (void)actualizar:(id)sender { [self irA:compartida carpeta:carpeta]; }

- (void)abrir:(id)sender
{
    NSInteger f = [tabla clickedRow];
    NSDictionary *e;
    if (f < 0 || f >= (NSInteger)[entradas count]) return;
    e = [entradas objectAtIndex:f];
    if (!compartida) [self irA:[e objectForKey:@"nombre"] carpeta:@""];
    else if ([[e objectForKey:@"carpeta"] boolValue]) [self irA:compartida carpeta:unir(carpeta, [e objectForKey:@"nombre"])];
    else [self bajarSeleccion:nil];
}

/* ----- Hilo: listar ----- */

- (void)hiloListar:(NSArray *)arg
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    NSString *c = [arg objectAtIndex:0], *p = [arg objectAtIndex:1], *error = nil;
    NSMutableArray *lista = [NSMutableArray array];
    @synchronized(servidor) {
        if (![c length]) {
            /* Las compartidas: por IPC$, con un contexto que no se guarda */
            struct smb2_context *s = [servidor contexto:@"IPC$" error:&error];
            if (s) {
                struct smb2_share_enum_reply *r = smb2_share_enum_sync(s, SMB2_SHARE_INFO_1);
                uint32_t i;
                if (!r) error = [NSString stringWithUTF8String:smb2_get_error(s)];
                else {
                    for (i = 0; i < r->entries_read; i++) {
                        if ((r->share_info.info_1[i].type & 3) != SMB2_SHARE_TYPE_DISKTREE) continue;
                        if (r->share_info.info_1[i].type & SMB2_SHARE_TYPE_HIDDEN) continue;
                        [lista addObject:[NSDictionary dictionaryWithObjectsAndKeys:
                            [NSString stringWithUTF8String:r->share_info.info_1[i].netname], @"nombre",
                            [NSNumber numberWithBool:YES], @"carpeta",
                            [NSString stringWithUTF8String:r->share_info.info_1[i].remark ? r->share_info.info_1[i].remark : ""], @"nota",
                            nil]];
                    }
                    smb2_free_data(s, r);
                }
                [servidor olvidar:@"IPC$"];
            }
        } else {
            struct smb2_context *s = [servidor contexto:c error:&error];
            struct smb2dir *d = s ? smb2_opendir(s, [p UTF8String]) : NULL;
            struct smb2dirent *e;
            if (s && !d) { error = [NSString stringWithUTF8String:smb2_get_error(s)]; [servidor olvidar:c]; }
            if (d) {
                while ((e = smb2_readdir(s, d)) != NULL) {
                    NSString *n = [NSString stringWithUTF8String:e->name];
                    if (!n || [n isEqualToString:@"."] || [n isEqualToString:@".."]) continue;
                    if ([n hasPrefix:@"._"] || [n isEqualToString:@".DS_Store"]) continue;
                    [lista addObject:[NSDictionary dictionaryWithObjectsAndKeys:
                        n, @"nombre",
                        [NSNumber numberWithBool:e->st.smb2_type == SMB2_TYPE_DIRECTORY], @"carpeta",
                        [NSNumber numberWithUnsignedLongLong:e->st.smb2_size], @"tamano",
                        [NSDate dateWithTimeIntervalSince1970:(NSTimeInterval)e->st.smb2_mtime], @"fecha",
                        nil]];
                }
                smb2_closedir(s, d);
            }
        }
    }
    [lista sortUsingSelector:@selector(compararEntrada:)];
    [self performSelectorOnMainThread:@selector(listado:)
        withObject:[NSArray arrayWithObjects:lista, error ? error : @"", nil] waitUntilDone:NO];
    [pool release];
}

- (void)listado:(NSArray *)r
{
    NSString *error = [r objectAtIndex:1];
    ocupado = NO;
    [entradas setArray:[r objectAtIndex:0]];
    [tabla reloadData];
    [tabla deselectAll:nil];
    if ([error length]) { [self ponerEstado:@""]; [self avisar:error]; return; }
    [self ponerEstado:[NSString stringWithFormat:@"%lu %@ · %@ · %@", (unsigned long)[entradas count],
        compartida ? @"elementos" : @"compartidas", texto_dialecto(servidor->dialecto), servidor->ip]];
}

/* ----- Tabla ----- */

- (NSInteger)numberOfRowsInTableView:(NSTableView *)t { return [entradas count]; }

- (id)tableView:(NSTableView *)t objectValueForTableColumn:(NSTableColumn *)col row:(NSInteger)f
{
    NSDictionary *e = [entradas objectAtIndex:f];
    NSString *id_ = [col identifier];
    BOOL dir = [[e objectForKey:@"carpeta"] boolValue];
    if ([id_ isEqualToString:@"icono"]) {
        NSImage *i = dir ? [[NSWorkspace sharedWorkspace] iconForFileType:NSFileTypeForHFSTypeCode(kGenericFolderIcon)]
                         : [[NSWorkspace sharedWorkspace] iconForFileType:[[e objectForKey:@"nombre"] pathExtension]];
        [i setSize:NSMakeSize(16, 16)];
        return i;
    }
    if ([id_ isEqualToString:@"nombre"]) return [e objectForKey:@"nombre"];
    if ([id_ isEqualToString:@"tamano"]) return dir ? (compartida ? @"—" : [e objectForKey:@"nota"]) : tamano_legible([[e objectForKey:@"tamano"] unsignedLongLongValue]);
    if ([id_ isEqualToString:@"fecha"]) {
        NSDate *d = [e objectForKey:@"fecha"];
        return d ? [d descriptionWithCalendarFormat:@"%d-%m-%Y %H:%M" timeZone:nil locale:nil] : @"";
    }
    return nil;
}

/* Renombrar: editando el nombre en la tabla */
- (BOOL)tableView:(NSTableView *)t shouldEditTableColumn:(NSTableColumn *)col row:(NSInteger)f
{
    return compartida != nil && !ocupado && [[col identifier] isEqualToString:@"nombre"];
}

- (void)tableView:(NSTableView *)t setObjectValue:(id)v forTableColumn:(NSTableColumn *)col row:(NSInteger)f
{
    NSString *viejo = [[entradas objectAtIndex:f] objectForKey:@"nombre"], *nuevo = v;
    if (![nuevo length] || [nuevo isEqualToString:viejo]) return;
    if ([nuevo rangeOfString:@"/"].location != NSNotFound || [nuevo rangeOfString:@"\\"].location != NSNotFound) {
        [self avisar:@"El nombre no puede llevar «/» ni «\\»."]; return;
    }
    [self lanzar:@selector(hiloRenombrar:) con:[NSArray arrayWithObjects:unir(carpeta, viejo), unir(carpeta, nuevo), nil]
          texto:@"Renombrando…" total:0];
}

/* ----- Arrastrar ----- */

/* Desde la tabla al Finder: promesa de ficheros; se bajan cuando el Finder dice dónde */
- (BOOL)tableView:(NSTableView *)t writeRowsWithIndexes:(NSIndexSet *)filas toPasteboard:(NSPasteboard *)pb
{
    NSMutableArray *tipos = [NSMutableArray array];
    NSUInteger i;
    if (!compartida || ocupado) return NO;
    for (i = [filas firstIndex]; i != NSNotFound; i = [filas indexGreaterThanIndex:i]) {
        NSDictionary *e = [entradas objectAtIndex:i];
        NSString *x = [[e objectForKey:@"nombre"] pathExtension];
        [tipos addObject:[[e objectForKey:@"carpeta"] boolValue] ? NSFileTypeForHFSTypeCode(kGenericFolderIcon) : ([x length] ? x : @"")];
    }
    [pb declareTypes:[NSArray arrayWithObject:NSFilesPromisePboardType] owner:self];
    [pb setPropertyList:tipos forType:NSFilesPromisePboardType];
    return YES;
}

- (NSArray *)tableView:(NSTableView *)t namesOfPromisedFilesDroppedAtDestination:(NSURL *)destino
    forDraggedRowsWithIndexes:(NSIndexSet *)filas
{
    NSMutableArray *nombres = [NSMutableArray array];
    NSUInteger i;
    for (i = [filas firstIndex]; i != NSNotFound; i = [filas indexGreaterThanIndex:i])
        [nombres addObject:[[entradas objectAtIndex:i] objectForKey:@"nombre"]];
    [self bajar:nombres a:[destino path]];
    return nombres;
}

/* Del Finder a la tabla: subir */
- (NSDragOperation)tableView:(NSTableView *)t validateDrop:(id <NSDraggingInfo>)info proposedRow:(NSInteger)f
    proposedDropOperation:(NSTableViewDropOperation)op
{
    if (!compartida || ocupado || [info draggingSource] == tabla) return NSDragOperationNone;
    [t setDropRow:-1 dropOperation:NSTableViewDropOn];
    return NSDragOperationCopy;
}

- (BOOL)tableView:(NSTableView *)t acceptDrop:(id <NSDraggingInfo>)info row:(NSInteger)f
    dropOperation:(NSTableViewDropOperation)op
{
    NSArray *fs = [[info draggingPasteboard] propertyListForType:NSFilenamesPboardType];
    if (![fs count]) return NO;
    [self subir:fs];
    return YES;
}

/* ----- Hoja de progreso ----- */

- (void)lanzar:(SEL)hilo con:(id)arg texto:(NSString *)texto total:(unsigned long long)t
{
    if (!hoja) {
        NSView *v;
        hoja = [[NSPanel alloc] initWithContentRect:NSMakeRect(0, 0, 420, 110) styleMask:NSTitledWindowMask
            backing:NSBackingStoreBuffered defer:NO];
        v = [hoja contentView];
        hojaTexto = etiqueta(NSMakeRect(20, 72, 380, 20), @"");
        [v addSubview:hojaTexto];
        barra = [[[NSProgressIndicator alloc] initWithFrame:NSMakeRect(20, 48, 380, 20)] autorelease];
        [barra setMinValue:0]; [barra setMaxValue:1];
        [v addSubview:barra];
        [v addSubview:boton(NSMakeRect(300, 10, 104, 32), @"Cancelar", self, @selector(cancelarTarea:))];
    }
    cancelar = NO; ocupado = YES; hechos = 0; total = t;
    [hojaTexto setStringValue:texto];
    [barra setIndeterminate:t == 0];
    [barra setDoubleValue:0];
    if (t == 0) [barra startAnimation:nil];
    [NSApp beginSheet:hoja modalForWindow:ventana modalDelegate:nil didEndSelector:NULL contextInfo:NULL];
    [NSThread detachNewThreadSelector:hilo toTarget:self withObject:arg];
}

- (void)cancelarTarea:(id)sender { cancelar = YES; [hojaTexto setStringValue:@"Cancelando…"]; }

- (void)pintarProgreso
{
    if (total) {
        [barra setDoubleValue:(double)hechos / total];
        [hojaTexto setStringValue:[NSString stringWithFormat:@"%@ — %@ de %@", actual ? actual : @"",
            tamano_legible(hechos), tamano_legible(total)]];
    }
}

- (void)avance:(unsigned long long)n de:(NSString *)nombre
{
    static NSTimeInterval ultimo;
    NSTimeInterval ahora = [NSDate timeIntervalSinceReferenceDate];
    hechos += n;
    if (nombre && ![nombre isEqualToString:actual]) { [actual release]; actual = [nombre copy]; ultimo = 0; }
    if (ahora - ultimo > 0.2) { ultimo = ahora; [self performSelectorOnMainThread:@selector(pintarProgreso) withObject:nil waitUntilDone:NO]; }
}

- (void)terminada:(NSString *)error
{
    [barra stopAnimation:nil];
    [NSApp endSheet:hoja];
    [hoja orderOut:nil];
    ocupado = NO;
    if ([error length]) [self avisar:error];
    [self actualizar:nil];
}

- (void)acabar:(NSString *)error
{
    [self performSelectorOnMainThread:@selector(terminada:) withObject:error ? error : @"" waitUntilDone:NO];
}

/* ----- Bajar ----- */

- (void)bajarSeleccion:(id)sender
{
    NSIndexSet *filas = [tabla selectedRowIndexes];
    NSMutableArray *nombres = [NSMutableArray array];
    NSOpenPanel *p;
    NSUInteger i;
    if (!compartida || ocupado || ![filas count]) return;
    for (i = [filas firstIndex]; i != NSNotFound; i = [filas indexGreaterThanIndex:i])
        [nombres addObject:[[entradas objectAtIndex:i] objectForKey:@"nombre"]];
    p = [NSOpenPanel openPanel];
    [p setCanChooseFiles:NO]; [p setCanChooseDirectories:YES]; [p setCanCreateDirectories:YES];
    [p setPrompt:@"Bajar aquí"];
    [p setTitle:@"¿Dónde se guardan?"];
    if ([p runModalForDirectory:[NSHomeDirectory() stringByAppendingPathComponent:@"Desktop"] file:nil types:nil] != NSOKButton) return;
    [self bajar:nombres a:[p filename]];
}

- (void)bajar:(NSArray *)nombres a:(NSString *)destino
{
    [self lanzar:@selector(hiloBajar:) con:[NSArray arrayWithObjects:nombres, destino, compartida, carpeta, nil]
          texto:@"Calculando…" total:0];
}

/* Suma de tamaños (para la barra); dentro de @synchronized */
- (unsigned long long)medir:(struct smb2_context *)s ruta:(NSString *)r carpeta:(BOOL)dir
{
    struct smb2_stat_64 st;
    struct smb2dir *d;
    struct smb2dirent *e;
    unsigned long long t = 0;
    if (!dir) return smb2_stat(s, [r UTF8String], &st) == 0 ? st.smb2_size : 0;
    if ((d = smb2_opendir(s, [r UTF8String])) == NULL) return 0;
    while ((e = smb2_readdir(s, d)) != NULL && !cancelar) {
        if (!strcmp(e->name, ".") || !strcmp(e->name, "..")) continue;
        t += e->st.smb2_type == SMB2_TYPE_DIRECTORY
            ? [self medir:s ruta:unir(r, [NSString stringWithUTF8String:e->name]) carpeta:YES] : e->st.smb2_size;
    }
    smb2_closedir(s, d);
    return t;
}

/* Un fichero o una carpeta entera, del servidor al Mac. Devuelve el error o nil. */
- (NSString *)bajar:(struct smb2_context *)s ruta:(NSString *)r a:(NSString *)local
{
    struct smb2_stat_64 st;
    NSFileManager *fm = [NSFileManager defaultManager];
    if (cancelar) return @"Cancelado.";
    if (smb2_stat(s, [r UTF8String], &st) < 0) return [NSString stringWithUTF8String:smb2_get_error(s)];
    if (st.smb2_type == SMB2_TYPE_DIRECTORY) {
        struct smb2dir *d;
        struct smb2dirent *e;
        NSMutableArray *hijos = [NSMutableArray array];
        NSString *err = nil;
        if (![fm fileExistsAtPath:local] && ![fm createDirectoryAtPath:local attributes:nil])
            return [NSString stringWithFormat:@"No puedo crear la carpeta %@", local];
        if ((d = smb2_opendir(s, [r UTF8String])) == NULL) return [NSString stringWithUTF8String:smb2_get_error(s)];
        while ((e = smb2_readdir(s, d)) != NULL)
            if (strcmp(e->name, ".") && strcmp(e->name, "..")) [hijos addObject:[NSString stringWithUTF8String:e->name]];
        smb2_closedir(s, d);
        for (NSString *h in hijos)
            if ((err = [self bajar:s ruta:unir(r, h) a:[local stringByAppendingPathComponent:h]])) return err;
        return nil;
    } else {
        struct smb2fh *fh = smb2_open(s, [r UTF8String], O_RDONLY);
        uint32_t trozo = smb2_get_max_read_size(s);
        NSString *temporal = [local stringByAppendingString:@".flyshare-parcial"];
        uint8_t *buf;
        int fd, n = 0;
        NSString *err = nil;
        if (!fh) return [NSString stringWithUTF8String:smb2_get_error(s)];
        if (trozo == 0 || trozo > TROZO_MAX) trozo = TROZO_MAX;
        if ((fd = open([temporal fileSystemRepresentation], O_WRONLY | O_CREAT | O_TRUNC, 0644)) < 0) {
            smb2_close(s, fh);
            return [NSString stringWithFormat:@"No puedo escribir %@", temporal];
        }
        buf = malloc(trozo);
        while (!cancelar && (n = smb2_read(s, fh, buf, trozo)) > 0) {
            if (write(fd, buf, n) != n) { err = [NSString stringWithFormat:@"No puedo escribir %@ (¿disco lleno?)", local]; break; }
            [self avance:n de:[r lastPathComponent]];
        }
        if (!err && n < 0) err = [NSString stringWithUTF8String:smb2_get_error(s)];
        if (!err && cancelar) err = @"Cancelado.";
        free(buf);
        close(fd);
        smb2_close(s, fh);
        if (err) return err;       /* el .flyshare-parcial se queda: no se borra nada */
        if ([fm fileExistsAtPath:local]) return [NSString stringWithFormat:@"Ya existe %@: no lo sustituyo.", local];
        if (rename([temporal fileSystemRepresentation], [local fileSystemRepresentation]) != 0)
            return [NSString stringWithFormat:@"No puedo dejar %@", local];
        return nil;
    }
}

- (void)hiloBajar:(NSArray *)arg
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    NSArray *nombres = [arg objectAtIndex:0];
    NSString *destino = [arg objectAtIndex:1], *c = [arg objectAtIndex:2], *p = [arg objectAtIndex:3], *error = nil;
    @synchronized(servidor) {
        struct smb2_context *s = [servidor contexto:c error:&error];
        if (s) {
            unsigned long long t = 0;
            for (NSString *n in nombres) {
                struct smb2_stat_64 st;
                NSString *r = unir(p, n);
                if (smb2_stat(s, [r UTF8String], &st) == 0)
                    t += [self medir:s ruta:r carpeta:st.smb2_type == SMB2_TYPE_DIRECTORY];
            }
            total = t;
            [self performSelectorOnMainThread:@selector(barraDeterminada) withObject:nil waitUntilDone:YES];
            for (NSString *n in nombres) {
                NSString *local = [destino stringByAppendingPathComponent:n];
                if ([[NSFileManager defaultManager] fileExistsAtPath:local]) {
                    error = [NSString stringWithFormat:@"Ya existe «%@» en la carpeta de destino: no lo sustituyo.", n];
                    break;
                }
                if ((error = [self bajar:s ruta:unir(p, n) a:local])) break;
            }
            if (error && ![error isEqualToString:@"Cancelado."] && smb2_get_fd(s) < 0) [servidor olvidar:c];
        }
    }
    [self acabar:error];
    [pool release];
}

- (void)barraDeterminada
{
    [barra stopAnimation:nil];
    [barra setIndeterminate:total == 0];
    [self pintarProgreso];
}

/* ----- Subir ----- */

- (void)subirFicheros:(id)sender
{
    NSOpenPanel *p;
    if (!compartida || ocupado) return;
    p = [NSOpenPanel openPanel];
    [p setCanChooseFiles:YES]; [p setCanChooseDirectories:YES]; [p setAllowsMultipleSelection:YES];
    [p setPrompt:@"Subir"];
    [p setTitle:[NSString stringWithFormat:@"Subir a %@", unir(compartida, carpeta)]];
    if ([p runModalForDirectory:nil file:nil types:nil] != NSOKButton) return;
    [self subir:[p filenames]];
}

- (void)subir:(NSArray *)locales
{
    unsigned long long t = 0;
    NSFileManager *fm = [NSFileManager defaultManager];
    for (NSString *f in locales) {
        BOOL dir = NO;
        [fm fileExistsAtPath:f isDirectory:&dir];
        if (dir) {
            NSDirectoryEnumerator *en = [fm enumeratorAtPath:f];
            NSString *h;
            while ((h = [en nextObject])) t += [[[en fileAttributes] objectForKey:NSFileSize] unsignedLongLongValue];
        } else t += [[[fm fileAttributesAtPath:f traverseLink:YES] objectForKey:NSFileSize] unsignedLongLongValue];
    }
    [self lanzar:@selector(hiloSubir:) con:[NSArray arrayWithObjects:locales, compartida, carpeta, nil]
          texto:@"Subiendo…" total:t];
}

- (NSString *)subir:(struct smb2_context *)s local:(NSString *)local a:(NSString *)r
{
    BOOL dir = NO;
    NSFileManager *fm = [NSFileManager defaultManager];
    struct smb2_stat_64 st;
    NSString *n = [local lastPathComponent];
    if (cancelar) return @"Cancelado.";
    if ([n isEqualToString:@".DS_Store"] || [n hasPrefix:@"._"]) return nil;
    [fm fileExistsAtPath:local isDirectory:&dir];
    if (dir) {
        if (smb2_stat(s, [r UTF8String], &st) < 0 && smb2_mkdir(s, [r UTF8String]) < 0)
            return [NSString stringWithUTF8String:smb2_get_error(s)];
        for (NSString *h in [fm directoryContentsAtPath:local]) {
            NSString *err = [self subir:s local:[local stringByAppendingPathComponent:h] a:unir(r, h)];
            if (err) return err;
        }
        return nil;
    } else {
        struct smb2fh *fh;
        uint32_t trozo = smb2_get_max_write_size(s);
        uint8_t *buf;
        int fd, n_ = 0;
        NSString *err = nil;
        if (smb2_stat(s, [r UTF8String], &st) == 0)
            return [NSString stringWithFormat:@"Ya existe «%@» en el servidor: no lo sustituyo.", r];
        if ((fd = open([local fileSystemRepresentation], O_RDONLY)) < 0) return [NSString stringWithFormat:@"No puedo leer %@", local];
        if ((fh = smb2_open(s, [r UTF8String], O_WRONLY | O_CREAT | O_EXCL)) == NULL) {
            close(fd);
            return [NSString stringWithUTF8String:smb2_get_error(s)];
        }
        if (trozo == 0 || trozo > TROZO_MAX) trozo = TROZO_MAX;
        buf = malloc(trozo);
        while (!cancelar && (n_ = read(fd, buf, trozo)) > 0) {
            int hecho = 0;
            while (hecho < n_) {
                int w = smb2_write(s, fh, buf + hecho, n_ - hecho);
                if (w <= 0) { err = [NSString stringWithUTF8String:smb2_get_error(s)]; break; }
                hecho += w;
            }
            if (err) break;
            [self avance:n_ de:n];
        }
        if (!err && n_ < 0) err = [NSString stringWithFormat:@"No puedo leer %@", local];
        if (!err && cancelar) err = @"Cancelado: el fichero del servidor ha quedado a medias.";
        free(buf);
        close(fd);
        smb2_close(s, fh);
        return err;
    }
}

- (void)hiloSubir:(NSArray *)arg
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    NSArray *locales = [arg objectAtIndex:0];
    NSString *c = [arg objectAtIndex:1], *p = [arg objectAtIndex:2], *error = nil;
    @synchronized(servidor) {
        struct smb2_context *s = [servidor contexto:c error:&error];
        if (s) {
            for (NSString *f in locales)
                if ((error = [self subir:s local:f a:unir(p, [f lastPathComponent])])) break;
            if (error && smb2_get_fd(s) < 0) [servidor olvidar:c];
        }
    }
    [self acabar:error];
    [pool release];
}

/* ----- Carpeta nueva, renombrar, eliminar ----- */

- (void)nuevaCarpeta:(id)sender
{
    NSString *n = @"carpeta nueva";
    int i = 2;
    if (!compartida || ocupado) return;
    for (NSDictionary *e in [[entradas copy] autorelease])
        if ([[e objectForKey:@"nombre"] isEqualToString:n]) { n = [NSString stringWithFormat:@"carpeta nueva %d", i++]; }
    [self lanzar:@selector(hiloCarpeta:) con:unir(carpeta, n) texto:@"Creando la carpeta…" total:0];
}

- (void)hiloCarpeta:(NSString *)r
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    NSString *error = nil;
    @synchronized(servidor) {
        struct smb2_context *s = [servidor contexto:compartida error:&error];
        if (s && smb2_mkdir(s, [r UTF8String]) < 0) error = [NSString stringWithUTF8String:smb2_get_error(s)];
    }
    [self acabar:error];
    [pool release];
}

- (void)hiloRenombrar:(NSArray *)arg
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    NSString *error = nil;
    @synchronized(servidor) {
        struct smb2_context *s = [servidor contexto:compartida error:&error];
        if (s && smb2_rename(s, [[arg objectAtIndex:0] UTF8String], [[arg objectAtIndex:1] UTF8String]) < 0)
            error = [NSString stringWithUTF8String:smb2_get_error(s)];
    }
    [self acabar:error];
    [pool release];
}

- (void)eliminar:(id)sender
{
    NSIndexSet *filas = [tabla selectedRowIndexes];
    NSMutableArray *nombres = [NSMutableArray array];
    NSUInteger i;
    if (!compartida || ocupado || ![filas count]) return;
    if ([compartida length] && [carpeta isEqualToString:PAPELERA]) {
        [self avisar:@"Lo que está en la Papelera de FlyShare se vacía desde el propio servidor, no desde aquí."];
        return;
    }
    for (i = [filas firstIndex]; i != NSNotFound; i = [filas indexGreaterThanIndex:i])
        [nombres addObject:[[entradas objectAtIndex:i] objectForKey:@"nombre"]];
    if (NSRunAlertPanel([NSString stringWithFormat:@"¿Mover %lu %@ a la Papelera de FlyShare?", (unsigned long)[nombres count],
                         [nombres count] == 1 ? @"elemento" : @"elementos"],
                        @"Se mueven a la carpeta «%@» de la raíz de la compartida «%@». No se borra nada: "
                        @"para recuperarlos, se sacan de ahí.", @"Mover", @"Cancelar", nil, PAPELERA, compartida) != NSAlertDefaultReturn)
        return;
    [self lanzar:@selector(hiloEliminar:) con:[NSArray arrayWithObjects:nombres, carpeta, nil] texto:@"Moviendo a la papelera…" total:0];
}

- (void)hiloEliminar:(NSArray *)arg
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    NSString *error = nil, *p = [arg objectAtIndex:1];
    NSString *sello = [[NSDate date] descriptionWithCalendarFormat:@"%Y-%m-%d %H%M%S" timeZone:nil locale:nil];
    @synchronized(servidor) {
        struct smb2_context *s = [servidor contexto:compartida error:&error];
        struct smb2_stat_64 st;
        if (s && smb2_stat(s, [PAPELERA UTF8String], &st) < 0 && smb2_mkdir(s, [PAPELERA UTF8String]) < 0)
            error = [NSString stringWithUTF8String:smb2_get_error(s)];
        if (s && !error)
            for (NSString *n in [arg objectAtIndex:0]) {
                NSString *destino = unir(PAPELERA, n);
                if (smb2_stat(s, [destino UTF8String], &st) == 0)
                    destino = unir(PAPELERA, [NSString stringWithFormat:@"%@ (%@)", n, sello]);
                if (smb2_rename(s, [unir(p, n) UTF8String], [destino UTF8String]) < 0) {
                    error = [NSString stringWithUTF8String:smb2_get_error(s)];
                    break;
                }
            }
    }
    [self acabar:error];
    [pool release];
}

/* ----- Montar en el Finder (fase 2, MacFUSE) ----- */

- (void)montar:(id)sender
{
    NSString *c = compartida, *ayudante;
    if (!c) {
        NSInteger f = [tabla selectedRow];
        if (f < 0) { [self avisar:@"Elige la compartida que quieres montar en el Finder."]; return; }
        c = [[entradas objectAtIndex:f] objectForKey:@"nombre"];
    }
    if (![[NSFileManager defaultManager] fileExistsAtPath:@"/Library/Filesystems/fusefs.fs"]) {
        [self avisar:@"Para montar en el Finder hace falta MacFUSE 2.0.3 (el último para Leopard PowerPC). "
                     @"Instálalo y vuelve a probar; mientras, la ventana de FlyShare funciona sin él."];
        return;
    }
    ayudante = [[NSBundle mainBundle] pathForAuxiliaryExecutable:@"flyshare-montar"];
    if (!ayudante) { [self avisar:@"Falta flyshare-montar dentro de la app."]; return; }
    [self lanzar:@selector(hiloMontar:) con:[NSArray arrayWithObjects:c, ayudante, nil]
          texto:[NSString stringWithFormat:@"Montando «%@» en el Finder…", c] total:0];
}

- (void)hiloMontar:(NSArray *)arg
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    NSString *c = [arg objectAtIndex:0], *error = nil, *punto, *icono;
    NSTask *t = [[[NSTask alloc] init] autorelease];
    NSPipe *entrada = [NSPipe pipe], *salida = [NSPipe pipe], *errores = [NSPipe pipe];
    NSData *dSalida, *dErrores;
    icono = [[NSBundle mainBundle] pathForResource:@"FlyShare" ofType:@"icns"];
    [t setLaunchPath:[arg objectAtIndex:1]];
    [t setArguments:[NSArray arrayWithObjects:servidor->ip, c, servidor->usuario, servidor->nombre, icono ? icono : nil, nil]];
    [t setStandardInput:entrada]; [t setStandardOutput:salida]; [t setStandardError:errores];
    [t launch];
    /* La contraseña, por la entrada estándar: nunca en los argumentos, que se ven con ps */
    [[entrada fileHandleForWriting] writeData:[[servidor->clave stringByAppendingString:@"\n"] dataUsingEncoding:NSUTF8StringEncoding]];
    [[entrada fileHandleForWriting] closeFile];
    dSalida = [[salida fileHandleForReading] readDataToEndOfFile];
    dErrores = [[errores fileHandleForReading] readDataToEndOfFile];
    [t waitUntilExit];
    punto = [[[[NSString alloc] initWithData:dSalida encoding:NSUTF8StringEncoding] autorelease]
              stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if ([t terminationStatus] != 0 || ![punto length]) {
        error = [[[[NSString alloc] initWithData:dErrores encoding:NSUTF8StringEncoding] autorelease]
                  stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (![error length]) error = @"MacFUSE no ha podido montar la compartida.";
    } else {
        [[NSWorkspace sharedWorkspace] performSelectorOnMainThread:@selector(openFile:) withObject:punto waitUntilDone:NO];
    }
    [self acabar:error];
    [pool release];
}

- (BOOL)validateMenuItem:(NSMenuItem *)m
{
    SEL a = [m action];
    if (a == @selector(montar:)) return !ocupado && (compartida != nil || [tabla numberOfSelectedRows] == 1);
    if (a == @selector(nuevaCarpeta:) || a == @selector(subirFicheros:)) return compartida != nil && !ocupado;
    if (a == @selector(eliminar:) || a == @selector(bajarSeleccion:))
        return compartida != nil && !ocupado && [tabla numberOfSelectedRows] > 0;
    return YES;
}
@end

/* Orden de la lista: carpetas primero, luego por nombre como el Finder */
@implementation NSDictionary (FlyShare)
- (NSComparisonResult)compararEntrada:(NSDictionary *)o
{
    BOOL a = [[self objectForKey:@"carpeta"] boolValue], b = [[o objectForKey:@"carpeta"] boolValue];
    if (a != b) return a ? NSOrderedAscending : NSOrderedDescending;
    return [[self objectForKey:@"nombre"] localizedCaseInsensitiveCompare:[o objectForKey:@"nombre"]];
}
@end

/* ---------- La app: ventana «Conectar» y menús ---------- */

@implementation FlyShare

- (NSMenuItem *)item:(NSMenu *)m titulo:(NSString *)t accion:(SEL)a tecla:(NSString *)k
{
    NSMenuItem *i = [m addItemWithTitle:t action:a keyEquivalent:k];
    return i;
}

- (void)menus
{
    NSMenu *barra = [[[NSMenu alloc] init] autorelease], *m;
    NSMenuItem *i;
    /* FlyShare PPC */
    m = [[[NSMenu alloc] initWithTitle:@"FlyShare PPC"] autorelease];
    [self item:m titulo:@"Acerca de FlyShare PPC" accion:@selector(orderFrontStandardAboutPanel:) tecla:@""];
    [m addItem:[NSMenuItem separatorItem]];
    [self item:m titulo:@"Ocultar FlyShare PPC" accion:@selector(hide:) tecla:@"h"];
    [m addItem:[NSMenuItem separatorItem]];
    [self item:m titulo:@"Salir de FlyShare PPC" accion:@selector(terminate:) tecla:@"q"];
    i = [barra addItemWithTitle:@"" action:NULL keyEquivalent:@""]; [i setSubmenu:m];
    [NSApp performSelector:@selector(setAppleMenu:) withObject:m];
    /* Archivo */
    m = [[[NSMenu alloc] initWithTitle:@"Archivo"] autorelease];
    [self item:m titulo:@"Conectarse a un servidor…" accion:@selector(mostrarConectar:) tecla:@"k"];
    [self item:m titulo:@"Carpeta nueva" accion:@selector(nuevaCarpeta:) tecla:@"N"];
    [self item:m titulo:@"Montar en el Finder" accion:@selector(montar:) tecla:@"M"];
    [m addItem:[NSMenuItem separatorItem]];
    [self item:m titulo:@"Subir…" accion:@selector(subirFicheros:) tecla:@"u"];
    [self item:m titulo:@"Bajar…" accion:@selector(bajarSeleccion:) tecla:@"d"];
    i = [self item:m titulo:@"Mover a la Papelera de FlyShare" accion:@selector(eliminar:) tecla:@"\x08"];
    [i setKeyEquivalentModifierMask:NSCommandKeyMask];
    [m addItem:[NSMenuItem separatorItem]];
    [self item:m titulo:@"Cerrar ventana" accion:@selector(performClose:) tecla:@"w"];
    i = [barra addItemWithTitle:@"Archivo" action:NULL keyEquivalent:@""]; [i setSubmenu:m];
    /* Edición */
    m = [[[NSMenu alloc] initWithTitle:@"Edición"] autorelease];
    [self item:m titulo:@"Cortar" accion:@selector(cut:) tecla:@"x"];
    [self item:m titulo:@"Copiar" accion:@selector(copy:) tecla:@"c"];
    [self item:m titulo:@"Pegar" accion:@selector(paste:) tecla:@"v"];
    [self item:m titulo:@"Seleccionar todo" accion:@selector(selectAll:) tecla:@"a"];
    i = [barra addItemWithTitle:@"Edición" action:NULL keyEquivalent:@""]; [i setSubmenu:m];
    /* Ventana */
    m = [[[NSMenu alloc] initWithTitle:@"Ventana"] autorelease];
    [self item:m titulo:@"Minimizar" accion:@selector(performMiniaturize:) tecla:@"m"];
    i = [barra addItemWithTitle:@"Ventana" action:NULL keyEquivalent:@""]; [i setSubmenu:m];
    [NSApp setWindowsMenu:m];
    [NSApp setMainMenu:barra];
}

- (void)crearConectar
{
    NSView *v;
    NSArray *recientes = [[NSUserDefaults standardUserDefaults] arrayForKey:PREF_RECIENTES];
    conectar = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 420, 214)
        styleMask:NSTitledWindowMask | NSClosableWindowMask | NSMiniaturizableWindowMask backing:NSBackingStoreBuffered defer:NO];
    [conectar setTitle:@"Conectarse a un servidor"];
    [conectar setReleasedWhenClosed:NO];
    v = [conectar contentView];
    [v addSubview:etiqueta(NSMakeRect(20, 172, 380, 20), @"Servidor o NAS con SMB 2 o 3 (nombre o dirección):")];
    cServidor = [[[NSComboBox alloc] initWithFrame:NSMakeRect(20, 144, 380, 26)] autorelease];
    for (NSDictionary *r in recientes) [cServidor addItemWithObjectValue:[r objectForKey:@"servidor"]];
    [cServidor setTarget:self]; [cServidor setAction:@selector(elegirReciente:)];
    [cServidor setDelegate:self];
    [v addSubview:cServidor];
    [v addSubview:etiqueta(NSMakeRect(20, 116, 80, 20), @"Usuario:")];
    cUsuario = [[[NSTextField alloc] initWithFrame:NSMakeRect(110, 114, 290, 22)] autorelease];
    [cUsuario setStringValue:NSUserName()];
    [v addSubview:cUsuario];
    [v addSubview:etiqueta(NSMakeRect(20, 86, 80, 20), @"Contraseña:")];
    cClave = [[[NSSecureTextField alloc] initWithFrame:NSMakeRect(110, 84, 290, 22)] autorelease];
    [v addSubview:cClave];
    cLlavero = [[[NSButton alloc] initWithFrame:NSMakeRect(108, 58, 290, 20)] autorelease];
    [cLlavero setButtonType:NSSwitchButton]; [cLlavero setTitle:@"Recordar la contraseña en el llavero"];
    [cLlavero setState:NSOnState];
    [v addSubview:cLlavero];
    cGira = [[[NSProgressIndicator alloc] initWithFrame:NSMakeRect(20, 20, 16, 16)] autorelease];
    [cGira setStyle:NSProgressIndicatorSpinningStyle]; [cGira setDisplayedWhenStopped:NO];
    [v addSubview:cGira];
    cBoton = boton(NSMakeRect(296, 12, 110, 32), @"Conectar", self, @selector(conectar:));
    [cBoton setKeyEquivalent:@"\r"];
    [v addSubview:cBoton];
    if ([recientes count]) {
        NSDictionary *r = [recientes objectAtIndex:0];
        [cServidor setStringValue:[r objectForKey:@"servidor"]];
        [self rellenarDe:r];
    }
    [conectar setInitialFirstResponder:cServidor];
    [conectar center];
}

- (void)rellenarDe:(NSDictionary *)r
{
    NSString *u = [r objectForKey:@"usuario"], *c;
    if (u) [cUsuario setStringValue:u];
    c = clave_del_llavero([r objectForKey:@"servidor"], [cUsuario stringValue]);
    [cClave setStringValue:c ? c : @""];
}

- (void)elegirReciente:(id)sender
{
    for (NSDictionary *r in [[NSUserDefaults standardUserDefaults] arrayForKey:PREF_RECIENTES])
        if ([[r objectForKey:@"servidor"] isEqualToString:[cServidor stringValue]]) { [self rellenarDe:r]; return; }
}

- (void)comboBoxSelectionDidChange:(NSNotification *)n
{
    [self performSelector:@selector(elegirReciente:) withObject:nil afterDelay:0];
}

- (void)mostrarConectar:(id)sender { [conectar makeKeyAndOrderFront:nil]; }

- (void)conectar:(id)sender
{
    NSString *s = [[cServidor stringValue] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    if ([s hasPrefix:@"smb://"]) s = [s substringFromIndex:6];
    while ([s hasSuffix:@"/"]) s = [s substringToIndex:[s length] - 1];
    if (![s length] || ![[cUsuario stringValue] length]) { NSBeep(); return; }
    [cBoton setEnabled:NO];
    [cGira startAnimation:nil];
    [NSThread detachNewThreadSelector:@selector(hiloConectar:) toTarget:self
        withObject:[NSArray arrayWithObjects:s, [cUsuario stringValue], [cClave stringValue], nil]];
}

- (void)hiloConectar:(NSArray *)arg
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    NSString *nombre = [arg objectAtIndex:0], *error = nil, *ip = direccion(nombre);
    Servidor *s = nil;
    if (!ip) error = [NSString stringWithFormat:@"No encuentro «%@» en la red (ni por DNS, ni por Bonjour, ni por NetBIOS).", nombre];
    else {
        s = [[[Servidor alloc] initConNombre:nombre ip:ip usuario:[arg objectAtIndex:1] clave:[arg objectAtIndex:2]] autorelease];
        @synchronized(s) {
            if ([s contexto:@"IPC$" error:&error]) [s olvidar:@"IPC$"];
        }
    }
    [self performSelectorOnMainThread:@selector(conectado:)
        withObject:[NSArray arrayWithObjects:error ? error : @"", s ? (id)s : (id)[NSNull null], nil] waitUntilDone:NO];
    [pool release];
}

- (void)conectado:(NSArray *)r
{
    NSString *error = [r objectAtIndex:0];
    Servidor *s;
    Navegador *n;
    NSMutableArray *recientes;
    NSDictionary *este;
    [cGira stopAnimation:nil];
    [cBoton setEnabled:YES];
    if ([error length]) {
        NSBeginAlertSheet(@"No se ha podido conectar", @"Aceptar", nil, nil, conectar, nil, NULL, NULL, NULL, @"%@", error);
        return;
    }
    s = [r objectAtIndex:1];
    if ([cLlavero state] == NSOnState) guardar_en_llavero(s->nombre, s->usuario, s->clave);
    recientes = [NSMutableArray arrayWithArray:[[NSUserDefaults standardUserDefaults] arrayForKey:PREF_RECIENTES]];
    este = [NSDictionary dictionaryWithObjectsAndKeys:s->nombre, @"servidor", s->usuario, @"usuario", nil];
    for (NSDictionary *d in [[recientes copy] autorelease])
        if ([[d objectForKey:@"servidor"] isEqualToString:s->nombre]) [recientes removeObject:d];
    [recientes insertObject:este atIndex:0];
    while ([recientes count] > 10) [recientes removeLastObject];
    [[NSUserDefaults standardUserDefaults] setObject:recientes forKey:PREF_RECIENTES];
    if ([cServidor indexOfItemWithObjectValue:s->nombre] == NSNotFound) [cServidor insertItemWithObjectValue:s->nombre atIndex:0];
    [conectar orderOut:nil];
    n = [[[Navegador alloc] initConServidor:s] autorelease];
    [navegadores addObject:n];
    [n mostrar];
}

- (void)cerrado:(Navegador *)n
{
    [[n retain] autorelease];
    [navegadores removeObject:n];
    if (![navegadores count]) [conectar makeKeyAndOrderFront:nil];
}

- (void)applicationDidFinishLaunching:(NSNotification *)n
{
    navegadores = [[NSMutableArray alloc] init];
    [self menus];
    [self crearConectar];
    [conectar makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];
}

- (BOOL)applicationShouldHandleReopen:(NSApplication *)a hasVisibleWindows:(BOOL)v
{
    if (!v) [conectar makeKeyAndOrderFront:nil];
    return YES;
}
@end

int main(int argc, char **argv)
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    [NSApplication sharedApplication];
    app = [[FlyShare alloc] init];
    [NSApp setDelegate:app];
    [NSApp run];
    [pool release];
    return 0;
}
