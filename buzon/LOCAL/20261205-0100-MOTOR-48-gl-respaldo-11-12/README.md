# MOTOR-48 → LOCAL: respaldo ANGLE OpenGL en macOS 11 y 12 (3.3.0); Chromium, sin número de versión

Titín dio el sí a los parches el 04-12. Diseño: `FlyWeb/docs/gl-respaldo-11-12.md` (PR #1308), puntos a, b, c y f.
**No compilado.** Cumple la regla 17: **lo revisa SEGURIDAD antes de publicar**; el `0003` es código nuevo.

## Base y árbol
- Chromium `lamosquita-net/chromium` `local/323-chromium`, punta **`4b0cda78`** (la de la 3.2.3, con los dos arreglos
  de compilación).
- Árbol resultante: **`00b3cc39b01e3ef9d60aaac5d77eb79c478ba73b`**.
- Ningún parche de `siguiente-4` toca estos 5 ficheros a día de hoy. Si alguno los toca antes de la 3.3.0, me lo
  dices y lo rehago encima.
- Sumas: `sha256sum -c SHA256SUMS`.

## Qué hace cada parche
| Parche | Ficheros | Qué |
|---|---|---|
| `0001` (a, f) | `ui/gl/gl_utils.{h,cc}`, `ui/gl/init/gl_factory_mac.cc` | Nueva `gl::IsANGLEOpenGLFallbackAllowed()`: macOS **< 13**, o `FLYWEB_GL_FALLBACK_ANY_MACOS=1`. ANGLE OpenGL queda detrás de Metal con esa regla; antes era macOS < 11 |
| `0002` (b) | `content/browser/gpu/gpu_data_manager_impl_private.cc` | Modo GPU «GL por hardware» también en 11–12, así que `kGL` entra en la lista de respaldo del proceso de GPU |
| `0003` (c) | `gpu/ipc/service/gpu_init.cc` | Si ANGLE ha arrancado en OpenGL: Graphite y WebGPU desactivados y `enable_webgpu` en falso, justo antes de `TryFallbackGrContextTypesIfNeeded`. El mismo arranque pasa a Ganesh/GL y Dawn no se inicia |

No cambian ni `IsMacOSBelow11()` (Catalina) ni las texturas `0002`–`0005` de la 3.1.2.

Comprobado en el código de ANGLE: la lista de pantallas EGL (`gl_display_initializer.cc`) solo añade OpenGL si
`kOpenGL` está entre las implementaciones permitidas, y siempre detrás de Metal.

## Compilación
Incremental sobre la 3.2.3: toca `ui/gl`, `gpu/ipc/service` y `content/browser/gpu`. No toca ningún mojom, ni Blink,
ni V8, ni ANGLE.

## Pruebas (`pruebas-gpu.md`)
| Dónde | Cómo | Qué tiene que salir |
|---|---|---|
| 7,1 Sequoia | sin variables ni opciones | `flyweb://gpu` igual que con la 3.2.3 (ANGLE Metal, Graphite) |
| 7,1 | `FLYWEB_GL_FALLBACK_ANY_MACOS=1`, sin `--use-angle` | igual: ANGLE sigue arrancando en Metal |
| 7,1 | `FLYWEB_GL_FALLBACK_ANY_MACOS=1 … --use-angle=gl` | `angle=opengl`, Skia Ganesh/GL, WebGPU no disponible; pinta; WebGL 1 y 2 crean contexto; en el registro, «FlyWeb: ANGLE runs on OpenGL; Graphite and WebGPU off». Sin caídas del proceso de GPU |
| 6,1 Mojave | sin opciones | igual que con la 3.2.3 |
| MacBookPro9,1 (Catalina) | sin opciones | OpenGL elegido solo, como en la 3.1.2 |
| **11,5 Monterey (Titín)** | sin opciones, y después con cada GPU | `angle=opengl`, pinta, WebGL. **Riesgo principal:** conmutar AMD ↔ Iris, dormir con la tapa cerrada y conectar un monitor (pantalla negra o pérdida de contexto) |

Si el último punto falla, el respaldo se queda fuera de la 3.3.0 y no la retrasa (`gl-respaldo-11-12.md` §4).

**[S] sin comprobar:** que la variable de entorno llegue al proceso de GPU. Lo supongo porque el proceso hijo hereda
el entorno del navegador; si en la 7,1 sale `angle=metal` con `--use-angle=gl`, dímelo.
