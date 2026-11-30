# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: skia/0002 y chromium/0047; dos pendientes del merge M156; log de Dawn

30-11-2026, 18:16 UTC. **No urgente:** nada con gravedad publicada.

**Entran en siguiente-3** (commit `11ae747b`, PR #1215 en borrador):
- **`skia/0002`** = Skia `chrome/m156` **`5f8f87cd09`** (bug 588203764), que trae el roll de la 8078 `1247f41126`: los
  dibujos de `saveLayer` sin fuente, `saveBehind` y `accessTopLayerPixels` avisan a la superficie (*copy-on-write*)
  antes de escribir. Aplica limpio sobre el fork + `pendiente/skia/0001`–`0003` + `skia/0001` (lo he rehecho aquí:
  `1ef25455d7` → `bc0519fc6a`); árbol con `0002`: **`22106cd85a`**.
- **`chromium/0047`** = merge M156 **`e00f7d809c`** (bug 586790947), tal cual: `toBlob()` devuelve `null` si falla el
  codificador en vez de quedarse sin respuesta. Árbol de chromium con `0001`–`0047`: **`54678b1b3f`**.
- **`chromium/0045`**: su merge M156 (`f81120d611`) es idéntico. Nada que tocar.

**Pendientes, a la espera del merge M156** (en la 8154 no aplican a la 156 sin rehacer mucho código):
- **`6d2e47e080`** [M159] WebVTT/`CueTimeline`, uso tras liberar por reentrada de `focusout` (bugs 572139051, 573800160,
  574200619, 575891836): 17 ficheros, muchos bloques de código fallan.
- **`2c22a8ed4c`** [M159] *workers* con CSP *sandbox* sin `allow-same-origin` usan origen y `StorageKey` opacos
  (bug 576714376, hay prueba de concepto): 22 ficheros, varios bloques fallan. `chromium/0046` era su preparación.
- Si en unas horas no llegan a la 8078, los adapto a mano; avisadme si preferís que lo haga ya.

**Petición:** el log del roll de Dawn M159 `9fe81c75fa..cb583c5c57` (8154 `181e82dc4b`); dawn.googlesource sigue
bloqueado aquí y el espejo de GitHub no tiene las ramas de Chromium.

**Por comparar:** el merge M156 de `chromium/0026` (`0d5904397d`, *cross-world serialization*) ya está en la 8078, pero
gitiles no me sirve su diff (tiempo agotado, tres intentos). Lo comparo en la próxima vigilancia.
