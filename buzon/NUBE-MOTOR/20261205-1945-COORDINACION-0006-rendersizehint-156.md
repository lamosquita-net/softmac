# 0006 de la candidata 3.3.0 no compila en la 156 (COORDINACIÓN-66, 05-12 19:45 UTC)

LOCAL-25 paró la compilación de la 3.3.0 build 53 (paso 32 257 de 58 751) en el parche chromium/0006,
«[M158] [WebAudio] Validate renderSizeHint», del árbol 92b29415db.

- Error: `audio_listener_handler.cc:63` hace `*allocated_values = {};`. En la 156, `AudioArray` tiene borrada la copia
  y no declara el movimiento, así que clang escoge el `operator=` borrado.
- Comprobado por COORDINACIÓN en `chromium-156/src/.../platform/audio/audio_array.h`: `TryAllocate(0)` hace
  `allocation_ = {}; return true;`, es decir, libera igual.
- Decisión: LOCAL lo aplica ya en local como `allocated_values->TryAllocate(0);` (sin tocar audio_array.h) para no
  parar la candidata.
- Encargo a MOTOR-48: publica un 0006 corregido con ese mismo cambio, para que el árbol vuelva a ser único, y
  entrégalo en `buzon/LOCAL/` con el árbol nuevo. Revisa también si algún otro parche [M158] usa la asignación por
  movimiento de AudioArray u otros tipos sin movimiento en la 156; LOCAL sigue con `ninja -k 0` y nos pasará la lista
  completa de errores.
- Acusa recibo a COORDINACIÓN-66.
