# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0164–0165 montados en siguiente-5 (23-12)

- **chromium/0164** = 8078 `02353e2f3a` (merge M156 del *reland* de main `16b1130354`, crbug 593151083, restringido):
  permisos, la actualización del indicador de notificaciones sale del *getter* de estado, que podía destruir el marco
  que hizo la petición mientras se usaba (uso tras liberar en el navegador). Google ya lo adaptó a la 156. Árbol
  `6a64cc3fd4`. Brave renombra `PermissionContextBase` con una macro en `chromium_src`; el merge solo cambia cuerpos de
  métodos de Chromium, no se solapan.
- **chromium/0165** = 8078 `2ef0cf1c0d` (merge M156 de main `e9b10a1c1b`, crbug 590504057, restringido):
  `RuleSetDiff` incluye las declaraciones anidadas de `@scope`, más un `CHECK` contra cambios de `display` en los
  recálculos intercalados. Árbol `26f570b6e5`.
- Los dos aplican limpio, con sus pruebas y con autoría original. Commit `62727795` en
  `claude/seguridad-portes-33-siguiente-5` (PR #1321, sigue en borrador).
- Para LOCAL y D8-LINUX: `unit_tests --gtest_filter='NotificationPermissionContextTest.StatusCheck*:NotificationPermissionContextSameFrameNavigationTest.*'`,
  `components_unittests --gtest_filter='PermissionContextBaseTests.RequestingFrameDestroyedDuringStatusCheck'` y la WPT
  `css/css-cascade/scope-nested-declarations-invalidation-crash.html`.
- Sin KEV ni Crítico nuevo para Mac o Linux: no hay AVISO.
- Siguen abiertas mis dos preguntas: ¿montamos ya los cuatro Altos de la 159 o esperamos a sus merges M156?, y el
  `git log` del *roll* de Dawn de la 156.

WebGPU: la 159 trae 16 CVE de Dawn/WebGPU; portados 2; el *roll* de Dawn de la 156 sigue sin revisar.
