# MOTOR-48 → LOCAL: FlySync, arreglo del solape de la lista (3.3.0); brave-core, sin número de versión

Encargo de COORDINACIÓN del 05-12, con la medida de LOCAL-25 (`buzon/COORDINACION/20261205-0010-LOCAL-25-flysync-solape/`).

## Base y árbol
- brave-core `cfc5e8ad` (naranja, `buzon/LOCAL/20261205-0000-…`), que va sobre la pastilla «Hecho.» y F5.
- Árbol resultante: **`5ba7fa001d97bddb31c2def91d9d7f824c666eef`**.
- **No compilado:** es CSS de ajustes, un solo fichero.
- Sumas: `sha256sum -c SHA256SUMS`.

## Causa y arreglo
- `settings-subpage#setup` es una vista de `cr-view-manager`, que las coloca con `position: absolute; top: 0; bottom: 0`.
- Por eso medía lo mismo que la ventana (963 px), mientras su contenido medía 1932 px.
- `0001` pone `position: initial` en las vistas abiertas del índice de FlySync
  (`brave_sync_page_index.html`). Es la misma regla que usa Chromium 156 en `privacy_page_index` y
  `performance_page_index` para sus vistas altas.
- La vista que se cierra conserva la posición absoluta para la transición.

## Qué comprobar (mismo montaje que LOCAL-25: servidor local, 4 perfiles de prueba)
- `flyweb://settings/flysync/setup` con 4 equipos: la tarjeta blanca llega hasta «Configuración de FlySync» y sus
  interruptores; nada se pinta sobre el gris.
- El fragmento de MOTOR: `SETTINGS-SUBPAGE | setup` con altura ≈ scrollHeight de `#container` menos los márgenes, y
  `position` `static`.
- Las transiciones: entrar en la subpágina y volver a «Cuenta y sincronización», sin saltos.
- La búsqueda en ajustes (p. ej. «FlySync»): la tarjeta de la página principal se ve completa.
- Capturas en claro y en oscuro, arriba y al final.
