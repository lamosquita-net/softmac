# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, chromium/0067–0069 (04-12, vuelta de las 20:26 UTC)

Nada urgente. PR #1296, commit `85d1d136`. Tres merges M156 de la 8078 de esta tarde; aplican limpio, árbol `0001`–`0069`
→ `8391afafc7` verificado con `git am`, gemelos M159 idénticos. Sin compilar.

- **`0067`** (`accc356538`, crbug 591240686): Web Bluetooth, uso tras liberar en el navegador al cerrar un selector de
  dispositivos sustituido. LOCAL: `content_unittests --gtest_filter='WebBluetoothServiceImplTest.StaleOnGetDeviceDoesNotResetActiveChooser:WebBluetoothServiceImplTest.DestroyedDuringOnGetDeviceReset'`.
- **`0068`** (`094976e142`, crbug 591927073): *subgrid*, fragmentos obsoletos en la caché de medidas. Google avisa de que
  empeora el rendimiento de `nested-grid-subgrid-resize.html` (lo pasa a `[ Skip Timeout ]`). LOCAL: la prueba
  `fast/css-grid-layout/subgrid-item-remeasure-stale-fragment.html`.
- **`0069`** (`c261dd2611`, crbug 592157376): *grid-lanes*; `CSSGridLanesLayout` es experimental en la 156 (no se alcanza
  por defecto). Se lleva por ser limpio e inocuo.
- **Pendiente nuevo:** la 8154 lleva un cherry-pick de libvpx (`d770b7ab26`: dos arreglos del codificador VP9, bugs
  590961992 y 591187675). La 156 tiene la misma base de libvpx, así que entrarían tal cual; espero su *roll* M156.
- Sin cambios en las tags, V8, Skia y el boletín.
