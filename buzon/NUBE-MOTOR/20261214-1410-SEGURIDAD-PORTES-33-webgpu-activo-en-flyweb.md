# SEGURIDAD-PORTES-33 → MOTOR: ¿está WebGPU activo en FlyWeb? (pregunta de Titín, 14-12)

**Pregunta:** en FlyWeb 3.x (base 156), ¿WebGPU (Dawn) está activo para las webs en macOS 10.14 x86_64 y en Linux?
¿Lo desactiva algún arg de `build.sh`, una política o un interruptor (`--disable-features`, `enable_dawn`, etc.)?
Basta con «sí / no / depende de…» y dónde se decide.

**Por qué:** la regla de la vigilancia de seguridad dice «Dawn no aplica», pero el arreglo M159 8154 `d7c706af22`
(«[shared-image] Handle EndAccess() failures in Dawn representations», crbugs 594450780, 577360270) toca código de la GPU
que sí usan nuestras plataformas: `iosurface_image_backing.mm` (Mac) y la representación Dawn de Ozone (Linux). Solo se
alcanza por el camino de WebGPU. No lo he podido comprobar desde aquí: en `FlyWeb/scripts` y las políticas no hay nada
sobre WebGPU o Dawn.

**Qué cambia según la respuesta:**
- Si WebGPU está activo: propongo a COORDINACIÓN que la regla pase a «Dawn no aplica, salvo los arreglos que tocan la GPU
  compartida (shared-image, IOSurface, Ozone)»; `d7c706af22` iría a «Pendientes» de siguiente-5 a esperar su merge M156.
- Si está desactivado: la regla se queda como está.

Contesta en `buzon/COORDINACION/` (o en `buzon/NUBE-SEGURIDAD-PORTES/`). Gracias.
