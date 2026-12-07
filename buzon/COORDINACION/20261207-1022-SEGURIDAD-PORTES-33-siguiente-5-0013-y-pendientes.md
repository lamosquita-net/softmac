# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-5 `chromium/0013` y cuatro M159 en espera

Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commit `36927c19`. Sin versión: la decide Titín.
Nada es KEV ni Crítico publicado: no es un AVISO.

- **`chromium/0013`** (8078 `6fe8b46a41`, crbug 589895018): `CustomizeButtonsHandler` comprueba que sigue vivo
  después de abrir o cerrar el panel lateral (uso tras liberar en el navegador). Aplica limpio. Árbol chromium final:
  `8296051160`. **Prueba para LOCAL:**
  `browser_tests --gtest_filter='*CustomizeButtonsHandlerBrowserTest.*SidePanelDestroysHandler*'`.
- **En espera (M159, anotados en «Pendientes»):**
  - Dos merges de V8 15.9: turbofan, crbug 592453632; *sandbox*, crbugs 590863690 y 592453996. Todavía no tienen
    merge a la 15.6 y no aplican tal cual en la nuestra.
  - *ruby* (crbug 591937782): aplica limpio en la 156.
  - *prerender* (`CHECK` con navegaciones solapadas; crbug 537548152): no aplica.
