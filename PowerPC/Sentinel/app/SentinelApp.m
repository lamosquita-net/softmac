/*
 * Sentinel.app: el icono de la barra de menús y el aviso «Permitir / Denegar».
 *
 * Corre en la sesión de quien está delante, sin root. Habla con el servicio (sentineld) por el socket local
 * SOCK_APP, una línea por mensaje (campos separados por tabuladores; la ruta, al final):
 *   servicio → app:  HOLA versión registro reglas | PREGUNTA id pid TCP|UDP dirección puerto ruta | CADUCADA id
 *                    DENEGADA ruta | PAUSA segundos (0 = hasta reactivar) | ACTIVO
 *   app → servicio:  RESPUESTA id permitir|denegar no|todo|destino | PAUSA segundos | REANUDAR
 * Si la app no está o no contesta, el servicio permite una vez: la app nunca puede dejar el Mac sin red.
 * Para Tiger (10.4) y Leopard (10.5), 32 bits PowerPC, sin nib: todo se construye en código.
 */
#import <Cocoa/Cocoa.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <netdb.h>
#include <unistd.h>

#define SOCK_APP     "/var/run/sentinel.sock"
#define ESPERA_SEG   55      /* lo mismo que CADUCA_SEG del servicio */
#define BLOQUEO_SEG  8       /* cuánto dura el icono de «bloqueo reciente» */

@class Sentinel;

/* ---------- un aviso: una ventana por programa ---------- */

@interface Aviso : NSObject
{
    Sentinel *dueno;            /* no se retiene: el dueño vive siempre más que el aviso */
    unsigned ident;
    NSPanel *ventana;
    NSTextField *destino, *cuenta;
    NSButton *recordar;
    NSPopUpButton *alcance;
    NSTimer *reloj;
    NSString *texto_dir, *texto_proto;
    unsigned puerto;
    int quedan;
    BOOL cerrado;
}
- (id)initConDueno:(Sentinel *)d ident:(unsigned)i pid:(int)pid proto:(NSString *)p dir:(NSString *)dir
            puerto:(unsigned)pu ruta:(NSString *)ruta posicion:(int)k;
- (void)cerrar;
- (void)ponerNombre:(NSString *)servidor;
- (void)tic:(NSTimer *)t;
- (unsigned)ident;
@end

@interface Sentinel : NSObject
{
    NSStatusItem *item;
    NSMenu *menu;
    NSMenuItem *m_estado;
    NSFileHandle *conexion;
    NSMutableData *recibido;
    NSMutableDictionary *avisos;        /* NSNumber(id) → Aviso */
    NSString *registro, *reglas;
    NSImage *i_normal, *i_bloqueo, *i_pausa;
    NSDate *bloqueo_hasta;
    NSTimer *reintento, *reloj_icono;
    BOOL conectado, pausado;
    long pausa_fin;                     /* hora de fin, 0 = hasta reactivar */
}
- (void)enviar:(NSString *)linea;
- (void)avisoTerminado:(Aviso *)a;
- (void)conectar;
- (void)pintar;
@end

static NSTextField *etiqueta(NSRect r, NSString *texto, NSFont *letra)
{
    NSTextField *t = [[[NSTextField alloc] initWithFrame:r] autorelease];
    [t setStringValue:texto];
    [t setFont:letra];
    [t setEditable:NO];
    [t setSelectable:YES];
    [t setBordered:NO];
    [t setDrawsBackground:NO];
    [[t cell] setLineBreakMode:NSLineBreakByTruncatingMiddle];
    return t;
}

@implementation Aviso

- (id)initConDueno:(Sentinel *)d ident:(unsigned)i pid:(int)pid proto:(NSString *)p dir:(NSString *)dir
            puerto:(unsigned)pu ruta:(NSString *)ruta posicion:(int)k
{
    NSRange app;
    NSString *paquete, *nombre;
    NSImageView *icono;
    NSButton *b;
    NSView *v;
    NSRect pantalla;

    if (!(self = [super init])) return nil;
    dueno = d;
    ident = i;
    puerto = pu;
    texto_dir = [dir copy];
    texto_proto = [p copy];
    quedan = ESPERA_SEG;

    /* El programa: si está dentro de una .app, se enseña la app (nombre e icono) */
    app = [ruta rangeOfString:@".app/"];
    paquete = app.location != NSNotFound ? [ruta substringToIndex:app.location + 4] : ruta;
    nombre = [[NSFileManager defaultManager] displayNameAtPath:paquete];
    if ([nombre hasSuffix:@".app"]) nombre = [nombre stringByDeletingPathExtension];

    ventana = [[NSPanel alloc] initWithContentRect:NSMakeRect(0, 0, 480, 236)
                                         styleMask:NSTitledWindowMask
                                           backing:NSBackingStoreBuffered defer:NO];
    [ventana setTitle:@"Sentinel"];
    [ventana setLevel:NSFloatingWindowLevel];
    [ventana setHidesOnDeactivate:NO];
    [ventana setReleasedWhenClosed:NO];
    v = [ventana contentView];

    icono = [[[NSImageView alloc] initWithFrame:NSMakeRect(20, 152, 64, 64)] autorelease];
    [icono setImage:[[NSWorkspace sharedWorkspace] iconForFile:paquete]];
    [v addSubview:icono];
    [v addSubview:etiqueta(NSMakeRect(100, 190, 360, 22),
                           [NSString stringWithFormat:@"«%@» quiere conectarse", nombre],
                           [NSFont boldSystemFontOfSize:15])];
    [v addSubview:etiqueta(NSMakeRect(100, 168, 360, 17),
                           [NSString stringWithFormat:@"%@  (pid %d)", ruta, pid], [NSFont systemFontOfSize:11])];
    destino = etiqueta(NSMakeRect(100, 136, 360, 22), @"", [NSFont systemFontOfSize:13]);
    [v addSubview:destino];
    [self ponerNombre:nil];

    recordar = [[[NSButton alloc] initWithFrame:NSMakeRect(98, 98, 100, 22)] autorelease];
    [recordar setButtonType:NSSwitchButton];
    [recordar setTitle:@"Recordar"];
    [v addSubview:recordar];
    alcance = [[[NSPopUpButton alloc] initWithFrame:NSMakeRect(196, 95, 230, 26) pullsDown:NO] autorelease];
    [alcance addItemWithTitle:@"para cualquier destino"];
    [alcance addItemWithTitle:@"solo para este destino"];
    [v addSubview:alcance];

    cuenta = etiqueta(NSMakeRect(20, 58, 440, 17), @"", [NSFont systemFontOfSize:11]);
    [cuenta setTextColor:[NSColor grayColor]];
    [v addSubview:cuenta];
    [self tic:nil];

    b = [[[NSButton alloc] initWithFrame:NSMakeRect(250, 14, 105, 32)] autorelease];
    [b setBezelStyle:NSRoundedBezelStyle];
    [b setTitle:@"Denegar"];
    [b setTarget:self];
    [b setAction:@selector(denegar:)];
    [v addSubview:b];
    b = [[[NSButton alloc] initWithFrame:NSMakeRect(360, 14, 105, 32)] autorelease];
    [b setBezelStyle:NSRoundedBezelStyle];
    [b setTitle:@"Permitir"];
    [b setKeyEquivalent:@"\r"];
    [b setTarget:self];
    [b setAction:@selector(permitir:)];
    [v addSubview:b];

    /* Arriba a la derecha, como los avisos del sistema; los siguientes, un poco más abajo */
    pantalla = [[NSScreen mainScreen] visibleFrame];
    [ventana setFrameTopLeftPoint:NSMakePoint(NSMaxX(pantalla) - 500, NSMaxY(pantalla) - 20 - 30 * (k % 8))];
    [NSApp activateIgnoringOtherApps:YES];
    [ventana makeKeyAndOrderFront:nil];

    reloj = [[NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(tic:)
                                            userInfo:nil repeats:YES] retain];
    /* El nombre del servidor, sin bloquear la ventana (puede tardar) */
    [NSThread detachNewThreadSelector:@selector(resolver:) toTarget:self withObject:nil];
    return self;
}

- (void)dealloc
{
    [ventana autorelease];
    [texto_dir release];
    [texto_proto release];
    [super dealloc];
}

- (void)resolver:(id)nada
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    struct sockaddr_storage ss;
    char nombre[NI_MAXHOST];
    socklen_t l = 0;
    const char *d = [texto_dir UTF8String];

    memset(&ss, 0, sizeof(ss));
    if (inet_pton(AF_INET, d, &((struct sockaddr_in *)&ss)->sin_addr) == 1) {
        ss.ss_family = AF_INET;
        l = sizeof(struct sockaddr_in);
    } else if (inet_pton(AF_INET6, d, &((struct sockaddr_in6 *)&ss)->sin6_addr) == 1) {
        ss.ss_family = AF_INET6;
        l = sizeof(struct sockaddr_in6);
    }
    ss.ss_len = (uint8_t)l;
    if (l && getnameinfo((struct sockaddr *)&ss, l, nombre, sizeof(nombre), NULL, 0, NI_NAMEREQD) == 0)
        [self performSelectorOnMainThread:@selector(ponerNombre:) withObject:[NSString stringWithUTF8String:nombre]
                            waitUntilDone:NO];
    [pool release];
}

- (void)ponerNombre:(NSString *)servidor
{
    if (cerrado) return;
    if (servidor)
        [destino setStringValue:[NSString stringWithFormat:@"a %@ (%@), puerto %u, %@", servidor, texto_dir, puerto, texto_proto]];
    else
        [destino setStringValue:[NSString stringWithFormat:@"a %@, puerto %u, %@", texto_dir, puerto, texto_proto]];
}

- (void)tic:(NSTimer *)t
{
    if (t) quedan--;
    if (quedan <= 0) { [self cerrar]; return; }     /* el servicio ya lo habrá permitido una vez */
    [cuenta setStringValue:[NSString stringWithFormat:
        @"Mientras no contestes, la conexión espera. Si no contestas en %d s, se permitirá esta vez.", quedan]];
}

- (void)contestar:(BOOL)permite
{
    NSString *r = @"no";
    if ([recordar state] == NSOnState) r = [alcance indexOfSelectedItem] == 0 ? @"todo" : @"destino";
    [dueno enviar:[NSString stringWithFormat:@"RESPUESTA %u %@ %@", ident, permite ? @"permitir" : @"denegar", r]];
    [self cerrar];
}

- (void)permitir:(id)s { [self contestar:YES]; }
- (void)denegar:(id)s { [self contestar:NO]; }

- (void)cerrar
{
    if (cerrado) return;
    cerrado = YES;
    [[self retain] autorelease];       /* puede venir del botón de su propia ventana: que no se libere a media acción */
    [reloj invalidate];
    [reloj release];
    reloj = nil;
    [ventana orderOut:nil];
    [dueno avisoTerminado:self];       /* lo saca del diccionario: puede liberarlo */
}

- (unsigned)ident { return ident; }

@end

/* ---------- la barra de menús ---------- */

@implementation Sentinel

- (NSImage *)imagen:(NSString *)nombre
{
    NSImage *i = [[NSImage alloc] initWithContentsOfFile:[[NSBundle mainBundle] pathForResource:nombre ofType:@"png"]];
    [i setSize:NSMakeSize(16, 16)];
    return i;
}

- (NSMenuItem *)opcion:(NSString *)t accion:(SEL)a
{
    NSMenuItem *m = [menu addItemWithTitle:t action:a keyEquivalent:@""];
    [m setTarget:self];
    return m;
}

- (void)applicationDidFinishLaunching:(NSNotification *)n
{
    avisos = [[NSMutableDictionary alloc] init];
    recibido = [[NSMutableData alloc] init];
    i_normal = [self imagen:@"barra-normal"];
    i_bloqueo = [self imagen:@"barra-bloqueo"];
    i_pausa = [self imagen:@"barra-pausa"];

    menu = [[NSMenu alloc] initWithTitle:@"Sentinel"];
    [menu setAutoenablesItems:YES];
    m_estado = [[menu addItemWithTitle:@"Sentinel" action:NULL keyEquivalent:@""] retain];
    [menu addItem:[NSMenuItem separatorItem]];
    [self opcion:@"Pausar 15 minutos" accion:@selector(pausar15:)];
    [self opcion:@"Pausar hasta reactivar" accion:@selector(pausarSiempre:)];
    [self opcion:@"Reactivar" accion:@selector(reactivar:)];
    [menu addItem:[NSMenuItem separatorItem]];
    [self opcion:@"Ver registro" accion:@selector(verRegistro:)];
    [self opcion:@"Ver reglas" accion:@selector(verReglas:)];
    [menu addItem:[NSMenuItem separatorItem]];
    [self opcion:@"Salir de Sentinel" accion:@selector(salir:)];

    item = [[[NSStatusBar systemStatusBar] statusItemWithLength:NSSquareStatusItemLength] retain];
    [item setHighlightMode:YES];
    [item setMenu:menu];
    reloj_icono = [[NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(pintar)
                                                  userInfo:nil repeats:YES] retain];
    [self conectar];
}

/* Icono y primera línea del menú según el estado */
- (void)pintar
{
    NSString *t;
    NSImage *i = i_normal;
    if (!conectado) {
        t = @"Sentinel: sin servicio (se permite todo)";
        i = i_pausa;
    } else if (pausado) {
        long q = pausa_fin ? pausa_fin - (long)time(NULL) : 0;
        t = pausa_fin ? [NSString stringWithFormat:@"Sentinel: en pausa (%ld min)", q > 0 ? (q + 59) / 60 : 0]
                      : @"Sentinel: en pausa hasta reactivar";
        i = i_pausa;
    } else {
        t = @"Sentinel: vigilando";
        if (bloqueo_hasta && [bloqueo_hasta timeIntervalSinceNow] > 0) i = i_bloqueo;
    }
    if ([item image] != i) [item setImage:i];
    [m_estado setTitle:t];
}

- (BOOL)validateMenuItem:(NSMenuItem *)m
{
    SEL a = [m action];
    if (a == @selector(pausar15:) || a == @selector(pausarSiempre:)) return conectado && !pausado;
    if (a == @selector(reactivar:)) return conectado && pausado;
    if (a == @selector(verRegistro:)) return registro != nil;
    if (a == @selector(verReglas:)) return reglas != nil;
    if (a == @selector(salir:)) return YES;
    return NO;
}

- (void)conectar
{
    struct sockaddr_un a;
    int s = socket(AF_UNIX, SOCK_STREAM, 0);
    [reintento invalidate];
    [reintento release];
    reintento = nil;
    memset(&a, 0, sizeof(a));
    a.sun_family = AF_UNIX;
    strlcpy(a.sun_path, SOCK_APP, sizeof(a.sun_path));
    if (s < 0 || connect(s, (struct sockaddr *)&a, (socklen_t)SUN_LEN(&a)) != 0) {
        if (s >= 0) close(s);
        conectado = NO;
        [self pintar];
        reintento = [[NSTimer scheduledTimerWithTimeInterval:5.0 target:self selector:@selector(conectar)
                                                    userInfo:nil repeats:NO] retain];
        return;
    }
    conectado = YES;
    pausado = NO;
    [recibido setLength:0];
    conexion = [[NSFileHandle alloc] initWithFileDescriptor:s closeOnDealloc:YES];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(leido:)
                                                 name:NSFileHandleReadCompletionNotification object:conexion];
    [conexion readInBackgroundAndNotify];
    [self pintar];
}

- (void)desconectado
{
    NSArray *todos = [avisos allValues];
    unsigned i;
    [[NSNotificationCenter defaultCenter] removeObserver:self name:NSFileHandleReadCompletionNotification object:conexion];
    [conexion release];
    conexion = nil;
    for (i = 0; i < [todos count]; i++) [[todos objectAtIndex:i] cerrar];
    conectado = NO;
    [self pintar];
    reintento = [[NSTimer scheduledTimerWithTimeInterval:5.0 target:self selector:@selector(conectar)
                                                userInfo:nil repeats:NO] retain];
}

- (void)enviar:(NSString *)linea
{
    NSData *d = [[linea stringByAppendingString:@"\n"] dataUsingEncoding:NSUTF8StringEncoding];
    if (!conexion) return;
    if (write([conexion fileDescriptor], [d bytes], [d length]) != (ssize_t)[d length]) [self desconectado];
}

- (void)avisoTerminado:(Aviso *)a
{
    [avisos removeObjectForKey:[NSNumber numberWithUnsignedInt:[a ident]]];
}

- (void)mensaje:(NSString *)l
{
    NSArray *c = [l componentsSeparatedByString:@"\t"];
    NSString *que = [c objectAtIndex:0];
    unsigned n = [c count];

    if ([que isEqualToString:@"HOLA"] && n >= 4) {
        [registro release];
        [reglas release];
        registro = [[c objectAtIndex:2] isEqualToString:@"-"] ? nil : [[c objectAtIndex:2] retain];
        reglas = [[c objectAtIndex:3] isEqualToString:@"-"] ? nil : [[c objectAtIndex:3] retain];
    } else if ([que isEqualToString:@"PREGUNTA"] && n >= 7) {
        NSString *ruta = [[c subarrayWithRange:NSMakeRange(6, n - 6)] componentsJoinedByString:@"\t"];
        unsigned ident = (unsigned)[[c objectAtIndex:1] intValue];
        Aviso *a = [[Aviso alloc] initConDueno:self ident:ident pid:[[c objectAtIndex:2] intValue]
                                         proto:[c objectAtIndex:3] dir:[c objectAtIndex:4]
                                        puerto:(unsigned)[[c objectAtIndex:5] intValue] ruta:ruta
                                      posicion:(int)[avisos count]];
        [avisos setObject:a forKey:[NSNumber numberWithUnsignedInt:ident]];
        [a release];
    } else if ([que isEqualToString:@"CADUCADA"] && n >= 2) {
        [[avisos objectForKey:[NSNumber numberWithUnsignedInt:(unsigned)[[c objectAtIndex:1] intValue]]] cerrar];
    } else if ([que isEqualToString:@"DENEGADA"]) {
        [bloqueo_hasta release];
        bloqueo_hasta = [[NSDate dateWithTimeIntervalSinceNow:BLOQUEO_SEG] retain];
    } else if ([que isEqualToString:@"PAUSA"] && n >= 2) {
        long s = [[c objectAtIndex:1] intValue];
        pausado = YES;
        pausa_fin = s > 0 ? (long)time(NULL) + s : 0;
    } else if ([que isEqualToString:@"ACTIVO"]) {
        pausado = NO;
    }
    [self pintar];
}

- (void)leido:(NSNotification *)n
{
    NSData *d = [[n userInfo] objectForKey:NSFileHandleNotificationDataItem];
    const char *b;
    unsigned i, ini = 0;
    if ([d length] == 0) { [self desconectado]; return; }
    [recibido appendData:d];
    b = [recibido bytes];
    for (i = 0; i < [recibido length]; i++) {
        if (b[i] != '\n') continue;
        NSString *l = [[NSString alloc] initWithBytes:b + ini length:i - ini encoding:NSUTF8StringEncoding];
        if (l) [self mensaje:l];
        [l release];
        ini = i + 1;
        b = [recibido bytes];   /* mensaje: no toca «recibido», pero por si acaso */
    }
    [recibido replaceBytesInRange:NSMakeRange(0, ini) withBytes:NULL length:0];
    if (conexion) [conexion readInBackgroundAndNotify];
}

- (void)pausar15:(id)s { [self enviar:@"PAUSA 900"]; }
- (void)pausarSiempre:(id)s { [self enviar:@"PAUSA 0"]; }
- (void)reactivar:(id)s { [self enviar:@"REANUDAR"]; }
- (void)verRegistro:(id)s { [[NSWorkspace sharedWorkspace] openFile:registro withApplication:@"Console"]; }
- (void)verReglas:(id)s { [[NSWorkspace sharedWorkspace] openFile:reglas withApplication:@"TextEdit"]; }
- (void)salir:(id)s { [NSApp terminate:nil]; }

@end

int main(int argc, const char *argv[])
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    Sentinel *s;
    [NSApplication sharedApplication];
    s = [[Sentinel alloc] init];
    [NSApp setDelegate:s];
    [NSApp run];
    [s release];
    [pool release];
    return 0;
}
