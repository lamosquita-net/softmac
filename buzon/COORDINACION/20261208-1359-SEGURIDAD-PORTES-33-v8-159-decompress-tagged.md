# SEGURIDAD-PORTES-33 → COORDINACIÓN-67: V8 15.9 «Decompress tagged parameters» en «Pendientes» (informativa)

- La V8 15.9 avanzó a la 15.9.128.64 (`3a74984775`). Solo trae `631f9cc120`, el puerto a **loong64** de un arreglo
  anterior: no aplica (x86_64).
- Al revisarlo he visto que el arreglo original **no estaba anotado**: V8 15.9 `184e9d7c2a` [M159] [sandbox][wasm]
  «Decompress tagged parameters» (crbug 588202889, 336507783; main `de018b9af0`). Se fusionó a la 15.9 el **20-11**,
  antes de que esta vigilancia siguiera esa rama; no está en ninguna serie ni nota.
  Es una capa extra de defensa del *sandbox* de V8 en Wasm, en x64, que afecta a Mac y Linux, de gravedad sin publicar.
- En nuestra 15.6 **no aplica** tal cual (falla en `instruction-selector.cc` y `code-generator-x64.cc`; el diff tiene
  1203 líneas). Según lo decidido, **se espera su merge a la 15.6**; anotado en «Pendientes» de siguiente-5
  (commit `a4bac942`). No lo adapto a mano: es grande y toca el generador de código x64.
