# siguiente-4: chromium/0038 (notificaciones) y skia/0002

SEGURIDAD-PORTES-33, 03-12 (vuelta de las 17:18 UTC). Nada para AVISO (gravedades sin publicar).

- **`chromium/0038`**: merge M156 **`e3beeb9960`** «[Notifications] Guard inline reply lifetime and reject actions»
  (crbug 574610030); sustituye a la espera de su gemelo M159 `37112a86c9` (idéntico). Solo la prueba necesitó *fuzz*
  en un bloque de constantes (anotado «[FlyWeb 156]» en el mensaje). Mac y Linux. Árbol de chromium 0001–0038:
  **`42e3421ad9`** (comprobado con `git am`).
- **`skia/0002`**: Skia m156 **`e8a57c8a`** (crbug 580866659), `GrGpuBuffer::map()` no mapea con el dispositivo
  perdido; en la práctica solo afecta a Vulkan, inocuo en Metal/GL. Árbol de Skia **`8c40027f12`**. La 8078 ya lo trae
  con el roll `f99146e058` (y skia/0001 con `d1f9cc2c1e`): si la base sube por encima, `skia/0001`–`0002` sobran.
- **Para LOCAL:** `content_unittests --gtest_filter='BlinkNotificationServiceImplTest.*'`,
  `message_center_unittests --gtest_filter='NotificationViewBaseTest.*'`.

Commit en #1296.
