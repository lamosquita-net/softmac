# Directivas de fondo

Lo que no cambia de una tarea a otra. Cada directiva: 2–4 líneas, fecha y enlace al documento largo, que manda si hay
duda. Cambiar una directiva es decisión del HUMANO (Titín) y se anota aquí con fecha. Lo diario está en
[`TAREAS.md`](TAREAS.md); el historial, en [`TAREAS-archivo.md`](TAREAS-archivo.md).

**Cómo está organizado (07-12-2026):** este fichero es solo el índice de lo vigente: una línea por directiva, con su
fecha, un resumen y el enlace a su texto completo, que manda. El texto literal de las vigentes está en
[`DIRECTIVAS-texto.md`](DIRECTIVAS-texto.md), por las mismas secciones; las superadas o cumplidas, en
[`DIRECTIVAS-archivo.md`](DIRECTIVAS-archivo.md). Una directiva nueva se escribe entera en `DIRECTIVAS-texto.md`
y aquí se añade su línea.

- **NADA de datos personales del HUMANO, en ningún sitio** (Titín, 10-10 y 02-12-2026, «que quede grabado a fuego»):
  ni en el repo, ni en la web, ni en los servidores, ni en texto ni en imagen. **El aviso legal no los necesita**:
  titular «lamosquita» y contacto admin@lamosquita.net. No se proponen, no se piden y no se preparan vías para
  ponerlos; solo si Titín pide él mismo un dato concreto para algo concreto. Fuente: primera regla fija de
  [`CLAUDE.md`](../CLAUDE.md).

## Idea rectora

- La del 20-10 («la 128 es la última base») quedó superada por la base 156 ([archivo](DIRECTIVAS-archivo.md#d-idea-128)).
  Línea vigente: **Después de la 3.0.0: nuestro fork a nuestro ritmo** ([texto](DIRECTIVAS-texto.md#d-nuestro-ritmo)).

## Producto y plataforma

- **Android, se empieza** (07-12): tras la 3.3.0 en Mac y Linux. Google Play en la cuenta de Titín; primero la interfaz de Chromium con nuestra marca y después la propia; compila la Ubuntu, pruebas en emuladores del Mac. [texto](DIRECTIVAS-texto.md#d-android)
- **Con cada versión publicada, la web y los README al día** (07-12): en el mismo encargo: `FlyWeb/web/`, `README.md`, `FlyWeb/README.md` y `docs/entorno-mojave.md`; las notas antiguas no se tocan. [texto](DIRECTIVAS-texto.md#d-web-readme)
- **NADA de datos personales del HUMANO, en ningún sitio** (10-10 y 02-12): completa y literal al principio de este índice. [texto](DIRECTIVAS-texto.md#d-datos-personales)
- **Mínimo garantizado: macOS 10.14 Mojave, Intel x86_64; nada que exija AVX** (20-10): Monterey «debería» funcionar, sin garantía; en el appcast, `sparkle:minimumSystemVersion` 10.14.0. [texto](DIRECTIVAS-texto.md#d-mojave)
- **Criterio de aceptación: claude.ai funciona por completo** (sin fecha): es la vía elegida para usar Claude en Mojave. [texto](DIRECTIVAS-texto.md#d-claude-ai)
- **Identidad fija** (sin fecha): empresa `lamosquita`, producto FlyWeb, bundle id `net.lamosquita.flyweb[.canal]`: no se cambia sin migración. Marca Brave fuera; MPL-2.0 y `about:credits` se cumplen. [texto](DIRECTIVAS-texto.md#d-identidad)
- **Privacidad por encima de Brave** (regla 20, 17-10): lo que Brave apaga no se porta y MOTOR propone apagar lo que sirva para huella; servicios propios, nada pasa por servidores de Brave. [texto](DIRECTIVAS-texto.md#d-privacidad)
- **Brave no se sigue por número** (22-10): de Brave solo interesa la privacidad; INVESTIGACIÓN-MOTOR estudia lo que publiquen y solo se porta lo importante, con consenso. [texto](DIRECTIVAS-texto.md#d-brave-numero)
- **Solo se incorpora lo que aporta funcionalidad real** (22-10): lo que sube el coste sin aportar no entra (como Leo). Caso abierto: el widget de búsqueda de la NTP. [texto](DIRECTIVAS-texto.md#d-funcionalidad-real)
- **Apagar, no borrar, mientras fusionemos Brave** (20-10): Leo y parecidos, apagados; asistentes de IA, como extensión. Acotada por «Poda de Brave» (03-11) y «Brave: fuera todo» (05-11). [texto](DIRECTIVAS-texto.md#d-apagar-no-borrar)
- **El diseño visual aprobado no se toca sin que Titín lo vea antes** (26-10): NTP, fondos, iconos, colores y textos aprobados no cambian sin una captura y su sí. [texto](DIRECTIVAS-texto.md#d-diseno-aprobado)
- **Lo visible, con el visto bueno de Titín antes de publicar** (27-10): LOCAL deja DMG y capturas antes y después; PUBLICACIÓN espera su sí. Sin cambios visibles, se publica sin preguntar. [texto](DIRECTIVAS-texto.md#d-visible)
- **Versión visible sin Brave ni Chromium** (26-10): «Información de FlyWeb» y `flyweb://version` no los nombran; solo `about:credits`. La base real, en la documentación. [texto](DIRECTIVAS-texto.md#d-version-visible)
- **Compatible con Mojave = funciona igual en Mojave, traducido** (27-10): lo que la base hace con APIs de 10.15+ tiene en Mojave un camino de 10.14. Nada del chip T2 ni del Secure Enclave. [texto](DIRECTIVAS-texto.md#d-compatible-mojave)
- **Cifrado por software, estándar, modular y con la CPU** (27-10): AES-256-GCM como objetivo, aceleración de cada CPU sin exigir AVX, en un módulo cambiable; sin T2. [texto](DIRECTIVAS-texto.md#d-cifrado)
- **Seguridad fuera de Blink/V8, en línea propia** (26-10): subir de base no arregla los CVE: se portan en el fork; cada base nueva obliga a rehacer el triaje. [texto](DIRECTIVAS-texto.md#d-seguridad-fuera)
- **Capa de compatibilidad propia para Mojave** (27-10): las APIs de macOS 10.15+ se traducen a 10.14 en un solo módulo de FlyWeb, no en parches sueltos. [texto](DIRECTIVAS-texto.md#d-capa-compat)
- **Skia Graphite apagada por debajo de macOS 11** (27-10; precisado el 15-12): parche propio en Mojave y Catalina; en macOS 11 o posterior va encendida, como en Chromium 156. [texto](DIRECTIVAS-texto.md#d-graphite)
- **WebGPU apagado por seguridad y revisado en cada versión** (Titín, 15-12): se reabre cuando sea seguro; en cada tanda y en cada informe de un Chrome nuevo, dos líneas de estado para que no se quede desfasado. [texto](DIRECTIVAS-texto.md#d-webgpu)
- **Saltos grandes por era de macOS, capa para lo intermedio** (27-10): la base cambia de golpe al final de cada era; GPU, red y sandbox, solo si la huella sigue coincidiendo con la del Chrome declarado. [texto](DIRECTIVAS-texto.md#d-saltos-era)

## Motor

- **Niveles de Chrome, portando función a función** (04-10): el motor crece portando lo Baseline de cada Chrome N; el nivel se cumple con `motor-N.html`, WPT y huella coherentes. [texto](DIRECTIVAS-texto.md#d-niveles)
- **Versión declarada igual para todas las webs** (04-10 y 12-10): sin excepciones por sitio; si una web nos rechaza, es un dato. Qué versión: «HTML en canvas apagado y versión declarada coherente» (03-12). [texto](DIRECTIVAS-texto.md#d-version-declarada)
- **Lo apagado se enciende cuando upstream lo lleva de serie** (regla 19, 14-10): seguir en una ruta que Google ya no prueba sale más caro; SEGURIDAD-PORTES revisa la tabla. [texto](DIRECTIVAS-texto.md#d-regla19)
- **Sin versiones de seguridad que la siguiente vaya a sustituir** (27-10): un arreglo no explotado entra en el nivel ya listo; si este se atasca días, se publica la rama de seguridad. [texto](DIRECTIVAS-texto.md#d-sin-sustituibles)
- **Raíces de certificados al día, aparte de la versión declarada** (27-10 y 28-10): constante propia (153.0.8010.0 desde el 133), subida a mano; una CA se desconfía por mala praxis, no por nivel. [texto](DIRECTIVAS-texto.md#d-raices)
- **`Sec-Fetch-Storage-Access`, apagada** (28-10): revela el estado de las cookies de terceros; manda la privacidad. [texto](DIRECTIVAS-texto.md#d-sec-fetch)
- **IA integrada de Chrome, apagada** (03-12): Prompt, Summarizer, Writer…: tampoco en el futuro; se declara en la web con nuestras razones. [texto](DIRECTIVAS-texto.md#d-ia-chrome)
- **WebGL sin falsear** (27-10): la cadena del renderizador no se iguala con `ANGLE_GL_RENDERER`. [texto](DIRECTIVAS-texto.md#d-webgl-sin-falsear)
- **Finch: lo que Chrome cambia por configuración de campo no está en el código** (15-10 y 20-10): la referencia es Chrome for Testing N y el json5 de Brave, no `runtime_enabled_features`. [texto](DIRECTIVAS-texto.md#d-finch)
- **Servidor a la par del motor** (28-10): el espejo de componentes de ns2 sirve los datos del nivel del motor; se sube el servidor, nunca se rebaja. [texto](DIRECTIVAS-texto.md#d-servidor-par)

## Seguridad

- **Chromium de 2023, parches poco a poco** (riesgo asumido): SEGURIDAD-VIGÍA clasifica CVE y SEGURIDAD-PORTES porta. [texto](DIRECTIVAS-texto.md#d-parches-poco-a-poco)
- **Revisión de seguridad de cada porte grande de motor** (regla 17, 13-10): fila FS con los arreglos posteriores de upstream antes del Static; sin ella, la entrega no vale. [texto](DIRECTIVAS-texto.md#d-regla17)

## Datos y accesos

- **Datos personales del HUMANO, nunca en GitHub** (09-10): ni hosts ni IP de la oficina; solo su nombre de pila, Titín, puede aparecer (14-10). [texto](DIRECTIVAS-texto.md#d-datos-github)
- **Nunca en el repo: tokens, contraseñas, certificados** (regla 5). [texto](DIRECTIVAS-texto.md#d-secretos)
- **ns1 y ns2, de uno en uno** (regla 10): fail2ban banea la IP de la oficina; PUBLICACIÓN y SERVIDOR-LOCAL nunca a la vez. [texto](DIRECTIVAS-texto.md#d-ns-uno)
- **Reescribir una rama (force push) necesita el sí explícito del HUMANO** (27-10): excepción: ramas `nube/*` propias mientras nadie parta de ellas. [texto](DIRECTIVAS-texto.md#d-force-push)
- **No buscar otro canal si la plataforma bloquea uno** (20-10): lo decide Titín. [texto](DIRECTIVAS-texto.md#d-otro-canal)

## Organización

- **Documentos de arranque ligeros, revisados en cada relevo** (08-12): COORDINACIÓN mira cuatro tamaños; si uno pasa su límite, aligera ARQUITECTURA por PR sin perder ninguna línea; el día 1, el mes anterior de `coordinacion.md` al archivo. [texto](DIRECTIVAS-texto.md#d-arranque-ligero)
- **Primera versión funcional; lo menor se afina después** (28-10): solo bloquean una regresión o un fallo de seguridad. [texto](DIRECTIVAS-texto.md#d-primera-funcional)
- **Versión intermedia solo si compensa** (28-10): solo por regresión o fallo explotado y con el nivel siguiente a más de ~3 días; COORDINACIÓN anota motivo y cuenta. [texto](DIRECTIVAS-texto.md#d-intermedia)
- **Revisión de gastos** (28-10): COORDINACIÓN revisa `CONSUMO.md` y `get_session` en cada relevo y a diario; propone bajar modelo o esfuerzo; decide Titín. [texto](DIRECTIVAS-texto.md#d-gastos)
- **Quién decide y quién ejecuta** (reglas 8, 11, 14 y 16): las órdenes de COORDINACIÓN valen como del HUMANO; el que tiene el acceso ejecuta; la entrega de LOCAL es la orden de publicar. [texto](DIRECTIVAS-texto.md#d-quien-decide)
- **Un comentario de Titín es para debatir, no una orden** (16-10): opciones con coste y recomendación, y esperar; no se para nada en curso sin acordarlo. [texto](DIRECTIVAS-texto.md#d-comentario)
- **Nada de 1.N.x para arreglar lo que ya se está probando** (16-10): el arreglo entra en la versión en curso aunque la retrase. [texto](DIRECTIVAS-texto.md#d-no-1nx)
- **LuLu en las Mac de pruebas** (06-11): un binario nuevo queda retenido hasta que Titín lo permite; si no hay red, LOCAL avisa a COORDINACIÓN con la ruta. [texto](DIRECTIVAS-texto.md#d-lulu)
- **El disco local, solo para git y para el trabajo en curso** (Titín, 23-12, «a fuego»): lo compilado va a `/Volumes/googledrive/clientes/software` y lo local se borra; una sola copia, y ninguna de lo que ya esté en ns2 y bak. Lo del G5, en el G5. **Limpiar durante el proceso sin perder nada** (01-01-2027; también la Ubuntu): lo descartado se borra con su sí; lo que pueda hacer falta, a `trabajoffline` o al USB de la Ubuntu; se hace sitio antes de compilar, y lo que está a medias se reanuda, no se rehace. [texto](DIRECTIVAS-texto.md#d-disco-local)
- **Una compilación a la vez en la 7,1** (20-10): FlyWeb primero; `nohup` y registro; nunca `gclient sync -D` ni `update_patches` de un solo parche. [texto](DIRECTIVAS-texto.md#d-una-compilacion)
- **Subagentes para leer, relevo antes** (22-10): subagentes para consultar y triar; el porte y las decisiones, en la sesión principal; relevo hacia el 35–40 %. [texto](DIRECTIVAS-texto.md#d-subagentes)
- **No se tiene una sesión abierta para esperar** (22-10): si se espera una compilación, nota de relevo y se archiva; antes, `list_triggers`. [texto](DIRECTIVAS-texto.md#d-no-esperar)
- **MOTOR se archiva al entregar** (28-10): la siguiente la abre COORDINACIÓN cuando hay trabajo; igual para cualquier agente de la nube que espera a Titín. [texto](DIRECTIVAS-texto.md#d-motor-archiva)
- **Un error se analiza y se arregla antes de seguir** (28-10): detectar, analizar, arreglar, seguir; lo arregla quien pueda antes (LOCAL o MOTOR). [texto](DIRECTIVAS-texto.md#d-error-primero)
- **Nadie se queda parado** (28-10): cada agente sigue con lo que no dependa del bloqueo; a Titín, solo las decisiones. [texto](DIRECTIVAS-texto.md#d-nadie-parado)
- **La 5,1 se prueba cuando se puede; no bloquea una salida** (29-10): la versión sale con la 6,1 en verde; la prueba en la 5,1 la pide Titín y es manual. [texto](DIRECTIVAS-texto.md#d-51)
- **LOCAL compila la siguiente mientras prueba en la 6,1** (27-10): sigue habiendo una sola compilación a la vez. [texto](DIRECTIVAS-texto.md#d-local-siguiente)
- **La d8 se compila en el Ubuntu de Titín, nunca en la nube** (30-10): D8-LINUX compila y pasa mjsunit (si está apagado, LOCAL); esa máquina, sin push ni llaves, con `sudo apt-instalar`. [texto](DIRECTIVAS-texto.md#d-d8)
- **Orden fijo de cada nivel: d8 en el Ubuntu ANTES de entregar a LOCAL** (02-11): MOTOR y SEGURIDAD-PORTES → D8-LINUX en verde → LOCAL → PUBLICACIÓN → web. [texto](DIRECTIVAS-texto.md#d-orden-nivel)
- **Flynk** (03-11): nombre interno y de la web del motor (Flynk N); el código no se renombra; UA y Client Hints, los de Chrome N. [texto](DIRECTIVAS-texto.md#d-flynk)
- **Fork propio: SÍ** (03-11): forks `lamosquita-net/chromium` y `lamosquita-net/v8`; árbol en la 7,1 y GitHub; espejo *bare* en Samba tras cada versión publicada. [texto](DIRECTIVAS-texto.md#d-fork-propio)
- **Puerta de la base: 156, con el OpenGL de Mac devuelto** (04-11): la base es Chromium 156; el porte de OpenGL de Mac, como capa aparte (B1c, parada desde el 05-11 noche: «GPU: Metal»). [texto](DIRECTIVAS-texto.md#d-puerta-156)
- **Contraseñas en el salto a la 156: sync primero** (04-11): rescate por sync, CSV solo como último recurso; a usuarios, FileVault y contraseña de sesión larga. [texto](DIRECTIVAS-texto.md#d-contrasenas-156)
- **Brave: fuera todo lo que descartamos; destino, nuestro fork** (05-11): de Brave quedan las mejoras de privacidad y, como mucho, la interfaz; lo demás se borra; `brave-core` desaparece. [texto](DIRECTIVAS-texto.md#d-brave-fuera)
- **Widevine se queda desactivado; Tor fuera** (05-11): Widevine, desactivado por defecto (si no reproduce sin VMP, se quita); las ventanas Tor se borran. [texto](DIRECTIVAS-texto.md#d-widevine)
- **Después de la 3.0.0: nuestro fork a nuestro ritmo** (05-11 noche): a la par en funciones y seguridad portando, sin seguir a Chrome versión a versión; foco en rendimiento; después, otras plataformas. [texto](DIRECTIVAS-texto.md#d-nuestro-ritmo)
- **GPU: Metal (B1d); la vía OpenGL (B1c) queda parada hasta después de la 3.0.0** (05-11 noche): `flynk-b1b`/B1c se conserva sin borrar; si la 5,1 fallara con Metal, se reabre. [texto](DIRECTIVAS-texto.md#d-gpu-metal)
- **Versiones desde la 3.0.0** (07-11): segundo dígito, nuestros avances; tercero, tandas de seguridad y arreglos; FLYWEB_BUILD_NUMBER sigue subiendo. [texto](DIRECTIVAS-texto.md#d-versiones-3x)
- **Plan de la 3.x aprobado** (09-11): seguridad continua, 3.1 GPU e hilos, 3.2 sync con cuenta, y las nueve decisiones de `plan-3x.md` §7 (la 8, revisada el 03-12). [texto](DIRECTIVAS-texto.md#d-plan-3x)
- **Contenido cerrado antes de compilar** (09-11): nunca se compila con una pregunta abierta sobre lo que va dentro. [texto](DIRECTIVAS-texto.md#d-contenido-cerrado)
- **Seguridad tras la 3.1.0** (12-11 y 13-11): no hay línea 3.0.x: las tandas de seguridad van en el tercer dígito de la versión publicada. [texto](DIRECTIVAS-texto.md#d-seguridad-tras-310)
- **Sync con cuenta de la 3.2** (12-11): modelo de Firefox Accounts; simplificado (12-11 noche): sin bloqueo de cuenta, contraseña obligatoria, un plazo de 14 días, 24 palabras. [texto](DIRECTIVAS-texto.md#d-sync-cuenta)
- **Copia de seguridad de la sync** (14-11 a 19-11): `sync.db` cifrada con gpg cada noche; purga manual a los 30 días con `flyweb-copia-purgar.sh`; cerrado, no se vuelve a plantear. [texto](DIRECTIVAS-texto.md#d-copia-sync)
- **Interfaz 3.2.0, ventana privada y dos arreglos** (19-11): privada e invitado, siempre en oscuro; la privada clara, sus iconos y su página nueva los diseña Titín. [texto](DIRECTIVAS-texto.md#d-interfaz-320)
- **Web Store: alcance estrecho; Apariencia entra en la 3.2.0** (19-11): solo se quitan las ocultaciones de hosts con `+js(trusted-click-element…)` en la lista de avisos de cookies. [texto](DIRECTIVAS-texto.md#d-web-store)
- **Fijadas compartidas y webs de prueba** (20-11): webs de prueba de prensa y vídeo (elpais.com, eldiario.es, youtube.com, wikipedia); nada de apuestas ni marca.com. [texto](DIRECTIVAS-texto.md#d-fijadas-webs)
- **Canales con la COORDINACIÓN en local** (21-11 y 05-12): a la nube, `SendMessage` (no leen `buzon/NUBE-<PAPEL>/`, que es solo archivo); sus respuestas, por escrito en `buzon/COORDINACION/`. [texto](DIRECTIVAS-texto.md#d-canales)
- **COORDINACIÓN en local y sin cartero** (21-11 noche): órdenes a locales también en `buzon/<PAPEL>/` con línea en `ENTREGADO.md`; `git fetch` de `buzon` cada turno. [texto](DIRECTIVAS-texto.md#d-sin-cartero)
- **Encargos a otros agentes: solo cuentan con acuse** (04-12): `SendMessage` y nota en el buzón; a Titín, «enviado, sin confirmar» hasta el acuse; a las 2 h sin respuesta, aviso. [texto](DIRECTIVAS-texto.md#d-acuse)
- **Avisos de FlySync en pastilla naranja** (27-11): con texto negro, igual en claro y oscuro; fuera el rojo. [texto](DIRECTIVAS-texto.md#d-flysync-naranja)
- **Colores de FlyWeb en la interfaz** (04-12): destacado naranja; segundo, violeta; botones de las páginas internas naranja con texto negro; Titín lo revisa a ojo. [texto](DIRECTIVAS-texto.md#d-colores)
- **El flujo de las aprobaciones: Titín acuerda con la COORDINACIÓN y ella traslada** (27-11): lo acordado no se le vuelve a preguntar (también producción y descargas); suyos: borrar, accesos, secretos, datos personales, bak y `sudo`. [texto](DIRECTIVAS-texto.md#d-aprobaciones)
- **E1 sale tal cual, salida (a)** (25-11): excepción a la regla del 2 %; apagado de emergencia `FLYWEB_METAL_DISPLAY_GPU=1`; el vídeo junto a WebGL, tarea propia. [texto](DIRECTIVAS-texto.md#d-e1)
- **U4, paquetes de Linux** (25-11): firma del repositorio en bak, sin Valid-Until; unattended-upgrades activado; mínimo Ubuntu 22.04 y Debian 12. [texto](DIRECTIVAS-texto.md#d-u4)
- **Linux: la clave `fw1` siempre en un fichero del perfil, sin llavero** (25-11): FlyWeb no habla con el llavero del escritorio; barra solo si el fichero no se puede usar. [texto](DIRECTIVAS-texto.md#d-fw1-linux)
- **Linux sin llavero: la usabilidad manda** (25-11): nunca pedir la contraseña del usuario de más; el modelo de amenaza es el robo del ordenador. [texto](DIRECTIVAS-texto.md#d-linux-usabilidad)
- **D8-LINUX atiende a la COORDINACIÓN sin esperar a Titín** (23-11): la regla 16 vale también para la Ubuntu; siguen siendo de Titín el `sudo` y lo que las reglas duras le reservan. [texto](DIRECTIVAS-texto.md#d-d8-coordinacion)
- **Ubuntu: las dos vías para las 8 dependencias fijadas en commits de la 7,1** (23-11): versión oficial del .120 en `.gclient` y ramas en lamosquita-net. [texto](DIRECTIVAS-texto.md#d-ubuntu-deps)
- **HLS cerrado como «no reproducible»** (23-11): se reabre si vuelve a salir. [texto](DIRECTIVAS-texto.md#d-hls)
- **6,1 para LOCAL** (23-11): MotionMark a escala 1 y después M3 y M2, sin tocar sus ventanas. [texto](DIRECTIVAS-texto.md#d-61-medidas)
- **FlyWeb 3.2.1, build 49; «siempre revisad la huella»** (22-11): en cada versión que cambie lo declarado, UA, Client Hints y huella de red coherentes antes de entregar. [texto](DIRECTIVAS-texto.md#d-321-huella)
- **Porte a Linux, sí** (22-11): paso previo a Android; levanta «Nada de `chrome` entero en la Ubuntu» (07-11). [texto](DIRECTIVAS-texto.md#d-linux-si)
- **Privacidad de la sync con cuenta en la web** (22-11): la IP no se guarda (salvo fail2ban); copias «se borran a los 30 días»; inactivas a 365 días; la redacción la decide Titín. [texto](DIRECTIVAS-texto.md#d-privacidad-sync-web)
- **Multihilo y multiGPU, en cuanto se entregue la 3.2.1** (22-11): E1, M1, M2 y M3, sin pisar la compilación ni las pruebas. [texto](DIRECTIVAS-texto.md#d-multihilo-321)
- **Nada que robe el foco en la 7,1** (21-11): en la 7,1 solo pruebas sin ventana; las de ventana, en la 6,1; tras un fallo, `pgrep -fl _unittests`. [texto](DIRECTIVAS-texto.md#d-foco)
- **Prioridad de las compilaciones, corregida** (21-11): prioridad baja (`taskpolicy -b nice -n 19`, `-j 24`) solo si Titín trabaja en la 7,1; LOCAL le pregunta antes. [texto](DIRECTIVAS-texto.md#d-prioridad-compilaciones)
- **Piloto de pruebas de Chromium en la Ubuntu** (21-11): sí, cuando haya disco; ASan y la segunda fase, después. [texto](DIRECTIVAS-texto.md#d-piloto-ubuntu)
- **Carga de la MacPro7,1** (20-11): su punto (1) lo sustituye «Prioridad de las compilaciones, corregida»; (2) pruebas a la Ubuntu, en estudio; la nube no compila FlyWeb. [texto](DIRECTIVAS-texto.md#d-carga-71)
- **3.1.4 = toda la seguridad de la 158 que faltaba, en una sola versión** (18-11 y 19-11): regla general: no se inventan versiones intermedias ni se reparte contenido entre versiones sin consultarle. [texto](DIRECTIVAS-texto.md#d-314)
- **Funciones nuevas del motor: se empieza** (03-12): primero CSS y medios 157/158 y los métodos de insertar HTML; la versión de cada cosa, Titín. [texto](DIRECTIVAS-texto.md#d-funciones-nuevas)
- **Vigilancia de motores y V8** (03-12): INVESTIGACIÓN-MOTOR vigila todos los motores; V8 sigue al Chromium de la base y lo que interese se trae con parches. [texto](DIRECTIVAS-texto.md#d-vigilancia)
- **HTML en canvas apagado y versión declarada coherente** (03-12 a 06-12): se declara la versión que FlyWeb aparenta, coherente con la huella (158 en la 3.3.0); lo que solo tienen Firefox o Safari, se espera. [texto](DIRECTIVAS-texto.md#d-canvas-declarada)
- **FlyWeb también innova** (13-11 noche): funciones nuevas de los estándares que elige Titín; INVESTIGACIÓN-MOTOR las presenta con riesgo y coste. [texto](DIRECTIVAS-texto.md#d-innova)
- **Plataformas** (13-11 y 14-11): sin coste nuevo; fábrica de Mac, Ubuntu, Android, iOS (sí o sí, antes que Windows) y Windows. [texto](DIRECTIVAS-texto.md#d-plataformas)
- **Flink a nuestro ritmo** (12-11 noche): se trae lo que interese y lo que necesiten webs reales; objetivo: no quedarse nunca atrás. [texto](DIRECTIVAS-texto.md#d-flink-ritmo)
- **Multihilo y multiGPU** (11-11): estudio en `multihilo-multigpu.md`; el reparto de calor se entrega si no pierde más del 2 %. [texto](DIRECTIVAS-texto.md#d-multihilo)
- **Design Fly Suite (Craft)** (09-11): el fork de vectorcraft espera a que storytold llegue a beta; COORDINACIÓN fusiona sus PR. [texto](DIRECTIVAS-texto.md#d-craft)
- **La MacPro6,1 también trabaja para LOCAL** (05-11): banco de pruebas automático por ssh desde la 7,1; no puede compilar la 156. [texto](DIRECTIVAS-texto.md#d-61-local-ssh)
- **Plan ultra: sin límite semanal ni de agentes en paralelo** (05-11 y 06-11): no se le vuelve a preguntar; si salta el límite de 5 h, aviso con `send_later` para la renovación. [texto](DIRECTIVAS-texto.md#d-plan-ultra)
- **Funciones de Brave fuera; el NTP, el nuestro** (05-11): se borran Playlist, Speedreader, WebTorrent, Wayback, Commander y la Sidebar; la nueva pestaña es `flyweb_ntp`. [texto](DIRECTIVAS-texto.md#d-ntp-nuestro)
- **Hilos y varias GPU: línea de optimización de Flynk para el futuro** (05-11): optimizar el hilo del proceso de GPU y repartir trabajo entre hilos y GPU. [texto](DIRECTIVAS-texto.md#d-hilos-gpu)
- **Poda de Brave: borrar, no apagar** (03-11): lo que FlyWeb no usa de Brave se borra, un commit por directorio; «apagar, no borrar», para futuras plataformas. [texto](DIRECTIVAS-texto.md#d-poda)
- **BackupDrive trabaja directamente con Titín, sin COORDINACIÓN** (03-11): fusiona él mismo sus PR de `BackupDrive/` con la CI en verde; lo común, por PR revisado. [texto](DIRECTIVAS-texto.md#d-backupdrive)
- **`add_repo` de brave-core lo ordena COORDINACIÓN, no Titín** (02-11): si aun así se deniega, a Titín con el texto exacto. [texto](DIRECTIVAS-texto.md#d-add-repo)
- **Las faltas, antes de compilar** (29-10 y 30-10): MOTOR cruza el inventario con WPT y porta faltas y escapes antes de entregar. [texto](DIRECTIVAS-texto.md#d-faltas)
- **Esfuerzo de Opus 5.5** (22-10): defecto medio; extra y máximo solo con mejora medida. [texto](DIRECTIVAS-texto.md#d-esfuerzo)
- **Modelo por lo que cuesta un error, no por el volumen** (regla 9): medir el consumo con datos: lo caro es el contexto largo releído. [texto](DIRECTIVAS-texto.md#d-modelo)
- **Relevos a partir del 50 % de contexto, en punto limpio** (12-10): rama subida, fila al día, nota de relevo; no se archiva hasta que el relevo esté activo. [texto](DIRECTIVAS-texto.md#d-relevos)
- **Medir antes de decidir; desconfiar de las horas de papel** (20-10): comprobar antes de afirmar. [texto](DIRECTIVAS-texto.md#d-medir)

Archivadas (superadas o cumplidas): 36, en [`DIRECTIVAS-archivo.md`](DIRECTIVAS-archivo.md).
