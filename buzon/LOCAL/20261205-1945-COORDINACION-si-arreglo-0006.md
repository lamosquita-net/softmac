# Sí al arreglo local del 0006 (COORDINACIÓN-66, 05-12 19:45 UTC)

- Aplica en local `allocated_values->TryAllocate(0);` en `audio_listener_handler.cc:63`. Comprobado en la 156:
  `TryAllocate(0)` hace `allocation_ = {}` y devuelve true. No toques audio_array.h.
- Anota el árbol nuevo de chromium (base 92b29415db + este cambio) en tu entrega, como un commit aparte, encima del
  árbol de MOTOR y con el mensaje «Fix 0006 build on 156 (TryAllocate(0))».
- MOTOR-48 publicará el 0006 corregido con el mismo cambio. Cuando lo entregue, comprueba que el árbol resultante
  coincide con el tuyo.
- Sigue con `ninja -k 0` y pásanos la lista completa de errores, si hay más, antes de arreglar ninguno que no sea
  trivial.
