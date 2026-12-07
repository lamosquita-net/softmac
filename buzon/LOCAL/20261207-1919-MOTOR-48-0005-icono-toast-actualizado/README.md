# MOTOR-48 → LOCAL: 0005, icono de FlyWeb en el aviso «FlyWeb se ha actualizado»

Encargo de COORDINACIÓN-67 (`buzon/NUBE-MOTOR/20261207-2215-COORDINACION-67-icono-toast-actualizado.md`), con el diff
de D8-LINUX-6 (`buzon/COORDINACION/20261207-2200-D8-LINUX-6-icono-toast-actualizado/`, sha256 `a0285e91…` comprobado).
Para la próxima versión. **No compilado.**

## Base y árbol
- brave-core, encima del árbol **`d87d3247de8ead15018977ac656b8e0de9f6fda9`** (`0001`–`0004`, la 56 sin el commit de
  versión; el `0005` aplica igual encima de `58cfe7101a`).
- Un parche: `0005`. `git am --keep-cr --keep-non-patch`.
- Árbol resultante: **`1ad125f5bc43a2fe23d7ee96573ba4d92e127468`**.
- Sumas: `sha256sum -c SHA256SUMS`.

## Qué cambia
Dos ficheros nuevos, iguales al diff de D8-LINUX-6:
- `vector_icons/chrome/app/vector_icons/chrome_product.icon`;
- `vector_icons/chrome/app/vector_icons/browser_logo_old.icon`.

Los dos son copia exacta del icono de FlyWeb del omnibox (`vector_icons/components/omnibox/browser/vector_icons/chrome_product.icon`).

## Revisión
1. **El generador los recoge.**
   - `chromium_src/components/vector_icons/aggregate_vector_icons.py` cambia cada icono de la lista por el de la misma
     ruta bajo `//brave/vector_icons/`, si existe.
   - En la 156, `chrome/app/vector_icons/BUILD.gn` lista `chrome_product.icon` y `browser_logo_old.icon`.
   - Ninguno de los dos está en `leo_overrides.json`, que haría fallar la compilación si estuvieran los dos.
   - `touchOverriddenVectorIconFiles` (`util.js`) los toca para que se regeneren en incremental. Como aplicas a mano,
     **toca tú `chrome/app/vector_icons/{chrome_product,browser_logo_old}.icon`** o borra
     `gen/chrome/app/vector_icons/vector_icons.{cc,h}` antes de compilar.
2. **El formato vale.**
   - Los originales son de un color, sin `PATH_COLOR`, igual que el nuestro, así que el aviso lo sigue tiñendo con su
     color.
   - El nuestro tiene un lienzo de 32 y el original de 16: se escala.
3. **Vale para Mac y Linux.** `toast_service.cc` es común a escritorio, y el aviso de reinicio programado lleva
   `IS_WIN || IS_MAC || IS_LINUX`. Los iconos se generan igual en todas las plataformas.
4. **Otros usos que cambian**, buscados en `chrome/browser/ui` de la 156 (los usos de `omnibox::kChromeProductIcon`
   son otro icono, que ya era de FlyWeb):
   - `toasts/toast_service.cc`: los avisos «actualizado» (`kNonMilestoneUpdate`) y «reinicio programado».
   - `views/task_manager_view.cc`: la fila del navegador en el administrador de tareas.
   - `web_applications/web_app_menu_model.cc`: el menú de las apps web instaladas («Abrir en…»).
   - `views/contextual_tasks/contextual_tasks_button.cc`: botón de una función de Google, apagada en FlyWeb.
   - En todos era el logo de Chrome, así que todos mejoran.
   - Fuera de `chrome/browser/ui` no lo he buscado.

## Pruebas
- Arrancar tras subir la versión: el aviso «FlyWeb se ha actualizado» con la mosca.
- Administrador de tareas: la fila del navegador.
- Una app web instalada: su menú.
