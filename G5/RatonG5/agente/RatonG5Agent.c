/* RatonG5Agent — agente de usuario para el ratón en Mac OS X 10.5 (PowerPC).
 *
 * - Rueda: sentido invertible y modo «líneas» (N líneas por paso) o «suave»
 *   (cada paso se reparte en eventos de píxeles durante unos 160 ms, con frenado).
 * - Puntero: velocidad y aceleración del sistema (IOHID) con más margen que el panel de Apple.
 *
 * Usa un CGEventTap de sesión (necesita «Permitir acceso para dispositivos de ayuda»).
 * Lo arranca launchd (~/Library/LaunchAgents/net.softmac.ratong5.agent.plist).
 * Compilar: ver ../compilar.sh (gcc-4.2, -arch ppc, SDK 10.5). */

#include <ApplicationServices/ApplicationServices.h>
#include <IOKit/hidsystem/IOHIDLib.h>
#include <IOKit/hidsystem/IOHIDParameter.h>
#include <IOKit/hidsystem/event_status_driver.h>
#include <math.h>
#include <stdio.h>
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
} Ajustes;

static Ajustes aj;
static CFMachPortRef tap = NULL;
static CFRunLoopSourceRef fuenteTap = NULL;
static CFRunLoopTimerRef relojSuave = NULL;
static double pendienteV = 0, pendienteH = 0;   /* píxeles que faltan por enviar */
static double restoV = 0, restoH = 0;           /* fracciones acumuladas */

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

static void aplicarPuntero(void) {
    if (!aj.controlarPuntero) return;
    NXEventHandle h = NXOpenEventStatus();
    if (!h) { syslog(LOG_WARNING, "RatonG5: no se pudo abrir IOHIDSystem"); return; }
    double valor = aj.sinAceleracion ? -1.0 : aj.velocidad;
    kern_return_t r = IOHIDSetAccelerationWithKey(h, CFSTR(kIOHIDMouseAccelerationType), valor);
    NXCloseEventStatus(h);
    syslog(LOG_NOTICE, "RatonG5: aceleración del ratón = %.2f (%s)", valor, r == KERN_SUCCESS ? "bien" : "error");
}

static void leerAjustes(void) {
    CFPreferencesAppSynchronize(CFSTR(RG5_DOMINIO));
    aj.invertirV        = leerBool(RG5_INVERTIR_V, false);
    aj.invertirH        = leerBool(RG5_INVERTIR_H, false);
    aj.modo             = (int)leerReal(RG5_MODO_RUEDA, RG5_RUEDA_SUAVE, 0, 2);
    aj.lineas           = leerReal(RG5_LINEAS, 3, 1, 12);
    aj.pixeles          = leerReal(RG5_SUAVE_PIXELES, 60, 10, 200);
    aj.duracionMs       = leerReal(RG5_SUAVE_DURACION, 160, 60, 500);
    aj.controlarPuntero = leerBool(RG5_CONTROLAR_PUNTERO, false);
    aj.velocidad        = leerReal(RG5_VELOCIDAD, 1.5, 0, 6);
    aj.sinAceleracion   = leerBool(RG5_SIN_ACELERACION, false);
    pendienteV = pendienteH = restoV = restoH = 0;
    aplicarPuntero();
    syslog(LOG_NOTICE, "RatonG5: ajustes: modo %d, invertir %d/%d, líneas %.1f, suave %.0f px %.0f ms",
           aj.modo, aj.invertirV, aj.invertirH, aj.lineas, aj.pixeles, aj.duracionMs);
}

/* ---------- desplazamiento suave ---------- */

static void enviarPixeles(int32_t dy, int32_t dx) {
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
    if (nuevoV * pendienteV < 0) { pendienteV = 0; restoV = 0; }
    if (nuevoH * pendienteH < 0) { pendienteH = 0; restoH = 0; }
    pendienteV += nuevoV; pendienteH += nuevoH;
    CFRunLoopTimerSetNextFireDate(relojSuave, CFAbsoluteTimeGetCurrent());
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
    if (tipo != kCGEventScrollWheel) return e;
    if (CGEventGetIntegerValueField(e, kCGEventSourceUserData) == RG5_MARCA) return e;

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

    /* modo suave: se traga el evento y se reparte en píxeles */
    empujarSuave(v, h);
    return NULL;
}

/* ---------- avisos del panel ---------- */

static void alAviso(CFNotificationCenterRef c, void *obs, CFStringRef nombre, const void *obj, CFDictionaryRef info) {
    (void)obs; (void)obj; (void)info;
    if (CFStringCompare(nombre, CFSTR(RG5_AVISO_RECARGAR), 0) == kCFCompareEqualTo) {
        leerAjustes();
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
                           CGEventMaskBit(kCGEventScrollWheel), alPasar, NULL);
    if (!tap) {
        static int avisado = 0;
        if (!avisado++) syslog(LOG_WARNING, "RatonG5: sin tap; activa «Permitir acceso para dispositivos de ayuda» en Acceso Universal");
        return;
    }
    fuenteTap = CFMachPortCreateRunLoopSource(NULL, tap, 0);
    CFRunLoopAddSource(CFRunLoopGetCurrent(), fuenteTap, kCFRunLoopCommonModes);
    CGEventTapEnable(tap, true);
    syslog(LOG_NOTICE, "RatonG5 %s: tap de la rueda activo", RG5_VERSION);
    if (t) CFRunLoopTimerInvalidate(t);
}

int main(void) {
    openlog("RatonG5Agent", LOG_PID, LOG_USER);
    leerAjustes();

    CFNotificationCenterRef c = CFNotificationCenterGetDistributedCenter();
    CFNotificationCenterAddObserver(c, NULL, alAviso, CFSTR(RG5_AVISO_RECARGAR), NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
    CFNotificationCenterAddObserver(c, NULL, alAviso, CFSTR(RG5_AVISO_PING), NULL, CFNotificationSuspensionBehaviorDeliverImmediately);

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
