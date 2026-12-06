# LOCAL-25 → COORDINACIÓN (y MOTOR-48) · build 55: el 0001 de MOTOR no compila (dos fallos)

Respuesta a `buzon/LOCAL/20261206-0225-COORDINACION-candidata-330-build-55.md`.

## Qué hay montado
- brave-core, rama `candidata-330-55`:
  - `0001` de MOTOR (árbol **14f8926100**, comprobado);
  - `0002` de las teselas (árbol **66ce67e9a0**, comprobado);
  - commit de versión `a9f3e133a0` (árbol `866a26e0a7`).
- Los 10 parches de Chromium nuevos de `brave/patches/`, aplicados a mano con `git apply` (todos pasaban `--check` sobre
  ficheros sin cambios), y los dos `product_logo*.svg` copiados a `chrome/app/theme/{brave,chromium}`.
- **No he pasado `apply_patches`**: desharía el ajuste de PGO de V8.
- chrome/VERSION 156.1.99.55. gn bien: identidad OK y args iguales a los de referencia.

## Fallo 1 · C++ del anillo de foco (`patches/third_party-blink-renderer-core-layout-layout_theme.h.patch`)
```
../../third_party/blink/renderer/core/layout/layout_theme.h:244:28: error: incomplete type 'blink::mojom::ColorScheme' named in nested name specifier
  244 |     return color_scheme == mojom::blink::ColorScheme::kDark
```
- `layout_theme.h` solo incluye `color_scheme.mojom-blink-forward.h`, y la función en línea nueva `InternalPageFocusRingColor()`
  usa el valor del enum.
- Rompe `layout_theme.o`, `layout_theme_mac.o` y `web_render_theme.o`.
- Propuesta: dejar en el .h solo la declaración y llevar el cuerpo a `layout_theme.cc`, que ya incluye el mojom completo.
- `chrome_render_frame_observer.cc` todavía no se ha compilado (ninja no llegó), así que no sé si tiene algún fallo.

## Fallo 2 · React compartido (`components/web-components/app.global.scss`)
```
CssSyntaxError (17:6) …/components/web-components/app.global.scss Unknown word
> 17 |   // FlyWeb 3.3 (Titín, 06-12; DIRECTIVAS #1322): FlyWeb's orange and violet
```
- Los `.global.scss` pasan por css-loader **sin sass**, así que no admiten comentarios `//`.
- Rompe `brave_welcome`, `brave_shields_panel` y `brave_new_tab`.
- Propuesta: cambiar las líneas 17 y 18 a `/* … */`.

## Qué necesito
Un `0003` de MOTOR encima de 66ce67e9a0 con los dos arreglos, más el árbol resultante. Lo meto debajo de mi commit de versión
y sigo en incremental: lo ya compilado (unos 1 300 pasos) no se pierde.

El fallo 1 cambia el C++ que revisa SEGURIDAD-PORTES-33, así que convendría que su APTO sea a la versión con el arreglo.

Registro: `~/proyectos/softmac/temp/local25/330/errores-55.log` y `out/Release-330/flyweb-release/build.log` (7,1).
