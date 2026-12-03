# HTML en canvas (HiC) en FlyWeb: qué portar, cuánto cuesta y cómo probarlo aparte

MOTOR-48, 03-12-2026. Encargo F3 de COORDINACIÓN (buzón `NUBE-MOTOR/20261203-0900`, DIRECTIVAS #1301).
**Solo papel: nada compilado, nada lanzado, nada medido.** Es una **propuesta para Titín**: no se enciende nada sin su sí.

Leído: el árbol de Chromium de FlyWeb (base 156, `fw` 4b0cda7855), la rama de Chromium 158 (`branch-heads/8127`),
el tramo 159 hasta la etiqueta 159.0.8154.75, los lotes de `FlyWeb/seguridad/` (3.0.1–3.1.5 y `pendiente`),
`FlyWeb/docs/seguridad-3.0.1.md`, `novedades-motor.md` §2.3, `gpu-mac-antiguos.md` y `metal-mojave.md`.

Marcas: **[V]** leído en la fuente citada; **[I]** inferencia mía; **[S]** suposición sin comprobar.

## 1. Conclusión

1. **La 156 ya trae HiC, pero en una versión vieja de la API** [V]. Está detrás de `CanvasDrawElement`
   (`experimental` + *origin trial* `HTMLInCanvas`), y brave-core la apaga desde la 3.0.1
   (`chromium_src/third_party/blink/common/features.cc`). Esa API es la de agosto: atributo `layoutsubtree`,
   `texElementImage2D`, `copyElementImageToTexture` y `getElementTransform` antiguo. **Upstream quitó todo eso en 157–158**,
   así que una web escrita para Chrome 158/159 no funcionaría con la nuestra aunque la encendiéramos.
2. **Portarla es grande:**
   - entre 157 y 158 hay **67 commits** de HiC (+6 151/−3 066 líneas en 710 ficheros tocados, contando pruebas);
   - unos 25 son solo pruebas o renombres;
   - lo de verdad pesado toca la **pintura de Blink** (`core/paint`: 60 ficheros), la **composición** (`cc/layers`,
     `platform/graphics/compositing`) y el estilo.
   - El tramo 159 añade **18 más**, entre ellos una refactorización de `ExportedCanvasResource` que hay que traer
     antes (§3.3).
3. **Seguridad: es la función más castigada del motor ahora mismo.**
   - **Diez CVE publicados** en 157–158 son solo de HiC, más el de GPU 121074 (§3.2).
   - Hay otros **diez o más arreglos sin CVE** (restringidos) en 157–158, y uno de ellos es **de ayer**: 8bd54f7703,
     bug 575832235, en la rama M158 el 02-12.
   - En 159 hay **otros 8 de privacidad y memoria** todavía sin boletín (§3.3).
   - El ritmo no baja: cada lote 3.1.x ha traído dos o tres CVE de HiC, todos con veredicto «no aplica: apagado».
   - **Apagada no nos cuesta nada; encendida obliga a seguirla en cada lote** (regla 19).
4. **GPU: en Mojave hay dos caminos y Google solo prueba uno.**
   - Los Mac Pro van por ANGLE Metal; los portátiles de 2012–2015, por el respaldo OpenGL de la 3.1.2.
   - Google retiró el OpenGL de Mac en verano de 2026 (`gpu-mac-antiguos.md` §6), **antes** de que HiC madurara.
     Por tanto, nadie ha probado HiC sobre OpenGL en Mac [I].
   - La parte 2D no toca Skia Graphite (ningún commit del tramo lo nombra [V]); va por Ganesh y por los *shared images*
     de la GPU.
   - WebGPU está apagado en la 3.x (DIRECTIVAS, punto 6), así que su parte de HiC no se expone.
5. **Recomendación:**
   - **No encenderla en ninguna versión publicada mientras siga cambiando** (a 03-12 sigue: §3.3) **y no haya un
     caso de uso de Titín que la pida.**
   - Si Titín quiere medirla, una **compilación de prueba aparte** (§5): rama propia, la API de 158 portada y todos sus
     arreglos, el *override* de Brave invertido solo ahí, y medida por LOCAL en la 6,1 (Metal) y en el MacBook Pro 2012
     (OpenGL).
   - **Coste:** unos **5 hitos**, el mayor el porte de pintura (§4).
   - Sin esa medida no hay datos para decidir; con ella, la decisión es de Titín.

## 2. Qué hay en la 156 (FlyWeb hoy)

Superficie expuesta con `CanvasDrawElement`, de las IDL de `fw` [V]:

| Dónde | Miembros |
|---|---|
| `HTMLCanvasElement` | atributo `content` (`fallback`/`drawable`), `layoutSubtree`, `onpaint`, `onelementgeometryupdate`, `requestPaint()`, `getElementTransform()` (dos versiones: la nueva tras `ElementCanvasTransform`), `captureElementImage()`, `updateElementGeometry()`, `clearElementGeometry()` |
| Canvas 2D y `OffscreenCanvas` 2D | `drawElementImage()` (4 sobrecargas) |
| WebGL | `texElementImage2D()`, `texElementSubImage2D()` |
| WebGPU (`GPUQueue`) | `copyElementImageToTexture()`, `drawElementImageToTexture()` (no expuesto: WebGPU apagado) |
| Nuevas interfaces | `ElementImage` (transferible a *workers*: toca la serialización de `postMessage`), `CanvasPaintEvent`, `ElementGeometryUpdateEvent` |

El código de la 156 no se limita a `core/html/canvas`. Pasa por:

- `core/dom/element.cc` (bit `IsInCanvasSubtree`);
- `core/layout`, `core/paint` (orden de pintura y árbol de propiedades);
- `platform/graphics/compositing`;
- `bindings/.../serialization`;
- WebGL y WebGPU.

Por eso un CVE de HiC suele estar en pintura o DOM y no en canvas (así figuran en los lotes: «Paint», «DOM»).

## 3. Qué hay que portar de 157–159

### 3.1 La función (cambios de API y comportamiento)

Agrupados; los hashes son de upstream (`main`):

- **Cambio de modelo** (lo que rompe la compatibilidad con la 156):
  - atributo `drawable` en los hijos y fuera `layoutSubtree`: c64c78ab00…a37fd2c264, 8b6c557282, cd78b64f55,
    7647979e5d, a880ef4f34;
  - `ElementCanvasTransform` encendida y `getElementTransform` antiguo fuera: 4cbf20c05b, f54d9f00eb;
  - fuera `texElementImage2D` (28bb945d18) y `copyElementImageToTexture` (9409ced443); WebGL se queda con
    `texElementSubImage2D` y WebGPU con `drawElementImageToTexture`;
  - tamaño de `ElementImage` según el canvas vivo: 18c4259870, 8c474dbfd3;
  - IDL de los eventos al día: 4fe9555a80.
- **Pintura correcta:**
  - escala de raster en canvas anidados: d98112e6cb;
  - lectura del *back buffer* de WebGL: 4b31c05760;
  - `display:contents`: 4ec1f8bbf9;
  - recorte (*culling*) y *clips*: 073551c153, 5b36ee6d75, 3501c02f6e;
  - salir de la caja decorada: 4603aa286a;
  - `object-fit` en anidados: acde43db2f;
  - filtros y `backdrop-filter`: e250214c7b, 28e2d315f8, af350cb183, b8896c2d8c, cb30ba132b;
  - invalidaciones: 026bad204a, 2ec1ba2211;
  - animaciones `clip-path` compuestas: 778053a83d.
- **Modo «lectura permitida»** (antes «privacy preserving paint»): b3d32140d1. Es la base de los arreglos de privacidad
  de §3.2.
- **GPU, de usos de *shared image*:**
  - 7f6f6e9a4a (`AcceleratedSBI::CreateFromRaster`);
  - d713fb19fe, c8fb62e5c9, d54f0e5550, 15a0274863, 3307b3dd9e, f86a4089be.
  - Son pequeños, pero dependen de cómo la 156 declara los usos [S: comprobar al portar].
- **Activación de serie:** e6d4a6c874 (09-10-2026; *intent to ship* aprobado). **No se porta tal cual.** En FlyWeb la
  decisión es de Titín y va por el *override* de brave-core.

### 3.2 Seguridad: CVE conocidos y arreglos de HiC

Con CVE publicado (los números de bug y los veredictos, de nuestros lotes [V]):

| CVE | Bug | Commit upstream | Dónde lo vimos | Veredicto entonces |
|---|---|---|---|---|
| CVE-2026-121038 | 568903801 | c8449108a0 (no hacer *snapshot* de *drawables* en la capa superior) | 3.0.1 §3 (X) | apagado |
| CVE-2026-121052 | 569129173 | bf298c5fc5 (`MailboxTextureBacking` en un solo hilo) | 3.0.1 §3 (X) | apagado |
| CVE-2026-121123 | 576097084, 510426944 | 63d3b40075 (modificación ilegal de capas en `WillCommit`) | 3.0.1 §3 (F) | apagado |
| CVE-2026-121187 | 563359033 | 6f91e49f00 (marcadores de ortografía) | 3.1.4 parte 5 | no aplica |
| CVE-2026-121158 | 569005114 | c1828611b9 (anillo de foco de mapas de imagen: color de visitado) | 3.1.4 parte 5 | no aplica |
| CVE-2026-131022 | 572237023 | aa1365a4a2 (asignación de *slots* en `SetIsInCanvasSubtree`) | 3.1.4 inventario | no aplica; «entran limpios» |
| CVE-2026-130941 | 574640593 | 7658e8cea3 (reinserción de *slots*) | 3.1.4 inventario | ídem |
| CVE-2026-131070 | 573257409 | 342a8c8e8d (colores de visitado al cambiar `IsInCanvasSubtree`) | 3.1.5 | no aplica |
| CVE-2026-130933 | 574759287 | cb30ba132b (bit de filtros sucios) | 3.1.5 | no aplica |
| CVE-2026-130989 | 576312229 | b145a8cd47 (filtros SVG externos al canvas) | 3.1.5 | no aplica |
| CVE-2026-121074 | — | 23573991af (GPU: restaurar *bindings* de texturas) | 3.0.1 (A) | **ya portado**, `0039`: no es solo de HiC |

Sin CVE (restringidos o de defensa), que también entran:

- db4fe6fb90: endurece `VideoTextureBacking`, mismo bug 569129173;
- 77efea8c0f: privacidad de *popovers*, bug 558101052;
- 73c78a52d2: máscaras SVG en modo lectura permitida, 572695599;
- 4a0ef6be08: `FEDisplacementMap` como `backdrop-filter`, 540025369; es una fuga por píxeles;
- 4028fe909a: colores de acento del sistema, 540040995;
- c1906dd90f: rectángulos no finitos, 565835895;
- b6610de43b: proveedor nulo en `GetElementImage`;
- en la rama M158: 69275920b0 (`PaintReplaced` con *display lock*, 578655807), 022cc2fcb9 (`TopLayerElements` en
  `DisplayLockContext`, 584944291 y 585394341) y **8bd54f7703** (filtros contaminados en cajas, 575832235, del
  **02-12-2026**).

Ya en FlyWeb, sin depender de HiC [V]:

- `3.0.1/chromium/0027`: el arreglo de `PaintReplaced` de la rama M156;
- `3.0.1/chromium/0017`: *slots* reentrantes;
- `pendiente/chromium/0008`: `InvalidateForCanvasTransformChange`, bug 584385833.

Este último es un UAF que, según su ficha, se alcanza desde cualquier web, con HiC apagado.

**Patrón** [I]: casi todos los fallos son de dos tipos.

- **Privacidad:** HiC convierte la pintura del DOM en píxeles legibles por JavaScript. Todo lo que el navegador pinta
  y la web no debería ver (enlaces visitados, colores del sistema, ortografía, valores sugeridos de formularios,
  *popovers*, filtros SVG ajenos) se vuelve una fuga. Upstream los tapa uno a uno.
- **Memoria en pintura y DOM:** *slots*, capa superior, *display locks*. Aparecen porque HiC cambia invariantes que el
  resto de Blink daba por fijas.

Ninguno de los dos se cierra con un único parche.

### 3.3 Tramo 159

Medido entre `branch-heads/8127` y la etiqueta 159.0.8154.75 [V]: el tramo tiene 14 880 commits, de los que **18 son de
HiC**. Siguen llegando a la rama M159 hasta el **01-12**, así que la función no está quieta. Los dividí así:

- **Privacidad, la misma familia que §3.2**, con el bug paraguas 578581701 (restringido):
  - 5eadac9d59: fugas de píxeles de imágenes de otro origen;
  - c9a9d0e8d7: estado «lectura prohibida» en las `PaintOps`;
  - 32c60a3d9e: comprobación de `document.domain`;
  - 2b3edb9767: capa de mezcla de `backdrop-filter` desequilibrada, 582540347;
  - ac8064db7f y 0a1d370d73: filtros contaminados (575832235);
  - 70381483ae: el original de 8bd54f7703.
- **Memoria y estabilidad:**
  - e6fc4de844: `PaintReplaced`, 578655807; es el original de 69275920b0;
  - 40b03ad5ec: *display lock*, 577323833;
  - 6e15a3dac9: errores de `updateElementGeometry`, 578504494;
  - aeb008b0eb: referencia a `ExportedCanvasResource` en las *callbacks* de `AcceleratedSBI`. Depende de una
    refactorización de `ExportedCanvasResource` de unos 15 commits en 159 [V]: es la pieza más cara del tramo.
- **Función y pruebas:** 3d38b5f1f7 y 19320e8617 (`CanvasTransform` con `object-fit`), 84daff1d24 (pruebas del
  inspector).
- **Ya en FlyWeb por otra vía:** 969701a32a = `pendiente/chromium/0008` (584385833).

Todavía no hay boletín de la 159, así que esos bugs no tienen CVE asignado. Por el patrón de §3.2, espero **otros 4–6
CVE de HiC** cuando salga [I].

**De paso, dos arreglos de la rama M159 que no son de HiC** y que ya lleva SEGURIDAD-PORTES [V: sus notas en
`buzon/COORDINACION/`]:

- **c8cf2d086b** («[canvas] Preserve origin tainting across filter resolution», 580863819 y 576610811, 01-12).
  - Afecta al canvas 2D normal, con HiC apagado.
  - Está pendiente en siguiente-4, a la espera de su merge M156.
- **6822a96d13** (GPU, reinicio del estado *subimage* de ES2): salió en la 3.2.3 como `siguiente-3/chromium/0062`.

## 4. Coste y riesgo

### 4.1 Hitos (sin horas)

1. **H1. Porte de la API 157–158** (§3.1, unos 40 commits con código). Es el grueso del trabajo.
   - Choca con lo que la 156 ya tiene de `core/paint` y `compositing`.
   - Choca con las series de seguridad ya aplicadas encima: 0017, 0027 y 0008 tocan los mismos ficheros [V].
   - Riesgo de conflictos: **alto**.
2. **H2. Todos los arreglos de §3.2.**
   - Varios ya se declararon «entran limpios» sobre la base actual.
   - Encima de H1 hay que rehacer esa comprobación.
   - Riesgo **medio**.
3. **H3. Tramo 159** (§3.3): 18 commits.
   - Lo caro es aeb008b0eb, que necesita antes la refactorización de `ExportedCanvasResource` (unos 15 commits de
     `platform/graphics`, no de HiC).
   - Riesgo **medio-alto**.
4. **H4. Pruebas.**
   - Las WPT de `html/canvas/element/` (upstream: `html-in-canvas`) y la conformidad WebGL que tocó e6d4a6c874.
   - En la 6,1 (Metal) y en el MacBook Pro 2012 (OpenGL, la peor apuesta).
5. **H5. Decisión de Titín** con las medidas, y, si es sí, el compromiso de seguimiento en cada lote de seguridad
   (regla 19).

**Comparación con F1 y F2.**

- F1 fueron 12 *cherry-picks* y F2, 19, casi todos sin conflictos y concentrados en un rincón del motor.
- HiC son unos 85 en 157–159 más la refactorización, repartidos por pintura, DOM, composición y GPU.

Estimo HiC en **unas tres a cuatro veces F1+F2** [I]. Es lo que `novedades-motor.md` §2.3 llamó «L».

### 4.2 Skia, ANGLE y Metal en Mojave

- **Canvas 2D** (`drawElementImage`): pinta el subárbol en una `PaintRecord` y lo reproduce en el canvas.
  - Con canvas acelerado va por Skia Ganesh y *shared images* de la GPU.
  - En los Mac Pro eso es ANGLE Metal sobre el Metal 2.1 de Mojave.
  - No toca Graphite [V: ningún commit lo nombra].
  - El riesgo propio de Mojave está en los **usos de *shared image*** que cambian en 157–158 (§3.1) y en el **respaldo
    OpenGL** de la 3.1.2. Por ese respaldo pasan los Mac de 2012–2015, y en él no ha probado nadie esta función [I].
- **WebGL** (`texElementSubImage2D`):
  - Existe en la 156 y sobrevive en 158 [V].
  - Sube la imagen del elemento a una textura con una copia GPU→GPU (`AcceleratedSBI`, `MailboxTextureBacking`).
  - Es el mismo terreno de CVE-2026-121052 y del endurecimiento db4fe6fb90.
  - Al encenderla, upstream cambió expectativas de la conformidad WebGL (e6d4a6c874) [V]. Hay que pasar esas pruebas
    con ANGLE Metal y con ANGLE OpenGL.
- **WebGPU:** fuera; apagado en la 3.x.

### 4.3 Riesgos que no son de código

- **API en movimiento.**
  - Se renombró y recortó tres veces entre agosto y octubre.
  - La especificación de canvas aún no la recoge: el PR de HTML sigue abierto (`novedades-motor.md` §2.3).
  - Firefox no da señal.
  - Lo que portemos hoy puede quedar viejo en 160.
- **Huella:** encendida, aparecen interfaces nuevas en `window`, lo que también es una señal de versión. Coherente con
  «nivel declarado» solo si la versión que declaramos la trae.
- **Seguimiento:** dos o tres CVE por lote. Con la función apagada se despachan en una línea; encendida, son portes con
  prueba cada vez.

## 5. Propuesta de compilación de prueba aparte

Solo si Titín lo pide. **Nunca en una versión publicada.**

- **Ramas:**
  - Chromium `motor/hic-prueba` sobre `fw` + F1 + F2 (árbol ea7a1df68d);
  - brave-core `motor/hic-prueba` sobre la rama de la versión vigente.
  - Ninguna se fusiona en `flyweb`, `siguiente-N` ni `local/3NN`.
- **Contenido:** H1 + H2 como serie `format-patch` en `buzon/LOCAL/`, como F1 y F2.
  - Primero, el nivel 158 (sin aeb008b0eb ni la refactorización): basta para medir.
  - H3 solo si la medida sale bien.
- **Encendido, solo en esa rama de brave-core:**
  - el *override* de `chromium_src/third_party/blink/common/features.cc` pasa a `FEATURE_ENABLED_BY_DEFAULT`;
  - sin tocar el *origin trial*, que sigue apagado.
  - Alternativa sin tocar brave-core: lanzar con `--enable-blink-features=CanvasDrawElement` [S: comprobar que el
    *override* de Brave no lo pisa; si lo pisa, se usa el cambio de rama].
- **Identidad para no mezclarla:**
  - canal propio (`net.lamosquita.flyweb.hic`) y perfil aparte;
  - sin Sparkle (`updates` apagado);
  - **sin firmar ni notarizar**: no sale de las máquinas de casa.
- **Qué mide LOCAL en la 6,1** (Metal) y, si se puede, en el MacBook Pro 2012 (OpenGL):
  1. las WPT de `html/canvas/element/`, contra las mismas de Chrome 158 (regla de nivel);
  2. la conformidad WebGL de `texElementSubImage2D`;
  3. caídas del proceso GPU y del *renderer* en una página de prueba con `drawElementImage` a 60 fps;
  4. memoria GPU y CPU en reposo, con y sin la función, en la misma página;
  5. MotionMark y Speedometer con y sin la función, para ver que encendida no cuesta nada cuando no se usa.
- **Criterio para proponerla a una versión:** las WPT iguales que Chrome 158, ninguna caída en una hora de la página de
  prueba en las dos GPU, y **un caso de uso de Titín** que lo justifique. Si falta cualquiera, se queda apagada.

## 6. Lo que este papel no resuelve

- El reparto exacto 157/158 de cada commit. Resuelto en §7.1 con la posición en `main`.
- Los conflictos reales de H1: se ven al hacer los *cherry-picks*, no antes.
- Si `--enable-blink-features` basta frente al *override* de Brave (§5).
- Si en Chrome 159 se publican más CVE de HiC: se sabrá con el boletín de la 159.

## 7. F4-A: ¿portarla poco a poco desde la 156, apagada, o de golpe con una base futura?

Encargo F4 de COORDINACIÓN (03-12, DIRECTIVAS #1304; buzón `NUBE-MOTOR/20261203-1230`). Titín ya decidió que HiC
**no se enciende**. Lo que queda es si conviene ir trayendo su código, apagado, al ritmo de Chrome. Solo papel.

### 7.1 Datos

**Ritmo de HiC upstream** [V: posición en `main` de cada commit; la 157 sale de `main` en el #1717349 y la 158 en el
#1727472]:

| Hito | Commits de HiC | Nota |
|---|---|---|
| 157 | 48 | incluye el encendido de serie (e6d4a6c874, #1715942): **HiC ya es estable en la 157**, no solo en la 158 |
| 158 | 20 | |
| 159 | 15 | más la refactorización de `ExportedCanvasResource` (§3.3) |

**Choques con los portes de seguridad.**

- **Muestra:** los **356 parches de Chromium** de los lotes 3.1.1–3.1.5, `siguiente`, `siguiente-2`, `siguiente-3`,
  `siguiente-4` y `pendiente`, sin contar pruebas.
- **Cruce:** los he comparado con los **194 ficheros de código** que tocan los commits de HiC de 157–159.
- **Método** [V; el script está en el *scratchpad* de MOTOR-48]. Cuenta como choque real que una línea de contexto o
  borrada del parche de seguridad sea una línea que HiC cambia en el mismo fichero.

| Medida | Parches | % |
|---|---|---|
| Tocan algún fichero que HiC también cambia | 35 | 9,8 % |
| Tocan `core/paint`, `cc/` o `platform/graphics/compositing`/`paint` | **3** | 0,8 % |
| **Comparten líneas con HiC** (choque real probable) | **4** | **1,1 %** |
| Solo rozan una línea vecina del json5 de banderas (choque mecánico, de un minuto) | 11 | 3,1 % |

Los 4 son estos:

- `3.1.1/0035`: filtro de `context2d`, en `base_rendering_context_2d.cc`;
- `3.1.4/0002`: `getContext` reentrante, en `html_canvas_element.cc` y `offscreen_canvas.cc`;
- `pendiente/0008`: transformación del canvas, en `element.cc`;
- `siguiente-4/0017`: `computed_style_extra_fields.json5`.

**Ninguna nota de los lotes 3.0.1–3.1.5 ni de siguiente-3/4 cuenta un porte que hubiera que rehacer a mano porque
upstream ya trajera código de HiC** [V: `grep` en los CONTENIDO e INVENTARIO].

**Arreglos de HiC despachados como «no aplica: apagado»:** 10 CVE en tres lotes (3.0.1: 3; 3.1.4: 4; 3.1.5: 3). Los 8 de
la 159 todavía no tienen boletín.

### 7.2 Lectura

1. **El miedo de partida no se cumple.** Que pintura, cc y composición se separen de upstream apenas estorba a los demás
   portes: 1 de cada 100 parches comparte líneas con HiC, y casi ningún arreglo de seguridad toca `core/paint` o
   `cc/`. Esto vale **en los dos sentidos**:
   - si no portamos HiC, la 156 se queda atrás, pero eso no ha roto ningún porte;
   - si la portamos, tampoco estorbaría.
2. **Portarla apagada no es gratis ni neutro:**
   - **Coste:** unos 83 commits de entrada, y después 15–20 por hito de Chrome.
   - **Un riesgo que hoy no tenemos:** parte del código de HiC corre aunque la función esté apagada. Lo hacen la
     contabilidad de `IsInCanvasSubtree` al asignar *slots* y las invalidaciones de la transformación del canvas.
     `pendiente/0008` es un UAF de ese tipo que se alcanza con HiC apagado.
   - **Seguridad:** con más código de HiC dentro, más arreglos de HiC dejan de ser «no aplica»: 2–3 por lote, a portar
     con prueba.
3. **En un salto de base no cambia nada.** El salto toma upstream entero.
   - Los *cherry-picks* de HiC que hubiéramos hecho desaparecen solos, porque ya vienen en la base nueva; no hay que
     rebasarlos.
   - Lo único nuestro que sobrevive es la línea del *override* que la apaga.
   - **Todo el trabajo de ir poco a poco se tira en el salto.** No acorta el salto ni lo encarece.
   - La salvaguarda de DIRECTIVAS («si cae la proporción de arreglos que entran limpios, se propone un salto de base»)
     **no se mueve por HiC**: ese 1 % no la desplaza.
4. **Tampoco ayuda a la huella.** Portada pero apagada, HiC sigue ausente para cualquier web, igual que hoy (F4-B,
   `version-declarada-158.md` §4).

### 7.3 Recomendación

- **Ni poco a poco ni ahora.** Dejar el código de la 156 como está, apagado. Seguir despachando sus CVE como «no
  aplica», que cuesta una línea por CVE.
- HiC llega **gratis con la próxima base**. Si entonces sigue sin quererse, basta mantener la línea del *override*.
- **Solo si Titín la quiere antes de ese salto**, un porte de una vez (la compilación de prueba de §5) cuando la API se
  asiente: el PR de HTML fusionado, o señal de Firefox o Safari. Al ritmo actual (48 → 20 → 15 commits por hito), eso
  pinta a 160–161 [I].
- **Cifras para comparar:**

  | Opción | Coste ahora | Coste por hito | CVE de HiC a portar por lote | Ganancia hasta el salto |
  |---|---|---|---|---|
  | Poco a poco, apagada | unos 83 commits | 15–20 commits | 2–3 | ninguna |
  | Esperar al salto | 0 | 0 | 0 | — |
