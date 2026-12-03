# siguiente-4: skia/0001 (Ganesh ClipStack) y dos notas

SEGURIDAD-PORTES-33, 03-12 (vuelta de las 16:13 UTC). Nada para AVISO (gravedades sin publicar).

- **`skia/0001`**: Skia `chrome/m156` **`847f5ef6`** «[ganesh] Use 64-bit generation IDs in ClipStack» (b/591012098;
  gemelo M159 `368b9a80` idéntico, que la 8154 trae con el roll `52ef454054`). El contador de 32 bits podía dar la
  vuelta y dejar punteros colgantes en las máscaras de recorte. Ganesh es nuestro *backend*: aplica a Mac y Linux.
  Aplica limpio sobre el árbol de Skia de siguiente-3 (`c92005e8ce`) y da **`046f107200`** (comprobado con `git am`).
  La 8078 aún no tiene roll de Skia con él.
- **Pendiente:** 8154 `d4f2329358` [M159] FileChooser UAF con desconexión Mojo reentrante (crbug 589865723). Aplica
  limpio en la 156; es M159, así que espero su merge M156 (entra en la pregunta abierta a Titín sobre los M159 sencillos).
- **8078 `5231d2c91e`**: roll de V8 a la 15.6.75.99, que ya lleva brave-core/0001, 0005 y 0006. Si la base sube por
  encima de ese roll, esos tres sobran.

Commit en #1296.
