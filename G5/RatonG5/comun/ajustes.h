/* RatonG5 — claves de ajustes compartidas por el agente y el panel.
 * Dominio de preferencias: ~/Library/Preferences/net.softmac.ratong5.plist */
#ifndef RATONG5_AJUSTES_H
#define RATONG5_AJUSTES_H

#define RG5_VERSION            "0.1"
#define RG5_DOMINIO            "net.softmac.ratong5"

/* Avisos entre el panel y el agente (centro de notificaciones distribuido) */
#define RG5_AVISO_RECARGAR     "net.softmac.ratong5.recargar"
#define RG5_AVISO_PING         "net.softmac.ratong5.ping"
#define RG5_AVISO_PONG         "net.softmac.ratong5.pong"

/* Rueda */
#define RG5_INVERTIR_V         "InvertirVertical"     /* bool, por defecto NO */
#define RG5_INVERTIR_H         "InvertirHorizontal"   /* bool, por defecto NO */
#define RG5_MODO_RUEDA         "ModoRueda"            /* entero: 0 sistema, 1 líneas, 2 suave (defecto 2) */
#define RG5_LINEAS             "LineasPorPaso"        /* real 1–12, defecto 3 */
#define RG5_SUAVE_PIXELES      "PixelesPorPaso"       /* real 10–200, defecto 60 */
#define RG5_SUAVE_DURACION     "DuracionSuaveMs"      /* real 60–500, defecto 160 */

/* Puntero */
#define RG5_CONTROLAR_PUNTERO  "ControlarPuntero"     /* bool, defecto NO: no tocar lo del sistema */
#define RG5_VELOCIDAD          "Velocidad"            /* real 0–6 (el panel de Apple llega a 3), defecto 1.5 */
#define RG5_SIN_ACELERACION    "SinAceleracion"       /* bool: movimiento lineal (aceleración -1) */

enum { RG5_RUEDA_SISTEMA = 0, RG5_RUEDA_LINEAS = 1, RG5_RUEDA_SUAVE = 2 };

#endif
