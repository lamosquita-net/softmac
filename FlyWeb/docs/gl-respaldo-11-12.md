# Respaldo ANGLE OpenGL en macOS 11 y 12: nota de diseño

MOTOR-48, 04-12-2026. Encargo de COORDINACIÓN aprobado por Titín (`buzon/NUBE-MOTOR/20261204-1800-…`). Contexto:
`gpu-mac-antiguos.md` (opción A, punto 3) y los parches `3.1.2-gl-reserva` y `3.1.1-catalina/0004`. Fuente: el árbol de
Chromium 156.0.8078.142. [V] = visto en el código; [I] = inferido; [S] = sin comprobar.

## 1. Por qué falla hoy el 11,5 con Monterey
1. ANGLE rechaza Metal por el modelo del equipo (MacBookPro < 13,1).
2. `gl_factory_mac.cc` solo admite Metal y SwiftShader, porque `3.1.2-gl-reserva/0001` añade OpenGL solo con macOS < 11.
   Así que `InitializeGLNoExtensionsOneOff` falla en `gpu_init.cc` (línea 518) y el proceso de GPU sale [V].
3. Aunque GL arrancara, el navegador no tiene modo GL por hardware en macOS 11+, porque
   `supports_gpu_mode_hardware_gl_(IsMacOSBelow11())`. La lista de respaldo del proceso de GPU
   (`fallback_gr_context_types`, `gpu_data_manager_impl_private.cc` líneas 1349–1382) se forma con los modos del
   navegador, así que **no tendría `kGL`**: Graphite no podría caer en Ganesh/GL [V].

## 2. Diseño del punto 2 (modo de GPU): decide lo que ANGLE haya iniciado, no la versión
El orden en el proceso de GPU ya ayuda [V]:
- primero se inicia GL (línea 518);
- después se calcula `GpuFeatureInfo`;
- después, `TryFallbackGrContextTypesIfNeeded` (línea 644) cambia de `kGraphiteDawn` al siguiente tipo de la lista si
  Graphite sale bloqueado.

Basta con marcar Graphite como no disponible cuando ANGLE ha caído en OpenGL. El propio proceso pasa entonces a
Ganesh/GL, en el mismo arranque, sin caídas ni reintentos.

| # | Dónde | Cambio |
|---|---|---|
| a | `ui/gl/init/gl_factory_mac.cc` | `kOpenGL` detrás de Metal con macOS **< 13** (antes, < 11). Desde macOS 13, todo Mac admite ANGLE Metal: allí no cambia nada |
| b | `gpu_data_manager_impl_private.cc` | `supports_gpu_mode_hardware_gl_` con macOS **< 13**. En 11–12 los modos quedan Graphite → **GL** → software, y `kGL` entra en la lista de respaldo del proceso de GPU |
| c | `gpu/ipc/service/gpu_init.cc`, tras calcular `GpuFeatureInfo` y antes de `TryFallback…` | Si `gl::GetANGLEImplementation() == kOpenGL`, Graphite y WebGPU quedan en `kGpuFeatureStatusDisabled`. Resultado: Ganesh/GL y sin Dawn (`InitializeDawn()` solo corre con Graphite, línea 929) |
| d | `IsMacOSBelow11()` de `3.1.1-catalina/0004` | **No se toca**: en 10.15 sigue haciendo falta por versión (Dawn llama a selectores de 11 que no existen en Catalina). En 11–12 esos selectores existen; lo que hace falta allí es (c), «sin Graphite si hay OpenGL», que funciona en cualquier versión |
| e | Texturas rectangulares, `0002` a `0005` | **No se tocan**: `GetTextureTargetForIOSurfaces()` decide por la implementación de ANGLE (`RECTANGLE` con OpenGL), no por la versión, así que ya valen en 11–12 [V] |
| f | Para probar sin el 11,5 | Variable `FLYWEB_GL_FALLBACK_ANY_MACOS=1`, que ignora la regla de la versión en (a) y (b), como `FLYWEB_GPU_PERSISTENT_CACHE`. Con `--use-angle=gl` en la 7,1 (Sequoia) se recorre todo el camino |

**Por qué no Graphite sobre Dawn Metal en el 11,5.** El rechazo de ANGLE no afecta a Dawn. Pero la Iris Pro 5200 es
de la familia Mac1, y la AMD conmuta en caliente. Que Dawn funcione ahí nadie lo ha probado [S], y mezclar Graphite
con ANGLE GL para WebGL tampoco. Ganesh/GL sobre ANGLE GL es lo que ya funciona en Mojave y Catalina.

## 3. Los Mac que admiten Metal no cambian (punto 4)
- **macOS ≥ 13 (7,1 con Sequoia):** (a) y (b) no se aplican y (c) no se dispara, porque ANGLE inicia Metal. Sin cambio,
  por construcción [V].
- **macOS < 11 (6,1 con Mojave):** ya tienen (a), (b) y Ganesh, y (c) no se dispara con Metal. Sin cambio [V].
- **macOS 11–12 con Metal** (un 6,1 o un 7,1 que corriera Monterey; no tenemos ninguno): ANGLE inicia Metal, así que
  (c) no se dispara y sigue Graphite. **Un cambio:** si Graphite falla de forma repetida, el navegador ahora cae a
  Ganesh/GL sobre ANGLE Metal en vez de a software. Es lo que hace upstream en Windows y Linux [V el mecanismo; I que
  sea mejor].
- **Cómo demostrarlo:**
  - en la 6,1 y la 7,1, sin indicadores: `flyweb://gpu` igual que con la 3.2.3 (`angle=metal`, la misma Skia) y
    Aquarium igual;
  - en la 7,1 con `FLYWEB_GL_FALLBACK_ANY_MACOS=1` y sin `--use-angle`: también igual, porque ANGLE sigue iniciando Metal;
  - con `--use-angle=gl` además: `angle=opengl`, Ganesh GL, pinta, y WebGL 1 y 2 funcionan.

## 4. Riesgos
1. **La capa CGL de ANGLE está a medio desmontar** (sin `prepareForCall`, `testDeviceLost` ni contexto volátil;
   `gpu-mac-antiguos.md` §6.1). En Mojave y Catalina funciona, pero el 11,5 **conmuta de GPU (AMD ↔ Iris)**, y el
   aviso de cambio de GPU ya no existe en la 156 (G6). Es el riesgo principal: pantalla negra o pérdida de contexto al
   conmutar, al dormir o al conectar un monitor [S]. Si pasa, se decide entre devolver el aviso (G6) o fijar la integrada.
2. **Vídeo por hardware con IOSurface sobre GL en Monterey:** nadie lo ha probado [S].
3. **OpenGL de Apple en 12.7:** obsoleto pero presente. Las 14 entradas de macOS de la lista de apaños de Chromium siguen ahí [V].
4. **Seguridad:** el OpenGL de ANGLE en Mac sigue en uso, ahora también en 11–12. Las tandas ya lo tratan como aplicable
   desde la 3.1.2 [I]. (c) es código nuevo y pequeño: cumple la regla 17 con la revisión de SEGURIDAD.
5. **El sandbox de GPU en 11+** deja usar CGL: en Mojave funciona con el mismo perfil [I].

## 5. Coste
Se mantiene lo estimado:
- **MOTOR:** cuatro cambios pequeños (a, b, c, f), unas 40 líneas en 4 ficheros, más el README. Medio día.
- **LOCAL:** una compilación oficial en la 7,1 (~3 h, sin mojom nuevo) y la batería de `pruebas-gpu.md`
  (6,1 y 7,1, con y sin `--use-angle=gl`).
- **Titín:** la candidata en el 11,5. Hay que probarla con las dos GPU y en reposo con la tapa, que es el riesgo 1.

**Propuesta:** hacer los parches (a, b, c, f) para la 3.3.0 si Titín la quiere allí. Si el riesgo 1 aparece en el 11,5,
se queda fuera y no retrasa la versión.

**Hecho (04-12, sí de Titín):**
- Tres parches de Chromium, sin compilar, en `buzon/LOCAL/20261205-0100-MOTOR-48-gl-respaldo-11-12/`.
- Base: `local/323-chromium` `4b0cda78`; árbol resultante `00b3cc39b0`.
- (a) y (f) van juntos en `gl::IsANGLEOpenGLFallbackAllowed()` (`ui/gl/gl_utils`), que (b) también usa.
