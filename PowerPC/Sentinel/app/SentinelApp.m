/*
 * Sentinel.app: el icono de la barra de menús y el aviso «Permitir / Denegar».
 *
 * Corre en la sesión de quien está delante, sin root. Habla con el servicio (sentineld) por el socket local
 * SOCK_APP, una línea por mensaje (campos separados por tabuladores; la ruta, al final):
 *   servicio → app:  HOLA versión registro reglas | PREGUNTA id pid TCP|UDP dirección puerto ruta | CADUCADA id
 *                    DENEGADA ruta | PAUSA segundos (0 = hasta reactivar) | ACTIVO
 *                    AJUSTES configurado sin_respuesta | REGLAS_INICIO, REGLA texto…, REGLAS_FIN | ERROR texto
 *   app → servicio:  RESPUESTA id permitir|denegar no|todo|destino | PAUSA segundos | REANUDAR
 *                    REGLAS | AJUSTE clave valor | BORRAR, CAMBIAR, ANADIR, MOVER (ver sentineld.c)
 * Si la app no está, el servicio permite: la app nunca puede dejar el Mac sin red.
 * Ventanas: el aviso, las reglas (con su editor) y los ajustes, que la primera vez son la bienvenida.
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
#include <CoreFoundation/CoreFoundation.h>

#define SOCK_APP     "/var/run/sentinel.sock"
#define ESPERA_SEG   55      /* lo mismo que CADUCA_SEG del servicio */
#define BLOQUEO_SEG  8       /* cuánto dura el icono de «bloqueo reciente» */

@class Sentinel, ReglasVentana, AjustesVentana;

/* Preferencias de la persona (no del servicio): cómo sale el aviso */
#define PREF_RECORDAR  @"RecordarDeEntrada"
#define PREF_ALCANCE   @"AlcanceDeEntrada"     /* 0 = cualquier destino, 1 = solo este destino */

/* Las reglas del sistema de Apple: con ellas no se pregunta por los procesos del propio Mac OS X */
static NSArray *reglas_apple(void)
{
    return [NSArray arrayWithObjects:@"permitir /System/*", @"permitir /usr/sbin/*", @"permitir /usr/libexec/*",
                                     @"permitir /sbin/*", nil];
}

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
    NSMutableArray *lista, *llegando;   /* reglas (texto) tal como las tiene el servicio; las que van llegando */
    ReglasVentana *v_reglas;
    AjustesVentana *v_ajustes;
    BOOL conectado, pausado, configurado, deniega_sin_respuesta, bienvenida_vista;
    long pausa_fin;                     /* hora de fin, 0 = hasta reactivar */
}
- (void)enviar:(NSString *)linea;
- (void)avisoTerminado:(Aviso *)a;
- (void)conectar;
- (void)pintar;
- (NSArray *)reglas;
- (BOOL)deniegaSinRespuesta;
- (BOOL)abreAlIniciar;
- (void)ponerAbreAlIniciar:(BOOL)si;
- (void)ventanaCerrada:(id)v;
- (void)menuEdicion;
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
    [recordar setState:[[NSUserDefaults standardUserDefaults] boolForKey:PREF_RECORDAR] ? NSOnState : NSOffState];
    [alcance selectItemAtIndex:[[NSUserDefaults standardUserDefaults] integerForKey:PREF_ALCANCE] == 1 ? 1 : 0];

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
    if (quedan <= 0) { [self cerrar]; return; }     /* el servicio ya lo habrá resuelto, según el ajuste */
    [cuenta setStringValue:[NSString stringWithFormat:
        @"Mientras no contestes, la conexión espera. Si no contestas en %d s, se %@ esta vez.", quedan,
        [dueno deniegaSinRespuesta] ? @"denegará" : @"permitirá"]];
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


/* ---------- una regla, en partes (para enseñarla y editarla) ---------- */

/* «acción [destino] ruta»: devuelve acción, destino (o @"") y ruta */
static void partes(NSString *texto, NSString **accion, NSString **destino, NSString **ruta)
{
    NSString *t = [texto stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    NSRange r = [t rangeOfCharacterFromSet:[NSCharacterSet whitespaceCharacterSet]];
    NSString *resto;
    *accion = r.location == NSNotFound ? t : [t substringToIndex:r.location];
    resto = r.location == NSNotFound ? @"" :
        [[t substringFromIndex:r.location] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    *destino = @"";
    if ([resto length] && ![resto hasPrefix:@"/"]) {
        r = [resto rangeOfCharacterFromSet:[NSCharacterSet whitespaceCharacterSet]];
        *destino = r.location == NSNotFound ? resto : [resto substringToIndex:r.location];
        resto = r.location == NSNotFound ? @"" :
            [[resto substringFromIndex:r.location] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    }
    *ruta = resto;
}

/* Destino de una regla en palabras: «*:443» → «cualquiera, puerto 443» */
static NSString *destino_legible(NSString *d)
{
    NSString *dir = d, *puerto = nil;
    NSRange r;
    if ([d length] == 0) return @"Cualquiera";
    if ([d hasPrefix:@"["]) {
        r = [d rangeOfString:@"]"];
        if (r.location != NSNotFound) {
            NSString *tras = [d substringFromIndex:r.location + 1];
            NSRange dp = [tras rangeOfString:@":"];
            dir = [[d substringWithRange:NSMakeRange(1, r.location - 1)] stringByAppendingString:
                   dp.location == NSNotFound ? tras : [tras substringToIndex:dp.location]];
            if (dp.location != NSNotFound) puerto = [tras substringFromIndex:dp.location + 1];
        }
    } else {
        r = [d rangeOfString:@":"];
        if (r.location != NSNotFound) { dir = [d substringToIndex:r.location]; puerto = [d substringFromIndex:r.location + 1]; }
    }
    if ([dir isEqualToString:@"*"]) dir = @"cualquiera";
    return puerto ? [NSString stringWithFormat:@"%@, puerto %@", dir, puerto] : dir;
}

/* La app que contiene una ruta (o la propia ruta) y su nombre para enseñar */
static NSString *paquete_de(NSString *ruta)
{
    NSRange app = [ruta rangeOfString:@".app/"];
    if ([ruta hasSuffix:@"*"]) ruta = [ruta substringToIndex:[ruta length] - 1];
    if (app.location != NSNotFound) return [ruta substringToIndex:app.location + 4];
    if ([ruta hasSuffix:@".app"]) return ruta;
    return ruta;
}

static NSString *nombre_de(NSString *ruta)
{
    NSString *p = paquete_de(ruta), *n;
    if ([p hasSuffix:@"/"] || [ruta hasSuffix:@"/*"]) return [ruta substringToIndex:[ruta length] - ([ruta hasSuffix:@"*"] ? 1 : 0)];
    n = [[NSFileManager defaultManager] displayNameAtPath:p];
    if ([n hasSuffix:@".app"]) n = [n stringByDeletingPathExtension];
    return n;
}

static NSButton *boton(NSRect r, NSString *t, id objetivo, SEL accion)
{
    NSButton *b = [[[NSButton alloc] initWithFrame:r] autorelease];
    [b setBezelStyle:NSRoundedBezelStyle];
    [b setTitle:t];
    [b setTarget:objetivo];
    [b setAction:accion];
    return b;
}

static NSTextField *campo(NSRect r)
{
    NSTextField *t = [[[NSTextField alloc] initWithFrame:r] autorelease];
    [t setEditable:YES];
    [t setSelectable:YES];
    [t setBezeled:YES];
    [t setDrawsBackground:YES];
    [[t cell] setScrollable:YES];
    return t;
}

/* ---------- editor de una regla (hoja sobre la ventana de reglas) ---------- */

@interface EditorRegla : NSObject
{
    NSPanel *hoja;
    NSPopUpButton *accion, *tipo_destino;
    NSTextField *ruta, *direccion, *puerto;
    NSButton *prefijo;
    id dueno;
    int indice;                 /* -1 = regla nueva */
    NSString *original;
}
- (id)initConDueno:(id)d;
- (void)editar:(NSString *)texto indice:(int)i sobre:(NSWindow *)w;
@end

@interface ReglasVentana : NSObject
{
    Sentinel *app;
    NSWindow *ventana;
    NSTableView *tabla;
    NSArray *filas;
    EditorRegla *editor;
    NSButton *b_editar, *b_borrar, *b_subir, *b_bajar;
}
- (id)initConApp:(Sentinel *)a;
- (void)mostrar;
- (void)recargar;
- (void)guardar:(NSString *)texto indice:(int)i original:(NSString *)orig;
@end

@implementation EditorRegla

- (id)initConDueno:(id)d
{
    NSView *v;
    if (!(self = [super init])) return nil;
    dueno = d;
    hoja = [[NSPanel alloc] initWithContentRect:NSMakeRect(0, 0, 520, 250) styleMask:NSTitledWindowMask
                                        backing:NSBackingStoreBuffered defer:NO];
    v = [hoja contentView];
    [v addSubview:etiqueta(NSMakeRect(18, 208, 100, 18), @"Acción:", [NSFont systemFontOfSize:13])];
    accion = [[[NSPopUpButton alloc] initWithFrame:NSMakeRect(120, 202, 150, 26) pullsDown:NO] autorelease];
    [accion addItemWithTitle:@"Permitir"];
    [accion addItemWithTitle:@"Denegar"];
    [v addSubview:accion];

    [v addSubview:etiqueta(NSMakeRect(18, 172, 100, 18), @"Programa:", [NSFont systemFontOfSize:13])];
    ruta = campo(NSMakeRect(122, 170, 280, 22));
    [v addSubview:ruta];
    [v addSubview:boton(NSMakeRect(406, 164, 100, 32), @"Elegir…", self, @selector(elegir:))];
    prefijo = [[[NSButton alloc] initWithFrame:NSMakeRect(120, 142, 380, 20)] autorelease];
    [prefijo setButtonType:NSSwitchButton];
    [prefijo setTitle:@"Y todo lo que haya dentro (la ruta acaba en «*»)"];
    [prefijo setFont:[NSFont systemFontOfSize:11]];
    [v addSubview:prefijo];

    [v addSubview:etiqueta(NSMakeRect(18, 108, 100, 18), @"Destino:", [NSFont systemFontOfSize:13])];
    tipo_destino = [[[NSPopUpButton alloc] initWithFrame:NSMakeRect(120, 102, 200, 26) pullsDown:NO] autorelease];
    [tipo_destino addItemWithTitle:@"Cualquier destino"];
    [tipo_destino addItemWithTitle:@"Solo este destino:"];
    [tipo_destino setTarget:self];
    [tipo_destino setAction:@selector(cambioDestino:)];
    [v addSubview:tipo_destino];
    [v addSubview:etiqueta(NSMakeRect(122, 80, 90, 16), @"Dirección", [NSFont systemFontOfSize:10])];
    [v addSubview:etiqueta(NSMakeRect(392, 80, 90, 16), @"Puerto", [NSFont systemFontOfSize:10])];
    direccion = campo(NSMakeRect(122, 58, 260, 22));
    puerto = campo(NSMakeRect(392, 58, 70, 22));
    [v addSubview:direccion];
    [v addSubview:puerto];
    [v addSubview:etiqueta(NSMakeRect(122, 40, 380, 16), @"Vacío = cualquiera. Una red: 192.168.1.0/24 o 2001:db8::/32",
                           [NSFont systemFontOfSize:10])];

    [v addSubview:boton(NSMakeRect(300, 4, 100, 32), @"Cancelar", self, @selector(cancelar:))];
    {
        NSButton *g = boton(NSMakeRect(406, 4, 100, 32), @"Guardar", self, @selector(aceptar:));
        [g setKeyEquivalent:@"\r"];
        [v addSubview:g];
    }
    return self;
}

- (void)dealloc
{
    [hoja release];
    [original release];
    [super dealloc];
}

- (void)cambioDestino:(id)s
{
    BOOL si = [tipo_destino indexOfSelectedItem] == 1;
    [direccion setEnabled:si];
    [puerto setEnabled:si];
}

- (void)editar:(NSString *)texto indice:(int)i sobre:(NSWindow *)w
{
    NSString *a = @"permitir", *d = @"", *r = @"";
    indice = i;
    [original release];
    original = [texto copy];
    if (texto) partes(texto, &a, &d, &r);
    [accion selectItemAtIndex:[a isEqualToString:@"denegar"] ? 1 : 0];
    [prefijo setState:[r hasSuffix:@"*"] ? NSOnState : NSOffState];
    if ([r hasSuffix:@"*"]) r = [r substringToIndex:[r length] - 1];
    [ruta setStringValue:r];
    [direccion setStringValue:@""];
    [puerto setStringValue:@""];
    [tipo_destino selectItemAtIndex:[d length] ? 1 : 0];
    if ([d length]) {
        /* «[v6]/bits:puerto», «v4/bits:puerto», «*:puerto» */
        NSString *dir = d, *pu = @"";
        NSRange c = [d rangeOfString:@"]"], dp;
        if ([d hasPrefix:@"["] && c.location != NSNotFound) {
            NSString *tras = [d substringFromIndex:c.location + 1];
            dp = [tras rangeOfString:@":"];
            dir = [[d substringWithRange:NSMakeRange(1, c.location - 1)] stringByAppendingString:
                   dp.location == NSNotFound ? tras : [tras substringToIndex:dp.location]];
            if (dp.location != NSNotFound) pu = [tras substringFromIndex:dp.location + 1];
        } else if ((dp = [d rangeOfString:@":"]).location != NSNotFound) {
            dir = [d substringToIndex:dp.location];
            pu = [d substringFromIndex:dp.location + 1];
        }
        if ([dir isEqualToString:@"*"]) dir = @"";
        [direccion setStringValue:dir];
        [puerto setStringValue:pu];
    }
    [self cambioDestino:nil];
    [hoja setTitle:i < 0 ? @"Regla nueva" : @"Editar la regla"];
    [NSApp beginSheet:hoja modalForWindow:w modalDelegate:nil didEndSelector:NULL contextInfo:NULL];
}

- (void)elegir:(id)s
{
    NSOpenPanel *o = [NSOpenPanel openPanel];
    [o setCanChooseFiles:YES];
    [o setCanChooseDirectories:NO];
    [o setTreatsFilePackagesAsDirectories:NO];
    [o setAllowsMultipleSelection:NO];
    if ([o runModalForDirectory:@"/Applications" file:nil types:nil] == NSOKButton) {
        NSString *f = [[o filenames] objectAtIndex:0];
        if ([f hasSuffix:@".app"]) {
            NSString *ex = [[NSBundle bundleWithPath:f] executablePath];
            if (ex) f = ex;
        }
        [ruta setStringValue:f];
    }
}

- (void)terminar
{
    [NSApp endSheet:hoja];
    [hoja orderOut:nil];
}

- (void)cancelar:(id)s { [self terminar]; }

- (void)aceptar:(id)s
{
    NSString *r = [[ruta stringValue] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    NSString *dir = [[direccion stringValue] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    NSString *pu = [[puerto stringValue] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    NSMutableString *t = [NSMutableString stringWithString:[accion indexOfSelectedItem] == 1 ? @"denegar" : @"permitir"];

    if (![r hasPrefix:@"/"]) {
        NSRunAlertPanel(@"Falta el programa", @"Escribe la ruta completa del programa o elígelo con «Elegir…».",
                        @"Aceptar", nil, nil);
        return;
    }
    if ([tipo_destino indexOfSelectedItem] == 1 && ([dir length] || [pu length])) {
        NSString *d = [dir length] ? dir : @"*";
        if ([d rangeOfString:@":"].location != NSNotFound) {           /* IPv6: entre corchetes, la red fuera */
            NSRange b = [d rangeOfString:@"/"];
            d = b.location == NSNotFound ? [NSString stringWithFormat:@"[%@]", d]
                : [NSString stringWithFormat:@"[%@]%@", [d substringToIndex:b.location], [d substringFromIndex:b.location]];
        }
        [t appendFormat:@" %@%@", d, [pu length] ? [@":" stringByAppendingString:pu] : @""];
    }
    [t appendFormat:@" %@%@", r, [prefijo state] == NSOnState && ![r hasSuffix:@"*"] ? @"*" : @""];
    [self terminar];
    [dueno guardar:t indice:indice original:original];
}

@end

@implementation ReglasVentana

static NSTableColumn *columna(NSTableView *t, NSString *id, NSString *titulo, float ancho)
{
    NSTableColumn *c = [[[NSTableColumn alloc] initWithIdentifier:id] autorelease];
    [[c headerCell] setStringValue:titulo];
    [c setWidth:ancho];
    [c setEditable:NO];
    [t addTableColumn:c];
    return c;
}

- (id)initConApp:(Sentinel *)a
{
    NSScrollView *sv;
    NSView *v;
    NSTableColumn *c;
    if (!(self = [super init])) return nil;
    app = a;
    editor = [[EditorRegla alloc] initConDueno:self];
    ventana = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 760, 420)
                                          styleMask:NSTitledWindowMask | NSClosableWindowMask | NSResizableWindowMask
                                            backing:NSBackingStoreBuffered defer:NO];
    [ventana setTitle:@"Sentinel: reglas"];
    [ventana setReleasedWhenClosed:NO];
    [ventana setMinSize:NSMakeSize(560, 260)];
    [ventana setDelegate:self];
    v = [ventana contentView];

    [v addSubview:etiqueta(NSMakeRect(20, 390, 720, 18),
        @"Gana la primera regla que encaja. Lo que no tiene regla, se pregunta.", [NSFont systemFontOfSize:12])];
    [[[v subviews] lastObject] setAutoresizingMask:NSViewWidthSizable | NSViewMinYMargin];

    sv = [[[NSScrollView alloc] initWithFrame:NSMakeRect(20, 56, 720, 328)] autorelease];
    [sv setHasVerticalScroller:YES];
    [sv setBorderType:NSBezelBorder];
    [sv setAutoresizingMask:NSViewWidthSizable | NSViewHeightSizable];
    tabla = [[NSTableView alloc] initWithFrame:[[sv contentView] bounds]];
    c = columna(tabla, @"icono", @"", 20);
    [c setDataCell:[[[NSImageCell alloc] init] autorelease]];
    [c setResizingMask:NSTableColumnNoResizing];
    columna(tabla, @"accion", @"Acción", 80);
    columna(tabla, @"programa", @"Programa", 170);
    columna(tabla, @"destino", @"Destino", 170);
    columna(tabla, @"ruta", @"Ruta", 260);
    [tabla setRowHeight:18];
    [tabla setUsesAlternatingRowBackgroundColors:YES];
    [tabla setAllowsMultipleSelection:NO];
    [tabla setDataSource:self];
    [tabla setDelegate:self];
    [tabla setTarget:self];
    [tabla setDoubleAction:@selector(editar:)];
    [sv setDocumentView:tabla];
    [v addSubview:sv];

    [v addSubview:boton(NSMakeRect(14, 12, 110, 32), @"Añadir…", self, @selector(anadir:))];
    [v addSubview:(b_editar = boton(NSMakeRect(124, 12, 100, 32), @"Editar…", self, @selector(editar:)))];
    [v addSubview:(b_borrar = boton(NSMakeRect(224, 12, 100, 32), @"Eliminar", self, @selector(borrar:)))];
    [v addSubview:(b_subir = boton(NSMakeRect(344, 12, 90, 32), @"Subir", self, @selector(subir:)))];
    [v addSubview:(b_bajar = boton(NSMakeRect(434, 12, 90, 32), @"Bajar", self, @selector(bajar:)))];
    [ventana center];
    [self tableViewSelectionDidChange:nil];
    return self;
}

- (void)dealloc
{
    [ventana release];
    [tabla release];
    [filas release];
    [editor release];
    [super dealloc];
}

- (void)mostrar
{
    [self recargar];
    [NSApp activateIgnoringOtherApps:YES];
    [ventana makeKeyAndOrderFront:nil];
}

- (void)recargar
{
    [filas release];
    filas = [[app reglas] copy];
    [tabla reloadData];
    [self tableViewSelectionDidChange:nil];
}

- (void)windowWillClose:(NSNotification *)n { [app ventanaCerrada:self]; }

- (int)numberOfRowsInTableView:(NSTableView *)t { return (int)[filas count]; }

- (id)tableView:(NSTableView *)t objectValueForTableColumn:(NSTableColumn *)c row:(int)f
{
    NSString *a, *d, *r, *col = [c identifier];
    partes([filas objectAtIndex:(unsigned)f], &a, &d, &r);
    if ([col isEqualToString:@"icono"]) {
        NSImage *i = [[NSWorkspace sharedWorkspace] iconForFile:paquete_de(r)];
        [i setSize:NSMakeSize(16, 16)];
        return i;
    }
    if ([col isEqualToString:@"accion"]) {
        BOOL deniega = [a isEqualToString:@"denegar"];
        return [[[NSAttributedString alloc] initWithString:deniega ? @"Denegar" : @"Permitir"
            attributes:[NSDictionary dictionaryWithObject:deniega ? [NSColor colorWithCalibratedRed:0.75 green:0.05 blue:0.05 alpha:1]
                                                                  : [NSColor colorWithCalibratedRed:0.1 green:0.5 blue:0.1 alpha:1]
                                                   forKey:NSForegroundColorAttributeName]] autorelease];
    }
    if ([col isEqualToString:@"programa"]) return nombre_de(r);
    if ([col isEqualToString:@"destino"]) return destino_legible(d);
    return r;
}

- (void)tableViewSelectionDidChange:(NSNotification *)n
{
    int f = [tabla selectedRow];
    [b_editar setEnabled:f >= 0];
    [b_borrar setEnabled:f >= 0];
    [b_subir setEnabled:f > 0];
    [b_bajar setEnabled:f >= 0 && f + 1 < (int)[filas count]];
}

- (void)anadir:(id)s { [editor editar:nil indice:-1 sobre:ventana]; }

- (void)editar:(id)s
{
    int f = [tabla selectedRow];
    if (f >= 0) [editor editar:[filas objectAtIndex:(unsigned)f] indice:f sobre:ventana];
}

- (void)borrar:(id)s
{
    int f = [tabla selectedRow];
    NSString *t;
    if (f < 0) return;
    t = [filas objectAtIndex:(unsigned)f];
    if (NSRunAlertPanel(@"¿Eliminar esta regla?", @"%@\n\nSi el programa vuelve a conectarse, Sentinel preguntará otra vez.",
                        @"Eliminar", @"Cancelar", nil, t) != NSAlertDefaultReturn) return;
    [app enviar:[NSString stringWithFormat:@"BORRAR\t%d\t%@", f, t]];
    [app enviar:@"REGLAS"];
}

- (void)mover:(BOOL)arriba
{
    int f = [tabla selectedRow];
    if (f < 0) return;
    [app enviar:[NSString stringWithFormat:@"MOVER\t%d\t%@\t%@", f, [filas objectAtIndex:(unsigned)f], arriba ? @"arriba" : @"abajo"]];
    [app enviar:@"REGLAS"];
    [tabla selectRow:arriba ? f - 1 : f + 1 byExtendingSelection:NO];
}

- (void)subir:(id)s { [self mover:YES]; }
- (void)bajar:(id)s { [self mover:NO]; }

- (void)guardar:(NSString *)texto indice:(int)i original:(NSString *)orig
{
    if (i < 0) {
        /* Una regla nueva va arriba del todo, para que gane a las que ya había */
        [app enviar:[NSString stringWithFormat:@"ANADIR\t%d\t%@", 0, texto]];
    } else {
        [app enviar:[NSString stringWithFormat:@"CAMBIAR\t%d\t%@\t%@", i, orig, texto]];
    }
    [app enviar:@"REGLAS"];
}

@end

/* ---------- ajustes, y la bienvenida la primera vez ---------- */

@interface AjustesVentana : NSObject
{
    Sentinel *app;
    NSWindow *ventana;
    NSMatrix *sin_respuesta;
    NSButton *recordar, *apple, *instaladas, *al_iniciar;
    NSPopUpButton *alcance;
    BOOL bienvenida;
}
- (id)initConApp:(Sentinel *)a bienvenida:(BOOL)b;
- (void)mostrar;
@end

@implementation AjustesVentana

static NSButton *casilla(NSRect r, NSString *t)
{
    NSButton *b = [[[NSButton alloc] initWithFrame:r] autorelease];
    [b setButtonType:NSSwitchButton];
    [b setTitle:t];
    return b;
}

- (id)initConApp:(Sentinel *)a bienvenida:(BOOL)b
{
    NSView *v;
    NSButtonCell *proto;
    float y;
    NSUserDefaults *u = [NSUserDefaults standardUserDefaults];
    if (!(self = [super init])) return nil;
    app = a;
    bienvenida = b;
    ventana = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 520, b ? 430 : 330)
                                          styleMask:b ? NSTitledWindowMask : NSTitledWindowMask | NSClosableWindowMask
                                            backing:NSBackingStoreBuffered defer:NO];
    [ventana setTitle:b ? @"Bienvenido a Sentinel" : @"Sentinel: ajustes"];
    [ventana setReleasedWhenClosed:NO];
    [ventana setDelegate:self];
    v = [ventana contentView];
    y = b ? 430 : 330;

    if (b) {
        NSImageView *i = [[[NSImageView alloc] initWithFrame:NSMakeRect(20, y - 84, 64, 64)] autorelease];
        [i setImage:[NSApp applicationIconImage]];
        [v addSubview:i];
        [v addSubview:etiqueta(NSMakeRect(100, y - 44, 400, 22), @"Sentinel vigila las conexiones que salen", [NSFont boldSystemFontOfSize:15])];
        {
            NSTextField *t = etiqueta(NSMakeRect(100, y - 96, 400, 48),
                @"Cuando un programa sin regla quiera conectarse, te preguntará si lo permites. Antes de empezar, "
                @"elige cómo quieres que funcione. Podrás cambiarlo cuando quieras en «Ajustes…».", [NSFont systemFontOfSize:11]);
            [[t cell] setWraps:YES];
            [[t cell] setLineBreakMode:NSLineBreakByWordWrapping];
            [v addSubview:t];
        }
        y -= 110;
    }

    [v addSubview:etiqueta(NSMakeRect(20, y - 30, 480, 18), @"Si no contestas a un aviso en 55 segundos:", [NSFont boldSystemFontOfSize:12])];
    proto = [[[NSButtonCell alloc] init] autorelease];
    [proto setButtonType:NSRadioButton];
    sin_respuesta = [[[NSMatrix alloc] initWithFrame:NSMakeRect(36, y - 76, 460, 40) mode:NSRadioModeMatrix
                                           prototype:proto numberOfRows:2 numberOfColumns:1] autorelease];
    [sin_respuesta setCellSize:NSMakeSize(460, 20)];
    [[sin_respuesta cellAtRow:0 column:0] setTitle:@"Permitir esa vez (más cómodo: nada deja de funcionar si no estás)"];
    [[sin_respuesta cellAtRow:1 column:0] setTitle:@"Denegar esa vez (más seguro: nada sale sin tu permiso)"];
    [sin_respuesta selectCellAtRow:[a deniegaSinRespuesta] ? 1 : 0 column:0];
    [v addSubview:sin_respuesta];
    y -= 86;

    [v addSubview:etiqueta(NSMakeRect(20, y - 30, 480, 18), @"En el aviso:", [NSFont boldSystemFontOfSize:12])];
    recordar = casilla(NSMakeRect(34, y - 56, 200, 20), @"«Recordar» ya marcado,");
    [recordar setState:[u boolForKey:PREF_RECORDAR] ? NSOnState : NSOffState];
    [v addSubview:recordar];
    alcance = [[[NSPopUpButton alloc] initWithFrame:NSMakeRect(232, y - 60, 230, 26) pullsDown:NO] autorelease];
    [alcance addItemWithTitle:@"para cualquier destino"];
    [alcance addItemWithTitle:@"solo para este destino"];
    [alcance selectItemAtIndex:[u integerForKey:PREF_ALCANCE] == 1 ? 1 : 0];
    [v addSubview:alcance];
    y -= 66;

    [v addSubview:etiqueta(NSMakeRect(20, y - 30, 480, 18), @"Reglas:", [NSFont boldSystemFontOfSize:12])];
    apple = casilla(NSMakeRect(34, y - 56, 470, 20), @"Permitir siempre los programas del sistema de Apple (recomendado)");
    [apple setState:[[a reglas] firstObjectCommonWithArray:reglas_apple()] ? NSOnState : NSOffState];
    [v addSubview:apple];
    y -= 58;
    if (b) {
        instaladas = casilla(NSMakeRect(34, y - 24, 470, 20), @"Permitir las aplicaciones que ya están en la carpeta Aplicaciones");
        [v addSubview:instaladas];
        y -= 26;
    }
    al_iniciar = casilla(NSMakeRect(34, y - 24, 470, 20), @"Abrir Sentinel al iniciar la sesión");
    [al_iniciar setState:b || [a abreAlIniciar] ? NSOnState : NSOffState];
    [v addSubview:al_iniciar];

    if (b) {
        NSButton *e = boton(NSMakeRect(396, 12, 110, 32), @"Empezar", self, @selector(guardar:));
        [e setKeyEquivalent:@"\r"];
        [v addSubview:e];
    } else {
        NSButton *g = boton(NSMakeRect(406, 12, 100, 32), @"Guardar", self, @selector(guardar:));
        [g setKeyEquivalent:@"\r"];
        [v addSubview:g];
        [v addSubview:boton(NSMakeRect(306, 12, 100, 32), @"Cancelar", self, @selector(cancelar:))];
    }
    [ventana center];
    return self;
}

- (void)dealloc
{
    [ventana release];
    [super dealloc];
}

- (void)mostrar
{
    [NSApp activateIgnoringOtherApps:YES];
    [ventana makeKeyAndOrderFront:nil];
}

- (void)windowWillClose:(NSNotification *)n { [app ventanaCerrada:self]; }
- (void)cancelar:(id)s { [ventana close]; }

/* Ejecutables de las apps de /Applications (y de sus carpetas, un nivel: Utilidades, Adobe…) */
static void buscar_apps(NSString *dir, int nivel, NSMutableArray *salida)
{
    NSArray *d = [[NSFileManager defaultManager] directoryContentsAtPath:dir];
    unsigned i;
    for (i = 0; i < [d count]; i++) {
        NSString *n = [d objectAtIndex:i], *p = [dir stringByAppendingPathComponent:n];
        BOOL es_dir;
        if ([n hasPrefix:@"."]) continue;
        if ([n hasSuffix:@".app"]) {
            NSString *ex = [[NSBundle bundleWithPath:p] executablePath];
            if (ex) [salida addObject:ex];
        } else if (nivel < 2 && [[NSFileManager defaultManager] fileExistsAtPath:p isDirectory:&es_dir] && es_dir) {
            buscar_apps(p, nivel + 1, salida);
        }
    }
}

- (void)guardar:(id)s
{
    NSUserDefaults *u = [NSUserDefaults standardUserDefaults];
    NSArray *actuales = [app reglas], *ap = reglas_apple();
    int i;

    [app enviar:[NSString stringWithFormat:@"AJUSTE\tsin_respuesta\t%@", [sin_respuesta selectedRow] == 1 ? @"denegar" : @"permitir"]];
    [u setBool:[recordar state] == NSOnState forKey:PREF_RECORDAR];
    [u setInteger:[alcance indexOfSelectedItem] forKey:PREF_ALCANCE];
    [u synchronize];

    if ([apple state] == NSOnState) {
        /* Las que falten, arriba del todo y en su orden */
        for (i = (int)[ap count] - 1; i >= 0; i--)
            if (![actuales containsObject:[ap objectAtIndex:(unsigned)i]])
                [app enviar:[NSString stringWithFormat:@"ANADIR\t0\t%@", [ap objectAtIndex:(unsigned)i]]];
    } else {
        /* De abajo arriba, para que los números de las que quedan no cambien */
        for (i = (int)[actuales count] - 1; i >= 0; i--)
            if ([ap containsObject:[actuales objectAtIndex:(unsigned)i]])
                [app enviar:[NSString stringWithFormat:@"BORRAR\t%d\t%@", i, [actuales objectAtIndex:(unsigned)i]]];
    }
    if (instaladas && [instaladas state] == NSOnState) {
        NSMutableArray *apps = [NSMutableArray array];
        NSMutableString *todas = [NSMutableString string];
        unsigned k;
        buscar_apps(@"/Applications", 1, apps);
        for (k = 0; k < [actuales count]; k++) [todas appendFormat:@"%@\n", [actuales objectAtIndex:k]];
        for (k = 0; k < [apps count]; k++) {
            NSString *ex = [apps objectAtIndex:k];
            if ([ex rangeOfCharacterFromSet:[NSCharacterSet controlCharacterSet]].location != NSNotFound) continue;
            if ([todas rangeOfString:[@" " stringByAppendingString:ex]].location != NSNotFound) continue;   /* ya tiene regla */
            [app enviar:[NSString stringWithFormat:@"ANADIR\t-1\t%@", [@"permitir " stringByAppendingString:ex]]];
        }
    }
    [app ponerAbreAlIniciar:[al_iniciar state] == NSOnState];
    if (bienvenida) [app enviar:@"AJUSTE\tconfigurado\tsi"];
    [app enviar:@"REGLAS"];
    [ventana close];
}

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
    lista = [[NSMutableArray alloc] init];
    [self menuEdicion];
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
    [self opcion:@"Reglas…" accion:@selector(verReglas:)];
    [self opcion:@"Ajustes…" accion:@selector(verAjustes:)];
    [self opcion:@"Ver registro" accion:@selector(verRegistro:)];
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
    if (a == @selector(verReglas:) || a == @selector(verAjustes:)) return conectado && reglas != nil;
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
    bienvenida_vista = NO;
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
    [[v_reglas valueForKey:@"ventana"] close];
    [[v_ajustes valueForKey:@"ventana"] close];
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
        [self enviar:@"REGLAS"];
    } else if ([que isEqualToString:@"AJUSTES"] && n >= 3) {
        configurado = [[c objectAtIndex:1] isEqualToString:@"si"];
        deniega_sin_respuesta = [[c objectAtIndex:2] isEqualToString:@"denegar"];
    } else if ([que isEqualToString:@"REGLAS_INICIO"]) {
        [llegando release];
        llegando = [[NSMutableArray alloc] init];
    } else if ([que isEqualToString:@"REGLA"] && n >= 2) {
        [llegando addObject:[[c subarrayWithRange:NSMakeRange(1, n - 1)] componentsJoinedByString:@"\t"]];
    } else if ([que isEqualToString:@"REGLAS_FIN"]) {
        if (llegando) [lista setArray:llegando];
        [llegando release];
        llegando = nil;
        [v_reglas recargar];
        if (!configurado && !bienvenida_vista && reglas) {          /* la primera vez: la bienvenida */
            bienvenida_vista = YES;
            [v_ajustes release];
            v_ajustes = [[AjustesVentana alloc] initConApp:self bienvenida:YES];
            [v_ajustes mostrar];
        }
    } else if ([que isEqualToString:@"ERROR"] && n >= 2) {
        NSRunAlertPanel(@"Sentinel", @"%@", @"Aceptar", nil, nil, [c objectAtIndex:1]);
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
- (void)verReglas:(id)s
{
    if (!v_reglas) v_reglas = [[ReglasVentana alloc] initConApp:self];
    [self enviar:@"REGLAS"];
    [v_reglas mostrar];
}

- (void)verAjustes:(id)s
{
    if (!v_ajustes) v_ajustes = [[AjustesVentana alloc] initConApp:self bienvenida:NO];
    [v_ajustes mostrar];
}

/* Al cerrarse, la ventana de ajustes se rehace la próxima vez (para que enseñe los valores de ese momento) */
- (void)ventanaCerrada:(id)v
{
    if (v == v_ajustes) { [v_ajustes autorelease]; v_ajustes = nil; }
}

- (NSArray *)reglas { return lista; }
- (BOOL)deniegaSinRespuesta { return deniega_sin_respuesta; }

/* Abrir al iniciar sesión: los «ítems de inicio» de la persona (loginwindow), que valen en Tiger y en Leopard */
- (NSMutableArray *)itemsDeInicio
{
    CFPropertyListRef v;
    NSMutableArray *a;
    CFPreferencesAppSynchronize(CFSTR("loginwindow"));
    v = CFPreferencesCopyValue(CFSTR("AutoLaunchedApplicationDictionary"), CFSTR("loginwindow"),
                               kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
    a = v && CFGetTypeID(v) == CFArrayGetTypeID() ? [[(NSArray *)v mutableCopy] autorelease] : [NSMutableArray array];
    if (v) CFRelease(v);
    return a;
}

- (BOOL)esNuestro:(id)d
{
    NSString *p = [d isKindOfClass:[NSDictionary class]] ? [d objectForKey:@"Path"] : nil;
    return [p isKindOfClass:[NSString class]] && [[p lastPathComponent] isEqualToString:@"Sentinel.app"];
}

- (BOOL)abreAlIniciar
{
    NSArray *a = [self itemsDeInicio];
    unsigned i;
    for (i = 0; i < [a count]; i++) if ([self esNuestro:[a objectAtIndex:i]]) return YES;
    return NO;
}

- (void)ponerAbreAlIniciar:(BOOL)si
{
    NSMutableArray *a = [self itemsDeInicio];
    int i;
    for (i = (int)[a count] - 1; i >= 0; i--) if ([self esNuestro:[a objectAtIndex:(unsigned)i]]) [a removeObjectAtIndex:(unsigned)i];
    if (si) [a addObject:[NSDictionary dictionaryWithObjectsAndKeys:[[NSBundle mainBundle] bundlePath], @"Path",
                                                                     [NSNumber numberWithBool:NO], @"Hide", nil]];
    CFPreferencesSetValue(CFSTR("AutoLaunchedApplicationDictionary"), (CFArrayRef)a, CFSTR("loginwindow"),
                          kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
    CFPreferencesAppSynchronize(CFSTR("loginwindow"));
}

/* Sin menú principal no funcionan Cmd-C, Cmd-V… en los campos de texto: uno mínimo, que no se ve (LSUIElement) */
- (void)menuEdicion
{
    NSMenu *principal = [[[NSMenu alloc] initWithTitle:@""] autorelease], *ed = [[[NSMenu alloc] initWithTitle:@"Edición"] autorelease];
    NSMenuItem *m = [[[NSMenuItem alloc] initWithTitle:@"Edición" action:NULL keyEquivalent:@""] autorelease];
    [ed addItemWithTitle:@"Deshacer" action:@selector(undo:) keyEquivalent:@"z"];
    [ed addItemWithTitle:@"Cortar" action:@selector(cut:) keyEquivalent:@"x"];
    [ed addItemWithTitle:@"Copiar" action:@selector(copy:) keyEquivalent:@"c"];
    [ed addItemWithTitle:@"Pegar" action:@selector(paste:) keyEquivalent:@"v"];
    [ed addItemWithTitle:@"Seleccionar todo" action:@selector(selectAll:) keyEquivalent:@"a"];
    [ed addItemWithTitle:@"Cerrar ventana" action:@selector(performClose:) keyEquivalent:@"w"];
    [m setSubmenu:ed];
    [principal addItem:m];
    [NSApp setMainMenu:principal];
}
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
