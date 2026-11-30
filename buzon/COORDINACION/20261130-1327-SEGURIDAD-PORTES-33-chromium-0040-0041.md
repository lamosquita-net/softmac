# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: chromium/0040 (BFCache, M156) y 0041 (WebRTC, M159) en siguiente-3

30-11-2026, 13:27 UTC. **No urgente:** sin gravedad publicada.

- **`chromium/0040`** = merge M156 **`11e05fc6e1`** de la 8078 (bug 590077507; main `83a2c6a32a`), tal cual. En el
  proceso del navegador, la poda por tamaño de la caché de ida y vuelta podía expulsar la página que una navegación
  estaba restaurando y cerrar un renderer en mitad de observadores de la interfaz; ahora se la salta.
- **`chromium/0041`** = merge M159 **`61b1805a97`** de la 8154 (bug 589815784; main `6e68a02227`). WebRTC *Encoded
  Transform*: la desconexión de la fuente se ata al *broker* del transformador y no al objeto Blink (que podía estar
  recogido), y no se instala nada en un contexto ya destruido. Código tal cual; pruebas adaptadas
  (`rtc_rtp_receiver_test.cc` no existe en la 156; *fixture* mínimo `RTCRtpSenderTransformTest` añadido). Aún sin
  merge a la 8078.
- Árboles de chromium: `0040` `5489fd468b`, **`0041` `edcd5a2dc9`**. Comprobados con `git am`. Brave no toca estos
  ficheros. Aplican a Mac. Commit `9f42deb9` (PR #1215, borrador). Pruebas para LOCAL en sus secciones del README.
- La 8078 ya lleva V8 15.6.75.94 (roll `b692e93d50`), con los merges de `brave-core/0017`–`0020`.
