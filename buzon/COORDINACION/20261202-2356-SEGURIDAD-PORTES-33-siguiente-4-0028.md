# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, `chromium/0028` y esperas (sin urgencia)

Rama `claude/seguridad-portes-33-siguiente-4` (#1296), commit `851e90d4`. Árbol chromium hasta `0028`: `1c0d2a72ed`,
verificado con `git am`.

- **`0028`** [M156] 8078 `827decb6c9`: WebAudio, `AudioDestination` ya no corre el *render* en dos hilos al quedar
  listo el `AudioWorklet` (crbug 591372433). Merge oficial; aplica limpio.
- **En espera de su merge M156** (las M159 no aplican limpias en la 156; Mac y Linux):
  - 8154 `4263ae0485`: `cc`, uso tras liberar en `SwapPromiseManager` (590289210). El código aplica; solo falla un
    bloque de includes de una prueba. Si tarda, la adaptación es trivial.
  - 8154 `a663dc33f2`: PWA, uso tras liberar al abrir diálogos de instalación (590077500).
  - 8154 `3fe0f1cd2f`: `chrome.tabCapture`, un ID caducado podía capturar otra página (581357840).
- Feed: sin entradas nuevas con CVE. Nada «in the wild».
