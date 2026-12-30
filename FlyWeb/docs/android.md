# FlyWeb para Android: decisiones y plan por hitos

ARQUITECTURA, 07-12-2026. Encargo de COORDINACIÓN-67 por la directiva «Android, se empieza (07-12)»
(`docs/DIRECTIVAS.md`, «Producto y plataforma»). Pone al día `plataformas.md` §3.2, que ahora remite aquí.
**Solo papel: nada compilado, descargado ni medido para Android.** Restricción de siempre: sin coste nuevo.
**Las versiones, fechas y números de este documento son propuestas para Titín.**

Marcas, como en `plataformas.md`: **[V]** leído por mí en la fuente citada; **[R]** dato del repositorio o del buzón,
con su ruta; **[F]** fuente web consultada hoy (07-12) con un buscador, sin abrir la página entera; **[I]** inferencia
mía; **[S]** suposición.

## 1. En una página

1. **Qué decidió Titín (07-12):** Google Play sí, en su cuenta; primeras versiones con la interfaz de Chromium para
   Android y nuestra marca, y después una interfaz propia de FlyWeb; se compila en la Ubuntu y se prueba en los
   emuladores de Android Studio del Mac; no hay teléfono Android y no se compra ninguno.
2. **El motor es común, la interfaz no.** Blink, V8, red, los parches de seguridad, la huella de Chrome 158 y el motor
   de los Escudos y de FlySync son C++ y sirven tal cual. Lo que es nuevo es la capa Java de Android.
3. **Se parte de nuestro FlyWeb, no de un Chromium limpio** (§1.1, corregido el 07-12). El árbol es el de la 3.3.0
   (brave-core `local/330`, nuestro chromium con las series, la seguridad y Flynk 158). De Chromium solo se toma la
   «carcasa» Java de Android (la interfaz) para la primera versión. La razón es que la capa Java de Brave que hay en
   nuestro árbol es la de Brave 1.69, para Chromium 128, y nadie la ha portado a la 156 [V].
4. **La máquina basta.** U1 compiló la 156 oficial para Linux desde cero en 1 h 40 min, con un pico de 24,3 GB y
   41 GB de disco [R: buzón `COORDINACION/20261123-0032-D8-LINUX-5-U1-medida.md`]. Para Android, con `symbol_level`
   menor que 2, Chromium reserva 20 GB por enlace, menos que los 30 de Linux [V: `concurrent_links.gni:34-42,108-113`].
   **Lo que hay que mirar es el disco:** quedaban 143 GB libres el 24-11 y desde entonces se han compilado la 3.2.2, la
   3.2.3 y la 3.3.0 de Linux.
5. **Primer paso: A1, con nuestro árbol** (§1.1; sustituye al de §10 con la 156 sin parches). Compilar para Android
   nuestro FlyWeb en la Ubuntu, en una carpeta aparte, contar lo roto y abrir el APK en el emulador de la 7,1. No toca
   nada de lo publicado. Lo encarga COORDINACIÓN a D8-LINUX cuando Titín lo vea.
6. **Lo que tiene que decidir o contestar Titín**, en §9: si su cuenta de Play está obligada a la prueba de 12 personas
   durante 14 días, en qué Mac está Android Studio, quién guarda la clave de subida a Play y cuándo empieza a diseñar la
   interfaz propia.

## 1.1 De qué se parte: nuestro árbol (respuesta a Titín, 07-12)

Titín: «nuestro flyweb es una base de brave no solo chromium y eso es lo que quería, incluso mi versión de flynk
adaptada». **Es así.** La primera versión de este documento no lo dejaba claro.

**El producto es FlyWeb, con nuestro Brave y nuestro Flynk.** Para Android se compila el mismo árbol que la 3.3.0 de
Mac y Linux: nuestro brave-core (`local/330`, Brave 1.98.63 con la poda y nuestros cambios), nuestro chromium (series,
seguridad, huella 158) y nuestra V8. **El Chromium «sin parches» de A1 era solo una medida de la máquina**, como U1 en
Linux. Se cambia (abajo).

**Qué va en Android y qué es solo de Mac (Flynk):**

| Parte | ¿En Android? |
|---|---|
| Motor Flynk 158: Blink, V8 y red al nivel de Chrome 158, con la huella de Chrome 158 | **Sí**, el mismo código |
| Parches de seguridad (todas las tandas) | **Sí** |
| Privacidad de Brave y nuestra: Escudos y sus listas, protección contra huella, sin servicios de Brave ni de Google | **Sí**, el motor. Los paneles, propios (§3) |
| FlySync (cliente y servidor) y el cifrado `fw1` | **Sí**. Cambia solo dónde se guarda la clave |
| Marca, idiomas e identidad (`net.lamosquita.flyweb`) | **Sí** |
| Capa de Mojave y Catalina (traducir a macOS 10.14, ANGLE sobre Metal 2.1, Dawn) | **No**: es solo de Mac. Ya va marcada así para que Linux y Android compilen sin ella [R: `base-siguiente.md:153-155`] |
| Sparkle, llavero de macOS, DMG, notarización | **No**. En Android actualiza Play |

Dicho sin jerga: **lo que hace FlyWeb por dentro va entero**; lo que hace falta para que funcione en Macs viejos se
queda en el Mac.

**¿Compila hoy nuestro brave-core para Android? Todavía no, y hay que medir cuánto falta** [V: `git` sobre
`origin/local/330`, comparado con `v1.69.168`]:

- **La parte nativa (C++)** casi no se tocó. La poda no entró en los bloques de Android, y en `browser/`, `components/` y
  `chromium_src/` siguen 317 ficheros de Android. Calculo que compila con arreglos [I].
- **Los parches de Android sobre Chromium** bajaron de 56 en la 1.69 a 23 en la 3.3.0: 33 se cayeron al portar a la 156
  (12 de ellos marcados «otra plataforma» en `brave-propio.md` §11.2) [V].
- **La capa Java (`android/`) es la de Brave 1.69 sin portar.** Tiene los mismos 1 665 ficheros que la 1.69 y solo 87
  cambiados (la marca). Le faltan 28 versiones de Chromium. Además, 354 de sus ficheros nombran lo que la poda borró en
  escritorio (Wallet, Rewards, VPN, News, Ads, Leo).

**Las dos vías para la interfaz** (la decide Titín con los números de A1):

- **(a) Carcasa de Chromium + nuestro motor.** Es lo que propone §3: la interfaz de Chromium para Android, nuestra
  marca, naranja y violeta, y Escudos y FlySync como páginas internas. Es la vía más barata de mantener. Hace falta
  desenganchar la capa Java de Brave de la app, con un parche pequeño [I].
- **(b) Interfaz de Brave para Android, adaptada.** Esta vía no tomaría la capa de la 1.69. Tomaría la de **Brave
  1.98.63**, que ya está hecha para Chromium 156, como se tomó a Brave 1.98 de «donante» en escritorio (B2). Sale
  con aspecto de Brave desde el primer día (panel de Escudos, ajustes, NTP). Pero hay que quitarle Wallet, Rewards,
  VPN, News y Leo, y mantener sus 115 clases que reescriben Chromium en cada base. Como no seguimos a Brave por número
  (DIRECTIVAS, 22-10), ese porte sería nuestro en cada base. La capa de la 1.98.63 no está descargada en la 7,1 [V].

Mi recomendación sigue siendo **(a)**: Titín quiere rediseñar la interfaz y, para eso, la carcasa de Chromium es la
base más ligera. Pero **(b) es viable y no la descarto sin medirla**. Si al medirla salen pocos errores, da una
primera versión «FlyWeb de Brave» antes.

**A1, cambiado: con nuestro árbol** (lo encarga COORDINACIÓN cuando Titín lo vea; Titín dijo el 07-12 «A1 todavía
no»):

1. El árbol de la 3.3.0 que ya usa la Ubuntu para Linux, **en una carpeta aparte**, con `target_os = ['linux',
   'android']` y la bajada de las dependencias de Android (ficheros oficiales de Chromium).
2. `-k 0`, x64, Release, contando lo roto por separado: C++ de brave-core, parches de Android y Java de la 1.69 (método P2).
3. Si lo nativo compila: APK x64 con la carcasa de Chromium (vía a) para abrirlo en el emulador de la 7,1.
4. Medir lo mismo que U1: tiempo, RAM y disco. El AAB arm64 oficial, cuando el x64 arranque.
5. Opcional, con el sí de Titín para bajarlo: contar los errores de la capa Java de Brave 1.98.63 (vía b) sobre el
   mismo árbol.

Coste: **lo mismo de máquina que el A1 limpio**, una compilación de 1,5–2 h [S, por U1 y la 3.3.0-56], porque las
fuentes ya están en la Ubuntu. Solo se bajan las dependencias de Android. A cambio, el informe ya es el porte real
(lo que antes era A2), no una medida de laboratorio. **A1 y A2 se juntan.** Si lo roto en C++ es mucho, la medida
limpia de la 156 sirve de control y se hace después.

## 2. Por qué Chromium para Android «solo se compila en Linux»

Lo dice la propia guía de Chromium [V: `docs/android_build_instructions.md:16-24` del árbol 156]:

- «An x86-64 machine running Linux with at least 8GB of RAM. More than 16GB is highly recommended», y al menos 100 GB
  libres;
- «Building the Android client on Windows or Mac is not supported and doesn't work».

No es por el lenguaje. Chromium usa sus propias herramientas: compilador, enlazador, SDK y NDK de Android, empaquetado y
`r8`, todo fijado por versión y descargado por `gclient` solo para Linux x86-64. Android Studio compila apps con Gradle
y no sabe compilar un proyecto de GN como Chromium [I]. La otra app de Titín sí se compila en el Mac porque es una app
normal de Gradle.

**Reparto propuesto:**

| Dónde | Qué |
|---|---|
| Ubuntu de D8-LINUX (i9 de 13.ª, 32 hilos, 30 GB, NVMe de 271 GB [R]) | Compilar: APK x86_64 para el emulador y AAB arm64 para Play |
| Mac de Titín con Android Studio | Probar el APK en los emuladores de móvil y tableta (`adb install`). No compila nada de Chromium |
| Play Console (cuenta de Titín) | Pruebas en aparatos reales que no tenemos (§5) y publicación |

**Arquitecturas** [V: `android_build_instructions.md:150-184`, `android_emulator.md:1-11`]:

- el emulador de un Mac Intel ejecuta imágenes **x86_64**, y el APK para él se compila con `target_cpu = "x64"`. La
  guía de Chromium lo dice así: los emuladores ARM «are so slow that they are not worth your time»;
- Play exige 64 bits, y casi todos los teléfonos son **arm64** (`target_cpu = "arm64"`). Ese binario **no se puede
  probar en el emulador de un Mac Intel**. Se prueba con las herramientas de Play (§5);
- son dos carpetas de salida y dos compilaciones. Una tanda de seguridad compila las dos.
- `chrome_public_apk` y `chrome_public_bundle` piden como mínimo Android 10 (`minSdkVersion=29`) [V:
  `android_build_instructions.md:209-212`].

**Lo que no sé del Mac de Titín:** si Android Studio está en la 7,1 o en otro Mac, qué versión es, y si sus imágenes
x86_64 llegan a Android 16 (API 36). Para A1 basta con que haya una imagen x86_64 de Android 10 o posterior. Lo
miramos solo si COORDINACIÓN lo pide. Aviso [F]: Apple ha dicho que macOS 27 ya no funcionará en Mac Intel. El emulador
de Android para Mac Intel funciona hoy, pero no sabemos hasta cuándo.

## 3. Interfaz: de la de Chromium a «su» FlyWeb

### 3.1 Tres capas

| Capa | Qué es | De dónde sale |
|---|---|---|
| **Motor** (C++) | Blink, V8, red, sandbox, parches de seguridad, huella de Chrome 158 (`sec-ch-ua` con plataforma «Android»), motor de los Escudos (adblock y listas de `components.flyweb.lamosquita.net`), cliente de FlySync y cifrado `fw1` | El mismo árbol que Mac y Linux |
| **Pegamento** (Java, poco) | Que la app arranque con nuestra marca, nuestros servicios y nuestros ajustes por defecto, y dé entrada a las páginas de FlyWeb | Nuevo, en parches propios pequeños, como la capa de Mojave: un módulo `Flynk-Platform: android` |
| **Interfaz** (Java y recursos) | Barra, pestañas, menú, nueva pestaña, ajustes | 1.ª versión: la de Chromium con nuestra marca. Después: la que diseñe Titín (§3.3) |

### 3.2 Qué se reutiliza del escritorio

- **Escudos:** el motor y las listas, tal cual. El panel se puede hacer como página interna (WebUI), igual que las de
  escritorio, en vez de con las 10 clases Java de Brave [V: `android/java/.../shields`]. Chromium para Android ya
  muestra páginas internas, como `chrome://flags` [I]. Así la misma página sirve en Mac, Linux y Android.
- **FlySync:** el cliente es C++ y el servidor no cambia. La página `flyweb://settings/flysync` puede ir en WebUI con
  la misma lógica. Lo único propio de Android es dónde guardar la semilla: el almacén de claves de Android, igual que
  en Linux fue un fichero o el llavero del escritorio (U3).
- **Colores de las DIRECTIVAS (04-12):** naranja como color destacado, violeta como segundo color y botones naranjas
  con texto negro. En la capa Java se ponen en el tema de la app; en las páginas WebUI ya los traen. Propongo **apagar
  los colores dinámicos de Android (Material You)** para que el naranja sea siempre el de FlyWeb [I]. Lo decide Titín.
- **Marca e idiomas:** nombre, iconos y cadenas por el mismo camino que en escritorio (`chromium_strings.grd`, sin
  editar `.xtb` a mano). El paquete se llama `net.lamosquita.flyweb`, como el bundle id del Mac (identidad fija).
- **Qué no se reutiliza:** Sparkle, el llavero de macOS, el DMG, el appcast y el repositorio `apt`.

### 3.3 Qué tendría que diseñar Titín

Con prototipos en HTML a tamaño de móvil y de tableta, como `prototipo-ntp`, que se le enseñan en el navegador o en el
emulador antes de programar (regla «lo visible, con el visto bueno de Titín»):

1. **Icono adaptable y pantalla de arranque** (Android recorta el icono en círculo, cuadrado o gota).
2. **Barra:** arriba o abajo en el móvil; qué botones lleva (Escudos, pestañas, menú).
3. **Pestañas:** cuadrícula o lista en el móvil; tira de pestañas en la tableta.
4. **Nueva pestaña:** fondos y mosca de escritorio, adaptados al vertical. **Pasa a A3** (Titín, 30-12-2026; §3.4).
5. **Menú y ajustes:** qué entradas quedan; dónde van FlySync y Escudos.
6. **Emparejar FlySync** desde el móvil: código QR o palabras.
7. **Modo claro y oscuro**, con el naranja y el violeta. **Pasa a A3** (Titín, 30-12-2026; §3.4).

### 3.4 Cómo llegar ahí sin la capa de Brave

- **I1** (versiones de A3 a A6): la interfaz de Chromium con nuestra marca, colores y Escudos y FlySync en WebUI.
- **I2** (diseño): Titín diseña con un agente de interfaz (la fila INTERFAZ futura del tablero) sobre capturas de I1.
  Es papel y prototipos, sin compilar.
- **I3** (programar): se cambian las piezas Java de Chromium que toque, en parches propios agrupados por pantalla. De
  Brave solo se coge una pieza concreta si encaja y sale más barata que escribirla, nunca la capa entera.

**Decisión de Titín (30-12-2026), después de probar la versión de A1 en el emulador:** «hay que añadir todos los colores de
diseño y fuentes si es posible para que siga la misma linea, pero podemos seguir». Los colores, la pestaña nueva (fondos,
mosca y contadores) y las fuentes se adelantan de I2/I3 a **A3**. La pestaña nueva se programa cuando Titín dé su sí a la
maqueta. El rediseño de las demás pantallas sigue en I2/I3.

Riesgo [I]: cada cambio en la interfaz Java de Chromium es un parche más que mantener cuando subamos de base. Cuantas
más cosas vayan en WebUI (comunes con escritorio) y menos en Java, más barato sale.

## 4. Requisitos de Google Play

Comprobados hoy con el buscador [F]. Las fechas son de Google y las ha movido más de una vez.

| Requisito | Qué pide | Qué supone para nosotros |
|---|---|---|
| Nivel de API | Desde el 31-08-2026, apps nuevas y actualizaciones con **API 36** (Android 16) ([target-sdk](https://developer.android.com/google/play/requirements/target-sdk)) | La 156 ya compila con su SDK; hay que comprobar el `targetSdkVersion` que sale en A1 [S]. Cada agosto sube un nivel: cuenta en el calendario de cada base |
| Formato | **AAB** (Android App Bundle), 64 bits | `chrome_public_bundle` arm64 [V] |
| Páginas de 16 KB | Desde el **1-02-2027**, no se pueden publicar actualizaciones de apps con código nativo que no lo admitan ([page-sizes](https://developer.android.com/guide/practices/page-sizes)) | Chromium es casi todo código nativo: hay que comprobarlo en A1 y en cada base [S] |
| Optimización de DEX | Desde **febrero de 2027**, para apps con más de 10 MB de DEX ([17492799](https://support.google.com/googleplay/android-developer/answer/17492799)) | Un navegador puede superarlo [I]. Comprobarlo en A4 |
| Firma | Con AAB, la clave que firma la app la guarda Google (Play App Signing); nosotros firmamos la **subida** [S: no lo he vuelto a mirar hoy] | **Choca con «la firma, en bak»**: propongo que la clave de subida viva en bak como las demás. La de la app, la decide Titín (§9) |
| Prueba cerrada | Cuentas **personales creadas después del 13-11-2023**: 12 personas apuntadas 14 días seguidos antes de producción ([14151465](https://support.google.com/googleplay/android-developer/answer/14151465)). Las cuentas de organización no la necesitan | **Se lo preguntamos a Titín** (§9). Un blog dice que se pide por app y no por cuenta [F, sin confirmar]: haber publicado otra app no la quitaría |
| Datos del desarrollador | La tienda ya muestra los de la cuenta de Titín | Decidido (07-12): se acepta. **En el repo, la web y los servidores siguen prohibidos**; tampoco van en la ficha de la tienda que redactemos nosotros |
| Política | No se puede descargar código ejecutable fuera de Play ([9888379](https://support.google.com/googleplay/android-developer/answer/9888379)) | No hay Sparkle ni `apt`: §7 |

## 5. Sin teléfono: qué cubre el emulador y qué no

**El emulador x86_64 del Mac cubre:** que arranca, las páginas, claude.ai, los Escudos, FlySync, la huella declarada,
la marca, los idiomas, móvil y tableta, giro, modo oscuro, permisos y versiones de Android de la 10 a la 16.

**No cubre** [I]:

1. **El binario arm64**, que es el que se publica. El JIT de V8 y su sandbox generan otro código en ARM. Un fallo
   que solo esté en arm64 no se ve en x86_64.
2. **GPU real.** El emulador dibuja con la GPU del Mac. Adreno, Mali y PowerVR, con sus drivers de Vulkan y GLES, son
   otra cosa, y ahí se concentran los fallos de GPU de Chromium.
3. **Memoria y batería de un teléfono real:** Android cierra pestañas por falta de memoria, y cada fabricante tiene su
   ahorro de energía (Samsung, Xiaomi).
4. **Red móvil real**, sensores, cámara para el QR y pantallas raras (plegables, muescas).
5. **La instalación y la actualización desde Play**, que solo se ven con Play.

**Cómo se cubre sin comprar nada:**

- **Prueba interna de Play** (hasta 100 personas, sin revisión larga): instala desde Play el AAB arm64 de verdad. La
  puede usar cualquier familiar o amigo con Android; no hace falta que sea de Titín.
- **Informe previo al lanzamiento de Play:** al subir a una pista de pruebas, Google abre la app en varios teléfonos
  reales y devuelve capturas, caídas y avisos de accesibilidad [S: lo conozco, no lo he vuelto a mirar hoy]. Cubre en
  parte los puntos 1, 2 y 5.
- **Firebase Test Lab**, con su cuota gratuita diaria de pruebas en aparatos reales [S]. Sirve para una batería corta
  en arm64.
- **Prueba cerrada** de 12 personas durante 14 días, si la cuenta la exige: además de requisito, es la prueba de uso
  real. Hay que tener la lista de 12 antes de A6.
- **V8 en arm64 en la Ubuntu:** la d8 se puede compilar para arm64 en modo simulador en una máquina x64 [I]. Así
  D8-LINUX pasa los `regress` de las tandas también por la parte de ARM, sin aparato.

## 6. Hitos (A1–A6, revisados) y quién hace qué

Los tamaños son orientativos [S] hasta que A1 dé datos, como pasó con U1. Desde el 07-12, A1 incluye lo que era A2 (§1.1).

| Hito | Qué | Quién (lo encarga COORDINACIÓN) | Puerta | Tamaño |
|---|---|---|---|---|
| **A1** (= A1 + A2 antiguos; §1.1) | **Nuestro FlyWeb para Android:** el árbol de la 3.3.0 con `-k 0`, contando lo roto (C++ de brave-core, parches de Android, Java de Brave 1.69). APK x64 con la carcasa de Chromium y abrirlo en el emulador de la 7,1. Tiempo, RAM y disco | D8-LINUX compila; MOTOR arregla brave-core; ARQUITECTURA decide con los números; Titín elige la vía (a) o (b) | No cabe en disco o lo roto en C++ es demasiado: se para y se mide la 156 limpia como control | 1 compilación de 1,5–2 h [S], más la bajada de Android; los arreglos, sin cifra hasta medir |
| **A3** | **I1:** marca, `net.lamosquita.flyweb`, naranja y violeta, Escudos con nuestras listas, FlySync y su clave en el almacén de Android, huella 158 «Android». Páginas WebUI comunes con escritorio. Desde el 30-12: también la pestaña nueva y las fuentes de FlyWeb (§3.4) | MOTOR (brave-core), D8-LINUX (compilar y probar), SEGURIDAD-PORTES revisa (regla 17) | Titín ve capturas del emulador (regla de lo visible) y da su sí a la maqueta de la pestaña nueva | Medio |
| **A4** | **Play:** AAB arm64, API 36, 16 KB, DEX, clave de subida en bak, ficha de la tienda sin datos nuestros, formulario de seguridad de datos, página de privacidad de Android en la web | ARQUITECTURA (papel), SERVIDOR-LOCAL (web), Titín (Play Console) | La pista interna acepta el AAB | Medio |
| **A5** | **Pruebas:** emuladores (móvil y tableta, Android 10 y 16), pista interna, informe previo al lanzamiento, Test Lab, `regress` de d8 en arm64 | D8-LINUX, Titín (emulador), quien Titín elija (pista interna) | Sin caídas en el informe previo; claude.ai completo | Medio |
| **A6** | **Prueba cerrada y producción**, con el número de versión que decida Titín | Titín (Play Console), COORDINACIÓN | 12 × 14 días si aplica; dos tandas de seguridad en plazo antes de abrir otra plataforma | Calendario: 14 días o más |
| I2, I3 | Interfaz propia, sin lo adelantado a A3 (§3.4) | Titín con INTERFAZ; MOTOR y D8-LINUX para programar y compilar | Cada pantalla, con su sí | Sin cifra hasta el diseño |

**Cambios frente a `plataformas.md` (13-11):** A1 mide también el APK x64 y lo abre en el emulador. A2 ya no es
«decidir la interfaz», porque Titín la decidió: ahora mide el motor sin la capa de Brave. A3 incluye la marca. A5 ya no
habla de teléfonos reales: son el emulador y las herramientas de Play. La interfaz propia va aparte, en I2 e I3.

**Agentes:** COORDINACIÓN encarga y traslada. D8-LINUX compila y mide, y no hace commits (sus notas van por Drive).
MOTOR lleva brave-core en Android. SEGURIDAD-PORTES añade la clase Android al triaje (§8). LOCAL y PUBLICACIÓN siguen
con Mac: Android no ocupa la 7,1. SERVIDOR-LOCAL lleva la web. ARQUITECTURA vuelve tras A1 y en A4.

## 7. Actualizaciones: solo por Play

- No hay Sparkle ni `apt`: Play actualiza la app, y la política de Play prohíbe que la app se baje código propio.
- Tampoco se ofrece el APK en nuestra web. Sería una segunda vía que mantener y firmar.
- **Lo que se pierde:** el control del plazo. Cada versión pasa la revisión de Play, de horas a días [S]. El plazo de
  48 h de un KEV (`docs/SEGURIDAD.md`) **no se puede prometer en Android**. Se publica en cuanto Play lo deje y se dice
  en la página de seguridad.
- **Lo que se gana:** se puede publicar por fases (un porcentaje de usuarios primero) y parar la fase si algo falla.
- La «actualización real» que en Mac se prueba con Sparkle aquí se prueba subiendo dos versiones seguidas a la pista
  interna.

## 8. Qué añade Android a cada tanda de seguridad

1. **Triaje:** la clase N (otras plataformas) deja de descartar lo de Android: interfaz de Chrome para Android,
   intents, Custom Tabs, descargas, autorrelleno y código Java. También lo de GLES y Vulkan de ANGLE [R:
   `seguridad-3.0.1.md:35-44`]. Calculo un 10–20 % más de parches por tanda que mirar [I: misma estimación de
   `plataformas.md` §2.3]; con Linux ya publicado, parte de ese aumento ya lo pagamos.
2. **V8 en arm64:** los `regress` de d8 también en modo simulador arm64 (§5).
3. **Dos compilaciones más** en la Ubuntu (x64 de prueba y arm64 para Play), con el tiempo que mida A1. Como Linux,
   dependen de que Titín tenga arrancada la Ubuntu.
4. **Pruebas:** emulador, pista interna e informe previo al lanzamiento.
5. **Revisión de Play**, que no controlamos.
6. **Nada de Brave Android que portar:** como no llevamos su capa Java, sus arreglos de interfaz Android no entran. Los
   de privacidad se miran como en escritorio (regla 20).

## 9. Lo que decide o contesta Titín

1. **¿Tu cuenta de Google Play es personal y la creaste después del 13-11-2023?** Si es así, hacen falta 12 personas
   con Android apuntadas 14 días seguidos antes de producción, probablemente también para FlyWeb aunque ya publiques
   otra app. ¿Tendrías esas 12?
2. **¿En qué Mac está Android Studio?** (y, si es fácil, qué versión). Basta con una imagen x86_64 de Android 10 o
   posterior. Si es la 7,1, A1 no la ocupa: el emulador solo abre un APK.
3. **Claves de Play:** propongo que la clave de subida viva en bak. ¿Dejas a Google la clave que firma la app (lo
   normal en Play App Signing) o subimos una nuestra y guardamos copia en bak?
4. **Colores dinámicos de Android:** ¿apagados, para que el naranja sea siempre el de FlyWeb? (propuesta).
5. **Cuándo empezar I2** (diseñar la interfaz propia): propuesta, con las primeras capturas de I1, después de A3.
6. **Número de versión** de la primera de Android y si se publica como beta: cuando llegue A6.

**Respuestas de Titín (07-12-2026):**
1. La cuenta de Play es **de empresa (comercial)** y ya publica otra app: no aplica lo de 12 probadores durante 14 días.
2. Android Studio está en la **7,1**.
3. Las claves de Play y cómo se sube ya están resueltas en la 7,1 (las usa otro proyecto suyo, cuyos agentes saben
   dónde están). Se seguirá ese mismo camino; su ubicación no se escribe en este repo.
4. Colores dinámicos de Android: **apagados**.
5. I2: de acuerdo con la propuesta.
6. **A1 todavía no:** antes hay que ver cómo encaja Android en la Ubuntu actual, con sus limitaciones.

## 10. Primer paso: A1, barato y sin riesgo

> **Sustituido el 07-12 por el A1 con nuestro árbol de §1.1.** Lo de abajo (la 156 sin parches) queda como medida de
> control, solo si el A1 con nuestro árbol falla en C++.

Encargo para D8-LINUX, **a través de COORDINACIÓN** (ARQUITECTURA no encarga a nadie):

0. `df -h` del NVMe y `free -g`, en el informe. **Si quedan menos de 100 GB libres, parar y avisar.** No se borra nada:
   lo que sobre, con lista nominal para Titín, como siempre.
1. **Carpeta aparte** (por ejemplo `~/android-a1/`). No se tocan la de la Release de Linux, `~/d8-trabajo`, las
   `out/Release-*`, el repositorio `apt` ni nada publicado. Código: la misma 156 de U1 (156.0.8078.120 [R]), sin
   parches. Si el árbol de U1 sigue en el disco, se copia en local y se añade `target_os = ['linux', 'android']` al
   `.gclient` antes de `gclient sync` [V: `android_build_instructions.md:84-100`]; si no, `fetch --no-history android`.
   La bajada de Android son ficheros oficiales de Chromium; con la red de casa, horas [R: U1 tardó 7 h 45 min en 30 GB].
2. **Dos carpetas de salida:**
   - `out/A1-x64`: `target_os="android"`, `target_cpu="x64"`, `is_debug=false`, `is_component_build=false`,
     `symbol_level=0` → `chrome_public_apk`;
   - `out/A1-arm64`: `target_os="android"`, `target_cpu="arm64"`, `is_official_build=true`, `symbol_level=1` →
     `chrome_public_bundle`.
3. **Medir igual que U1:** servicio con `MemoryHigh=26G`, `-j` como en la 3.3.0 (20), muestras cada 20 s. Tiempo,
   memoria y disco de cada una; `targetSdkVersion` y alineación de 16 KB de las `.so`, si se pueden leer sin
   herramientas nuevas.
4. **Pasar el APK x64 al Mac** (Drive o SMB) para abrirlo en un emulador (Android 10 o posterior):
   `adb install ChromePublic.apk`, abrir cinco páginas y claude.ai, y anotar qué pasa. Lo hace Titín o el agente que él
   diga en ese Mac.
5. **Nada se firma, se sube ni se publica.** Ni Play ni web.

**Qué sale:** si la máquina y el disco bastan para Android, cuánto añade a cada tanda y si el emulador del Mac sirve.
Con eso, ARQUITECTURA cierra A2.

## 11. Fuentes y límites

- **Leído por mí [V]:** `~/proyectos/chromium-156/src/docs/android_build_instructions.md` (requisitos, conversión de
  un checkout de Linux, `target_cpu`, objetivos), `docs/android_emulator.md`,
  `build/toolchain/concurrent_links.gni`; `android/` de brave-core en `origin/local/330` (`git ls-tree`).
- **Del repositorio y el buzón [R]:** U1 (`buzon/COORDINACION/20261123-0032-D8-LINUX-5-U1-medida.md`), U2
  (`…20261123-2050-D8-LINUX-6-U2-informe.md`), piloto P1 (`…20261124-1415-D8-LINUX-6-piloto-P1.md`: 143 GB libres) y
  la 3.3.0-56 de Linux (`…20261207-1800-D8-LINUX-6-estado-3.3.0-56.md`: 56 734 pasos en 4 680 s con `-j 20`).
- **Web [F], hoy, con un buscador, sin abrir cada página entera:** API 36 desde el 31-08-2026; 16 KB desde el
  1-02-2027; 12 × 14 para cuentas personales posteriores al 13-11-2023; macOS 27 sin Mac Intel. No he encontrado que el
  emulador haya dejado los Mac Intel.
- **Sin verificar:** disco libre hoy en la Ubuntu; qué Mac y qué Android Studio tiene Titín; fecha y tipo de su cuenta
  de Play; si las imágenes x86_64 de API 36 están en el gestor del SDK; la cuota gratuita de Test Lab; si el
  `targetSdkVersion` y las `.so` de la 156 ya cumplen API 36 y 16 KB; cuánto de brave-core nativo compila para Android
  (A2).
