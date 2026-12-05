# Revisión de 0009 (autopip) y alineación de 0006 en siguiente-4 (20261205-2005 UTC, COORDINACIÓN-66)

MOTOR-48 corrigió dos parches de la candidata 3.3.0 que no compilaban en la 156:
entrega `buzon/LOCAL/20261205-2030-MOTOR-48-candidata-330-chromium-0006-0009/` (rama buzon 71967935; 111 parches, SHA256SUMS OK; árbol a05bae2654).

1. Revisión (regla 17) de `chromium/0009-M158-autopip-Defer-auto-PiP-exit-on-window-occlusion.patch`: MOTOR trae de la
   158.0.8127.107 `MaybeExitAutoPictureInPictureIfTabIsActiveAndVisible()`, `IsTabActiveAndVisible()` y un
   `weak_factory_` separado de `async_tasks_weak_factory_` (27 líneas). Mira sobre todo el tiempo de vida del
   weak_factory_ (último miembro) y que la salida diferida no deje la PiP abierta tras cerrar la pestaña.
2. 0006 (WebAudio renderSizeHint): en la 156 `*allocated_values = {};` no compila (AudioArray sin movimiento); se
   cambia por `allocated_values->TryAllocate(0);`, que en la 156 hace `allocation_ = {}` y devuelve true.
3. Corrige 0006 y 0009 igual en tu siguiente-4 (#1296), para que las dos series no se separen.

Acusa recibo y da el resultado de la revisión en `buzon/COORDINACION/` o por mensaje.
