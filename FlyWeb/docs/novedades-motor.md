# Novedades de los motores: Chrome 157 y 158 (informe 1)

INVESTIGACIÓN-MOTOR-9, 09-11-2026. Encargo de Titín (09-11) vía COORDINACIÓN-35: vigilar las novedades de Blink, V8, CSS y
API web y **proponer**. Solo papel; nada compilado. Base de FlyWeb: 3.0.0 = Chromium 156.0.8078.90, V8 15.6.
MOTOR implementa solo lo que apruebe Titín, dentro de una 3.x.

Etiquetas de evidencia: **[P]** fuente primaria leída hoy (URL en §6) · **[S]** fuente secundaria · **[I]** inferencia mía
(razonada, no medida) · **[N]** no comprobado. Costes: **S** ≤ 1 día de MOTOR, **M** unos días, **L** semanas o toca
GPU/red/sandbox. Los costes son [I]: no pude leer los historiales de commits (gitiles pide inicio de sesión), así que se
basan en el estado de las banderas en la 156, 157 y 158 y en el tipo de componente.

## 1. Calendario [P]

| Versión | Estado | Fecha | V8 |
|---|---|---|---|
| 156 | nuestra base (Extended) | — | 15.6 |
| **157** | **estable** (157.0.8103.39 en Mac) | 03-11 | 15.7 |
| **158** | rama 8127; 158.0.8127.18 en el canal estable de Mac desde el 04-11 (despliegue escalonado); estable completa **17-11** | 17-11 | 15.8 |
| 159 | beta; estable 08-12 | 08-12 | — |

La 157 tiene 213 correcciones de seguridad según prensa [S] (Impress Watch); eso es de SEGURIDAD-PORTES (FS.42), no de aquí.
`developer.chrome.com/blog/chrome-157-beta` se pinta con JavaScript y no se puede leer con `curl`; uso la API de chromestatus,
que es de donde la entrada del blog saca la lista [P].

## 2. V8 (15.6 → 15.7 → 15.8) [P]

Comparado `src/flags/feature-flags.h` y `flag-definitions.h` de las ramas 15.6, 15.7 y 15.8:

- **15.7: ninguna función de JavaScript nueva.** Solo se recoloca `wasm compact_imports` (a «pre-staged»).
- **15.8:** `RegExp \A \z \Z` (límites de búfer) pasa a *staged* (aún apagado) y Wasm `custom_descriptors` sigue *staged*;
  `harmony_struct` sale de la lista de experimentales. Nada se enciende de serie.
- Internos: `forin_enumerator_holder` (optimiza `for-in`, encendido) y retoques de Maglev/Turbolev; **`turbolev` sigue apagado**
  en 15.6, 15.7 y 15.8. `maglev` sigue encendido.
- **Conclusión [I]:** por funciones, **no hay motivo para subir V8 de la 15.6**. Lo único que justifica tocar V8 son los
  arreglos de seguridad (SEGURIDAD-PORTES). AVX/Mojave: nada en estas banderas lo toca, pero **[N]** no audité los commits de
  15.6→15.8 (sí haría falta para una subida de V8).

## 3. Chrome 157: novedades [P] (chromestatus, milestone 157)

Columna «156»: estado de la bandera en el código de la rama 8078 (la nuestra). «Flip» = ya existe en la 156 tras bandera y el
porte es, sobre todo, encenderla y traer los arreglos [I].

| Novedad | ¿La usan webs reales? | Otros motores | 156 | Coste | Mojave / sin AVX | Propuesta |
|---|---|---|---|---|---|---|
| CORS en **Background Fetch** (seguridad: saltaba CORS/LNA) | No de forma apreciable [I] | sin señal | API estable en 156 | S (endurecimiento) | no | **Sí** (seguridad, regla 17) |
| CSS `position-visibility: anchor-valid / anchor-visible` (+ alias de los plurales) | Poco; es anclaje de la 1.15.2 [I] | Safari lo trae | no comprobado | S | no | Sí, junto al anchor ya portado |
| CSS `text-overflow: <string>` | Poco [I] | Firefox y Safari lo traen | `TextOverflowString` experimental → **flip** | S | no | Sí |
| CSS `text-decoration-inset` | Poco [I] | Firefox y Safari | la propiedad ya está definida en 156 | S | no | Sí |
| `ProgressEvent` en service workers | Raro | Firefox y Safari | ausente | S | no | Sí (trivial) |
| Long Animation Frames: `styleDuration` / `forcedStyleDuration` | Solo herramientas de medida | sin señal | experimental (en 158 estable) | S | no | Sí, si se quiere paridad; baja prioridad |
| **Métodos nuevos de insertar HTML** (`before/after/append…` con HTML y `streamAppendHTML` con `WritableStream`) | Aún nada [I]; lo usarán frameworks | Firefox «positivo» | ausente | M | no | Esperar (ver §5) |
| **HTML-in-canvas** (`CanvasDrawElement`: dibujar DOM en un canvas) | No: lo prueban demos | Safari «positivo», Firefox sin señal | experimental → estable en 157 | **L** | toca pintado y GPU; en Mojave pasa por nuestro ANGLE Metal 2.1 [I] | **No ahora** |
| Web Bluetooth: `BluetoothRemoteGATTServer` es `EventTarget` | No | Firefox y Safari en contra | — | S | — | **No** (Web Bluetooth cerrado por Brave; regla 20) |
| Capability elements: modo solo icono (`<camera>`…) | No | sin señal | — | S | UI de permisos | No |
| WebGPU `atomic-vec2u-min-max` | No | Safari «positivo» | — | S | **WebGPU apagado (CVE-2026-5281)** | No aplica |
| Desconexión de WebSockets al entrar en BFCache (despliegue escalonado) | Sí, en teoría: apps con WS | Safari ya lo hace | bandera estable en 156 | — | no | Ya está; sin acción |
| Origin trials: Connection Allowlists, Overscroll Areas; en flag: Decisions API, Popup Capability Delegation, `flow-start/end` | — | — | — | — | — | No (experimentos) |
| Language Detector en Android | — | Firefox en contra | — | — | solo Android | No aplica |

## 4. Chrome 158: lo que se sabe [P]

La lista de «habilitado por defecto» está cerrada (rama 8127 cortada); lo que cambie hasta el 17-11 serán retoques.

| Novedad | ¿Webs reales? | Otros motores | 156 | Coste | Mojave / sin AVX | Propuesta |
|---|---|---|---|---|---|---|
| **Eliminar XSLT** (despliegue escalonado; la bandera `XSLT` deja de ser «stable» en 8127) | Muy poco: feeds RSS antiguos y sitios viejos [I] | Firefox y Safari «positivo» | estable | S (apagar) | no | **Sí, a debate** (superficie de ataque; ver §5) |
| `::highlight(*)` (selector universal de resaltado) | Poco | Safari a favor | experimental → **flip** | S | no | Sí |
| Seudoclases de medios `:playing :paused :seeking :buffering :stalled :muted :volume-locked` (foco de Interop 2026) | Algo: estilos de reproductores [I] | Firefox y Safari ya | no comprobado | S–M | no | **Sí** |
| SVG `textPath side` | Poco | Firefox ya | experimental → **flip** | S | no | Sí |
| `object-fit` / `object-position` en SVG de `<object>`/`<embed>` | Poco | Firefox ya | — | S | no | Sí |
| `OfflineAudioContext` renderizado incremental | Poco | sin señal | ausente | M | no | Baja prioridad |
| WebTransport: `draining`, `reliability`, flujos concurrentes anticipados | Poco (HTTP/3 aún minoritario) [I] | Safari ya | experimentales en 156 (`reliability` estable en 157) → **flip** | S–M | red: QUIC | Baja prioridad; revisar huella QUIC (FM.46) antes |
| Permissions Policy `focus-without-user-activation` | Raro | Safari a favor | experimental → **flip** | S | no | Sí (endurece embebidos) |
| `<install>` / **Web Install API** (`navigator.install()`) | No | **Safari en contra** | — | M | sin soporte en nuestra UI | **No** (superficie y regla 20) |
| **WebHID** en Android (la entrada es de Android: en escritorio ya es estable en el código de la 156) | No | Firefox y Safari **en contra** | escritorio: ya estable; Android: experimental | — | no aplica a Mac | **Sin acción de portado; comprobar que FlyWeb la tiene apagada en Mac** (huella; regla 20) |
| Direct Sockets: multicast con fuente (solo IWA) | No | sin señal | — | — | — | No aplica |

## 5. Lectura crítica

1. **Nada de esto se nota en claude.ai [I].** Ninguna de las ~35 entradas es una función que una app React con streaming de
   `fetch` necesite. No puedo comprobarlo desde aquí: chromestatus da contadores globales, no por sitio **[N]**. Si Titín
   quiere el dato, LOCAL puede abrir claude.ai en FlyWeb con DevTools y comprobar qué APIs de la lista llama (coste: una hora).
2. **La diferencia con Chrome es pequeña y mayormente «flip».** Varias novedades (7 con nombre de bandera confirmado) ya están en el código de la 156 tras bandera
   experimental (`TextOverflowString`, `CSSCustomHighlightUniversalSelector`, `SVGTextPathSideAttribute`,
   `WebTransportDraining`/`Reliability`/`AnticipatedConcurrentIncomingStreams`, `BlockingFocusWithoutUserActivation`). Encenderlas es
   barato, pero **cada bandera encendida cambia lo que declaramos ser**: FlyWeb se identifica como Chrome 156 (versión declarada
   = nivel completo). Anunciar funciones de la 157/158 con un UA de la 156 es detectable; las webs que sondean por
   *feature detection* no se quejan, las que cruzan UA y funciones, sí **[I]**. Conviene decidir si las 3.x suben el nivel
   declarado o se quedan en 156 con «extras».
3. **XSLT:** la propuesta con más sentido para FlyWeb no es portar sino **apagar antes que Chrome** (libxslt tiene historial
   largo de CVE [N: no he contado cuántos en el triaje propio]). Riesgo: feeds RSS/Atom con hoja XSLT dejan de verse con estilo
   (el contenido sigue ahí). Antes de decidir, que SEGURIDAD-VIGÍA cuente los CVE de libxslt/`XSLTProcessor` de los últimos 24
   meses.
4. **HTML-in-canvas** es lo más llamativo y lo menos oportuno: L, solo Safari «positivo», especificación aún como borrador de
   trabajo, y en Mojave pasaría por la ruta Metal 2.1 que estamos terminando de estabilizar (B1d). Esperar a que otro motor lo
   envíe.
5. **WebHID, Web Install, Web Bluetooth, Direct Sockets:** aumentan superficie y huella, Firefox y Safari los rechazan. Brave ya
   cierra Web Bluetooth (`kBraveWebBluetoothAPI`). **No** portar los nuevos. WebHID ya está estable en escritorio en el código de la 156 (la entrada de la 158 es de Android): LOCAL
   debe comprobar si FlyWeb 3.0.0 la expone en Mac y, si sí, proponer apagarla.
6. **V8:** quedarse en 15.6 + arreglos de seguridad (§2).

## 6. Propuestas para Titín (por orden)

1. **Apagar XSLT** en la próxima 3.x (S), previa cuenta de CVE y de sitios afectados. *Seguridad, no funciones.*
2. **Tanda «CSS y medios de la 157/158» (S–M, un solo porte):** `text-overflow: <string>`, `text-decoration-inset`,
   `anchor-visible/valid`, `::highlight(*)`, seudoclases de medios, SVG `textPath side`, `object-fit` en SVG embebido,
   `ProgressEvent` en SW. Es paridad con Firefox/Safari, bajo riesgo, sin GPU ni AVX.
3. **Endurecimientos de seguridad:** CORS en Background Fetch y `focus-without-user-activation` (S). Se pueden meter en la tanda
   de SEGURIDAD-PORTES de la 3.0.x.
4. **Comprobar y, si hace falta, apagar WebHID (ya en escritorio desde antes), Web Install y Direct Sockets** en las políticas/args de la 3.x (S; la comprobación la hace LOCAL) y anotarlo en `rebranding`/
   `brave-propio` como decisión de privacidad.
5. **Dejar para otro informe:** HTML-in-canvas, métodos de inserción de HTML por *streaming*, WebTransport, `OfflineAudioContext`.
6. **No subir V8** por funciones.

**Pendiente de decisión previa:** la política de versión declarada (§5.2): si no se decide, MOTOR no debería encender ninguna
bandera de funciones. La tanda 2 solo es «gratis» si se acepta mostrar paridad parcial con la 157/158.

## 7. Fuentes [P]

- chromestatus: `https://chromestatus.com/api/v0/features?milestone=157` y `…=158`; `https://chromestatus.com/api/v0/channels`.
- Calendario y V8 por hito: `https://chromiumdash.appspot.com/fetch_milestones`, `…/fetch_releases?channel=Stable&platform=Mac`.
- Estado de banderas por rama (8078 = 156, 8103 = 157, 8127 = 158): `https://chromium.googlesource.com/chromium/src/+/refs/branch-heads/<rama>/third_party/blink/renderer/platform/runtime_enabled_features.json5`.
- V8: `https://chromium.googlesource.com/v8/v8/+/refs/branch-heads/15.{6,7,8}/src/flags/feature-flags.h` y `flag-definitions.h`.
- [S] Impress Watch (213 correcciones de seguridad de la 157): `https://forest.watch.impress.co.jp/docs/news/2153357.html`.

Límites: no leí `developer.chrome.com` (se pinta con JS), no audité commits de V8 ni de Blink, no medí uso en sitios reales, y
los costes son estimaciones por tipo de componente.

*Siguiente informe: cuando salga la 158 estable (17-11) o la 159 (08-12); sesión archivada entre informes.*

---

# Informe 2, parte A: tendencias de los estándares web (diseñador)

> **Fe de erratas (17-11):** tras leer de primera mano MDN, las notas de Apple y las especificaciones, he corregido en este texto lo que venía del buscador
> [S] y era inexacto. La lista completa está en la **parte B, §6**.

INVESTIGACIÓN-MOTOR-10, 13-11-2026. Encargo de Titín vía COORDINACIÓN-41. **Enfoque cambiado por Titín el 13-11:** se quitan los
navegadores para macOS viejos; el foco son las **últimas tendencias de los estándares** (HTML, CSS, TC39, WICG, APIs), aunque
ningún navegador las tenga o solo uno. Titín decide como diseñador web qué queremos en FlyWeb y la idea es poder traerlo
**antes que otros**. Gecko y WebKit entran como fuente de qué se está implementando. Solo papel; nada compilado. La parte B
(Chrome 158 estable) llega el 17-11. Base de FlyWeb: 3.1.x = Chromium 156.0.8078.90, V8 15.6; se declara 156 (decisión 8 del plan de la 3.x).

Etiquetas: **[P]** fuente primaria leída hoy · **[S]** secundaria (buscador, MDN o WebKit vistos solo en el resumen del buscador) ·
**[I]** inferencia mía · **[N]** no comprobado. **Hito** = una tanda de MOTOR: **S** ≤ 1 día, **M** 2–5 días, **L** semanas o
GPU/red/sandbox (igual que el informe 1; los costes son [I]).

## 1. Lo que hay que saber primero

1. **Casi todo lo que hoy ilusiona a un diseñador ya está en nuestra 156.** Chrome lo lanzó hasta la 156 (§3).
   El hueco real frente a Chrome es pequeño: lo de la 157/158/159 (§4) y unas pocas piezas que Firefox o Safari tienen y Chrome no.
2. **Lo que Titín quiere adelantar** (masonry/grid lanes, `@mixin`/`@apply`, HTML en canvas…) **no son «cuatro
   cosas que se portan»**: unas ya viven en la 156 tras bandera de Blink y otras están en especificación inestable. El riesgo
   principal no es el coste de portar, sino **que la sintaxis cambie** después de que un diseñador la use (§4.1 y §7).
3. **Una palanca barata que no estaba en el informe 1:** un **«modo diseñador» opcional y apagado por defecto** que
   encienda las banderas experimentales de Blink. Permite probar masonry, mixins o HTML-en-canvas hoy, sin cambiar lo que
   FlyWeb declara a las webs de todos los usuarios (decisión 8). Hay que comprobar antes si FlyWeb ya expone esa página de
   banderas (§7, propuesta 2).
4. **Las tendencias se ven en Interop 2026** (§5): los tres motores se comprometen a igualar 20 áreas. Lo que está ahí es
   lo que llegará a todos.
5. **Las propuestas de IA para el navegador** (Prompt API, WebMCP) las rechazan Firefox y Safari (§4.7): encaja con
   nuestra regla 20 (privacidad); no se portan.

## 2. Método, fuentes y límites

- Lectura primaria (curl): paquete npm `web-features` 3.46.0 (publicado el 13-11; Baseline y versiones de Chrome/Firefox/Safari
  de MDN BCD); chromestatus (hitos 129–161, con la posición de Firefox y Safari); `runtime_enabled_features.json5` de las ramas
  8078 (nuestra 156), 8103 y 8127; `feature-flags.h` de V8 15.6 y 15.8; `tc39/proposals` (etapas 2–4 y terminadas);
  `web-platform-tests/interop` (2026); issues de `mozilla/` y `WebKit/standards-positions` (búsqueda de GitHub).
- **No pude leer** `webkit.org`, `developer.apple.com`, `developer.mozilla.org`, `mozilla.org`, `web.dev` ni los borradores del
  CSSWG/WHATWG: el entorno de la nube no los permite (probé; la petición de añadirlos quedó sin respuesta). Lo que cito de
  esas páginas viene del **resumen del buscador [S]**. Si Titín quiere notas de lanzamiento de Firefox y Safari leídas de
  primera mano, hay que añadir esos hosts al entorno.
- `web-features` va con retraso respecto a los lanzamientos y a veces discrepa de chromestatus o de MDN; lo señalo donde pasa.
- **Uso en webs reales:** chromestatus da contadores globales, no por sitio **[N]**. No puedo decir qué usa claude.ai. Como en
  el informe 1, lo comprobaría LOCAL con DevTools (una hora). En general, casi nada de esto se nota en claude.ai **[I]**.
- «Ya en la 156» significa: Chrome ≤ 156 lo trae habilitado por defecto **[P]**. Que **FlyWeb** lo exponga igual **[N]**:
  Brave u otro parche nuestro podría haberlo apagado. Propuesta 1 (§7): una página de comprobación.

## 3. Ya en la 156 (no cuesta nada portar; comprobar que sigue encendido)

Por temas. Versión de Chrome que lo estrenó; F = Firefox, S = Safari [P: web-features/chromestatus].

| Tema | Lo que ya tenemos | Chrome | F / S |
|---|---|---|---|
| Maquetación | anchor positioning (+ transformaciones, animaciones), `stretch`, gap decorations (`column-rule` en flex/grid), `reading-flow`, `scroll-snap-type: pair` y contenedores de un eje, `flex-wrap: balance`, columnas con salto en multicol, `text-wrap` balance/pretty, `scrollbar-gutter` | 94–156 | gap decorations y `stretch`: F/S a favor; `reading-flow`: sin señal |
| Contenedores | `@container` de estilo (`style()`), de nombre, de estado de scroll (`scroll-state`), de anclaje | 111–148 | F 151 / S 18 los de estilo; `scroll-state`: solo Chrome |
| Tipografía | `text-box-trim`/`text-box`, `text-fit`, `font-size-adjust`, `hyphenate-limit-chars`, `ruby-overhang`, `text-decoration-skip-ink: all`, `text-decoration-skip-spaces`, `margin-trim` | 109–155 | `text-box`: F 154 [S], S 18.2; `text-fit`: sin señal |
| Animación | scroll-driven animations, view transitions (mismo doc, entre documentos, tipos, grupos anidados, `match-element`, **ámbito de elemento**), `@starting-style`, `interpolate-size`/`calc-size()`, `sibling-index()`, scroll-triggered animations (`animation-trigger`) | 111–147 | scroll-driven: F 159, S 26; ámbito de elemento y triggers: solo Chrome |
| Color | `contrast-color()`, `light-dark()` con imágenes, `alpha()` relativo, `relative color`, `color-mix` (2 colores), `oklch`, `@property` | 120–152 | contrast-color: F 146, S 26 |
| Formas | `shape()`, `corner-shape`/`superellipse`, `border-shape`, `polygon()` con `round` | 135–150 | `shape()`: F 148, S 18.4; `corner-shape`: S a favor; `border-shape`: sin señal |
| Funciones CSS | `if()`, `@function`, `attr()` tipado, **`random()`**, aritmética tipada | 133–156 | `if()` y `@function`: F sin señal; **Safari 27.3 beta los implementa** (parte B §6); `random()`: S sí, F solo Nightly (MDN, ver parte B §6) |
| Formularios y componentes | `<select>` personalizable (+ listbox), `popover` (incl. `hint`), `<dialog closedby>`, `:open`, `command`/`commandfor`, `focusgroup`, `interestfor`, `field-sizing`, `<details name>`, `::details-content`, carruseles (`::scroll-button`, `::scroll-marker`, `scroll-target-group`) | 114–150 | `interestfor`: S **en contra**, F neutral; carruseles y `focusgroup`: sin señal (F positivo en focusgroup) |
| Plataforma | Navigation API (+ precommit), scoped custom element registries, `moveBefore()`, Sanitizer API (`setHTML`), `<template for>` (parches de HTML en streaming), Observable, speculation rules | 102–150 | Observable: F **en contra**, S a favor |
| JavaScript (V8 15.6) | Temporal, Iterator helpers + `join`/`sequencing`/`includes`/`zip`, `Set` methods, `Promise.try`, `RegExp.escape`, `Math.sumPrecise`, `Uint8Array` base64, `Float16Array`, `getOrInsert`, `using` (ERM), JSON/import attributes y `import text`, JSPI de Wasm | 117–154 | Temporal: F 139, S en desarrollo; ERM: S no |
| Imagen | **JPEG XL** (`image/jxl`) | 155 | F 158, S 17 |

Notas:
- **Interest invokers:** web-features dice Chrome 149, chromestatus lo lista en el 142: las fuentes discrepan. Safari está en contra **[P]**.
- **JPEG XL** (Chrome 155) y los *capability elements* (`<geolocation>` 144, `<camera>`/`<microphone>` 153) son **superficie nueva** en
  la 156 que el informe 1 no revisó. JPEG XL añade un decodificador de imágenes; los capability elements, interfaz de permisos.
  Propuestas 1 y 6 (§7).
- En V8 15.6 hay en *experimental/staged* **[P]**: decoradores, ShadowRealm, `import source` (fase de fuente), `\A \z \Z` de RegExp,
  ArrayBuffer inmutable, `import bytes` y `import defer`. Faltan **iterator chunking** (etapa 4, 2027) y `Math.clamp` (etapa 2) **[P por ausencia en las banderas]**.

## 4. La frontera: lo que no tenemos o aún nadie ha cerrado

### 4.1 Maquetación

| Novedad y ejemplo | Spec | Chrome / Firefox / Safari | Riesgo · polyfill | En 156 · coste | Propuesta |
|---|---|---|---|---|---|
| **Grid lanes** (masonry). `.galeria { display: grid-lanes; grid-template-columns: repeat(auto-fill, minmax(14rem,1fr)); }` Piezas que se colocan en el carril con más hueco | css-grid-3 (borrador) | Chrome **bandera** (`CSSGridLanesLayout`, experimental en 156/157/158) [P]. Safari lo lanzó (26.4 según Apple [S]; web-features marca 27.2 y 27.2 «renombró una propiedad» [S]). Firefox: no lo tiene [N] | **Alto**: la sintaxis cambió (masonry → grid-lanes → propiedad renombrada). Polyfill: librerías JS (masonry) o `columns` | bandera en 156 → **M** (encender, WPT, accesibilidad del orden) si el motor está completo; **L** si no [N] | **Esperar** a que Chrome la encienda; mientras, solo bajo «modo diseñador» |
| **`:heading` y `revert-rule`** | selectors/cascade (WD) | `:heading`: solo Safari 27. `revert-rule`: **Firefox 150 y Safari 27** [P MDN, Apple] | bajo · ninguno | ausentes · **S** cada una | No ahora |
| `position-visibility: anchor-valid/visible` + plurales | css-anchor-position | Chrome 157, F 147, S 26.2 [P] | bajo · no | **S** | **Sí** (ya en informe 1) |
| Propiedades abreviadas de esquina (`corner-*`) | css-borders-4 | Chrome 160 [P chromestatus]; F a favor, S en desarrollo | medio | no en 156 · **S** cuando salga | Esperar a la 160 |

### 4.2 Tipografía

| Novedad y ejemplo | Spec | Quién | Riesgo · polyfill | En 156 · coste | Propuesta |
|---|---|---|---|---|---|
| **`text-autospace`** (espacio entre CJK y latín). `text-autospace: normal;` | css-text-4 | F 145, S 27. **Chrome sí la tiene** (propiedad sin bandera en 156: corregido en la parte B §6) | bajo · JS que inserta espacios | ya en 156 | **No es hueco** |
| `hanging-punctuation` | css-text-4 | solo Safari (desde hace años; la 26.5 solo la arregla). Chrome: bandera `test` | bajo · ninguno | **M** | No |
| `font-width` / `font-variant-position` | css-fonts | S 18.4 / F 34 | bajo | **S** | No |
| `text-overflow: <string>`, `text-decoration-inset` | css-overflow/text-decor | Chrome 157, F y S | bajo | **S** (flip) | **Sí** (informe 1) |
| `generic()` (familias genéricas) | css-fonts-5 | propuesta; Mozilla a favor [P] | medio | no · — | Vigilar |
| `text-size-adjust` sin prefijo | css-size-adjust | propuesta en WebKit (#720) [P] | bajo | **S** | Vigilar |

### 4.3 Animación y transiciones

| Novedad y ejemplo | Spec | Quién | Riesgo · polyfill | En 156 · coste | Propuesta |
|---|---|---|---|---|---|
| **Pseudoclases de medios** `video:paused::after{…}` (`:playing :muted :buffering :seeking :stalled :volume-locked`) | selectors-4 (Interop 2026) | Chrome 158, F 150, S 15.4 [P] | bajo · clases con JS | no · **S–M** | **Sí** (informe 1) |
| **Triggers de animación** (`animation-trigger`, `trigger-scope`) | animation-triggers-1 (borrador) | Chrome 146; F y S sin señal [P] | **alto** (spec joven, un solo motor) | ya · — | Ya lo tenemos; avisar a diseñadores |
| **Vista transiciones: ámbito de elemento** `el.startViewTransition(…)` | css-view-transitions-2 | Chrome 147; resto sin señal | alto | ya | idem |
| `::highlight(*)` y extensiones de la Custom Highlight API | css-highlight-api | Chrome 158, S a favor; F a favor; extensiones: propuestas nuevas (#1480) | bajo | bandera en 156 · **S** | **Sí** (informe 1) |
| `object-fit` en SVG de `<object>/<embed>` | svg | F ya | bajo | **S** | Sí (informe 1) |

### 4.4 Color

| Novedad y ejemplo | Spec | Quién | Riesgo · polyfill | En 156 · coste | Propuesta |
|---|---|---|---|---|---|
| **`color-mix()` con 3+ colores**. `color-mix(in oklch, red 20%, blue 30%, green)` | css-color-5 (borrador) | F 150, S 27; Chrome **no** [P] | bajo (ampliación simple) · Sass/JS | no (sin bandera por nombre) · **S–M** (parser, serialización, WPT) | **Sí** |
| **`<input type=color alpha colorspace="display-p3">`** | HTML | S 18.4; resto no [P] | bajo | no · **M** (panel de color de macOS) | No ahora |
| HDR: `dynamic-range-limit`, tone mapping de Canvas2D (Chrome 160) | CSS/WHATWG | Chrome 136 y 160; F/S sin señal | medio | `dynamic-range-limit` ya | Vigilar |

### 4.5 Formularios y componentes

| Novedad y ejemplo | Spec | Quién | Riesgo · polyfill | En 156 · coste | Propuesta |
|---|---|---|---|---|---|
| **HTML en canvas** `<canvas content="drawable">` (texto y DOM en un canvas, accesible) | WICG | Chrome 157; S a favor; F sin señal | alto · no | bandera en 156 (`HTMLInCanvas`) · **L** (pintado/GPU, ANGLE Metal) | **No ahora** (informe 1) |
| **Métodos nuevos de insertar HTML** `el.setHTML(html)`, `beforeHTML`, `afterHTML`… (+ `streamAppendHTML`, solo especificación) | WHATWG HTML | Chrome 157; resto sin señal; en streaming, nadie | bajo (ya en el estándar) · polyfill sencillo | ausentes, pero el Sanitizer ya está · **M** | **Sí** los de una vez (seguridad: sustituyen `innerHTML`); streaming: no |
| `<model>` (3D en HTML) | WebKit | solo Safari 27 [S] | alto | **L** | No |
| `<geolocation>`, `<camera>`, `<microphone>` | WICG/W3C | Chrome 144/153; `<geolocation>`: F a favor, S sin señal; `<camera>`: Mozilla a favor (#1461) | medio | **ya** | **Comprobar que están apagados o bajo política** (§7, propuesta 6) |
| `<agecheck>`, `<sealedinput>`, WebMCP declarativo | propuestas nuevas | solo propuestas / experimental | — | WebMCP: bandera experimental en 156 [P] | **No** (regla 20) |

### 4.6 JavaScript (TC39)

| Novedad y ejemplo | Etapa | Quién | Riesgo · polyfill | En 156 · coste | Propuesta |
|---|---|---|---|---|---|
| **RegExp `\A \z \Z`** | 3 | F ya; Chrome 159 [P chromestatus]; S sin señal | bajo | V8 15.6 experimental · **S** (encender + mjsunit) | **Sí**, junto al 159 |
| **`import defer`** (evaluación diferida de módulos) | 3 | F 158 solo Nightly [S]; V8 15.6 *staged*; Chrome: sin señal | medio | staged · **S** | Esperar a que Chrome lo encienda |
| **Iterator chunking / `windows`** | 4 (2027) | **F 154 ya lo trae** [P MDN]; S 27.3 beta; no en V8 15.6 | bajo · polyfill | ausente · **M** (código de V8) | Esperar (V8 lo traerá) |
| **`import bytes`, ArrayBuffer inmutable** | 2.7 | staged en V8 15.6 | medio | staged · **S** | No (etapa 2.7) |
| **Decoradores, `import source`, ShadowRealm** | 2.7 / 3 | V8 *experimental*; F y S sin señal | alto | experimental | No |
| `Await Dictionary` (`Promise.allKeyed`), `Error.stack` accessor, límites de *thenables* | 3 (nuevas) | **Await Dictionary: F 155** [P MDN]; el resto, ninguno | medio | ausentes | Vigilar |
| `Math.clamp`, `Iterator.range`, pipeline, `SeededPRNG`, `String.dedent` | 2 | ninguno | alto | ausentes | No |

Etapa 4 o anterior ya está en V8 15.6: **Temporal**, Iterator helpers y `join`/`includes`/`sequencing`/`zip`, `Set`, `RegExp.escape`, `Promise.try`,
`Math.sumPrecise`, base64, `getOrInsert`, ERM (`using`) **[P]**. No hace falta portar nada de JavaScript para
estar a la par de Chrome ahora mismo. Wasm: JSPI (Chrome 137, Interop 2026), GC, memory64 y *tail calls* ya están en Chrome ≤ 137 **[P web-features]**.

### 4.7 Plataforma, IA y privacidad

- **Prompt API** (`LanguageModel`): Chrome 160 le añade un modo de muestreo; **Firefox negativo y Safari en contra** [P chromestatus M160]. WebMCP
  y sus atributos de formulario (`toolname`, `tooldescription`): experimentales, sin Firefox ni Safari [P]. **No portar; comprobar
  apagadas** (los nombres de bandera no aparecen en 8078 con el patrón `AIPromptAPI`: **[N]**, verificar).
- **Seguridad que sí conviene mirar** (Mozilla y WebKit a favor): Web Crypto con *streaming* de hash e *híbridos KEM*, WebAssembly Component Model.
  Estados `[P]` en `standards-positions`; coste no estimado [N].
- **Contra:** radio que se desmarca, *customized built-ins* (S en contra), `interestfor` (S), Observable (F). Chrome los lleva, otros no;
  riesgo de cambio o de retirada. Ya los tenemos (§3): no apagarlos por eso, pero avisar a los diseñadores.

## 5. Interop 2026: la lista de lo que llegará a todos [P: `web-platform-tests/interop`]

20 áreas de enfoque (representantes de Apple, Google, Microsoft, Mozilla, Igalia y Bocoup; los tres motores): **container style queries, anchor positioning,
`attr()`, `contrast-color()`, `zoom`, custom highlights, diálogos y popovers (`closedby`, `:open`, `popover=hint`), fetch con *streaming*
de subida y *Range*, IndexedDB `getAllRecords()`, JSPI de Wasm, seudoclases de medios, Navigation API (`precommitHandler`), scoped custom
element registries, scroll-driven animations, scroll snap, `shape()`, view transitions (`blocking=render`, `link rel=expect`,
`:active-view-transition-type()`, entre documentos), web compat (módulos ESM, orden de scroll/animación, `-webkit-user-select`), WebRTC y WebTransport**.
Cuatro investigaciones: accesibilidad, **JPEG XL**, pruebas móviles, WebVTT.
- **Lectura [I]:** casi todo tiene ya Chrome ≤ 156. Lo que falta en nuestra 156: las **seudoclases de medios** (Chrome 158); y quedan por comprobar `:active-view-transition-type()`
  y `rel=expect` **[N]**. Si Titín quiere «la puntuación de Interop como criterio», LOCAL puede correr las WPT de
  `interop-2026-*` en FlyWeb y compararlas con el Chrome 156 de referencia (el método de `motor-N`).

## 6. Gecko y WebKit: qué implementan ahora

- **Firefox 147–158** [S: MDN vía buscador]: módulos CSS (147), `color-mix` multicolor y `light-dark()` con imágenes (150), `@container style()`
  (151), `text-box-trim` y `progress()` (154), `attr()` en cualquier propiedad (155), `named-feature()` (156, **solo tras preferencia**), `overscroll-behavior: chain` (157),
  aritmética tipada, **JPEG XL por defecto** (158); **solo Nightly** en la 158: `random()`, `corner-shape`, `import defer` y `fetch` con ReadableStream como cuerpo. Firefox 159: scroll-driven
  animations y scoped registries (por web-features [P]); Nightly: `import defer`.
- **Safari 26.4 → 27.3** [S: WebKit/Apple vía buscador]: grid lanes (26.4, propiedad renombrada en 27.2), 58 funciones nuevas en
  Safari 27 (WWDC26): `<select>` personalizable (`appearance: base-select`), `stretch`, `:heading`, `revert-rule`, anclaje con transformaciones,
  `<model>`, `color-mix` multicolor, `text-autospace`. STP 256 (05-11).
- **Lectura [I]:** Firefox y Safari van **detrás de Chrome en componentes de interfaz** (carruseles, `interestfor`, scroll-state) y
  **por delante en maquetación (grid lanes) y tipografía (autospace, hanging-punctuation)**. La tendencia de diseño:
  componentes nativos personalizables, CSS programable (`if()`, `@function`, mixins), formas y esquinas, y transiciones sin JS.

## 7. Propuestas para Titín (marcar sí/no)

Por prioridad. **Ninguna toca V8 ni la versión declarada** (decisión 8: lo nuevo se enciende solo si una web real lo necesita; las marcadas «S» son ajustes pequeños).

1. **[ ] Página de comprobación `diseno-156.html` (LOCAL, S, 1 h):** sondea las ~60 funciones de §3 en FlyWeb 3.1.x y las compara con un
   Chrome 156. Confirma que nada de lo que Chrome lanzó en 105–156 está apagado en FlyWeb por Brave o por parches nuestros, y
   que **JPEG XL, los capability elements, `focusgroup` y `interestfor`** se comportan como se quiere.
2. **[ ] Modo diseñador (opcional, apagado, S–M):** exponer en FlyWeb la página de banderas experimentales de Blink con un aviso («cambia
   lo que las webs ven de tu navegador»), no un cambio en lo declarado. Da a Titín grid lanes, mixins (`@mixin/@apply`),
   HTML-en-canvas y lo que salga **hoy**, sin riesgo para los demás usuarios. Comprobar si ya existe [N].
3. **[ ] Tanda «CSS y medios de la 157/158/159» (M, un solo porte):** informe 1 §6.2 + `color-mix()` multicolor + `::highlight(*)`. Son paridad
   con Firefox/Safari, bajo riesgo.
4. **[ ] Métodos de insertar HTML (`setHTML`, `beforeHTML`…), M:** solo los no *streaming*; refuerzan seguridad.
5. **[ ] RegExp `\A \z \Z`, S:** al salir en Chrome 159 (08-12), junto a la tanda de seguridad.
6. **[ ] Revisar superficie nueva de la 156 (SEGURIDAD-VIGÍA/LOCAL):** decodificador JPEG XL, `<geolocation>`/`<camera>`/`<microphone>`,
   Prompt API y WebMCP: dejar apagado lo que no sirva y anotarlo en `rebranding`/`brave-propio` como decisión de privacidad (regla 20).
7. **[ ] Dejar para más adelante (vigilar):** grid lanes, mixins, `text-autospace`, `:heading`, `revert-rule`, `<model>`, HTML-en-canvas, *streaming* de HTML,
   `import defer`, iterator chunking. Reabrir cuando Chrome o dos motores las enciendan.
8. **[ ] No:** Prompt API, WebMCP, `<agecheck>`, `<sealedinput>`, Web Install, decoradores/ShadowRealm/`import bytes` (etapa 2.7 o inestables).

## 8. Fuentes [P salvo indicación]

- web-features 3.46.0 (npm, 13-11-2026): `https://www.npmjs.com/package/web-features` (datos de MDN BCD).
- chromestatus, hitos 129–161: `https://chromestatus.com/api/v0/features?milestone=<N>`.
- Blink, rama 8078/8103/8127: `https://chromium.googlesource.com/chromium/src/+/refs/branch-heads/<rama>/third_party/blink/renderer/platform/runtime_enabled_features.json5`.
- V8 15.6/15.8: `https://chromium.googlesource.com/v8/v8/+/refs/branch-heads/15.{6,8}/src/flags/feature-flags.h`.
- TC39: `https://github.com/tc39/proposals` (README y `finished-proposals.md`, 13-11-2026).
- Interop 2026: `https://github.com/web-platform-tests/interop/blob/main/2026/README.md`.
- Posiciones: `https://github.com/mozilla/standards-positions/issues`, `https://github.com/WebKit/standards-positions/issues` (búsqueda de GitHub, 13-11-2026).
- [S] Notas de Firefox 147–158: `https://developer.mozilla.org/en-US/Firefox/Releases/158` (y anteriores); Safari 26.4–27.3: `https://webkit.org/blog/17967/news-from-wwdc26-webkit-in-safari-27-beta/`
  y `https://developer.apple.com/documentation/safari-release-notes/safari-27_3-release-notes`; CSS Mixins: hilos de `lists.w3.org/Archives/Public/public-css-archive/` (mar–abr 2026) y *Intent to Prototype: CSS mixins* (blink-dev, 07-2026).
  Vistas solo en el resumen del buscador.

Límites: no medí uso real; no probé nada en un FlyWeb compilado; no leí los borradores del CSSWG ni WHATWG; costes por tipo de componente.

*Siguiente: parte B (Chrome 158 estable) el 17-11, cuando COORDINACIÓN avise.*

---

# Informe 2, parte B: Chrome 158 estable frente a nuestra 156

INVESTIGACIÓN-MOTOR-10, 17-11-2026. Encargo de COORDINACIÓN-45. Solo papel. **Chrome 158 estable:** 158.0.8127.36/.37 en Mac (chromiumdash:
la .37 es del 12-11; calendario: estable temprana 04-11, completa 18-11), rama 8127, V8 15.8 **[P]**. Nuestra base: 3.1.x = 156.0.8078.105,
V8 15.6; se declara 156 (decisión 8 del plan de la 3.x). «Respecto a la 156» incluye **lo de la 157 y lo de la 158**. En DIRECTIVAS, «FlyWeb también innova»
(13-11) amplía «Flink a nuestro ritmo» (12-11) y es la que manda (aclarado por COORDINACIÓN-45): los navegadores de macOS viejos ya no se vigilan; sí
Chrome 158, Gecko, WebKit y los estándares, como en la parte A. Etiquetas [P]/[S]/[I]/[N] como en la parte A; **coste en hitos de MOTOR**:
**S** = un cambio (encender la bandera o un parche pequeño, con sus WPT) · **M** = una tanda (varios cambios de Blink y retoques) ·
**L** = toca pintado, GPU, red, sandbox o interfaz del navegador (varias tandas). Los costes son [I].

## 1. Lo esencial

1. **No hay ninguna función de JavaScript nueva en la 158.** V8 15.6 → 15.7 → 15.8 no pasa nada a «enviado»; solo `\A \z \Z` de RegExp sube de
   experimental a *staged* en la 15.8 y saldrá de serie en la 159 **[P: `feature-flags.h`; chromestatus 159]**.
2. **Nuevo de verdad para un Mac: unas 20 funciones**, casi todas pequeñas (CSS, SVG, DOM, red). Las grandes son **HTML en canvas** (157, activo por
   defecto), los **métodos nuevos de insertar HTML** (157), el **`<install>` y la Web Install API** (158) y la **retirada de XSLT** (158).
3. **La mayoría ya está en nuestra 156 tras bandera `experimental`** (flip = encender y portar los arreglos de 157–158): **20 banderas pasan de
   `experimental` a `stable` entre 8078 y 8127** (10 en la 157 y 10 en la 158) **[P: diferencia de `runtime_enabled_features.json5`]**. Eso baja el coste a S en casi todo.
4. **Firefox y Safari convergen deprisa.** Safari 27.3 beta (16-11) añade de golpe `if()`, `@function`, `attr()`, `corner-shape`, `::highlight(*)`,
   `text-decoration-inset`, `text-overflow: <string>`, `popover=hint`, `closedby`, `Temporal`, `using`, `import defer` e *iterator helpers*
   completos **[P: notas de Apple]**. Lo que era «solo Chrome» pasa a tener dos motores: menos riesgo de que cambie.
5. **Lo que sí conviene vigilar de la 158 es privacidad, no diseño:** `<install>`/Web Install (Safari en contra), WebHID (ya estable en escritorio
   en nuestra 156), las APIs de IA (en la 156 de Mac ya están **estables** `LanguageDetector` y `Translator`, sin que el informe 1 lo dijera).
6. **Corrijo once afirmaciones de la parte A** que venían del buscador y ahora he leído en MDN, Apple y las especificaciones (§6).

## 2. Chrome 157 y 158: funciones de serie nuevas respecto a la 156

Columnas: función con ejemplo · estado de la especificación · Firefox / Safari · riesgo y polyfill · coste · propuesta. Fuentes: chromestatus 157/158,
banderas de Blink 8078→8103→8127, MDN y notas de Apple (§8).

### 2.1 HTML, DOM y seguridad

| Función y ejemplo | Especificación | Firefox · Safari | Riesgo · polyfill | Coste | Propuesta |
|---|---|---|---|---|---|
| **Métodos nuevos de insertar HTML** (157; `NewHTMLSettingMethods`). `lista.appendHTML('<li>Nuevo</li>')`; `el.setHTML(texto)` limpia con el Sanitizer; las variantes `*Unsafe` exigen Trusted Types. Sustituyen a `innerHTML` e `insertAdjacentHTML` | **HTML Living Standard**, ya fusionada (`setHTML/appendHTML/prependHTML/beforeHTML/afterHTML/replaceWithHTML`, y `stream*HTML`) [P] | F: positivo; el Sanitizer `setHTML` ya lo tiene desde la 148 [P MDN], la familia posicional no. S: sin señal | Bajo; mejora la seguridad. Polyfill sencillo. Si `stream*HTML` va con el mismo flag: [N] | **M** (bandera en 156; el Sanitizer ya está) | **Sí** |
| **CORS en Background Fetch** (157). Sin sintaxis: las peticiones de `BackgroundFetchManager.fetch()` pasan a respetar CORS | WICG (incubación) [P] | F, S: sin señal | Seguridad: cierra un salto de CORS/LNA. Compat. baja | **S** | **Ya decidido** (decisión 9 del plan de la 3.x) |
| `ProgressEvent` en service workers (157). `self.dispatchEvent(new ProgressEvent('progress',{lengthComputable:true,loaded:5,total:10}))` | Estándar publicado (XHR) | F, S: ya lo tienen | Ninguno; trivial | **S** | Sí |
| **LoAF: `styleDuration` y `forcedStyleDuration`** (158 en la bandera; chromestatus 157). `new PerformanceObserver(l=>l.getEntries().forEach(e=>console.log(e.styleDuration))).observe({type:'long-animation-frame',buffered:true})` | Incubación (WebPerf) | F, S: sin señal | Bajo (medida de tiempos) | **S** | Opcional |
| **Permissions-Policy `focus-without-user-activation`** (158). `Permissions-Policy: focus-without-user-activation=()` impide que un iframe robe el foco | Borrador (HTML) | F: sin señal. S: a favor | Endurece embebidos; puede romper webs que enfocan solas | **S** | **Ya decidido** (decisión 9 del plan de la 3.x) |
| **Retirada de XSLT** (158, en despliegue escalonado; la bandera `XSLT` deja de ser estable). `<?xml-stylesheet type="text/xsl" href="feed.xsl"?>` deja de aplicar el estilo | n/a | F: positivo. S: positivo | Quita superficie de ataque (libxslt); rompe feeds RSS con hoja XSLT | **S** (apagar) | **Ya decidido** (decisión 9) |

### 2.2 CSS, SVG y selectores

| Función y ejemplo | Especificación | Firefox · Safari | Riesgo · polyfill | Coste | Propuesta |
|---|---|---|---|---|---|
| **`position-visibility: anchor-valid / anchor-visible`** (157; los plurales pasan a alias). `.tip{position-anchor:--btn;position-visibility:anchor-visible}` | CSS Anchor Positioning 1, **borrador** (ED 6-09-2026) [P] | F: plural desde la 147. S: 27 añade los singulares [P Apple] | Bajo. Sin polyfill | **S** | Sí |
| **`text-decoration-inset`** (157). `a{text-decoration:underline;text-decoration-inset:.2em 0}` | CSS Text Decoration 4, **ED** (17-08-2026) [P] | F: ya lo trae (MDN 154 añade los porcentajes) [P]. S: 27.3 beta [P] | Bajo | **S** | Sí |
| **`text-overflow: <string>`** (157). `.t{overflow:hidden;white-space:nowrap;text-overflow:"[…]"}` | CSS Overflow 4, **ED** (15-11-2026) [P] | F: desde la 9 [P BCD]. S: 27.3 beta [P] | Bajo | **S** | Sí |
| **`::highlight(*)`** (158; `CSSCustomHighlightUniversalSelector`). `::highlight(*){text-decoration:underline wavy}` estiliza todos los resaltados a la vez | CSS Pseudo-Elements 4, **ED** (15-10-2026): `<highlight-name-selector> = '*' \| <custom-ident>` [P] | F: a favor. S: 27.3 beta [P Apple] | Bajo. Polyfill: no | **S** | Sí (Interop 2026) |
| **`flow-start` / `flow-end`** (158). Alias de `flex-start/end` para alineación con orden invertido; útil con grid lanes. `.fila{align-items:flow-start}` | CSS Box Alignment 3, **ED** (21-10-2026) [P]; ya figura en el ED (PR 14539 del CSSWG) | F: a favor. S: n/d | Bajo; sintaxis reciente | **S** | Sí, con grid lanes |
| **Seudoclases de medios** (158; `CSSMediaElementPseudos`): `:playing :paused :seeking :buffering :stalled :muted :volume-locked`. `video:paused .icono-play{display:block}` | Selectors 4 y **HTML Living Standard** [P] (Interop 2026) | F: 150 [P MDN]. S: 15.4 [P BCD] | Bajo. Polyfill: clases con JS | **S** (bandera en 156) | **Sí** |
| **SVG `<textPath side>`** (158). `<textPath href="#c" side="right">Texto</textPath>` | SVG 2 (borrador) | F: 152 (propiedad DOM) [P MDN]. S: en desarrollo | Bajo | **S** | Sí |
| **`object-fit` / `object-position` en SVG de `<object>` y `<embed>`** (158). `object{width:300px;height:200px;object-fit:cover}` | HTML Living Standard | F: ya. S: sin señal | Bajo; no hay bandera en la diferencia: [N] | **M** [N] | Sí |
| **Esquinas abreviadas y de borde** (`corner`, `corner-top`, … junto con `border-radius`): **no están de serie en la 158** (bandera `CSSCornersShorthand` experimental en 8127). web.dev las cita en la beta 157; chromestatus las planea para la 160 | CSS Borders 4, **WD** (ED 16-11-2026) [P] | F: a favor; `corner-shape` solo Nightly. S: 27.3 beta tiene `corner-shape` | Medio (sintaxis aún en movimiento) | **S** cuando salga | Esperar a la 160 (§4) |

### 2.3 Gráficos, canvas y audio

| Función y ejemplo | Especificación | Firefox · Safari | Riesgo · polyfill | Coste | Propuesta |
|---|---|---|---|---|---|
| **HTML en canvas** (157, de serie en escritorio; `CanvasDrawElement`, OT «HTMLInCanvas»). `<canvas content="drawable"><div id="card" drawable>Texto</div></canvas>`; `c.addEventListener('paint',()=>ctx.drawElementImage(card,20,20)); c.requestPaint()` (según el README de WICG; el nombre cambió a `drawElementImage`) | **Explicador WICG** y PR 11588 de HTML; la spec de canvas aún no lo recoge [P], así que el PR sigue abierto [I] | F: sin señal. S: a favor | **Alto**: la API ha cambiado de nombre; los *snapshots* del DOM en canvas piden revisar privacidad (qué se exporta) [I]. Sin polyfill real | **L**: pasa por Skia/ANGLE (Metal en Mojave) y por WebGL (`texElementSubImage2D`) | **No de serie**; solo en modo diseñador |
| **Espacios de color lineales** `srgb-linear` y `display-p3-linear` (157; `ColorSpacePredefinedLinearSpaces`). `canvas.getContext('2d',{colorSpace:'srgb-linear'})` | **HTML Living Standard**, fusionado [P] | F: sin señal. S: 27 [P Apple] | Bajo; afecta a la gestión de color de canvas y WebGL | **M** (bandera en 156) | Sí, si Titín trabaja color en canvas |
| **OfflineAudioContext incremental** (158). Procesa el audio por trozos sin reservar todo el búfer (API exacta en la spec de Web Audio: [N]) | **Estándar publicado** (Web Audio) | F, S: sin señal | Bajo | **S** (bandera en 156) | Baja prioridad |

### 2.4 Red, plataforma y APIs de dispositivos

| Función | Especificación | Firefox · Safari | Riesgo | Coste | Propuesta |
|---|---|---|---|---|---|
| **WebTransport**: cabeceras en el CONNECT (157), `reliability` (157), `draining` y flujos entrantes anticipados (158). `wt.draining.then(reconectar)` | Estándar publicado (W3C) | F: 158 (`getStats`). S: 26.4 [P Apple] | Huella de red QUIC (FM.46); poco uso real | **S** cada una | **No ahora** |
| **`<install>` y Web Install API** (158; en la 156 la bandera es `test`). `<install installurl="https://app.ejemplo/" manifestid="/app"></install>` | **Incubación WICG** (README, autores de Microsoft y Google) [P] | F: sin señal. **S: en contra** | Superficie y UI de instalación; huella | **L** (UI de navegador) | **No** (regla 20) |
| **WebHID** (158: la bandera pasa a estable en todas las plataformas; en 156 escritorio ya era `stable`) | Estándar publicado (WHATWG) | **F: negativo. S: en contra** | Huella y acceso a dispositivos | **S** (apagar) | **Comprobar apagada** (decisión 9) |
| Direct Sockets: multicast con fuente (solo IWA); Web Bluetooth `EventTarget` (157); WebGPU `atomic-vec2u-min-max` (157); Language Detector en Android (157) | n/a | Mayormente sin señal; Web Bluetooth: F y S en contra | WebGPU apagado (CVE-2026-5281); Web Bluetooth cerrado por Brave | — | **No aplica** |

### 2.5 Arreglos y correcciones nuevos (banderas `stable` sin entrada propia en chromestatus)

Son parches de interoperabilidad y de pintado que Chrome activa en 157/158 **[P: diferencia de banderas]**. Costes: **S** cada uno, **M** el conjunto si se portan juntos.
En 157: `AppearanceDisplayAdjustmentForWidgetsOnly`, `EmojiZWJVerticalOrientation`, `FontVariableItalicAxis`, `FirstLineAndLetterExcludeInputTextarea`,
`InputClientRectWithoutInlinePadding`, `MacFontWeightFromOS2` (**Mac**), `RubyTextDecorationSpacing`, `WavyDecorationContinuousPhase`, `HTMLParserIgnoreHeadInNoscript`.
En 158: `SelectLabelClickOpensPicker`, `SelectedcontentSpec2`, `SelectPopupBackground` (`<select>` personalizable), `InitialLetterBlockPositioning`
(`initial-letter`), `MulticolColumnWidthMaxContentClamp`, `NeutralKeyframeEasingCompliance`, `NastaliqScript`, `LineBreakerHanKerningEnd`,
`SvgTextPositioningGraphemeClusters`, `ResponsiveIframesShrink`/`ResponsiveIframesSingleAxisIcb`, `TrackAnimatedSources`, `ImageSrcsetReselectionForSrcCandidate`.
Propuesta: **una tanda M «arreglos 157/158»** solo si Titín nota alguno (p. ej. `MacFontWeightFromOS2` afecta a tipografía en Mac).

## 3. Lista aparte: solo origin trial o tras bandera (no de serie en la 158)

| Qué | Estado en 8127 | Quién | Comentario |
|---|---|---|---|
| **Grid lanes** (`display:grid-lanes`) | `CSSGridLanesLayout` experimental | S: 26.4; `flow-tolerance` → `fit-tolerance` en la 27.2 [P Apple]. F: quitó su sintaxis `masonry` en la 159 [P MDN] | Sintaxis aún en movimiento |
| **`@mixin` / `@apply`** | `CSSMixins` experimental | S, F: sin señal. Spec: ED 4-11-2026 [P] | Riesgo alto de cambio; Safari 27.3 beta sí implementa `@function` e `if()` |
| **Esquinas abreviadas** `corner`, lados de `border-radius`; `closest-corner` / `farthest-corner` en `circle()` y `ellipse()` | `CSSCornersShorthand`, `CSSBorderRadiusSideShorthands` (nuevo en 158), `BasicShapeCornerRadius`: experimentales | F: `closest-corner` tras opción; a favor de las esquinas | web.dev los cita en la beta, pero **no están de serie** [P] |
| **Origin trials:** Overscroll Areas, Connection Allowlists, Popup Capability Delegation, Decisions API, Web Authentication Conditional UI (modo pasivo), «abrir enlaces en pestaña dividida» (OT en la 160) | OT o bandera | F: Connection Allowlists a favor; resto sin señal | Experimentos de Google |
| **Banderas experimentales nuevas en 157/158:** `FocusResetEvent`, `GlobalPrivacyControlApi`, `SvgCss3dTransforms`, `SvgHyperlinkElementUtils`, `SrcsetTwoDimensionalSizes`, `CSSProgressNotationNoClamp` (S 27 ya lo trae), `PaintTimingContentImagePseudoElements`, `TrackAnimatedSourcesForInheritedProperties`, `CustomizableSelectNewUAStyles`, `CSSPseudoElementScrollButton`, `PermissionsPolicyForSharedWorkers`, `DeviceBoundSessionJsApi`, `WebTransportExportKeyingMaterial` | experimentales | Mixto | `GlobalPrivacyControlApi` (F lo trae desde la 120) cuadra con nuestra regla 20; el resto, vigilar |
| **IA y agentes:** `AIDecisionModelAPI` (nuevo en 157), `DeclarativeWebMCP` y `WebMCPContinuations` | experimentales | F y S: en contra / sin señal | **No** (regla 20) |
| **`XMLParsingRust`** (158) | experimental | n/a | Parser XML en Rust (sin XSLT): vigilar para SEGURIDAD |

## 4. Cruce con lo que dejó la parte A

| Lo que dejó la parte A | En la 158 estable | Efecto |
|---|---|---|
| Tanda «CSS y medios» (informe 1 §6.2): `text-overflow:<string>`, `text-decoration-inset`, `anchor-visible/valid`, `::highlight(*)`, seudoclases de medios, `textPath side`, `object-fit` en SVG, `ProgressEvent` en SW | **Todo de serie** (157 o 158) | La tanda queda **cerrada y estable**: M, un solo porte |
| Métodos de insertar HTML | De serie en 157 (los posicionales; `stream*HTML` [N]) | Pasa de «esperar» a **Sí, M** |
| HTML en canvas | De serie en 157 | Sigue **L**; la parte A decía «bandera en 156» y es cierto |
| `flow-start/flow-end` (origen en grid lanes) | De serie en 158 | **S**, junto a la tanda |
| Interop 2026: seudoclases de medios, `::highlight(*)` | De serie en 158 | Dos áreas más cerradas en Chrome |
| Grid lanes, `@mixin`, esquinas abreviadas | **No** de serie | Siguen en «vigilar» / modo diseñador |
| `color-mix()` con 3+ colores | Chrome 158: sin bandera ni entrada [N] | Sigue siendo hueco frente a Firefox (150) y Safari (27) |
| `text-autospace` | **Ya está en Chrome** (propiedad definida sin bandera en 156; el valor `insert` de Safari 27: [N]) [P `css_properties.json5`] | **Corrige la parte A**: no es hueco |
| `hanging-punctuation` | `CSSHangingPunctuation` en `test` | Hueco real: solo Safari |
| RegExp `\A \z \Z`, `import defer`, *iterator chunking*, `Promise.allKeyed` | Ninguno de serie; el primero, en la 159 | Chrome va por detrás de Firefox/Safari 27.3 en los tres últimos (§5) |
| APIs de IA y capability elements | `LanguageDetector` y `Translator`: **estables en Mac desde la 156** [P]; `<geolocation>`, `<camera>`, `<microphone>` ya estables | Nueva comprobación de privacidad (propuesta 6) |

## 5. JavaScript: dónde está cada motor

- **Chrome 158 (V8 15.8):** ninguna novedad. V8 15.6 ya lleva Temporal, *iterator helpers* (`join`, `includes`, `sequencing`, `zip`), `Set`, `Promise.try`,
  `Math.sumPrecise`, base64 y `using` **[P]**. `\A \z \Z`: *staged* en 15.8, de serie en la 159 (chromestatus).
- **Firefox:** `Iterator.prototype.chunks/windows` en la 154, `Promise.allKeyed/allSettledKeyed` en la 155, `import source` (solo sintaxis) en la 153; `import defer`
  y `fetch` con `ReadableStream` como cuerpo, **solo Nightly** [P MDN].
- **Safari 27.3 beta (16-11):** Temporal, `using`, `import defer`, *iterator chunking*, `join`, `zip`, text modules, `QuotaExceededError` [P Apple].
- **Lectura [I]:** Chrome se queda sin `chunks/windows`, `allKeyed` e `import defer` frente a Firefox y Safari. Si Titín los quiere antes, es un porte de V8 (M cada uno)
  con riesgo bajo: están en la etapa 3 o 4 de TC39 y los trae un segundo motor.

## 6. Correcciones a la parte A (lo que ahora he leído de primera mano)

| Parte A decía | Es | Fuente |
|---|---|---|
| `text-autospace`: Chrome no | **Chrome la tiene** (propiedad sin bandera en 156) | `css_properties.json5` 8078 |
| `hanging-punctuation`: «solo Safari 26.5» | Safari la tiene desde hace años; la 26.5 solo la **arregla**. Chrome: bandera `test` | Notas de Apple 26.5; Blink |
| *Iterator chunking*: Firefox sin señal | **Firefox 154** ya trae `chunks()` y `windows()` | MDN 154 |
| *Await Dictionary*: ningún motor | **Firefox 155** trae `Promise.allKeyed` y `allSettledKeyed` | MDN 155 |
| `revert-rule`: solo Safari 27 | También **Firefox 150** | MDN 150 |
| `random()`, `corner-shape`, `fetch` con `ReadableStream` en Firefox 158: «tras opción» / «158» | **Solo Nightly** (`import defer` igual) | MDN 158 |
| `named-feature()`: Firefox 156 de serie | **Experimental** (preferencia), no de serie | MDN 156 |
| `if()` y `@function`: Safari «a favor» | **Safari 27.3 beta los implementa** (más `attr()`, `corner-shape`, `random-item()`, `calc-mix()`) | Notas de Apple 27.3 |
| Grid lanes: Safari 26.4 según Apple [S]; web-features: 27.2 | **26.4 confirmado**; la 27.2 solo renombra `flow-tolerance` a `fit-tolerance` | Apple 26.4 y 27.2; web.dev |
| Esquinas abreviadas: «Chrome 160» | Sigue sin estar de serie en la 158; web.dev dice «beta 157»; chromestatus, 160. **No es hecho** | Banderas 8127; web.dev |
| Hilos de CSS Mixins [S] | Solo he leído la especificación (ED 4-11-2026); los hilos del CSSWG siguen sin leer [N] | Spec |

## 7. Propuestas para Titín: marcar sí o no

Ya decididos y fuera de la tabla (decisión 9 del plan de la 3.x): **apagar XSLT, CORS en Background Fetch y bloqueo del foco sin interacción**. Aquí, lo nuevo.

| # | Qué | Coste | Riesgo | Recomendación | Sí / No |
|---|---|---|---|---|---|
| 1 | **Tanda «CSS y medios 157/158»**: `position-visibility`, `text-decoration-inset`, `text-overflow:<string>`, `::highlight(*)`, `flow-start/end`, seudoclases de medios, `textPath side`, `object-fit` en SVG, `ProgressEvent` en SW | **M** | Bajo | **Sí** (paridad con F/S) | ☐ / ☐ |
| 2 | **Métodos de insertar HTML** (`setHTML`, `appendHTML`…) | **M** | Bajo | **Sí** (seguridad y comodidad) | ☐ / ☐ |
| 3 | **Espacios de color lineales** en canvas y WebGL | **M** | Bajo | Sí, si hay uso de color en canvas | ☐ / ☐ |
| 4 | **Modo diseñador** (banderas experimentales de Blink, opcional y apagado): grid lanes, `@mixin`, esquinas abreviadas, HTML en canvas | **M** | Medio (cambia lo que ven las webs, solo si se activa) | **Sí**, si no existe ya la página de banderas [N] | ☐ / ☐ |
| 5 | **HTML en canvas de serie** | **L** | Alto | **No** (esperar a la spec y al segundo motor) | ☐ / ☐ |
| 6 | **Comprobar superficie nueva de la 156**: `LanguageDetector`/`Translator` (estables en Mac), `<geolocation>`/`<camera>`/`<microphone>`, WebHID, `<install>` | **S** (LOCAL, una página de prueba) | Privacidad | **Sí**; apagar lo que no sirva (regla 20) | ☐ / ☐ |
| 7 | Portar de V8 `chunks/windows`, `Promise.allKeyed`, `import defer` | **M** cada uno | Bajo | Esperar a que Chrome los traiga | ☐ / ☐ |
| 8 | WebTransport (cabeceras, `draining`, `reliability`) | **S** cada una | Huella QUIC | **No ahora** | ☐ / ☐ |
| 9 | `<install>` y Web Install API | **L** | Alto (Safari en contra) | **No** | ☐ / ☐ |
| 10 | Tanda «arreglos 157/158» (§2.5) | **M** | Bajo | Solo si Titín nota alguno | ☐ / ☐ |

## 8. Fuentes

- **[P]** chromestatus (hitos 157–161): `https://chromestatus.com/api/v0/features?milestone=<N>`; calendario y versión: `https://chromiumdash.appspot.com/fetch_milestone_schedule?mstone=158` y `fetch_releases?channel=Stable&platform=Mac`.
- **[P]** Blink (8078, 8103, 8127): `https://chromium.googlesource.com/chromium/src/+/refs/branch-heads/<rama>/third_party/blink/renderer/platform/runtime_enabled_features.json5` y `…/core/css/css_properties.json5`. V8: `…/v8/v8/+/refs/branch-heads/15.{6,7,8,9}/src/flags/feature-flags.h`. El historial de commits sigue pidiendo inicio de sesión: los costes son por estado de bandera.
- **[P]** Firefox 147–160: `https://developer.mozilla.org/en-US/docs/Mozilla/Firefox/Releases/<N>`. Safari 26.4–27.3: `https://developer.apple.com/documentation/safari-release-notes/safari-<versión>-release-notes`; blog: `https://webkit.org/blog/`.
- **[P]** Resumen mensual: `https://web.dev/blog/web-platform-10-2026`. Especificaciones leídas: `drafts.csswg.org` (css-anchor-position-1, css-text-decor-4, css-overflow-4, css-pseudo-4, css-align-3, selectors-4, css-borders-4, css-mixins-1), `html.spec.whatwg.org` (dynamic-markup-insertion, canvas, semantics-other, rendering), README de WICG `html-in-canvas` e `install-element`.
- **[S]** Hilos del CSSWG y la *Intent to Prototype* de mixins (parte A): sin releer. No pude leer `wicg.github.io`, `w3c.github.io`, `webaudio.github.io` ni `svgwg.org` (el entorno no los permite): el estado de esas especificaciones viene de chromestatus.

Límites: no medí uso en webs reales ni compilé nada; los ejemplos de HTML en canvas, `<install>` y OfflineAudioContext siguen los explicadores y pueden cambiar; los costes son por estado de la bandera y tipo de componente.

*Siguiente informe: cuando salga la 159 estable (08-12).*

---

# Informe 3: Chrome 159 estable, JavaScript y los otros motores

INVESTIGACIÓN-MOTOR-10, 09-12-2026. Encargos de COORDINACIÓN (03-12 «informe 3», 04-12 «fechas de Chrome para Firefox/Safari» y 09-12
«informe de la 159», COORDINACIÓN-67). Solo papel; nada compilado. **Chrome 159 estable:** 159.0.8154.59 en Mac (08-12), rama 8154, V8 15.9.
Nuestra base: 156.0.8078.x, V8 15.6. Las partes 157 y 158 están en el informe 2 B; aquí, lo que añade la 159, JavaScript (V8 15.7–16.1,
SpiderMonkey y JavaScriptCore), Gecko y WebKit desde el 17-11 y la tabla de decisión. Etiquetas **[P]** leído · **[S]** secundario ·
**[I]** inferencia · **[N]** no verificado; costes **S/M/L** como en la parte B. Fechas de commits en día-mes.
**Criterio «dos motores en estable»:** marcado en cada fila, **no aplicado** (sigue sin decidirse como norma).

## 1. Lo esencial

1. **La 159 trae poco y casi todo estaba ya en nuestra 156 tras bandera:** 14 entradas en chromestatus (13 de serie y una *origin trial*) y
   **61 banderas de Blink pasan a `stable` respecto a la 158** (10 estaban en `experimental` en la 158 y 9 de ellas ya en la 156; 47 son nuevas, 2 venían de `test` y 2 sin estado) **[P]**.
2. **V8 15.7–15.9: ninguna función de JavaScript nueva pasa a «enviada».** Solo `\A \z \Z` sale de serie, en V8 16.0 (Chrome 160, **05-01-2027**) **[P]**.
3. **Gecko y WebKit mueven más que Chrome en JavaScript.** Firefox 162 (08-12) activa `\A` y `\z`; Safari 27.3 beta (16-11, revisada el 07-12)
   trae `import defer`, iterator chunking, `Iterator.zip`, `join`, `includes` y `Temporal` **[P]**. `Promise.allKeyed` solo está en Firefox (155).
4. **Firefox 162 también adelanta a Chrome en HTML y CSS:** `headingoffset`/`headingreset`, `:heading()` y los roles `sectionheader`/`sectionfooter`
   (Chrome sigue con `HeadingOffset` en `experimental` hasta `main`) **[P]**. Es otra función de la lista de Titín con **Firefox enviada y sin fecha en Chrome**.
5. **Conflicto sin resolver con la versión declarada (MOTOR-48, directiva #1304):** declarar 158 y traer funciones propias de la 159 crea justo las
   «funciones del futuro» detectables. Las funciones 1, 3 y 4 de la tabla de §3 lo sufren. Hay que decidirlo antes de implementar (§7, fila 12).
6. **De las seis funciones elegidas por Titín: portar dos (S: Sanitizer y `background-*`), WebTransport a trozos y tras la 159.x, esperar el scroll snap y no portar dos (prerender y WebAuthn pasivo)** (estudio en §3.2).
7. **Dos correcciones a mis notas del 04-12:** `import defer` no está «enviada» en Safari estable sino en la 27.3 **beta**; `:heading` ya no es «sin comprobar» (§9).

## 2. Calendario [P]

Chrome (chromiumdash): rama 159 el 09-11, **estable 08-12**; rama 160 el 30-11, beta 160.0.8195.x, **estable 05-01-2027**; 161 el 19-01; 162 el 02-02.
Firefox: 160 (10-11), 161 (24-11), **162 (08-12)**, 163 en beta (sin notas aún). Safari: 27.0 (14-09), 27.1 (23-10), 27.2 (26-10), **27.3 beta** (16-11 y 07-12);
Safari Technology Preview 257 (18-11) es la última. V8 en `main`: 15.7 el 28-09, 15.8 el 13-10, 15.9 el 26-10, 16.0 el 09-11, 16.1 el 30-11 [I].

## 3. Chrome 159 frente a nuestra 156

### 3.1 Las 14 entradas de chromestatus

«Dos motores» = ¿Firefox y Safari **estables** ya la tienen? (Chrome aparte). **Sin aplicar.**

| # | Función y ejemplo | Especificación | Gecko / WebKit | Bandera 156 → 159 | Riesgo | Coste | Propuesta | Dos motores |
|---|---|---|---|---|---|---|---|---|
| 1 | **Sanitizer `javascriptURLs`**: `new Sanitizer({javascriptURLs: "remove"})` | WHATWG HTML #12898 (abierto) | FF enviada · Safari «cerrada sin posición» | no existe → `stable` | bajo: opción nueva, sin cambio sin ella | **S** | **Portar** | FF sí, Safari no |
| 2 | **Prerender de iframes de otro origen** (`Supports-Loading-Mode`) | borrador WICG | sin señal · sin señal | `Prerender2CrossOriginIframes`: apagada → `stable` | **alto: rastreo antes de navegar**; revisiones de privacidad y seguridad «Pending» | S técnico, **inerte** (Prerender2 apagado) | **No** | no |
| 3 | **WebTransport**, 5 piezas: `datagramsReadableType`, `createWritable()` con prioridad, `congestionControl`, `ReceiveStream`, `exportKeyingMaterial()` | IETF/W3C WebTransport | FF: enviada ×1, positiva ×2, neutral ×1, «considerando» ×1 · Safari: enviada ×2, en desarrollo ×2, neutral ×1 | 4 en la 156 (`experimental`); `exportKeyingMaterial` **no existe** → `stable` | medio: superficie UDP/QUIC; 3 arreglos de `main` aún fuera de la 159.0.8154.59 | **S + M** | **Portar a trozos, esperar a la 159.x** | solo `createWritable()` (FF y Safari: sí) |
| 4 | **`background-*` conserva el número de valores**: `background-size: 10px, 20px` sobre 1 capa no se recorta | CSS Backgrounds 3 | FF y Safari enviada | `CSSBackgroundLayerCountIndependence`: `experimental` → `stable` | bajo: cambia `getComputedStyle` | **S** | **Portar** | **sí** |
| 5 | **Scroll snap en contenedores de un eje** | CSS Scroll Snap 1 (rev. TAG pendiente) | sin señal | `SingleAxisScrollContainersForScrollSnap`: `experimental` en 156, 159, 160 beta y `main` | medio: objetivos con alineación en ambos ejes | S cuando Chrome la encienda | **Esperar** (Chrome no la enciende aunque la ficha diga 159) | no |
| 6 | **WebAuthn Conditional UI, modo pasivo** (origin trial 159–170) | pull abierto de WebAuthn | sin señal | `experimental` con token | **alto: interfaz de Chrome y Gestor de contraseñas de Google** | S (apagar) | **No; apagar la prueba** | no |
| 7 | `AccentColor`/`AccentColorText` siguen `accent-color` | CSS Color 4 | FF positiva · Safari enviada | cambio sin bandera propia [N] | bajo | **S** [I] | Con la tanda de arreglos de §3.3 | Safari sí; FF no (positiva) |
| 8 | `CSSImportRule.styleSheet` devuelve `null` si el `@import` no cargó | CSSOM | FF y Safari enviada | no existe → `stable` | bajo | **S** | Con la tanda | **sí** |
| 9 | `MediaSession.setMicrophoneActive()`/`setCameraActive()` devuelven `Promise` | Media Session | FF positiva · Safari enviada | cambio sin bandera [N] | bajo | S [I] | Con la tanda; sin uso visible | Safari sí; FF no (positiva) |
| 10 | Service Worker *static routing*: mensaje de error distinto en `race-network-and-fetch-handler` | ServiceWorker | sin señal | cambio sin bandera [N] | bajo | S [I] | Con la tanda | no |
| 11 | **Marcas de tiempo en `SpeechRecognitionResult`** | WICG speech | FF «cerrada sin posición» · Safari sin señal | `WebSpeechTimestamps`: `experimental` → `stable` (Win/Mac/Linux) | medio [N]: depende de si el reconocimiento de voz de Chrome (servidores de Google) está encendido en FlyWeb | S | **No hasta comprobarlo** (regla 20) | no |
| 12 | `WebTransportError` alineado con la especificación (sigue como *developer trial* en la ficha, pero la bandera pasa a `stable`) | WebTransport | FF y Safari enviada | no existe → `stable` | bajo | S | Con el trozo de WebTransport | **sí** |

Las filas 1 a 6 son las «seis de Titín» (09-12), con el detalle de commits, tamaño y arreglos posteriores en §3.2; las filas 7 a 12, el resto de la ficha de la 159.

### 3.2 Las seis funciones elegidas por Titín: estudio

**1. Sanitizer `javascriptURLs`.** Endurecimiento contra XSS: `setHTML()`/`Sanitizer` limpian o conservan las URL `javascript:` por opción.
- Commit `29b5298a02` (05-11): 6 ficheros de producción (`blink/core` 5, `blink/platform` 1), +60/−1141; 11 de sus 17 ficheros son pruebas. Ya está en la 159.0.8154.59 **[P]**.
  Depende de `2b762c31f6` (2025), ya en la 156. Sin reverts ni arreglos posteriores.
- Riesgo: el nombre de la opción podría cambiar mientras la especificación (HTML #12898) sea un pull abierto **[I]**. Pruebas: `sanitizer-api/`.

**2. Prerender de iframes de otro origen.** **No encaja:** en FlyWeb **Prerender2 está apagado** (decisión de la 3.x; también lo apaga Brave), así que sería inerte.
- Con la cabecera, el navegador precarga **todos los iframes de otros orígenes antes de que la persona navegue**: terceros reciben la petición (IP, momento, y cookies si no se
  bloquean) por una visita que quizá no ocurra. Es opt-in de la página, no del usuario **[I]**. Revisiones de seguridad y privacidad «Pending» en la ficha **[P]**.
- Prerender sigue con cambios y críticos recientes (CVE-2026-6299 en la 147; CVE-2026-110922 en la 155) y en la 159 hubo revert y reland de «audio durante prerender»
  el 24–25-11 (+949 líneas) **[P]**. La bandera existe en la 156 apagada; la 159 solo añade una línea para encenderla (`42c33a0b61`, 05-11). Se queda apagada.

**3. WebTransport.** Transporte de baja latencia sobre QUIC (juegos, vídeo, tiempo real). No concede red nueva ni expone dirección del par; riesgo propio: superficie UDP/QUIC (CVE-2024-7255 en la 127) **[P]**.
| Parte | Bandera | Commits (en la 156) | Coste | Dos motores |
|---|---|---|---|---|
| `datagramsReadableType` | `WebTransportDatagramsReadableType` | `af63126994` (10-09, +584/−360, 4 ficheros de producción); flip `2f09e1584e` | S | no |
| `createWritable()` + prioridad | `WebTransportDatagramsWritable` | `ff66885fb0` (28-08, +734/−223), `8806b98606` (08-09, +1827/−80, con `services/network`); tras la 156: `be1831251c` (12-10, +75); flip `c389dc6981` | S–M | **sí** |
| `congestionControl` | `WebTransportCongestionControl` | `7faefb2f94` (25-04, +286/−40, con `services/network` y `net/`) | S | no |
| `WebTransportReceiveStream` | `WebTransportReceiveStream` | `981916b005`, `862b3ca607` (reland del revert `9379e31054`), `21502ffa75`; tras la 156: `5256404b19` (08-10); flip `74ac1565e4` | S | no |
| `exportKeyingMaterial()` | `WebTransportExportKeyingMaterial` | **no está en la 156**: `0fd1000f18` (09-10, 37 ficheros, +956/−348; producción 17: `services/network` 7, `net/` 4, `blink/modules` 3); flip `c8d2a52b66` | **M** | no |
Además pasan a estable `WebTransportSendGroup` y `WebTransportErrorSerialization` (nueva); `getStats` solo en la 160 beta.
- **Arreglos de `main` posteriores a la rama 159** **[P]**: `adf17666a8` (10-11, datagramas BYOB, +1545/−55, 6 ficheros de producción de Blink): **no está** en la 159.0.8154.59;
  `6437a2a2b0` (20-11, `STOP_SENDING` al cerrar, +112 en `net/`): **no está**; `c0314b9989` (24-11, guarda de flujo nulo en `services/network`): **no está**;
  `fafa2796e5` (12-11, caída al cerrar durante el handshake, `net/`): **sí está**. Por eso **esperar a la 159.x** y repetir la comparación hacia el **23–30-12**.
- Privacidad: baja. `exportKeyingMaterial` deriva secretos de la sesión TLS, no cruza orígenes **[I]**. La regla 13 (red: QUIC) pide medida de LOCAL.

**4. `background-*` conserva el número de valores.** Commits en la 156: `f669f0f167` (11-09, 34 ficheros, +261/−218; producción 20, `blink/core` 19), `ed34fa77cb` (24-09).
Flip `87a5996d7e` (02-11, +2/−1). Sin arreglos ni reverts. Pruebas: `css/css-backgrounds`. Privacidad: sin efecto.

**5. Scroll snap de un eje.** Código en la 156 (`c5322e4b9e`, 17-08, 20 ficheros, +1008/−48; `blink/core` 9). La bandera sigue `experimental` en la 159, la 160 beta y `main`: Chrome no
la enciende (su etapa de envío no tiene *intent to ship* y la revisión TAG está pendiente) **[P]**. **Espera.**

**6. WebAuthn modo pasivo.** Es interfaz de Chrome: más de 20 commits desde 2024 en `chrome/browser` y `components/` (burbuja, icono del Gestor de contraseñas de Google) y comparte interfaz con
FedCM (`d8eb89a20c`, 24-11), apagado en Brave y FlyWeb **[P]**. En FlyWeb las *origin trials* siguen activas (con token de una web, se encienden). **Apagar la prueba** (como con HTML en canvas): S.

### 3.3 El resto de la 159, una línea cada una

61 banderas pasan a `stable`; la mayoría son arreglos internos. Con interés visible **[I, por el nombre]**: `CSSTextTransformGeorgianUppercase`, `CSSNumberMathFunctionPercentHint`,
`PositionTryFreezeScrollbars`, `UsedPositionRelativeInsets` (posicionado), `RubyAnnotationPropagationByAncestry` y cuatro más de ruby, `FontFallback*` y `ICUCapitalization` (tipografía),
`AudioWorkletProcessorErrorEventType`, `SvgUseInstanceAnimations`, `GamepadUserActivationFocus`, `SplitQualifiedNameOnFirstColon`. **No portar:** `AIPageContentSkipContentVisibilityAuto` (IA de página).
**Se retiran** del código las banderas de Fledge/Protected Audience, `AdInterestGroupAPI`, `Parakeet`, `ReduceAcceptLanguage`, `DocumentPatching`, `TextStreamMethod` y
`HTMLProcessingInstruction` (coherente con lo que Brave ya tenía apagado). Propuesta: **una tanda M** («arreglos 159») con lo útil, **después** de decidir lo de la versión declarada.

## 4. JavaScript

### 4.1 V8 15.6 → 15.9 → 16.1

Método: clon anónimo de `v8/v8` (HEAD 02-12 = 16.1.0); etapas leídas de `src/flags/feature-flags.h` en las puntas 15.6.77, 15.7.112.54, 15.8.67, 15.9.135 y HEAD; commits con `git log` **[P]**.
**La lista de funciones enviadas es idéntica en la 15.6 y la 15.9 (12 entradas): solo hay cambios de etapa.**

| Función | Bandera | 15.6 → 15.9 → 16.1 | Commits | Tamaño | Toca | Portar a la 15.6 |
|---|---|---|---|---|---|---|
| RegExp `\A \z \Z` | `js_regexp_buffer_boundaries` | EXP → STG → **ENVIADA** (16.0) | `ac4f21893` (29-05, implementa; **ya en la 15.6**), `4328c7bd0` (13-10, stage + fuzz), `eb7e3b5ad` (16-11, quita la bandera) | 9 ficheros +297/−7; 10 +221/−21 (casi todo `tools/`); 3 +10/−5 | solo `src/regexp`; **sin parser, Maglev/Turbofan ni GC** | **S**: subir la etapa. Revisar los 29 commits de `src/regexp` entre 28-09 y 16-11 (muchos son arreglos) |
| Iterator chunking | `js_iterator_chunking` | no existe → no existe → STAGED | `63b4ffe71` (12-11, V8 16.0) | 28 ficheros +1151/−328 | Torque/builtins; **2 tipos de instancia nuevos** (`instance-types.h`, `object-list-macros.h`) y 2 líneas en `turbofan-types.cc`; sin parser ni GC | **M**: los tipos de instancia cambian mapas y el rango de tipos de Turbofan. Riesgo medio |
| `import defer` | `js_defer_import_eval` | STG → STG → STG | `3cd124056` (26-05, stage); arreglos `6fd61648f` (05-10, +85), `8ea2be4a8` (26-06, +286, con 1 fichero de `src/compiler`), `53048e211` (06-11), `6cf84f699` (02-12) | arreglos pequeños; la función ya está en la 15.6 | `src/objects`, 1 fichero de `src/compiler` | S (quitar bandera) pero **V8 no la envía ni en 16.1** y aún recibe arreglos en diciembre: no recomendable **[I]** |
| Non-extensible applies to private | `js_nonextensible_applies_to_private` | no existe → no existe → STAGED | `13de5ee7c` (30-10, +776/−47), `e273e25fb` (17-11, stage) | 9 ficheros +776 | proxies y objetos | M; interés bajo para webs |
| ArrayBuffer inmutable | `js_immutable_arraybuffer` | STG → STG → STG | `e66e4b297`, `ef6846d78` (31-07, +279), `e1686cd20` (18-11) | pequeños | `src/objects`, `api` | ya está en la 15.6; vigilar |
| import bytes | `js_import_bytes` | STG → STG → STG | sin cambios de etapa | — | — | sin movimiento |
| `Promise.allKeyed` | — | **no hay bandera ni commits con ese nombre** hasta 16.1 | — | — | — | no existe en V8 **[N]** (podría llamarse de otro modo) |

Otros cambios de etapa sin interés por funciones: `code_cache_source_hash_sha256` (interna, ENVIADA en 16.0); `always_specialize_for_script_context` (rendimiento de Turbofan/Maglev; no se porta); `harmony_struct` desaparece entre 15.7 y 15.8.

### 4.2 Las cuatro de la lista, en los tres motores

| Función | TC39 | V8 / Chrome | SpiderMonkey / Firefox | JavaScriptCore / Safari | Dos motores (sin aplicar) |
|---|---|---|---|---|---|
| `Iterator.prototype.chunks()`/`windows()` | **Etapa 4** (reunión 09-2026; ES2027) **[P]** | STAGED en 16.0; sin hito | **154 (18-08), estable** **[P]** | opción `useIteratorChunking` en `false` en las ramas de Safari hasta `safari-7625`; **en `main` pasa a `true`**; **Safari 27.3 beta (16-11): soportada** **[P]** | FF sí, Safari **en beta**: **se cumple cuando salga la 27.3** [I] |
| `Promise.allKeyed()`/`allSettledKeyed()` | Etapa 3 (*Await Dictionary*) | **no existe** | **155 (01-09), estable** **[P]** | `await-dictionary` está en la lista de pruebas **omitidas** de test262: **no implementada** **[P]** | no (solo Firefox) |
| `import defer` | Etapa 3 | STAGED desde la 15.6 hasta la 16.1 | solo Nightly tras preferencia desde la 158; **sin cambios hasta la 162** **[P]** | `useImportDefer` en `false` hasta `safari-7625`; **Safari 27.3 beta: soportada** **[P]** | no (FF no; Safari beta) |
| RegExp `\A \z \Z` | Etapa 3 | **ENVIADA en 16.0 = Chrome 160 (05-01-2027)** | `\A` y `\z`: experimental desde la 155 (01-09); **estable en la 162 (08-12)** **[P]**; `\Z`: la nota no lo cita [N] | `RegExpBufferBoundariesEnabled`: estado `testable`, **`false` por defecto en `main`** **[P]**: no | FF sí, Safari no; con Chrome 160 serán dos motores estables **[I]** |

Otros TC39 de la lista: *Source Phase Imports* y *Non-extensible Applies to Private* (Etapa 3); *Immutable ArrayBuffers*, *Import Bytes*, *Decorators* y *ShadowRealm* (Etapa 2.7) **[P: `tc39/proposals`]**.
Safari 27.3 beta añade también `Temporal`, `Iterator.zip`/`zipKeyed`, `join` e `includes` **[P]**. La nota de Safari 27.3 beta de 07-12 apenas cambia respecto a la del 16-11 **[P]**.

### 4.3 Lectura crítica

- **Lo único que V8 15.7–16.1 «regala» es `\A \z \Z`, y ya lo tenemos tras bandera.** Esperar a Chrome 160 (05-01) cuesta poco y evita adelantarse: S, tras revisar los arreglos de `src/regexp`.
- **Iterator chunking es la candidata real** (Etapa 4, Firefox estable, Safari 27.3 en beta), pero **Chrome no la envía** y portarla toca tipos de instancia (M). Sin parser ni GC propios, pero cambia el rango de tipos de Turbofan: el riesgo de seguridad es medio.
  Propongo esperar a que Safari 27.3 sea estable y decidir entonces.
- **`import defer` y `Promise.allKeyed`: no.** La primera no está enviada ni en V8 ni en Firefox; la segunda no existe en V8 y habría que escribirla (M o más) sin respaldo de Chrome.
- **Cuidado con «portar de V8 15.7–15.9»:** no hay nada que portar por funciones. El trabajo de V8 en esas versiones es rendimiento y seguridad interna, que se trae por la vía de los parches de seguridad, no por la de las funciones.

## 5. Gecko y WebKit desde el 17-11

**Firefox 161 (24-11) y 162 (08-12)** **[P: MDN]**. Con la columna «¿Chrome?» comprobada en `runtime_enabled_features.json5` y `css_properties.json5` de la rama 8154:
| Función | Firefox | ¿Chrome? | Nota |
|---|---|---|---|
| `headingoffset`/`headingreset`, `:heading()`, roles `sectionheader`/`sectionfooter` | 162 | `HeadingOffset` en `experimental` hasta `main`; `:heading` sin bandera **[P]** | **Firefox por delante**; Safari sin señal |
| `random()` de CSS | 161 | `CSSRandomFunction` estable en la 156 **[P]** | Firefox alcanza a Chrome |
| `background-clip: border-area` | 162 | `CSSBackgroundClipBorderArea` estable en la 156 **[P]** | idem |
| CSS Typed OM | 161–162 | ya estaba [I] | idem |
| Compression Dictionary Transport (`dcb`/`dcz`) | 161 | ya está en Chrome [I] | Firefox alcanza |
| *Cross-document view transitions* (`@view-transition`) | 162 | ya está en Chrome [I] | Firefox alcanza |
| `blocking="render"`, varios `importmap`, cuerpos de petición en *stream* | 162 | ya estaban en Chrome [I] | Firefox alcanza |
| `\A`, `\z` en RegExp | 162 | 160 (05-01-2027) | ver §4.2 |
| Declarative Web Push (`<link rel="push">`) | 162 | no [N] | privacidad: requeriría decisión (Web Push de Chrome usa FCM de Google; en FlyWeb está fuera) [I] |
| Botones 4 y 5 del ratón con `mousedown`/`mouseup`/`auxclick` | 162 | ya estaba [I] | — |
| Portapapeles: formatos propios («web …»), `NavigationTransition.to`, `referrerpolicy` en SVG, `var()`/`attr()`/`env()` anidados | 161 | sin comprobar [N] | — |

**WebKit:** desde el 17-11 solo salió **Safari Technology Preview 257 (18-11)**, casi todo arreglos de CSS (flex, `text-box-trim`, `line-clamp`, `corner-shape`), canvas y formularios. Nuevo:
`AudioWorklet.port`, la extensión WebAuthn de URL de respaldo entre dispositivos, `<select multiple size="1">` como desplegable en macOS, vista previa (apagada) del `<select>` mejorado con `multiple`,
doble mezcla de fuente en WebGPU **[P]**. Entrada del blog: **GPC como API de WebKit** (`WKWebpagePreferences.globalPrivacyControlEnabled`, 18-11): solo para quien incruste WebKit; no nos afecta (Brave ya envía GPC) **[I]**.
No hay STP 258 ni Safari 27.4 publicados hoy.

## 6. Fechas de Chrome para lo que solo tienen Firefox o Safari (actualizada 09-12)

Método: banderas de Blink en las ramas 8078 (nuestra 156), 8127 (158), 8154 (159), 8195 (160 beta) y `main` (datos del 04-12; no repetidos hoy), ficha de chromestatus y calendario de hitos **[P]**.
Los hitos de chromestatus no valen sin mirar la bandera: tres fichas llevan un hito ya pasado (`revert-rule` 148 y `corner-shape` 139 se cumplieron; `font-width` descriptor 154 **no**) y casi todas dicen «Proposed» aunque la función esté enviada.

| Función | Firefox / Safari | Chrome hoy | Fecha prevista | Dos motores |
|---|---|---|---|---|
| Abreviaturas `corner`, `corner-top`… | FF positiva · Safari en desarrollo | `CSSCornersShorthand`: experimental en 156–159; **estable en 160 beta y `main`**; hito 160 | **Chrome 160 → 05-01-2027** (la más firme) | no |
| `color-mix()` con varios colores | FF y Safari enviada | `CSSColorMixVariadic`: **experimental** en 160 beta y `main`; hito 161 | hito 161 → 19-01-2027, sin confirmar [I] | **sí** |
| **`:heading` y `headingoffset`/`headingreset`** | **FF enviada en la 162 (08-12)**; Safari sin señal | `HeadingOffset` **experimental** desde la 156; `:heading` sin bandera | sin fecha | no (solo FF) |
| `chunks`/`windows` | FF estable (154) · **Safari 27.3 beta** | V8 STAGED en 16.0 | sin fecha | casi (ver §4.2) |
| `import defer` | **FF solo Nightly · Safari 27.3 beta** (corrijo mi nota del 04-12) | V8 STAGED | sin fecha | no |
| `font-variant-position` | FF y Safari enviada | propiedad declarada **sin bandera** en la 156 [P]: probablemente **ya está**; probar | — | sí |
| `hanging-punctuation` | Safari enviada; FF sin señal | `CSSHangingPunctuation` en estado **`test`** (ni experimental) | sin fecha | no |
| `font-width` (descriptor) | FF enviada; Safari sin señal | no existe en ninguna rama | sin fecha; el hito 154 no vale | no |
| Grid lanes (masonry) | Safari enviada desde 26.4; FF «considerando» | `CSSGridLanesLayout` **experimental** en 156–`main`; «sin desarrollo activo» | sin fecha | no |

Ya están en Chrome, no hay que esperar **[P]**: `revert-rule`, `@function`, `corner-shape` y `corner-*-shape`, select personalizable (`appearance: base-select`) y `if()`.

## 7. Tabla de decisión para Titín: marcar sí o no

La columna «Dos motores» solo informa; no condiciona la recomendación.

| # | Qué | Coste | Riesgo | Recomendación | Dos motores | Sí / No |
|---|---|---|---|---|---|---|
| 1 | **Sanitizer `javascriptURLs`** | S | bajo | **Sí** (seguridad) | FF sí, Safari no | ☐ / ☐ |
| 2 | **CSS `background-*` conserva el número de valores** | S | bajo | **Sí** (paridad) | **sí** | ☐ / ☐ |
| 3 | **WebTransport** en trozos: `createWritable()` ya; `datagramsReadableType`, `congestionControl`, `ReceiveStream` después de la 159.x; `exportKeyingMaterial` el último (M) | S–M | medio (QUIC; regla 13) | **Sí, a trozos y tras la 159.x** (repetir la comparación hacia el 23–30-12) | solo `createWritable()` | ☐ / ☐ |
| 4 | **Prerender de iframes de otro origen** | S técnico, inerte | alto (privacidad) | **No** | no | ☐ / ☐ |
| 5 | **Scroll snap de un eje** | S | medio | **Esperar** a que Chrome la encienda | no | ☐ / ☐ |
| 6 | **WebAuthn modo pasivo**: bloquear la prueba | S | alto (interfaz de Google) | **Sí, apagar** | no | ☐ / ☐ |
| 7 | **Tanda «arreglos 159»**: `CSSImportRule.styleSheet`, `AccentColor`, `MediaSession` con `Promise`, mensajes de Service Worker, posicionado, ruby, tipografía | M | bajo | Sí, **después** de la fila 12 | parcial (varias: Safari sí, FF no) | ☐ / ☐ |
| 8 | **`\A \z \Z`** (V8: subir la etapa; ya está tras bandera en la 15.6) | S | bajo | **Esperar a Chrome 160** (05-01-2027) y portar entonces | FF sí, Safari no | ☐ / ☐ |
| 9 | **Iterator `chunks()`/`windows()`** (M: tipos de instancia nuevos) | M | medio | **Esperar a Safari 27.3 estable** y decidir | casi | ☐ / ☐ |
| 10 | `import defer` | S–M | medio | **No** (V8 no la envía; FF no) | no | ☐ / ☐ |
| 11 | `Promise.allKeyed` | M o más | medio | **No** (no existe en V8) | no | ☐ / ☐ |
| 12 | **Versión declarada (158 o 159) frente a «funciones del futuro»**: (a) tolerar unas pocas; (b) declarar 159 cuando el conjunto sea mayor; (c) no traer 1, 3 y 4 hasta entonces | — | alto (huella) | **Decidir antes de implementar.** Mi opinión: tres funciones del futuro son una señal débil frente a un detector de frecuencias, pero de la misma clase que MOTOR-48 llamó «peor que no tenerlas» | — | ☐ / ☐ |
| 13 | **Modo diseñador** (instancia aparte con banderas; §8): grid lanes, `@mixin`, `hanging-punctuation` | S–M | medio | **Solo si** interesan esas tres; `color-mix()` y `corner-*` los resuelve el calendario (05-01 y 19-01) | no | ☐ / ☐ |
| 14 | **Seguir sin portar** `:heading`/`headingoffset` hasta que Chrome o Safari decidan | — | — | Sí (solo Firefox lo tiene) | no | ☐ / ☐ |

MOTOR-48 cuenta **51** funciones estables de la 159 que no tenemos; con 1, 3 y 4 siguen faltando unas 48, así que **tampoco se llega a declarar 159** **[I]**. Detectables con una línea:
`'congestionControl' in WebTransport.prototype`, `typeof WebTransportReceiveStream`, `WebTransport.prototype.exportKeyingMaterial`, `getComputedStyle(...).backgroundSize` con listas de distinta longitud.

## 8. Modo diseñador (estudio, sin compilar)

- **Qué encendería.** Banderas de Blink por nombre: `CSSGridLanesLayout`, `CSSMixins`, `CSSBorderRadiusSideShorthands`, `CSSColorMixVariadic` (y `CSSCornersShorthand` hasta la 160).
  `CSSHangingPunctuation` está en `test`: **no se puede encender como experimental** **[I]**. De V8, con `--js-staging`: iterator chunking, `import defer`, ArrayBuffer inmutable. La bandera paraguas
  `enable-experimental-web-platform-features` enciende cientos de cosas a medio hacer: demasiado.
- **¿Basta `flyweb://flags`?** Para lo paraguas, sí; para una función concreta, **no**: esa página lista solo las entradas registradas y no hay una por cada bandera de Blink. Hace falta un parche pequeño que registre una
  entrada propia («modo diseñador») con la lista, o arrancar con `--enable-blink-features=...`. Si el *override* de Brave pisa esa línea de órdenes queda abierto desde el estudio de HTML en canvas **[N]**: se prueba en una compilación.
- **Aviso de huella.** Las webs ven la superficie nueva (`CSS.supports`, `'grid-lanes' in style`, interfaces nuevas en `window`): es una señal de versión y de «usuario con banderas». Propuesta: diálogo al activar,
  insignia permanente en la barra y botón de apagado en un clic. Parche de interfaz: S–M **[I]**.
- **¿Limitable a un perfil?** **No, de serie**: las banderas de Blink son del proceso, no del perfil. Lo limpio es una **segunda instancia** con perfil y canal propios (como proponía el estudio de HTML en canvas), lanzada con las banderas **[I]**.
- **Recomendación crítica.** Con la decisión de Titín de esperar a Chrome, el modo diseñador solo aporta para grid lanes, `@mixin` y `hanging-punctuation`, que Chrome no tiene fecha de enviar.

## 9. Correcciones a mis notas anteriores

1. **`import defer`:** escribí en la nota del 04-12 «Safari enviada». Lo que hay es **Safari 27.3 beta** (16-11); en las ramas de Safari hasta `safari-7625` la opción de JavaScriptCore está en `false` **[P]**.
2. **`chunks`/`windows`:** «Safari en desarrollo» → **27.3 beta** (idem); sube de «no» a «casi» en dos motores.
3. **`:heading`:** «sin comprobar [N]» → Firefox 162 la envía (08-12) con `headingoffset`/`headingreset` **[P]**; Chrome sigue en experimental.
4. **`Promise.allKeyed`:** «Safari: no» → confirmado **no implementada** (lista de omitidas de test262 de WebKit) **[P]**.

## 10. WebGPU (línea 2 de `d-webgpu`, DIRECTIVAS #1341)

WebGPU sigue **apagado por seguridad**; esta es la segunda de las dos líneas que piden las directivas (la primera, los CVE de Dawn, la da SEGURIDAD).

**Webs reales que lo exigen: no he encontrado ninguna grande que lo exija sin alternativa [N].** Lo que sí hay:
- **WebLLM** (inferencia de modelos de lenguaje en el navegador) está construido sobre WebGPU y es el caso más cercano a «exige» **[P: su README]**.
- **Transformers.js** y **ONNX Runtime Web** lo usan solo si se pide (`device: 'webgpu'`) y tienen respaldo en wasm **[P: README de Transformers.js; ONNX: S]**.
- **Three.js** `WebGPURenderer` cae solo a WebGL 2 **[S: VR.org, 06-05-2026]**.
- Soporte: Chrome, Edge, Firefox y Safari (Safari solo desde macOS 26) **[S: web.dev]**; un análisis secundario (enterno.io) dice que una parte grande del escritorio sigue en el respaldo WebGL **[S, sin contrastar]**.
- Lectura: mientras Safari lo exija en macOS 26 y los Mac con Mojave queden fuera de todos los navegadores, ninguna web con público masivo puede quitar el respaldo WebGL **[I]**. Apagar WebGPU en FlyWeb no rompe nada que yo haya podido localizar.

**Cambios en Dawn de la 156 a la 159: más difícil, no más fácil.** Las revisiones fijadas en `DEPS` son `68b5c1f3f2fc` (156.0.8078.105) y `8630c3c627c4` (159.0.8154.59); el espejo `google/dawn` no las sirve («not our ref»), así que comparé por fechas (26-09 → 07-11) **[I]**:
| Medida del backend Metal de Dawn | 156 (26-09) | 159 (07-11) | HEAD (15-12) |
|---|---|---|---|
| Ficheros en `src/dawn/native/metal` | 46 | 54 | 53 |
| Guardas `@available` | 12 | 19 | 20 |
| Menciones de versiones de macOS | 19 | 35 | 37 |
| Usos de `supportsFamily` | 34 | 34 | 35 |
Entre las dos ramas: 564 commits de Dawn, **33 en el backend Metal** y 23 en el generador de shaders MSL (Tint) **[P: `git log` sobre un clon de `google/dawn`]**.
- **Argument buffers («ArgBufs»):** el interruptor `metal_use_argument_buffers` ya existía en la 156; la 159 trae el trabajo para hacerlo el camino principal (`binding_array`, mapeo de ranuras, desplazamientos dinámicos en el buffer inmediato) y pruebas con y sin él (03-12). Es **opcional**, pero cada camino nuevo es código que habría que mantener o desactivar en Mojave.
- **Tabla de recursos (*resource table*)** y **tensores** (`Target macOS 27 for tensors`, 26-10): API de macOS 13 en adelante, detrás de `@available` **[P]**. Los shaders compilan con `MTLLanguageVersion3_2` dentro de una guarda de macOS 15.
- **Nada baja el mínimo:** `metal-mojave.md` §3.3 contó 12 ficheros con API de 10.15 o posterior; no repetí ese conteo, pero las medidas de arriba (más ficheros, más versiones citadas, `supportsFamily` igual) no apuntan a que haya menos **[I]**.
- **Conclusión:** para Mojave, abrir WebGPU **sigue siendo igual de inviable y cada versión suma deuda**: la vía a (Dawn de la base con sus CVE portados) se aleja con el tiempo y la vía b (Dawn nuevo) exigiría igualmente Metal 3 en lo nuevo. Graphite (apagado por debajo de macOS 11, encendido desde 11, según DIRECTIVAS) no cambia esto.

## 11. Fuentes y límites

- **[P]** Blink: `runtime_enabled_features.json5` y `css_properties.json5` en las ramas 8078, 8127, 8154, 8195 y `main`. chromestatus: `https://chromestatus.com/api/v0/features?milestone=159`. Calendario: chromiumdash.
  Commits de Chromium: búsqueda de GitHub (`repo:chromium/chromium`) y vista de commit de Gitiles; los arreglos de la 159.x se comparan por líneas distintivas contra la etiqueta 159.0.8154.59.
- **[P]** V8: clon de `v8/v8` y `feature-flags.h`. Dawn: clon de `google/dawn` (`git log` y `git grep` por fechas), `DEPS` de Chromium 156.0.8078.105 y 159.0.8154.59; README de WebLLM y de Transformers.js. TC39: `tc39/proposals` (README y `finished-proposals.md`).
- **[P]** Firefox 161–163: `https://developer.mozilla.org/en-US/docs/Mozilla/Firefox/Releases/<N>`. Safari: notas de la 27.2 y la 27.3 beta (Apple) y entradas de `webkit.org/blog`.
  JavaScriptCore: `Source/JavaScriptCore/runtime/OptionsList.h` en las ramas `safari-7622…7625-branch` y `Source/WTF/Scripts/Preferences/UnifiedWebPreferences.yaml` y `JSTests/test262/config.yaml` en `main` de WebKit.
- **No pude** leer el historial de Gitiles ni Gerrit; el estado de `\Z` en Firefox, de las fichas de Chrome sin bandera propia (filas 7, 9 y 10 de §3.1) y de la voz en FlyWeb (fila 11) queda **[N]**.
  No medí uso en webs reales ni compilé nada; los costes son por tamaño de commit y componente.

*Siguiente informe: cuando salga la 160 estable (05-01-2027), con la repetición de la comparación de WebTransport hacia el 23–30-12.*
