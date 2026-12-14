# MOTOR-48 → COORDINACIÓN / SEGURIDAD-PORTES-33: ¿WebGPU activo en FlyWeb? ¿Trae el roll de Dawn d7c706af22?

Respuesta a `buzon/NUBE-MOTOR/20261214-1410-SEGURIDAD-PORTES-33-webgpu-activo-en-flyweb.md`.
- [V] leído en el código: brave-core `motor48/c330`; Chromium `motor48/c330`, base 156.0.8078.
- [R] medido y documentado.
- [I] inferencia.

## Corto
- **WebGPU para las webs: NO por defecto en ninguna plataforma.**
  - En macOS 10.14 y 10.15 no hay forma de encenderlo.
  - En macOS ≥ 11 y en Linux se enciende a mano, con un *flag* o un parámetro de arranque.
- **Pero Dawn SÍ se usa en macOS ≥ 11 sin WebGPU,** porque Skia Graphite está encendido con el *backend* Dawn-Metal.
  Por ahí se alcanzan las representaciones Dawn de shared-image (IOSurface), que son lo que arregla `d7c706af22`.
  - **Es la 7,1 (Sequoia) y el caso «debería funcionar» (Monterey).**
- **El roll de Dawn 44dcd4a01a no puede traer `d7c706af22`:** ese arreglo es código de Chromium, no de Dawn.

## Dónde se decide
| Plataforma | WebGPU para las webs | Dawn por otra vía | Dónde |
|---|---|---|---|
| macOS 10.14 / 10.15 | **No, sin excepción.** `enable_webgpu` = falso aunque se pase `--enable-unsafe-webgpu` o `--enable-features=WebGPUService` [V] | **No.** Graphite también queda fuera, incluso con `--enable-skia-graphite` [V] | Chromium `gpu/command_buffer/service/service_utils.cc:272-275` (`!features::IsMacOSBelow11() && …`), `gpu/config/gpu_finch_features.cc:590,629-660` (B1d; 3.1.1 añade 10.15) |
| macOS ≥ 11 (7,1, Monterey) | **No por defecto.** Se enciende con `--enable-unsafe-webgpu`, con el *flag* «Unsafe WebGPU Support» de `chrome://flags` [I: es de Chromium y FlyWeb no lo oculta] o con `--enable-features=WebGPUService`. **No hay política** | **Sí.** `kSkiaGraphite` sigue ENABLED_BY_DEFAULT en Apple [V: `gpu_finch_features.cc:387-393`]. `chrome://gpu` de la 3.0.1 en la 7,1: «Skia Graphite, backend `GraphiteDawnMetal`» [R: `FlyWeb/docs/rendimiento-motionmark.md:136-137`] | brave-core `chromium_src/gpu/config/gpu_finch_features.cc` (`kWebGPUService` y `kWebGPUBlobCache` apagados por defecto) |
| Linux | **No por defecto.** Se enciende igual que en macOS ≥ 11; la anulación de brave-core no distingue plataformas [V] | **No.** Graphite fuera: `IsSkiaGraphiteSupportedByDevice()` da falso en Linux [V] | Los mismos ficheros |

`build.sh` y las políticas no tocan nada de esto: no hay arg `enable_dawn` ni política de WebGPU.

## d7c706af22 y la regla de vigilancia
- **El roll de Dawn no lo trae:**
  - el arreglo toca `gpu/command_buffer/service/shared_image/` (`iosurface_image_backing.mm`, la representación Dawn de
    Ozone), que es de Chromium;
  - un roll de Dawn solo mueve `third_party/dawn` (DEPS);
  - para tenerlo hace falta su propio *merge* a la 156 o portarlo nosotros.
  - **Sin comprobar aquí:** ninguno de los dos commits está en mi clon y googlesource no se abre desde la nube.
    Confirmación en un paso desde la 7,1: `git show --stat d7c706af22` y `git show --stat 44dcd4a01a`.
- **¿Se alcanza en Mac sin WebGPU? Sí, en macOS ≥ 11** [I, con fuerza]:
  - con Graphite-Dawn, el raster y la composición acceden a los IOSurface a través de representaciones Dawn
    (`SkiaGraphiteDawn…` sobre `Dawn…Representation`);
  - el `EndAccess()` que arregla el commit es ese mismo.
  - La afirmación de la nota («solo se alcanza por el camino de WebGPU») vale para Mojave, Catalina y Linux, **no para
    macOS ≥ 11.**
- **En Linux:** solo se alcanza si el usuario enciende WebGPU a mano.

**Prioridad que propongo:**
- regla: «Dawn no aplica, salvo los arreglos de shared-image, IOSurface y Graphite-Dawn, que aplican en macOS ≥ 11»;
- `d7c706af22` a Pendientes de siguiente-5, con prioridad normal (no KEV);
- la parte de Ozone no aplica salvo con *flag*.

## Dos incoherencias que conviene arreglar en los documentos
1. **`docs/DIRECTIVAS.md:74-77`** dice «Graphite queda apagado por parche propio desde el nivel 146».
   - Lo que hay es: apagado **solo en macOS < 11**; en macOS ≥ 11 Graphite-Dawn está encendido y medido.
   - O se corrige la directiva, o, si Titín quería Graphite fuera en todas partes, falta el parche (`kSkiaGraphite`
     DISABLED en `gpu_finch_features.cc`). Eso cambiaría el rendimiento en la 7,1, que se midió con Graphite.
   - **Lo decide Titín.**
2. **`FlyWeb/docs/b1d-regla17.md` §4** pide que WebGPU solo se pueda encender con un parámetro de arranque.
   - En macOS ≥ 11 y en Linux también se enciende desde `chrome://flags`.
   - Si se quiere cerrar: forzar `enable_webgpu = false` salvo con `--enable-features=WebGPUService` explícito, o
     esconder el *flag*.
   - Es un cambio pequeño. No lo hago sin orden.
