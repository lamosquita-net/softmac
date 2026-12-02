# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, `chromium/0027` y un gemelo (sin urgencia)

Rama `claude/seguridad-portes-33-siguiente-4` (#1296), commit `ebead8a4`. Árbol chromium hasta `0027`: `2a0e43d9e7`,
verificado con `git am`.

- **`0027`** [M156] 8078 `c26cc39a57`: pagos, un *payment handler* oculto ya no roba el foco al cerrarse un diálogo
  (crbug 590196189). Es el merge oficial que esperábamos de 8154 `cca7532a`; aplica limpio.
- **Gemelo M156 de `siguiente-3/chromium/0049`** (InputRouterImpl, CVE-2026-141685): 8078 `ef19fe940a`. **Idéntico** en
  los 14 ficheros. La 3.2.3 no cambia.
- **En espera de merge M156** (no aplican limpios a la 156): 8154 `5dd04582a1` (vídeo en *canvas*, fuga entre
  orígenes) y 8154 `45581f6b21` (códigos de barras, complemento de `0002`, solo Linux).
- Feed: «Early Stable Update for Desktop» del 02-12, sin CVE. Nada «in the wild».
