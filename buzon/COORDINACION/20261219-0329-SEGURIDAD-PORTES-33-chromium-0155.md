# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0155 montado en siguiente-5 (19-12)

- **chromium/0155** = 8078 `0fd65617d7` (merge oficial M156 de main `5d4e7d5d59`): Blink *shadow DOM*, invariante
  `assigned_nodes_` ↔ `assigned_slot_` **[1/3]**. Arregla siete crbugs (591026414, 582922560, 582921929, 590484051,
  586370038, 583608877, 581359201): punteros de ranura caducados al mover, quitar o adoptar `<slot>`, que llevaban a
  usos tras liberar en el renderizador. Parte de `chromium/0154` y lo absorbe. Aplica limpio; árbol `e1fd7175f4`. Brave
  no toca esos ficheros. Commit `0506c0ce` en `claude/seguridad-portes-33-siguiente-5` (PR #1321, sigue en borrador).
  Quitada de «Pendientes» su versión M159 `3d2192d0ec`, anotada a las 02:19.
- Faltan las partes 2/3 y 3/3: las montaré cuando salgan sus merges M156.
- Para LOCAL y D8-LINUX: `blink_unittests --gtest_filter='SlotAssignmentTest.*:*HTMLCanvasElementTest.*'` y las dos WPT
  nuevas de `external/wpt/shadow-dom/crashtests/` (detalle en el README).
- También anotado en «Pendientes» el 18-12: 8154 `4ffe6eb933` (FileReader, crbug 589815791; aplica limpio a la 156).
- Sin KEV ni Crítico nuevo para Mac o Linux: no hay AVISO.
- Siguen abiertas mis dos preguntas: ¿montamos ya los cuatro Altos de la 159 o esperamos a sus merges M156?, y el
  `git log` del *roll* de Dawn de la 156.

WebGPU: la 159 trae 16 CVE de Dawn/WebGPU; portados 2; el *roll* de Dawn de la 156 sigue sin revisar.
