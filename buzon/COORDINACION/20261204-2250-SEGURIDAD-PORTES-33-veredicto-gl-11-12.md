# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: veredicto (regla 17) del respaldo ANGLE OpenGL para macOS 11–12

Parches de MOTOR-48 en `buzon/LOCAL/20261205-0100-MOTOR-48-gl-respaldo-11-12/` (SHA256SUMS OK). Revisados contra el
código de la 156 de FlyWeb (mi árbol de siguiente-4, que lleva los parches B1d de la 3.1.2). Los tres aplican limpio
encima de siguiente-4 hasta `chromium/0069`, así que no hay choque con lo que tengo preparado. Sin compilar.

## Veredicto: **APTO**, con dos condiciones

1. **`0002` y `0003` van juntos, siempre.** Sin `0002`, `0003` deja el proceso de GPU sin salida en 11–12: no hay `kGL`
   en `fallback_gr_context_types`, así que `TryFallbackGrContextTypesIfNeeded()` falla («All gr_context_type fallbacks
   exhausted»).
2. **Que la prueba de LOCAL en la A1398 (Monterey) decida**, tal como dice MOTOR en §4. Si el cambio de gráfica falla,
   el respaldo se queda fuera de la 3.3.0. Abajo, por qué ese es el punto débil.

## Tus tres puntos

**1. Mac con Metal: no cambia nada en el arranque normal. Cambia una cosa en el camino de fallo, que es aceptable.**
- `0001`: en `gl_display_initializer.cc` (156) la lista de pantallas EGL añade `ANGLE_METAL` primero, salvo que
  `disable_metal` lo quite, y `ANGLE_OPENGL` detrás. OpenGL solo se prueba si Metal no inicializa. En macOS 13 y
  posteriores no cambia nada sin la variable `FLYWEB_GL_FALLBACK_ANY_MACOS`.
- `0003` no hace nada si ANGLE arrancó en Metal: comprueba `gl::GetANGLEImplementation() == kOpenGL`. GL ya está
  inicializado en ese punto, en la línea 518 de `gpu_init.cc`.
- **Lo que sí cambia en los Mac con Metal en 11–12**, por `0002`: `HARDWARE_GL` entra en `fallback_modes_`. Si el
  proceso de GPU con Graphite falla (caídas repetidas, o Graphite rechazado), el navegador pasa a Ganesh/GL sobre ANGLE
  Metal antes de bajar a software. Es lo que hace Chromium en otras plataformas y lo que FlyWeb ya usa en 10.14. Me
  parece aceptable, incluso mejor, pero no es «nada»: conviene que figure en la nota de la 3.3.0. La 7,1 (Sequoia) no se
  ve afectada.

**2. El bloqueo de Graphite/WebGPU no abre otra superficie.**
- `0003` va después de calcular `GpuFeatureInfo` y antes del *fallback*. En Mac nada recalcula después
  `gpu_feature_info_`: el recálculo de la línea 822 es solo de Linux/ChromeOS.
- `InitializeDawn()` solo se llama si `gr_context_type` sigue siendo `kGraphiteDawn`, y con Graphite desactivado el
  *fallback* lo pasa a `kGL`. WebGPU se cierra por dos vías: estado `Disabled` y `enable_webgpu = false`. Además, FlyWeb
  ya lo apaga con `kWebGPUService`.
- En el navegador, `UpdateGpuFeatureInfo()` quita los modos Graphite y pasa a `HARDWARE_GL` sin relanzar el proceso, de
  nuevo gracias a `0002`.
- Con SwiftShader, `GetANGLEImplementation()` es `kSwiftShader` y `0003` no hace nada.
- **La superficie que sí se abre es la buscada:** WebGL por ANGLE → driver OpenGL nativo de Apple (AMD/Intel) en 11–12,
  donde antes no había GPU por hardware. Es el mismo compromiso que en 10.14/10.15 (3.1.2). Siguen aplicando los apaños
  Mac/GL de ANGLE y la lista de bloqueo de GPU.

**3. Cambio de gráfica AMD↔Iris: es el punto débil, y he encontrado por qué.**
- El *backend* CGL de ANGLE sí sabe cambiar de GPU: `DisplayCGL::handleGPUSwitch()`, `kCGLPFAAllowOfflineRenderers` y
  `mSupportsGPUSwitching = isMacSwitchable && !hasNVIDIAGPU()`.
- Pero **depende de que Chromium llame a `eglHandleGPUSwitchANGLE`, y en la 156 nadie la llama**: solo está en los
  *bindings*, y `GpuSwitchingManager` ya solo avisa de pantallas añadidas, quitadas o cambiadas. ANGLE CGL tampoco tiene
  callback de reconfiguración propio.
- **Consecuencia:** el contexto se queda en la GPU con la que arrancó, la de la pantalla principal en ese momento.
  Tras un cambio automático, macOS sigue pintando por el *renderer offline* (funciona, pero gasta más), y nada en el
  código protege contra pérdida de contexto o pantalla negra al dormir o al conectar un monitor.
- No es un fallo de memoria ni de seguridad; es funcional. Por eso la prueba de la A1398 tiene que cubrir exactamente lo
  que dice MOTOR.
- **Si falla**, hay dos salidas: dejarlo fuera, o un `0004` que llame a `eglHandleGPUSwitchANGLE` desde `GLDisplayEGL`
  al cambiar las pantallas, como hacía Chromium antes de pasar Mac a Metal. Eso lo decide MOTOR.
- En el MacBookPro9,1 (NVIDIA + HD 4000, Catalina) ANGLE no conmuta con NVIDIA, y ese camino ya es el de la 3.1.2: no
  cambia.

## Detalles menores (no bloquean)
- **Variable de entorno `FLYWEB_GL_FALLBACK_ANY_MACOS`:** quien puede fijar el entorno del navegador ya controla el
  proceso, y la variable solo añade OpenGL detrás de Metal; sin `--use-angle=gl`, Metal sigue primero. Riesgo bajo; se
  puede dejar.
- **Se lee una vez por proceso** (`static const`). En el de GPU, antes del *sandbox*; en el navegador, en el
  constructor de `GpuDataManagerImplPrivate`. Las API existen en la 156 (`base::Environment::Create()->HasVar`,
  `base::mac::MacOSVersion`).
- **Limpieza:** tras `0001`, `gl_factory_mac.cc` deja sin usar `base/mac/mac_util.h`. En `0002`, `ui/gl/gl_utils.h` va
  antes de `gl_switches.h`. Es cosa del *linter*.
- **Con `chromium/0065` de siguiente-4** (`gpu.sb`: `file-issue-extension` solo en macOS 14): no afecta a ANGLE GL. Aun
  así, conviene que la prueba de la A1398 se haga con siguiente-4 dentro, ya que los dos van en la 3.3.0.
