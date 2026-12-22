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
#include <unistd.h>
#include <netdb.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <sys/param.h>
#include <sys/ucred.h>
#include <sys/mount.h>
#include "smb2.h"
#include "libsmb2.h"
#include "libsmb2-raw.h"
#include "libsmb2-share-enum.h"

#define PAPELERA     @"Papelera de FlyShare"
#define PREF_RECIENTES @"ServidoresRecientes"   /* 0.1: solo para importar */
#define PREF_GUARDADOS @"Guardados"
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
static NSString *direccion_sin_puerto(NSString *nombre);

/* Los errores de libsmb2 llegan en inglés técnico: los más corrientes, en castellano */
static NSString *traducir(NSString *e)
{
    struct { const char *clave, *texto; } t[] = {
        { "STATUS_LOGON_FAILURE",   "Usuario o contraseña incorrectos." },
        { "STATUS_ACCESS_DENIED",   "El servidor no te deja entrar ahí con este usuario." },
        { "STATUS_ACCOUNT_DISABLED","La cuenta de ese usuario está desactivada en el servidor." },
        { "STATUS_PASSWORD_EXPIRED","La contraseña ha caducado en el servidor." },
        { "STATUS_BAD_NETWORK_NAME","Esa compartida no existe en el servidor." },
        { "STATUS_OBJECT_NAME_NOT_FOUND", "No existe ese fichero o carpeta." },
        { "STATUS_OBJECT_PATH_NOT_FOUND", "No existe esa ruta." },
        { "STATUS_NO_SUCH_FILE",    "No existe ese fichero o carpeta." },
        { "STATUS_DISK_FULL",       "El disco del servidor está lleno." },
        { "STATUS_SHARING_VIOLATION", "Otro programa tiene abierto ese fichero en el servidor." },
        { "failed with 61",         "El servidor no acepta la conexión (¿está apagado o sin compartir archivos?)." },
        { "failed with 60",         "El servidor no responde: tiempo agotado." },
        { "failed with 65",         "No hay camino de red hasta el servidor." },
        { "failed with 64",         "El servidor está apagado o fuera de la red." },
        { "Operation not permitted","Algo ha bloqueado la conexión (¿un cortafuegos como Sentinel?)." },
        { "timed out",              "El servidor no responde: tiempo agotado." },
    };
    unsigned i;
    for (i = 0; i < sizeof t / sizeof t[0]; i++)
        if ([e rangeOfString:[NSString stringWithUTF8String:t[i].clave]].location != NSNotFound)
            return [NSString stringWithFormat:@"%@\n(%@)", [NSString stringWithUTF8String:t[i].texto], e];
    return e;
}

static NSString *error_smb(struct smb2_context *s)
{
    return traducir([NSString stringWithUTF8String:smb2_get_error(s)]);
}

/* «nombre:puerto» (NAS con otro puerto que el 445): se resuelve el nombre y se le vuelve a poner el puerto,
 * que libsmb2 entiende como «ip:puerto» */
static NSString *direccion(NSString *nombre)
{
    NSRange r = [nombre rangeOfString:@":" options:NSBackwardsSearch];
    NSString *puerto, *ip;
    if (r.location == NSNotFound) return direccion_sin_puerto(nombre);
    puerto = [nombre substringFromIndex:r.location + 1];
    if (![puerto length] || [puerto intValue] <= 0 || [puerto intValue] > 65535 ||
        [puerto rangeOfCharacterFromSet:[[NSCharacterSet decimalDigitCharacterSet] invertedSet]].location != NSNotFound)
        return nil;
    ip = direccion_sin_puerto([nombre substringToIndex:r.location]);
    return ip ? [NSString stringWithFormat:@"%@:%@", ip, puerto] : nil;
}

static NSString *direccion_sin_puerto(NSString *nombre)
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

/* ---------- Montar en el Finder con flyshare-montar (FlyFUSE o MacFUSE 2) ---------- */

/* Si servidor/compartida ya está montada por FlyShare, su punto de montaje; si no, nil */
static NSString *punto_montado(NSString *servidor, NSString *compartida)
{
    struct statfs *m;
    int i, n = getmntinfo(&m, MNT_NOWAIT);
    const char *busco = [[NSString stringWithFormat:@"flyshare@%@/%@", servidor, compartida] UTF8String];
    for (i = 0; i < n; i++)
        if (strcasecmp(m[i].f_mntfromname, busco) == 0) return [NSString stringWithUTF8String:m[i].f_mntonname];
    return nil;
}

static NSString *falta_fuse(void)
{
    if ([[NSFileManager defaultManager] fileExistsAtPath:@"/Library/Filesystems/fusefs.fs"]) return nil;
    return @"Para montar en el Finder hace falta FlyFUSE (o MacFUSE 2.0.3). "
           @"Instálalo y vuelve a probar; mientras, la ventana de FlyShare funciona sin él.";
}

/* Monta y devuelve el error (nil si ha ido bien); en *punto, dónde ha quedado. Se llama fuera del hilo principal. */
static NSString *montar_en_finder(NSString *servidor, NSString *ip, NSString *compartida, NSString *usuario,
                                  NSString *clave, NSString **punto)
{
    NSString *ayudante = [[NSBundle mainBundle] pathForAuxiliaryExecutable:@"flyshare-montar"], *error, *icono;
    NSTask *t;
    NSPipe *entrada, *salida, *errores;
    NSData *dSalida, *dErrores;
    if ((*punto = punto_montado(servidor, compartida))) return nil;
    if ((error = falta_fuse())) return error;
    if (!ayudante) return @"Falta flyshare-montar dentro de la app.";
    /* Los discos montados llevan el icono de disco de FlyFUSE, no el de la app */
    icono = [[NSBundle mainBundle] pathForResource:@"FlyFUSE-disco" ofType:@"icns"];
    t = [[[NSTask alloc] init] autorelease];
    entrada = [NSPipe pipe]; salida = [NSPipe pipe]; errores = [NSPipe pipe];
    [t setLaunchPath:ayudante];
    [t setArguments:[NSArray arrayWithObjects:ip, compartida, usuario, servidor, icono, nil]];
    [t setStandardInput:entrada]; [t setStandardOutput:salida]; [t setStandardError:errores];
    [t launch];
    /* La contraseña, por la entrada estándar: nunca en los argumentos, que se ven con ps */
    [[entrada fileHandleForWriting] writeData:[[clave stringByAppendingString:@"\n"] dataUsingEncoding:NSUTF8StringEncoding]];
    [[entrada fileHandleForWriting] closeFile];
    dSalida = [[salida fileHandleForReading] readDataToEndOfFile];
    dErrores = [[errores fileHandleForReading] readDataToEndOfFile];
    [t waitUntilExit];
    *punto = [[[[NSString alloc] initWithData:dSalida encoding:NSUTF8StringEncoding] autorelease]
               stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    error = [[[[NSString alloc] initWithData:dErrores encoding:NSUTF8StringEncoding] autorelease]
              stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if ([t terminationStatus] == 0 && [*punto length]) {
        /* flyshare-montar sale bien antes de que el sistema termine de montar: se comprueba que esté montado */
        int i;
        for (i = 0; i < 50; i++) {
            if (punto_montado(servidor, compartida)) return nil;
            usleep(100000);
        }
    }
    *punto = nil;
    return [error length] ? traducir(error) : @"No se ha podido montar la compartida.";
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
        *error = error_smb(s);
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
- (void)mostrarEn:(NSString *)c;
- (void)irA:(NSString *)c carpeta:(NSString *)p;
- (void)bajarSeleccion:(id)sender;
- (void)bajar:(NSArray *)nombres a:(NSString *)destino;
- (void)subir:(NSArray *)locales;
- (void)lanzar:(SEL)hilo con:(id)arg texto:(NSString *)texto total:(unsigned long long)t;
@end

@interface FlyShare : NSObject {
    /* Ventana principal: servidores y compartidas guardados */
    NSWindow *principal;
    NSTableView *lista;
    NSMutableArray *guardados;         /* NSMutableDictionary: servidor, usuario, compartida (opcional), alAbrir */
    NSButton *bMontar, *bNavegar, *bQuitar;
    NSTextField *pEstado;
    NSProgressIndicator *pGira;
    int trabajando;
    /* Hoja «Conectarse a un servidor» */
    NSPanel *conectar;
    NSTextField *cServidor, *cUsuario, *cAviso;
    NSSecureTextField *cClave;
    NSButton *cLlavero, *cBoton;
    NSProgressIndicator *cGira;
    NSString *pendCompartida, *pendAccion;   /* qué hacer al conectar: «navegar» o «montar», y en qué compartida */
    NSMutableArray *navegadores;
}
- (void)cerrado:(Navegador *)n;
- (void)guardar:(NSDictionary *)d;
- (void)tableViewSelectionDidChange:(NSNotification *)n;
- (void)pedirClaveDe:(NSDictionary *)d accion:(NSString *)accion aviso:(NSString *)aviso;
- (void)montarGuardado:(id)sender;
- (void)navegar:(id)sender;
- (NSString *)conectar:(NSDictionary *)d clave:(NSString *)clave montar:(BOOL)montar servidor:(Servidor **)s;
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

- (void)mostrar { [self mostrarEn:nil]; }

/* c = compartida en la que entrar al abrir (nil: la lista de compartidas) */
- (void)mostrarEn:(NSString *)c
{
    [ventana center];
    [ventana makeKeyAndOrderFront:nil];
    [self irA:c carpeta:@""];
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
                if (!r) error = error_smb(s);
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
            if (s && !d) { error = error_smb(s); [servidor olvidar:c]; }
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
    if (smb2_stat(s, [r UTF8String], &st) < 0) return error_smb(s);
    if (st.smb2_type == SMB2_TYPE_DIRECTORY) {
        struct smb2dir *d;
        struct smb2dirent *e;
        NSMutableArray *hijos = [NSMutableArray array];
        NSString *err = nil;
        if (![fm fileExistsAtPath:local] && ![fm createDirectoryAtPath:local attributes:nil])
            return [NSString stringWithFormat:@"No puedo crear la carpeta %@", local];
        if ((d = smb2_opendir(s, [r UTF8String])) == NULL) return error_smb(s);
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
        if (!fh) return error_smb(s);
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
        if (!err && n < 0) err = error_smb(s);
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
            return error_smb(s);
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
            return error_smb(s);
        }
        if (trozo == 0 || trozo > TROZO_MAX) trozo = TROZO_MAX;
        buf = malloc(trozo);
        while (!cancelar && (n_ = read(fd, buf, trozo)) > 0) {
            int hecho = 0;
            while (hecho < n_) {
                int w = smb2_write(s, fh, buf + hecho, n_ - hecho);
                if (w <= 0) { err = error_smb(s); break; }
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
        if (s && smb2_mkdir(s, [r UTF8String]) < 0) error = error_smb(s);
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
            error = error_smb(s);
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
            error = error_smb(s);
        if (s && !error)
            for (NSString *n in [arg objectAtIndex:0]) {
                NSString *destino = unir(PAPELERA, n);
                if (smb2_stat(s, [destino UTF8String], &st) == 0)
                    destino = unir(PAPELERA, [NSString stringWithFormat:@"%@ (%@)", n, sello]);
                if (smb2_rename(s, [unir(p, n) UTF8String], [destino UTF8String]) < 0) {
                    error = error_smb(s);
                    break;
                }
            }
    }
    [self acabar:error];
    [pool release];
}

/* ----- Montar en el Finder (FlyFUSE) ----- */

- (void)montar:(id)sender
{
    NSString *c = compartida, *error;
    if (!c) {
        NSInteger f = [tabla selectedRow];
        if (f < 0) { [self avisar:@"Elige la compartida que quieres montar en el Finder."]; return; }
        c = [[entradas objectAtIndex:f] objectForKey:@"nombre"];
    }
    if ((error = falta_fuse())) { [self avisar:error]; return; }
    [self lanzar:@selector(hiloMontar:) con:c
          texto:[NSString stringWithFormat:@"Montando «%@» en el Finder…", c] total:0];
}

- (void)hiloMontar:(NSString *)c
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    NSString *punto = nil;
    NSString *error = montar_en_finder(servidor->nombre, servidor->ip, c, servidor->usuario, servidor->clave, &punto);
    if (!error) {
        /* Lo montado queda guardado en la ventana principal, para volver a montarlo con un clic */
        [app performSelectorOnMainThread:@selector(guardar:) withObject:[NSDictionary dictionaryWithObjectsAndKeys:
            servidor->nombre, @"servidor", servidor->usuario, @"usuario", c, @"compartida", nil] waitUntilDone:NO];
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

/* ---------- La app: ventana principal con lo guardado, hoja «Conectarse» y menús ---------- */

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
    [self item:m titulo:@"Conectarse a un servidor…" accion:@selector(nuevo:) tecla:@"k"];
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
    [m addItem:[NSMenuItem separatorItem]];
    [self item:m titulo:@"Servidores guardados" accion:@selector(mostrarPrincipal:) tecla:@"0"];
    i = [barra addItemWithTitle:@"Ventana" action:NULL keyEquivalent:@""]; [i setSubmenu:m];
    [NSApp setWindowsMenu:m];
    [NSApp setMainMenu:barra];
}

/* ----- Lo guardado: NSUserDefaults (sin contraseñas: esas van al llavero) ----- */

- (void)escribir
{
    [[NSUserDefaults standardUserDefaults] setObject:guardados forKey:PREF_GUARDADOS];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)leer
{
    NSArray *a = [[NSUserDefaults standardUserDefaults] arrayForKey:PREF_GUARDADOS];
    guardados = [[NSMutableArray alloc] init];
    if (!a) {
        /* Primera vez con la 0.2: se importan los servidores recientes de la 0.1 */
        NSMutableArray *v = [NSMutableArray array];
        for (NSDictionary *r in [[NSUserDefaults standardUserDefaults] arrayForKey:PREF_RECIENTES])
            if ([r objectForKey:@"servidor"] && [r objectForKey:@"usuario"])
                [v addObject:[NSDictionary dictionaryWithObjectsAndKeys:[r objectForKey:@"servidor"], @"servidor",
                              [r objectForKey:@"usuario"], @"usuario", nil]];
        a = v;
    }
    for (NSDictionary *d in a) [guardados addObject:[[d mutableCopy] autorelease]];
    [self escribir];
}

/* Por servidor; dentro, primero la entrada sin compartida y luego las compartidas por nombre */
static NSInteger orden_guardados(id a, id b, void *nada)
{
    NSString *ca = [a objectForKey:@"compartida"], *cb = [b objectForKey:@"compartida"];
    NSComparisonResult r = [[a objectForKey:@"servidor"] caseInsensitiveCompare:[b objectForKey:@"servidor"]];
    if (r != NSOrderedSame) return r;
    return [(ca ? ca : @"") caseInsensitiveCompare:(cb ? cb : @"")];
}

static BOOL mismo(NSDictionary *a, NSDictionary *b)
{
    NSString *ca = [a objectForKey:@"compartida"], *cb = [b objectForKey:@"compartida"];
    return [[a objectForKey:@"servidor"] caseInsensitiveCompare:[b objectForKey:@"servidor"]] == NSOrderedSame
        && [[a objectForKey:@"usuario"] isEqualToString:[b objectForKey:@"usuario"]]
        && [(ca ? ca : @"") caseInsensitiveCompare:(cb ? cb : @"")] == NSOrderedSame;
}

/* Añade servidor (+ usuario, + compartida si la hay) si no estaba; lo que ya estaba conserva sus ajustes */
- (void)guardar:(NSDictionary *)d
{
    for (NSDictionary *g in guardados) if (mismo(g, d)) return;
    [guardados addObject:[[d mutableCopy] autorelease]];
    [guardados sortUsingFunction:orden_guardados context:NULL];
    [self escribir];
    [lista reloadData];
    [self tableViewSelectionDidChange:nil];
}

/* ----- Ventana principal ----- */

- (void)crearPrincipal
{
    NSView *v;
    NSScrollView *sv;
    NSTableColumn *c;
    NSButtonCell *casilla;
    principal = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 560, 320)
        styleMask:NSTitledWindowMask | NSClosableWindowMask | NSMiniaturizableWindowMask | NSResizableWindowMask
        backing:NSBackingStoreBuffered defer:NO];
    [principal setTitle:@"FlyShare PPC"];
    [principal setReleasedWhenClosed:NO];
    [principal setMinSize:NSMakeSize(480, 240)];
    [principal setFrameAutosaveName:@"Principal"];
    v = [principal contentView];
    {
        NSTextField *e = etiqueta(NSMakeRect(16, 288, 528, 20),
            @"Servidores y discos guardados. Lo que montas en el Finder se guarda aquí solo.");
        [e setAutoresizingMask:NSViewMinYMargin | NSViewWidthSizable];
        [v addSubview:e];
    }
    sv = [[[NSScrollView alloc] initWithFrame:NSMakeRect(16, 82, 528, 200)] autorelease];
    [sv setHasVerticalScroller:YES]; [sv setBorderType:NSBezelBorder];
    [sv setAutoresizingMask:NSViewWidthSizable | NSViewHeightSizable];
    lista = [[[NSTableView alloc] initWithFrame:[[sv contentView] bounds]] autorelease];
    c = [[[NSTableColumn alloc] initWithIdentifier:@"alAbrir"] autorelease];
    casilla = [[[NSButtonCell alloc] init] autorelease];
    [casilla setButtonType:NSSwitchButton]; [casilla setTitle:@""];
    [c setDataCell:casilla]; [c setWidth:60]; [[c headerCell] setStringValue:@"Al abrir"];
    [lista addTableColumn:c];
    c = [[[NSTableColumn alloc] initWithIdentifier:@"servidor"] autorelease];
    [[c headerCell] setStringValue:@"Servidor"]; [c setWidth:170]; [c setEditable:NO];
    [lista addTableColumn:c];
    c = [[[NSTableColumn alloc] initWithIdentifier:@"compartida"] autorelease];
    [[c headerCell] setStringValue:@"Compartida"]; [c setWidth:170]; [c setEditable:NO];
    [lista addTableColumn:c];
    c = [[[NSTableColumn alloc] initWithIdentifier:@"usuario"] autorelease];
    [[c headerCell] setStringValue:@"Usuario"]; [c setWidth:100]; [c setEditable:NO];
    [lista addTableColumn:c];
    [lista setDataSource:self]; [lista setDelegate:self];
    [lista setUsesAlternatingRowBackgroundColors:YES];
    [lista setTarget:self]; [lista setDoubleAction:@selector(dobleClic:)];
    [sv setDocumentView:lista];
    [v addSubview:sv];

    [v addSubview:boton(NSMakeRect(10, 42, 110, 32), @"Nuevo…", self, @selector(nuevo:))];
    bQuitar = boton(NSMakeRect(120, 42, 100, 32), @"Quitar", self, @selector(quitar:));
    [v addSubview:bQuitar];
    bNavegar = boton(NSMakeRect(330, 42, 110, 32), @"Navegar", self, @selector(navegar:));
    [bNavegar setAutoresizingMask:NSViewMinXMargin]; [v addSubview:bNavegar];
    bMontar = boton(NSMakeRect(440, 42, 110, 32), @"Montar", self, @selector(montarGuardado:));
    [bMontar setAutoresizingMask:NSViewMinXMargin]; [bMontar setKeyEquivalent:@"\r"];
    [v addSubview:bMontar];
    pGira = [[[NSProgressIndicator alloc] initWithFrame:NSMakeRect(16, 14, 16, 16)] autorelease];
    [pGira setStyle:NSProgressIndicatorSpinningStyle]; [pGira setDisplayedWhenStopped:NO];
    [v addSubview:pGira];
    pEstado = etiqueta(NSMakeRect(38, 12, 506, 18), @"");
    [pEstado setFont:[NSFont systemFontOfSize:11]];
    [pEstado setAutoresizingMask:NSViewWidthSizable];
    [v addSubview:pEstado];
    [self tableViewSelectionDidChange:nil];
    [principal center];
}

- (void)mostrarPrincipal:(id)sender { [principal makeKeyAndOrderFront:nil]; }

- (NSInteger)numberOfRowsInTableView:(NSTableView *)t { return [guardados count]; }

- (id)tableView:(NSTableView *)t objectValueForTableColumn:(NSTableColumn *)col row:(NSInteger)f
{
    NSDictionary *d = [guardados objectAtIndex:f];
    NSString *k = [col identifier];
    if ([k isEqualToString:@"alAbrir"]) return [d objectForKey:@"compartida"] ? [NSNumber numberWithBool:[[d objectForKey:@"alAbrir"] boolValue]] : nil;
    if ([k isEqualToString:@"compartida"]) return [d objectForKey:@"compartida"] ? [d objectForKey:@"compartida"] : @"— todas (navegar) —";
    return [d objectForKey:k];
}

- (void)tableView:(NSTableView *)t willDisplayCell:(id)celda forTableColumn:(NSTableColumn *)col row:(NSInteger)f
{
    if ([[col identifier] isEqualToString:@"alAbrir"])
        [celda setEnabled:[[guardados objectAtIndex:f] objectForKey:@"compartida"] != nil];
}

- (BOOL)tableView:(NSTableView *)t shouldEditTableColumn:(NSTableColumn *)col row:(NSInteger)f { return NO; }

- (void)tableView:(NSTableView *)t setObjectValue:(id)v forTableColumn:(NSTableColumn *)col row:(NSInteger)f
{
    NSMutableDictionary *d = [guardados objectAtIndex:f];
    if (![[col identifier] isEqualToString:@"alAbrir"] || ![d objectForKey:@"compartida"]) return;
    [d setObject:[NSNumber numberWithBool:[v boolValue]] forKey:@"alAbrir"];
    [self escribir];
}

- (void)tableViewSelectionDidChange:(NSNotification *)n
{
    NSInteger f = [lista selectedRow];
    [bQuitar setEnabled:f >= 0];
    [bNavegar setEnabled:f >= 0 && !trabajando];
    [bMontar setEnabled:f >= 0 && !trabajando && [[guardados objectAtIndex:f] objectForKey:@"compartida"] != nil];
}

- (void)ocupar:(int)n texto:(NSString *)t
{
    trabajando += n;
    if (trabajando) [pGira startAnimation:nil]; else [pGira stopAnimation:nil];
    if (t) [pEstado setStringValue:t];
    [self tableViewSelectionDidChange:nil];
}

- (void)quitar:(id)sender
{
    NSInteger f = [lista selectedRow];
    if (f < 0) return;
    /* Solo sale de la lista: la contraseña sigue en el llavero y no se desmonta nada */
    [guardados removeObjectAtIndex:f];
    [self escribir];
    [lista reloadData];
    [self tableViewSelectionDidChange:nil];
}

- (void)dobleClic:(id)sender
{
    NSInteger f = [lista clickedRow];
    if (f < 0) return;
    if ([[guardados objectAtIndex:f] objectForKey:@"compartida"]) [self montarGuardado:nil]; else [self navegar:nil];
}

/* ----- Abrir lo guardado con la contraseña del llavero, sin preguntar ----- */

- (void)abrir:(NSDictionary *)d accion:(NSString *)accion
{
    NSString *clave = clave_del_llavero([d objectForKey:@"servidor"], [d objectForKey:@"usuario"]);
    if (!clave) { [self pedirClaveDe:d accion:accion aviso:@"La contraseña no está en el llavero."]; return; }
    [self ocupar:1 texto:[NSString stringWithFormat:@"Conectando con %@…", [d objectForKey:@"servidor"]]];
    [NSThread detachNewThreadSelector:@selector(hiloAbrir:) toTarget:self
        withObject:[NSArray arrayWithObjects:d, accion, clave, nil]];
}

- (void)navegar:(id)sender
{
    NSInteger f = [lista selectedRow];
    if (f >= 0) [self abrir:[guardados objectAtIndex:f] accion:@"navegar"];
}

- (void)montarGuardado:(id)sender
{
    NSInteger f = [lista selectedRow];
    if (f >= 0 && [[guardados objectAtIndex:f] objectForKey:@"compartida"]) [self abrir:[guardados objectAtIndex:f] accion:@"montar"];
}

/* Conecta (y monta si toca). Devuelve el error, o nil; en *s el servidor conectado. Fuera del hilo principal. */
- (NSString *)conectar:(NSDictionary *)d clave:(NSString *)clave montar:(BOOL)montar servidor:(Servidor **)s
{
    NSString *nombre = [d objectForKey:@"servidor"], *c = [d objectForKey:@"compartida"], *error = nil, *ip, *punto = nil;
    *s = nil;
    if (montar && (punto = punto_montado(nombre, c))) {
        [[NSWorkspace sharedWorkspace] performSelectorOnMainThread:@selector(openFile:) withObject:punto waitUntilDone:NO];
        return nil;
    }
    if (!(ip = direccion(nombre)))
        return [NSString stringWithFormat:@"No encuentro «%@» en la red (ni por DNS, ni por Bonjour, ni por NetBIOS).", nombre];
    *s = [[[Servidor alloc] initConNombre:nombre ip:ip usuario:[d objectForKey:@"usuario"] clave:clave] autorelease];
    @synchronized(*s) {
        if ([*s contexto:@"IPC$" error:&error]) [*s olvidar:@"IPC$"];
    }
    if (error) { *s = nil; return error; }
    if (montar) {
        error = montar_en_finder(nombre, ip, c, [d objectForKey:@"usuario"], clave, &punto);
        if (!error) [[NSWorkspace sharedWorkspace] performSelectorOnMainThread:@selector(openFile:) withObject:punto waitUntilDone:NO];
    }
    return error;
}

- (void)hiloAbrir:(NSArray *)arg
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    NSDictionary *d = [arg objectAtIndex:0];
    NSString *accion = [arg objectAtIndex:1];
    Servidor *s = nil;
    NSString *error = [self conectar:d clave:[arg objectAtIndex:2] montar:[accion isEqualToString:@"montar"] servidor:&s];
    [self performSelectorOnMainThread:@selector(abierto:) withObject:[NSArray arrayWithObjects:d, accion,
        error ? error : @"", s ? (id)s : (id)[NSNull null], nil] waitUntilDone:NO];
    [pool release];
}

- (void)abrirNavegador:(Servidor *)s en:(NSString *)c
{
    Navegador *n = [[[Navegador alloc] initConServidor:s] autorelease];
    [navegadores addObject:n];
    [n mostrarEn:c];
}

- (void)abierto:(NSArray *)r
{
    NSDictionary *d = [r objectAtIndex:0];
    NSString *accion = [r objectAtIndex:1], *error = [r objectAtIndex:2];
    id s = [r objectAtIndex:3];
    [self ocupar:-1 texto:@""];
    if ([error length]) {
        /* Si falla, la hoja de conectar con todo relleno: basta con corregir la contraseña */
        [self pedirClaveDe:d accion:accion aviso:error];
        return;
    }
    if ([accion isEqualToString:@"navegar"] && s != [NSNull null]) [self abrirNavegador:s en:[d objectForKey:@"compartida"]];
    else [pEstado setStringValue:[NSString stringWithFormat:@"«%@» montada en el Finder.", [d objectForKey:@"compartida"]]];
}

/* ----- Montar al abrir FlyShare lo marcado ----- */

- (void)hiloAlAbrir:(NSArray *)marcados
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    NSMutableArray *fallos = [NSMutableArray array];
    for (NSDictionary *d in marcados) {
        NSAutoreleasePool *p2 = [[NSAutoreleasePool alloc] init];
        NSString *clave = clave_del_llavero([d objectForKey:@"servidor"], [d objectForKey:@"usuario"]), *error;
        Servidor *s;
        if (!clave) error = @"sin contraseña en el llavero";
        else error = [self conectar:d clave:clave montar:YES servidor:&s];
        if (error) [fallos addObject:[NSString stringWithFormat:@"%@/%@ (%@)", [d objectForKey:@"servidor"], [d objectForKey:@"compartida"], error]];
        [p2 release];
    }
    [self performSelectorOnMainThread:@selector(alAbrirHecho:) withObject:fallos waitUntilDone:NO];
    [pool release];
}

- (void)alAbrirHecho:(NSArray *)fallos
{
    [self ocupar:-1 texto:[fallos count] ? [@"No se ha podido montar: " stringByAppendingString:[fallos componentsJoinedByString:@"; "]] : @""];
}

/* ----- Hoja «Conectarse a un servidor» ----- */

- (void)crearConectar
{
    NSView *v;
    conectar = [[NSPanel alloc] initWithContentRect:NSMakeRect(0, 0, 420, 236) styleMask:NSTitledWindowMask
        backing:NSBackingStoreBuffered defer:NO];
    v = [conectar contentView];
    [v addSubview:etiqueta(NSMakeRect(20, 196, 380, 20), @"Servidor o NAS con SMB 2 o 3 (nombre o dirección):")];
    cServidor = [[[NSTextField alloc] initWithFrame:NSMakeRect(20, 170, 380, 22)] autorelease];
    [v addSubview:cServidor];
    [v addSubview:etiqueta(NSMakeRect(20, 140, 80, 20), @"Usuario:")];
    cUsuario = [[[NSTextField alloc] initWithFrame:NSMakeRect(110, 138, 290, 22)] autorelease];
    [v addSubview:cUsuario];
    [v addSubview:etiqueta(NSMakeRect(20, 110, 80, 20), @"Contraseña:")];
    cClave = [[[NSSecureTextField alloc] initWithFrame:NSMakeRect(110, 108, 290, 22)] autorelease];
    [v addSubview:cClave];
    cLlavero = [[[NSButton alloc] initWithFrame:NSMakeRect(108, 82, 290, 20)] autorelease];
    [cLlavero setButtonType:NSSwitchButton]; [cLlavero setTitle:@"Recordar la contraseña en el llavero"];
    [cLlavero setState:NSOnState];
    [v addSubview:cLlavero];
    cAviso = etiqueta(NSMakeRect(20, 50, 380, 28), @"");
    [cAviso setFont:[NSFont systemFontOfSize:11]]; [cAviso setTextColor:[NSColor redColor]];
    [v addSubview:cAviso];
    cGira = [[[NSProgressIndicator alloc] initWithFrame:NSMakeRect(20, 20, 16, 16)] autorelease];
    [cGira setStyle:NSProgressIndicatorSpinningStyle]; [cGira setDisplayedWhenStopped:NO];
    [v addSubview:cGira];
    {
        NSButton *b = boton(NSMakeRect(186, 12, 110, 32), @"Cancelar", self, @selector(cancelarConectar:));
        [b setKeyEquivalent:@"\033"];
        [v addSubview:b];
    }
    cBoton = boton(NSMakeRect(296, 12, 110, 32), @"Conectar", self, @selector(conectarHoja:));
    [cBoton setKeyEquivalent:@"\r"];
    [v addSubview:cBoton];
}

- (void)abrirHoja
{
    [principal makeKeyAndOrderFront:nil];
    if ([principal attachedSheet]) return;
    [cGira stopAnimation:nil];
    [cBoton setEnabled:YES];
    [NSApp beginSheet:conectar modalForWindow:principal modalDelegate:nil didEndSelector:NULL contextInfo:NULL];
}

- (void)nuevo:(id)sender
{
    [pendCompartida release]; pendCompartida = nil;
    [pendAccion release]; pendAccion = [@"navegar" retain];
    [cServidor setStringValue:@""]; [cServidor setEditable:YES];
    [cUsuario setStringValue:NSUserName()]; [cClave setStringValue:@""]; [cAviso setStringValue:@""];
    [conectar setInitialFirstResponder:cServidor];
    [self abrirHoja];
    [conectar makeFirstResponder:cServidor];
}

- (void)pedirClaveDe:(NSDictionary *)d accion:(NSString *)accion aviso:(NSString *)aviso
{
    NSString *c = clave_del_llavero([d objectForKey:@"servidor"], [d objectForKey:@"usuario"]);
    [pendCompartida release]; pendCompartida = [[d objectForKey:@"compartida"] copy];
    [pendAccion release]; pendAccion = [accion copy];
    [cServidor setStringValue:[d objectForKey:@"servidor"]];
    [cUsuario setStringValue:[d objectForKey:@"usuario"]];
    [cClave setStringValue:c ? c : @""];
    [cAviso setStringValue:aviso ? aviso : @""];
    [self abrirHoja];
    [conectar makeFirstResponder:cClave];
}

- (void)cancelarConectar:(id)sender
{
    [NSApp endSheet:conectar];
    [conectar orderOut:nil];
}

- (void)conectarHoja:(id)sender
{
    NSString *s = [[cServidor stringValue] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    NSMutableDictionary *d;
    if ([s hasPrefix:@"smb://"]) s = [s substringFromIndex:6];
    while ([s hasSuffix:@"/"]) s = [s substringToIndex:[s length] - 1];
    /* smb://servidor/compartida: se guarda también la compartida */
    if ([s rangeOfString:@"/"].location != NSNotFound) {
        [pendCompartida release]; pendCompartida = [[s substringFromIndex:[s rangeOfString:@"/"].location + 1] copy];
        s = [s substringToIndex:[s rangeOfString:@"/"].location];
    }
    if (![s length] || ![[cUsuario stringValue] length]) { NSBeep(); return; }
    d = [NSMutableDictionary dictionaryWithObjectsAndKeys:s, @"servidor", [cUsuario stringValue], @"usuario", nil];
    if ([pendCompartida length]) [d setObject:pendCompartida forKey:@"compartida"];
    [cBoton setEnabled:NO];
    [cGira startAnimation:nil];
    [cAviso setStringValue:@""];
    [NSThread detachNewThreadSelector:@selector(hiloHoja:) toTarget:self
        withObject:[NSArray arrayWithObjects:d, pendAccion, [cClave stringValue], nil]];
}

- (void)hiloHoja:(NSArray *)arg
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    NSDictionary *d = [arg objectAtIndex:0];
    Servidor *s = nil;
    NSString *error = [self conectar:d clave:[arg objectAtIndex:2]
                              montar:[[arg objectAtIndex:1] isEqualToString:@"montar"] && [d objectForKey:@"compartida"] servidor:&s];
    [self performSelectorOnMainThread:@selector(hojaHecha:) withObject:[NSArray arrayWithObjects:d, [arg objectAtIndex:1],
        error ? error : @"", s ? (id)s : (id)[NSNull null], [arg objectAtIndex:2], nil] waitUntilDone:NO];
    [pool release];
}

- (void)hojaHecha:(NSArray *)r
{
    NSDictionary *d = [r objectAtIndex:0];
    NSString *accion = [r objectAtIndex:1], *error = [r objectAtIndex:2];
    id s = [r objectAtIndex:3];
    [cGira stopAnimation:nil];
    [cBoton setEnabled:YES];
    if ([error length]) { [cAviso setStringValue:error]; return; }
    if ([cLlavero state] == NSOnState) guardar_en_llavero([d objectForKey:@"servidor"], [d objectForKey:@"usuario"], [r objectAtIndex:4]);
    [self cancelarConectar:nil];
    [self guardar:d];
    if ([accion isEqualToString:@"montar"] && [d objectForKey:@"compartida"])
        [pEstado setStringValue:[NSString stringWithFormat:@"«%@» montada en el Finder.", [d objectForKey:@"compartida"]]];
    else if (s != [NSNull null]) [self abrirNavegador:s en:[d objectForKey:@"compartida"]];
}

- (void)cerrado:(Navegador *)n
{
    [[n retain] autorelease];
    [navegadores removeObject:n];
}

- (void)applicationDidFinishLaunching:(NSNotification *)n
{
    NSMutableArray *marcados = [NSMutableArray array];
    navegadores = [[NSMutableArray alloc] init];
    [self menus];
    [self leer];
    [self crearPrincipal];
    [self crearConectar];
    [principal makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];
    for (NSDictionary *d in guardados)
        if ([[d objectForKey:@"alAbrir"] boolValue] && [d objectForKey:@"compartida"]) [marcados addObject:d];
    if ([marcados count]) {
        [self ocupar:1 texto:@"Montando lo marcado «Al abrir»…"];
        [NSThread detachNewThreadSelector:@selector(hiloAlAbrir:) toTarget:self withObject:marcados];
    }
    if (![guardados count]) [self nuevo:nil];
}

- (BOOL)applicationShouldHandleReopen:(NSApplication *)a hasVisibleWindows:(BOOL)v
{
    if (!v) [principal makeKeyAndOrderFront:nil];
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
