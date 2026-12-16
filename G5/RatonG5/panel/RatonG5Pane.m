/* RatonG5.prefPane — panel de Preferencias del Sistema (Cocoa, 32 bits, Mac OS X 10.5).
 * La interfaz se construye en código (sin nib). Guarda en el dominio net.softmac.ratong5 y avisa al agente. */

#import <PreferencePanes/PreferencePanes.h>
#import <ApplicationServices/ApplicationServices.h>
#include "../comun/ajustes.h"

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
    NSButton *mantener;
    NSTextField *aviso;
    NSTimer *cuenta;
    int quedan;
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

    aviso = [self etiqueta:@"" en:NSMakeRect(20, 40, 420, 20)];
    [aviso setTextColor:[NSColor redColor]]; [aviso setHidden:YES];
    mantener = [[[NSButton alloc] initWithFrame:NSMakeRect(450, 34, 125, 30)] autorelease];
    [mantener setBezelStyle:NSRoundedBezelStyle]; [mantener setTitle:@"Mantener"];
    [mantener setKeyEquivalent:@"\r"]; [mantener setTarget:self]; [mantener setAction:@selector(confirmar:)];
    [mantener setHidden:YES];
    [v addSubview:mantener];
    estado = [self etiqueta:@"" en:NSMakeRect(20, 8, 555, 20)];
    [estado setTextColor:[NSColor darkGrayColor]];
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
    NSDistributedNotificationCenter *dc = [NSDistributedNotificationCenter defaultCenter];
    [dc addObserver:self selector:@selector(pong:) name:S(RG5_AVISO_PONG) object:nil];
    [dc addObserver:self selector:@selector(prueba:) name:S(RG5_AVISO_PRUEBA) object:nil];
    [dc addObserver:self selector:@selector(deshecho:) name:S(RG5_AVISO_DESHECHO) object:nil];
}

/* ---------- red de seguridad del puntero ---------- */

- (void)tic:(NSTimer *)t {
    (void)t;
    if (--quedan <= 0) { [self ocultarPrueba]; return; }
    [aviso setStringValue:[NSString stringWithFormat:
        @"¿Mantener los cambios del puntero? Se deshacen en %d s.", quedan]];
}
- (void)prueba:(NSNotification *)n {
    quedan = [[n object] intValue] + 1;
    [aviso setHidden:NO]; [mantener setHidden:NO];
    [cuenta invalidate];
    cuenta = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(tic:) userInfo:nil repeats:YES];
    [self tic:nil];
}
- (void)ocultarPrueba {
    [cuenta invalidate]; cuenta = nil;
    [aviso setHidden:YES]; [mantener setHidden:YES];
}
- (void)confirmar:(id)s {
    (void)s;
    [[NSDistributedNotificationCenter defaultCenter] postNotificationName:S(RG5_AVISO_CONFIRMAR) object:nil
                                                                 userInfo:nil deliverImmediately:YES];
    [self ocultarPrueba];
    [estado setStringValue:@"Cambios del puntero confirmados."];
}
- (void)deshecho:(NSNotification *)n {
    (void)n;
    [self ocultarPrueba];
    CFPreferencesAppSynchronize(CFSTR(RG5_DOMINIO));
    [self cargarValores];
    [estado setStringValue:@"Se han deshecho los cambios del puntero."];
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

- (void)didSelect { [self preguntarAgente]; }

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
    if (!respondio) [estado setStringValue:@"El agente no responde: ejecuta instalar.sh o vuelve a iniciar sesión."];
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
    [[NSDistributedNotificationCenter defaultCenter] removeObserver:self];
    [super dealloc];
}

@end
