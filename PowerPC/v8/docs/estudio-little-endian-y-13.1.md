# V8 para el G5: typed arrays en little-endian y paso a nuestra 13.1 (estudio en papel, 30-12-2026)

Nada de esto está hecho. [V] = visto en el código; [I] = deducción mía; [M] = medido.

## 1. Typed arrays en little-endian

**Punto de partida** [V]
- La memoria de WebAssembly **ya es little-endian** en V8: en máquinas big-endian invierte los bytes en cada carga y guardado
  (`turboshaft-graph-interface.cc`, `BuildChangeEndianness*`).
- Los typed arrays y `Atomics` de JavaScript van en el orden de la máquina: big-endian [M: `Uint32Array` leído como `Uint8Array` da «big»].
- Por eso hoy JavaScript y WebAssembly **no ven los mismos números en la misma memoria**. Todo lo que sale de Emscripten depende de eso. El cambio no es
  solo por las webs que suponen un PC: también hace falta para usar WebAssembly de verdad.
- `DataView` ya lleva el orden como parámetro. No se toca.

**Dónde hay que invertir.** Regla única: el búfer siempre en little-endian; se invierte al pasar de memoria a registro y al revés.

| Capa | Sitio [V] | Trabajo |
|---|---|---|
| Intérprete e IC | `code-stub-assembler.cc`: `LoadFixedTypedArrayElementAsTagged`, `StoreElementTypedArray*`, `Load/StoreFixedBig*64*` | Pocas funciones, por las que pasa casi todo |
| TurboFan | `machine-lowering-reducer-inl.h`: `LoadTypedElement` y `StoreTypedElement` | Dos sitios. Se copia lo de `dataview-lowering-reducer.h` (`BuildReverseBytes`) |
| Selector PPC | `VisitWord32ReverseBytes` ya junta carga e inversión en `lwbrx`; el guardado `stwbrx` existe como instrucción, falta comprobar que se elige. No hay nada equivalente para 16 bits | Añadir `lhbrx`/`sthbrx`. `ldbrx` no existe en el 970: los de 64 bits, en dos mitades de 32 |
| `Atomics` | `builtins-sharedarraybuffer-gen.cc`, `runtime-atomics.cc`. En el generador PPC la inversión está atada a `IsWasm()` | Lo más delicado: sumar y restar exigen invertir, operar y volver a invertir dentro del bucle `lwarx`/`stwcx.`. `and`, `or`, `xor` e intercambio, solo por fuera |
| `Atomics.wait` | `futex-emulation.cc` ya invierte, pensando en WebAssembly | Extenderlo a JavaScript |
| C++ | `elements.cc`: `TypedElementsAccessor::GetImpl` y `SetImpl` | Casi todo pasa por ahí, menos lo de la fila siguiente |
| C++ que se los salta | `std::fill`, `std::sort` y copias directas en `elements.cc` y `runtime-typedarray.cc` | Uno a uno. `reverse` y copiar entre tipos iguales valen sin tocar |
| Copias entre tipos | `CopyBetweenBackingStores` | Si cambia el tipo, por `GetImpl`/`SetImpl` |
| asm.js | Se traduce a WebAssembly, que es little-endian | Queda bien solo; hoy está mal [I] |
| API para Blink | `GetContents`, `CopyContents` entregan los bytes tal cual | Pasa a ser responsabilidad de Blink (WebGL, Web Audio, `ImageData`): bloque 5 |

**Coma flotante.** El 970 no tiene `lfdbrx`. Un `Float64` se lee con dos `lwbrx`, dos `stw` a la pila y un `lfd`. Eso cuesta un choque entre guardado y
carga que en el 970 es caro [I]. Es lo que más puede perder, y justo lo que usan los juegos y el sonido. En WebAssembly ya se paga hoy.

**Cómo se mide antes de decidir:** criba (8 bits, no debe cambiar) y bucles de 32 bits, `Float32` y `Float64`, con y sin la inversión.

**Interruptor propuesto:** `V8_TYPED_ARRAYS_LITTLE_ENDIAN`, que no dependa de PowerPC ni de 32 bits: sirve igual en la fase 2. Los atajos `lhbrx`/`lwbrx`
son «de PowerPC»; las dos mitades de 64 bits, «sin `ldbrx`».

**Pruebas:** cambiar el grupo de `d8-smoke.js` que exige big-endian por el contrario, y añadir la que hoy falta: escribir desde JavaScript y leer desde
WebAssembly la misma memoria, y al revés, con todos los tipos.

## 2. Nuestra V8 13.1.201.22

Probado en seco con `guiones/encaje.py`: cada parche sobre la 13.1.201.22 oficial, con lo anterior ya puesto [M]. Control: la serie 13.6 sobre su propia
fuente da 0 fallos.

| Serie | Trozos | No entran | De esos, abseil (no viene en ese paquete) | En conflicto |
|---|---|---|---|---|
| 13.6 (61 parches) | 428 | 172 | 12 | **160 (37 %)** |
| 12.4 (52 parches) | 218 | 90 | 15 | **75 (34 %)** |

**Ninguna de las dos encaja sola.** Los conflictos de la 13.6 están concentrados: 63 en `instruction-selector-ppc.cc`, 50 en `code-generator-ppc.cc` y 19 en
`macro-assembler-ppc.*`. Fuera de esos cuatro ficheros quedan 28, la mayoría triviales.

**Por qué**
- El **selector de instrucciones** de la 13.1 es una plantilla con dos versiones, la antigua y la de Turboshaft (`InstructionSelectorT<Adapter>`, 229 usos). El
  de la 13.6 solo tiene la segunda. El parche 0006 no entra: hay que reescribirlo a mano con esa forma.
- En la 13.1, Turboshaft para **WebAssembly** viene apagado (`turboshaft_wasm` = false) [V]. O se enciende y se prueba, o hay que rellenar también el selector antiguo con lo de la 12.4.
  **Es la duda principal.**
- El **generador** y el ensamblador de la 13.1 ya no tienen nada de 32 bits ni alternativas para procesadores antiguos [V]: igual que en la 13.6, hay que reponerlo todo, pero sobre un texto distinto.
  La serie 12.4 no ayuda ahí, porque en la 12.4 esa parte aún existía y sus parches la dan por puesta.
- Los de más riesgo, aunque son pocos: la tabla de saltos de WebAssembly (`jump-table-assembler.*`, `wasm-code-manager.*`) y `int64-lowering-reducer.h`. Un error ahí no se ve al compilar.

**Lo que sí se aprovecha:** la configuración de 32 bits (0004) y casi todo lo «de 10.5» entran sin tocar.

**Además:** el andamiaje de CMake (0000) es para la lista de ficheros de la 13.6; para la 13.1 hay que rehacerlo o usar GN con nuestra cadena, que es como la
compilará Blink al final. Y nuestra 13.1 lleva parches de FlyWeb (arreglos de seguridad portados) que en esta prueba no están.

**Lo que hay que decidir** (COORDINACIÓN y ARQUITECTURA): adaptar la 13.1, o poner la 13.6, que ya funciona, debajo de nuestro Blink. El plan prefería la primera porque
«no toca Blink». Con estos números la ventaja es menor de lo que parecía: 160 trozos en el código más delicado frente a adaptar la unión con Blink, que aquí no se ha medido.
Antes de elegir conviene medir también eso: cuántos errores da compilar nuestro Blink contra las cabeceras de la 13.6.
