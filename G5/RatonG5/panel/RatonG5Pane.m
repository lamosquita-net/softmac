/* RatonG5.prefPane — panel de Preferencias del Sistema (Cocoa, 32 bits, Mac OS X 10.5).
 * La interfaz se construye en código (sin nib). Guarda en el dominio net.softmac.ratong5 y avisa al agente. */

#import <PreferencePanes/PreferencePanes.h>
#import <ApplicationServices/ApplicationServices.h>
#include "../comun/ajustes.h"

#define S(x) [NSString stringWithUTF8String:(x)]

@interface RatonG5Pane : NSPreferencePane {
    NSButton *invertirV, *invertirH, *controlarPuntero, *sinAceleracion;
    NSPopUpButton *modo;
    NSSlider *lineas, *pixeles, *duracion, *velocidad;
    NSTextField *txtLineas, *txtPixeles, *txtDuracion, *txtVelocidad, *estado;
    BOOL respondio;
}
- (void)preguntarAgente;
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
    NSView *v = [[[NSView alloc] initWithFrame:NSMakeRect(0, 0, 595, 400)] autorelease];
    [self setMainView:v];
    float y = 360;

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
    velocidad = [self deslizador:NSMakeRect(190, y, 280, 22) min:0 max:6];
    txtVelocidad = [self etiqueta:@"" en:NSMakeRect(480, y, 100, 20)];
    y -= 26;
    sinAceleracion = [self casilla:@"Sin aceleración (movimiento lineal)" en:NSMakeRect(186, y, 360, 20)];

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
    [sinAceleracion setEnabled:p];
    [velocidad setEnabled:p && [sinAceleracion state] != NSOnState];
}

- (void)mainViewDidLoad {
    [invertirV setState:[self bool:RG5_INVERTIR_V def:NO] ? NSOnState : NSOffState];
    [invertirH setState:[self bool:RG5_INVERTIR_H def:NO] ? NSOnState : NSOffState];
    [modo selectItemAtIndex:(int)[self real:RG5_MODO_RUEDA def:RG5_RUEDA_SUAVE]];
    [lineas setDoubleValue:[self real:RG5_LINEAS def:3]];
    [pixeles setDoubleValue:[self real:RG5_SUAVE_PIXELES def:60]];
    [duracion setDoubleValue:[self real:RG5_SUAVE_DURACION def:160]];
    [controlarPuntero setState:[self bool:RG5_CONTROLAR_PUNTERO def:NO] ? NSOnState : NSOffState];
    [velocidad setDoubleValue:[self real:RG5_VELOCIDAD def:1.5]];
    [sinAceleracion setState:[self bool:RG5_SIN_ACELERACION def:NO] ? NSOnState : NSOffState];
    [self refrescarTextos];

    [[NSDistributedNotificationCenter defaultCenter] addObserver:self selector:@selector(pong:)
                                                            name:S(RG5_AVISO_PONG) object:nil];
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
    [[NSDistributedNotificationCenter defaultCenter] removeObserver:self];
    [super dealloc];
}

@end
