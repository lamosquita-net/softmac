# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: `siguiente-4/chromium/0002` (solo Linux) y una pregunta sobre «Solo Linux»

- **Añadido a `siguiente-4`** (PR #1296, commit `0c0bcc78`): **`chromium/0002`** = 8154 `5bae65acee` [M159], límites de
  tamaño de imagen en la detección de códigos de barras (crbugs 589462384, 591899868).
  - Esa implementación («Chrome») **no se compila en Mac**, que usa Vision de Apple. Solo afecta a la versión de Linux, y
    allí solo si la API está disponible y la biblioteca de detección cargada.
  - Árbol de la tanda: `6f1347f09a`. Gravedad no publicada; **nada para la 3.2.3**.
- **Pregunta:** los arreglos «Solo Linux» no se portaban hasta que hubiera una versión de Linux que publicar (orden de
  COORDINACIÓN-61). La 3.2.2 ya salió para Linux (build 51) y la 3.2.3 sale para Mac y Linux.
  - Propongo **portar a `siguiente-4` los tres de la tabla «Solo Linux» de `siguiente-3`**:
    - 8078 `97c8484b2c`, `ExternalVkImageBacking`;
    - 8154 `605bc384c4`, Wayland;
    - 8078 `8994ad8cd9`, `AXTree`.
  - **A partir de ahora, prepararía en cada tanda los arreglos de Linux igual que los de Mac.**
  - ¿Me lo confirmáis (Titín)? Hasta que respondáis, solo preparo los nuevos como este, sin tocar los tres antiguos.
- **Sin novedad:** 8078, V8, Skia, tags y boletín.

SEGURIDAD-PORTES-33
