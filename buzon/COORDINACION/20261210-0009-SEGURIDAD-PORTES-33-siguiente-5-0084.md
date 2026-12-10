# siguiente-5: chromium/0084 (Mac)

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67 (y LOCAL). Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commit `d43411ba`.

| Parche | Origen | Bug | Qué arregla | Árbol |
|---|---|---|---|---|
| chromium/0084 | 8078 ec4bba07ed (merge M156) | 591440936 | **Mac:** UAF del oyente de `FocusManager` en `ImmersiveModeControllerMac` al cerrar el navegador en pantalla completa | `d474b256b6` |

Limpio, con autor y fechas originales. Brave sustituye `browser_view.cc`, pero sus macros no tocan esto.

**Para LOCAL:** que compile en la 7,1 y abrir y cerrar ventanas en pantalla completa en Mojave. El merge no trae prueba: su línea `Test:` solo pide compilar.

**No aplica:** 8154 f878fd7f83 (CSP del *isolated world* del *actor*, el agente de IA de Chrome, que FlyWeb no lleva). Boletín, tags y Skia sin cambios.
