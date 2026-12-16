/* RatonG5Agent — agente de usuario para el ratón en Mac OS X 10.5 (PowerPC).
 *
 * - Rueda: sentido invertible y modo «líneas» (N líneas por paso) o «suave»
 *   (cada paso se reparte en eventos de píxeles durante unos 160 ms, con frenado).
 * - Puntero: velocidad y aceleración del sistema (IOHID) con más margen que el panel de Apple.
 * - Botones (0.2): el derecho, el central y los 4 y 5 se reasignan a otro clic, atrás/adelante,
 *   Exposé, Escritorio, Dashboard, un atajo de teclado o abrir una aplicación. El izquierdo no se toca.
 * - Curva propia (0.3): el sistema pasa a lineal y el agente escala cada movimiento con su curva
 *   y recoloca el puntero (CGWarpMouseCursorPosition).
 * - Red de seguridad (0.3.1): cada cambio del puntero se prueba 15 s y se deshace si el panel no lo
 *   confirma; Ctrl+Opción+Cmd+Mayúsculas a la vez devuelve el puntero a los ajustes de Apple.
 *
 * Usa un CGEventTap de sesión (necesita «Permitir acceso para dispositivos de ayuda»).
 * Lo arranca launchd (~/Library/LaunchAgents/net.softmac.ratong5.agent.plist).
 * Compilar: ver ../compilar.sh (gcc-4.2, -arch ppc, SDK 10.5). */

#include <ApplicationServices/ApplicationServices.h>
#include <IOKit/hidsystem/IOHIDLib.h>
#include <IOKit/hidsystem/IOHIDParameter.h>
#include <IOKit/hidsystem/event_status_driver.h>
#include <dlfcn.h>
#include <math.h>
#include <stdio.h>
#include <string.h>
#include <syslog.h>
#include "../comun/ajustes.h"

/* Marca en los eventos que genera el propio agente, para dejarlos pasar */
#define RG5_MARCA 0x52473535LL /* "RG55" */
#define RG5_TIC   (1.0 / 60.0)

typedef struct {
    Boolean invertirV, invertirH;
    int modo;
    double lineas, pixeles, duracionMs;
    Boolean controlarPuntero, sinAceleracion;
    double velocidad;
    Boolean curva;
    double cSens, cAcel, cUmbral, cExp, cTope;
    struct { int accion, tecla; CGEventFlags mods; char app[1024]; } boton[RG5_BOTON_ULTIMO + 1];
} Ajustes;

static Ajustes aj;
static CFMachPortRef tap = NULL;
static CFRunLoopSourceRef fuenteTap = NULL;
static CFRunLoopTimerRef relojSuave = NULL;
static double pendienteV = 0, pendienteH = 0;   /* píxeles que faltan por enviar */
static double restoV = 0, restoH = 0;           /* fracciones acumuladas */
static int accionPulsada[RG5_BOTON_ULTIMO + 1];  /* acción tomada al pulsar, para el arrastre y la suelta */

/* ---------- ajustes ---------- */

static Boolean leerBool(const char *clave, Boolean def) {
    CFStringRef k = CFStringCreateWithCString(NULL, clave, kCFStringEncodingUTF8);
    Boolean existe = false;
    Boolean v = CFPreferencesGetAppBooleanValue(k, CFSTR(RG5_DOMINIO), &existe);
    CFRelease(k);
    return existe ? v : def;
}

static double leerReal(const char *clave, double def, double min, double max) {
    CFStringRef k = CFStringCreateWithCString(NULL, clave, kCFStringEncodingUTF8);
    CFPropertyListRef p = CFPreferencesCopyAppValue(k, CFSTR(RG5_DOMINIO));
    CFRelease(k);
    double v = def;
    if (p) {
        if (CFGetTypeID(p) == CFNumberGetTypeID()) CFNumberGetValue((CFNumberRef)p, kCFNumberDoubleType, &v);
        CFRelease(p);
    }
    if (v < min) v = min;
    if (v > max) v = max;
    return v;
}

static Boolean punteroTocado = false;   /* si el agente cambió la aceleración del sistema */

/* Valor del panel de Apple (com.apple.mouse.scaling), para devolverlo al dejar de controlar el puntero */
static double aceleracionDeApple(void) {
    double v = 1.0;
    CFPreferencesAppSynchronize(kCFPreferencesAnyApplication);
    CFPropertyListRef p = CFPreferencesCopyAppValue(CFSTR("com.apple.mouse.scaling"), kCFPreferencesAnyApplication);
    if (p) {
        if (CFGetTypeID(p) == CFNumberGetTypeID()) CFNumberGetValue((CFNumberRef)p, kCFNumberDoubleType, &v);
        else if (CFGetTypeID(p) == CFStringGetTypeID()) v = CFStringGetDoubleValue((CFStringRef)p);
        CFRelease(p);
    }
    return v;
}

static void aplicarPuntero(void) {
    double valor;
    if (aj.curva) valor = -1.0;                                     /* lineal: la curva la pone el agente */
    else if (aj.controlarPuntero) valor = aj.sinAceleracion ? -1.0 : aj.velocidad;
    else if (punteroTocado) valor = aceleracionDeApple();           /* devolver lo del panel de Apple */
    else return;
    punteroTocado = aj.curva || aj.controlarPuntero;
    NXEventHandle h = NXOpenEventStatus();
    if (!h) { syslog(LOG_WARNING, "RatonG5: no se pudo abrir IOHIDSystem"); return; }
    kern_return_t r = IOHIDSetAccelerationWithKey(h, CFSTR(kIOHIDMouseAccelerationType), valor);
    NXCloseEventStatus(h);
    syslog(LOG_NOTICE, "RatonG5: aceleración del ratón = %.2f (%s)", valor, r == KERN_SUCCESS ? "bien" : "error");
}

static void vigilarPuntero(void);
static void alModificadores(CGEventRef e);
static void leerAjustes(void) {
    CFPreferencesAppSynchronize(CFSTR(RG5_DOMINIO));
    aj.invertirV        = leerBool(RG5_INVERTIR_V, false);
    aj.invertirH        = leerBool(RG5_INVERTIR_H, false);
    aj.modo             = (int)leerReal(RG5_MODO_RUEDA, RG5_RUEDA_SUAVE, 0, 2);
    aj.lineas           = leerReal(RG5_LINEAS, 3, 1, 12);
    aj.pixeles          = leerReal(RG5_SUAVE_PIXELES, 60, 10, 200);
    aj.duracionMs       = leerReal(RG5_SUAVE_DURACION, 160, 60, 500);
    aj.controlarPuntero = leerBool(RG5_CONTROLAR_PUNTERO, false);
    aj.velocidad        = leerReal(RG5_VELOCIDAD, 1.5, 0.2, 6);
    aj.sinAceleracion   = leerBool(RG5_SIN_ACELERACION, false);
    int b; char k[64];
    for (b = RG5_BOTON_PRIMERO; b <= RG5_BOTON_ULTIMO; b++) {
        aj.boton[b].accion = (int)leerReal(rg5ClaveBoton(k, b, RG5_BOTON_ACCION), RG5_ACC_NORMAL, 0, RG5_ACC_TOTAL - 1);
        aj.boton[b].tecla  = (int)leerReal(rg5ClaveBoton(k, b, RG5_BOTON_TECLA), -1, -1, 127);
        aj.boton[b].mods   = (CGEventFlags)leerReal(rg5ClaveBoton(k, b, RG5_BOTON_MODS), 0, 0, 4294967295.0);
        aj.boton[b].app[0] = 0;
        CFStringRef ck = CFStringCreateWithCString(NULL, rg5ClaveBoton(k, b, RG5_BOTON_APP), kCFStringEncodingUTF8);
        CFPropertyListRef ruta = CFPreferencesCopyAppValue(ck, CFSTR(RG5_DOMINIO));
        CFRelease(ck);
        if (ruta) {
            if (CFGetTypeID(ruta) == CFStringGetTypeID())
                CFStringGetFileSystemRepresentation((CFStringRef)ruta, aj.boton[b].app, sizeof(aj.boton[b].app));
            CFRelease(ruta);
        }
    }
    aj.curva   = leerBool(RG5_CURVA, false);
    aj.cSens   = leerReal(RG5_CURVA_SENS, 1.0, 0.2, 4);
    aj.cAcel   = leerReal(RG5_CURVA_ACEL, 0.4, 0, 2);
    aj.cUmbral = leerReal(RG5_CURVA_UMBRAL, 2, 0, 10);
    aj.cExp    = leerReal(RG5_CURVA_EXP, 1.5, 1, 3);
    aj.cTope   = leerReal(RG5_CURVA_TOPE, 6, 1, 10);
    pendienteV = pendienteH = restoV = restoH = 0;
    vigilarPuntero();
    aplicarPuntero();
    syslog(LOG_NOTICE, "RatonG5: ajustes: modo %d, invertir %d/%d, líneas %.1f, suave %.0f px %.0f ms, botones %d/%d/%d/%d, curva %d (%.2f %.2f %.1f %.2f %.1f)",
           aj.modo, aj.invertirV, aj.invertirH, aj.lineas, aj.pixeles, aj.duracionMs,
           aj.boton[1].accion, aj.boton[2].accion, aj.boton[3].accion, aj.boton[4].accion,
           aj.curva, aj.cSens, aj.cAcel, aj.cUmbral, aj.cExp, aj.cTope);
}

/* ---------- desplazamiento suave ---------- */

/* Tiger (10.4) no tiene CGEventCreateScrollWheelEvent ni eventos de rueda en píxeles: allí el desplazamiento
 * suave se reparte en eventos de una línea, copiados del último evento real de la rueda. */
#define RG5_PX_POR_LINEA 10.0
static CGEventRef plantillaRueda = NULL;
static double lineasV = 0, lineasH = 0;

static Boolean hayPixeles(void) { return CGEventCreateScrollWheelEvent != NULL; }

static void enviarLineasTiger(int32_t dy, int32_t dx) {
    lineasV += dy / RG5_PX_POR_LINEA; lineasH += dx / RG5_PX_POR_LINEA;
    int32_t ly = (int32_t)lineasV, lx = (int32_t)lineasH;
    if (!(ly || lx) || !plantillaRueda) return;
    lineasV -= ly; lineasH -= lx;
    CGEventRef e = CGEventCreateCopy(plantillaRueda);
    if (!e) return;
    CGEventSetIntegerValueField(e, kCGScrollWheelEventDeltaAxis1, ly);
    CGEventSetIntegerValueField(e, kCGScrollWheelEventDeltaAxis2, lx);
    CGEventRef pos = CGEventCreate(NULL);
    if (pos) { CGEventSetLocation(e, CGEventGetLocation(pos)); CFRelease(pos); }
    CGEventSetIntegerValueField(e, kCGEventSourceUserData, RG5_MARCA);
    CGEventPost(kCGSessionEventTap, e);
    CFRelease(e);
}

static void enviarPixeles(int32_t dy, int32_t dx) {
    if (!hayPixeles()) { enviarLineasTiger(dy, dx); return; }
    CGEventRef e = CGEventCreateScrollWheelEvent(NULL, kCGScrollEventUnitPixel, 2, dy, dx);
    if (!e) return;
    CGEventRef pos = CGEventCreate(NULL);
    if (pos) { CGEventSetLocation(e, CGEventGetLocation(pos)); CFRelease(pos); }
    CGEventSetIntegerValueField(e, kCGEventSourceUserData, RG5_MARCA);
    CGEventPost(kCGSessionEventTap, e);
    CFRelease(e);
}

/* Cada tic envía una parte de lo pendiente: frenado exponencial con constante de tiempo ~ duración/3 */
static void ticSuave(CFRunLoopTimerRef t, void *info) {
    (void)t; (void)info;
    double tau = (aj.duracionMs / 1000.0) / 3.0;
    double k = 1.0 - exp(-RG5_TIC / tau);
    double pasoV = pendienteV * k, pasoH = pendienteH * k;
    /* al final, vaciar en pasos de al menos 1 px */
    if (fabs(pendienteV) <= 1.0) pasoV = pendienteV; else if (fabs(pasoV) < 1.0) pasoV = pendienteV > 0 ? 1 : -1;
    if (fabs(pendienteH) <= 1.0) pasoH = pendienteH; else if (fabs(pasoH) < 1.0) pasoH = pendienteH > 0 ? 1 : -1;
    pendienteV -= pasoV; pendienteH -= pasoH;
    restoV += pasoV; restoH += pasoH;
    int32_t dy = (int32_t)restoV, dx = (int32_t)restoH;
    restoV -= dy; restoH -= dx;
    if (dy || dx) enviarPixeles(dy, dx);
    if (fabs(pendienteV) < 0.5 && fabs(pendienteH) < 0.5) {
        pendienteV = pendienteH = 0;
        CFRunLoopTimerSetNextFireDate(relojSuave, CFAbsoluteTimeGetCurrent() + 1e9); /* dormir */
    }
}

static void empujarSuave(double pasosV, double pasosH) {
    double nuevoV = pasosV * aj.pixeles, nuevoH = pasosH * aj.pixeles;
    /* si cambia el sentido, se olvida lo pendiente */
    if (nuevoV * pendienteV < 0) { pendienteV = 0; restoV = 0; lineasV = 0; }
    if (nuevoH * pendienteH < 0) { pendienteH = 0; restoH = 0; lineasH = 0; }
    pendienteV += nuevoV; pendienteH += nuevoH;
    CFRunLoopTimerSetNextFireDate(relojSuave, CFAbsoluteTimeGetCurrent());
}

/* ---------- botones ---------- */

/* Las teclas se envían por el tap de HID: así las ven también los atajos del sistema (Exposé, Spotlight…) */
static void pulsarTecla(CGKeyCode tecla, CGEventFlags mods) {
    CGEventRef d = CGEventCreateKeyboardEvent(NULL, tecla, true);
    CGEventRef u = CGEventCreateKeyboardEvent(NULL, tecla, false);
    if (d && u) {
        CGEventSetFlags(d, mods); CGEventSetFlags(u, mods);
        CGEventPost(kCGHIDEventTap, d); CGEventPost(kCGHIDEventTap, u);
    }
    if (d) CFRelease(d);
    if (u) CFRelease(u);
}

/* Lee un atajo del sistema (com.apple.symbolichotkeys; 32 Exposé todas, 33 de la app, 36 escritorio,
 * 62 Dashboard). Devuelve false si está desactivado o no se puede leer. */
static Boolean atajoDelSistema(int id, CGKeyCode *tecla, CGEventFlags *mods) {
    Boolean ok = false;
    CFPreferencesAppSynchronize(CFSTR("com.apple.symbolichotkeys"));
    CFPropertyListRef todo = CFPreferencesCopyAppValue(CFSTR("AppleSymbolicHotKeys"), CFSTR("com.apple.symbolichotkeys"));
    if (!todo) return false;
    if (CFGetTypeID(todo) == CFDictionaryGetTypeID()) {
        CFStringRef k = CFStringCreateWithFormat(NULL, NULL, CFSTR("%d"), id);
        CFDictionaryRef d = CFDictionaryGetValue((CFDictionaryRef)todo, k);
        CFRelease(k);
        if (d && CFGetTypeID(d) == CFDictionaryGetTypeID()) {
            CFBooleanRef en = CFDictionaryGetValue(d, CFSTR("enabled"));
            CFDictionaryRef v = CFDictionaryGetValue(d, CFSTR("value"));
            CFArrayRef par = v && CFGetTypeID(v) == CFDictionaryGetTypeID() ? CFDictionaryGetValue(v, CFSTR("parameters")) : NULL;
            int t = -1; long m = 0;
            if (par && CFGetTypeID(par) == CFArrayGetTypeID() && CFArrayGetCount(par) >= 3) {
                CFNumberGetValue(CFArrayGetValueAtIndex(par, 1), kCFNumberIntType, &t);
                CFNumberGetValue(CFArrayGetValueAtIndex(par, 2), kCFNumberLongType, &m);
            }
            if ((!en || CFBooleanGetValue(en)) && t >= 0 && t < 128) {
                *tecla = (CGKeyCode)t; *mods = (CGEventFlags)m; ok = true;
            }
        }
    }
    CFRelease(todo);
    return ok;
}

/* Exposé, Escritorio y Dashboard: se pulsa el atajo que tenga el usuario en el sistema.
 * Si lo tiene desactivado, se avisa al Dock (función privada de 10.5; solo funciona con el
 * agente dentro de la sesión gráfica, es decir, arrancado por launchd al iniciar sesión). */
static void avisarDock(const char *aviso, int idAtajo) {
    CGKeyCode t; CGEventFlags m;
    if (atajoDelSistema(idAtajo, &t, &m)) { pulsarTecla(t, m); return; }
    typedef void (*FuncDock)(CFStringRef, void *);
    static FuncDock f = NULL; static int buscado = 0;
    if (!buscado++) f = (FuncDock)dlsym(RTLD_DEFAULT, "CoreDockSendNotification");
    if (f) {
        CFStringRef n = CFStringCreateWithCString(NULL, aviso, kCFStringEncodingUTF8);
        f(n, NULL); CFRelease(n);
    } else {
        syslog(LOG_WARNING, "RatonG5: el atajo %d está desactivado y no hay CoreDockSendNotification", idAtajo);
    }
}

/* Doble clic izquierdo donde está el puntero */
static void dobleClic(void) {
    CGEventRef pos = CGEventCreate(NULL);
    CGPoint p = pos ? CGEventGetLocation(pos) : CGPointMake(0, 0);
    if (pos) CFRelease(pos);
    int n;
    for (n = 1; n <= 2; n++) {
        CGEventRef d = CGEventCreateMouseEvent(NULL, kCGEventLeftMouseDown, p, kCGMouseButtonLeft);
        CGEventRef u = CGEventCreateMouseEvent(NULL, kCGEventLeftMouseUp, p, kCGMouseButtonLeft);
        if (d && u) {
            CGEventSetIntegerValueField(d, kCGMouseEventClickState, n);
            CGEventSetIntegerValueField(u, kCGMouseEventClickState, n);
            CGEventSetIntegerValueField(d, kCGEventSourceUserData, RG5_MARCA);
            CGEventSetIntegerValueField(u, kCGEventSourceUserData, RG5_MARCA);
            CGEventPost(kCGSessionEventTap, d); CGEventPost(kCGSessionEventTap, u);
        }
        if (d) CFRelease(d);
        if (u) CFRelease(u);
    }
}

static void abrirApp(const char *ruta) {
    if (!ruta[0]) return;
    CFURLRef u = CFURLCreateFromFileSystemRepresentation(NULL, (const UInt8 *)ruta, strlen(ruta), true);
    if (!u) return;
    OSStatus r = LSOpenCFURLRef(u, NULL);
    if (r != noErr) syslog(LOG_WARNING, "RatonG5: no se pudo abrir %s (%d)", ruta, (int)r);
    CFRelease(u);
}

/* Acciones de un solo golpe (se hacen al pulsar; la suelta y el arrastre se tragan) */
static void hacerAccion(int b) {
    switch (aj.boton[b].accion) {
    case RG5_ACC_ATRAS:         pulsarTecla(123, kCGEventFlagMaskCommand); break; /* Cmd-flecha izquierda */
    case RG5_ACC_ADELANTE:      pulsarTecla(124, kCGEventFlagMaskCommand); break; /* Cmd-flecha derecha */
    case RG5_ACC_EXPOSE_TODAS:  avisarDock("com.apple.expose.awake", 32); break;
    case RG5_ACC_EXPOSE_APP:    avisarDock("com.apple.expose.front.awake", 33); break;
    case RG5_ACC_ESCRITORIO:    avisarDock("com.apple.showdesktop.awake", 36); break;
    case RG5_ACC_DASHBOARD:     avisarDock("com.apple.dashboard.awake", 62); break;
    case RG5_ACC_DOBLE_CLIC:    dobleClic(); break;
    case RG5_ACC_ATAJO:
        if (aj.boton[b].tecla >= 0) pulsarTecla((CGKeyCode)aj.boton[b].tecla, aj.boton[b].mods);
        break;
    case RG5_ACC_ABRIR_APP:     abrirApp(aj.boton[b].app); break;
    }
}

static int faseDe(CGEventType t) { /* 0 pulsar, 1 arrastrar, 2 soltar */
    switch (t) {
    case kCGEventRightMouseDown: case kCGEventOtherMouseDown: return 0;
    case kCGEventRightMouseDragged: case kCGEventOtherMouseDragged: return 1;
    default: return 2;
    }
}

static CGEventRef alBoton(CGEventType tipo, CGEventRef e) {
    int b = (int)CGEventGetIntegerValueField(e, kCGMouseEventButtonNumber);
    if (b < RG5_BOTON_PRIMERO || b > RG5_BOTON_ULTIMO) return e;
    int fase = faseDe(tipo);
    if (fase == 0) accionPulsada[b] = aj.boton[b].accion;
    int acc = accionPulsada[b];
    if (fase == 2) accionPulsada[b] = RG5_ACC_NORMAL;

    if (acc == RG5_ACC_NORMAL) return e;
    if (acc == RG5_ACC_CLIC_IZQ || acc == RG5_ACC_CLIC_DER || acc == RG5_ACC_CLIC_CENTRAL) {
        static const CGEventType tabla[3][3] = {
            { kCGEventLeftMouseDown,  kCGEventLeftMouseDragged,  kCGEventLeftMouseUp },
            { kCGEventRightMouseDown, kCGEventRightMouseDragged, kCGEventRightMouseUp },
            { kCGEventOtherMouseDown, kCGEventOtherMouseDragged, kCGEventOtherMouseUp } };
        int i = acc - RG5_ACC_CLIC_IZQ;
        CGEventSetType(e, tabla[i][fase]);
        CGEventSetIntegerValueField(e, kCGMouseEventButtonNumber, i == 2 ? 2 : i);
        return e;
    }
    if (fase == 0) hacerAccion(b);
    return NULL;
}

/* ---------- curva propia ---------- */

static double restoX = 0, restoY = 0;

/* El puntero ya se movió el delta lineal (d). Se lleva a: posición − d + d·ganancia, dentro de las pantallas. */
static void aplicarCurva(CGEventRef e) {
    double dx = (double)CGEventGetIntegerValueField(e, kCGMouseEventDeltaX);
    double dy = (double)CGEventGetIntegerValueField(e, kCGMouseEventDeltaY);
    if (dx == 0 && dy == 0) return;
    double v = sqrt(dx * dx + dy * dy);
    double extra = v > aj.cUmbral ? pow(v - aj.cUmbral, aj.cExp) : 0;
    double g = aj.cSens * (1.0 + aj.cAcel * extra);
    if (g > aj.cTope) g = aj.cTope;
    double nx = dx * g + restoX, ny = dy * g + restoY;
    double ix = floor(nx + 0.5), iy = floor(ny + 0.5);
    restoX = nx - ix; restoY = ny - iy;

    CGPoint p = CGEventGetLocation(e);
    CGPoint q = CGPointMake(p.x - dx + ix, p.y - dy + iy);
    /* que no salga de las pantallas: si el destino no está en ninguna, se ajusta a la del punto actual */
    CGDirectDisplayID pant; CGDisplayCount n = 0;
    CGGetDisplaysWithPoint(q, 1, &pant, &n);
    if (n == 0) {
        CGGetDisplaysWithPoint(p, 1, &pant, &n);
        if (n == 0) pant = CGMainDisplayID();
        CGRect r = CGDisplayBounds(pant);
        if (q.x < r.origin.x) q.x = r.origin.x;
        if (q.y < r.origin.y) q.y = r.origin.y;
        if (q.x > r.origin.x + r.size.width - 1) q.x = r.origin.x + r.size.width - 1;
        if (q.y > r.origin.y + r.size.height - 1) q.y = r.origin.y + r.size.height - 1;
    }
    CGWarpMouseCursorPosition(q);
    CGEventSetLocation(e, q);
    CGEventSetIntegerValueField(e, kCGMouseEventDeltaX, (int64_t)ix);
    CGEventSetIntegerValueField(e, kCGMouseEventDeltaY, (int64_t)iy);
}

/* ---------- el tap ---------- */

static void ponerDelta(CGEventRef e, int eje, double lineas) {
    CGEventField d = eje == 1 ? kCGScrollWheelEventDeltaAxis1 : kCGScrollWheelEventDeltaAxis2;
    CGEventField f = eje == 1 ? kCGScrollWheelEventFixedPtDeltaAxis1 : kCGScrollWheelEventFixedPtDeltaAxis2;
    CGEventField p = eje == 1 ? kCGScrollWheelEventPointDeltaAxis1 : kCGScrollWheelEventPointDeltaAxis2;
    int64_t entero = (int64_t)(lineas >= 0 ? floor(lineas + 0.5) : ceil(lineas - 0.5));
    if (entero == 0 && lineas != 0) entero = lineas > 0 ? 1 : -1;
    CGEventSetIntegerValueField(e, d, entero);
    CGEventSetIntegerValueField(e, f, (int64_t)(lineas * 65536.0));
    CGEventSetIntegerValueField(e, p, (int64_t)(lineas * 10.0));
}

static CGEventRef alPasar(CGEventTapProxy proxy, CGEventType tipo, CGEventRef e, void *info) {
    (void)proxy; (void)info;
    if (tipo == kCGEventTapDisabledByTimeout || tipo == kCGEventTapDisabledByUserInput) {
        syslog(LOG_NOTICE, "RatonG5: el sistema desactivó el tap; se vuelve a activar");
        if (tap) CGEventTapEnable(tap, true);
        return e;
    }
    if (tipo == kCGEventFlagsChanged) { alModificadores(e); return e; }
    if (CGEventGetIntegerValueField(e, kCGEventSourceUserData) == RG5_MARCA) return e;
    if (tipo == kCGEventMouseMoved || tipo == kCGEventLeftMouseDragged ||
        tipo == kCGEventRightMouseDragged || tipo == kCGEventOtherMouseDragged) {
        if (aj.curva) aplicarCurva(e);
        if (tipo == kCGEventMouseMoved || tipo == kCGEventLeftMouseDragged) return e;
    }
    if (tipo != kCGEventScrollWheel) return alBoton(tipo, e);

    double v = (double)CGEventGetIntegerValueField(e, kCGScrollWheelEventDeltaAxis1);
    double h = (double)CGEventGetIntegerValueField(e, kCGScrollWheelEventDeltaAxis2);
    if (aj.invertirV) v = -v;
    if (aj.invertirH) h = -h;

    /* Eventos continuos (de trackpad u otros programas) y con teclas modificadoras (zoom, etc.):
       solo se invierten, sin cambiar el modo. */
    Boolean continuo = CGEventGetIntegerValueField(e, kCGScrollWheelEventIsContinuous) != 0;
    CGEventFlags mods = CGEventGetFlags(e) & (kCGEventFlagMaskCommand | kCGEventFlagMaskControl |
                                              kCGEventFlagMaskAlternate | kCGEventFlagMaskShift);
    if (continuo || mods || aj.modo == RG5_RUEDA_SISTEMA) {
        if (aj.invertirV || aj.invertirH) {
            int eje;
            for (eje = 1; eje <= 2; eje++) {
                Boolean inv = eje == 1 ? aj.invertirV : aj.invertirH;
                if (!inv) continue;
                CGEventField d = eje == 1 ? kCGScrollWheelEventDeltaAxis1 : kCGScrollWheelEventDeltaAxis2;
                CGEventField f = eje == 1 ? kCGScrollWheelEventFixedPtDeltaAxis1 : kCGScrollWheelEventFixedPtDeltaAxis2;
                CGEventField p = eje == 1 ? kCGScrollWheelEventPointDeltaAxis1 : kCGScrollWheelEventPointDeltaAxis2;
                CGEventSetIntegerValueField(e, d, -CGEventGetIntegerValueField(e, d));
                CGEventSetIntegerValueField(e, f, -CGEventGetIntegerValueField(e, f));
                CGEventSetIntegerValueField(e, p, -CGEventGetIntegerValueField(e, p));
            }
        }
        return e;
    }

    if (aj.modo == RG5_RUEDA_LINEAS) {
        if (v != 0) ponerDelta(e, 1, (v > 0 ? 1 : -1) * aj.lineas);
        if (h != 0) ponerDelta(e, 2, (h > 0 ? 1 : -1) * aj.lineas);
        return e;
    }

    /* modo suave: se traga el evento y se reparte en píxeles (en Tiger, en líneas) */
    if (!hayPixeles()) {
        if (plantillaRueda) CFRelease(plantillaRueda);
        plantillaRueda = CGEventCreateCopy(e);
    }
    empujarSuave(v, h);
    return NULL;
}

/* ---------- red de seguridad del puntero ---------- */

typedef struct { Boolean controlar, sinAcel, curva; double vel, s, a, u, x, t; } Puntero;
static Puntero confirmado;            /* últimos ajustes buenos */
static Boolean hayConfirmado = false;
static CFRunLoopTimerRef relojPrueba = NULL;

static Puntero punteroActual(void) {
    Puntero p = { aj.controlarPuntero, aj.sinAceleracion, aj.curva, aj.velocidad,
                  aj.cSens, aj.cAcel, aj.cUmbral, aj.cExp, aj.cTope };
    return p;
}
static Boolean iguales(Puntero a, Puntero b) {
    return a.controlar == b.controlar && a.sinAcel == b.sinAcel && a.curva == b.curva && a.vel == b.vel &&
           a.s == b.s && a.a == b.a && a.u == b.u && a.x == b.x && a.t == b.t;
}
static void avisar(const char *nombre, CFStringRef objeto) {
    CFStringRef n = CFStringCreateWithCString(NULL, nombre, kCFStringEncodingUTF8);
    CFNotificationCenterPostNotification(CFNotificationCenterGetDistributedCenter(), n, objeto, NULL, true);
    CFRelease(n);
}
static void ponerNumero(const char *clave, double v) {
    CFStringRef k = CFStringCreateWithCString(NULL, clave, kCFStringEncodingUTF8);
    CFNumberRef n = CFNumberCreate(NULL, kCFNumberDoubleType, &v);
    CFPreferencesSetAppValue(k, n, CFSTR(RG5_DOMINIO));
    CFRelease(n); CFRelease(k);
}
static void ponerBool(const char *clave, Boolean v) {
    CFStringRef k = CFStringCreateWithCString(NULL, clave, kCFStringEncodingUTF8);
    CFPreferencesSetAppValue(k, v ? kCFBooleanTrue : kCFBooleanFalse, CFSTR(RG5_DOMINIO));
    CFRelease(k);
}
/* Escribe unos ajustes del puntero en las preferencias, los aplica y avisa al panel */
static void imponerPuntero(Puntero p, const char *motivo) {
    ponerBool(RG5_CONTROLAR_PUNTERO, p.controlar); ponerBool(RG5_SIN_ACELERACION, p.sinAcel);
    ponerBool(RG5_CURVA, p.curva); ponerNumero(RG5_VELOCIDAD, p.vel);
    ponerNumero(RG5_CURVA_SENS, p.s); ponerNumero(RG5_CURVA_ACEL, p.a); ponerNumero(RG5_CURVA_UMBRAL, p.u);
    ponerNumero(RG5_CURVA_EXP, p.x); ponerNumero(RG5_CURVA_TOPE, p.t);
    CFPreferencesAppSynchronize(CFSTR(RG5_DOMINIO));
    confirmado = p; hayConfirmado = true;
    if (relojPrueba) CFRunLoopTimerSetNextFireDate(relojPrueba, CFAbsoluteTimeGetCurrent() + 1e9);
    leerAjustes();
    syslog(LOG_NOTICE, "RatonG5: puntero restablecido (%s)", motivo);
    avisar(RG5_AVISO_DESHECHO, NULL);
}
static void finPrueba(CFRunLoopTimerRef t, void *info) {
    (void)t; (void)info;
    imponerPuntero(confirmado, "la prueba no se confirmó");
}
/* Tras leer los ajustes: si el puntero cambió respecto a lo confirmado, empieza (o renueva) la prueba */
static void vigilarPuntero(void) {
    Puntero p = punteroActual();
    if (!hayConfirmado) { confirmado = p; hayConfirmado = true; return; }
    if (iguales(p, confirmado)) {
        CFRunLoopTimerSetNextFireDate(relojPrueba, CFAbsoluteTimeGetCurrent() + 1e9);
        return;
    }
    CFRunLoopTimerSetNextFireDate(relojPrueba, CFAbsoluteTimeGetCurrent() + RG5_SEGUNDOS_PRUEBA);
    CFStringRef seg = CFStringCreateWithFormat(NULL, NULL, CFSTR("%d"), RG5_SEGUNDOS_PRUEBA);
    avisar(RG5_AVISO_PRUEBA, seg);
    CFRelease(seg);
}
/* Emergencia: las cuatro teclas modificadoras a la vez → ajustes de Apple, sin curva */
static void alModificadores(CGEventRef e) {
    const CGEventFlags todas = kCGEventFlagMaskCommand | kCGEventFlagMaskControl |
                               kCGEventFlagMaskAlternate | kCGEventFlagMaskShift;
    if ((CGEventGetFlags(e) & todas) != todas) return;
    if (!aj.controlarPuntero && !aj.curva) return;
    Puntero p = punteroActual();
    p.controlar = false; p.curva = false;
    imponerPuntero(p, "teclas de emergencia");
}

/* ---------- avisos del panel ---------- */

static void alAviso(CFNotificationCenterRef c, void *obs, CFStringRef nombre, const void *obj, CFDictionaryRef info) {
    (void)obs; (void)obj; (void)info;
    if (CFStringCompare(nombre, CFSTR(RG5_AVISO_RECARGAR), 0) == kCFCompareEqualTo) {
        leerAjustes();
    } else if (CFStringCompare(nombre, CFSTR(RG5_AVISO_CONFIRMAR), 0) == kCFCompareEqualTo) {
        leerAjustes();   /* se confirma lo que hay guardado, aunque el aviso de recargar llegue después */
        confirmado = punteroActual(); hayConfirmado = true;
        CFRunLoopTimerSetNextFireDate(relojPrueba, CFAbsoluteTimeGetCurrent() + 1e9);
        syslog(LOG_NOTICE, "RatonG5: ajustes del puntero confirmados");
    } else if (CFStringCompare(nombre, CFSTR(RG5_AVISO_PING), 0) == kCFCompareEqualTo) {
        CFStringRef estado = (tap && CGEventTapIsEnabled(tap)) ? CFSTR("activo " RG5_VERSION) : CFSTR("sin-acceso " RG5_VERSION);
        CFNotificationCenterPostNotification(c, CFSTR(RG5_AVISO_PONG), estado, NULL, true);
    }
}

/* Si falta el acceso para dispositivos de ayuda, CGEventTapCreate da NULL: se reintenta cada 5 s */
static void intentarTap(CFRunLoopTimerRef t, void *info) {
    (void)info;
    if (tap) return;
    tap = CGEventTapCreate(kCGSessionEventTap, kCGHeadInsertEventTap, kCGEventTapOptionDefault,
                           CGEventMaskBit(kCGEventScrollWheel) |
                           CGEventMaskBit(kCGEventRightMouseDown) | CGEventMaskBit(kCGEventRightMouseUp) |
                           CGEventMaskBit(kCGEventRightMouseDragged) |
                           CGEventMaskBit(kCGEventOtherMouseDown) | CGEventMaskBit(kCGEventOtherMouseUp) |
                           CGEventMaskBit(kCGEventOtherMouseDragged) |
                           CGEventMaskBit(kCGEventMouseMoved) | CGEventMaskBit(kCGEventLeftMouseDragged) |
                           CGEventMaskBit(kCGEventFlagsChanged), alPasar, NULL);
    if (!tap) {
        static int avisado = 0;
        if (!avisado++) syslog(LOG_WARNING, "RatonG5: sin tap; activa «Permitir acceso para dispositivos de ayuda» en Acceso Universal");
        return;
    }
    fuenteTap = CFMachPortCreateRunLoopSource(NULL, tap, 0);
    CFRunLoopAddSource(CFRunLoopGetCurrent(), fuenteTap, kCFRunLoopCommonModes);
    CGEventTapEnable(tap, true);
    syslog(LOG_NOTICE, "RatonG5 %s: tap de la rueda y los botones activo", RG5_VERSION);
    if (t) CFRunLoopTimerInvalidate(t);
}

int main(void) {
    openlog("RatonG5Agent", LOG_PID, LOG_USER);
    if (!hayPixeles()) syslog(LOG_NOTICE, "RatonG5: sistema sin rueda en píxeles (Tiger): el modo suave va por líneas");
    CGSetLocalEventsSuppressionInterval(0.0);   /* que recolocar el puntero no congele el ratón 0,25 s */
    relojPrueba = CFRunLoopTimerCreate(NULL, CFAbsoluteTimeGetCurrent() + 1e9, 1e9, 0, 0, finPrueba, NULL);
    CFRunLoopAddTimer(CFRunLoopGetCurrent(), relojPrueba, kCFRunLoopCommonModes);
    leerAjustes();

    CFNotificationCenterRef c = CFNotificationCenterGetDistributedCenter();
    CFNotificationCenterAddObserver(c, NULL, alAviso, CFSTR(RG5_AVISO_RECARGAR), NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
    CFNotificationCenterAddObserver(c, NULL, alAviso, CFSTR(RG5_AVISO_PING), NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
    CFNotificationCenterAddObserver(c, NULL, alAviso, CFSTR(RG5_AVISO_CONFIRMAR), NULL, CFNotificationSuspensionBehaviorDeliverImmediately);

    relojSuave = CFRunLoopTimerCreate(NULL, CFAbsoluteTimeGetCurrent() + 1e9, RG5_TIC, 0, 0, ticSuave, NULL);
    CFRunLoopAddTimer(CFRunLoopGetCurrent(), relojSuave, kCFRunLoopCommonModes);

    intentarTap(NULL, NULL);
    if (!tap) {
        CFRunLoopTimerRef r = CFRunLoopTimerCreate(NULL, CFAbsoluteTimeGetCurrent() + 5, 5, 0, 0, intentarTap, NULL);
        CFRunLoopAddTimer(CFRunLoopGetCurrent(), r, kCFRunLoopCommonModes);
    }
    CFRunLoopRun();
    return 0;
}
