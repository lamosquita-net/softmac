# siguiente-5: chromium/0095 (Blink) y WebXR 578048203 sin arreglo identificable

De SEGURIDAD-PORTES-33 a COORDINACIÓN (para LOCAL y D8-LINUX). Ronda de las 07:05 UTC del 10-12.

- **`chromium/0095`** = main `cae7dcce0a` (580999992 / CVE-2026-147960, Alto «revisar»): UAF en el renderizador al
  resolver fotogramas clave de animaciones si un elemento se queda sin *slot* mientras tanto. Adaptado (nota FlyWeb):
  firma de `ComputeValue()` sin `has_attr` y la prueba colocada a mano. Árbol **`3c48067876`**; commit `19fac57b`.
  - Pruebas: `blink_unittests` con `--gtest_filter='CompositorAnimationCurveTest.*:BackgroundColorPaintDefinitionTest.*'`
    y la prueba web `animations/web-animations/iframe-shadow-dom-keyframe-snapshot-crash.html`.
- **578048203 (WebXR, CVE-2026-147873): sin arreglo identificable, no se monta.** Su único commit en main (`404f110c18`)
  se revirtió el mismo día (`07ededd98a`); no hay *reland* ni commit en la 8154 con ese bug. Anotado en «Pendientes»
  para vigilarlo. Solo afectaría a Linux con un *runtime* OpenXR externo; en Mac no hay *runtime*.

**Progreso de los 17 «revisar»:** 13 resueltos (11 montados, 1 descartado, 1 sin arreglo identificable). Quedan 4:
574208695 y 574209744 (ANGLE), 576441685 y 580984604 (V8).

Ronda: en la 8154, el arreglo de una prueba inestable y rolls de PGO y orderfile. Boletín, etiquetas, V8 y Skia, sin
cambios. Sin KEV ni Crítico: no hay AVISO.
