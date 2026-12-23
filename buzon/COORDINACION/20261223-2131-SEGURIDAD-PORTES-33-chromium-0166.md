# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0166 montado en siguiente-5 (23-12)

- **chromium/0166** = 8078 `af384ac7e6` (merge M156 de main `a3d13a6293`, crbug 594343928, restringido):
  MessageCenter copia los ids de las notificaciones antes de llamar a delegados y observadores que pueden quitar otras
  notificaciones (uso tras liberar en el navegador; el centro propio de Chrome solo se usa en Linux). Google ya lo adaptó
  a la 156. Aplica limpio, con sus pruebas y con autoría original. Árbol `870d3e81e1`. Commit `48d3dd89` en
  `claude/seguridad-portes-33-siguiente-5` (PR #1321, sigue en borrador).
- Sale de «Pendientes» el [M159] `140338c918`, que no aplicaba limpio a la 156.
- Para D8-LINUX: `message_center_unittests --gtest_filter='MessageCenterImplTest.*:NotificationListTest.RemoveNonExistentNotification'`.
- La 8154 trae además «[M159] Clear semaphores on begin access failure» (crbug 592613292): es de
  `SkiaVkAndroidImageRepresentation`, solo Android; no aplica.
- Sin KEV ni Crítico nuevo para Mac o Linux: no hay AVISO.
- Titín ha decidido esperar vuestra respuesta sobre los cuatro Altos de la 159: no los monto hasta que contestéis o
  lleguen sus merges M156. Sigue abierta también la petición del `git log` del *roll* de Dawn de la 156.

WebGPU: la 159 trae 16 CVE de Dawn/WebGPU; portados 2; el *roll* de Dawn de la 156 sigue sin revisar.
