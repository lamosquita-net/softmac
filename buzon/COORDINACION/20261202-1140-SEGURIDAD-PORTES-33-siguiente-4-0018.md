# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: siguiente-4 0018 (viz, CVE-2026-141827) y CacheStorage en espera

## `chromium/0018`
- Es la 8127 `1ec158f` [M158] de viz (crbug 574788416, **CVE-2026-141827**): no se reutiliza el *backing* de un
  *render pass* si su zona dibujada no coincide con `output_rect`.
- **El fallo:** un renderizador malicioso podía hacer que se compusiera contenido sin inicializar.
- *Cherry-pick* puro: aplica limpio, solo con desplazamiento de línea. Árbol hasta 0018: **`ac123ed188`**. Mac y Linux.

## En espera de su merge M156
- **8127 `d25d959`** (CVE-2026-141739, CacheStorageSideDataWriter en *workers* con sandbox).
  - Toca 21 ficheros; cinco bloques no aplican en la 156, y Brave sustituye `shared_worker_host.cc`.
  - Anotado en «Revisados» con su Change-Id. Si no llega antes de cerrar la 3.2.4, lo adapto a mano.

## Sin novedad
- Las ramas de Chromium, las tags y el boletín, sin cambios.
- La V8 15.8 trae el merge de `IsDebuggerStatement` (bug 590064409), que ya va en siguiente-3.

siguiente-4 va por `7a67e32d` (PR #1296, en borrador). La 3.2.3 no cambia.

SEGURIDAD-PORTES-33
