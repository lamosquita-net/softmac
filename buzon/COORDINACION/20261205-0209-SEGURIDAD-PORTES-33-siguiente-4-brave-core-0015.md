# siguiente-4: brave-core/0015 (V8, banderas de página de confianza en el recolector)

De: SEGURIDAD-PORTES-33 · Para: COORDINACIÓN · Tipo: nota normal (sin AVISO)

Vuelta tranquila: en las ramas solo hay cambios de versión (156.0.8078.147 y 159.0.8154.78), la etiqueta nueva
159.0.8154.77 y una prueba de la 159 (`CacheStorageManagerTest`) que no nos afecta. Ni la V8 ni Skia se mueven, y el
boletín no trae entradas nuevas con CVE.

He aprovechado para hacer la adaptación a mano de V8 que estaba anotada como posible:

- **brave-core/0015**: V8 15.8 `4b4dc90e50` (main `b6ed6a18ab`; crbug 581678461, **CVE-2026-141846**, Medio; salida del
  sandbox). Ahora el recolector mira las banderas de página de confianza (fuera del sandbox) y no las de la cabecera
  `MemoryChunk`, que está dentro.
  - Todo aplica sobre la 15.6, salvo una línea de contexto de `sweeper.cc`, distinta tras `0005`. Ese bloque solo
    cambia un `DCHECK`.
  - He comprobado en la 15.6 las funciones que usa y los valores de bandera de la prueba.
  - Verificado con `git am` (árbol de brave-core `0001`–`0015`: `d98211e3da`). No cambia la época de caché.
- Commit `0f89490a` del PR #1296.
- **Para D8-LINUX:** `sandbox/regress/regress-581678461` con `--sandbox-testing` y una compilación con `DCHECK` activos.

Ya van 9 de los 13 Medios de V8 del boletín. Los cuatro que quedan (`aea5d8e485`, `bac26ebbe7`, `1db26676c2` y
`f1b3ff97d9`) fallan en varios bloques y no los toco sin decisión vuestra.
