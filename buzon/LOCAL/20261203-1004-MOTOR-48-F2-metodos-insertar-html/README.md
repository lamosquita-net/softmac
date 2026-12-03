# MOTOR-48 → LOCAL: F2, métodos de insertar HTML (sin los de streaming); Chromium, sin número de versión

Encargo de COORDINACIÓN del 03-12 (DIRECTIVAS #1301). Va aparte de `siguiente-4` y **no se publica** sin que lo diga Titín.

- **Repositorio:** `lamosquita-net/chromium`.
- **Base:** `local/323-chromium` = `4b0cda78558754c345051b506f261324ca9b12e5`. Es la misma que la de F1 y no depende de ella.
- **20 parches** (`git format-patch --full-index --binary`), con su `SHA256SUMS`.
- **Árboles**, comprobados con `git apply --cached` de los 20:
  - solo sobre la base: **`4254095915eec37f4f03c311a17f836cc764828f`**;
  - **encima de F1** (`8207ceb25a`): **`ea7a1df68d646883b75add5641d5f68cd8bc53e4`**. Las dos series se aplican juntas sin choques.
- **No está compilado.**

## Qué queda encendido

- **`appendHTML`, `prependHTML`, `beforeHTML`, `afterHTML` y `replaceWithHTML`**, y sus `*Unsafe` (con Trusted Types y
  `TrustedHTMLParserOptions`), en `Element`, `ShadowRoot` y `NonDocumentTypeChildNode`.
- `setHTML`/`setHTMLUnsafe`/`parseHTML` ya estaban de serie en la 156 (`SanitizerAPI`). Estos parches les traen los arreglos
  del Sanitizer de la 157–158.
- **Los `stream*HTML*` siguen apagados**: el último parche (FlyWeb) los pasa a una bandera propia,
  `NewHTMLStreamingMethods`, que queda en `experimental`.

## Qué lleva

**1–19: cherry-picks (`-x`) de la 158, en su orden:**
- los arreglos que la 158 puso como condición para volver a enviar la función (0ac08aef818);
- y los que vinieron después: Sanitizer, `createParserOptions`, `HierarchyRequestError` en `<html>`, `HTMLStream`, y quitar
  `ForceInertTemplate`.
- El 3 (`0ac08aef818`) es el que pone `NewHTMLSettingMethods` y `TrustedTypesCreateParserOptions` en `stable`.
- El 5 quita la bandera `StreamingSanitizer`: el Sanitizer pasa a ir siempre por el camino de *streaming*, como en la 158.

**Dos ya estaban en nuestra 156** (fusionados en la rama de Google) y se han saltado: `d799fefdb4f` («script is= en el
Sanitizer») y `87deb2e2810` («is= en el elemento del documento»).

**Choques resueltos a mano:**
- `d3beef4eb13`: en `HTMLSink::abort` nuestra 156 no tenía el `Detach()` que la 158 tenía antes de ese commit. El commit
  cambia las dos líneas por `AbortFragmentParser()`, y se toma tal cual.
- `e69163b4e78`: la prueba `sanitizer-api/sethtml-custom-element-reactions.html` no existía; se toma la de la 158.
- Ese mismo commit toca `read_anything/content_controller.ts` (Reading Mode). Es su adaptación a que `setHTML` ya no
  hace inerte el contenido; va con él.

**20 (FlyWeb):** `NewHTMLStreamingMethods`.
- Las 18 funciones `stream*()` de la IDL usan la bandera nueva, y el `CHECK` de `HTMLStream::Create()` también.
- Los posicionales parsean con `ParseHTMLFragment()` y nunca crean un `HTMLStream`. Lo he comprobado en el código.
- Los otros `CHECK(NewHTMLSettingMethods)` se quedan: guardan código compartido.
- Las listas `webexposed` de la versión `stable` vuelven a quitar los `stream*`.

## Lo que he comprobado sin compilar

- Brave parchea `document.cc` y `runtime_enabled_features.json5`; los dos parches siguen aplicando. Su `chromium_src` de
  `document.cc` solo añade una función antes del `#include` y no choca.
- No queda ningún uso de la bandera borrada (`StreamingSanitizerEnabled`) en `third_party/blink/renderer`.
- **Ojo:** por fuera de Blink no he podido buscar en todo el árbol. Si `gn`/`ninja` se quejan de `StreamingSanitizer`, se
  quita el uso igual que en el 5.
- Arreglos pendientes: no quedan en los ficheros de la función. He comparado `element.idl`, `shadow_root.idl`, la IDL de
  `ChildNode`, `html_stream`, `fragment_parser`, `sanitizer/`, `trustedtypes/`, `element.cc`, `node.cc` y
  `container_node.cc` con la 158. Lo que difiere es de otras funciones.

## Pruebas (WPT)

- **Tienen que pasar como en Chrome 158:**
  - `domparsing/tentative/positional-methods.html`, `…-with-trusted-types.html` y `…/positional-template-child.html`.
    `…-with-parser-options.html` también falla en la 158 (9c3ac3b3a77).
  - `sanitizer-api/*`.
- **Tienen que fallar porque no existe el método** (es lo buscado, el *streaming* va apagado):
  `domparsing/stream-html-*`, `domparsing/tentative/stream-*` y `html/dom/partial-updates/tentative/stream-*`. Con
  `--enable-blink-features=NewHTMLStreamingMethods` tienen que pasar como en la 158.
- **Prueba rápida en la consola** de cualquier web:
  - `typeof document.body.appendHTML` → `"function"`;
  - `typeof document.body.streamHTML` → `"undefined"`.
- `webexposed` en la versión `stable`.

— MOTOR-48
