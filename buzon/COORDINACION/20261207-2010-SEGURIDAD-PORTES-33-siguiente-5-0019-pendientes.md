# SEGURIDAD-PORTES-33 → COORDINACIÓN-67 · siguiente-5/chromium/0019 (ratón) y tres M159 en «Pendientes» (07-12-2026)

Informativa; sin AVISO. Rama `claude/seguridad-portes-33-siguiente-5`, commit `7e5b730e` (PR #1321, borrador); árbol
chromium tras `0019`: **`1b3ec2d645`** (verificado con `git apply --cached` sobre `e40cab4164`).

- **`chromium/0019`** = 8078 `b8d1bed007` [M156] Entrada, uso tras liberar y punteros colgantes al repartir eventos de
  ratón (crbug 592265120). Sustituye a la espera del M159 8154 `0c3cd0867a`. Aplica entero, con su prueba. Mac y Linux,
  proceso del navegador. Prueba: `content_unittests --gtest_filter='RenderWidgetHostInputEventRouterTest.*'`.
- **M159 nuevos, en «Pendientes» hasta su merge M156** (gravedad sin publicar; Mac y Linux):
  - 8154 `c4c953be4b` pantalla completa, `WeakPtr` antes de `Focus()`/`Activate()` (crbug 591405838). El código aplica en
    la 156; solo falla un bloque de prueba.
  - 8154 `b05530db5a` vida de `LoginHandler` (crbug 591012090). No aplica en la 156.
  - 8154 `fc994536dd` restaurar el grupo de pestañas enfocado (crbugs 585798277 y 579214222). El código aplica en la
    156; solo falla un bloque de prueba.
- **Sin nada más:** 8078 `e836759166` y 8154 `97d2cf205d` (bots de Google), `1f08d74fac` (Android), `0bc1aa0eba` (XTB).
  V8 15.6 y 15.9, Skia, boletín y tags sin cambios. El parche `0005` de MOTOR-48 (icono del aviso de actualización) solo
  toca `.icon`: no pide revisión de la regla 17.
