# FlyWeb 1.15.2 con la V8 13.6 debajo: lo que cuesta la unión

Es la medición que pide el §6.0 de [`g5-plan.md`](../../FlyWeb/docs/g5-plan.md): `content_shell` de FlyWeb 1.15.2 (Chromium 116.0.5845.188, Blink de
nivel 131) con la V8 13.6.233.10, **para Intel y en la MacPro7,1**. Aquí solo hay guiones, parches propios, páginas de prueba y resultados.

## Resultado (30-12-2026)

**Funciona, y la unión es barata.** `content_shell` compila, enlaza y abre las páginas con WebGL 1 y 2, *workers* y WebAssembly. Pasa las mismas 30
comprobaciones que el control, que es la misma 1.15.2 con su V8 13.1.

**No ha aparecido ningún cambio de fondo en Blink: no hay motivo para volver a la 13.1.** Lo que faltaba en la tabla del §6.0 son dos retiradas de la
API de V8, mecánicas, que la base 128 ya traía hechas.

| | |
|---|---|
| Ficheros que cambian fuera de V8 | 31: 11 por la tabla del §6.0 y 20 propios de la 116 |
| Errores en la primera pasada, con la tabla ya puesta | **128 unidades fallidas; 20 errores distintos en 12 ficheros; 3 causas** |
| Errores en la segunda | Ninguno. Enlaza |
| Parches de V8 de la 2.5.0 que entran tal cual | **257 de 257** |

## Errores y arreglos

| Causa | Veces | Arreglo |
|---|---|---|
| `v8::FastApiTypedArray` ya no existe | 89 | Quitar de `nadc_typed_array_view.h` el constructor que lo usa. Sin vía rápida en las sobrecargas de WebGL, nadie lo llama |
| `FunctionCallbackInfo::Holder()` ya no existe | 47 | `This()`. En las propiedades sigue `Holder()` |
| Conversión de 64 a 32 bits en `elements.cc` de V8 | 19 | Conversión explícita: el clang 17 de la 116 la da por error |
| `-Wshadow` en `wasm/value-type.h` de V8 | — | `-Wno-shadow` solo en V8. Salió en un arranque anterior que paré, y tapaba lo demás |

- **La cuenta no es de todo el árbol.** Sin `mksnapshot`, que no enlazó por `elements.cc`, 228 de 15.787 pasos quedaron sin intentar. La segunda pasada sí los hizo, y no
  salió nada más.
- **La cuenta parte con la tabla aplicada.** Mide lo que la tabla no decía, no el total de la unión.

## Qué se ha aprovechado de la 2.x

- **V8:** los 257 parches de la 2.5.0 entran sin tocar. Dos se amplían (`BUILD.gn` y `elements.cc`) y se añade uno, `gni-v8.gni`: la 116 no usa la biblioteca de
  Perfetto en el Mac.
- **simdutf** (5 parches) y fast_float `cb1d42aa`, igual que en la 2.x.
- **La tabla del §6.0** se ha pasado a la 116 con `guiones/union-136.py`: `CppHeap` al crear el isolate, *workers*, planificador y 30 funciones de WebGL.
- El de Perfetto de la 13.5 (`NamedTrack`) no hace falta aparte.

## Pruebas

Todas en Intel. Cada página se abre oculta, sin robar el foco, con perfil temporal y servidor local.

| Prueba | Control (13.1) | Unión (13.6) |
|---|---|---|
| `prueba.html`: WebGL, WebAssembly, *workers*, AudioWorklet, iframes, IndexedDB… | 15 de 15, dos veces | 15 de 15, dos veces |
| `prueba2.html`: receptor de funciones, `document.all`, elementos propios, XHR, terminar *workers*… | 15 de 15 | 15 de 15 |
| `prueba2.html` con recolección forzada (`--gc-interval=2000 --stress-compaction`) | — | 15 de 15 |
| Depurador: consola, punto de parada y foto de memoria | Bien | Bien, con las mismas respuestas |
| 300.000 `uniform4fv` seguidas (mediana de 5) | 167 ns cada una | 157 ns |

- **Las dos caídas conocidas no aparecen:** ni la de los *workers* ni la de WebGL.
- **Quitar la vía rápida de WebGL no se nota** en Intel. En el G5 habrá que medirlo.
- **Con `--jitless` todo va menos WebAssembly**, que V8 apaga. Interesa para el G5: si el JIT da guerra en una web, el navegador sin él sigue funcionando.
- **`Float16Array` está apagado de serie.** Encendido con `--js-float16array` no cierra el proceso, pero Blink lo rechaza con un `TypeError`. Para ofrecerlo hacen falta
  `f7a89181a8b` y `ada7223e090` de la 2.x, que no he puesto.

**Sin comprobar:**
- **pdfium (6 ficheros), `extensions/renderer` y `remote_objects`:** llevan el mismo cambio de `Holder()`, pero `content_shell` no los compila. Se verá en el bloque 5.
- El navegador completo, las webs reales, las *web tests* de Blink y cualquier uso largo.
- La compilación va sin `DCHECK`: un fallo que solo salte ahí no se ha visto.

## Fallo ajeno a la unión: `redirect_cc` daba por buenas compilaciones fallidas

El envoltorio de Brave devolvía 0 aunque clang fallara, y ninja seguía como si nada. La primera pasada parecía tener un solo fallo. En macOS, `options.wait = true` recoge al
hijo dentro de `LaunchProcess()` y luego `WaitForExit()` ya no ve su código de salida. Está arreglado en `parches/redirect_cc-codigo-de-salida.patch` y probado
con código bueno y malo. `flyweb`, `android/a1` y `candidata-330-56` ya no llevan ese código: es solo de la base 116. El control no se vio afectado: sus registros no
tienen ningún error de clang.

## Para el bloque 3

- **La V8 no es la misma.** G5-V8 usa la 13.6.233.17 con los parches de PowerPC, y esto es la 13.6.233.10 con los de FlyWeb. Falta juntarlos y ver cuántos chocan.
- **`-fno-strict-aliasing` es obligatorio** con GCC 15.3. Aquí lo llevan las 30.336 compilaciones de C y C++.
- **No usar `-mcpu=970`, `-mcpu=G5` ni `-mpowerpc64` en 32 bits sin precaución:** con `-O2` GCC lee mal constantes de coma flotante. Se evita con `-fno-gcse` o
  `-mno-powerpc64`. Lo encontró G5-V8; está en [`../cadena/`](../cadena/).

## Disco y tiempo

| | Tamaño | Dónde |
|---|---|---|
| Paquete oficial de la 116, sumas y herramientas | Se conserva | `compilaciones/chromium-116/` |
| Árbol de control, ya sin compilación | 13 GB | 7,1, `temp/g5-base/arbol` |
| Árbol de la unión, con su compilación (6,8 GB) | 20 GB | 7,1, `temp/g5-base/arbol136` |

Los dos árboles son clones de APFS y comparten casi todo, así que ocupan menos que la suma. El tope era de 70 GB. Las tres pasadas del control suman unas 2 horas y las
dos buenas de la unión, 2 horas más, con `nice 19` y `-j 24`.

## Repetirlo

`B` es una carpeta vacía y `A`, la de `compilaciones/chromium-116/`. `RAMA` es una copia de brave-core en la rama `local/g5-base-136-v8`, que **no está subida**: va en un
*bundle* dentro del archivo de esta fase.

1. `guiones/montar.sh $B abrir`, `herramientas`, `v8 136`, `parches`, `parches-v8` y `suplemento`; después `guiones/completar-lite.sh $B $A` y `guiones/licencias.sh $B Intel`.
2. `RAMA=… guiones/montar.sh $B union` y, con `PROPIO=1` delante, otra vez.
3. `guiones/compilar.sh $B Intel content_shell -k 0`. No arranca con menos de 380 GiB libres ni si hay otra compilación.
4. `guiones/probar.sh $B "<Content Shell.app>" paginas/prueba.html registro.txt`.

`parches/` son solo mis cambios, y van encima de los parches de FlyWeb: `chromium-union-136.patch` (31 ficheros) y `v8-union-136.patch` (2). Reproducen el árbol
byte a byte. En el formato de `patches/` de brave-core los saca `guiones/sacar-parches.py`, y están en la rama local. No se copian aquí porque arrastran arreglos de
`local/250-arreglos`, y no me consta que esa rama se haya publicado.

Dos cambios al árbol no son del motor: los iconos de Leo son de otra versión (solo dibujos), y las licencias de piezas de Brave que no se han bajado son marcadores.
**Este árbol no sirve para publicar nada.**
