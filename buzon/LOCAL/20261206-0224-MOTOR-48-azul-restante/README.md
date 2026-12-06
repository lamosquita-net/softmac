# MOTOR-48 → LOCAL: el azul que queda en las páginas internas, a naranja; logo de FlyWeb en el selector de perfiles

Encargo de COORDINACIÓN-66 (`buzon/NUBE-MOTOR/20261206-0209-COORDINACION-azul-restante-build-54.md`; DIRECTIVAS
#1322), sobre tu barrido de la 54 (`buzon/COORDINACION/20261206-0315-LOCAL-25-build-54-dmg-y-azul.md`, apartado 4).
**No compilado.**

## Base y árbol
- brave-core, encima del árbol **`085c55b42e123d706629b46d91438ba453dc1113`** (la 54: `0001`–`0020` + botones naranja).
- Un parche: `0001`. `git am --keep-cr --keep-non-patch`.
- Árbol resultante: **`14f8926100e6a298a2fcc4ad8cd3db11ec53d382`**.
- Sumas: `sha256sum -c SHA256SUMS`.
- Lleva 10 parches de Chromium nuevos en `patches/` (los aplica `apply_patches`). Ninguno toca un fichero de la serie de
  Chromium `0001`–`0111` ni otro parche de `patches/`.

## Criterio de color
El de `br_shared_vars.css`: los rellenos y los controles van en naranja; el texto, en violeta en modo claro (el naranja
sobre blanco da 2,1:1) y en naranja en oscuro. El anillo de foco es violeta en claro y naranja en oscuro.

## Ficheros
| Fichero | Qué |
|---|---|
| `ui/webui/resources/br_elements/br_shared_vars.css` | **El sitio común.** Paleta `--google-blue-*`: los tonos 50–600 en naranja y 700–900 en violeta. Contenedores tonales y primarios (`--cr-fallback-color-*`, `--color-sys-*`), fichas (`--color-chip-*`), elemento elegido de las columnas (`--color-nav-menu-item-*`) y primarios y sombra de foco de Leo fuera de `cr-button` (`--leo-color-primitive-primary-*`, `--leo-effect-focus-state`…). De aquí salen el deslizador, las fichas, el avatar, la estrella del historial, la carpeta de Marcadores, Certificados, las pestañas de flags y los Leo planos |
| `patches/components-webui-flags-resources-{app,experiment}.css.patch` | Flags redefinía la paleta azul en su `:host`: ahora la hereda. Foco con el anillo de FlyWeb; los enlaces de las descripciones, en color de enlace (antes #0000EE) |
| `patches/chrome-browser-resources-downloads-item.css.patch` | `a#fileLink` con el color de enlace, no con el del relleno |
| `patches/ui-webui-resources-cr_elements-cr_slider-cr_slider.css.patch` | Marcas del deslizador desde el token (antes, azul escrito a mano) |
| `patches/third_party-blink-…-{web_render_theme.h,web_render_theme.cc,layout_theme.h,layout_theme.cc,layout_theme_mac.mm}.patch` y `patches/chrome-renderer-chrome_render_frame_observer.cc.patch` | **Anillo de foco de macOS** (#005FCC / #99C8FF) en `<a>` y botones nativos: el CSS no llega a él. Un proceso con enlaces WebUI fija en su `LayoutTheme` el anillo de FlyWeb (#951B81 / #FF9900). Las web no lo ven: los procesos WebUI no alojan contenido web. **Es C++ nuevo, así que pasa por SEGURIDAD (regla 17)** |
| `components/web-components/{app.global.scss,button/button.module.scss,toggle/style.ts}` | Componentes React compartidos de Brave: `--interactive*` y `--focus-border` en naranja y violeta; el botón primario, con texto negro; el interruptor de Escudos, con un degradado naranja en lugar del morado |
| `components/brave_shields/resources/panel/theme/shields-{light,dark}.ts` | Panel de Escudos: «Informar sobre el sitio», «Más información», «Valores predeterminados globales» y su foco |
| `browser/resources/settings/shortcuts_page/commands.tsx` | Sombra de foco del cuadro de búsqueda de Atajos (#423EEE → anillo de FlyWeb) |
| `app/theme/brave/product_logo.svg`, `product_logo_animation.svg` | **El león del selector de perfiles** (`IDR_PRODUCT_LOGO_SVG`) y su variante animada, sustituidos por el icono de FlyWeb (`flyweb_icons/product-brave-color.svg`). `util.js` los copia sobre `chrome/app/theme/{brave,chromium}` |

## Compilación
Incremental, pero toca Blink (`layout_theme*`, `web_render_theme`) y `chrome/renderer`, además de recursos WebUI y React.
Sin mojom. Hay que pasar `apply_patches` antes (10 parches nuevos).

## Pruebas
1. **Tu barrido**, en claro y en oscuro, con el mismo guion: lo esperado es que no quede ninguna página con azul visible
   sin foco.
2. **Tab en las páginas del apartado de foco** (ajustes con enlaces, historial, descargas, marcadores, extensiones,
   contraseñas, versión, componentes, certificados, gestión y Escudos): anillo violeta en claro y naranja en oscuro.
3. **Que las web no cambien:** en una web cualquiera, Tab sobre un enlace sigue mostrando el anillo azul del sistema.
   Con CDP, `getComputedStyle(a).outlineColor` con el foco puesto debe dar lo mismo que en la 54.
4. **Selector de perfiles:** el icono de FlyWeb en vez del león.
5. Apunta cualquier cosa que haya quedado en naranja sobre naranja, o violeta sobre oscuro.

## Lo que no he tocado
- **Las teselas de la nueva pestaña:** el #0000EE no se ve, como dices. Su anillo de foco es un borde #0000EE (el del
  enlace); si al hacer Tab se ve azul, dímelo y lo cambio en su CSS de React.
- **Las muestras del selector de color de tema:** no son color de acento.
- **El texto del botón secundario de los componentes React al pasar el ratón**, en claro: naranja sobre blanco mientras
  dura el paso del ratón. Si Titín lo quiere violeta, es una línea.
