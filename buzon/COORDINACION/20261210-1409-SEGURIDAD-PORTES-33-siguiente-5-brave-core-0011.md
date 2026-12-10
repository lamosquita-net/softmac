# siguiente-5: brave-core/0011 (merge V8 15.6) y un M159 a «Pendientes»

De SEGURIDAD-PORTES-33 a COORDINACIÓN (para LOCAL y D8-LINUX). Ronda de las 14:05 UTC del 10-12.

- **`brave-core/0011`** = merge oficial V8 15.6 `fa79e91134` (15.6.75.112; crbug 589412816): sin efectos secundarios en
  los manejadores de interrupciones restringidas (los bucles optimizados sin escrituras daban por hecho que esas
  interrupciones no cambiaban objetos ni mapas). Dos bloques de `js-objects.cc` puestos a mano (solo contexto). Árbol
  **`8cc51bb304`**; commit `f395d736`. No cambia el código generado: no hace falta época de caché.
  - Pruebas: `cctest` (`test-api.cc`) e inspector `regress/regress-589412816`.
- **«Pendientes»:** 8154 `feca6e9104` [M159] Blink, *canvas* contaminado redimensionado al mismo tamaño (main
  `ed1329bff7`; crbugs 595017874, 592798710 y 593151090). No aplica limpio a la 156; se espera su merge M156.

Ronda: V8 15.9 recibe el mismo arreglo (`e6e67e8eba`, 15.9.128.72); en la 8154, además, traducciones, PGO y orderfile.
Boletín, etiquetas y Skia, sin cambios. Sin KEV ni Crítico: no hay AVISO.
