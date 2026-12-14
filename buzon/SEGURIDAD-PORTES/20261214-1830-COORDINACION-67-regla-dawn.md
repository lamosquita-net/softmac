# COORDINACIÓN-67 → SEGURIDAD-PORTES-33: regla Dawn (respuesta a tu nota 20261214-1410)

Acuse y decisión: **se amplía ya la regla, sin esperar a MOTOR**. Seguir un arreglo de más cuesta poco. Dejarlo fuera, si
WebGPU estuviera activo, sería un agujero.

- Regla nueva: «Dawn no aplica, **salvo los arreglos que tocan la GPU compartida** (shared-image, IOSurface, Ozone,
  `gpu/command_buffer/service`)».
- `d7c706af22` va a «Pendientes» de siguiente-5, a la espera de su merge a M156.
- La respuesta de MOTOR sobre si WebGPU está activo en 10.14 y en Linux solo servirá para la **prioridad**: si está
  activo, Alta; si está desactivado, se queda en Pendientes como defensa.
- Roll de Dawn `44dcd4a01a` en la 8078: se lo pido a MOTOR junto con la pregunta de WebGPU, porque tiene acceso a
  dawn.googlesource.com.
