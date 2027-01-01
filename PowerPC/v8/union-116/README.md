# Los parches de PowerPC sobre la V8 de FlyWeb (13.6.233.10)

Pasos 1 y 3 de `FlyWeb/docs/g5-plan.md` §6.8. **El `d8` con esta V8 y la [cadena definitiva](../../cadena/) funciona en el G5**: resultados en
[«El `d8` en el G5»](#el-d8-en-el-g5).

**Entran todos, en orden y desde un árbol limpio.** `git apply` no usa aproximación, y ninguno se rechaza:

| Capa | Parches | Retocados |
|---|---|---|
| FlyWeb (`patches/v8` de brave-core, rama `local/g5-base-136-v8`) | 258 | 0 |
| Port de PowerPC (powerpc-ports `ff1d2c3b`) | 62 | 1, en abseil |
| Nuestros de PowerPC (`PowerPC/v8/parches`) | 6 | 0 |
| Retoques de la unión (`parches/{json,ppc,seguridad}-*`) | 6 | nuevos |

## Repetirlo

```bash
PowerPC/v8/union-116/montar.sh <destino nuevo>
```

Con `D8=1` delante añade las bibliotecas para compilar un `d8` suelto. Tarda menos de un minuto. Se para si la V8 de partida no es la 13.6.233.10 limpia,
si un parche no entra o si no toca nada. En `registro.txt` quedan los desplazamientos y las huellas:

| | SHA-256 |
|---|---|
| `v8` | `d7d310728c85167d5cdd4984e55d10dd74b6870028b19b358faaf58088b989a2` |
| `third_party/abseil-cpp` | `f3c2a10f589274309c78f4a99c91d1900fea1037140b062c42b4856359a7040b` |
| `v8` con `D8=1` | `49752d2cd078e2dcdec32a8a27576d6cd38ef8c30d9f3aa489e9d3b2a3a3615d` |

La rama de brave-core no está subida: G5-BASE la guarda en un *bundle* (`PowerPC/base-116/README.md`, «Repetirlo»). Esos 258 parches ya llevan dentro
los de `base-116/parches/v8-union-136.patch`; no hay que aplicarlo aparte.

## Qué hubo que retocar y por qué

| Parche | Qué pasaba |
|---|---|
| `ppc-0001-calling-pc-…` | **No compilaría.** FlyWeb usa `kCallingPCOffset` en código común y solo la define para Intel y ARM |
| `ppc-0002-tabla-de-saltos-…` | **Compilaría y fallaría callado en WebAssembly.** El port se hizo sobre la V8 de Node, que trae dos correcciones de las tablas de saltos de PowerPC. La 13.6.233.10 no las tiene |
| `json-0001-claves-con-escapes` | Corrige las claves con escapes de `JSON.parse`, igual que V8 oficial. Vale para todas las arquitecturas. Prueba para `d8`: `pruebas/json-claves.js` |
| `ppc-0003-vigila-jit` | Solo para pruebas y apagado. Con `V8_PPC_VIGILA_G4`, `d8` se para si el JIT genera una instrucción que un G4 no tiene; con `V8_PPC_VIGILA_CR`, si genera una que usa cr2, cr3 o cr4 |
| `seguridad-0001` y `-0002` | Los tres arreglos oficiales que sí afectan al G5, adaptados. Abajo |
| `abseil-116-0003-…` | El 0003 del port no entra en el abseil de Chromium 116, por una condición escrita de otra forma. La mitad ya estaba en ese abseil |

Los 0001 y 0002 del port también son de abseil. En Chromium está fuera de V8, y el guion los aplica allí sin cambios.

## La .10 frente a la .17

**No falta ningún arreglo de seguridad de la .17.** Entre las dos solo cambian 9 ficheros de `src`, y los nueve cambios ya están en los parches de FlyWeb:
ocho iguales y uno ampliado (`store-store-elimination`, con otro arreglo posterior).

**Pero hay arreglos que FlyWeb descartó por no afectar a Intel, y al G5 sí le afectan** (`FLYWEB-SECURITY.md`, FS.36). Los tres conocidos ya están:

| Arreglo oficial | Parche | Qué cambia respecto al oficial |
|---|---|---|
| `7893ac23bc` (crbug 522126182): `Array.prototype.join` cuenta mal los separadores en 32 bits | `seguridad-0001-array-join` | La 13.6 no tiene `FastArrayJoin`; basta la comprobación en `CycleProtectedArrayJoin`, por donde pasan todos |
| `c055ccbcde` y `faa4a23b32` (crbug 511218177): el marcador concurrente de cppgc puede encontrar otro objeto | `seguridad-0002-cppgc-orden-debil` | **En PowerPC, la barrera va detrás de la escritura** (abajo) |

**Por qué cambia el segundo.** Hay que impedir que se vea el puntero a un objeto antes que el bit que dice dónde empieza. V8 lo hizo primero con un
guardado `seq_cst` y luego con un `exchange` `acq_rel`. En PowerPC el primero es `sync; stb`, con la barrera delante, y el segundo acaba en `isync`, que
no ordena esa escritura con las siguientes para los demás procesadores. Nuestro parche pone `lwsync` detrás. En las demás arquitecturas queda como el oficial.

Medido en el G5 (dos 970) con [`pruebas/orden-debil.cc`](pruebas/orden-debil.cc), que usa el mapa de bits de V8:

| Forma de escribir | Pares de escrituras vistos al revés | ns por objeto creado |
|---|---|---|
| Sin ninguna barrera | 149 de 77 millones | — |
| `release` (sin arreglar) | 0 de 227 millones | 25 |
| `seq_cst` (`c055ccbcde`) | **2 de 204 millones** | — |
| `exchange` `acq_rel` (`faa4a23b32`) | 0 de 193 millones | 69 |
| `release` y barrera detrás (la nuestra) | 0 de 193 millones | 31 |

**Lo que no se ha conseguido: reproducir el fallo completo.** Ni sin el arreglo sale una cabecera equivocada en 2.700 millones de búsquedas. Queda probado
que el G5 cambia de orden las escrituras y que `seq_cst` no lo evita; lo demás se apoya en el modelo de memoria de PowerPC, no en un fallo visto.

El grupo «ARM/32-bit only» de FS.36 sigue sin releer: lo hace SEGURIDAD-PORTES. **Hasta entonces la lista no está cerrada.**

## Cómo se comprobó

- **Dos montajes desde limpio dan la misma huella**, y con solo los 258 de FlyWeb el árbol es idéntico al que compiló G5-BASE.
- **Una fusión a tres bandas, hecha por otro camino, da lo mismo** en todos los ficheros menos los que cambian los retoques. Hecha en el paso 1, antes de `seguridad-*` y `ppc-0003`.
- **Repaso a ojo** de los 18 ficheros que tocan a la vez FlyWeb y PowerPC, y de lo que FlyWeb cambió solo en Intel y ARM. La copia entre *typed arrays*
  de FlyWeb trabaja con bytes o con las funciones que ya invierten el orden, así que respeta el little-endian.
- **Cruce de nombres**: los parches de PowerPC no usan nada que exista en la V8 de Node y falte en la de FlyWeb.

Esto no ve los cambios de tipo ni de comportamiento. Los fallos que queden saldrán al compilar o al ejecutar.

## El `d8` en el G5

Todo recompilado con la cadena definitiva (`bool` de 1 byte): ICU, Abseil y V8. Los objetos de C++ de V8 y de ICU llevan la marca `l_flyweb_bool_1`.
Opciones: las de `guiones/v8.sh`, `-DV8_PPC_970=ON` y `-DV8_USE_SIPHASH=OFF`, para probar el hash de FlyWeb (rapidhash).

| Prueba | `d8` anterior (V8 de Node) | `d8` nuevo | Nuevo, para G4 |
|---|---|---|---|
| `json-claves.js`, en cuatro modos | — | **BIEN 78** | BIEN 78 |
| `join-separadores.js`, en cuatro modos | — | **BIEN 461** | BIEN 461 |
| `mjsunit` (7.285) | 6.987 bien | **6.988 bien** | 6.989 bien |
| WebAssembly oficial (345) | 257 bien | **259 bien** | 259 bien |
| Conversiones, índices altos, atómicos de WebAssembly, asm.js | Todas bien | Todas bien | Todas bien |
| `typed-arrays-le.js` | 22.203 de 22.223 | 21.818 de 21.818 | 21.818 de 21.818 |
| Perfilador (señales), 9 arranques | Bien | Bien | Bien |
| `test262` (94.913) | 92.221 bien | 92.225 bien, **igual que en Intel prueba a prueba** | No se ha pasado |
| Memoria: 60 min normales y 21 con recolecciones forzadas | 0 objetos mal | **0 mal de 152 millones**, sin crecer | No se ha pasado |
| `join-separadores.js -- largo`, el fallo de `7893ac23bc` | **Se cae** (señal 11, a los 369 s) | BIEN, en menos de 1 s | No se ha pasado |
| `mjsunit` con las comprobaciones internas de V8 (`d8-comp`) | — | **Ninguna salta**, menos en `verify-assert-false`, que la provoca adrede | No se ha pasado |

- **Ninguna prueba va peor por el cambio.** De las que antes iban y ahora no: `stack-traces-overflow` falla igual en Intel con esta V8, y
  `atomics64-stress` falla la mitad de las veces también con el `d8` anterior (80 de 150, y 73 el nuevo). Es la limitación ya escrita en el README de
  arriba: los atómicos de 64 bits usan un cerrojo y no son atómicos frente a los de 8, 16 y 32 sobre los mismos datos. Antes pasó por suerte.
- `typed-arrays-le.js` hace menos comprobaciones porque FlyWeb trae apagado `Float16Array`; los 20 fallos de antes eran de ahí.
- Las listas se pasan con `--experimental-wasm-exnref`, que Node trae encendida y FlyWeb no.

**Rapidez** ([`resultados/tiempos.txt`](resultados/tiempos.txt), tres pasadas con el G5 libre): igual que el anterior en 35 de 37 medidas. Cambian:

- «Objetos y texto»: de 217 a 249 ms. Los 30 ms salen de usar como clave un texto recién concatenado (`o["k"+i]`). El hash explica, como mucho,
  una parte pequeña: con SipHash se recuperan entre 5 y 9 ms. **El resto, sin explicar.**
- Leer un array normal de `double`: 5,3 ns en vez de 3,1; el anterior también da 5,3 en alguna pasada.

La variante para G4, medida en el G5, pierde donde ya se sabía: conversiones entre `double` y entero (unas tres veces más lentas), escribir `double` y
`float` en arrays (de dos a tres veces) y leer `Float32Array` (casi el doble). En lo demás va igual.

## La cadena sin cr2, cr3 ni cr4

La tabla de arriba es de la primera compilación. Después se recompiló todo (ICU, Abseil y V8) con la [cadena que no usa cr2-cr4](../../cadena/README.md), porque
Application Enhancer pisa cr2 en los programas con ventanas. **Los resultados en el G5 son los mismos, prueba a prueba**
([`resultados/cr-pruebas.txt`](resultados/cr-pruebas.txt)).

**No los usa nada nuestro:**

- **Lo compilado:** 0 de los 1.613 objetos de cada variante; con la cadena anterior eran 294. En el `d8` enlazado solo salen en cuatro funciones de
  `libgcc_eh` (23 usos), la excepción prevista.
- **El código interno de V8** (`embedded.S`): ninguno en 724.488 instrucciones. Sale idéntico byte a byte al de antes.
- **Lo que V8 genera al vuelo:** `d8` con `V8_PPC_VIGILA_CR` no se paró en `mksnapshot`, las pruebas propias, `mjsunit` ni WebAssembly oficial. **El detector
  sí salta cuando debe:** una copia que busca cr0-cr2 (`pruebas/control-vigila.sh`) se para en la primera comparación. Ese control solo prueba las
  comparaciones; los saltos, `mcrf`, `mtcrf` y las operaciones entre bits se probaron en la 7,1 con instrucciones escritas a mano.

| Prueba | 970 | G4 | Con vigilancia |
|---|---|---|---|
| `mjsunit` (7.285) | 6.989 bien | 6.989 bien | 6.989 bien |
| WebAssembly oficial (345) | 259 bien | 259 bien | 259 bien |
| Propias y perfilador | Todo bien, menos `d8-smoke --jitless` | Igual | Igual |

- La única que cambia es `atomics64-stress` en el 970, que es inestable: esta vez pasó.
- **`d8-smoke --jitless` da 93 de 98, y ya daba eso antes.** Sin JIT no existe WebAssembly, y las cinco que lo usan fallan con `WebAssembly is not defined`:
  `wasm-i32`, `wasm-i64-pairs`, `wasm-i64-memory`, `wasm-simd-reject` y `wasm-memory64`.
- Sin repetir: `test262`, memoria, `largo` y `d8-comp`.
- Enlazado con el `ld` anterior al arreglo de los acentos. No afecta: `d8` no lleva cadenas CFSTR.

**Rapidez** ([`resultados/cr-tiempos.txt`](resultados/cr-tiempos.txt), frente al `d8-970` de la primera compilación): igual, menos al escribir floats, que salió
hasta tres veces más lento. **No es la cadena:** depende de dónde caiga la pila, y al `d8` de antes le pasa lo mismo
([`resultados/posicion.txt`](resultados/posicion.txt)).

- Con `V8_PPC_970`, escribir un `Float32Array` o un `Float64Array` cuesta unos 13 ns por elemento en siete de cada ocho posiciones de la pila, y de 37 a 40
  en la otra. Dónde caiga el código no influye.
- Causa probable, **sin comprobar**: `ConvertIntToDoubleNoFPU64` pasa el entero por un hueco de 8 bytes en una pila alineada solo a 4. Una posición de
  cada ocho cruza una frontera de 32 bytes.
- **Sin arreglar.** Habría que alinear ese hueco a 8. En la variante para G4 esa posición es la más rápida (22 ns frente a 28): ahí, medir antes.

## Para el G4

**No se ha ejecutado en ningún G4: no hay.** Lo comprobado:

- `d8` sin `V8_PPC_970`. `mira-g4.sh` marca 8 instrucciones, pero mirado a mano **son datos**: tablas de saltos de GCC cuyos valores parecen `fctid` y `fcfid`.
- `mira-g4.sh` no ve lo que genera el JIT. Para eso está `V8_PPC_VIGILA_G4`: revisa cada instrucción que V8 emite. En `mksnapshot`, las pruebas propias,
  `mjsunit` y WebAssembly oficial **no saltó ni una vez**, y los resultados son los mismos.

## Repetir el `d8`

Con `G5V8` en una carpeta vacía, `guiones` enlazado y `node` con la fuente de Node 24.22.3 (`preparar.sh`, en la carpeta principal):

```bash
D8=1 union-116/montar.sh $G5V8/src
```

Después, `icu.sh`, `gemelos.sh` y `V8_EXTRA="-DV8_PPC_970=ON -DV8_USE_SIPHASH=OFF" O=obra/v8-970 v8.sh d8`, con una parada por `mksnapshot` como siempre. El
lote de pruebas lo lleva `pruebas/orden-union.sh`; el medidor de la carrera, `pruebas/orden-debil.sh`; la copia de control del detector, `pruebas/control-vigila.sh`.

- Brave mete código en V8 desde `chromium_src` (`builtins`, `compiler`, `isolate`, `api`). **El `d8` no lo lleva**: `montar.sh` deja vacía la única macro que
  hace falta. Se probará con FlyWeb.
- El `d8` usa las bibliotecas de Node, no las de Chromium 116.
