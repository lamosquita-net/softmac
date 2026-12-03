# Informe 3, adelanto de V8 (commits ya localizados)

De INVESTIGACIÓN-MOTOR-10 (nube). Adelanto, no entrega: el informe completo sale con Chrome 159 estable (~08-12).
Método: clon anónimo de `v8/v8` (HEAD 02-12 = 16.1.0); etapas leídas de `src/flags/feature-flags.h` en las puntas 15.6.77,
15.7.112.54, 15.8.67, 15.9.135 y HEAD; commits con `git log`. [P] = leído en el código. Altas de versión en main: 15.7 el 28-09,
15.8 el 13-10, 15.9 el 26-10, 16.0 el 09-11, 16.1 el 30-11 (un commit entre dos altas cae en la versión anterior) [I].

## Lo esencial
1. **Entre 15.7 y 15.9 V8 no manda ninguna función de JavaScript a «shipped»** (la lista de enviadas es idéntica a la de la 15.6:
   12 entradas). Solo hay cambios de etapa. Por tanto no hay nada que «portar a la 15.6» de V8 15.7–15.9 por funciones.
2. Lo único que pasa a enviada es **RegExp \A \z \Z**, en la 16.0 (Chrome 160).
3. **Lo más barato ya está en nuestra base:** \A \z \Z está implementado en la 15.6 tras bandera (`js_regexp_buffer_boundaries`,
   etapa EXPERIMENTAL). Portarlo es subir la etapa, no traer una función: coste S.

## Tabla (V8 15.6 → 15.9 → 16.1)
| Función | Bandera | 15.6 → 15.9 → 16.1 | Commits | Tamaño | Toca | Port a 15.6 |
|---|---|---|---|---|---|---|
| RegExp \A \z \Z | js_regexp_buffer_boundaries | EXP → STG → ENVIADA | ac4f21893 (29-05, implementa; ya en 15.6), 4328c7bd0 (13-10, stage + fuzz), eb7e3b5ad (16-11, quita la bandera) | 9 ficheros +297/−7; 10 +221/−21 (casi todo tools/); 3 +10/−5 | solo src/regexp; sin parser, Maglev/Turbofan ni GC | **S** si se acepta el riesgo de que la 15.6 no tiene el fuzzing de 15.8: hay 29 commits en src/regexp entre 28-09 y 16-11, muchos son arreglos; habría que revisarlos |
| Iterator chunking (`chunks`/`windows`) | js_iterator_chunking | no existe → no existe → STAGED | 63b4ffe71 (12-11, V8 16.0) | 28 ficheros +1151/−328 | Torque/builtins, 2 tipos de instancia nuevos (instance-types.h, object-list-macros.h), 2 líneas en turbofan-types.cc; sin parser ni GC propios | **M**: los tipos de instancia nuevos cambian mapas y el rango de tipos de Turbofan; riesgo medio |
| import defer | js_defer_import_eval | STG → STG → STG | 3cd124056 (26-05, stage, 1 línea de flag); arreglos: 6fd61648f (05-10, +85), 8ea2be4a8 (26-06, +286, incluye 1 fichero en src/compiler y tests de rendimiento), 53048e211 (06-11), 6cf84f699 (02-12) | los arreglos son pequeños; la función ya está en la 15.6 | src/objects (namespace), 1 fichero de src/compiler | **S** técnicamente (quitar bandera), pero sigue STAGED incluso en V8 16.1: el propio V8 no la envía; arreglos aún en diciembre. No recomendable por ahora [I] |
| nonextensible-applies-to-private | js_nonextensible_applies_to_private | no existe → no existe → STAGED | 13de5ee7c (30-10, +776/−47, src/objects, runtime), e273e25fb (17-11, stage) | 9 ficheros +776; 12 +16/−7 | proxies y objetos; sin parser/JIT/GC | **M**, pero de interés bajo para webs (propuesta de borde) |
| Immutable ArrayBuffer | js_immutable_arraybuffer | STG → STG → STG | e66e4b297, ef6846d78 (31-07, +279), e1686cd20 (18-11) | pequeños | src/objects, api | ya en la 15.6, sigue STAGED; vigilar |
| import bytes | js_import_bytes | STG → STG → STG | sin cambios de etapa | — | — | sin movimiento |
| Promise.allKeyed (await dictionary) | — | no hay bandera ni commits con ese nombre | — | — | — | **no está en V8 hasta 16.1** [N: puede llamarse de otro modo] |

Otros cambios de etapa, sin interés por funciones: `code_cache_source_hash_sha256` (interna, hash de la caché de código, STG en 15.9 →
ENVIADA en 16.0/16.1); `always_specialize_for_script_context` (rendimiento de Turbofan/Maglev, STG; no se porta); `harmony_struct`
(estructuras compartidas, desaparece de las banderas entre 15.7 y 15.8).

## Qué falta para el informe 3
Blink 158→159 (cuando haya estable), SpiderMonkey y JavaScriptCore para estas mismas funciones, Gecko y WebKit desde el 17-11, y la
tabla sí/no con la columna «dos motores en estable» (marcada, sin aplicar). Hasta entonces, sin otra orden, sigo con ello.
