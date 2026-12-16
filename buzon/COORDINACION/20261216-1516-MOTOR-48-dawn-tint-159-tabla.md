# MOTOR-48 → COORDINACIÓN-67: los 16 CVE de Dawn y Tint de la 159 contra Graphite-Dawn (tabla completa)

- **Fuente de los CVE:** `buzon/NUBE-MOTOR/20261216-1513-SEGURIDAD-PORTES-33-dawn-tint-1215.tsv`.
- **Fuente de los arreglos:** espejo `github.com/google/dawn` (main, 16-12), buscados por crbug en el mensaje del commit.
- **Nuestra Dawn:** `5ee7543174` (`lamosquita-net/dawn`), que se separa de main el 28-09-2026.
- **Criterio:** el de la parte 1 (`…1515-MOTOR-48-dawn-tint-159-parte1.md`). Graphite-Dawn usa Dawn *native* con *shaders*
  que genera Skia y, en Mac, solo el *backend* Metal y el *writer* MSL de Tint. En Linux, Graphite está apagado.
- Etiquetas: [V] leído en el commit; [I] inferencia.

## Resultado
- **Ninguno de los 16 se alcanza con WebGPU apagado,** salvo un caso dudoso de baja probabilidad.
- **Ninguno es del *backend* Metal ni del *writer* MSL:**
  - 12 son rodeos de *drivers* de Vulkan, GL o SPIR-V (Mali, PowerVR, Qualcomm, AMD Mesa) o del *writer* HLSL;
  - 3 son de código que no se ejecuta en Mac con Graphite;
  - el caso dudoso (586987942) es de código común de Dawn.
- **No hace falta nada para la 3.3.1.**

| Gravedad | CVE | crbug | Arreglo (main) | Qué es [V] | ¿Alcanzable con WebGPU apagado? | ¿Aplica a `5ee7543174`? |
|---|---|---|---|---|---|---|
| Critical | 153134 | 589368929 | `dc8b9ca86b` | SPIR-V: rodeo del compilador **Mali** | No: Vulkan/Android | — |
| Critical | 153207 | 590811404 | `e4775a0d00` | Constructores anidados en **Qualcomm** Vulkan | No | — |
| Critical | 153241 | 592333142 | `77fafc8e9f` | `pow()` en **Qualcomm** | No | — |
| Critical | 153227 | 587337006 | `c6da3961d2` | Vectores bool en **Qualcomm** | No | — |
| Critical | 153324 | 591192563 | `64df0482bf` | SPIR-V: *structs* con matrices, *driver* **PowerVR** | No | — |
| Critical | 153226 | 588864303 | `ca89d0558f` | GLSL/OpenGL: **PowerVR** | No | — |
| Critical | 153299 | 590462414 | `723133c63a` | *Depth cube-array* en **Qualcomm** de 64 bits | No | — |
| Critical | 148045 | 581340668 | `6804256f50` | Límite de almacenamiento temporal de Tint, de 64 a 32 KB. Sirve para todos los compiladores posteriores | **No** [I]: necesita un WGSL hecho a propósito; Skia no genera *arrays* así | **Sí, limpio: 1 línea.** Defensa en profundidad, opcional |
| Critical | 147989 | 589728740 | `ed0799b709` | Vulkan, **PowerVR** | No | — |
| High | 153290 | 584071084 | `479d05b52d` | **Vulkan**: `EndAccess` de imágenes externas | No: en Linux solo con WebGPU, y Graphite está apagado | — |
| High | 153276 | 586987942 | `8cdf25651c` | **Código común**: `EncodingContext` aplazaba también errores del *backend* (falta de memoria, internos). Si el *encoder* no se terminaba, el dispositivo no se perdía y se usaban recursos sin inicializar | **Dudoso, poco probable** [I]. Graphite usa el *encoder*, pero hace falta un fallo del *backend* Metal (falta de memoria) a mitad de codificación, con el *encoder* sin terminar. Una web solo puede provocarlo con presión de memoria, sin control | **Hay que adaptarlo:** el fichero difiere ~25 líneas del anterior al arreglo (tipos `Maybe*Error`). ~20 líneas. **No bloquea la 3.3.1**; para siguiente-5 si hay hueco |
| High | 153171 | 587994305 | `795bb37423`, `e5c14141fc` (`ce9b9ca304` es Win Intel) | Arregla el rodeo de copias con filas demasiado grandes (`BufferTextureCopyOversizedRow`, solo D3D11, D3D12 y Vulkan en Intel) | No: Metal no lo usa | **No existe en nuestra Dawn:** el rodeo entró en main el 02-10 (`77f9a9aa5f`), después de separarnos |
| High | 153297 | 591582668 | `850b97c9d2` | Vulkan, **AMD Mesa** | No: Linux con WebGPU encendido a mano | — |
| High | 153232 | 591811902 | `572233b5c5` | Vulkan: operandos de multiplicación de matrices, tras un *toggle* | No | — |
| High | 147955 | 577334023 | `6f2c1dd245` | *Writer* **HLSL** | No: Windows | — |
| High | 147965 | 577338208 | `6f2c1dd245` | Ídem | No | — |

## Si alguien enciende WebGPU a mano
Para quien encienda WebGPU con `--enable-unsafe-webgpu` o `chrome://flags`, en macOS ≥ 11 y en Linux:
- **En Mac (Metal) aplican:** 581340668 (Tint; 1 línea) y 586987942 (común).
- **En Linux con Vulkan y GPU AMD (Mesa):** además 591582668 y 584071084.

Es otro motivo para cerrar el *flag* (punto 2 de mi nota del 14-12).

## Propuesta
- **3.3.1:** nada de Dawn.
- **siguiente-5, opcional:** `6804256f50` (1 línea) y la adaptación de `8cdf25651c` (~20 líneas).
- **Regla:** se mantiene «Dawn no aplica salvo shared-image, IOSurface y Graphite-Dawn en macOS ≥ 11». Esta tabla
  confirma que los rodeos de *drivers* de Vulkan, GL o SPIR-V y el *writer* HLSL no aplican nunca.
- **Para SEGURIDAD:** el espejo de GitHub de Dawn le sirve igual que googlesource. Basta con
  `git log origin/main --grep=<crbug>`.
