/* RatonG5.prefPane — panel de Preferencias del Sistema (Cocoa, 32 bits, Mac OS X 10.5).
 * La interfaz se construye en código (sin nib). Guarda en el dominio net.softmac.ratong5 y avisa al agente. */

#import <PreferencePanes/PreferencePanes.h>
#import <ApplicationServices/ApplicationServices.h>
#include "../comun/ajustes.h"
#include <sys/sysctl.h>
#include <unistd.h>
#include <signal.h>

#define S(x) [NSString stringWithUTF8String:(x)]
#define NBOT (RG5_BOTON_ULTIMO + 1)

/* Botón que, al pulsarlo, graba el siguiente atajo de teclado */
@interface RG5Grabador : NSButton {
    BOOL grabando;
    id avisar; SEL alGrabar;
}
- (void)prepararCon:(id)objetivo accion:(SEL)a;
@end

@implementation RG5Grabador
- (void)prepararCon:(id)objetivo accion:(SEL)a {
    avisar = objetivo; alGrabar = a;
    [self setTarget:self]; [self setAction:@selector(empezar:)];
}
- (BOOL)acceptsFirstResponder { return YES; }
- (void)empezar:(id)s {
    (void)s;
    grabando = YES;
    [self setTitle:@"Pulsa el atajo…"];
    [[self window] makeFirstResponder:self];
}
- (void)keyDown:(NSEvent *)e {
    if (!grabando) { [super keyDown:e]; return; }
    grabando = NO;
    [avisar performSelector:alGrabar withObject:e];
}
- (BOOL)performKeyEquivalent:(NSEvent *)e {
    if (grabando && [e type] == NSKeyDown) { [self keyDown:e]; return YES; }
    return [super performKeyEquivalent:e];
}
- (BOOL)resignFirstResponder { grabando = NO; [avisar performSelector:alGrabar withObject:nil]; return YES; }
@end

@interface RatonG5Pane : NSPreferencePane {
    NSButton *invertirV, *invertirH, *controlarPuntero, *sinAceleracion;
    NSPopUpButton *modo;
    NSSlider *lineas, *pixeles, *duracion, *velocidad;
    NSTextField *txtLineas, *txtPixeles, *txtDuracion, *txtVelocidad, *estado;
    NSButton *curva;
    NSSlider *cSens, *cAcel, *cUmbral, *cExp, *cTope;
    NSTextField *tSens, *tAcel, *tUmbral, *tExp, *tTope;
    NSButton *guardarBtn, *restablecer;
    NSTextField *aviso;
    NSTimer *cuenta;
    int quedan;
    NSDictionary *guardado;   /* ajustes del puntero guardados (los que confirma el agente) */
    NSAlert *hoja;            /* «¿Guardar los cambios?» al salir del panel */
    BOOL respondio;
    NSPopUpButton *accion[NBOT];
    RG5Grabador *grabador[NBOT];
    NSButton *elegirApp[NBOT];
    NSTextField *detalle[NBOT];
}
- (void)preguntarAgente;
- (void)refrescarTextos;
- (void)cambio:(id)sender;
- (void)cargarValores;
- (void)ocultarPrueba;
- (void)fotoGuardada;
- (void)guardarCambios:(id)s;
- (void)avisar;
- (BOOL)agenteEnMarcha;
- (void)restablecer:(id)s;
@end

@implementation RatonG5Pane

/* ---------- ajustes ---------- */

- (id)valor:(const char *)clave {
    return [(id)CFPreferencesCopyAppValue((CFStringRef)S(clave), CFSTR(RG5_DOMINIO)) autorelease];
}
- (BOOL)bool:(const char *)clave def:(BOOL)def {
    id v = [self valor:clave]; return v ? [v boolValue] : def;
}
- (double)real:(const char *)clave def:(double)def {
    id v = [self valor:clave]; return v ? [v doubleValue] : def;
}
- (void)guardar:(const char *)clave valor:(id)v {
    CFPreferencesSetAppValue((CFStringRef)S(clave), (CFPropertyListRef)v, CFSTR(RG5_DOMINIO));
}

/* ---------- construcción de la vista ---------- */

- (NSTextField *)etiqueta:(NSString *)t en:(NSRect)r {
    NSTextField *f = [[[NSTextField alloc] initWithFrame:r] autorelease];
    [f setStringValue:t]; [f setBezeled:NO]; [f setEditable:NO]; [f setSelectable:NO]; [f setDrawsBackground:NO];
    [[self mainView] addSubview:f];
    return f;
}
- (NSButton *)casilla:(NSString *)t en:(NSRect)r {
    NSButton *b = [[[NSButton alloc] initWithFrame:r] autorelease];
    [b setButtonType:NSSwitchButton]; [b setTitle:t];
    [b setTarget:self]; [b setAction:@selector(cambio:)];
    [[self mainView] addSubview:b];
    return b;
}
- (NSSlider *)deslizador:(NSRect)r min:(double)a max:(double)b {
    NSSlider *s = [[[NSSlider alloc] initWithFrame:r] autorelease];
    [s setMinValue:a]; [s setMaxValue:b]; [s setContinuous:YES];
    [s setTarget:self]; [s setAction:@selector(cambio:)];
    [[self mainView] addSubview:s];
    return s;
}

- (NSView *)loadMainView {
    NSView *v = [[[NSView alloc] initWithFrame:NSMakeRect(0, 0, 595, 800)] autorelease];
    [self setMainView:v];
    float y = 760;

    NSTextField *t = [self etiqueta:@"Rueda" en:NSMakeRect(20, y, 300, 20)];
    [t setFont:[NSFont boldSystemFontOfSize:13]];
    y -= 28;
    invertirV = [self casilla:@"Invertir el sentido vertical (como en los Mac actuales)" en:NSMakeRect(36, y, 520, 20)];
    y -= 24;
    invertirH = [self casilla:@"Invertir el sentido horizontal" en:NSMakeRect(36, y, 520, 20)];
    y -= 34;
    [self etiqueta:@"Desplazamiento:" en:NSMakeRect(36, y + 2, 110, 20)];
    modo = [[[NSPopUpButton alloc] initWithFrame:NSMakeRect(150, y - 2, 200, 26) pullsDown:NO] autorelease];
    [modo addItemsWithTitles:[NSArray arrayWithObjects:@"Del sistema", @"Por líneas", @"Suave", nil]];
    [modo setTarget:self]; [modo setAction:@selector(cambio:)];
    [v addSubview:modo];
    y -= 32;
    [self etiqueta:@"Líneas por paso:" en:NSMakeRect(56, y, 130, 20)];
    lineas = [self deslizador:NSMakeRect(190, y, 280, 22) min:1 max:12];
    txtLineas = [self etiqueta:@"" en:NSMakeRect(480, y, 90, 20)];
    y -= 28;
    [self etiqueta:@"Suave, distancia:" en:NSMakeRect(56, y, 130, 20)];
    pixeles = [self deslizador:NSMakeRect(190, y, 280, 22) min:10 max:200];
    txtPixeles = [self etiqueta:@"" en:NSMakeRect(480, y, 90, 20)];
    y -= 28;
    [self etiqueta:@"Suave, duración:" en:NSMakeRect(56, y, 130, 20)];
    duracion = [self deslizador:NSMakeRect(190, y, 280, 22) min:60 max:500];
    txtDuracion = [self etiqueta:@"" en:NSMakeRect(480, y, 90, 20)];

    y -= 40;
    t = [self etiqueta:@"Puntero" en:NSMakeRect(20, y, 300, 20)];
    [t setFont:[NSFont boldSystemFontOfSize:13]];
    y -= 28;
    controlarPuntero = [self casilla:@"Ajustar el puntero desde aquí (si no, manda el panel Teclado y ratón)" en:NSMakeRect(36, y, 540, 20)];
    y -= 30;
    [self etiqueta:@"Velocidad:" en:NSMakeRect(56, y, 130, 20)];
    velocidad = [self deslizador:NSMakeRect(190, y, 280, 22) min:0.2 max:6];
    txtVelocidad = [self etiqueta:@"" en:NSMakeRect(480, y, 100, 20)];
    y -= 26;
    sinAceleracion = [self casilla:@"Sin aceleración (movimiento lineal)" en:NSMakeRect(186, y, 360, 20)];
    y -= 30;
    curva = [self casilla:@"Curva propia (sustituye a la velocidad y la aceleración del sistema)" en:NSMakeRect(36, y, 540, 20)];
    NSString *nomC[5] = { @"Sensibilidad:", @"Aceleración:", @"Umbral:", @"Exponente:", @"Tope:" };
    double minC[5] = { 0.2, 0, 0, 1, 1 }, maxC[5] = { 4, 2, 10, 3, 10 };
    NSSlider **desl[5] = { &cSens, &cAcel, &cUmbral, &cExp, &cTope };
    NSTextField **txt[5] = { &tSens, &tAcel, &tUmbral, &tExp, &tTope };
    int c;
    for (c = 0; c < 5; c++) {
        y -= 26;
        [self etiqueta:nomC[c] en:NSMakeRect(56, y, 130, 20)];
        *desl[c] = [self deslizador:NSMakeRect(190, y, 280, 22) min:minC[c] max:maxC[c]];
        *txt[c] = [self etiqueta:@"" en:NSMakeRect(480, y, 110, 20)];
    }

    y -= 40;
    t = [self etiqueta:@"Botones" en:NSMakeRect(20, y, 300, 20)];
    [t setFont:[NSFont boldSystemFontOfSize:13]];
    NSArray *nombres = [NSArray arrayWithObjects:@"", @"Derecho:", @"Central (rueda):", @"Botón 4:", @"Botón 5:", nil];
    /* orden en el menú → número de acción (tag); «-» es un separador */
    static const int orden[] = { RG5_ACC_NORMAL, -1, RG5_ACC_CLIC_IZQ, RG5_ACC_CLIC_DER, RG5_ACC_CLIC_CENTRAL,
        RG5_ACC_DOBLE_CLIC, -1, RG5_ACC_ATRAS, RG5_ACC_ADELANTE, -1, RG5_ACC_EXPOSE_TODAS, RG5_ACC_EXPOSE_APP,
        RG5_ACC_ESCRITORIO, RG5_ACC_DASHBOARD, -1, RG5_ACC_ATAJO, RG5_ACC_ABRIR_APP };
    NSArray *acciones = [NSArray arrayWithObjects:@"Normal", @"Clic izquierdo", @"Clic derecho", @"Clic central",
                         @"Atrás (Cmd-←)", @"Adelante (Cmd-→)", @"Exposé: todas las ventanas",
                         @"Exposé: ventanas de la aplicación", @"Mostrar el escritorio", @"Dashboard",
                         @"Atajo de teclado", @"Abrir una aplicación", @"Doble clic", nil];
    int b;
    for (b = RG5_BOTON_PRIMERO; b <= RG5_BOTON_ULTIMO; b++) {
        y -= 32;
        [self etiqueta:[nombres objectAtIndex:b] en:NSMakeRect(36, y + 2, 110, 20)];
        accion[b] = [[[NSPopUpButton alloc] initWithFrame:NSMakeRect(150, y - 2, 230, 26) pullsDown:NO] autorelease];
        unsigned i;
        for (i = 0; i < sizeof(orden) / sizeof(orden[0]); i++) {
            if (orden[i] < 0) { [[accion[b] menu] addItem:[NSMenuItem separatorItem]]; continue; }
            [accion[b] addItemWithTitle:[acciones objectAtIndex:orden[i]]];
            [[accion[b] lastItem] setTag:orden[i]];
        }
        [accion[b] setTag:b]; [accion[b] setTarget:self]; [accion[b] setAction:@selector(cambio:)];
        [v addSubview:accion[b]];
        grabador[b] = [[[RG5Grabador alloc] initWithFrame:NSMakeRect(386, y - 2, 120, 28)] autorelease];
        [grabador[b] setBezelStyle:NSRoundedBezelStyle]; [grabador[b] setTitle:@"Grabar atajo"];
        [grabador[b] setTag:b]; [grabador[b] prepararCon:self accion:@selector(atajoGrabado:)];
        [v addSubview:grabador[b]];
        elegirApp[b] = [[[NSButton alloc] initWithFrame:NSMakeRect(386, y - 2, 120, 28)] autorelease];
        [elegirApp[b] setBezelStyle:NSRoundedBezelStyle]; [elegirApp[b] setTitle:@"Elegir…"];
        [elegirApp[b] setTag:b]; [elegirApp[b] setTarget:self]; [elegirApp[b] setAction:@selector(elegir:)];
        [v addSubview:elegirApp[b]];
        detalle[b] = [self etiqueta:@"" en:NSMakeRect(508, y + 2, 85, 20)];
        [detalle[b] setFont:[NSFont systemFontOfSize:11]];
    }

    NSTextField *em = [self etiqueta:@"Sin ratón: ⌃ Ctrl + ⌥ Opción + ⌘ Cmd + ⇧ Mayúsculas a la vez quitan la curva y el control del puntero."
                                  en:NSMakeRect(20, 84, 420, 30)];
    [em setFont:[NSFont systemFontOfSize:11]];
    restablecer = [[[NSButton alloc] initWithFrame:NSMakeRect(440, 84, 145, 30)] autorelease];
    [restablecer setBezelStyle:NSRoundedBezelStyle]; [restablecer setTitle:@"Restablecer puntero"];
    [restablecer setTarget:self]; [restablecer setAction:@selector(restablecer:)];
    [v addSubview:restablecer];
    aviso = [self etiqueta:@"" en:NSMakeRect(20, 40, 420, 34)];
    [aviso setTextColor:[NSColor redColor]]; [aviso setHidden:YES];
    /* sin tecla Retorno a propósito: guardar con un clic demuestra que el ratón se puede usar */
    guardarBtn = [[[NSButton alloc] initWithFrame:NSMakeRect(440, 40, 145, 30)] autorelease];
    [guardarBtn setBezelStyle:NSRoundedBezelStyle]; [guardarBtn setTitle:@"Guardar"];
    [guardarBtn setTarget:self]; [guardarBtn setAction:@selector(guardarCambios:)];
    [guardarBtn setEnabled:NO];
    [v addSubview:guardarBtn];
    estado = [self etiqueta:@"" en:NSMakeRect(20, 8, 450, 20)];
    [estado setFont:[NSFont systemFontOfSize:11]];
    NSButton *quitar = [[[NSButton alloc] initWithFrame:NSMakeRect(475, 4, 110, 26)] autorelease];
    [quitar setBezelStyle:NSRoundedBezelStyle]; [quitar setTitle:@"Desinstalar…"];
    [[quitar cell] setControlSize:NSSmallControlSize]; [quitar setFont:[NSFont systemFontOfSize:11]];
    [quitar setTarget:self]; [quitar setAction:@selector(desinstalar:)];
    [v addSubview:quitar];
    [estado setTextColor:[NSColor darkGrayColor]];
    /* Al sustituir loadMainView, NSPreferencePane ya no llama a mainViewDidLoad: hay que llamarlo aquí
       (sin esto no se cargaban los valores ni se escuchaba al agente) */
    [self mainViewDidLoad];
    return v;
}

/* ---------- estado ---------- */

- (void)refrescarTextos {
    [txtLineas setStringValue:[NSString stringWithFormat:@"%.0f", [lineas doubleValue]]];
    [txtPixeles setStringValue:[NSString stringWithFormat:@"%.0f px", [pixeles doubleValue]]];
    [txtDuracion setStringValue:[NSString stringWithFormat:@"%.0f ms", [duracion doubleValue]]];
    [txtVelocidad setStringValue:[NSString stringWithFormat:@"%.2f%@", [velocidad doubleValue],
                                  [velocidad doubleValue] > 3.0 ? @" (más que Apple)" : @""]];
    int m = [modo indexOfSelectedItem];
    [lineas setEnabled:m == RG5_RUEDA_LINEAS];
    [pixeles setEnabled:m == RG5_RUEDA_SUAVE];
    [duracion setEnabled:m == RG5_RUEDA_SUAVE];
    BOOL p = [controlarPuntero state] == NSOnState;
    BOOL cv = [curva state] == NSOnState;
    [sinAceleracion setEnabled:p && !cv];
    [velocidad setEnabled:p && !cv && [sinAceleracion state] != NSOnState];
    [cSens setEnabled:cv]; [cAcel setEnabled:cv]; [cUmbral setEnabled:cv]; [cExp setEnabled:cv]; [cTope setEnabled:cv];
    [tSens setStringValue:[NSString stringWithFormat:@"× %.2f", [cSens doubleValue]]];
    [tAcel setStringValue:[NSString stringWithFormat:@"%.2f", [cAcel doubleValue]]];
    [tUmbral setStringValue:[NSString stringWithFormat:@"%.1f cuentas", [cUmbral doubleValue]]];
    [tExp setStringValue:[NSString stringWithFormat:@"%.2f", [cExp doubleValue]]];
    [tTope setStringValue:[NSString stringWithFormat:@"× %.1f máx.", [cTope doubleValue]]];
    int b; char k[64];
    for (b = RG5_BOTON_PRIMERO; b <= RG5_BOTON_ULTIMO; b++) {
        int a = [[accion[b] selectedItem] tag];
        [grabador[b] setHidden:a != RG5_ACC_ATAJO];
        [elegirApp[b] setHidden:a != RG5_ACC_ABRIR_APP];
        NSString *d = @"";
        if (a == RG5_ACC_ATAJO) {
            d = [self valor:rg5ClaveBoton(k, b, RG5_BOTON_TEXTO)];
            [grabador[b] setTitle:d ? d : @"Grabar atajo"];
            d = @"";
        } else if (a == RG5_ACC_ABRIR_APP) {
            NSString *r = [self valor:rg5ClaveBoton(k, b, RG5_BOTON_APP)];
            d = r ? [[r lastPathComponent] stringByDeletingPathExtension] : @"(ninguna)";
        }
        [detalle[b] setStringValue:d];
    }
}

/* ---------- atajos y aplicaciones ---------- */

- (void)atajoGrabado:(NSEvent *)e {
    RG5Grabador *g = (RG5Grabador *)[[[self mainView] window] firstResponder];
    int b = [g isKindOfClass:[RG5Grabador class]] ? [g tag] : 0;
    if (e && b) {
        unsigned m = [e modifierFlags];
        NSMutableString *txt = [NSMutableString string];
        if (m & NSControlKeyMask)   [txt appendString:@"⌃"];
        if (m & NSAlternateKeyMask) [txt appendString:@"⌥"];
        if (m & NSShiftKeyMask)     [txt appendString:@"⇧"];
        if (m & NSCommandKeyMask)   [txt appendString:@"⌘"];
        NSString *c = [[e charactersIgnoringModifiers] uppercaseString];
        unichar u = [c length] ? [c characterAtIndex:0] : 0;
        if (u >= 0xF700 || u < 0x20) c = [NSString stringWithFormat:@"tecla %d", [e keyCode]];
        [txt appendString:c];
        char k[64];
        [self guardar:rg5ClaveBoton(k, b, RG5_BOTON_TECLA) valor:[NSNumber numberWithInt:[e keyCode]]];
        /* NSCommandKeyMask y compañía tienen los mismos bits que kCGEventFlagMask* */
        [self guardar:rg5ClaveBoton(k, b, RG5_BOTON_MODS) valor:[NSNumber numberWithUnsignedInt:
             m & (NSControlKeyMask | NSAlternateKeyMask | NSShiftKeyMask | NSCommandKeyMask)]];
        [self guardar:rg5ClaveBoton(k, b, RG5_BOTON_TEXTO) valor:txt];
        [[[self mainView] window] makeFirstResponder:nil];
        [self cambio:nil];
    } else {
        [self refrescarTextos];
    }
}

- (void)elegir:(id)sender {
    int b = [sender tag];
    NSOpenPanel *o = [NSOpenPanel openPanel];
    [o setCanChooseDirectories:NO]; [o setAllowsMultipleSelection:NO];
    if ([o runModalForDirectory:@"/Applications" file:nil types:[NSArray arrayWithObject:@"app"]] == NSOKButton) {
        char k[64];
        [self guardar:rg5ClaveBoton(k, b, RG5_BOTON_APP) valor:[[o filenames] objectAtIndex:0]];
        [self cambio:nil];
    }
}

- (void)mainViewDidLoad {
    [self cargarValores];
    [self fotoGuardada];
    NSDistributedNotificationCenter *dc = [NSDistributedNotificationCenter defaultCenter];
    [dc addObserver:self selector:@selector(pong:) name:S(RG5_AVISO_PONG) object:nil];
    [dc addObserver:self selector:@selector(deshecho:) name:S(RG5_AVISO_DESHECHO) object:nil];
}

/* ---------- red de seguridad del puntero ----------
 * Los cambios del puntero se aplican al momento pero quedan «a prueba»: el panel lleva la cuenta atrás y el
 * botón Guardar; el agente, por su cuenta, los deshace a los 15 s si nadie los guarda (aunque el panel se cierre). */

static const char *clavesPuntero[] = { RG5_CONTROLAR_PUNTERO, RG5_VELOCIDAD, RG5_SIN_ACELERACION, RG5_CURVA,
    RG5_CURVA_SENS, RG5_CURVA_ACEL, RG5_CURVA_UMBRAL, RG5_CURVA_EXP, RG5_CURVA_TOPE };
#define NPUNTERO (sizeof(clavesPuntero) / sizeof(clavesPuntero[0]))

- (NSDictionary *)punteroEnPrefs {
    CFPreferencesAppSynchronize(CFSTR(RG5_DOMINIO));
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    unsigned i;
    for (i = 0; i < NPUNTERO; i++) {
        id v = [self valor:clavesPuntero[i]];
        [d setObject:v ? v : (id)[NSNull null] forKey:S(clavesPuntero[i])];
    }
    return d;
}
- (void)fotoGuardada { [guardado release]; guardado = [[self punteroEnPrefs] retain]; }
- (BOOL)hayCambiosSinGuardar { return guardado && ![[self punteroEnPrefs] isEqual:guardado]; }

/* ¿Está el agente en marcha para este usuario? (por si no contesta a los avisos) */
- (pid_t)pidAgente {
    int mib[4] = { CTL_KERN, KERN_PROC, KERN_PROC_UID, (int)getuid() };
    size_t n = 0; pid_t pid = 0; unsigned i;
    if (sysctl(mib, 4, NULL, &n, NULL, 0) != 0) return 0;
    n += 16 * sizeof(struct kinfo_proc);
    struct kinfo_proc *p = malloc(n);
    if (!p) return 0;
    if (sysctl(mib, 4, p, &n, NULL, 0) == 0)
        for (i = 0; i < n / sizeof(struct kinfo_proc); i++)
            if (strncmp(p[i].kp_proc.p_comm, "RatonG5Agent", MAXCOMLEN) == 0) pid = p[i].kp_proc.p_pid;
    free(p);
    return pid;
}
- (BOOL)agenteEnMarcha { return [self pidAgente] != 0; }

- (void)tic:(NSTimer *)t {
    (void)t;
    if (--quedan > 0) {
        [aviso setStringValue:[NSString stringWithFormat:
            @"Cambios del puntero a prueba: pulsa «Guardar» con el ratón o se deshacen en %d s.", quedan]];
        return;
    }
    [cuenta invalidate]; cuenta = nil;
    [aviso setStringValue:@"Deshaciendo los cambios del puntero…"];
    if (hoja) [NSApp endSheet:[hoja window] returnCode:NSAlertFirstButtonReturn];   /* = Descartar */
    [self performSelector:@selector(trasDeshacer) withObject:nil afterDelay:1.0];
}
- (void)empezarPrueba {
    quedan = RG5_SEGUNDOS_PRUEBA + 1;
    [aviso setHidden:NO]; [guardarBtn setEnabled:YES];
    [cuenta invalidate];
    cuenta = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(tic:) userInfo:nil repeats:YES];
    [self tic:nil];
}
- (void)ocultarPrueba {
    [cuenta invalidate]; cuenta = nil;
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(trasDeshacer) object:nil];
    [aviso setHidden:YES]; [guardarBtn setEnabled:NO];
}
/* Vuelve a escribir los ajustes guardados (descartar, o deshacer si el agente no está) */
- (void)volverALoGuardado {
    unsigned i;
    for (i = 0; i < NPUNTERO; i++) {
        id v = [guardado objectForKey:S(clavesPuntero[i])];
        [self guardar:clavesPuntero[i] valor:(v == [NSNull null]) ? nil : v];
    }
    CFPreferencesAppSynchronize(CFSTR(RG5_DOMINIO));
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(avisar) object:nil];
    [self avisar];
    [self cargarValores];
    [self ocultarPrueba];
}
/* Fin de la cuenta atrás: el agente ya debería haberlo deshecho; si no está en marcha, lo hace el panel */
- (void)trasDeshacer {
    if ([self hayCambiosSinGuardar]) {
        if ([self agenteEnMarcha]) [self fotoGuardada];   /* lo que haya dejado el agente (p. ej. emergencia) */
        else { [self volverALoGuardado]; [estado setStringValue:@"Cambios del puntero deshechos."]; return; }
    }
    [self cargarValores];
    [self ocultarPrueba];
    [estado setStringValue:@"Cambios del puntero deshechos."];
}
- (void)guardarCambios:(id)s {
    (void)s;
    if (hoja) return;
    [self cambio:self];   /* lo que se ve en el panel es lo que se guarda */
    [[NSDistributedNotificationCenter defaultCenter] postNotificationName:S(RG5_AVISO_CONFIRMAR) object:nil
                                                                 userInfo:nil deliverImmediately:YES];
    [self fotoGuardada];
    [self ocultarPrueba];
    [estado setStringValue:@"Cambios del puntero guardados."];
}
- (void)restablecer:(id)s {
    (void)s;
    [controlarPuntero setState:NSOffState]; [curva setState:NSOffState];
    [self cambio:nil];
    [self guardarCambios:nil];
    [estado setStringValue:@"Puntero restablecido: manda otra vez el panel Teclado y ratón."];
}
/* El agente deshizo los cambios (fin de la prueba o teclas de emergencia) */
- (void)deshecho:(NSNotification *)n {
    (void)n;
    [self cargarValores];
    [self fotoGuardada];
    [self ocultarPrueba];
    [estado setStringValue:@"Se han deshecho los cambios del puntero."];
}

/* Al salir del panel (o cerrar Preferencias) con cambios sin guardar, se pregunta */
- (NSPreferencePaneUnselectReply)shouldUnselect {
    if (!cuenta || ![self hayCambiosSinGuardar]) return NSUnselectNow;
    hoja = [[NSAlert alloc] init];
    [hoja setMessageText:@"¿Guardar los cambios del puntero?"];
    [hoja setInformativeText:@"Si no los guardas, se vuelve a los ajustes anteriores."];
    [hoja addButtonWithTitle:@"Descartar"];
    [hoja addButtonWithTitle:@"Guardar"];
    [hoja beginSheetModalForWindow:[[self mainView] window] modalDelegate:self
                    didEndSelector:@selector(alerta:fin:contexto:) contextInfo:NULL];
    return NSUnselectLater;
}
- (void)alerta:(NSAlert *)a fin:(int)r contexto:(void *)c {
    (void)c;
    [[a window] orderOut:nil];
    [hoja autorelease]; hoja = nil;
    if (r == NSAlertSecondButtonReturn) [self guardarCambios:nil];
    else [self volverALoGuardado];
    [self replyToShouldUnselect:YES];
}

- (void)cargarValores {
    [invertirV setState:[self bool:RG5_INVERTIR_V def:NO] ? NSOnState : NSOffState];
    [invertirH setState:[self bool:RG5_INVERTIR_H def:NO] ? NSOnState : NSOffState];
    [modo selectItemAtIndex:(int)[self real:RG5_MODO_RUEDA def:RG5_RUEDA_SUAVE]];
    [lineas setDoubleValue:[self real:RG5_LINEAS def:3]];
    [pixeles setDoubleValue:[self real:RG5_SUAVE_PIXELES def:60]];
    [duracion setDoubleValue:[self real:RG5_SUAVE_DURACION def:160]];
    [controlarPuntero setState:[self bool:RG5_CONTROLAR_PUNTERO def:NO] ? NSOnState : NSOffState];
    [velocidad setDoubleValue:[self real:RG5_VELOCIDAD def:1.5]];
    [sinAceleracion setState:[self bool:RG5_SIN_ACELERACION def:NO] ? NSOnState : NSOffState];
    [curva setState:[self bool:RG5_CURVA def:NO] ? NSOnState : NSOffState];
    [cSens setDoubleValue:[self real:RG5_CURVA_SENS def:1.0]];
    [cAcel setDoubleValue:[self real:RG5_CURVA_ACEL def:0.4]];
    [cUmbral setDoubleValue:[self real:RG5_CURVA_UMBRAL def:2]];
    [cExp setDoubleValue:[self real:RG5_CURVA_EXP def:1.5]];
    [cTope setDoubleValue:[self real:RG5_CURVA_TOPE def:6]];
    int b; char k[64];
    for (b = RG5_BOTON_PRIMERO; b <= RG5_BOTON_ULTIMO; b++)
        [accion[b] selectItemWithTag:(int)[self real:rg5ClaveBoton(k, b, RG5_BOTON_ACCION) def:RG5_ACC_NORMAL]];
    [self refrescarTextos];
}

/* ---------- instalación: el panel deja el agente listo para el usuario ----------
 * Basta con abrir el .prefPane (doble clic). Al mostrarse, el panel arranca el agente que lleva dentro
 * (Contents/Resources/RatonG5Agent.app) y hace que arranque solo en cada inicio de sesión:
 *  - Leopard: LaunchAgent en ~/Library/LaunchAgents, cargado con launchctl en la sesión gráfica;
 *  - Tiger: ítem de inicio de sesión (el launchd de 10.4 no garantiza acceso a la sesión gráfica).
 * Sin sudo ni instalador. */

#define RG5_ETIQUETA_LA @"net.softmac.ratong5.agent"
- (NSString *)rutaLaunchAgent {
    return [[NSHomeDirectory() stringByAppendingPathComponent:@"Library/LaunchAgents"]
            stringByAppendingPathComponent:[RG5_ETIQUETA_LA stringByAppendingString:@".plist"]];
}
- (NSString *)appAgente { return [[[self bundle] resourcePath] stringByAppendingPathComponent:@"RatonG5Agent.app"]; }
- (BOOL)esLeopardOMas { return floor(NSAppKitVersionNumber) >= 949; }   /* 949 = AppKit de 10.5 */
- (void)launchctl:(NSString *)orden {
    NSMutableArray *a = [NSMutableArray arrayWithObject:orden];
    if ([orden isEqualToString:@"load"]) [a addObjectsFromArray:[NSArray arrayWithObjects:@"-S", @"Aqua", nil]];
    [a addObject:[self rutaLaunchAgent]];
    NSTask *t = [[[NSTask alloc] init] autorelease];
    [t setLaunchPath:@"/bin/launchctl"]; [t setArguments:a];
    [t setStandardOutput:[NSFileHandle fileHandleWithNullDevice]];
    [t setStandardError:[NSFileHandle fileHandleWithNullDevice]];
    NS_DURING [t launch]; [t waitUntilExit]; NS_HANDLER NS_ENDHANDLER
}

/* Ítems de inicio de sesión de Tiger: com.apple.loginwindow → AutoLaunchedApplicationDictionary */
#define RG5_LOGINWINDOW CFSTR("com.apple.loginwindow")
#define RG5_ITEMS CFSTR("AutoLaunchedApplicationDictionary")
- (NSMutableArray *)itemsDeInicio {
    NSArray *a = [(id)CFPreferencesCopyValue(RG5_ITEMS, RG5_LOGINWINDOW, kCFPreferencesCurrentUser, kCFPreferencesAnyHost) autorelease];
    return a ? [[a mutableCopy] autorelease] : [NSMutableArray array];
}
- (void)guardarItems:(NSArray *)a {
    CFPreferencesSetValue(RG5_ITEMS, (CFArrayRef)a, RG5_LOGINWINDOW, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
    CFPreferencesSynchronize(RG5_LOGINWINDOW, kCFPreferencesCurrentUser, kCFPreferencesAnyHost);
}
/* Quita los ítems de RatonG5 (de esta u otra ubicación); devuelve si quitó alguno */
- (BOOL)quitarItemsRaton:(NSMutableArray *)a menos:(NSString *)ruta {
    BOOL quitado = NO; int i;
    for (i = (int)[a count] - 1; i >= 0; i--) {
        NSString *p = [[a objectAtIndex:i] objectForKey:@"Path"];
        if ([[p lastPathComponent] isEqualToString:@"RatonG5Agent.app"] && ![p isEqualToString:ruta]) {
            [a removeObjectAtIndex:i]; quitado = YES;
        }
    }
    return quitado;
}

/* Devuelve YES si ha tenido que arrancar el agente */
- (BOOL)asegurarAgente {
    NSString *app = [self appAgente];
    if (![self esLeopardOMas]) {
        NSMutableArray *a = [self itemsDeInicio];
        BOOL cambio = [self quitarItemsRaton:a menos:app], esta = NO; unsigned i;
        for (i = 0; i < [a count]; i++)
            if ([[[a objectAtIndex:i] objectForKey:@"Path"] isEqualToString:app]) esta = YES;
        if (!esta) {
            [a addObject:[NSDictionary dictionaryWithObjectsAndKeys:app, @"Path", [NSNumber numberWithBool:YES], @"Hide", nil]];
            cambio = YES;
        }
        if (cambio) [self guardarItems:a];
        if ([self agenteEnMarcha]) return NO;
        return [[NSWorkspace sharedWorkspace] launchApplication:app];
    }
    NSString *agente = [app stringByAppendingPathComponent:@"Contents/MacOS/RatonG5Agent"];
    NSDictionary *quiero = [NSDictionary dictionaryWithObjectsAndKeys:
        RG5_ETIQUETA_LA, @"Label",
        [NSArray arrayWithObject:agente], @"ProgramArguments",
        @"Aqua", @"LimitLoadToSessionType",
        [NSNumber numberWithBool:YES], @"RunAtLoad",
        [NSNumber numberWithBool:YES], @"KeepAlive",
        [NSNumber numberWithInt:10], @"ThrottleInterval", nil];
    NSString *la = [self rutaLaunchAgent];
    NSDictionary *hay = [NSDictionary dictionaryWithContentsOfFile:la];
    if (hay && [hay isEqual:quiero]) {
        if ([self agenteEnMarcha]) return NO;
        [self launchctl:@"load"];
        return YES;
    }
    if (hay) [self launchctl:@"unload"];   /* otra versión, o el panel estaba en otro sitio */
    pid_t viejo = [self pidAgente];        /* uno arrancado a mano (por SSH o por instalar.sh antiguo) */
    if (viejo) kill(viejo, SIGTERM);
    [[NSFileManager defaultManager] createDirectoryAtPath:[la stringByDeletingLastPathComponent] attributes:nil];
    if (![quiero writeToFile:la atomically:YES]) {
        [estado setStringValue:@"No se pudo escribir el LaunchAgent en ~/Library/LaunchAgents."];
        return NO;
    }
    [self launchctl:@"load"];
    return YES;
}

- (void)desinstalar:(id)s {
    (void)s;
    NSAlert *a = [[[NSAlert alloc] init] autorelease];
    [a setMessageText:@"¿Desinstalar Ratón G5?"];
    [a setInformativeText:@"Se para el agente y el panel va a la Papelera (tus ajustes se quedan). "
                          @"Después cierra Preferencias del Sistema."];
    [a addButtonWithTitle:@"Cancelar"]; [a addButtonWithTitle:@"Desinstalar"];
    [a beginSheetModalForWindow:[[self mainView] window] modalDelegate:self
                 didEndSelector:@selector(desinstalarFin:r:c:) contextInfo:NULL];
}
- (void)desinstalarFin:(NSAlert *)a r:(int)r c:(void *)c {
    (void)a; (void)c;
    if (r != NSAlertSecondButtonReturn) return;
    [self restablecer:nil];   /* que el puntero vuelva a ser cosa del panel de Apple */
    NSString *la = [self rutaLaunchAgent], *pp = [[self bundle] bundlePath];
    NSWorkspace *w = [NSWorkspace sharedWorkspace]; int tag;
    if ([[NSFileManager defaultManager] fileExistsAtPath:la]) {
        [self launchctl:@"unload"];
        [w performFileOperation:NSWorkspaceRecycleOperation source:[la stringByDeletingLastPathComponent] destination:@""
                          files:[NSArray arrayWithObject:[la lastPathComponent]] tag:&tag];
    }
    NSMutableArray *items = [self itemsDeInicio];
    if ([self quitarItemsRaton:items menos:nil]) [self guardarItems:items];
    pid_t pid = [self pidAgente];
    if (pid) kill(pid, SIGTERM);
    BOOL ok = [w performFileOperation:NSWorkspaceRecycleOperation source:[pp stringByDeletingLastPathComponent]
                          destination:@"" files:[NSArray arrayWithObject:[pp lastPathComponent]] tag:&tag];
    [estado setStringValue:ok ? @"Desinstalado: cierra Preferencias del Sistema."
                              : @"Agente parado. Quita el panel a mano (clic derecho → Eliminar)."];
}

- (void)didSelect {
    if ([self asegurarAgente])   /* recién arrancado: darle tiempo antes de preguntarle */
        [self performSelector:@selector(preguntarAgente) withObject:nil afterDelay:2.5];
    else
        [self preguntarAgente];
}

- (void)preguntarAgente {
    respondio = NO;
    [estado setStringValue:@"Buscando el agente…"];
    [[NSDistributedNotificationCenter defaultCenter] postNotificationName:S(RG5_AVISO_PING) object:nil
                                                                 userInfo:nil deliverImmediately:YES];
    [self performSelector:@selector(sinRespuesta) withObject:nil afterDelay:1.5];
}

- (void)pong:(NSNotification *)n {
    respondio = YES;
    NSString *o = [n object];
    if ([o hasPrefix:@"activo"])
        [estado setStringValue:[NSString stringWithFormat:@"Agente RatonG5 %@ funcionando.", [o substringFromIndex:7]]];
    else
        [estado setStringValue:@"El agente funciona, pero falta «Permitir acceso para dispositivos de ayuda» (Acceso Universal)."];
}

- (void)sinRespuesta {
    if (respondio) return;
    if ([self agenteEnMarcha])
        [estado setStringValue:@"El agente funciona, pero no contesta al panel: cierra la sesión y vuelve a entrar."];
    else
        [estado setStringValue:@"El agente no está en marcha: cierra la sesión y vuelve a entrar."];
}

/* ---------- cambios ---------- */

- (void)cambio:(id)sender {
    (void)sender;
    [self guardar:RG5_INVERTIR_V valor:[NSNumber numberWithBool:[invertirV state] == NSOnState]];
    [self guardar:RG5_INVERTIR_H valor:[NSNumber numberWithBool:[invertirH state] == NSOnState]];
    [self guardar:RG5_MODO_RUEDA valor:[NSNumber numberWithInt:[modo indexOfSelectedItem]]];
    [self guardar:RG5_LINEAS valor:[NSNumber numberWithDouble:floor([lineas doubleValue] + 0.5)]];
    [self guardar:RG5_SUAVE_PIXELES valor:[NSNumber numberWithDouble:floor([pixeles doubleValue])]];
    [self guardar:RG5_SUAVE_DURACION valor:[NSNumber numberWithDouble:floor([duracion doubleValue])]];
    [self guardar:RG5_CONTROLAR_PUNTERO valor:[NSNumber numberWithBool:[controlarPuntero state] == NSOnState]];
    [self guardar:RG5_VELOCIDAD valor:[NSNumber numberWithDouble:[velocidad doubleValue]]];
    [self guardar:RG5_SIN_ACELERACION valor:[NSNumber numberWithBool:[sinAceleracion state] == NSOnState]];
    [self guardar:RG5_CURVA valor:[NSNumber numberWithBool:[curva state] == NSOnState]];
    [self guardar:RG5_CURVA_SENS valor:[NSNumber numberWithDouble:[cSens doubleValue]]];
    [self guardar:RG5_CURVA_ACEL valor:[NSNumber numberWithDouble:[cAcel doubleValue]]];
    [self guardar:RG5_CURVA_UMBRAL valor:[NSNumber numberWithDouble:[cUmbral doubleValue]]];
    [self guardar:RG5_CURVA_EXP valor:[NSNumber numberWithDouble:[cExp doubleValue]]];
    [self guardar:RG5_CURVA_TOPE valor:[NSNumber numberWithDouble:[cTope doubleValue]]];
    int b; char k[64];
    for (b = RG5_BOTON_PRIMERO; b <= RG5_BOTON_ULTIMO; b++)
        [self guardar:rg5ClaveBoton(k, b, RG5_BOTON_ACCION) valor:[NSNumber numberWithInt:[[accion[b] selectedItem] tag]]];
    CFPreferencesAppSynchronize(CFSTR(RG5_DOMINIO));
    [self refrescarTextos];
    if (sender != self) {
        if ([self hayCambiosSinGuardar]) [self empezarPrueba];
        else [self ocultarPrueba];
    }
    /* con los deslizadores se avisa al soltar o, como mucho, cada 0,15 s */
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(avisar) object:nil];
    [self performSelector:@selector(avisar) withObject:nil afterDelay:0.15];
}

- (void)avisar {
    [[NSDistributedNotificationCenter defaultCenter] postNotificationName:S(RG5_AVISO_RECARGAR) object:nil
                                                                 userInfo:nil deliverImmediately:YES];
}

- (void)dealloc {
    [cuenta invalidate];
    [guardado release];
    [[NSDistributedNotificationCenter defaultCenter] removeObserver:self];
    [super dealloc];
}

@end
