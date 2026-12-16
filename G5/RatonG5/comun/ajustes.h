/* RatonG5 — claves de ajustes compartidas por el agente y el panel.
 * Dominio de preferencias: ~/Library/Preferences/net.softmac.ratong5.plist */
#ifndef RATONG5_AJUSTES_H
#define RATONG5_AJUSTES_H

#define RG5_VERSION            "0.3.1"
#define RG5_DOMINIO            "net.softmac.ratong5"

/* Avisos entre el panel y el agente (centro de notificaciones distribuido) */
#define RG5_AVISO_RECARGAR     "net.softmac.ratong5.recargar"
#define RG5_AVISO_PING         "net.softmac.ratong5.ping"
#define RG5_AVISO_PONG         "net.softmac.ratong5.pong"
/* Red de seguridad del puntero (0.3.1): el agente avisa de una prueba pendiente (objeto = segundos),
 * el panel confirma, y si no llega la confirmación el agente deshace y avisa. */
#define RG5_AVISO_PRUEBA       "net.softmac.ratong5.prueba"
#define RG5_AVISO_CONFIRMAR    "net.softmac.ratong5.confirmar"
#define RG5_AVISO_DESHECHO     "net.softmac.ratong5.deshecho"
#define RG5_SEGUNDOS_PRUEBA    15

/* Rueda */
#define RG5_INVERTIR_V         "InvertirVertical"     /* bool, por defecto NO */
#define RG5_INVERTIR_H         "InvertirHorizontal"   /* bool, por defecto NO */
#define RG5_MODO_RUEDA         "ModoRueda"            /* entero: 0 sistema, 1 líneas, 2 suave (defecto 2) */
#define RG5_LINEAS             "LineasPorPaso"        /* real 1–12, defecto 3 */
#define RG5_SUAVE_PIXELES      "PixelesPorPaso"       /* real 10–200, defecto 60 */
#define RG5_SUAVE_DURACION     "DuracionSuaveMs"      /* real 60–500, defecto 160 */

/* Puntero */
#define RG5_CONTROLAR_PUNTERO  "ControlarPuntero"     /* bool, defecto NO: no tocar lo del sistema */
#define RG5_VELOCIDAD          "Velocidad"            /* real 0.2–6 (el panel de Apple llega a 3), defecto 1.5 */
#define RG5_SIN_ACELERACION    "SinAceleracion"       /* bool: movimiento lineal (aceleración -1) */

/* Curva propia (0.3): el sistema pasa a lineal y el agente aplica
 *   ganancia = sensibilidad · (1 + aceleración · max(0, v − umbral)^exponente), como mucho «tope»
 * con v = recorrido del ratón en el evento (cuentas del ratón). */
#define RG5_CURVA              "CurvaPropia"          /* bool, defecto NO */
#define RG5_CURVA_SENS         "CurvaSensibilidad"    /* real 0.2–4, defecto 1 */
#define RG5_CURVA_ACEL         "CurvaAceleracion"     /* real 0–2, defecto 0.4 */
#define RG5_CURVA_UMBRAL       "CurvaUmbral"          /* real 0–10, defecto 2 */
#define RG5_CURVA_EXP          "CurvaExponente"       /* real 1–3, defecto 1.5 */
#define RG5_CURVA_TOPE         "CurvaTope"            /* real 1–10, defecto 6 */

/* Botones: claves con el número de botón de CoreGraphics (1 derecho, 2 central, 3 y 4 = botones 4 y 5).
 * El izquierdo (0) no se reasigna nunca. Se forman con rg5ClaveBoton(). */
#define RG5_BOTON_PRIMERO      1
#define RG5_BOTON_ULTIMO       4
#define RG5_BOTON_ACCION       "Accion"   /* entero, ver enum */
#define RG5_BOTON_TECLA        "Tecla"    /* entero: código de tecla virtual del atajo */
#define RG5_BOTON_MODS         "Mods"     /* entero: modificadores del atajo (máscaras de CGEventFlags) */
#define RG5_BOTON_APP          "App"      /* texto: ruta de la aplicación */
#define RG5_BOTON_TEXTO        "Texto"    /* texto: el atajo tal como se muestra en el panel */
/* p. ej. rg5ClaveBoton(buf, 2, RG5_BOTON_ACCION) → "Boton2Accion" */
#define rg5ClaveBoton(buf, n, campo) (snprintf((buf), sizeof(buf), "Boton%d%s", (n), (campo)), (buf))

enum {
    RG5_ACC_NORMAL = 0, RG5_ACC_CLIC_IZQ, RG5_ACC_CLIC_DER, RG5_ACC_CLIC_CENTRAL,
    RG5_ACC_ATRAS, RG5_ACC_ADELANTE,
    RG5_ACC_EXPOSE_TODAS, RG5_ACC_EXPOSE_APP, RG5_ACC_ESCRITORIO, RG5_ACC_DASHBOARD,
    RG5_ACC_ATAJO, RG5_ACC_ABRIR_APP,
    RG5_ACC_DOBLE_CLIC,          /* 0.2.1: va al final para no mover los números ya guardados */
    RG5_ACC_TOTAL
};

enum { RG5_RUEDA_SISTEMA = 0, RG5_RUEDA_LINEAS = 1, RG5_RUEDA_SUAVE = 2 };

#endif
