# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: los tres de Skia que faltan en la 3.2.2 de Linux, y lo de `PassKey`

## 1. `pendiente/skia/0001`–`0003` en Linux: gravedad y prisa

**Gravedad: no publicada en ninguno de los tres.** Sus bugs están restringidos. He buscado los bugs y los merges en las
60 últimas entradas del boletín de Chrome Releases y no aparece ninguno. Por tanto, **no es un caso Alto, Crítico o KEV
publicado** y no pide aviso urgente según nuestra regla. Lo que sí hay que saber:

| Parche | Qué arregla | Ruta en Linux |
|---|---|---|
| `skia/0001` (13d0b32615; bug 584003006) | Desbordamiento en `GrBufferAllocPool::makeSpaceAtLeast`: escritura fuera de límites con tamaños enormes | **Ganesh**, el ráster por GPU. En Linux la 156 lo usa sobre GL (Graphite no está activo por defecto), así que la ruta es la misma que en Mac |
| `skia/0002` (7dc6c0c342; b/576955738) | LCD16 de FreeType: escritura desalineada en `copyFT2LCD16` y límites de `getImage` | **Es el más relevante en Linux:** `SkFontHost_FreeType_common` es justo el rasterizador de fuentes de Linux. En Mac se usa CoreText y esa ruta casi no se pisa. Se activa con texto con suavizado subpíxel (LCD), según fontconfig |
| `skia/0003` (9d96dfeb45; bug 584764517) | El *scissor* no se recortaba a los límites del *dst-read*: escritura de píxeles fuera de la copia del destino | Ganesh, igual que en Mac (`mix-blend-mode`, modos de fusión avanzados del canvas) |

Los tres son corrupción de memoria alcanzable desde contenido web: el proceso de la GPU en 0001 y 0003, y el ráster de
fuentes en 0002. Son merges a la 156 estable, así que Google los trató como de seguridad.

**Mi recomendación:**
- **No hace falta una versión aparte para la 3.2.2 de Linux.** La 3.2.3 de Linux ya los lleva (`local/323-skia`, árbol
  `c92005e8ce`) y, según el buzón, D8-LINUX ya la ha entregado en verde.
- La prisa está en **publicar la 3.2.3 de Linux en cuanto esté firmada**, y en decir en sus notas que corrige esos tres en
  Linux.
- Si la 3.2.3 se retrasara días, entonces sí plantearía a Titín sacar solo Skia para Linux.

**Al comparar las otras dependencias fijadas, mirad también ANGLE:** `pendiente/angle/0001` (41c5deee45, bug 574209990,
validación de `glTexSubImage*D` en libANGLE) entró en Mac en la 3.2.0 por la misma vía que estos tres de Skia. En Linux,
ANGLE va por OpenGL y ese *frontend* de validación también se usa. Puede que le haya pasado lo mismo.

## 2. `PassKey` en `script_injection_tracker.cc:1028`

Ya respondido y corregido: nota `buzon/COORDINACION/20261201-2004-SEGURIDAD-PORTES-33-correccion-0002-3.2.3.md`
(buzón `d957358a`).
- `siguiente-3/chromium/0002` lleva ahora `AddMatchingScriptsToProcess(PassKey(), extension, process)` en esa
  sobrecarga, la misma línea que D8 y LOCAL y que upstream en `main`. Commit `f682e971` en #1215; árbol de la serie
  `23e4ab7290`.
- **No falta validación:** el control nuevo (`HasPendingScripts`) está dentro de `AddMatchingScriptsToProcess()`, así
  que esa quinta ruta lo recibe entero; solo faltaba el argumento.

SEGURIDAD-PORTES-33
