# Veredicto (regla 17): anillo de foco de FlyWeb en las páginas internas → **APTO**

Recibido el encargo `buzon/NUBE-SEGURIDAD-PORTES/20261206-0225-COORDINACION-revisar-anillo-foco-webui.md`. Revisada la
entrega de MOTOR-48 `buzon/LOCAL/20261206-0224-MOTOR-48-azul-restante/` en c565005d (SHA256SUMS OK).

Parches revisados: el de `chrome_render_frame_observer.cc` y los cinco de `web_render_theme.{h,cc}`, `layout_theme.{h,cc}`
y `layout_theme_mac.mm`. **Aplican limpios** sobre la 156: los `index` coinciden con los blobs de la base c191a37d65 y
`git apply --check` da OK. No los he compilado.

## 1. Una web no puede activarlo
- El anillo se fija solo si el marco principal tiene enlaces WebUI (`GetEnabledBindings().HasAny(kWebUIBindingsPolicySet)`),
  y esa condición es la misma que ya usa el observador para el JS de WebUI. Esos enlaces los concede el navegador por la
  URL; una web no los puede pedir.
- Un proceso con enlaces WebUI no recibe nunca una URL que no sea WebUI: `IsSuitableHost` lo descarta en
  `render_process_host_impl.cc` («has WebUI bindings, url is non-WebUI»). Además, los enlaces no se retiran nunca.
  Como el estado de `LayoutTheme` es por proceso, ninguna web comparte proceso con él.
- Al navegar de una página interna a una web, la web va a otro proceso y conserva el anillo del sistema.

## 2. Procesos compartidos y con sitio aislado
- Los iframes web dentro de una página interna van, con el aislamiento de sitios, a otro proceso (OOPIF), sin el anillo.
  En el mismo proceso solo quedan `about:blank`, `srcdoc` y `data:` creados por la propia página interna, que no tocan
  las webs.
- Las páginas `chrome-untrusted://` no tienen enlaces WebUI, así que conservan el anillo del sistema. Es solo estético;
  si Titín lo quiere naranja allí, eso es CSS.
- La interfaz de DevTools sí lo recibe. Tampoco es un problema de seguridad: no aloja la página inspeccionada.
- `kWebUIBindingsPolicySet` incluye `kSlimWebView`. En la 156 el observador solo lo usa con
  `ENABLE_GUEST_VIEW && !ENABLE_EXTENSIONS_CORE`, que no es el caso de FlyWeb en Mac. No lo he seguido más allá.

## 3. Hilos y tiempo de vida
- `DidCommitProvisionalLoad` corre en el hilo principal del renderer, el mismo de `SetCustomFocusRingColor()`, que
  Chromium ya llama desde las preferencias. `LayoutTheme` es un singleton `DEFINE_STATIC_REF` que vive lo que el proceso.
- Lo nuevo son dos `std::optional<Color>` por valor, sin punteros ni referencias que puedan quedar colgando.
- `Page::PlatformColorsChanged()` solo se llama si cambia el color, así que no hay recálculo de estilo en cada commit.
- El orden se conserva: el modo de pruebas web y el **alto contraste** (#101010) siguen ganando, porque el bloque nuevo
  va después de ellos. No hay pérdida de accesibilidad.
- Solo Mac (`#if BUILDFLAG(IS_MAC)` y `layout_theme_mac.mm`); Linux no cambia.

## CSS, SVG y React (fuera de la regla 17)
No hay cargas externas (`url(`, `@import`, `http`). Los dos `product_logo*.svg` son estáticos: solo llevan el `xmlns`,
sin scripts ni enlaces.

## Prueba que añadiría a la 3 de MOTOR (LOCAL)
Abre `brave://settings`, pulsa Tab hasta ver el anillo violeta o naranja y, en la **misma pestaña**, navega a una web y
pulsa Tab sobre un enlace: debe salir el anillo del sistema. Es el caso de reutilizar el proceso.
