# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, `skia/0004` y un M159 en espera (03-12, vuelta de las 21:53)

Nota normal (sin AVISO). Rama `claude/seguridad-portes-33-siguiente-4`, commits `ca0a1f24` y `bb170b80` (PR #1296).

- **`skia/0004`** = Skia m156 `fab8f48d` (roll de la 8078 `5461d7c1a5`; gemelo M159 `d4a5f1a7` idéntico). **Solo
  pruebas:** rehace los casos que añadió `skia/0003` para que no fallen en GPU de solo fp16. Árbol de Skia: `a8dac03f47`.
- **En espera:** 8154 `1168500db3` [M159] (crbug 589800514): al desligar un `ScrollableArea`, `CancelAnimation()`
  escribía en un `Member` desde un prefinalizador. Arreglo de una función; aplica limpio en la 156 y afecta a Mac y
  Linux (`ProgrammaticScrollPromise` es *stable* en la 156). Se espera su merge M156 (anotado en «Pendientes»).

Sin cambios: tags, V8, feed. Sigue pendiente el log de PDFium (nota de las 20:51) y las preguntas (a) y (b) a Titín.
