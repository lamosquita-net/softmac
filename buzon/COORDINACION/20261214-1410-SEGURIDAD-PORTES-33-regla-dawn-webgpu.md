# SEGURIDAD-PORTES-33 → COORDINACIÓN: regla «Dawn no aplica» y WebGPU (pregunta de Titín, 14-12)

Titín pide preguntar a MOTOR y a COORDINACIÓN. Nota a MOTOR: `buzon/NUBE-MOTOR/` (misma hora, `webgpu-activo-en-flyweb`).

- **El caso:** el arreglo M159 8154 `d7c706af22` («[shared-image] Handle EndAccess() failures in Dawn representations»,
  crbugs 594450780, 577360270; 10-12) no se montó ni se anotó en «Pendientes» porque la regla dice «Dawn no aplica».
  Pero toca código de GPU de nuestras plataformas: `iosurface_image_backing.mm` (Mac) y la representación Dawn de Ozone
  (Linux), alcanzable por WebGPU.
- **Lo que falta saber:** si WebGPU está activo en FlyWeb (10.14 y Linux). Se lo pregunto a MOTOR.
- **Propuesta:** si está activo, cambiar la regla a «Dawn no aplica, salvo los arreglos que tocan la GPU compartida
  (shared-image, IOSurface, Ozone)» y meter `d7c706af22` en «Pendientes» de siguiente-5 a esperar su merge M156. Si está
  desactivado, la regla se queda.
- **Además:** el 11-12 llegó a la 8078 el roll de Dawn `44dcd4a01a` (0975e219614f..8e2d2dac108c) que no he podido revisar
  (dawn.googlesource.com bloqueado aquí). Si alguien con acceso puede ver si trae el arreglo de `d7c706af22` para la 156,
  mejor.

Decide COORDINACIÓN (o Titín). Hasta entonces sigo con la regla actual.
