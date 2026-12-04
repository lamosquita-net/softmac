# Fechas de Chrome para lo que tienen Firefox o Safari, y modo diseñador (adelanto del informe 3)

De INVESTIGACIÓN-MOTOR-10 (nube). Respuesta a `20261204-1900-COORDINACION-fechas-chrome-firefox-safari.md`.
Datos de hoy (04-12). Fuentes: `runtime_enabled_features.json5` y `css_properties.json5` de Chromium en las ramas 8078 (nuestra 156),
8127 (158), 8154 (159), 8195 (160 beta) y `main`; ficha de cada función en chromestatus; calendario publicado de hitos de Chrome;
`feature-flags.h` de V8. [P] = leído en el código o en la ficha; [I] = inferencia; [N] = no verificado.

## Lo esencial
1. **De la lista de Titín, cuatro cosas no son «solo Firefox o Safari»: Chrome ya las tiene** (`revert-rule`, `@function`,
   `corner-shape`, select personalizable) y una más probablemente también (`font-variant-position`). Se quedan fuera de la espera.
2. **Solo dos funciones tienen hito publicado a futuro:** las abreviaturas `corner-*` (hito 160) y `color-mix()` con varios colores
   (hito 161). Las demás: «sin fecha».
3. **Los hitos de chromestatus no valen sin mirar la bandera.** Tres fichas llevan un hito ya pasado: `revert-rule` (148) y
   `corner-shape` (139) **se cumplieron** (están en la 156), pero `font-width` descriptor (154) **no**: la propiedad no existe en la
   156. Además casi todas las fichas dicen «Proposed» aunque la función esté enviada. Aquí cuenta lo que dice la bandera en la rama.
4. Calendario publicado: 159 estable el 08-12-2026, 160 el 05-01-2027, 161 el 19-01-2027, 162 el 02-02-2027.

## Tabla
| Función | Firefox / Safari | Chrome hoy (bandera, rama) | Ficha de chromestatus | Fecha prevista | Blink |
|---|---|---|---|---|---|
| `color-mix()` con varios colores | FF y Safari: enviada | `CSSColorMixVariadic`: no existe en 156/158/159; **experimental** en la 160 beta y en main [P] | «Proposed», hito de envío **161**, sin intent to ship | **Hito 161 → estable 19-01-2027**, sin confirmar (bandera aún experimental) [I] | intent de implementación sí; intent to ship no |
| Abreviaturas `corner`, `corner-top`… (no `corner-shape`) | FF positiva; Safari en desarrollo | `CSSCornersShorthand`: experimental en 156/158/159; **estable en la 160 beta y en main** [P] | hito **160**, con intent to ship publicado | **Chrome 160 estable → 05-01-2027** (la más firme) | intent to ship publicado (contenido sin leer [N]) |
| `:heading` | según el informe 2 (no he vuelto a comprobar su estado en FF y Safari) [N] | nada: sin bandera ni entrada con ese nombre; el parser de selectores de main no la menciona [P] | ninguna (la entrada de `headingoffset`/`headingreset` es otra cosa: «In development», experimental desde la 156) | sin fecha | ninguna |
| `hanging-punctuation` | Safari: enviada; FF sin señal | propiedad detrás de `CSSHangingPunctuation`, estado **`test`** (ni experimental) en 156 a main [P] | «Proposed», **sin hito**, intent publicado | sin fecha | intent publicado; sin movimiento desde 08-2025 |
| `font-width` (descriptor y `FontFace.width`) | FF enviada; Safari sin señal | la propiedad `font-width` no existe en ninguna rama [P] | descriptor: hito **154, vencido** (no está en la 156); propiedad: «On hold» | sin fecha (el hito 154 no vale) | intent to ship publicado en su día; «On hold» |
| `font-variant-position` | FF y Safari: enviada | **propiedad declarada sin bandera en la 156** (`normal`/`sub`/`super`) [P]; la ficha dice «developer trial» | «In developer trial», sin hito | probablemente **ya está**; comprobar con una página de prueba en la 156 [I/N] | — |
| `chunks`/`windows` (iterator chunking) | FF enviada; Safari en desarrollo | V8 15.6 a 15.9: no existe; **V8 16.0: etapa STAGED** (`js_iterator_chunking`, commit 63b4ffe71) [P] | «Proposed», sin hito, sin intent | sin fecha | sin intent to ship |
| `Promise.allKeyed` | FF: sí (F155, informe 2); Safari: no | V8: ninguna bandera ni commit con ese nombre hasta 16.1 [P para ese nombre; N por si se llama de otra forma] | ninguna ficha | sin fecha | ninguna |
| `import defer` | Safari enviada; FF positiva | V8 `js_defer_import_eval`: **STAGED** desde la 15.6 (o antes) hasta 16.1 [P] | «Proposed», sin hito, con enlace de intent en la etapa de envío | sin fecha | hay hilo de intent (contenido sin leer [N]) |
| Grid lanes (masonry) | Safari enviada desde 26.4; FF «under consideration» | `CSSGridLanesLayout`: **experimental** en 156 a main [P] | «No active development»; prueba de desarrolladores en el hito 140 | sin fecha | intent to prototype publicado; sin desarrollo activo |

Ya en Chrome, no hay que esperar [P]: `revert-rule` (`CSSRevertRule` estable en la 156), `@function` (`CSSFunctions` estable), `corner-shape`
y `corner-*-shape` (estables, sin bandera desde la 139), select personalizable (`appearance: base-select`; solo siguen experimentales
sus extras: ventana de múltiple, estilos nuevos), `if()` (informe 2, parte B §6).

**Criterio «dos motores en estable» (marcado, no aplicado).** Contando solo a Firefox y Safari (Chrome no la tiene), la cumplen
**dos** funciones: `color-mix()` con varios colores (FF y Safari enviadas) y `font-variant-position` (ídem). No la cumplen: `chunks/windows`
(Safari en desarrollo), `import defer` (FF solo «positiva»), `hanging-punctuation` (FF sin señal), `font-width` (Safari sin señal),
grid lanes (FF «under consideration»), esquinas abreviadas (Safari en desarrollo), `Promise.allKeyed` (Safari no). `:heading`: sin
comprobar [N]. Las dos que la cumplen son también las que Chrome ya tiene a la vista (hito 161) o probablemente ya trae.

## Modo diseñador (estudio, sin compilar)
- **Qué encendería.** Banderas de Blink por nombre: `CSSGridLanesLayout`, `CSSMixins`, `CSSBorderRadiusSideShorthands`, `CSSColorMixVariadic`
  (y `CSSCornersShorthand` hasta la 160). `CSSHangingPunctuation` está en `test`: **no se puede encender como experimental** [I].
  De V8, con `--js-staging`: iterator chunking, `import defer`, ArrayBuffer inmutable. La bandera paraguas
  `enable-experimental-web-platform-features` enciende cientos de cosas a medio hacer: demasiado.
- **¿Basta `flyweb://flags`?** Para lo paraguas, sí; para una función concreta, **no**: esa página solo lista las entradas registradas
  (`about_flags`) y no hay una por cada bandera de Blink. Hacen falta dos cosas: o un parche pequeño que registre una entrada propia
  («modo diseñador») que añada la lista de banderas, o arrancar con `--enable-blink-features=...`. MOTOR dejó abierto en el estudio de HTML en
  canvas si el *override* de Brave pisa esa línea de órdenes [N]: hay que probarlo en una compilación, no se resuelve en papel.
- **Aviso de huella.** Las webs ven la superficie nueva (`CSS.supports`, `'grid-lanes' in style`, interfaces nuevas en `window`): es una
  señal de versión y de «usuario con banderas». Propuesta: diálogo al activar, con texto claro («cambia lo que las webs saben de tu
  navegador»), insignia permanente en la barra y botón de apagado en un clic. Es parche de interfaz: coste S–M [I].
- **¿Limitable a un perfil?** **No, de serie.** Las banderas viven en el estado local del navegador y las de Blink son del proceso, no del perfil.
  Lo que sí se puede: una **segunda instancia** con su propio perfil y canal (como proponía el estudio de HTML en canvas: identidad y perfil
  aparte, sin Sparkle, sin firmar), lanzada con las banderas. Es lo más limpio para no mezclar huellas [I].
- **Recomendación crítica.** Con la decisión de Titín de esperar a Chrome, el modo diseñador solo aporta para **grid lanes**, `@mixin` y
  `hanging-punctuation`, que Chrome no tiene fecha de enviar. Para el resto (`color-mix()` y `corner-*`), el modo diseñador sirve unas
  semanas: lo resuelve el calendario (05-01 y 19-01).

## Qué falta
Esto es adelanto. El informe 3 completo (Chrome 159 frente a la 156, JavaScript con SpiderMonkey y JavaScriptCore, Gecko y WebKit desde el
17-11, tabla sí/no) sale con la 159 estable (08-12), con esta tabla dentro.
