# FlyWeb en el Power Mac G5: plan por bloques (ARQUITECTURA, 29-12-2026)

**Aprobado por Titín el 30-12-2026**, con una segunda fase en 64 bits (§6.1). Lo decidido, en §9.

**Objetivo, fijado por Titín el 31-12-2026: poder trabajar desde el G5 con las webs modernas, con la última FlyWeb.** Claude y Gmail son obligatorias,
junto a las suyas. La 1.15.2 es solo el primer escalón: se sube de versión hasta la 3.x (§6.4). No hace falta ir a la par de Intel, pero sí llegar a
una versión lo bastante moderna para que no falle nada. Que se pinten bien se comprueba en §6.3; que Claude y Gmail se puedan usar, en §6.5.
Aurora y PowerFox son referencias; su velocidad no es la meta.

Encargo de Titín: llevar FlyWeb al G5 con Leopard, por bloques y con un equipo. La decisión está tomada; aquí va el cómo.
Sustituye la conclusión de [`g5-viabilidad.md`](g5-viabilidad.md) (20-10), que descartaba portar un motor. La máquina está
descrita en [`PowerPC/docs/entorno.md`](../../PowerPC/docs/entorno.md).

**Cómo leerlo.** [V] = visto en el código o la documentación de origen, sin ejecutarlo. [I] = deducción mía. Lo que no lleva
marca es propuesta. [M] = medido por codeG5 en el G5 el 30-12-2026 (§4.1).

## 1. Resumen

1. **Se parte de nuestro FlyWeb 1.15.2 y se llega a la 3.x**, pasando por la 2.5.0 (§6.4). La 1.15.2 tiene base Chromium 116 y el motor web al
   nivel de Chrome 131: más moderna que Aurora (117), y su base no obliga a usar Rust. **Con ella se aprende a traducir; no es el final.**
2. **Fase 1 en 32 bits (`ppc`); fase 2 en 64 (`ppc64`)**, después del bloque 5. Empezar por 32 cambia lo que decía la nota de arranque. El motivo: ya existe un V8
   moderno con JIT para Darwin PowerPC, público, con licencia BSD y probado en un G5 según su autor, y es de 32 bits. También
   son de 32 bits el LLVM y el Rust modernos para Leopard.
3. **El bloque 2 (V8) sigue siendo el que decide**, pero ya no parte de cero.
4. **Para empezar bastan dos agentes:** codeG5, que ya existe, y uno nuevo para la cadena de compilación.
5. **Lo medido el 30-12 no obliga a cambiar el orden.** El JIT es posible en 32 bits, y Aurora demuestra que un Chromium moderno anda en
   esta máquina. Añade un trabajo que no estaba en el plan: el orden de bytes (§4.1).
6. **Rust es obligatorio para pasar del primer escalón.** Conviene empezar ya con una prueba pequeña: dice pronto si la escalera se puede subir (§6.4).
7. **No hay fecha.** No tenemos ninguna medida nuestra de un porte así. La primera estimación honrada saldrá al cerrar el
   bloque 2.

**Decisiones de Titín:** §9.

## 2. Motor y versión de partida

| Opción | A favor | En contra | Veredicto |
|---|---|---|---|
| **FlyWeb 1.15.2** (`nube/motor-131-anchor-f16`: base 116.0.5845.188, Blink de nivel 131, V8 13.1.201.22) | Nuestro; nivel web 131; arreglos de seguridad hasta el 21-10-2026; Rust apagado en Mac | Su V8 no trae PowerPC de 32 bits | **Primer escalón, con la V8 13.6** en lugar de la 13.1 (§6.0) |
| FlyWeb 1.13 (nivel 129, V8 12.9) | Su V8 aún trae `ppc` de 32 bits de origen | Dos niveles web menos | **Reserva**, si la V8 13.6 no entra bajo nuestro Blink |
| **FlyWeb 2.5.0** (`local/250-arreglos`: base 128, nivel 136, V8 13.6.233.10) | La misma serie de V8 que ya corre en el G5 | Rust obligatorio | **Segundo escalón** (§6.4) |
| **FlyWeb 3.x** (base 156, V8 15.6) | Nuestro motor vigente, el que recibe la seguridad y el que Claude y Gmail esperan | Mucho Rust, V8 nueva, y un sistema mucho más moderno que el 10.5: es trabajo, con su bloque y su orden | **Meta** (§6.4) |
| Chromium 117 limpio, como Aurora | Existe un caso que dice funcionar | Sin su código no ahorra nada, y es más viejo que lo nuestro | No |
| WebKit de runlevel5 (`ppc64-be`) | JIT y WebAssembly big-endian, activo en octubre | Es WebKitGTK para Linux de 64 bits: falta toda la parte de Mac. No sería FlyWeb | Consulta |
| Firefox de runlevel5 | JIT para el 970 y dibujo big-endian | Linux de 64 bits; Gecko moderno exige mucho Rust | Consulta, sobre todo AltiVec y colores |

**Rust**
- Chromium 116 lo tiene **apagado en Mac**: `enable_rust` lleva `!is_mac` en `build/config/rust.gni` [V]. Es obligatorio desde
  la 121, según el anuncio a los empaquetadores (leído solo como resultado de búsqueda).
- brave-core 1.57.64 usa una cadena propia (`third_party/rust-toolchain`) [V]. **No he encontrado qué versión exacta de Rust
  lleva.** Queda para el bloque R.
- **Ya no es motivo para descartar una base**: es el bloque R, y sin él no se pasa del primer escalón (§6.4).
- De sus componentes en Rust, la 1.15.2 necesita el bloqueador (`adblock` 0.7). Los de Wallet, Rewards, News, P3A y VPN no entran.

**Los parches de electron-ppc64** son solo para Linux little-endian y POWER8 [V]. No resuelven el orden de bytes, y el 970 no
tiene VSX. Sirven como lista de los ficheros que hay que tocar: crashpad, libvpx, libaom, FFmpeg, BoringSSL y WebRTC.

## 3. Lo que ya existe y cambia el plan

**[`macos-powerpc/powerpc-ports`](https://github.com/macos-powerpc/powerpc-ports)** (BSD de 3 cláusulas, activo a diario) [V]:

| Pieza | Qué trae | Para qué nos sirve |
|---|---|---|
| `lang/v8-12.4`, `v8-13.6`, `v8-14.6` | V8 para Darwin `ppc` de 32 bits con TurboFan y WebAssembly: 53, 62 y 72 parches. Los comentarios llaman a las series 12.4 y 13.6 «validadas en G5» | Bloque 2: nuestra 13.1 cae entre las dos |
| `graphics/skia` (148) | Colores big-endian, CoreText de 10.5 y arreglos para el OpenGL de 10.5.8 | Bloque 4 |
| `graphics/angle` | Sin Metal, con CGL y arreglos big-endian. Avisa de que en 10.5 está sin probar | Bloque 4 |
| `devel/boringssl`, `abseil`, `icu`, `multimedia/ffmpeg8`, `libvpx`, `dav1d` | Versiones recientes | Bloques 3 y 6 |

Sus límites, dichos por el autor en los propios ficheros [V]:
- Liftoff está apagado (todo el WebAssembly pasa por TurboFan), no hay SIMD de WebAssembly y fallan algunos atómicos con hilos.
- Maglev en 32 bits está «derivado estáticamente» y apagado hasta probarlo en una máquina real.
- El objetivo del proyecto es 10.6; el soporte de 10.5 está en desuso, «aunque debería funcionar».
- Se compila en el propio PowerPC y con GCC, no en cruzado.

**[`cmstuberg/llvm-darwin-ppc`](https://github.com/cmstuberg/llvm-darwin-ppc)** (Apache 2.0 con la excepción de LLVM): clang 22 y 23
como compilador cruzado desde un Mac actual para 10.5, con C++20, AltiVec y `-arch ppc970`. **Rechaza ppc64 a propósito** y no
trae enlazador para el Mac moderno. Del mismo autor, **`rust-darwin-ppc`**: Rust 1.94 y 1.100, también de 32 bits y probado en
un G5 [V: documentación].

### Por qué se empieza en 32 bits

| | 32 bits (`ppc`) | 64 bits (`ppc64`) |
|---|---|---|
| V8 | Port público, con JIT | IBM lo mantiene para AIX; falta Darwin. Desde la 13.0 da por hecho un POWER8 como mínimo: hay que reponer lo del 970 (§6.1) |
| Compilador | LLVM 22/23 cruzado y GCC 15 | Solo GCC, y sin probar en cruzado |
| Rust | Hay | No hemos encontrado |
| Sistema | Es como ya compilamos nuestras utilidades | Cocoa necesita nuestra `libsqlite3` |
| Memoria | **Máximo 4 GB por proceso** | Sin ese techo |
| Objective-C | **Entorno antiguo**: las clases hay que escribirlas de otra forma | Entorno moderno |

Los dos puntos débiles son asumibles [I]: con varios procesos, los 14 GB del G5 (dato de codeG5) se reparten; Chromium 116 aún se publicaba para
Windows de 32 bits, así que Blink y V8 admiten ese tamaño; y la capa Cocoa la escribimos mínima.

**Los 64 bits son la fase 2** (§6.1), prevista tras el bloque 5. Se adelanta si ese bloque demuestra que las webs de la batería no
caben en el espacio de un proceso de 32 bits.

## 4. Aurora

- **No hemos encontrado su código, ni parches, ni licencia.** Busqué en la web y en GitHub, y el artículo de Low End Mac no lo
  menciona. Quedan sin leer los hilos de Reddit y MacRumors, que rechazan la lectura automática: los puede abrir Titín.
- El autor aparece como u/ButtonClean9403. **Es de 64 bits** [M]: Chromium 117.0.5938.149 con V8 11.7.54.
- Se descarga de `powerpc-ports.org`, la web del proyecto `powerpc-ports`. Ese es el sitio donde preguntar por su autor.
- Dice llevar Maglev. El V8 de Chromium 117 no lo tenía para PowerPC [V], así que lo escribió o lo trajo de una versión posterior.
- Sin licencia no se copia ni se desmonta nada. Sirve para comparar, y para preguntar.

**Borrador para el autor** (lo manda Titín, si quiere, y firma como «lamosquita»):

> Hi! We maintain FlyWeb, an open-source Chromium/Brave fork for old Macs, and we want to bring it to the G5 on Leopard.
> Aurora is impressive work. A few questions, if you don't mind:
> 1. Is the source, or a patch set, available or planned? Under which licence?
> 2. Which compiler, linker and SDK do you use? Do you build on the G5 or cross-compile?
> 3. Did you start from V8's AIX/ppc64 port? Did you write the Maglev backend yourself?
> 4. Is it multi-process? Is there any sandbox?
> 5. What was the hardest part, and what would you do differently?
> We would gladly share our patches and credit your work.

**También conviene escribir a los autores de `powerpc-ports` y `llvm-darwin-ppc`**: publican su trabajo con licencia libre y
es probable que ya sepan qué falla en 10.5. Preguntas: qué pruebas pasa su V8 13.6 en un G5 con 10.5.8, si la han compilado con
clang y si alguien ha enlazado para PowerPC desde un Mac moderno.

### 4.1. Lo medido en el G5 y lo que cambia

Medido por codeG5 el 30-12, una sola pasada de cada cosa. Sus notas y salidas completas están fuera del repositorio.

| Medida | 32 bits | 64 bits | Qué cambia |
|---|---|---|---|
| Memoria ejecutable y reescribible | Sí | Sí | **El JIT es posible.** Se usa la vía simple (RWX) |
| Parchear, limpiar la caché y llamar | 462 ns | 462 ns | V8 debe parchear por lotes, no de una en una |
| Ejecutar memoria sin permiso | **Lo permite** | No | En 32 bits, los datos también se pueden ejecutar: menos seguro. Punto a favor de la fase 2 |
| Espacio total por proceso, con Cocoa, WebKit, QuickTime y OpenGL | 3246 MB | Más de 8 GB | El techo real no es 4 GB, sino unos 3,2 |
| Trozo seguido mayor, igual / programa vacío | **1098 / 2300 MB** | Más de 8 GB | Límite para WebAssembly y búferes grandes. El proceso de página no debe cargar QuickTime, WebKit ni OpenGL |
| Atómico de 64 bits del sistema | El SDK no lo declara | Sí | En 32 bits, por `libatomic` |

**La reserva de memoria de Aurora no nos afecta en 32 bits.** Casi todos sus procesos de página reservan unos 2,3 GB de direcciones. En V8, la zona
de código reservada solo es obligatoria en 64 bits; en 32 vale 0 [V: `globals.h` de la 13.1 y la 13.6]. Falta confirmarlo en Blink.

**Orden de bytes: trabajo nuevo en los bloques 2, 4 y 5.** Los dos navegadores que funcionan en el G5 enseñan a JavaScript los
números con el byte bajo primero (little-endian), como un PC. El V8 público hace lo contrario **a propósito**: su prueba
`d8-smoke.js` lo exige [V]. El estándar permite las dos cosas, pero muchas webs dan por hecho la del PC. Hay que:
1. Hacer que los *typed arrays* de V8 guarden en ese orden: intérprete, TurboFan, `Atomics` y las funciones en C++. V8 ya
   tiene para PowerPC cargas y guardados que invierten bytes [V]; en el 970, los de 64 bits se hacen en dos mitades.
2. Revisar en Blink todo lo que lee esos datos desde C++: WebGL, Web Audio, y los mensajes entre páginas y *workers*.
3. Cambiar esa prueba de `d8-smoke.js` por la contraria y añadir las nuestras.

**Gráfica** (GeForce 6600 LE, 128 MB; igual en 32 y 64 bits): OpenGL **2.0** y GLSL 1.20, texturas de hasta 4096.
- A 2560×1440, pintar una capa opaca cuesta 16,2 ms; una con mezcla, 24,6; subir la página entera y pintarla, 33,5. Para 60
  fotogramas por segundo hay 16,7 ms.
- **Diseño del bloque 4:** la página se dibuja por software, a trozos; solo se sube lo que cambia; y una sola capa opaca siempre que se
  pueda. **Nunca leer de la tarjeta:** a 40 MB/s, una pantalla entera tarda más de un tercio de segundo.
- WebGL 1 es posible con ANGLE, pero el mapa de Google fue a 0,4 fotogramas por segundo en Aurora, y su proceso gráfico se cayó una vez. No es objetivo.

**Los otros dos navegadores, como referencia (no como meta)**

| | Aurora (64 bits) | PowerFox Classic 26.4.1 (32 bits) |
|---|---|---|
| Batería de 20 webs | **18**; las otras dos son defensas contra robots | 17 |
| WebAssembly / WebGL | Sí / solo WebGL 1 | No / no |
| Memoria tras la batería | Unos 2,2 GB en 16 procesos (cuenta dos veces lo compartido) | 740 MB en uno |
| Bucle de enteros / coma flotante | 1503 / 127 ms | 7894 / 1820 ms |
| `fib(30)` / objetos y texto | 86 / 362 ms | 68 / 462 ms |
| WebAssembly, 20 M vueltas | 318 ms | — |
| YouTube | 640×360 a unos 30 fotogramas por segundo | Sin probar |
| Speedometer 2.1 / 3.1 (31-12, una pasada) | 11,5 ± 1,1 / 0,466 ± 0,052 | 4,37 ± 0,11 / 0,348 ± 0,0095 |

Speedometer es un dato, no una meta. «Batería: 18» quiere decir que cargan y sale su texto; en Aurora, además, las capturas se repasaron y se ven bien.

**Lectura honrada:** Aurora pinta bien casi todo lo que se le ha puesto delante. Lo que FlyWeb añade es código abierto, un motor más nuevo (131 frente
a 117), más arreglos de seguridad y bloqueador propio.

**32 o 64 primero:** Aurora demuestra que los 64 bits funcionan en este sistema, pero no nos ahorra trabajo sin su código. El V8, el
LLVM y el Rust que sí podemos usar siguen siendo de 32. **Mantengo el orden decidido.**

## 5. Cadena de compilación en la 7,1

`powerpc-apple-darwin9`, y no `powerpc64`, por lo dicho en §3.

| Eslabón | Propuesta | Estado |
|---|---|---|
| SDK | `MacOSX10.5.sdk` del Xcode 3.1.4 del G5. No va al repositorio, que es público | **Ya está en la 7,1** (208 MB). CoreText está dentro de `ApplicationServices` |
| Compilador C/C++ | clang 23 de `llvm-darwin-ppc` | Seguro según su autor; aquí sin probar |
| Segundo compilador | GCC 15 cruzado, de la rama de Iain Sandoe | **Dudoso.** Su README dice que debería valer para PowerPC, pero que ahí no está probado. Hace falta: el V8 público está probado con GCC, y la fase 2 depende de él |
| Biblioteca de C++ | libstdc++ de GCC 15 (GPL con excepción: se puede distribuir) | **Dudoso**: Chromium usa su propia libc++; hay que apagarla |
| **Enlazador** | `ld64` y `cctools` con PowerPC, compilados para la 7,1 (`iains/darwin-xtools` o los de powerpc-ports) | **El más dudoso.** El autor del LLVM dice que no existe para macOS moderno y enlaza en el PowerPC |
| Saltos largos | Un salto de PowerPC alcanza ±32 MB y Blink ocupa más. El enlazador tiene que insertar puentes | **Dudoso**: se prueba en el bloque 1 con un binario grande de mentira |
| Objective-C | clang o GCC con el entorno antiguo de 32 bits | **Dudoso**: la documentación que he leído no lo menciona |
| Bloques y `libdispatch` | No existen en 10.5. Se sustituyen por hilos | Conocido: la versión de 10.5 de Skia ya lo hace |
| Variables por hilo | Emuladas | Seguro según su autor; más lento. El gcc-4.2 del G5 no las tiene en ninguna arquitectura [M] |
| **Snapshot de V8** | **No se puede generar en la 7,1**: V8 no lo admite para big-endian y exige ejecutar `mksnapshot` en la máquina de destino [V: `gni/snapshot_toolchain.gni`] | Paso obligado por el G5 en cada cambio de V8: se manda el programa, se ejecuta y se recoge el resultado |

La norma de no compilar en el G5 se cumple: allí solo se **ejecuta** `mksnapshot`. Si el enlazador falla en la 7,1, las salidas
son, por orden: enlazar en el PC con Ubuntu, y después en el G5. Esta última no aguantará Blink entero [I]: un enlazador de 32
bits tampoco pasa de 4 GB.

## 6. Los bloques, corregidos (fase 1, 32 bits)

| Bloque | Qué entra | Depende de | Se cierra cuando | Se para si |
|---|---|---|---|---|
| **0. Medir** | Batería de 20 webs, TLS y OpenGL en el G5 con el navegador actual y PowerFox. También Aurora, con las condiciones de §9 | G5 encendido | **Hecho** (§4.1) | Nunca: no bloquea a los demás |
| **1. Cadena** | SDK, clang, GCC, libstdc++ y enlazador en la 7,1 | — | Corren en el G5, compilados **y enlazados** en la 7,1: C++20 con excepciones e hilos; una ventana Cocoa; un binario de más de 64 MB de código con saltos de punta a punta | Ni la 7,1 ni Ubuntu consiguen enlazar el binario grande |
| **2. V8** | La 13.6 pública, para probar la cadena (**hecho**), y sobre ella lo que falta (§6.0) | 1 | `d8` supera en el G5 `mjsunit` y las pruebas de WebAssembly, con lista cerrada de fallos admitidos. Con JIT es claramente más rápida que sin él. Los *typed arrays* salen en little-endian | **Decide el proyecto.** Si la 13.6 falla con los dos compiladores, o el JIT no es fiable, se para y se cuenta |
| **3. Base y red** | `base/`, PartitionAlloc, Mojo, BoringSSL, ICU, `net/` en 10.5 | 1 | `base_unittests` con lista de fallos conocida y una página bajada por HTTPS con TLS 1.3 | Mojo no funciona entre dos procesos en 10.5: se replantea con uno solo |
| **4. Dibujo** | Skia por software, a trozos, y la composición con OpenGL 2.0, sola o con ANGLE | 1 | La prueba de dibujo de §6.3, igual que la referencia de la 7,1 dentro de la tolerancia, con los colores bien. Medida a pantalla completa, 2560×1440 | OpenGL no va: se sigue por software. Si ni así se desplaza con soltura, se cuenta |
| **5. Blink** | `content_shell` 1.15.2, un proceso y luego varios | 2, 3 y 4 | **Las webs modernas se ven y funcionan como en FlyWeb 1.15.2 en Intel**, comparando capturas (§6.3). Primero las de Titín; después, webs modernas que Aurora o PowerFox pinten mal. **Claude y Gmail se prueban y se apunta lo que falle** (§6.5): aquí no cierran el bloque; en la 3.x, sí | No se pintan bien y no hay arreglo a la vista, o va tan lento que no se puede usar. Si lo que falla es el espacio por proceso (unos 3,2 GB), se adelanta la fase 2 |
| **R. Rust** | Cuatro pasos (§6.4): «hola» unido a C++, el bloqueador, y las piezas de las bases 128 y 156 | 1 | R1 y R2 para el bloque 6; R3 para la 2.5.0; R4 para la 3.x | **Obligatorio.** No frena el bloque 5. Si R1 no sale, se avisa enseguida: sin Rust no se pasa de la base 120 |
| **6. FlyWeb** | Interfaz, brave-core, vídeo y sonido, actualizaciones | 5 y R2 | FlyWeb 1.15.2 arranca, navega con bloqueador y reproduce vídeo a 360p | Según lo medido |
| **7. Escalón 2.5.0** | Base 128 con la misma V8 | 5 y R3 | §6.4 | Se salta si se cumple lo que dice §6.4 |
| **8. Escalón 3.x** | Base 156 con V8 15.6: la meta | 7 y R4 | **Claude y Gmail se pueden usar para trabajar** (§6.5), además de lo de §6.3 | Lo decide Titín con lo medido delante |

**Cambios respecto a la nota:** el bloque 1 exige enlazar algo grande, porque es donde puede romperse todo; el 2 empieza por un
port ajeno sin tocar, para no confundir fallos de la cadena con fallos nuestros; Rust sale del bloque 6 porque puede
adelantarse y porque lo necesitan los escalones siguientes.

**En paralelo:** el 0 con el 1. Cerrado el 1, pueden avanzar a la vez 2, 3, 4 y R. Hay dos cuellos de botella:
una compilación a la vez en la 7,1, compartida con LOCAL, y una sesión SSH a la vez en el G5. Por eso recomiendo abrir primero solo
el 2, que es el que decide, y no gastar en 3, 4 y R hasta que `d8` corra con JIT. **Eso ya se cumple: R1 puede empezar** (§6.4).

### 6.0. Bloque 2: qué se ha cumplido y con qué V8 se sigue (30-12-2026)

Resultados: [`PowerPC/v8/README.md`](../../PowerPC/v8/README.md). Diseño:
[`estudio-little-endian-y-13.1.md`](../../PowerPC/v8/docs/estudio-little-endian-y-13.1.md).

**Se sigue adelante. El bloque no está cerrado.** Lo que podía parar el proyecto era que no hubiera un JIT que funcionase en 32 bits, y lo
hay: es mucho más rápido que sin él y del orden de Aurora. Pero su fiabilidad está probada a medias.

**Para cerrarlo falta:**
1. *Typed arrays* en little-endian, con pruebas cruzadas entre JavaScript y WebAssembly.
2. Que ninguna web pueda cerrar el proceso con los atómicos de WebAssembly. JSPI, apagado.
3. **Un segundo `d8` de comprobación**, con `verify-heap`, `slow-asserts` y `debug-code`. De las 190 pruebas que «piden opciones que no lleva»,
   70 son de Maglev y dan igual, pero **88 piden esas tres** y vigilan justo el recolector y el JIT. No han corrido.
4. Repasar todos los `bool` de C++ que lee el código generado: ya han salido dos tandas de fallos callados por sus 4 bytes.
5. test262 comparado con la misma V8 en la 7,1, la batería oficial de WebAssembly repetida y una prueba larga de memoria.
6. Saber por qué `atomics-stress` no acaba: lento o bloqueado no es lo mismo.

No bloquean: SIMD, JSON más lento con JIT, `--prof`, los desnormales ni `wasm-to-js-tierup`.

**V8 13.6, no 13.1.** Tres motivos:
- **Ya funciona en el G5.** En la 13.1 chocan 160 trozos, los peores en el selector y el generador, donde un error no se ve al compilar.
- **La unión con Blink ya la hicimos** en la 2.x, sobre la base 128. De la 13.1 a la 13.6, brave-core solo tocó unos 12 ficheros fuera de V8:

  | Paso | Commit | Fuera de V8 |
  |---|---|---|
  | 13.2 | `d10597e6eec` | `thread_state.cc` y `main_thread_scheduler_impl.cc` |
  | 13.4 | `ab0e1d27ab9`, `fa6ccf3c763` | simdutf, fast_float y dos IDL de WebGL (**se caía al ejecutar**, no al compilar) |
  | 13.5 | `7df1ac0a94d` | Nada en Blink; un parche de V8 porque el Perfetto antiguo no tiene `NamedTrack` |
  | 13.6 | `670f8fa1`, `8bec0800e4` | `CppHeap` al crear el isolate: 8 ficheros de gin y Blink. El segundo arregla la caída de los *workers* |

- **Lleva más arreglos nuestros:** `local/250-arreglos` tiene 195 parches de V8, sin contar pruebas, y la 1.15.2, 63. Parte son de Maglev, que aquí no se usa.

**Quién la mantiene, sin adornos:** ninguna de las dos recibe ya arreglos nuestros. Node 24 publica versiones con la 13.6 hasta abril de 2028, pero
arregla lo que importa a Node, no todo lo que importa a un navegador. SEGURIDAD-PORTES tendría que revisar lo posterior a la 2.5.0.
La versión declarada a las webs sigue siendo la 131.

**Lo que falta medir es la base 116**, más antigua que la 128. Se mide en la 7,1, **para Intel y sin el G5**:
- **No con `-fsyntax-only` en `bindings/` y `platform/`:** se dejaría fuera gin, *workers*, WebGL y el inspector, pide igualmente generar el código
  intermedio, y no vería las caídas al ejecutar, y dos de los problemas de la tabla fueron de esos.
- **Sí `content_shell` para Intel:** la 1.15.2, con la V8, los parches de V8 y los commits de la tabla. Primera pasada con `-k 0` para contar errores;
  después, arreglar, enlazar y abrir páginas con WebGL, *workers* y WebAssembly.
- **Hace falta:** el árbol de la 116 con nuestro brave-core y su clang. El SDK 13.3 ya está en la 7,1. Descarga: el paquete oficial de Chromium
  116 son 1,5 GB comprimidos; con `gclient` es más. Ocupa 100–150 GB con la compilación (`CLAUDE.md`), y hay 467 GiB libres.
- **No se tira:** ese árbol es el de los bloques 3 y 5.
- **Se vuelve a hablar si** aparece un cambio de fondo en Blink que no esté en la tabla. Entonces se compara con adaptar la 13.1.

**Interruptor `V8_TYPED_ARRAYS_LITTLE_ENDIAN`: aprobado**, independiente de PowerPC y de 32 bits. Al estudio se le añade:
- **Todo o nada.** Con unas capas invertidas y otras no, los datos salen mal sin avisar. No se entrega a medias.
- Orden: pruebas; después intérprete y C++ con `--no-opt` en verde; después TurboFan; y al final `Atomics`.
- En C++, comprobar también `includes`, `indexOf`, `Float16Array` y las copias desde *arrays* normales.
- Los atómicos de 64 bits de JavaScript y de WebAssembly tienen que usar **el mismo mecanismo**: si uno va con cerrojo y el otro no, dejan de ser atómicos entre sí.

**`fctidz` y `fcfid`: después de los *typed arrays*,** con interruptor `V8_PPC_970` apagado por defecto. Solo usan registros de coma flotante, así que valen en
32 bits. Lo prometedor es `fctidz`, que evita la rutina aparte. `fcfid` ganará menos: el dato pasa por memoria igual [I]. Antes de tocar V8, una prueba
pequeña en C, que sirve también para la lectura de `Float64` invertido, porque el coste es el mismo: guardar en dos mitades y cargar entero.

### 6.1. Fase 2: 64 bits

Va **después del bloque 5**, sobre el primer escalón (cómo encaja con los demás, en §6.4), cuando haya algo que funcione con qué comparar. El objetivo que pone Titín es ganar rendimiento y memoria.

**Qué falta**

| Pieza | Situación | Trabajo |
|---|---|---|
| **V8 para Darwin `ppc64`** | El código de 64 bits existe para Linux y AIX. No hemos encontrado ningún port público para Darwin | Unir ese código con la parte de Darwin de los parches de 32 bits, y adaptar a Darwin las convenciones de llamada de 64 bits |
| **Lo del 970 en ese V8** | La 13.6, como la 13.1, da por hecho un POWER8. Un ejemplo: limpia la caché de instrucciones con una sola `icbi`, y en el G5 hay que ir línea a línea [V: `cpu-ppc.cc` y parche 0014] | Reponer las alternativas que tenía la 12.9. Los parches de 32 bits ya marcan muchos de los sitios |
| **Compilador** | `llvm-darwin-ppc` rechaza `ppc64`. GCC sí: `powerpc-ports` publica paquetes `ppc64` para Leopard en G5, según su web. Sin probar en cruzado | GCC para todo, o reponer `ppc64` en el LLVM. Blink con GCC es la parte más incierta [I] |
| **Rust** | Ninguno para Darwin `ppc64`: el de cmstuberg es de 32 bits | El bloqueador, por la vía Rust → WebAssembly → C, que solo pide un compilador de C |
| **Sistema** | Cocoa en 64 bits ya arranca en nuestro G5, gracias a nuestra `libsqlite3`. OpenGL, igual que en 32. Faltan QuickTime y QTKit, y Quartz no carga [M] | Vídeo con FFmpeg, sin QuickTime. En otro Sorbet sin ese arreglo, FlyWeb de 64 bits no arrancaría |

**Qué se reaprovecha:** SDK (ya trae `ppc64`), enlazador si se compila con las dos arquitecturas, arreglos de 10.5 en `base/`, red y
Mojo, orden de bytes en Skia y Blink, AltiVec, interfaz y baterías de pruebas. **No se reaprovecha:** la parte de V8 propia de
32 bits, el Rust, el snapshot (hay que generar otro) ni las clases de Objective-C escritas para el entorno antiguo.

**Qué se ganaría** (todo [I] hasta medirlo)

| | A favor de 64 | En contra o igual |
|---|---|---|
| **Memoria** | Desaparece el techo por proceso (unos 3,2 GB medidos): importa en webs enormes | **Cada pestaña gastará más, no menos**: los punteros ocupan el doble. V8 los puede comprimir en `ppc64` [V: `BUILD.gn`], sin probar en Darwin; Blink, en general, no |
| **Velocidad** | Enteros de 64 bits en una instrucción: `BigInt`, WebAssembly con `i64`, cifrado | En PowerPC, pasar a 64 bits **no da más registros**, al revés que en Intel. Los punteros dobles llenan antes la caché. El código normal puede ir igual o algo más lento |
| **Seguridad** | El G5 impide ejecutar datos en 64 bits, y en 32 no [M]. Hay sitio para una jaula de 4 GB [M] | El aislamiento interno de V8 pide mucho más espacio que esa jaula: sin comprobar |

**Parte de la velocidad del G5 no necesita 64 bits.** El V8 público evita la raíz cuadrada y las conversiones del 970 para servir
también en G4 [V: parches 0030 y 0031]. Reponerlas en una versión de 32 bits solo para G5 es un trabajo pequeño: se prueba al
final del bloque 2 y se mide.

**Pasos, del más barato al más caro**
1. **`d8` de 64 bits**, con la misma V8 que la fase 1. Se comparan en el G5 velocidad y memoria contra la de 32 bits.
2. **Decisión con esos números**, más la memoria por proceso medida en el bloque 5. Si no gana en velocidad y ninguna web de la batería
   se acerca al techo, recomendaré quedarse en 32, salvo que pese más la seguridad.
3. **`content_shell` de 64 bits** y la misma batería.
4. **FlyWeb de 64 bits**, solo si el paso 3 mejora a la fase 1.

Aurora ya da una pista: un Chromium de 64 bits gasta unos 2,2 GB tras la batería, y el G5 tiene 14.

**Qué cuidar desde ya para no cerrar la puerta:** separar en los parches lo que es «de 32 bits» de lo que es «de PowerPC» o «de
10.5»; que el bloque 1 pruebe también si el GCC cruzado saca un «hola» `ppc64` que corra en el G5, sin que eso retrase su cierre; y no
quitar nada que solo falle con GCC.

### 6.2. Nota sobre el G4

**No es objetivo.** La fase 1 lo acerca, pero no lo garantiza.

| | Lo permite | Lo impide |
|---|---|---|
| **Instrucciones** | El LLVM apunta al G4 por defecto (`ppc7400`) y los dos tienen AltiVec | Todo tendría que ir sin instrucciones del 970. Lo optimizado para G5 sería otra compilación |
| **JIT** | Los parches de V8 evitan lo que el G4 no tiene y respetan su línea de caché, de 32 bytes y no 128 [V] | El autor habla de validación en G5; no he encontrado pruebas en un G4. El snapshot también tendría que ir sin instrucciones del 970 |
| **Memoria** | El techo de 4 GB no estorba | Es lo peor: los G4 admiten 2 GB como mucho, y muchos llevan menos [I]. Con webs actuales, muy justo |
| **Procesador** | — | Un solo núcleo en casi todos, y más lento [I] |
| **Gráfica** | El dibujo por software sirve para todos | Muchas no tienen los sombreadores que pide ANGLE [I]: sin aceleración |

**Propuesta:** en la fase 1, no meter instrucciones del 970 sin un interruptor de compilación. Así la primera prueba en un G4 sale
barata: pasarle el `d8` del bloque 2. En [`PowerPC/README.md`](../../PowerPC/README.md) consta un Power Mac G4, pero con **Tiger
10.4**, y todo este plan apunta a 10.5: haría falta Leopard en él.

### 6.3. Cómo se comprueba que las webs se pintan bien (31-12-2026)

**Lo que usan nuestras webs.** Sacado del código con un guion que busca cada propiedad, valor, selector, etiqueta y función de JavaScript en los datos de
compatibilidad de MDN (8.1.14). La columna de Chrome es la versión que hace falta para tenerlo **todo**.

| Web | Código mirado | Pide | Lo más nuevo que usa |
|---|---|---|---|
| lamosquita.net | Portada, su CSS y sus moscas; aviso de cookies | Chrome 88 | `aspect-ratio`, `inset`, `margin-inline`, `:focus-visible`, `clamp()`, rejilla con áreas, `clip-path` animado |
| flyweb | Las 6 páginas, el CSS y los 2 JS | Chrome 87 | `inset`, grosor y separación del subrayado, `::marker`, `??=`, `gap` en flex, `steps(…, jump-none)`, fuente variable, `ResizeObserver` |
| soft | Portada y FontFly | Chrome 87 | Grosor y separación del subrayado, `color-scheme`, modo oscuro, `loading="lazy"` |
| ppc | La página única | Cualquiera | HTML 4.01 y CSS básico, a propósito |

**Ninguna usa nada que le falte a Aurora 117** [V]: todo es de Chrome 88 o anterior. Nuestras webs no demuestran la ventaja del nivel 131. Sirven para lo
que pide Titín primero, que se vean bien; la ventaja se prueba con webs de fuera.

**A PowerFox sí le faltan cosas de las nuestras** [V: código de la 26.4.1, `layout/style`; sin comprobar en pantalla]:

| Falta | Qué se vería mal |
|---|---|
| `text-decoration-thickness` y `text-underline-offset` | flyweb (enlaces) y soft (al pasar el ratón): subrayados con el grosor y la posición de siempre |
| `::marker` | flyweb: viñetas y números sin su color ni su negrita |
| `steps(2, jump-none)` | flyweb: las moscas vuelan sin batir las alas |
| Fuentes variables (solo reconoce la propiedad) | flyweb: JetBrains Mono sin sus pesos |
| `color-scheme` | soft en modo oscuro: controles y barras en claro |

**Dónde se nota el nivel 131.** Lo tienen nuestro Blink (portado y con prueba en `FlyWeb/tools/motor-119…131.html`), y no Aurora 117, según MDN. PowerFox, según su código:

| Función | Desde Chrome | PowerFox | Si falta |
|---|---|---|---|
| Colores relativos, `rgb(from …)` | 119–131 | No | Se pierde el color: fondos o textos sin pintar |
| `mask` sin prefijo | 120 | Sí | Iconos como cuadros lisos |
| Anidado de CSS sin `&` | 120 | Sí; formas sueltas, sin mirar | Se pierden bloques enteros de estilo |
| `round()`, `mod()`, `rem()` | 125 | No | Medidas perdidas |
| `scrollbar-color` | 121 | No | Barras con otro color |
| `light-dark()` | 123 | No | Colores perdidos |
| `align-content` en bloques; `field-sizing` | 123 | Sin mirar; no | Contenido sin centrar; campos de otro tamaño |
| *Anchor positioning* | 125–131 | No | Menús y globos fuera de sitio |
| `Promise.withResolvers` | 119 | Sí | El guion se para y la web puede quedar en blanco |
| Métodos de `Set`, ayudas de iteradores | 122 | No | Igual |

Además, PowerFox no tiene, y Aurora sí, *container queries*, `@property`, `backdrop-filter` ni *subgrid* (este, apagado). **Nosotros tampoco tenemos** `@scope` (118),
las transiciones entre páginas (126) ni `interpolate-size` (129): una web que falle por eso no cuenta como fallo del porte, porque falla igual en Intel.

**Bloque 4: la prueba de dibujo.** En ese bloque aún no hay Blink, así que no se prueba CSS sino lo que ese CSS manda dibujar. Casi todo lo moderno de la tabla se
resuelve antes, en el cálculo de estilos. La prueba, en C++ sobre Skia, con la misma salida en la 7,1 y en el G5, incluye:
- **De las nuestras:** texto suavizado con D-DIN (OTF y WOFF2) y JetBrains Mono (WOFF2, y también como variable en dos pesos); subrayado con grosor y separación;
  las moscas en SVG, con alas semitransparentes, giradas y en posiciones con decimales; esquinas redondeadas; sombra interior de la banda naranja y sombra
  del aviso de cookies; recorte animado de la «persiana»; opacidad sobre un bloque entero; PNG con transparencia, reducido (256 → 96), y capturas de 1400 px reducidas al ancho de la página.
- **De las modernas:** degradados, con colores `oklch` ya convertidos; máscaras de imagen; recortes con forma; desenfoque del fondo; modos de mezcla.
- **Los colores, dos veces:** en software y ya subidos a la tarjeta. Los canales cambiados de sitio son el fallo típico del orden de bytes.
- **Movimiento:** una mosca de 70 px sobre la página a 2560×1440, redibujando solo lo que cambia. Es el caso real de lamosquita.net y flyweb.

**Bloque 5: la comparación.**
1. **Referencia:** el mismo `content_shell` 1.15.2 en Intel, de [`PowerPC/base-116/`](../../PowerPC/base-116/README.md), contrastado una vez con el FlyWeb 1.15.2 publicado. Misma ventana, misma escala y mismo modo claro u oscuro.
2. **Las nuestras, desde una copia del repositorio** servida por la 7,1, sin tocar los servidores. Hay que añadir D-DIN, que en la web de flyweb no está en el repositorio sino
   en brave-core (`components/flyweb_ntp`), y la versión actual de lamosquita.net, que no está en el repositorio.
3. **Capturas con «reducir movimiento»** a 1280 y 640 de ancho. En lamosquita.net las moscas no paran ni así: se congela el reloj de la página en las dos máquinas.
   El vuelo se mira aparte, a ojo.
4. **Se compara la colocación de cada caja y después la imagen.** El texto con fuentes de la propia web tiene que coincidir, salvo el suavizado. Las del sistema no
   pueden: soft pide `-apple-system` y Leopard no tiene San Francisco, y Menlo tampoco viene en 10.5. Esas diferencias se apuntan en una lista cerrada, no se dan por buenas en general.
5. **Que funcionen:** el vuelo, la tabla de cifras, el aviso de cookies, el modo oscuro, los enlaces y las descargas.
6. **`motor-117.html` a `motor-131.html`** en el G5, con el mismo resultado que en Intel. Es la prueba directa del nivel 131.
7. **Webs modernas de fuera.** La lista no existe todavía: en la batería, Aurora no pintó mal ninguna de las 18, y de PowerFox solo consta que El País y Marca no terminan de cargar.
   Se buscan en la 7,1 páginas públicas cuyo CSS use lo de la segunda tabla, codeG5 las captura con los dos navegadores y se quedan las que salgan mal. La lista la aprueba Titín.
   Se guarda una copia fija para comparar lo mismo en las dos máquinas, fuera del repositorio, que es público.

**«Tan lento que no se puede usar»** no se fija con una nota. Se apuntan, en las webs de Titín, el tiempo hasta poder leer, si el desplazamiento sigue a la rueda y lo que tarda en
responder un clic o una tecla. Con eso delante, decide Titín.

### 6.4. Escalera de versiones (31-12-2026)

Decisión de Titín: con el primer escalón se aprende a traducir, y con eso se traducen los siguientes hasta la última FlyWeb. Es lo que ya hicimos en Mojave, donde
también se dijo que la 116 era el techo y hoy corre la base 156.

| | **1. FlyWeb 1.15.2** | **2. FlyWeb 2.5.0** | **3. FlyWeb 3.x** |
|---|---|---|---|
| Base / nivel web / V8 | 116 / 131 / 13.6 (en vez de la 13.1) | 128 / 136 / 13.6 | 156 / 156 o más / 15.6 |
| **Qué cambia** | Todo es nuevo: sistema, bytes, 32 bits, dibujo | La base y Rust. **La V8, no** | La V8, y Rust en piezas centrales |
| Sistema mínimo que pide Chromium [V] | 10.13 | 10.15; el nuestro ya baja a 10.14 | 13; el nuestro ya baja a 10.14 |
| Rust [V] | Apagado en Mac, salvo el bloqueador | Encendido. Fuentes (Fontations, en Skia) y códigos QR; la lectura de JSON y otras piezas llevan interruptor propio | 323 paquetes de terceros. También XML en Blink, fuentes, imágenes, direcciones web, permisos de procesos y ANGLE |
| **Qué se reaprovecha** | Los parches públicos de V8 y lo aprendido en los bloques 1 y 2 | V8 y su JIT, dibujo, bytes, capa de 10.5, pruebas | Lo mismo, menos la V8, más Rust ya montado |
| **Qué hay que traducir** | Bloques 3 a 6 | Lo que `base/`, Mojo, red y Blink movieron de la 116 a la 128, y el Rust de esa base | La V8 15.6 y mucho más Rust; de Metal, volver a dibujar por software |
| **Cómo se comprueba** | §6.3; Claude y Gmail, apuntando fallos | Lo mismo contra la 2.5.0 de Intel, `motor-117` a `136`, y Claude y Gmail otra vez | Lo mismo contra la 3.x de Intel; **Claude y Gmail, obligatorias** (§6.5) |

La distancia hasta el 10.5 apenas crece entre escalones: en los tres se parte de una FlyWeb que ya corre en 10.13 o 10.14. Lo que crece es Rust y la V8 [I].

**Por qué parar en la 2.5.0.** Es la última con la V8 13.6 que ya funciona en el G5. Así cada escalón añade una dificultad grande: en el segundo, Rust; en el
tercero, la V8. Si algo se rompe, se sabe dónde mirar. **Propongo no acabarla como producto:** `content_shell`, sus pruebas y una sesión de Claude y Gmail. Nada de
interfaz pulida ni publicación.

**Cuándo saltársela.** Si al cerrar el primer escalón ya se cumplen dos cosas: las piezas de Rust de la 156 enlazan y corren en el G5 (R4), y la V8 15.6 pasa sus
pruebas allí como `d8`. Entonces la 2.5.0 solo añade trabajo y se va directo a la 156. Se decide en ese momento, no ahora.

**La V8 del tercer escalón se adelanta sin navegador.**
- `powerpc-ports` tiene la **14.6** para `ppc` de 32 bits, con 72 parches. No hay ninguna 15.x: la 14.6 sirve de puente, solo como `d8`.
- Según su autor, 43 de los 60 parches de la 13.6 entraron en la 14.6 sin tocarlos [V: su `Portfile`]. Es la mejor pista que tenemos de lo que cuesta subir.
- La 14.6 ya da por hecho un POWER9, y el autor repuso lo antiguo. La 15.6 solo se compila de origen para `ppc64`, aunque conserva la carpeta `ppc` [V]: habrá que
  mantener nosotros los 32 bits.
- Nuestro parche de *typed arrays* hay que llevarlo también. Desde la 14.0, `Temporal` está en Rust; se puede apagar, y entonces una web que lo use fallaría.

**Bloque R: cuándo.** R1, **ya**: es pequeño, no espera a nadie y decide si hay escalera.

| Paso | Qué | Cuándo |
|---|---|---|
| **R1** | Un «hola» en Rust unido a C++ en los dos sentidos (`cxx`), enlazado en la 7,1 y corriendo en el G5 | Ya: la cadena está hecha |
| **R2** | El bloqueador `adblock` 0.7, con las mismas decisiones que en la 7,1 sobre la misma lista de direcciones | Durante los bloques 3 y 4, en los huecos de compilación |
| **R3** | Las piezas de la base 128, cada una con su prueba en el G5 | Antes de cerrar el bloque 5 |
| **R4** | Las de la base 156. Primero, contar cuáles de las 323 entran de verdad en FlyWeb | Durante el escalón 2 |

- **A favor:** `rust-darwin-ppc` (MIT o Apache) trae Rust 1.94 y 1.100 para 10.5, probado en un G5 según su autor. Le falta un enlazador en el Mac moderno, y nosotros lo tenemos.
- **En contra** [V: su documentación]: muchos paquetes piden retoques, los atómicos llegan solo a 32 bits y no hay variables por hilo.
- **Sin saber:** si las bases 128 y 156 compilan con esas versiones de Rust. Cada Chromium usa la suya, con funciones aún no estables.
- **La reserva** (Rust → WebAssembly → C) vale para el bloqueador, no para cientos de paquetes unidos a C++ [I].

**Lo que se hace desde el primer escalón para que valga en los tres**

| Punto | Por qué | Qué se hace |
|---|---|---|
| **Objective-C con ARC** (memoria automática) | En la 116 lo piden 210 de los 351 ficheros `.mm` mirados; en la 128 y la 156 es lo normal en todos [V]. Creo que clang no lo admite con el entorno antiguo de 32 bits [I] | **Prueba pequeña de G5-CADENA, pronto.** Si no va, se enseña a clang y se escribe la pequeña biblioteca que falta. No se convierten ficheros a mano: habría que repetirlo en cada base |
| **Biblioteca de C++** | Chromium avisa en la 156 de que dejará de admitir una que no sea la suya [V] | Probar en el bloque 3 a compilar la suya, libc++, para 10.5. Si va, se queda; si no, libstdc++ |
| **Compilador** | La 156 usa C++23 [V] y extensiones de clang | Blink, con clang siempre que se pueda. GCC, solo donde clang falle, y apuntado |
| **Dibujo por software** | Sigue existiendo en la 156 [V: `software_renderer.cc`]; el OpenGL de Skia puede pedir más que el 2.0 [I] | El diseño del bloque 4, sin depender de Skia sobre OpenGL |
| **Lo que falta en 10.5** | Hilos en vez de `libdispatch`, CoreText, reloj, Mojo | Una capa aparte con las funciones que faltan, no cambios repartidos por Chromium |

**Parches separados por tema y listos para portar:** sistema 10.5, Objective-C, PowerPC y 970, 32 bits, orden de bytes, dibujo, compilador y Rust.
- Un cambio, un tema, un motivo escrito y una prueba. Si un fichero toca dos temas, dos parches.
- Los interruptores dicen qué función falta, no «G5». Así sirven también para 64 bits y para el G4.
- Al cerrar cada escalón se cuenta cuántos entraron en la base siguiente sin tocarlos. Es la medida de cuánto cuesta el próximo.

**Seguridad, otra razón para subir:** solo la 3.x recibe hoy nuestros arreglos. Los dos primeros escalones nacen atrasados (§8).

**Y los 64 bits.** El paso 1 de la fase 2 (`d8`) sigue tras el bloque 5. El navegador de 64 bits se complica desde la base 128: **no hemos encontrado Rust para Darwin `ppc64`**,
y el LLVM de Darwin que usamos rechaza esa arquitectura. Habría que añadirla a los dos. Es trabajo, no un imposible, pero hay que saberlo pronto: si Claude no cabe en
32 bits, será la única salida completa.

### 6.5. Claude y Gmail

**Criterio de la versión final (3.x).** Titín inicia sesión en claude.ai y en Gmail desde el G5 y las usa: leer, escribir, enviar, adjuntar un fichero, y una conversación
larga en Claude. **Que se vean no basta: si no se pueden usar por memoria o lentitud, no está hecho.** La sesión la inicia siempre Titín; ningún agente toca sus cuentas.
En la 1.15.2 y la 2.5.0 se hace la misma prueba y se apunta lo que falle. `content_shell` puede no servir para entrar ni para adjuntar [I]; en ese caso se prueba con el navegador del bloque 6.

**Qué sabemos de la 1.15.2 en Intel**

| Versión | Claude | Gmail | Fuente |
|---|---|---|---|
| 1.14.1 (nivel 130) | Titín, en la 6,1: sesión y conversación bien, con un artefacto que funciona | Titín: con sesión, bien | `TAREAS-archivo.md`, 16-10 |
| 1.15.1 (nivel 131) | Titín, en la 6,1: conversación, bien | Titín: funciona bien | `TAREAS-archivo.md`, 20-10; `TAREAS-filas.md`, 20-10 |
| **1.15.2** | **Solo consta que carga la página de entrada**, en prueba automática. La entrega dice «sin probar» de la conversación con cuenta | **No consta nada** | `TAREAS-filas.md`, FM.28, 21-10 |

- **Supuesto:** que la 1.15.2 va igual que la 1.15.1. Es lo probable, porque comparten base, nivel y V8.
- **No consta en ninguna de las tres:** enviar, adjuntar ni medir la memoria de una conversación larga.
- **Son pruebas de octubre.** Las webs han cambiado desde entonces, y la 1.15.2 sigue declarando Chrome 131. Google dice que Gmail va mejor con la última versión de cada navegador
  y la anterior ([ayuda](https://support.google.com/mail/answer/6557)). Ya nos pasó: con un Chromium que declaraba 127, Gmail salía sin estilos y con aviso de navegador antiguo.

**Prueba previa en Intel: barata, y conviene hacerla cuanto antes.** Con la 1.15.2 publicada, en la 6,1, con un perfil temporal. LOCAL la prepara y mide; Titín entra y usa las webs.
Al repositorio van solo «bien», «mal» y cifras: ni cuenta, ni correos, ni capturas.
1. **Tal cual:** entrar en las dos, leer, escribir, enviar un correo a uno mismo, adjuntar un fichero en cada una, abrir una conversación larga de Claude y seguirla. Se apunta la memoria de cada proceso
   al empezar, al final y tras una hora abiertas.
2. **Como en 32 bits:** lo mismo con `--js-flags="--max-old-space-size=1024 --no-enable-sse4-1"`. La primera opción deja la memoria de JavaScript en 1 GB, el tope de V8 en 32 bits; la segunda
   quita el SIMD de WebAssembly [V: V8 13.6]. Falta comprobar que la Release las acepta.
3. **La misma lista con la 3.x**, como control. Lo que falle en la 1.15.2 y no en la 3.x es la razón concreta para subir.

No imita la velocidad del G5 ni sus 3,2 GB por proceso, pero dice cuánto necesitan y si dependen del SIMD.

**Riesgos en 32 bits**

| Riesgo | Qué puede pasar | Salida | En 64 bits |
|---|---|---|---|
| **3,2 GB por proceso** [M] y **1 GB de memoria de JavaScript** [V: tope de V8 en 32 bits] | Una conversación muy larga o una bandeja abierta todo el día agotan la pestaña y se cierra. No sabemos cuánto gastan: lo dice la prueba | Una web por proceso; soltar pestañas ocultas; probar a subir ese tope hasta donde deje el espacio seguido (1098 MB con Cocoa y OpenGL, 2300 con el programa vacío) | **Se resuelve el espacio**, a cambio de más memoria por pestaña: el G5 tiene 14 GB para todo |
| **WebAssembly sin SIMD** | Un módulo con SIMD no se carga. Si la web no trae otro, esa función falla. No sabemos si estas dos lo piden | Si la prueba dice que hace falta, escribirlo: AltiVec cubre parte y el resto se hace por piezas [I]. Es un trabajo grande del JIT | **No lo arregla solo**: el de V8 para `ppc64` pide un procesador muy posterior. Hay que escribirlo igual, y casi todo valdría para los dos |
| ***Service workers*** | Gmail usa uno [V: `compatibilidad.md`]. Necesitan Mojo, varios procesos y disco. Si fallan, Gmail puede no abrir a la segunda o quedarse con una versión vieja [I] | Prueba propia en el bloque 5, antes que Gmail: instalar, responder sin red, actualizarse y sobrevivir a un reinicio | Igual |
| **Llaves de acceso (*passkeys*)** | Leopard no tiene llavero de llaves ni Touch ID. Con el móvil hace falta Bluetooth de bajo consumo, que el G5 no tendría [I] | Entrar con contraseña y código, o con una llave USB, cuyo acceso en 10.5 hay que portar. Si la cuenta solo admite llave de acceso, Titín añade antes otro método | Igual |
| **Google rechaza el navegador** | «Este navegador o aplicación puede no ser seguro». También afecta a Claude si se entra con Google. Google solo documenta [el JavaScript apagado](https://support.google.com/accounts/answer/7675428); en nuestras pruebas, el navegador automatizado recibió un captcha | Entrar a mano, sin control remoto; que la versión declarada, sus cabeceras y la conexión segura sean **idénticas** a las de la misma FlyWeb en Intel, comprobado antes de probar la cuenta. Claude permite entrar por correo, sin Google [I] | Igual. **Lo que más ayuda es subir de escalón** |
| **Versión declarada vieja** | Avisos, o Gmail sin estilos. Le pasó a Titín con versiones antiguas | Subir de escalón. No declarar una versión que el motor no cumple | Igual |
| **Lentitud** | Son webs con muchísimo código, y sin compilador intermedio casi todo corre en el intérprete | El compilador intermedio Maglev para `ppc`, que `powerpc-ports` trae sin probar en una máquina real. Se decide con la primera medida | No está claro que gane (§6.1) |

## 7. Equipo

| Agente | Bloque | Modelo y esfuerzo | Empieza |
|---|---|---|---|
| **codeG5** (existe) | 0, y todo lo que se ejecute en el G5. Es el único que entra por SSH | El que tiene | Ya |
| **G5-CADENA** (nuevo, en la 7,1) | 1, y después mantiene la cadena | Opus, medio | Arrancando (30-12) |
| **G5-V8** | 2 | Opus, alto: un fallo del JIT es difícil de ver y caro de encontrar | Al cerrar el 1 |
| **G5-BASE** | La medición de §6.0 en Intel, y después el 3 | Opus, medio | Ya |
| **G5-DIBUJO** | 4 | Opus, medio | Pasado el `d8` de comprobación (§6.0) |
| **G5-RUST** | R | R1 y R2, Sonnet, medio: tareas acotadas, con prueba clara. R3 y R4, Opus, medio: une Rust con C++ en piezas centrales | **R1, ya**; el resto, según §6.4 |
| **G5-BLINK** | 5 y 6, y después 7 y 8 | Opus, alto | Cerrados 2, 3 y 4 |
| **Escalones 2 y 3** | 7 y 8 (§6.4) | Los mismos agentes, cada uno con su tema. G5-V8 adelanta la 14.6 y la 15.6 como `d8` | Lo de V8, cuando cierre el bloque 2 |
| **Fase 2** | 64 bits (§6.1) | G5-V8 y G5-CADENA hacen el paso 1; el resto se decide con sus números | Cerrado el 5 |
| **ARQUITECTURA** | Revisa al cerrar cada bloque y decide seguir o parar | A demanda | — |

**Primera fase: solo codeG5 y G5-CADENA.** Los modelos siguen la regla 9 del tablero (lo que cuesta un error). Si G5-V8 se
atasca varias veces en lo mismo, se sube de modelo para esa tarea, no para toda la sesión.

Reglas para todos: `df -h` antes de compilar; en el G5, nada de `rm` ni cambios del sistema; licencia comprobada antes de copiar
una línea; y cada bloque deja su relevo escrito.

## 8. Disco, riesgos y seguridad

**Disco.** El 29-12 había 590 GiB libres en la 7,1. Bases conocidas: el árbol de FlyWeb sobre la 116 ocupaba 100–150 GB
(`CLAUDE.md`), y Chromium en el PC con Ubuntu, 41 GB (30 de fuentes y 12 de compilación). Cabe todo. Lo que ocupan LLVM y GCC no
lo hemos medido: G5-CADENA lo anota. No he encontrado un árbol de Chromium 116 en los discos que miré: habrá que bajarlo en el
bloque 3. Lo terminado va a googledrive.

**Estimaciones.** No las hay para el total. Lo único medido es una compilación de Chromium en Ubuntu, 1 h 40 min, y mide el
tiempo de máquina, no el de arreglar errores. Al cerrar el bloque 1 se sabrá cuánto tarda una vuelta
completa (compilar, `mksnapshot` en el G5, enlazar, probar), y al cerrar el 2, cuántos parches ajenos sirven sin tocarlos.

| Riesgo | Señal temprana | Respuesta |
|---|---|---|
| No se puede enlazar en la 7,1 | Bloque 1 | Ubuntu; después, el G5 |
| clang genera mal código para PowerPC | Fallos en `d8` que GCC no da | Compilar ese módulo con GCC |
| El código de 2023 no compila con clang 23 | Bloques 2 y 3 | Probar clang 22 o parchear |
| La GeForce 6600 LE va justa a 2560×1440 [M] | Bloque 4 | Subir solo lo que cambia (§4.1) o ventana menor. Otra gráfica, solo si Titín quiere |
| Una web se rompe por el orden de bytes | Bloques 2 y 5 | Pruebas propias desde el bloque 2 (§4.1) |
| Rust no enlaza, o las bases piden otra versión | R1 y R3 | Arreglar `rust-darwin-ppc`, que es libre, o hacer nuestra versión del compilador |
| Claude o Gmail no caben o no dejan entrar | La prueba en Intel (§6.5) y el bloque 5 | Tabla de §6.5 |
| Mantener dos bases a la vez se come el tiempo | Bloque 7 | La 2.5.0 no se acaba como producto; o se salta (§6.4) |
| Un proyecto ajeno desaparece | — | Guardar copia de los parches con su licencia y versión exacta |
| Es lento aunque pinte bien | Bloques 4 y 5 | Se para solo si no se puede usar, y eso lo juzga Titín con sus webs delante (§6.3) |

**Seguridad: es el punto más débil y no se resuelve del todo.**
- **Motor:** la 1.15.2 tiene arreglos hasta el 21-10-2026. Desde entonces portamos para bases nuevas, así que nace con agujeros
  conocidos. Antes de que lo use nadie, SEGURIDAD-PORTES tiene que listar lo que falta en V8, Blink, Skia y códecs.
- **JIT nuevo:** muy poca gente lo ha probado. Un fallo suyo puede ser una vulnerabilidad que nadie más tiene.
- **Sin protección de datos en 32 bits** [M]: un fallo de memoria se explota con más facilidad que en 64.
- **Sistema:** Leopard no recibe arreglos desde hace muchos años. Aunque haya aislamiento de procesos, quien salga del navegador
  encuentra un sistema abierto.
- **Lo que sí ayuda:** red con BoringSSL propio y certificados al día, en lugar de los de Leopard; bloqueador activo; varios procesos;
  y un interruptor de «sin JIT» por sitio.
- **Propuesta:** tratar los dos primeros escalones como versiones de laboratorio. Nada de bancos, correo principal ni contraseñas importantes, y el
  aviso escrito en la propia aplicación. No se publica sin una decisión expresa de Titín.
- **Esto choca con trabajar en Gmail y Claude con las cuentas de siempre, y hay que decirlo.** Propongo probar los dos primeros escalones con una cuenta aparte, y
  dejar las de verdad para la 3.x, la única que recibe hoy nuestros arreglos. Aun así, Leopard sigue sin protección por debajo. Lo decide Titín.

**Licencias** (se comprueban otra vez fichero a fichero al copiar):

| Origen | Licencia | Uso |
|---|---|---|
| powerpc-ports, V8, Skia, ANGLE | BSD | Se puede copiar, citando |
| LLVM | Apache 2.0 con excepción | Se puede |
| rust-darwin-ppc | MIT o Apache | Se puede |
| GCC (compilador) y su libstdc++ | GPL 3; la biblioteca, con excepción | El compilador no se distribuye; la biblioteca sí se puede |
| darwin-xtools (enlazador) | GitHub no declara ninguna: leer sus ficheros | Solo como herramienta; no se distribuye |
| PowerFox (UXP), Firefox | MPL 2.0 | Se puede; el fichero sigue siendo MPL y se publica |
| WebKit | LGPL y BSD mezcladas | Solo consulta, salvo ficheros BSD |
| Aurora | Desconocida | **Nada** |

## 9. Decisiones de Titín (desde el 30-12-2026)

| | Punto | Decisión |
|---|---|---|
| 1 | 32 o 64 bits | **32 primero; 64 como segunda fase**, «para optimizar rendimiento y memoria» |
| 2 | Abrir G5-CADENA y sus descargas: `llvm-darwin-ppc` y su LLVM, GCC 15 de Iain Sandoe, `darwin-xtools`, `powerpc-ports` y Node 24.22.3 (57 MB; de ahí sale la V8 13.6) | **Sí** |
| 3 | Copiar el SDK 10.5 del G5 a la 7,1 | **Sí** |
| 4 | Ejecutar Aurora en el G5 | **Sí, solo para medir.** Hecho el 30-12 por codeG5, con perfil nuevo, sin contraseñas y sin permisos de administrador |
| 5 | Escribir a los autores (§4) | **Pendiente.** Recomiendo que sí |

| 6 | Meta (31-12-2026) | **Trabajar desde el G5 con las webs modernas.** Claude y Gmail, obligatorias, junto a las suyas |
| 7 | Hasta dónde (31-12-2026) | **Hasta la última FlyWeb**, por escalones; la 1.15.2 es el primero. No hace falta ir a la par |
| 8 | Con qué cuentas se prueban los dos primeros escalones (§8) | **Pendiente.** Recomiendo una cuenta aparte |

Sobre el punto 4: no pidió la contraseña de administrador. Sigue siendo un binario sin código de un desconocido: no es para uso diario.

## 10. Lo que no sé todavía

- Si Claude y Gmail van hoy en la 1.15.2, cuánta memoria gastan y si piden WebAssembly con SIMD (§6.5).
- Si el Rust de `rust-darwin-ppc` compila lo que piden las bases 128 y 156 (§6.4).
- Si clang admite ARC con el entorno antiguo de Objective-C, y si la libc++ de Chromium funciona en 10.5 (§6.4).
- Cuánto cuesta llevar los parches de V8 de 32 bits de la 14.6 a la 15.6: nadie lo ha hecho, que sepamos.
- Qué webs modernas pinta mal Aurora: en la batería, ninguna de las 18 que abrió. Hay que buscarlas (§6.3).
- Si la copia de lamosquita.net con la que se ha hecho §6.3 (3-10-2026, solo la portada) sigue siendo la publicada.
- Cuánto cuesta en velocidad invertir los bytes en los *typed arrays*. Se mide en el bloque 2.
- Si Blink en 32 bits reserva algún trozo grande de direcciones por su cuenta.
- Si los parches ajenos funcionan en **Sorbet** 10.5.9. Sus autores hablan de 10.5.8 y 10.6.
- Si Mojo y el aislamiento de procesos funcionan en 10.5.
