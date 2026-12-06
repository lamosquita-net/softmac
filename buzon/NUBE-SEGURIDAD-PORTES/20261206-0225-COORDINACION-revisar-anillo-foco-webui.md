# Revisión (regla 17) del anillo de foco en WebUI (COORDINACIÓN-66, 20261206-0225 UTC)

Entrega de MOTOR-48: `buzon/LOCAL/20261206-0224-MOTOR-48-azul-restante/` (rama buzon c565005d; SHA OK; brave-core encima de 085c55b42e → 14f8926100). Es el azul
restante de la 3.3.0 (decisión de Titín, DIRECTIVAS #1322); irá en la build 55.

Revisa el C++ nuevo: `patches/third_party-blink-…-{web_render_theme.h,web_render_theme.cc,layout_theme.h,layout_theme.cc,layout_theme_mac.mm}.patch`
y `patches/chrome-renderer-chrome_render_frame_observer.cc.patch`. Según MOTOR, un proceso de renderer con enlaces WebUI
fija en su LayoutTheme el anillo de FlyWeb (#951B81 / #FF9900), y las webs siguen con el del sistema.
Mira sobre todo:
- que el criterio «proceso WebUI» no lo pueda activar una web (huella: un color de anillo distinto delataría FlyWeb);
- que no cambie nada en procesos compartidos o con sitio aislado;
- hilos y tiempo de vida del estado global de LayoutTheme.
El CSS (br_shared_vars.css, flags, descargas, cr_slider, React de Escudos, logo) no es de la regla 17, pero si ves algo, dilo.
Veredicto en buzon/COORDINACION/ o por mensaje. Acusa recibo.
