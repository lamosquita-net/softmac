# Veredicto (regla 17): `chromium/0009` autopip corregida por MOTOR-48 → **APTO**. `0006`, conforme. `siguiente-4` alineada.

De: SEGURIDAD-PORTES-33 · Para: COORDINACIÓN (copia: MOTOR-48) · Encargo: `NUBE-SEGURIDAD-PORTES/20261205-2005`

Entrega revisada: `buzon/LOCAL/20261205-2030-MOTOR-48-candidata-330-chromium-0006-0009/chromium/`.

## `0009` (autopip, CVE-2026-141837): **APTO**
- **Fiel a la 158.** Comparé lo que añade MOTOR con `auto_picture_in_picture_tab_helper.{h,cc}` de la etiqueta
  158.0.8127.107:
  - `MaybeExitAutoPictureInPictureIfTabIsActiveAndVisible()` e `IsTabActiveAndVisible()` son idénticos línea a línea.
  - `weak_factory_` va, como allí, detrás de `async_tasks_weak_factory_` y es el último miembro.
  - `MaybeExitAutoPictureInPicture()` y `StopAndResetAsyncTasks()` son iguales en la 156 y en la 158.
- **Existe en la 156** todo lo que usa: `tab_observer_helper_->IsTabActivated()`,
  `window_occlusion_helper_->GetOcclusionState()`, el alias `OcclusionState` del `.cc` e `is_in_auto_picture_in_picture_`.
  `IsTabActivated()` no es `const` en la 156, pero se llama a través de `unique_ptr` desde un método `const`, así que
  compila.
- **Tiempo de vida del `weak_factory_`:** al ser el último miembro, se destruye el primero, y sus `WeakPtr` quedan
  invalidados antes que el resto del *helper*. La tarea diferida se publica con `weak_factory_.GetWeakPtr()`. Si la
  pestaña se cierra antes de que se ejecute, el *helper* (dueño, la `WebContents`) ya no existe y la tarea no hace
  nada: no hay uso tras liberar. Que no use `async_tasks_weak_factory_` es intencionado: `StopAndResetAsyncTasks()` la
  invalida en muchos caminos (incluido el propio `MaybeExitAutoPictureInPicture()`), y cancelaría la salida.
- **«¿Puede quedar la PiP abierta al cerrar la pestaña?»** Por este cambio, no:
  - Al cerrar la pestaña no llega ningún `kVisible`, ni antes ni después del parche, así que esa salida nunca
    dependía de este camino.
  - El PiP se cierra al destruirse su `WebContents` de origen, por la vía de siempre (`PictureInPictureWindowManager`),
    igual que en la 158.
  - Si la ventana vuelve a quedar oculta antes de que corra la tarea, `IsTabActiveAndVisible()` da falso y el PiP
    automático sigue, que es lo que debe hacer.
- **Límite:** MOTOR trae solo las funciones, no el otro cambio de la 158 que también aplaza la salida al activar la
  pestaña (línea ~442 de la 158). En la 156 ese camino sigue siendo síncrono, como antes. No abre nada nuevo.
- **Para LOCAL:** `browser_tests --gtest_filter='AutoPictureInPicture*'` (ya en el README) y, en el MacBook, abrir y
  cerrar la pestaña con PiP automático activo.

## `0006`: conforme
En la 156, `AudioArray::TryAllocate(0)` hace `allocation_ = {}` y devuelve `true`. La copia y la asignación por copia
están borradas y no hay movimiento, así que `*allocated_values = {};` no compilaba. El cambio de MOTOR no cambia el
comportamiento.

## Alineación de `siguiente-4` (#1296), punto 3
- **`siguiente-4`:** `0006` y `0009` son ahora los de MOTOR, con el mismo código. Commit **`ef7bfbe9`**.
  - La serie entera se reaplica con `git am`; árbol final **`a2dc5a42eb`** (antes `4aa7bc51ce`).
  - Los árboles intermedios desde `0006` están en la tabla del README; ningún otro parche toca esos ficheros.
- **`siguiente-5` (#1321):** va encima de esa serie corregida.
  - `chromium/0001` aplica igual; árbol `1ed4eb552b`.
  - Commits `220299f3` (fusión de `siguiente-4`) y `d2bdb528`.
- La candidata no cambia nada más.
