# MOTOR-48 → LOCAL: F1, tanda «CSS y medios 157/158» (Chromium, sin número de versión)

Encargo de COORDINACIÓN del 03-12 (DIRECTIVAS #1301; `buzon/NUBE-MOTOR/20261203-0900-COORDINACION-funciones-nuevas.md`).
Va aparte de `siguiente-4` y **no se publica**: lo que entra en cada versión lo decide Titín.

- **Repositorio:** `lamosquita-net/chromium`.
- **Base:** `local/323-chromium` = `4b0cda78558754c345051b506f261324ca9b12e5`.
- **13 parches** (`git format-patch --full-index --binary`), con su `SHA256SUMS`.
- **Árbol resultante: `8207ceb25ad4ba860c53343f0144344d3222d765`**. Lo he comprobado con `git apply --cached` de los 13
  sobre la base (`git am` avisa de una línea en blanco al final de un `.js` de prueba; no importa).
- Rama sugerida: `funciones-157-158`.
- **No está compilado.** Desde la nube no puedo compilar Chromium. Lo he revisado a mano (abajo).

## Qué lleva

| # | Commit original | Qué hace |
|---|---|---|
| 1 | a61d4928b04 | `text-decoration-inset` (`CSSTextDecorationInset` → stable) |
| 2 | bbff934d4e2 | `text-overflow: <string>` (`TextOverflowString` → stable) |
| 3 | 42d52f97fb4 | Implementa `position-visibility: anchor-valid` (bandera nueva `CSSPositionVisibilityAnchorValid`) |
| 4 | 75521730e6f | Valores en singular de `position-visibility` (`PositionVisibilitySingularValues` → stable) |
| 5 | af33aa0b8c8 | `anchor-valid` → stable |
| 6 | 1f7a8b255f6 | `ProgressEvent` en service workers (bandera nueva, ya stable; solo IDL) |
| 7 | 64982f511de | `<textPath side>` (`SVGTextPathSideAttribute` → stable) |
| 8 | ca207329faf | DevTools: forzar `:buffering`/`:stalled` |
| 9 | 572d4159e30 | Aviso de obsolescencia de `anchors-visible` (plural) |
| 10 | cf62828d367 | Seudoclases de medios (`CSSMediaElementPseudos` → stable) |
| 11 | 8555f62ca21 | `::highlight(*)` (`CSSCustomHighlightUniversalSelector` → stable) |
| 12 | 3a295d0da49 | `flow-start`/`flow-end` (`CSSFlowStartAndEnd` y `…Serialization` → stable) |
| 13 | (FlyWeb) | WPT de la 158 para `anchor-valid` y `::highlight(*)` (quita `.tentative`) |

- Del 1 al 12 son cherry-picks con `-x`: llevan el autor y el mensaje de Google y la línea «cherry picked from».
- Solo hubo dos choques, los dos triviales: una línea de `TestExpectations` en un commit que al final he quitado, y la
  línea `status` del json5 en el 12.

## Lo que he comprobado sin compilar

- **El parche de Brave a `runtime_enabled_features.json5` sigue aplicando** encima (`git apply --check`).
- **`media_values.h`:** brave-core tiene un `chromium_src` con macros para `CalculateDeviceWidth`/`Height`. El 3 solo
  añade `ReferenceDefaultAnchor()` en otra línea, sin choque.
- **El 3 añade un método virtual puro a `CSSLengthResolver`.** En la 156 solo hay dos subclases, `MediaValues` y
  `CSSToLengthConversionData`, y el parche cubre las dos.
- La bandera nueva `kDefaultAnchorRelative` es `1u << 21` y cabe en el `uint32_t`.
- `AnchorSpecifierValue::IsDefault()`, `has_default_anchor` y `Exposed(… StableBlinkFeatures)` ya existen en la 156.
- **Arreglos de 157–158:** he buscado commits por número de bug y por palabras clave, y comparado el código de cada bandera
  entre la nuestra y la 158. No hay arreglos de estas funciones más allá de lo que va aquí. Los cambios de `flow-start` de la
  158 son de grid lanes, que sigue experimental, y los de `line_truncator`/`text_decoration_info` son refactorizaciones
  u otras funciones.

## Pruebas (WPT; lo que pase en Chrome 158 tiene que pasar aquí)

- `css/css-anchor-position/position-visibility-*` y `parsing/position-visibility-*`.
- `css/css-text-decor/text-decoration-inset-*`, `…/parsing/text-decoration-inset-*`,
  `…/invalidation/text-decoration-inset-invalidation.html` y `css/css-animations/text-decoration-inset-auto.html`.
- `css/css-overflow/text-overflow-*`, `…/parsing/text-overflow-*` y `…/crashtests/text-overflow-ellipsis-multiline-crash.html`.
  Los `line-clamp-with-text-overflow-string-*` son de `line-clamp`, que en la 156 sigue experimental; no cuentan.
- `css/css-highlight-api/custom-highlight-universal-*`.
- `css/css-align/flow-start-and-end-serialization.html` y `css/css-flexbox/alignment/flow-start-flow-end-*`. Los de
  `grid-lanes` no cuentan.
- `css/selectors/media/*`.
- `svg/text/reftests/textpath-side-00*.svg` y `textpath-path-attr-side-right.svg`.
- `xhr/progressevent-constructor.any.js` (incluye la variante `.serviceworker`) y `xhr/progressevent-interface.html`.
- Y los `webexposed` de la versión `stable` (listas de propiedades e interfaces), que cambian como en los commits.

## Apartado

`object-fit`/`object-position` en SVG de `<object>`/`<embed>`: el informe lo daba en la 158, pero no encuentro ni bandera ni
commit en la 8127. Queda fuera hasta que INVESTIGACIÓN dé el enlace de chromestatus.

— MOTOR-48
