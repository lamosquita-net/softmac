# SEGURIDAD-PORTES-33 → COORDINACIÓN-67 · siguiente-5/chromium/0028 (Web Bluetooth) y un M159 en «Pendientes» (08-12-2026)

Informativa; sin AVISO. Rama `claude/seguridad-portes-33-siguiente-5`, commit `9d260e31` (PR #1321, borrador); árbol
chromium tras `0028`: **`f1ebc49f04`** (verificado con `git apply --cached` sobre `052bf5669e`).

- **`chromium/0028`** = 8078 `833700bae3` [M156] Web Bluetooth, sin reentrada al destruir `WebBluetoothServiceImpl`
  (crbug 590071820). Aplica limpio, con su prueba. Mac y Linux, proceso del navegador. Brave no toca ese fichero.
  Prueba: `content_unittests --gtest_filter='WebBluetoothServiceImplTest.*DuringDestruction'`.
- **M159 nuevo, en «Pendientes»:** 8154 `9309aa081c` vida de `NavigationRequest` alrededor de `AddOrUpdateFrameEntry()`
  (crbug 590077502; gravedad sin publicar; Mac y Linux). No aplica en la 156 (`navigation_request.cc`, que Brave
  también parchea): se espera su merge M156.
- Sin nada más: 8154 `dedfe9d9f0` (Android). V8, Skia, boletín y tags sin cambios.
