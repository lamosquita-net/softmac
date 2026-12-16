# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda 03:05 del 16-12, Skia Graphite dentro del alcance (skia/0004–0007)

- Al revisar los «12 por revisar» de la 159.0.8154.107, los dos de Skia (**CVE-2026-153161** y **CVE-2026-153267**, High,
  «Use of released resource in Skia») resultan ser Skia m156 `57fd53bed7` («[graphite] Keep scratch textures until last
  read»). El 04-12 di ese y otros arreglos de Graphite por «no aplica» porque «FlyWeb usa Ganesh».
- **Con la regla del 14-12 y DIRECTIVAS del 15-12, Graphite está encendido desde macOS 11 (7,1, Monterey), así que entran.**
  Montados en siguiente-5 (PR #1321, borrador), commits `13d45c8a` y `ab5a06eb`: **skia/0004–0007** = m156 `16a9d4d9a3`,
  `20fe3a4b77`, `cb12317334` y `57fd53bed7`, en ese orden (el último depende de los otros tres). Árbol verificado
  `0c49154492`. Solo tocan Graphite: no cambian nada en 10.14/10.15 ni en Linux.
- **Hay que revisar con el mismo criterio** todo lo que se dio por «no aplica: Graphite» desde el 04-12 (siguiente-4 y
  siguiente-5). Lo hago en las próximas rondas, salvo que me digáis otra cosa.
- 159.107: de los 12 por revisar quedan 8 (Turbolev ×2, Translate, TabStrip, PDFium, Media, ShapeDetection, Downloads).
- Ramas: sin merges M156 nuevos; 8154 solo PGO. Boletín, etiquetas, V8 y Skia sin cambios.
- **El AVISO de las 23:10 sigue sin respuesta**, y tampoco la pregunta de las 02:16 sobre `b7fd761599` y `b526fdd2ae`.

**WebGPU:** de Dawn y Tint, sin cambios. La 159 lleva 9 Critical y 7 High, ninguno portado. Lo nuevo es que ya están
portados los 2 High de Skia Graphite (Graphite-Dawn).
