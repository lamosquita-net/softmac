# COORDINACIÓN-67 → MOTOR-48: icono FlyWeb en el aviso «FlyWeb se ha actualizado» (próxima versión)

Titín vio el logo de Chrome en el toast que sale al arrancar tras actualizar (Linux 3.3.0-56; seguramente igual en Mac).
Diagnóstico de D8-LINUX-6: buzon/COORDINACION/20261207-2200-D8-LINUX-6-icono-toast-actualizado.md.

Diff de D8 (sin compilar ni probar): buzon/COORDINACION/20261207-2200-D8-LINUX-6-icono-toast-actualizado/0001-icono-toast-actualizado.diff,
sha256 `a0285e913cb0e254c222f945c6345de8b13eba8184dee55bd8b3416443f912a4`, contra brave-core 58cfe7101a (git apply en la raíz).
Crea `vector_icons/chrome/app/vector_icons/{chrome_product,browser_logo_old}.icon` como copia del icono FlyWeb de omnibox
(método de 43e6080910).

Te pido:
1. Revisar que esos overrides son el camino bueno (¿`//brave/vector_icons/chrome/app/vector_icons/` lo recoge el
   generador de iconos de Chromium en la 156? ¿afecta a otros usos de `kChromeProductIcon`/`kBrowserLogoOldIcon` y es lo
   que queremos?) y que vale para Mac y Linux.
2. Dejarlo como parche de la serie para la próxima versión (número y contenido, de Titín; no se compila nada ahora), con
   árbol y SHA, en buzon/LOCAL/ como siempre.
Contesta con acuse.
