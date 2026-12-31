# Los parches de PowerPC sobre la V8 de FlyWeb (13.6.233.10)

Paso 1 de `FlyWeb/docs/g5-plan.md` §6.8. **Solo fuentes: no se ha compilado nada.**

**Entran todos, en orden y desde un árbol limpio.** `git apply` no usa aproximación, y ninguno se rechaza:

| Capa | Parches | Retocados |
|---|---|---|
| FlyWeb (`patches/v8` de brave-core, rama `local/g5-base-136-v8`) | 258 | 0 |
| Port de PowerPC (powerpc-ports `ff1d2c3b`) | 62 | 1, en abseil |
| Nuestros de PowerPC (`PowerPC/v8/parches`) | 6 | 0 |
| Retoques de la unión (`parches/json-*` y `parches/ppc-*`) | 3 | nuevos |

## Repetirlo

```bash
PowerPC/v8/union-116/montar.sh <destino nuevo>
```

Con `D8=1` delante añade las bibliotecas para compilar un `d8` suelto. Tarda menos de un minuto. Se para si la V8 de partida no es la 13.6.233.10 limpia,
si un parche no entra o si no toca nada. En `registro.txt` quedan los desplazamientos y las huellas:

| | SHA-256 |
|---|---|
| `v8` | `0e1828c3031adb599425f2925a25e62101e111964cf1e6520f60b14aa06a0e3b` |
| `third_party/abseil-cpp` | `f3c2a10f589274309c78f4a99c91d1900fea1037140b062c42b4856359a7040b` |
| `v8` con `D8=1` | `79a986da3ce6b92fc914e3d0cfa5e765f317e489e7cdb695896584e97490ad73` |

La rama de brave-core no está subida: G5-BASE la guarda en un *bundle* (`PowerPC/base-116/README.md`, «Repetirlo»). Esos 258 parches ya llevan dentro
los de `base-116/parches/v8-union-136.patch`; no hay que aplicarlo aparte.

## Qué hubo que retocar y por qué

| Parche | Qué pasaba |
|---|---|
| `ppc-0001-calling-pc-…` | **No compilaría.** FlyWeb usa `kCallingPCOffset` en código común y solo la define para Intel y ARM |
| `ppc-0002-tabla-de-saltos-…` | **Compilaría y fallaría callado en WebAssembly.** El port se hizo sobre la V8 de Node, que trae dos correcciones de las tablas de saltos de PowerPC. La 13.6.233.10 no las tiene |
| `json-0001-claves-con-escapes` | Corrige las claves con escapes de `JSON.parse`, igual que V8 oficial. Vale para todas las arquitecturas. Prueba para `d8`: `pruebas/json-claves.js` |
| `abseil-116-0003-…` | El 0003 del port no entra en el abseil de Chromium 116, por una condición escrita de otra forma. La mitad ya estaba en ese abseil |

Los 0001 y 0002 del port también son de abseil. En Chromium está fuera de V8, y el guion los aplica allí sin cambios.

## La .10 frente a la .17

**No falta ningún arreglo de seguridad de la .17.** Entre las dos solo cambian 9 ficheros de `src`, y los nueve cambios ya están en los parches de FlyWeb:
ocho iguales y uno ampliado (`store-store-elimination`, con otro arreglo posterior).

**Pero hay arreglos que FlyWeb descartó por no afectar a Intel, y al G5 sí le afectan** (`FLYWEB-SECURITY.md`, FS.36). Tampoco los lleva el `d8` de ahora:

| Arreglo oficial | Por qué importa en el G5 |
|---|---|
| `7893ac23bc` (crbug 522126182) | Un contador de `Array.prototype.join` se desborda, solo en 32 bits |
| `c055ccbcde` y `faa4a23b32` (crbug 511218177) | Carrera en el recolector de Blink (cppgc) en procesadores con memoria de orden débil. El G5 lo es |
| El grupo «ARM/32-bit only» | FS.36 no los nombra. Hay que releerlos pensando en PowerPC |

No están metidos: no entran tal cual, y adaptarlos sin `d8` para probarlos sería a ciegas. Propuesta: en el paso 3, con sus pruebas.
**Antes de abrir webs de fuera en el G5 tienen que estar.**

## Cómo se comprobó

- **Dos montajes desde limpio dan la misma huella**, y con solo los 258 de FlyWeb el árbol es idéntico al que compiló G5-BASE.
- **Una fusión a tres bandas, hecha por otro camino, da lo mismo** en todos los ficheros menos los cuatro que cambian los retoques `json-*` y `ppc-*`.
- **Repaso a ojo** de los 18 ficheros que tocan a la vez FlyWeb y PowerPC, y de lo que FlyWeb cambió solo en Intel y ARM. La copia entre *typed arrays*
  de FlyWeb trabaja con bytes o con las funciones que ya invierten el orden, así que respeta el little-endian.
- **Cruce de nombres**: los parches de PowerPC no usan nada que exista en la V8 de Node y falte en la de FlyWeb.

Esto no ve los cambios de tipo ni de comportamiento. Los fallos que queden saldrán al compilar o al ejecutar.

## Para el paso 3 (`d8` con la cadena nueva)

- **Usar `D8=1`.** La 13.6 pide versiones de highway, fast_float y simdutf más nuevas que las de Chromium 116. `D8=1` pone las del `d8` que ya funciona en el G5.
- **Hash de cadenas:** el arnés de CMake activa SipHash, como Node; el `BUILD.gn` de FlyWeb usa rapidhash. El `d8` debería probar el de FlyWeb: `-DV8_USE_SIPHASH=OFF`.
- **Una opción que cambia resultados:** `exnref` está encendida en Node y apagada en FlyWeb. Al comparar listas de pruebas, igualarla.
- **Pruebas que cubren los retoques:** `pruebas/json-claves.js` (tiene que acabar en `BIEN 78`) y la batería de WebAssembly, sobre todo módulos grandes y `wasm-to-js`, que son los que saltan lejos y hacia atrás.
- `darwin-ppc32-0001` (`bool` de 4 bytes) puede quedarse: con `bool` de 1 byte no estorba.
