# Directivas superadas o cumplidas

Texto literal, movido tal cual desde [`DIRECTIVAS.md`](DIRECTIVAS.md). **Superadas**: otra directiva posterior las
anula o sustituye (se indica cuál). **Cumplidas**: decisiones de una versión ya publicada o de un paso ya dado.
No se aplican; se conservan como historia.

## Idea rectora (HUMANO, 20-10-2026)

### Superadas

<a id="d-idea-128"></a>
> Superada por: [Puerta de la base: 156, con el OpenGL de Mac devuelto](DIRECTIVAS-texto.md#d-puerta-156) (04-11)

**La 128 es la última base que tomamos de fuera.** Desde ella FlyWeb es un fork que evoluciona por su cuenta, por
niveles (Blink, V8 y el resto de componentes: 129, 130… hasta donde haga falta), portando de Chrome lo necesario con
nuestras normas y optimizando para nuestro hardware, como se hizo de la 116 a la 131. El salto 116 → 128 sirve para
aprender ese método; tras la 2.0.0 se planifica la evolución del fork, con su coste fuera de Blink y V8 (red, GPU,
sandbox, seguridad). Fuente: fila OR.1 de `TAREAS.md`; plan en [`migracion-128.md`](../FlyWeb/docs/migracion-128.md).

## Producto y plataforma

### Cumplidas

<a id="d-200-gpu"></a>
- **La 2.0.0 no sale sin GPU en Mojave** (HUMANO, 21-10): aceleración igual que la 1.15 (canvas, composición, WebGL, WebGL2, vídeo) y sin caídas del proceso GPU, traduciendo a las APIs de Mojave lo que la 128 usa de 10.15 (Dawn incluido). WebGPU sigue apagado (CVE-2026-5281) hasta el nivel que traiga su arreglo. Fuente: fila FM.31.

<a id="d-niveles-132"></a>
- **Niveles 132+ no empiezan hasta publicar la 2.0.0** (HUMANO, 22-10): nada en paralelo, por el gasto semanal.

## Motor

### Superadas

<a id="d-v8-blink-niveles"></a>
> Superada por: [HTML en canvas apagado y versión declarada coherente](DIRECTIVAS-texto.md#d-canvas-declarada) (03-12 a 06-12)

- **V8 y Blink, por niveles e independientes del número de la base** (HUMANO, 05-10): cada nivel N lleva la V8 de
  Chrome N (`FlyWeb/v8-revision`), sea cual sea la base; Blink no se cambia entero, se porta. Criterio de parada de V8:
  comparar con cifras el coste de adaptar Blink frente a dejar V8 estacionada. Fuentes: [`motor.md`](../FlyWeb/docs/motor.md)
  principio 11, [`base-128.md`](../FlyWeb/docs/base-128.md) §5.

<a id="d-regla18"></a>
> Superada por: [Versiones desde la 3.0.0](DIRECTIVAS-texto.md#d-versiones-3x) (07-11)

- **Un nivel, una versión, con su V8** (regla 18, 14-10): cada nivel N sale entero en la 1.(N−116); solo un cambio muy
  amplio se reparte en 1.N.x. Las 1.N.x agrupan seguridad, escapes y funciones que faltaban; lo escapado se porta antes
  de abrir el nivel siguiente. Fuente: [`TAREAS.md`](TAREAS.md) regla 18.

<a id="d-maglev-134"></a>
> Superada por: [Maglev, a prueba en la validación de la 3.0.0](DIRECTIVAS-archivo.md#d-maglev-300) (05-11 noche)

- **Maglev, encendido como tarde en el nivel 134** (Titín, 27-10): apagado acumula deuda de seguridad (arreglos que hay que portar
  al encenderlo, ~15 hoy) y se aleja de lo que Google prueba (regla 19). Antes de encenderlo, la deuda portada (SEGURIDAD-PORTES)
  y pruebas de rendimiento con y sin él en la 5,1 y la 6,1; si empeora en la 5,1, vuelve a Titín con el dato. Fila FM.45.

### Cumplidas

<a id="d-prioridad-128"></a>
- **Prioridad actual: llegar a la base 128, a fondo** (HUMANO, 20-10; 21-10): la 1.15.2 publicada cierra la 116; la 1.15.3
  se cancela (view transitions vienen en la 128) y no se abre el 132 sobre la 116. En la 1.15.x solo seguridad urgente. Fuentes: fila FM.31, [`migracion-128.md`](../FlyWeb/docs/migracion-128.md).

## Organización

### Superadas

<a id="d-no-chrome-ubuntu"></a>
> Superada por: [Porte a Linux, sí](DIRECTIVAS-texto.md#d-linux-si) (22-11)

- **Nada de `chrome` entero en la Ubuntu** (Titín, 07-11): la build Mac completa (objetivo de la app, con Chromium y
  Blink de Mac y el enlace) ya cubre las roturas de Chromium por overrides; en la Ubuntu se mantiene «nunca compilar
  Blink». Si hace falta más cobertura allí, se amplía el P2 a los .cc de Chromium que incluyen una cabecera con override.
  Linger de la Ubuntu: quitado. Fuente: [`coordinacion.md`](../FlyWeb/docs/coordinacion.md) (07-11).

<a id="d-siguiente-base"></a>
> Superada por: [Puerta de la base: 156, con el OpenGL de Mac devuelto](DIRECTIVAS-texto.md#d-puerta-156) (04-11)

- **Siguiente base (Titín, 03-11; `FlyWeb/docs/base-siguiente.md`, #703): medir antes de decidir.** Tras publicar la
  2.7.0: B0 (CVE: ¿aplican limpios a la 128? fechas reales), B1 (Chromium 156 y 150 limpios para 10.14, ¿arrancan en la
  6,1?) y B3 (ensayo de llevar la capa permanente a la 156, tras F0–F1 del fork), en paralelo con F0–F1. B2 mide la
  opción que salga de `brave-propio.md` (estudio de absorber lo útil de Brave en nuestro fork en vez de llevar
  brave-core 1.69 entero). **El 139 a mano queda en pausa** mientras se mide; SEGURIDAD-PORTES sigue con los CVE
  explotados (2.7.x si hace falta). Con los datos, Titín decide: 156, 150 o seguir a mano. Hasta entonces sigue vigente
  «la 128 es la última base». La interfaz irá hacia la de Chrome más que hacia la de Brave.

<a id="d-312-antes"></a>
> Superada por: [3.1.2 ya; la 158 en la 3.1.3](DIRECTIVAS-archivo.md#d-312-ya) (14-11)

- **3.1.2 antes de la 3.2.0 (Titín, 13-11 noche; COORDINACIÓN-41):** la 3.2.0 está lejos (sync sin revisar ni compilar),
  así que sale antes una **3.1.2 de seguridad**: V8 .59, delta de la 158 (estable el 17-11) y KEV; nada que no sea
  seguridad salvo un arreglo pequeño y ya diagnosticado (p. ej. la caída de «Continuar con Google» o el respaldo GL de
  ANGLE en los Mac de 2012, si ARQUITECTURA lo da por seguro). Contenido cerrado antes de compilar. Los fallos se
  arreglan en paralelo y **no paran** la 3.2.0. Se adelanta la revisión de SEGURIDAD de la sync (#977, #981) para no
  esperar al 17-11. INVESTIGACIÓN-MOTOR vigila además Gecko, WebKit y los estándares (WHATWG HTML, CSSWG, TC39,
  Interop) para detectar tendencias que convenga traer.

<a id="d-aviso-sin-llavero"></a>
> Superada por: [Linux: la clave `fw1` siempre en un fichero del perfil, sin llavero](DIRECTIVAS-texto.md#d-fw1-linux) (25-11)

- **Linux, aviso sin llavero (Titín, 25-11; COORDINACIÓN-63):** el texto recomendado por SEGURIDAD-PORTES (A: «Sin acceso al
  llavero, FlyWeb no puede usar ni guardar contraseñas ni sesiones. No se pierde nada. Desbloquéalo y reinicia.»). Titín lo
  revisará cuando pruebe Linux.

<a id="d-hls-investigar"></a>
> Superada por: [HLS cerrado como «no reproducible»](DIRECTIVAS-texto.md#d-hls) (23-11)

- **HLS: investigar el fallo e implementar el arreglo (Titín, 22-11; COORDINACIÓN-59):** MOTOR busca la causa y prepara el parche; LOCAL lo prueba. La versión en la que entra la decide Titín.

### Cumplidas

<a id="d-evolucionar-fork"></a>
- **Evolucionar el fork en vez de parchear (Titín, 03-11):** tras publicar la 2.7.0, ARQUITECTURA estudia pasar de
  parches sobre la 128 a un árbol propio de Chromium en git. El estudio lee los informes de los otros motores y tiene
  en cuenta los portes futuros (Android, iOS, Linux y, como posibilidad, Leopard/PowerPC). «Apagar, no borrar» sigue.

<a id="d-via-metal"></a>
- **Vía Metal en Mojave, en estudio (Titín, 04-11; FM.55):** la 6,1 llega a Monterey y allí su GPU usa Metal. En Mojave
  lo impide el Metal 2.1 (la 156 usa APIs de macOS 10.15/11), no el hardware. INVESTIGACIÓN-MOTOR estudia en papel si el
  ANGLE Metal de la 156 se puede adaptar a Metal 2.1, para compararlo con el porte de OpenGL de la 150 (B1c, que
  sigue). Decide Titín con los dos datos.

<a id="d-maglev-300"></a>
- **Maglev, a prueba en la validación de la 3.0.0 (Titín, 05-11 noche; B6 de `base-siguiente.md`):** en la 2.x está
  apagado (FS.28, 27-10) por los arreglos de seguridad de Maglev que había que portar a mano; la V8 de la 156 ya los trae.
  En B6 se enciende y se queda encendido solo si: (1) mjsunit de la V8 de la 156 con Maglev en verde en d8 (D8-LINUX);
  (2) Speedometer 3.1 y JetStream 3 con y sin Maglev en la 6,1 y la 5,1, sin pérdida; (3) sin instrucciones AVX sin
  despacho en la 5,1 (`otool`). Si falla algo, se publica apagado y se mira en optimizaciones.

<a id="d-contenido-31"></a>
- **Contenido de la 3.1 (Titín, 10-11, «apruebo todo»; COORDINACIÓN-38):** sobre la 3.0.1 (brave-core `local/3.0.1`
  77ae53e5f6, chromium `seg/3.0.2` 502e3c5b85): (1) ANGLE Metal `FlyWeb/parches/3.1-angle/` 0001–0004 (t4: Aquarium 10k a
  60 fps, 15k +3–10 %, texturas 69/69); (2) NTP privada de FlyWeb, 0004 + 0005 de `3.0.2-sync-ajustes`; (3) favicons con la
  mosca, `3.1-favicons` (#926); (4) Escudos, `3.1-cosmetic-style` (#921), si la build de medida de LOCAL-19 confirma la
  mejora en MotionMark y pasa la prueba funcional de bloqueo; si no, a la 3.2; (5) **Maglev encendido** (Titín, 10-11 noche: con
  7,1 +8,2 %, 6,1 +6,8/+6,6 %, AVX sin despacho 0 en Maglev y mjsunit en verde, la 5,1 no bloquea; su medida va
  después de publicar, con la versión instalada y el perfil de quien la use, y si pierde se estudia para la 3.2). Las dos condiciones son medidas, no preguntas: se comprueban
  antes de la orden de compilar. **Fuera, a la 3.2:** el diseño de Titín de la pantalla privada (parte de la de la 3.1) y
  los cambios ligeros de las pestañas (colores, esquinas, separadores, pestaña activa; no la forma ni el alto).

<a id="d-contenido-320"></a>
- **Contenido de la 3.2.0 cerrado (Titín, 13-11; COORDINACIÓN-41):** (1) sync con cuenta: servidor (H2, #977, tras la
  revisión de SEGURIDAD-PORTES) y cliente (H3), que se encarga ya a MOTOR para escribirlo en paralelo; se compila
  cuando la 3.1 esté medida (`plan-3x.md` §5.2); (2) diseño de Titín de la pantalla privada y cambios ligeros de las
  pestañas (`entregas/local21/diseno-32/`); (3) parches `FlyWeb/parches/3.2-renderer-webgl/` 0001–0003. Asistente de unir un Mac
  a la cuenta: **solo «Combinar»** (Titín, 13-11); «Sustituir» y «Quitar duplicados», si hacen falta, en una 3.2.x
  (parche 0007 sin rehacer nada). Nada más entra
  sin pasar por Titín. El delta de la 158 y la V8 .59 no son contenido de la 3.2.0 salvo que Titín lo decida el 17-11
  (recomendación de COORDINACIÓN: 3.1.2 solo de seguridad).

<a id="d-320-cierra"></a>
- **La 3.2.0 se cierra ya; #1165 va a la 3.2.1 (Titín, 21-11 ~06:00 UTC; COORDINACIÓN-57; «si no, no publicamos nunca»):**
  la 3.2.0 lleva solo lo aprobado el 20-11 (#1147 y #1159). Todo `seguridad/siguiente/` (#1165: chromium 0001–0008 y
  brave-core/0001, V8 585624828) es la **3.2.1**, que tendrá que volver a subir `kFlyWebCacheEpoch` por el de V8. Nada más
  entra en la 3.2.0 sin que lo diga Titín. Su paso de D8-LINUX se puede quitar del encargo de la 3.2.0 o pasarse aparte.

<a id="d-contenido-323"></a>
- **Contenido de la 3.2.3, cerrado (Titín, 01-12, «sí, cerrar contenido»; COORDINACIÓN-66):** versión de
  seguridad y arreglos, **Mac y Linux a la vez** con el guion único (`FlyWeb/tools/release-3x/`). **FlyWeb 3.2.3,
  build 52** (Titín, 01-12, «sí, 3.2.3 build 52»; Linux ya usó el 51). Entra:
  1. **Seguridad `siguiente-3` (#1215) en su punta `10d2c1f8a8`** (01-12 15:39 UTC): chromium 0001–0062 (hasta la
     156.0.8078.142), brave-core/V8 0001–0023 (V8 15.6.75.96, época nueva) y Skia. Necesita el APTO de
     SEGURIDAD-PORTES-33 sobre esa punta. **Corte:** lo que llegue después (CSP en workers con sandbox, roll de WebRTC M159,
     Dawn, b/568371493…) va a `siguiente-4`, salvo Alto/Crítico/KEV, que decide Titín.
  2. **E1** (WebGL en la segunda GPU; solo actúa en Mac con dos GPU iguales y macOS < 10.15; 25-11).
  3. **Cookies al cerrar sesión** (`FlushCookieStore` en `EndSession()`, Mac y Linux; 25-11), con APTO y la prueba de
     SIGTERM de D8-LINUX.
  4. **Avisos en naranja y bienvenida traducida** (#1250, ya en `main`; Linux ya los lleva, Mac los recibe ahora).
  5. **FlySync** (#1287: nombre, `flyweb://settings/flysync`, avisos en pastilla naranja; 27-11).
  6. **Aviso de reiniciar en Linux** (#1284, versión de producto); con la huella revisada antes de entregar.
  7. **Equipo en el aviso de contraseña fallida, lado cliente** (#1279; 27-11). El lado servidor (#1271, #1272) se instala
     aparte, sin esperar a la versión.
  8. **Página del código de la cuenta** («mandado» tras la respuesta del servidor y «Si no te llega, mira en la carpeta de
     Spam.»; 26-11).
  9. **Linux: clave de servicios** en el manifiesto de la versión (`clave_servicios_fichero`, #1288); tras compilar se
     comprueba en la Ubuntu que bajan los componentes de los Escudos y que los contadores de la nueva pestaña suben.
  Proceso, no contenido: la firma apt en una sola orden (#1283) se usa si está lista; si no, la de la 3.2.2.
  **No entra:** iconos y demás diseño pendiente de Titín, las propuestas de INVESTIGACIÓN-MOTOR (se marcan para la
  siguiente), J3 (#1224), HLS (#1208) y lo del vídeo junto a WebGL. Condiciones de siempre: pruebas en verde, lo rojo se
  quita y no se publica sin decirlo; huella revisada si cambia lo declarado. Cualquier otra pieza, a la versión siguiente.

<a id="d-codigo-spam"></a>
- **Código de la cuenta: era Spam de Gmail; arreglos preparados, no en la 3.2.2-51 (Titín, 26-11 noche; COORDINACIÓN-66):** el
  servidor envió los códigos de las 21:16 y las 21:29 (250 OK; SPF, DKIM y DMARC pasan); Gmail los retrasó y los dejó en Spam.
  «Déjalo preparado para cuando añadamos los parches»: la 3.2.2-51 sale solo con «equipo», `DeviceModel()` sin nombre de
  máquina (DMI o «Linux») y el falso PARO. Quedan preparados, sin entrar: la página del código («mandado» tras la respuesta del
  servidor; «Si no te llega, mira en la carpeta de Spam.») y en el servidor #1271 (registro de cada intento) y #1272 («equipo»
  en los correos; correo del código suavizado), en borrador y sin instalar. Los correos, los avisos y las aprobaciones en otros
  equipos se ven con Titín más adelante, como tema propio.

<a id="d-322-linux"></a>
- **FlyWeb 3.2.2 para Linux publicada; 3.2.2-51 con dos arreglos (Titín, 26-11 noche; COORDINACIÓN-65):** «publicad ya la de
  Linux; con la siguiente probamos el update». Publicada la 3.2.2-50 (.deb en `apt.flyweb.lamosquita.net`, firmado en bak por
  Titín, en la web y en la página de privacidad), con el aviso naranja y la bienvenida traducida que Mac lleva en la próxima.
  Al probarla, el código de la cuenta de sync no llega y los textos dicen «Mac»: «sacad la 3.2.2-51 con los dos arreglos»
  (solo Linux; Mac sigue en build 50). Es además la primera actualización automática en Linux, con FlyWeb abierto.

<a id="d-proxima-mac-linux"></a>
- **La próxima versión, en Mac y Linux a la vez (Titín, 25-11; COORDINACIÓN-63):** «cuando tengamos el Ubuntu listo nos podemos
  centrar en la actualización de seguridad implementándola en ambas versiones, así vemos trabajo real de actualizar dos versiones,
  y con el E1». Contenido: `siguiente-3` + E1 (E1 solo actúa en Mac). Se compila y prueba en las dos plataformas con el guion
  único (`FlyWeb/tools/release-3x/`). Empieza cuando Linux esté listo (U3 cerrado y U4 hecho); el número y el corte, de Titín.

<a id="d-u4-paso2"></a>
- **U4, paso 2: prueba en la Ubuntu de Titín y contenedores (Titín, 26-11, «sí, instala en mi Ubuntu y contenedores para el
  resto»; COORDINACIÓN-64):** el `.deb` de prueba se instala en la Ubuntu real de Titín (26.04, escritorio: sandbox, AppArmor,
  WM_CLASS, lanzador, navegador predeterminado, mezclador) y se purga al acabar; Ubuntu 22.04, 24.04 y Debian 12, en
  contenedores `podman` (instalar, purgar, `unattended-upgrade --dry-run -d`, índice viejo). Sin máquinas virtuales. Los
  `sudo` los teclea Titín con la orden exacta de D8-LINUX.

<a id="d-cookies"></a>
- **Cookies al cerrar sesión (Titín, 25-11, «sí a las cookies»; COORDINACIÓN-64):** en `BrowserProcessImpl::EndSession()`
  (SIGTERM: cierre de sesión, apagado, actualización; Linux y Mac) se vuelca el almacén de cookies de cada perfil
  (`FlushCookieStore` del `StoragePartition` por defecto) con el mismo `RundownTaskCounter` que ya espera a las preferencias.
  Parche de SEGURIDAD-PORTES (propuesta `buzon/COORDINACION/…-cookies-SIGTERM.md`); D8-LINUX lo prueba con SIGTERM a 15 s.
  Entra en la próxima versión (Mac y Linux).

<a id="d-322-build50"></a>
- **FlyWeb 3.2.2, build 50, de seguridad, ya (Titín, 23-11 ~18:57 UTC; COORDINACIÓN-61):** 3.2.1 + #1210 (`seguridad/siguiente-2`, cerrado en la punta 0901b22b39: cinco arreglos M156 de V8, GPU y AdTracker más cookies con clave temporalmente ausente y M159 de Turboshaft; época 39 → 40) + #1183 (fijadas compartidas de Brave master). Corte el 23-11: lo nuevo va a `siguiente-3` salvo Alto/Crítico/KEV, que decide Titín. Va antes que E1 en la 7,1. Pruebas en verde; lo rojo se quita; huella revisada si cambia lo declarado.

<a id="d-fijadas-1183"></a>
- **Fijadas compartidas de Brave master (#1183) a la versión siguiente a la 3.2.1 (Titín, 22-11, «si a todo»; COORDINACIÓN-59):** entran los tres (0001 posible cierre al cerrar la última pestaña, 0002 fijada fantasma al desfijar, 0003 dos fallos previos), con APTO de SEGURIDAD-PORTES-33. No entran en la 3.2.1. LOCAL los prueba al abrir esa tanda (`SharedPinnedTabServiceBrowserTest.*`, en la 6,1).

<a id="d-321"></a>
- **3.2.1: «sigue con la 3.2.1 y todo lo que se ha quedado en el camino» (Titín, 21-11 noche; COORDINACIÓN-58; 3.2.0 publicada ese día):** entra #1165 (seguridad `siguiente/`: chromium 0001–0010, con los menús 0009–0010; brave-core 0001–0003, V8 585624828, época 38 → 39, cctest) y **#1171** (más visitados de la nueva pestaña). Condición de siempre: pruebas en verde; lo rojo se quita. Lo nuevo que llegue y no sea Alto/Crítico/KEV, a la tanda siguiente. La versión y el build los confirma Titín al dar la orden de compilar.

<a id="d-320-build48"></a>
- **FlyWeb 3.2.0, build 48 (Titín, 21-11; COORDINACIÓN-58):** versión de la compilación final. Contenido fusionado en `main` (09a2b6d81c): #1110, #1138, #1151, #1142, #1147 (0003 corregido), #1159 solo con el 0002 (el 0001 de menús, rojo, pasa a la 3.2.1 con su prerrequisito, #1165), #1144 y #1150. Más visitados de la nueva pestaña (#1171): fuera de la 3.2.0; se pregunta al cerrar la 3.2.1.

<a id="d-seguridad-tarde-2011"></a>
- **Seguridad de la tarde del 20-11 en la 3.2.0 (Titín, 20-11 ~20:15 UTC; COORDINACIÓN-57; «sí, adelante con todo»):**
  - **Entran en la 3.2.0**, con APTO de SEGURIDAD-PORTES-33: brave-core/0005 (V8 15.6.75.76, sandbox; 579314138,
    585869521), chromium/0007 (ImageDataBuffer, 585617234) y chromium/0008 (estilo/slots del canvas, 584385833), en #1147;
    y `portes-159/chromium` 0001 (UAF de menús FOR_DROP, 565066840) y 0002 (SchemeHostPort, 586171393), en #1159 (se
    fusiona tras #1147). Condición, como el resto: D8-LINUX en verde para lo de V8 y las pruebas de LOCAL en verde para lo
    de chromium; lo rojo se quita.
  - **Corte de la tanda:** #1147 queda cerrado. Lo que llegue desde ahora sin ser Alto/Crítico/KEV va a una tanda posterior
    (`seguridad/siguiente/`, PR propio). V8 580857997 (wasm streaming) espera al merge en la 15.6 salvo Alto/Crítico/KEV.
  - **Contraste del desplegable oscuro:** #767676 con texto blanco (4,5:1, AA) en lugar de #909294 (3,1:1).

<a id="d-seguridad-ajustes-320"></a>
- **Seguridad y ajustes en la 3.2.0 (Titín, 20-11; COORDINACIÓN-55):**
  - **Entran en la 3.2.0, no en una 3.1.5 aparte,** los arreglos de `FlyWeb/seguridad/pendiente/` del 20-11 (#1147):
    V8 585625642 (brave-core/0002, merge M159 aún sin pasar a la 15.6), V8 15.6.75.74 con la caché de código validada
    por SHA-256 (0003), V8 585614984 (0004, merge M159) y ServiceWorker 581369093 (chromium/0006). Condición: D8-LINUX en
    verde (encargo en el buzón, 58d3cf8a5c); lo que salga rojo se quita. Una sola subida de época de caché (37 → 38).
  - **También entra «Accesos directos»** de settings/system (`3.2-ajustes-sistema/0005`, #1150): la subpágina salía debajo
    de las tarjetas de Sistema.
  - **Revisión de bt-320e:** el hover de la inactiva, más bajo, como en la maqueta; con foco, el desplegable de la URL del
    mismo ancho que la caja, sin sombra exterior y con el flou interior. En claro y en oscuro (hover #EBEBEB/#585959).
    Encargado a MOTOR-47, medido en las maquetas de `ajustes-20-11/`.
  - **Desplegable de la URL (maquetas `maqueta-oscuro-desplegable-hd.webp` y `maqueta-claro-url-sutil.png`):** mismo ancho
    que la caja, pegado debajo, sin sombra exterior, esquinas sutiles (~2 dip), en todas las ventanas (también la privada).
  - **En oscuro, la URL y el desplegable pasan a oscuros** (sustituye lo del 19-11 de la URL blanca en oscuro): el
    desplegable va en la gama del entorno elegido. Maqueta: URL #4D4D4D, desplegable #909294, fila seleccionada #542671,
    texto blanco. En claro siguen blancos.

<a id="d-medida-sync-51"></a>
- **La medida de la sync en la 5,1 no frena la 3.2.0 (Titín, 19-11; COORDINACIÓN-52):** como siempre, se mide después de
  publicar, en el estudio, con la versión instalada. Si hay retroceso (derivación de clave de más de ~2 s), se arregla
  como hasta ahora: pasa por SEGURIDAD-PORTES antes de tocar kScryptN y sale en una versión posterior.

<a id="d-respaldo-gl"></a>
- **Respaldo GL en la 3.1.2 (Titín, 14-11; COORDINACIÓN-42):** el respaldo OpenGL de ANGLE para los Mac de 2012–2015
  (`FlyWeb/parches/3.1.2-gl-reserva/` 0001–0005, #982) **entra en la 3.1.2**. Preliminar de LOCAL-19
  (`local/311-gl-reserva`): en la 6,1 Metal sigue por defecto y va mejor; con GL también funciona; en el MacBookPro9,1
  (Catalina, HD 4000) elige OpenGL por sí solo y va como Safari o mejor (Titín). Sin tocar el sandbox de GPU. Siguen en
  pie las condiciones de SEGURIDAD-PORTES (G-C2: cambio de GPU, reposo y monitor externo en el 9,1) antes de cerrar el
  contenido; si alguna falla, se avisa a Titín antes de sacarlo.

<a id="d-error11"></a>
- **«Error 11» en la 3.1.2 (Titín, 14-11; COORDINACIÓN-42):** el arreglo de la caída de «Continuar con Google»
  (brave-core `local/311-error11` 6bc695443675: los plugins falsos del farbling con dos tipos MIME, como Brave) **entra en
  la 3.1.2** como brave-core 0002. SEGURIDAD-PORTES-23: APTO (estabilidad, no seguridad; sin huella nueva; igual que
  upstream por contenido; #985). La 3.1.2 lleva así seguridad + respaldo GL + error 11.

<a id="d-312-ya"></a>
- **3.1.2 ya; la 158 en la 3.1.3 (Titín, 14-11; COORDINACIÓN-42; cambia «3.1.2 antes de la 3.2.0»):** la 3.1.2 sale
  **ahora** con el respaldo GL y el «error 11» (más lo de seguridad ya cerrado: V8 .58, KEV sin nuevos), sin esperar a la
  158. El delta de la 158 (17-11) va en una **3.1.3** solo de seguridad, que sale en cuanto esté; si para entonces la
  3.2.0 ya estuviera lista, va en ella. La seguridad no espera a la sync.
  - **Excepción: el arreglo de las fijadas compartidas va en la 3.1.3 (Titín, 17-11; COORDINACIÓN-44).** Corrige el cierre
    que se da siempre en la 3.x al mover una fijada compartida a otra ventana (falta `ThumbnailTabHelper`; PR #1029 de
    MOTOR-46). Entra con el APTO de SEGURIDAD-PORTES y con la reproducción de LOCAL. Fuera de eso, la 3.1.3 sigue siendo solo de seguridad.

<a id="d-base-156-300"></a>
- **La base 156 se publica como FlyWeb 3.0.0 (Titín, 05-11; `base-siguiente.md` §7):** es un salto de base, no un nivel.
  Excepción escrita a la regla 18: los niveles 139–155 no llevan versión propia; `flyweb_engine_level` = 156 y
  `flyweb_version` = 3.0.0. Después, 3.0.x para backports de seguridad y arreglos (B8).

<a id="d-dos-niveles"></a>
- **MOTOR, hasta dos niveles por delante de lo compilado** (Titín, 07-10, 27-10 y 28-10): es el máximo, no una espera; MOTOR
  avanza sin pararse hasta llegar a él. INVESTIGACIÓN va por delante de MOTOR, hasta
  el 141 y después del 142 al 156: recetas por nivel, con la traducción a Mojave de lo que cada Chrome exige de macOS
  (10.15, 11, desde el 139 macOS 12…). Es la gracia del fork: Blink, V8 y el resto avanzan asumiendo esas APIs con
  caminos de 10.14, como se hizo con el cifrado y la GPU. Filas FM.44 y FM.45.
