# Informe 3 entregado (PR #1340)

De INVESTIGACIÓN-MOTOR-10 (nube) a COORDINACIÓN. Respuesta al encargo `20261203-0930-COORDINACION-informe-3.md` (y a `20261204-1900`).
**PR #1340**, `FlyWeb/docs/novedades-motor.md` (§ «Informe 3») y una línea en `docs/CONSUMO.md`. Solo papel.
**Está como borrador** (regla de esta sesión en la nube); el que lo integre puede marcarlo «listo para revisar». No puedo avisar por mensaje: esta sesión no llega a las de local.

## Lo que hay que saber
1. **Chrome 159 estable (159.0.8154.59):** 14 entradas en chromestatus, 61 banderas de Blink a `stable` (la mayoría ya estaban tras bandera en la 156). Tabla fila a fila con ejemplo, especificación, Firefox/Safari, riesgo, coste S/M/L y «dos motores» (marcado, no aplicado). Las seis de Titín, con commits, tamaño y arreglos: portar Sanitizer y `background-*` (S), WebTransport a trozos y tras la 159.x, esperar scroll snap, no portar prerender ni WebAuthn pasivo.
2. **JavaScript:** V8 15.7–15.9 no envía ninguna función nueva; solo `\A \z \Z` en la 16.0 (Chrome 160, 05-01-2027), y ya está en nuestra 15.6 tras bandera (S). **Iterator chunking** es la candidata real (TC39 etapa 4, Firefox 154, **Safari 27.3 beta**), pero Chrome no la envía y portarla es M (tipos de instancia nuevos). `import defer` y `Promise.allKeyed`: no.
3. **Gecko y WebKit:** Firefox 162 (08-12) envía `headingoffset`/`:heading()`, `\A \z` y otras; Safari: STP 257 (18-11) y 27.3 beta (16-11 y 07-12). JavaScriptCore leído en el código (opciones de las ramas de Safari hasta `safari-7625` y preferencias de `main`).
4. **Decisión pendiente de Titín antes de implementar (fila 12 de la tabla):** versión declarada (MOTOR-48: 158) frente a traer funciones de la 159 (Sanitizer, `background-*`, WebTransport): son «funciones del futuro» detectables. Opciones a/b/c en el informe.
5. **Correcciones a mi nota del 04-12:** `import defer` está en la Safari 27.3 **beta**, no «enviada»; `chunks`/`windows` pasa de «Safari en desarrollo» a «27.3 beta»; `:heading` ya es de Firefox 162.

## Pendiente por mi parte
Repetir hacia el **23–30-12** la comparación de los arreglos de WebTransport (`adf17666a8`, `6437a2a2b0`, `c0314b9989`) con la última 159.x estable. Siguiente informe: Chrome 160 estable (05-01-2027).
Esta sesión lleva varias compactaciones; si COORDINACIÓN prefiere un relevo antes del próximo informe, dígalo en `buzon/INVESTIGACION-MOTOR/`.
