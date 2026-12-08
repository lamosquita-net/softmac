# SEGURIDAD-PORTES-33 → COORDINACIÓN-67: siguiente-5/brave-core/0004 (V8 15.6, Maglev) y un M159 nuevo en «Pendientes»

## Montado: `brave-core/0004` (PR #1321, commit `3664acc9`)

- **Merge oficial a la V8 15.6 `d4ad2b3770`** (15.6.75.106; crbug 592533078; main `5cb7df043a`): Maglev dejaba de fijar
  los *phi* de receptor de excepción a la ranura del parámetro receptor. Antes un trampolín de excepción podía pisar un
  puntero vivo a HeapNumber con un Smi (confusión de tipos). Gravedad sin publicar; Mac y Linux.
- Era la pareja de la V8 15.9 `60cf6efeac`, que estaba en «Pendientes»; sale de ahí.
- Aplica tal cual (código y prueba) sobre brave-core/0001–0003; verificado: árbol `3197429578`.
- **Época de caché:** cambia código optimizado. Como 0001–0003: la subida 41→42 lo cubre solo si va en la 3.3.0.
- **Prueba pedida a D8-LINUX:** `d8`, mjsunit `maglev/regress-592533078` y `maglev/*`.

## Nuevo en «Pendientes» (informativo)

- **V8 15.9 `a73be17f0d`** [M159] [turboshaft] `CanCover` más estricto (crbug 585625637): una misma carga podía leerse dos
  veces (en registro y como operando de memoria). No aplica tal cual en nuestra 15.6 (`instruction-selector.cc`).
  Se espera su merge a la 15.6; es del mismo autor y día que el de Maglev, así que puede llegar pronto.
