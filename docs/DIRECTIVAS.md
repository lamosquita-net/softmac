# Directivas de fondo

Lo que no cambia de una tarea a otra. Cada directiva: 2–4 líneas, fecha y enlace al documento largo, que manda si hay
duda. Cambiar una directiva es decisión del HUMANO (Titín) y se anota aquí con fecha. Lo diario está en
[`TAREAS.md`](TAREAS.md); el historial, en [`TAREAS-archivo.md`](TAREAS-archivo.md).

## Idea rectora (HUMANO, 20-10-2026)

**La 128 es la última base que tomamos de fuera.** Desde ella FlyWeb es un fork que evoluciona por su cuenta, por
niveles (Blink, V8 y el resto de componentes: 129, 130… hasta donde haga falta), portando de Chrome lo necesario con
nuestras normas y optimizando para nuestro hardware, como se hizo de la 116 a la 131. El salto 116 → 128 sirve para
aprender ese método; tras la 2.0.0 se planifica la evolución del fork, con su coste fuera de Blink y V8 (red, GPU,
sandbox, seguridad). Fuente: fila OR.1 de `TAREAS.md`; plan en [`migracion-128.md`](../FlyWeb/docs/migracion-128.md).

## Producto y plataforma

- **Android, se empieza (Titín, 07-12-2026; COORDINACIÓN-67), tras publicar la 3.3.0 en Mac y Linux:** paso (2) de
  «Plataformas» (13-11). Empieza ARQUITECTURA, poniendo al día `plataformas.md` §3.2 con estas decisiones, y se va afinando.
  - **Google Play: sí**, en la cuenta de Titín, que ya publica otra app y ya muestra sus datos de desarrollador. No choca
    con la regla de datos personales (nació por el NIF en GitHub): lo que muestra la tienda ya es público. En repo, web y
    servidores siguen prohibidos.
  - **Interfaz:** las primeras versiones pueden ir con la de Chromium para Android y nuestra marca; después, Titín quiere
    ver y **reinterpretar la interfaz como «su» FlyWeb** (diseño propio, no la capa Java de Brave tal cual).
  - **Máquinas:** Chromium para Android se compila en Linux (la Ubuntu); en el Mac, Titín tiene Android Studio con
    emuladores de móvil y tableta, que sirven para probar el APK. **Titín no tiene ningún teléfono Android**: las pruebas,
    en emuladores mientras no se decida otra cosa (sin comprar nada).
- **Con cada versión publicada se ponen al día la web y los README de GitHub** (Titín, 07-12-2026), en el mismo
  encargo: `FlyWeb/web/` (portada, ayuda, privacidad), `README.md`, `FlyWeb/README.md` y `docs/entorno-mojave.md`.
  Las notas de versiones anteriores no se tocan.
- **NADA de datos personales del HUMANO, en ningún sitio** (Titín, 10-10 y 02-12-2026, «que quede grabado a fuego»):
  ni en el repo, ni en la web, ni en los servidores, ni en texto ni en imagen. **El aviso legal no los necesita**:
  titular «lamosquita» y contacto admin@lamosquita.net. No se proponen, no se piden y no se preparan vías para
  ponerlos; solo si Titín pide él mismo un dato concreto para algo concreto. Fuente: primera regla fija de
  [`CLAUDE.md`](../CLAUDE.md).
- **Mínimo garantizado: macOS 10.14 Mojave, Intel x86_64; nada que exija AVX** (la MacPro5,1 no lo tiene). Monterey
  «debería» funcionar, sin garantía. La 2.0.0 (base 128) también exige Mojave (HUMANO, 20-10: se deja High Sierra);
  en su appcast, `sparkle:minimumSystemVersion` 10.14.0. Fuentes: [`CLAUDE.md`](../CLAUDE.md), fila FM.31.
- **La 2.0.0 no sale sin GPU en Mojave** (HUMANO, 21-10): aceleración igual que la 1.15 (canvas, composición, WebGL, WebGL2, vídeo) y sin caídas del proceso GPU, traduciendo a las APIs de Mojave lo que la 128 usa de 10.15 (Dawn incluido). WebGPU sigue apagado (CVE-2026-5281) hasta el nivel que traiga su arreglo. Fuente: fila FM.31.
- **Criterio de aceptación: claude.ai funciona por completo** en FlyWeb (vía elegida para usar Claude en Mojave; un
  cliente propio con cuentas Pro/Max lo impiden los términos de Anthropic). Fuente: [`CLAUDE.md`](../CLAUDE.md).
- **Identidad fija** (empresa `lamosquita`, producto FlyWeb, bundle id `net.lamosquita.flyweb[.canal]`, Team ID, perfil,
  llavero): no se cambia sin migración. Marca Brave fuera; MPL-2.0 y `about:credits` se cumplen. Cada software del
  monorepo, con la licencia de su origen. Fuentes: [`CLAUDE.md`](../CLAUDE.md), [`rebranding.md`](../FlyWeb/docs/rebranding.md).
- **Privacidad por encima de Brave** (regla 20, 17-10): la referencia es Brave del mismo nivel de Chrome (131 = Brave
  1.73), no Chrome; lo que Brave apaga no se porta, y MOTOR propone apagar lo que sirva para huella aunque Brave lo
  deje. Servicios propios (componentes, sync, actualizaciones, proxy de Safe Browsing); nada pasa por servidores de
  Brave. Fuentes: [`TAREAS.md`](TAREAS.md) regla 20, [`CLAUDE.md`](../CLAUDE.md).
- **Brave no se sigue por número** (HUMANO, 22-10): de Brave solo nos interesa la privacidad (por eso lo elegimos pese a
  duplicar esfuerzo). Tras la 1.69 (base 128) no se fusionan sus versiones para ir a la par; INVESTIGACIÓN-MOTOR estudia
  lo que publiquen de privacidad y solo se porta lo importante, con consenso. De la 1.57 a la 1.69 casi todo era ya
  resuelto por nosotros o servicios suyos que no queremos (Leo). Fuente: fila FM.37.
- **Niveles 132+ no empiezan hasta publicar la 2.0.0** (HUMANO, 22-10): nada en paralelo, por el gasto semanal.
- **Solo se incorpora lo que aporta funcionalidad real** (Titín, 22-10): lo que sube el coste de desarrollo sin aportar algo
  interesante no entra (como Leo: hay extensiones para cada IA y es un agujero de privacidad). Caso abierto: el widget de
  búsqueda de la NTP de la 1.69 (apagado en la 2.0.0; estudiar si se enlaza a DuckDuckGo con icono propio o no se incorpora).
- **Apagar, no borrar, mientras fusionemos Brave** (HUMANO, 20-10): Leo y servicios parecidos se apagan (`enable_ai_chat:false`
  y comprobaciones tras cada fusión); se borran del código cuando tengamos el fork propio, porque borrar encarece cada
  fusión. Asistentes de IA, como extensión. Fuente: fila FM.31.
- **El diseño visual aprobado no se toca sin que Titín lo vea antes** (Titín, 26-10): NTP, fondos, iconos, colores y
  textos de la interfaz aprobados desde la 1.x no cambian, ni para «arreglar» algo, sin una captura y el sí de Titín. Caso:
  la sombra de las estadísticas de la NTP de la -p16 puso un halo blanco ilegible en los fondos FlyWeb (arreglo en la 2.0.1, -p18).

- **Lo visible, con el visto bueno de Titín antes de publicar** (Titín, 27-10): si una versión cambia algo que se ve
  (NTP, fondos, iconos, colores, textos, pestañas, animaciones como la mosca), LOCAL deja el DMG de prueba y capturas
  antes y después, y PUBLICACIÓN no publica hasta su sí. Sin cambios visibles, se publica sin preguntar (regla 11). Caso:
  la mosca animada de la NTP, que se veía en la 1.15 y no en la 2.0, desapareció sin que nadie se lo enseñara (FM.43).
- **Versión visible sin Brave ni Chromium** (Titín, 26-10): «Información de FlyWeb» y `flyweb://version` dicen
  «FlyWeb 2.0.x (motor N)»; Brave y Chromium, solo en `about:credits` (lo que piden MPL-2.0 y BSD). La base real
  (Chromium 128.0.6613.138) vive en la documentación del repo, porque el triaje de seguridad depende de ella. Fila FM.41.
- **Compatible con Mojave = funciona igual en Mojave, traducido; no basta con que no se caiga** (Titín, 27-10): todo lo
  que la 128 hace con APIs de 10.15+ («si es 10.15 haz esto») tiene en Mojave otro camino compatible con 10.14 (API de
  10.14 o el código de la 116), no un «no hay» silencioso. Es el trabajo de fondo del fork, antes de optimizar. Inventario
  y traducción en la fila FM.42 (2.0.3+). **Nada del chip T2 ni del Secure Enclave**: en todas las Mac, los caminos
  anteriores a 10.15 (claves por software, llavero clásico) para claves y verificación de usuario.
- **Cifrado por software, estándar, modular y con la CPU** (Titín, 27-10): algoritmos existentes (nada inventado),
  AES-256-GCM como objetivo, con la aceleración que tenga cada CPU sin exigir AVX; en un módulo cambiable para subir de
  algoritmo cuando haga falta, y el procedimiento documentado. Pensado para Mojave y otras plataformas, sin T2. Fila FS.25.
- **Seguridad fuera de Blink/V8, en línea propia** (Titín, 26-10): subir de base (129/130) no arregla los CVE de 2025–2026;
  se portan en el fork. SEGURIDAD-VIGÍA semanal; cada base nueva obliga a rehacer el triaje (CVE-2026-11645 «no aplicaba»
  a la 116 y sí a la 128). Fila FS.24.

- **Capa de compatibilidad propia para Mojave** (Titín, 27-10): las APIs de macOS 10.15+ que pida cada nivel se traducen
  a 10.14 en un solo módulo de FlyWeb (constantes, métodos y funciones que faltan, frameworks débiles; diseño en
  [`macos11-niveles.md`](../FlyWeb/docs/macos11-niveles.md) §9), no en parches sueltos por todo Chromium: aísla los
  problemas y abarata cada nivel. Lo nuevo entra ya en la capa; los 26 parches de Mojave actuales pasan a ella por tandas
  propias, empezando por lo que se repite. Fila FM.45.
- **Skia Graphite, fuera** (Titín, 27-10): mientras Chromium conserve el camino actual de dibujo (Ganesh; en Mac, ANGLE
  sobre OpenGL en Mojave y sobre Metal desde 10.15, como en la 7,1), Graphite queda apagado por parche propio desde el
  nivel 146. Traducirlo a Mojave sería >20 h con riesgo alto de regresión de GPU; se reabre solo si upstream borra ese
  camino. Fuente: `macos11-niveles.md` §8.4, `plan-fork.md`.

- **Saltos grandes por era de macOS, capa para lo intermedio** (Titín, 27-10): como el salto 116 → 128 (de Chromium Legacy
  127 a la 128, con su Brave), la base cambia de golpe al final de cada era de macOS, ahorrando los pasos intermedios; el
  siguiente gran salto, cuando lo abierto esté estable, será la era de macOS 11 (ya valorado en `plan-fork.md` y
  `macos11-niveles.md`). Entre saltos, los niveles avanzan rápido con la capa de compatibilidad. Por nivel no solo Blink y
  V8: también GPU, red y sandbox (FM.46), en una 2.1.x aparte y **solo si la huella sigue coincidiendo con la del Chrome
  declarado** (TLS/JA4, HTTP/2, QUIC, Client Hints, WebGL/canvas): los antibots nos detectan por ahí.

## Motor

- **Niveles de Chrome, portando función a función** (HUMANO, 04-10): el motor crece desde la base portando lo Baseline
  (y subfunciones) que publicó cada Chrome N; el nivel se cumple con `motor-N.html` en verde, las WPT iguales a las del
  Chrome N y la huella de red coherente con él. Fuente: [`motor.md`](../FlyWeb/docs/motor.md) principios 2–13.
- **V8 y Blink, por niveles e independientes del número de la base** (HUMANO, 05-10): cada nivel N lleva la V8 de
  Chrome N (`FlyWeb/v8-revision`), sea cual sea la base; Blink no se cambia entero, se porta. Criterio de parada de V8:
  comparar con cifras el coste de adaptar Blink frente a dejar V8 estacionada. Fuentes: [`motor.md`](../FlyWeb/docs/motor.md)
  principio 11, [`base-128.md`](../FlyWeb/docs/base-128.md) §5.
- **Un nivel, una versión, con su V8** (regla 18, 14-10): cada nivel N sale entero en la 1.(N−116); solo un cambio muy
  amplio se reparte en 1.N.x. Las 1.N.x agrupan seguridad, escapes y funciones que faltaban; lo escapado se porta antes
  de abrir el nivel siguiente. Fuente: [`TAREAS.md`](TAREAS.md) regla 18.
- **Versión declarada = último nivel completo, igual para todas las webs** (HUMANO, 04-10): sin excepciones por sitio;
  si una web nos rechaza, es un dato. `platformVersion`: la mínima que admite el Chrome N (HUMANO, 12-10). Fuente:
  [`motor.md`](../FlyWeb/docs/motor.md) principios 4 y 13.
- **Lo apagado se enciende cuando upstream lo lleva de serie** (regla 19, 14-10): Maglev, ISel de Turboshaft, etc.;
  seguir en una ruta que Google ya no prueba sale más caro. SEGURIDAD-PORTES revisa la tabla en cada nivel. Fuente:
  [`TAREAS.md`](TAREAS.md) regla 19.
- **Sin versiones de seguridad que la siguiente vaya a sustituir** (Titín, 27-10): si un arreglo no explotado se queda obsoleto con
  el nivel que ya está listo para compilar, no se saca una 1.N.x/2.N.x para él; entra en ese nivel. Caso: la 2.0.4 (4 arreglos de V8 13.1)
  cancelada por la 2.1.0 (V8 13.2). Reserva: si el nivel se atasca días, se publica la rama de seguridad ya hecha.
- **Maglev, encendido como tarde en el nivel 134** (Titín, 27-10): apagado acumula deuda de seguridad (arreglos que hay que portar
  al encenderlo, ~15 hoy) y se aleja de lo que Google prueba (regla 19). Antes de encenderlo, la deuda portada (SEGURIDAD-PORTES)
  y pruebas de rendimiento con y sin él en la 5,1 y la 6,1; si empeora en la 5,1, vuelve a Titín con el dato. Fila FM.45.
- **Raíces de certificados al día, aparte de la versión declarada** (Titín, 27-10): los cortes de confianza del Root Store se
  aplican con una constante propia **fijada en 139.0.0.0** (Chunghwa, Netlock), no con la versión declarada; se sube a mano y
  revisando que la base entienda las restricciones nuevas. Una CA se desconfía por mala praxis, no por nivel. Fila FS.31.
  **Con el 133 (2.2.0) sube a 153.0.8010.0** (Titín, 28-10): aplica las retiradas de raíces antiguas del Root Store v43 que
  sirve el espejo (46 anclas; FS.33).
- **`Sec-Fetch-Storage-Access`, apagada** (Titín, 28-10; nivel 133): revela el estado de las cookies de terceros; manda la
  privacidad (regla 20) sobre la huella del Chrome declarado. Fila FM.49.
- **IA integrada de Chrome, apagada** (Titín, 03-12): las API que Chrome ofrece a las webs (Prompt, Summarizer, Writer,
  Rewriter, Proofreader…) siguen apagadas aunque el Chrome declarado las lleve de serie. No aportan hoy, exigen bajar de
  Google un modelo de varios GB (privacidad, regla 20) y en los Mac que siguen en Mojave no funcionarían. Su ausencia ya
  existía declarando 156 y no cambia con la 158 ([`version-declarada-158.md`](../FlyWeb/docs/version-declarada-158.md) §3.2).
  **Tampoco en el futuro** (Titín, 03-12): descargar una IA de Google deja la privacidad en manos de lo que Google decida,
  y además ocupa mucho y gasta muchos recursos; su uso no se considera una ventaja. **Se declara en la web**, con nuestras
  razones y las ventajas de no llevarla (portada y página de privacidad).
- **WebGL sin falsear** (Titín, 27-10): en Mojave la cadena del renderizador es la de OpenGL, distinta de la de Chrome 132 en Metal;
  no se iguala con `ANGLE_GL_RENDERER`. Fuente: `gpu-red-129-132.md` (FM.46).
- **Finch: lo que Chrome cambia por configuración de campo no está en el código** (15-10 y 20-10): la referencia es lo
  que expone el Chrome for Testing N y el json5 de la Brave del nivel, no `runtime_enabled_features`
  (MutationEvents, `KeyboardFocusableScrollers`). Fuente: [`coordinacion.md`](../FlyWeb/docs/coordinacion.md), «Trampas».
- **Prioridad actual: llegar a la base 128, a fondo** (HUMANO, 20-10; 21-10): la 1.15.2 publicada cierra la 116; la 1.15.3
  se cancela (view transitions vienen en la 128) y no se abre el 132 sobre la 116. En la 1.15.x solo seguridad urgente. Fuentes: fila FM.31, [`migracion-128.md`](../FlyWeb/docs/migracion-128.md).

- **Servidor a la par del motor** (Titín, 28-10): el espejo de componentes de ns2 (`components.flyweb.lamosquita.net`:
  CT, Root Store, Safe Browsing, Shields y demás) sirve los datos del nivel del motor que llevamos, igual que V8 y Blink, no
  los de la base 128. Si el navegador pide o recibe algo «de 128», se sube el servidor (y, si hace falta, el lector del
  navegador), nunca se rebaja. Caso: CT apagado desde la 2.0.0 por un `ct_config` que la 128 no entendía (FS.30).

## Seguridad

- **Chromium de 2023, parches poco a poco** (riesgo asumido): SEGURIDAD-VIGÍA clasifica CVE, SEGURIDAD-PORTES porta.
  Fuentes: [`SEGURIDAD.md`](SEGURIDAD.md), [`cve-triage.md`](../FlyWeb/docs/cve-triage.md).
- **Revisión de seguridad de cada porte grande de motor** (regla 17, 13-10): fila FS con los arreglos de upstream
  posteriores que toquen ese código, antes del Static definitivo. Sin ella no se da la entrega por buena. Fuente:
  [`TAREAS.md`](TAREAS.md) regla 17.

## Datos y accesos

- **Datos personales del HUMANO, nunca en GitHub** (HUMANO, 09-10; por encima de todo): ni en ramas, commits, PR ni
  tablero; hosts e IP de la oficina tampoco. Van por `send_message` a quien los instala. Antes de moverlos, decirle por
  dónde pasan. Solo su nombre de pila, Titín, puede aparecer (14-10). Fuente: [`CLAUDE.md`](../CLAUDE.md).
- **Nunca en el repo: tokens, contraseñas, certificados** (regla 5). Fuente: [`TAREAS.md`](TAREAS.md).
- **ns1 y ns2, de uno en uno** (regla 10): fail2ban banea la IP de la oficina; PUBLICACIÓN y SERVIDOR-LOCAL nunca a la vez.
  Fuente: [`TAREAS.md`](TAREAS.md).
- **Reescribir una rama (force push) necesita el sí explícito del HUMANO**, aunque la rama sea tuya. **Excepción (Titín,
  27-10):** en las ramas `nube/*` propias se permite mientras nadie parta de ellas (ni rama encima ni orden de compilación
  con ese sha). Fuente: [`TRAMPAS.md`](TRAMPAS.md), «De fondo».
- **No buscar otro canal si la plataforma bloquea uno** (20-10): p. ej. `elevated_session_untrusted_device`; lo decide
  Titín. Fuente: [`coordinacion.md`](../FlyWeb/docs/coordinacion.md), «Agentes y cómo hablarles».

## Organización
- **Primera versión funcional; lo menor se afina después** (Titín, 28-10): un arreglo menor (fuera del objetivo
  garantizado o de poco alcance, como la Futura en Sequoia) entra en una versión con lo que funcione en la primera
  compilación, sin vueltas extra de MOTOR ↔ LOCAL; si queda a medias sin regresión, se publica y se termina en la versión
  siguiente. Solo bloquean una regresión o un fallo de seguridad. Caso: la 2.1.1 (FM.47).
- **Versión intermedia (2.N.x) solo si compensa** (Titín, 28-10, tras la 2.1.1): se abre únicamente si arregla una
  **regresión** o un **fallo de seguridad explotado** (KEV, «in the wild») **y** el nivel siguiente está a **más de ~3 días**
  de publicarse. Todo lo demás (escapes, arreglos menores, parches sin explotar) entra en el nivel siguiente. Antes de
  abrirla, COORDINACIÓN anota en la fila el motivo y la cuenta (días hasta el nivel, coste previsto). La 7,1 compila
  primero el último nivel entregado por MOTOR; mediciones y guiones (Maglev, etc.) van después. En cada despertar,
  COORDINACIÓN comprueba que haya compilación en marcha si hay un nivel entregado sin compilar. Caso: la 2.1.1 (~20–25 $
  de nube, 4+ compilaciones) mientras la 2.2.0, entregada a las 10:16, seguía sin compilar a las 16:40.
- **Revisión de gastos** (Titín, 28-10): COORDINACIÓN revisa `CONSUMO.md` y `get_session` de las sesiones vivas **en cada
  relevo y una vez al día**; si un tipo de agente gasta más de lo que su tarea pide (sesión larga para trabajo con receta,
  Opus donde Sonnet basta, esfuerzo alto sin fallos que lo justifiquen), propone a Titín bajarlo (modelo, esfuerzo o
  relevo antes) con la cifra; la decisión es suya. El resultado, una línea en la nota de relevo.
- **Quién decide y quién ejecuta**: COORDINACIÓN revisa, fusiona y ordena (regla 8, 09-10) y sus órdenes valen como del
  HUMANO (regla 16, 12-10); al HUMANO solo le llegan producto, credenciales, firmas en bak, root en ns2 y pruebas en las
  Mac. El que tiene el acceso ejecuta (regla 14); la entrega de LOCAL es la orden de publicar (regla 11, 13-10).
  Fuente: [`TAREAS.md`](TAREAS.md) reglas 8, 11, 14 y 16.
- **Un comentario de Titín es para debatir, no una orden** (16-10): opciones con coste y recomendación, y esperar.
  Nunca se para una compilación ni una tarea en curso sin acordarlo. Titín: «prefiero que os quedéis parados durante
  horas a que una decisión gaste innecesariamente tokens». Fuente: [`coordinacion.md`](../FlyWeb/docs/coordinacion.md).
- **Nada de 1.N.x para arreglar lo que ya se está probando** (16-10): el arreglo entra en la versión en curso aunque la
  retrase. Fuente: [`coordinacion.md`](../FlyWeb/docs/coordinacion.md).
- **Nada de `chrome` entero en la Ubuntu** (Titín, 07-11): la build Mac completa (objetivo de la app, con Chromium y
  Blink de Mac y el enlace) ya cubre las roturas de Chromium por overrides; en la Ubuntu se mantiene «nunca compilar
  Blink». Si hace falta más cobertura allí, se amplía el P2 a los .cc de Chromium que incluyen una cabecera con override.
  Linger de la Ubuntu: quitado. Fuente: [`coordinacion.md`](../FlyWeb/docs/coordinacion.md) (07-11).
- **LuLu en las Mac de pruebas** (Titín, 06-11; ya lo había pedido antes): un binario nuevo de FlyWeb queda retenido
  por LuLu hasta que Titín lo permite. Un aviso de LuLu en pantalla **no significa que la máquina esté ocupada**. Si
  una build nueva no tiene red (webs que no cargan, Sparkle o sync sin respuesta), LOCAL lo dice a COORDINACIÓN con la
  ruta del binario, y COORDINACIÓN avisa a Titín para que lo permita en LuLu. Mientras tanto, se sigue con lo que no
  necesita red.
- **Una compilación a la vez en la 7,1** (HUMANO, 20-10): las de FlyWeb tienen prioridad. Tareas largas con `nohup` y
  registro; nunca `gclient sync -D` en `flyweb-build`; `update_patches` nunca para un solo parche (16-10). Fuentes:
  fila FM.31, [`CLAUDE.md`](../CLAUDE.md), [`coordinacion.md`](../FlyWeb/docs/coordinacion.md).
- **Subagentes para leer, relevo antes** (Titín, 22-10; a prueba en la próxima sesión que trabaje, se mide en CONSUMO.md):
  lo caro es releer el contexto en cada turno (IDENTIDAD-1: ~30 de 38 $). En MOTOR, IDENTIDAD y parecidos: subagentes para
  consultar la base de conocimiento, inventarios y triaje de errores o registros (devuelven conclusiones, no ficheros);
  el porte y las decisiones de código, en la sesión principal; relevo hacia el 35–40 %. Fuente: guía de costes de la API
  de Claude (subagentes para pasos autónomos con mucha lectura; no cuando quien decide necesita lo leído).
- **No se tiene una sesión abierta para esperar** (Titín, 22-10): una sesión con mucho contexto gasta solo con despertarse.
  Si el siguiente paso depende de una compilación, se archiva con la nota de relevo al día y el relevo se abre cuando llegue
  el resultado (excepción a la regla 13). Antes de archivar, `list_triggers`. Fuente: fila OR.2.
- **MOTOR se archiva al entregar** (Titín, 28-10; sustituye a «MOTOR vivo hasta publicar» del 27-10): la sesión de MOTOR
  que entrega una versión deja su nota de relevo y se archiva. Los errores de LOCAL y los `seg/*` de SEGURIDAD los atiende
  la MOTOR siguiente, que COORDINACIÓN abre solo cuando hay algo que hacer (errores o el nivel siguiente). Motivo: una sesión
  parada con 40–50 % de contexto cuesta varios dólares cada vez que la despiertan; el 28-10, MOTOR-26 y MOTOR-28 sumaban
  46 $ esperando. **No apagarla no es pararla** sigue valiendo para la sesión activa: avanza el nivel siguiente mientras
  LOCAL compila, hasta el máximo de dos niveles. Lo mismo para cualquier agente de la nube que espera una decisión de Titín
  con mucho contexto (p. ej. BACKUPDRIVE): nota de relevo y se archiva; se abre otra cuando haya respuesta.
- **Un error se analiza y se arregla antes de seguir** (Titín, 28-10; criterio, no receta): en cuanto se detecta un
  error, se para lo que dependa de él, se busca por qué pasa y se arregla, porque todo lo que se haga encima queda anulado.
  Quien pueda arreglarlo antes lo arregla: si LOCAL puede, lo hace en su rama `local/*` y se lo pasa a MOTOR para que lo
  estandarice y no se repita en los niveles siguientes; si no, MOTOR lo arregla y se lo pasa a LOCAL. Cada problema pide su
  propia solución; lo que no cambia es el orden: detectar, analizar, arreglar, seguir. Lo que se pruebe primero tras compilar
  (webs reales como claude.ai, GitHub, YouTube o Wikipedia antes que las pruebas largas) lo decide LOCAL según el cambio.
  Caso: la 2.3.0 se cayó en webs reales y se siguió compilando y probando encima antes de analizarlo.
- **Nadie se queda parado** (Titín, 28-10): ante un bloqueo, cada agente sigue con lo que no dependa de él y decide el
  siguiente paso si ya tiene los datos; a COORDINACIÓN, el resultado. A Titín solo las decisiones.
- **La 5,1 se prueba cuando se puede; no bloquea una salida** (Titín, 29-10): las pruebas de peor caso (sin AVX) en la
  MacPro5,1 dependen de que Titín esté en el estudio; la versión sale con la 6,1 en verde. Si la 5,1 falla con alguna
  versión, se analiza entonces qué hacer. Caso: la 2.3.0 (nivel 134). Tras publicar una versión que Titín considere
  necesaria, la prueba en la 5,1 la pide él y es manual (actualizar con Sparkle y probar); la 5,1 no informa sola. Que
  falle una versión ya publicada en la 5,1 es aceptable: se traslada y se arregla. Riesgo acotado: en Mojave, las únicas
  Mac sin AVX son las Mac Pro 4,1/5,1 (las demás Mac con soporte oficial de Mojave tienen AVX).
- **LOCAL compila la siguiente mientras prueba en la 6,1** (Titín, 27-10): las pruebas van a la 6,1, así que la 7,1
  compila la versión siguiente en cuanto la anterior está compilada y guardada su app y su DMG. Sigue habiendo una sola
  compilación a la vez.
- **La d8 se compila en el Ubuntu de Titín, nunca en la nube** (Titín, 30-10): los portes de V8 se prueban con la d8 de
  Linux x64 y mjsunit que compila **D8-LINUX** en el PC de Titín (i9 de 13.ª gen, 32 hilos, Ubuntu 26.04; arranque dual,
  solo cuando está en Ubuntu). La nube escribe el código y no compila V8; si el Ubuntu está apagado, la compila LOCAL.
  Motivo: SEGURIDAD-PORTES-13 costó 96 $ (frente a 17 $ de la -12) por esperar horas a la d8 en la nube; en el Ubuntu,
  la 13.5 compila en 6 min 37 s (`ninja -j32`) y mjsunit tarda 17 s. Esa máquina solo compila y prueba: sin push, sin
  llaves y sin datos de Titín; instala paquetes solo con `sudo apt-instalar` (envoltorio de Titín, nunca `apt-get`).
  Se compara cada porte con la base de la misma máquina (13.5.212.10: mjsunit 7656/7657, solo falla
  `maglev/extras-cped`), no con las cifras de la 7,1 (7681/7682; las 25 de diferencia, sin explicar). Los mensajes de
  la nube no le llegan: los encargos se los pasa Titín y sus informes llegan reenviados.
- **Orden fijo de cada nivel (Titín, 02-11): d8 en el Ubuntu ANTES de entregar a LOCAL.** MOTOR y SEGURIDAD-PORTES
  suben sus ramas → D8-LINUX compila la d8 y pasa mjsunit (base y ramas de seguridad) → solo con la d8 en verde
  COORDINACIÓN manda la entrega a LOCAL por el buzón → LOCAL compila y prueba → PUBLICACIÓN → web. No se cambia sin Titín.
- **Flynk (Titín, 03-11):** internamente, nuestro motor deja de ser «Blink 128 parcheado» y se llama **Flynk N**, con N
  = nivel de Chrome (Flynk 138 = 2.7.0; a la par de Chrome, 140–156). Solo nombre interno y de la web: el código no se
  renombra, `about:credits` sigue citando Blink (licencias) y el agente de usuario y las Client Hints siguen siendo los
  de Chrome N sin marca propia (compatibilidad y huella; ver nota de COORDINACIÓN-24 del 03-11).
- **Evolucionar el fork en vez de parchear (Titín, 03-11):** tras publicar la 2.7.0, ARQUITECTURA estudia pasar de
  parches sobre la 128 a un árbol propio de Chromium en git. El estudio lee los informes de los otros motores y tiene
  en cuenta los portes futuros (Android, iOS, Linux y, como posibilidad, Leopard/PowerPC). «Apagar, no borrar» sigue.
- **Fork propio: SÍ (Titín, 03-11; `FlyWeb/docs/fork-propio.md`, #700), tras publicar la 2.7.0 y antes de entregar
  el 139 a LOCAL.** Aprobados los seis puntos de su §9: forks públicos `lamosquita-net/chromium` y `lamosquita-net/v8`;
  el árbol vive en el disco local de la 7,1 y en GitHub (excepción a «ficheros de trabajo en la red»); los parches de
  Brave 1.69 como primer commit; convierte LOCAL (F0, solo git); la base no sube con el fork. **Copia en Samba tras
  cada versión publicada**: espejo git *bare* en `/Volumes/googledrive/clientes/software/softmac/` (nombre a fijar en
  F0), actualizado con `git push --mirror` (solo sube lo nuevo) y con `gc.auto=0` para no reempaquetar y obligar a
  Drive a volver a subir los 65 GB. Sirve de copia en la nube y de origen rápido para el Ubuntu (D8-LINUX) en la red local.
- **Siguiente base (Titín, 03-11; `FlyWeb/docs/base-siguiente.md`, #703): medir antes de decidir.** Tras publicar la
  2.7.0: B0 (CVE: ¿aplican limpios a la 128? fechas reales), B1 (Chromium 156 y 150 limpios para 10.14, ¿arrancan en la
  6,1?) y B3 (ensayo de llevar la capa permanente a la 156, tras F0–F1 del fork), en paralelo con F0–F1. B2 mide la
  opción que salga de `brave-propio.md` (estudio de absorber lo útil de Brave en nuestro fork en vez de llevar
  brave-core 1.69 entero). **El 139 a mano queda en pausa** mientras se mide; SEGURIDAD-PORTES sigue con los CVE
  explotados (2.7.x si hace falta). Con los datos, Titín decide: 156, 150 o seguir a mano. Hasta entonces sigue vigente
  «la 128 es la última base». La interfaz irá hacia la de Chrome más que hacia la de Brave.
- **Puerta de la base: 156, con el OpenGL de Mac devuelto (Titín, 04-11; FM.55):** la siguiente base es Chromium
  **156** (156.0.8078.90), no la 150 ni seguir a mano en la 128. Motivo de Titín: avanzar a una posición actual; para
  futuras plataformas conviene ir en la última y no con parches («pan para hoy y hambre para mañana», comprobado con la
  116 y la 128). Como la 156 quitó en Mac el camino OpenGL (Ganesh/GL y ANGLE GL) y ANGLE Metal no sirve en nuestras GPU
  de Mojave (familia Mac1), FlyWeb **porta entero el OpenGL de Mac desde la 150** (LOCAL-17; B1c). Ese porte se mantiene
  como capa aparte e identificable (commits propios, revertibles, por subsistema) para medir su coste en cada rebase. Hito
  de B1c: en la 6,1 pinta, WebGL funciona y MotionMark queda al nivel de la 2.7.0. Anula la recomendación de 150 de
  COORDINACIÓN-26 y la puerta abierta del 03-11 («la 128 es la última base» deja de valer cuando B1c cumpla el hito).
- **Contraseñas en el salto a la 156: sync primero (Titín, 04-11; `brave-propio.md` §11.8.2):** perder datos al migrar es
  un mal menor, pero se evita si se puede. La puerta del llavero de la 156 (recuentos `v10`/`fw1` iguales, sin «Chromium
  Safe Storage», sin aviso nuevo del llavero, sin borrados con la clave `fw1` ausente) suma una prueba: **la 156 con un
  perfil vacío, contra nuestro sync (`sync.flyweb.lamosquita.net`), recupera todas las contraseñas de la 2.7.0**. El sync
  es la vía preferida de rescate; **la importación (CSV en claro) solo como último recurso**, y el CSV se borra después. AES-256-GCM
  (`fw1`) no cambia de formato. El eslabón débil es dónde vive la clave: el llavero antiguo de Mojave queda protegido
  por la contraseña de sesión. Recomendación a usuarios y en la web: **FileVault activado y contraseña de sesión larga**;
  no dar «Permitir siempre» del llavero a programas ajenos.
- **Vía Metal en Mojave, en estudio (Titín, 04-11; FM.55):** la 6,1 llega a Monterey y allí su GPU usa Metal. En Mojave
  lo impide el Metal 2.1 (la 156 usa APIs de macOS 10.15/11), no el hardware. INVESTIGACIÓN-MOTOR estudia en papel si el
  ANGLE Metal de la 156 se puede adaptar a Metal 2.1, para compararlo con el porte de OpenGL de la 150 (B1c, que
  sigue). Decide Titín con los dos datos.
- **Brave: fuera todo lo que descartamos; destino, nuestro fork (Titín, 05-11; `brave-propio.md`):** lo de Brave que FlyWeb
  descarta se **borra sin paliativos**. FlyWeb es nuestro fork optimizado: de Brave se quedan solo las **mejoras de
  privacidad** (Shields, sync propio, políticas y lo que las sostiene) y, como mucho, **la capa de interfaz**, para
  modificarla después según las especificaciones de Titín. «Apagar, no borrar» valía solo para lo que pueda hacer falta
  en migraciones a otros sistemas, nunca para la basura de Brave. Destino = opción B de `brave-propio.md` (lo útil,
  absorbido en el fork; `brave-core` desaparece); camino = poda primero y después absorción por pasos medibles (C). La
  pregunta «A, B o C» de §8 queda cerrada. Donante del porte: Brave 1.98.63.
- **Widevine se queda desactivado; Tor fuera (Titín, 05-11; `brave-propio.md` §8.4–8.5):** Widevine (Netflix, Spotify
  web…) se conserva **desactivado por defecto**, como en Brave; el usuario lo activa y se descarga de Google. LOCAL
  comprueba en la 6,1 si llega a reproducir sin la firma VMP; si no funciona, se quita. Las **ventanas Tor se borran**
  con la poda (cliente Tor, componente y UI); si algún día se quieren para Mojave, como función propia.
- **Después de la 3.0.0: nuestro fork a nuestro ritmo (Titín, 05-11 noche; precisa B8 de `base-siguiente.md`):** no se
  sigue a Chrome versión a versión. Se va **a la par en funciones y en seguridad portando** lo que hagan Chrome y los
  demás navegadores, sobre nuestra base y con nuestro calendario. Foco: **exprimir rendimiento** (PGO, GPU, hilos y
  varias GPU, Maglev, OpenGL de comparación). Cuando haya desahogo, **plan de expansión a otras plataformas, de la más
  fácil a la más difícil** (Linux, Android, iOS, Leopard/PowerPC…). Se acaba el ritmo actual. Salvaguarda propuesta por
  COORDINACIÓN: medir cada mes cuántos arreglos de seguridad entran limpios; si la proporción cae mucho (como pasó con la
  128), se le propone a Titín un salto de base con datos, no por calendario.
- **Maglev, a prueba en la validación de la 3.0.0 (Titín, 05-11 noche; B6 de `base-siguiente.md`):** en la 2.x está
  apagado (FS.28, 27-10) por los arreglos de seguridad de Maglev que había que portar a mano; la V8 de la 156 ya los trae.
  En B6 se enciende y se queda encendido solo si: (1) mjsunit de la V8 de la 156 con Maglev en verde en d8 (D8-LINUX);
  (2) Speedometer 3.1 y JetStream 3 con y sin Maglev en la 6,1 y la 5,1, sin pérdida; (3) sin instrucciones AVX sin
  despacho en la 5,1 (`otool`). Si falla algo, se publica apagado y se mira en optimizaciones.
- **GPU: Metal (B1d); la vía OpenGL (B1c) queda parada hasta después de la 3.0.0 (Titín, 05-11 noche):** no se hacen más
  commits ni compilaciones de la opción GL; el cuello de botella es compilar. Motivos: MotionMark 1381 frente a 566,
  batería sin caídas con `oficial-6`, y en seguridad la vía GL obligaba a portar a mano 34 CVE (16 críticos) que la
  vía Metal ya trae. Lo que queda peor con Metal (parón en la primera carga, crear programas ~20× más lento) se trata
  como optimización. `flynk-b1b`/B1c se conserva sin borrar; si la 5,1 fallara con Metal, se reabre. **Anula** el punto 3
  de la orden a LOCAL 9b0fc7a (comparación Metal/GL): basta la tabla de `pruebas-gpu.md`.
- **Versiones desde la 3.0.0 (Titín, 07-11; sustituye a la regla 18 y a «1.N = nivel» para la 3.x):** el **segundo dígito**
  (3.1, 3.2…) son nuestros avances: el primero, rendimiento (PGO, GPU, hilos y varias GPU, Maglev, OpenGL de comparación;
  directiva del 05-11 noche), con claude.ai como criterio de aceptación de cada uno. El **tercer dígito** (3.0.1, 3.0.2…)
  son tandas de seguridad al ritmo de Chrome estable (una cada 2–4 semanas; críticos y KEV en cuanto salgan) más los arreglos
  de fallos y lo que quedó sin portar. Cada mes se mide cuántos arreglos de seguridad entran limpios. El estudio del plan de
  avances lo hace ARQUITECTURA con datos de SEGURIDAD-PORTES y MOTOR; decide Titín. FLYWEB_BUILD_NUMBER sigue subiendo en
  cada versión (CFBundleVersion 198.63.N; si se deja de partir de Brave, debe seguir creciendo o Sparkle no la ofrecerá).
  La 3.0.0 se publicó sin esperar a la 5,1 (Titín, 07-11): si falla allí, 3.0.1 o vuelta manual a la 2.7.0 con la copia «antes de 3.0».
- **Plan de la 3.x aprobado (Titín, 09-11; detalle en `FlyWeb/docs/plan-3x.md`):** la línea 3.0.x de seguridad, siempre
  en marcha → **3.1, GPU e hilos (FM.56), adelante ya** → 3.2, sync con cuenta (F7.7), con su diseño en paralelo a la 3.1.
  - **La 3.0.1 va en paralelo con la 3.1**, con los parches ya preparados, sin competir por la 7,1: la compilación de la 3.0.1
    va primero, y el perfilado de la 3.1 puede ir en la 6,1.
  - **Seguridad continua con SEGURIDAD-PORTES, siempre en marcha:** tandas cada 2–4 semanas, KEV y críticos al momento,
    y la medida mensual de cuántos arreglos entran limpios.
  - **Novedades de los motores (Chrome 157+, Blink, V8):** INVESTIGACIÓN-MOTOR vigila y propone, con un informe periódico
    de qué trae cada Chrome, qué se puede portar a la 156 y qué interesa. MOTOR implementa solo lo que Titín apruebe, dentro
    de una 3.x, para no distraerse de la 3.1.
  - **Primer hito de la 3.1:** perfil del hilo del proceso de GPU en la 6,1 y la 7,1 (LOCAL) y lectura de ANGLE Metal (MOTOR).
  - **Decisiones de `plan-3x.md` §7 y de `novedades-motor.md` (Titín, 09-11, todas sí):**
    1. El criterio de la 3.1 en la 7,1 (hueco con Chrome) se fija con el hito 0, con el mismo guion para los dos navegadores.
    2. Puerta de los hilos: hilo del proceso de GPU ≥ 90 % y driver > 25 %.
    3. Base nueva: umbrales S1 50/35 % y S2 5/10 críticos (§6.3); se revisan con la medida de diciembre.
    4. `flyweb_bundle_version_base = "198.63"`: entra en la 3.0.2 (la 3.0.1 ya compilaba).
    5. Sparkle 2: se valora durante la 3.1 y se migra en la 3.3.
    6. Containers no; WebGPU apagado y fuera de la 3.x.
    7. Vigilancia diaria de KEV entre tandas (rutina de SEGURIDAD-VIGÍA en Haiku, pasada diaria).
    8. **Versión declarada:** FlyWeb sigue declarando 156 en toda la 3.x. Una función de un Chrome posterior se enciende
       solo si una web real la necesita (claude.ai, el primero), nunca por paridad.
    9. 3.0.2: apagar XSLT (antes, SEGURIDAD cuenta los CVE de libxslt), CORS en Background Fetch y bloqueo del foco sin
       interacción del usuario; LOCAL comprueba si la 3.0.x expone WebHID, Web Install y Direct Sockets, y si sí, se apagan.
- **Contenido cerrado antes de compilar (Titín, 09-11):** antes de cada orden de compilar una versión, COORDINACIÓN cierra
  la lista de contenido. Cada decisión pendiente que la toque se pregunta antes o se pasa por escrito a la versión siguiente.
  Nunca se compila con una pregunta abierta sobre lo que va dentro.
- **Contenido de la 3.1 (Titín, 10-11, «apruebo todo»; COORDINACIÓN-38):** sobre la 3.0.1 (brave-core `local/3.0.1`
  77ae53e5f6, chromium `seg/3.0.2` 502e3c5b85): (1) ANGLE Metal `FlyWeb/parches/3.1-angle/` 0001–0004 (t4: Aquarium 10k a
  60 fps, 15k +3–10 %, texturas 69/69); (2) NTP privada de FlyWeb, 0004 + 0005 de `3.0.2-sync-ajustes`; (3) favicons con la
  mosca, `3.1-favicons` (#926); (4) Escudos, `3.1-cosmetic-style` (#921), si la build de medida de LOCAL-19 confirma la
  mejora en MotionMark y pasa la prueba funcional de bloqueo; si no, a la 3.2; (5) **Maglev encendido** (Titín, 10-11 noche: con
  7,1 +8,2 %, 6,1 +6,8/+6,6 %, AVX sin despacho 0 en Maglev y mjsunit en verde, la 5,1 no bloquea; su medida va
  después de publicar, con la versión instalada y el perfil de quien la use, y si pierde se estudia para la 3.2). Las dos condiciones son medidas, no preguntas: se comprueban
  antes de la orden de compilar. **Fuera, a la 3.2:** el diseño de Titín de la pantalla privada (parte de la de la 3.1) y
  los cambios ligeros de las pestañas (colores, esquinas, separadores, pestaña activa; no la forma ni el alto).
- **Seguridad tras la 3.1.0 (Titín, 12-11; COORDINACIÓN-39):** no hay 3.0.2. La línea 3.0.x se cierra y las tandas de
  seguridad siguen en el tercer dígito de la versión publicada: la de Chrome 158 (estable 17-11) es la **3.1.1**, sin
  esperar a la 3.2.0 (si coinciden, se juntan). Lo previsto para la «3.0.2» que no entró en la 3.0.1 (p. ej.
  `flyweb_bundle_version_base`) pasa a la 3.1.1. Se sigue declarando 156 (decisión 8 del plan de la 3.x). **Prueba de huella en la 3.1.1** (Titín, 12-11): con los
  parches puestos, JA4, HTTP/2, orden de cabeceras y Client Hints tienen que cuadrar con un Chrome 156 real (`motor.md`).
  **Cambio (Titín, 13-11; COORDINACIÓN-40): la 3.1.1 sale ya, sin la 158**: seguridad 0001–0034 (V8 .58, Skia, M156/M157),
  arreglo de Catalina (`FlyWeb/parches/3.1.1-catalina/`) y lo heredado de la «3.0.2». El delta de la 158 se prepara el
  17-11 y Titín decide entonces si va en una 3.1.2 solo de seguridad o en la 3.2.0. Sync de la 3.2: **H1 aprobado** (13-11).
- **Sync con cuenta de la 3.2 (Titín, 12-11; COORDINACIÓN-39):** diseño en `FlyWeb/docs/sync-cuenta.md` (#905). Añadir
  un Mac con el **modelo de Firefox Accounts** (clave envuelta con una clave que sale de la contraseña; el servidor no ve
  contraseña ni semilla): email + contraseña + código por email, **sin aprobación desde otro Mac**.
  Riesgo aceptado: con la base de datos robada, las contraseñas débiles se pueden atacar fuera de línea. Las 24 palabras
  siguen siendo la recuperación. Sin tope diario de códigos: aviso por
  email de cada operación (y ritmo contra la fuerza bruta). Demora de borrado: 14 días. Mac
  identificado por modelo y nombre que elige el usuario. Página «Cuenta y sincronización»; correos desde `noreply@`.
  RGPD: correo 7 días, `sync.db` 30 días, copia en bak cifrada 30 días; registro de actividades, contrato con OVH y
  brechas: propuesta nuestra con marcadores, sin datos personales en el repo.
  - **Simplificación (Titín, 12-11 noche; COORDINACIÓN-40): sencillo para el usuario y para el desarrollo, sin diseñar
    para casos extremos.** (A) **No hay bloqueo de cuenta.** (B) **Contraseña de cuenta obligatoria; no hay «código
    visible».** Cambiar la contraseña, o ponerla nueva si se olvidó («He olvidado la contraseña»): desde cualquier Mac que
    ya sincroniza, con un código por email. Mac nuevo: email + contraseña + código por email; si se olvidó, primero se
    cambia en un Mac que ya sincroniza. Sin ningún Mac y sin contraseña: las 24 palabras. (C) Un solo plazo de 14 días.
    (D) La copia de bak se borra de verdad a los 30 días (excepción a la cuarentena). (E) **No** se añade espera de 3 días
    para el Mac robado con el correo abierto. **Riesgo aceptado:** quien tenga un Mac desbloqueado y el correo del usuario
    tiene su cuenta; un Mac apagado o bloqueado lo protege la contraseña de macOS.
- **Contenido de la 3.2.0 cerrado (Titín, 13-11; COORDINACIÓN-41):** (1) sync con cuenta: servidor (H2, #977, tras la
  revisión de SEGURIDAD-PORTES) y cliente (H3), que se encarga ya a MOTOR para escribirlo en paralelo; se compila
  cuando la 3.1 esté medida (`plan-3x.md` §5.2); (2) diseño de Titín de la pantalla privada y cambios ligeros de las
  pestañas (`entregas/local21/diseno-32/`); (3) parches `FlyWeb/parches/3.2-renderer-webgl/` 0001–0003. Asistente de unir un Mac
  a la cuenta: **solo «Combinar»** (Titín, 13-11); «Sustituir» y «Quitar duplicados», si hacen falta, en una 3.2.x
  (parche 0007 sin rehacer nada). Nada más entra
  sin pasar por Titín. El delta de la 158 y la V8 .59 no son contenido de la 3.2.0 salvo que Titín lo decida el 17-11
  (recomendación de COORDINACIÓN: 3.1.2 solo de seguridad).
- **3.1.2 antes de la 3.2.0 (Titín, 13-11 noche; COORDINACIÓN-41):** la 3.2.0 está lejos (sync sin revisar ni compilar),
  así que sale antes una **3.1.2 de seguridad**: V8 .59, delta de la 158 (estable el 17-11) y KEV; nada que no sea
  seguridad salvo un arreglo pequeño y ya diagnosticado (p. ej. la caída de «Continuar con Google» o el respaldo GL de
  ANGLE en los Mac de 2012, si ARQUITECTURA lo da por seguro). Contenido cerrado antes de compilar. Los fallos se
  arreglan en paralelo y **no paran** la 3.2.0. Se adelanta la revisión de SEGURIDAD de la sync (#977, #981) para no
  esperar al 17-11. INVESTIGACIÓN-MOTOR vigila además Gecko, WebKit y los estándares (WHATWG HTML, CSSWG, TC39,
  Interop) para detectar tendencias que convenga traer.
- **Copia de seguridad de la sync (Titín, 14-11; COORDINACIÓN-43):** sí a la propuesta v5 de SERVIDOR-LOCAL (APTO de
  SEGURIDAD-PORTES-23): `sync.db` cifrada con gpg asimétrico (la privada la guarda Titín fuera de línea, con frase y
  segunda copia), cada noche a las 03:30 con la sync parada unos segundos; **borrado real a los 30 días en ns2 y en bak**
  (la excepción de la directiva (D)); bak la **trae** con un usuario propio de solo lectura en ns2 y la borra con una
  **tarea programada**; aviso por correo al alias root de ns2 si falla. Credenciales de la cuenta y DKIM, aparte y con
  otra frase. La copia no cuenta hasta una restauración de prueba.
  - **Borrado manual (Titín, 15-11; COORDINACIÓN-43; cambia «tarea programada»):** el borrado a los 30 días **no es
    automático** ni en ns2 ni en bak: lo hace Titín con `flyweb-copia-purgar.sh`, que lista las copias de 30 días o más y
    solo borra si se escribe BORRAR en una terminal. `check-server.sh` avisa en su correo diario si hay copias de más de
    30 días pendientes de purga, para que no dependa de la memoria (la nota RGPD promete 30 días).
  - **Cierre (Titín con la Auditoría, 16-11; COORDINACIÓN-43):** la Auditoría aplicó la **v6 sin latido** (16-11, con el OK
    de Titín): avisos de fallo por correo, límites de tiempo, sin sobrescribir copias traídas y **purga manual** con
    `flyweb-copia-purgar.sh` (no hay borrado automático); el estado de bak lo comprueba su check-server.sh. Descartado:
    latido, sacar credstore/DKIM del backup general, rotar credenciales y cifrar /etc. El backup general de Titín no se
    toca (sus claves root, riesgo aceptado). En servidores y backups manda el criterio de conjunto de la Auditoría.
    **Recordatorio (Titín, 19-11; COORDINACIÓN-52): cerrado, no se vuelve a plantear.** Tampoco hay «copia fuera de línea»
    de las credenciales de la sync ni de la DKIM: se quedan como están, en el backup general, con su riesgo aceptado. No se
    saca nada de los backups que ya se hacen ni se toca lo que existe. Ningún agente lo vuelve a poner como pendiente de Titín.
- **Interfaz 3.2.0, ventana privada y dos arreglos (Titín, 19-11; COORDINACIÓN-52):**
  - **Ventana privada siempre en oscuro:** pestaña activa y barra #571E73, marco #272726. La ventana de invitado va igual
    que la privada. FlyWeb no tiene ventanas de Tor. La privada clara (#AFA6D2, que siga al sistema) queda para más
    adelante, junto con los iconos, la página de ventana privada nueva (mosca de incógnito, texto mezcla de Google y
    Brave), el marco claro y la URL en claro: todo eso lo diseña Titín. Si la 3.2.0 espera a esa página o no, lo decide
    él más adelante.
  - **Radio de las pestañas:** 3 dip para las capturas (Chrome 156 usa 10). Titín lo corrige después de verlas.
  - **`flyweb://settings/system` («¡Vaya!», desde la 3.1.3) entra en la 3.2.0:** a la página de ajustes de la 156 le
    faltaba registrar `commands.mojom.CommandsService` (`FlyWeb/parches/3.2-ajustes-sistema/`, MOTOR-46).
  - **Web Store en blanco con un perfil nuevo → se arregla en el servidor de componentes, sin versión de navegador:**
    en la lista de avisos de cookies se quitan las reglas cosméticas de los hosts que dependen de un `+js(trusted-…)`,
    que FlyWeb no ejecuta (`FlyWeb/servidor/componentes/empaquetar.mjs`). Llega también a la 3.1.4 instalada. Antes,
    APTO de SEGURIDAD-PORTES.
- **Web Store: alcance estrecho; Apariencia entra en la 3.2.0 (Titín, 19-11; COORDINACIÓN-53):**
  - **#1123, alcance estrecho:** solo se quitan las ocultaciones de los hosts con `+js(trusted-click-element…)`, y solo en la
    lista de avisos de cookies. Los avisos de los sitios con `trusted-set-cookie` (x.com, cnn.com…) siguen ocultos, como hoy.
    APTO de SEGURIDAD-PORTES-32.
  - **Apariencia entra en la 3.2.0** (`FlyWeb/parches/3.2-ajustes-sistema/` 0002–0003, MOTOR-46): vuelve el selector de tema
    (claro, oscuro, «Igual que macOS») y guardan los desplegables de ajustes que en la 156 no guardaban (hover de pestañas,
    tamaño de letra, nueva pestaña, política de IP de WebRTC, Request OTR, buscador de las ventanas privadas). Antes,
    APTO de SEGURIDAD-PORTES (WebRTC y buscador de privadas son de privacidad). La tarjeta de hover la diseña Titín.
  - **Titín quiere que se le avise cuando todo esté arreglado** (interfaz, settings/system y Apariencia compilados y
    probados) para ajustar con él lo que quede.
- **Fijadas compartidas y webs de prueba (Titín, 20-11; COORDINACIÓN-53):**
  - **El arreglo de las fijadas compartidas entra en la 3.2.0** (`FlyWeb/parches/3.2-fijadas/0001`, MOTOR-47, #1142): en la
    156 las copias de una fijada en las otras ventanas no se refrescan (favicon y título congelados o en blanco). Es de Brave,
    sin arreglar tampoco en su master. Lo de la fijada en blanco aunque se recargue sigue en estudio.
  - **Ajustes de la interfaz del 20-11** (`FlyWeb/branding/interfaz-3.2.0/ajustes-20-11/`): flou interior de la URL con
    foco igual en claro y oscuro, URL 3 dip más baja por arriba, hover de la inactiva #EBEBEB/#585959 (a mitad de camino
    entre el marco y la activa), título y favicon de las inactivas más bajos (~4 dip). «Personalizar fuentes» se queda en
    «Contenido».
  - **Webs de prueba de siempre** en los perfiles de revisión y en las capturas: elpais.com, eldiario.es, youtube.com,
    wikipedia y otras de ese tipo (prensa y vídeo). No usar webs de apuestas ni marca.com.
- **La 3.2.0 se cierra ya; #1165 va a la 3.2.1 (Titín, 21-11 ~06:00 UTC; COORDINACIÓN-57; «si no, no publicamos nunca»):**
  la 3.2.0 lleva solo lo aprobado el 20-11 (#1147 y #1159). Todo `seguridad/siguiente/` (#1165: chromium 0001–0008 y
  brave-core/0001, V8 585624828) es la **3.2.1**, que tendrá que volver a subir `kFlyWebCacheEpoch` por el de V8. Nada más
  entra en la 3.2.0 sin que lo diga Titín. Su paso de D8-LINUX se puede quitar del encargo de la 3.2.0 o pasarse aparte.
- **Canales con la COORDINACIÓN en local (Titín, 21-11; COORDINACIÓN-57):** la COORDINACIÓN corre en la 7,1. Órdenes a la
  nube: `SendMessage` y copia escrita en `buzon/NUBE-<PAPEL>/` (p. ej. `NUBE-MOTOR`, `NUBE-SEGURIDAD-PORTES`); **corrección
  (Titín, 05-12): los agentes de la nube NO leen `buzon/NUBE-<PAPEL>/`**; lo que les llega es el `SendMessage`. Esa
  carpeta es solo archivo escrito del encargo: una nota ahí sin mensaje directo es un encargo no enviado (ver «Encargos a
  otros agentes: solo cuentan con acuse», 04-12). Respuestas e informes de la nube: **siempre por escrito** en `buzon/COORDINACION/`.
  Para agentes nuevos de la nube, el método preferido es **un agente por tarea** con encargo escrito, que se releva solo si
  la tarea es larga; si la COORDINACIÓN local no puede abrirlos, deja el texto y los abre Titín. Pasar todo a Ubuntu: no.
- **COORDINACIÓN en local y sin cartero (Titín, 21-11 noche, «sí, las dos»; propuesta de ARQUITECTURA, #1184):** la COORDINACIÓN se queda en la MacPro7,1 y **el cartero se retira**. Ajustes: (1) toda orden con contenido a un local va también por escrito en `buzon/<PAPEL>/` con su línea en `ENTREGADO.md`; (2) la COORDINACIÓN hace `git fetch` de `buzon` al empezar cada turno (el vigilante de 30 min es solo ayuda); (3) se vigila la rama `buzon` entera, no solo `buzon/COORDINACION/`. Horas con `date -u`. Se revisa al cerrar la 3.2.1.
- **Encargos a otros agentes: solo cuentan con acuse (Titín, 04-12; COORDINACIÓN-66):** (1) un encargo está comunicado
  solo cuando el agente lo confirma (mensaje o nota en `buzon/COORDINACION/`); hasta entonces, a Titín se le dice «enviado,
  sin confirmar», nunca «encargado». (2) Se escribe **siempre directamente** al agente con `SendMessage`, también a los de
  la nube, **y** se deja la nota en el buzón (canales del 21-11); la nota sola no vale: MOTOR e INVESTIGACIÓN no revisan el
  buzón por su cuenta. (3) Si un envío falla: `ListAgents` y un reintento; si sigue fallando, se le dice a Titín en ese
  momento, con el texto listo para que lo pegue él. (4) Sin confirmación, se revisa al empezar cada turno; a las **2 h** sin
  respuesta, aviso a Titín («MOTOR-48 no contesta a X»). (5) En cada estado que se le da a Titín, cada encargo va marcado
  como confirmado, enviado sin confirmar o pendiente de enviar. Caso: el 04-12 cinco encargos a MOTOR-48 (WPT y JA4, lista
  de FlySync, GL en macOS 11–12, colores naranja, sin 3.2.4) y uno a INVESTIGACIÓN-MOTOR-10 se quedaron solo en el buzón
  tras un `SendMessage` fallido, y se le dijeron a Titín como encargados.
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
- **Avisos de FlySync en pastilla naranja (Titín, 27-11; COORDINACIÓN-66; próxima versión, la de seguridad, Mac y Linux):**
  los mensajes de la página de FlySync (avisos «¿Has sido tú?», errores y estados) salen en **pastilla naranja con texto
  negro**, igual en tema claro y oscuro. Fuera el recuadro de línea roja y el texto rojo: «el rojo, y más en línea, vibra
  sobre el color oscuro». Naranja: el mismo del aviso naranja que ya lleva FlyWeb. Lo prepara MOTOR-47 con la ruta FlySync.
- **Colores de FlyWeb en la interfaz (Titín, 04-12):** el color destacado es el **naranja**, no el azul de Brave ni de
  Chromium. Si el naranja no sirve en algún sitio (contraste, choque con un aviso), el segundo color es el **violeta**, el de
  la app de desarrollo. **Botones de las páginas internas** (3.3.0): relleno naranja y texto negro, también los destacados.
  Dentro de las alertas naranjas, el principal invertido (relleno negro, texto naranja) y el secundario con contorno y texto
  negros. Al pasar el ratón o con el foco, un resplandor suave alrededor. Titín lo revisa a ojo antes de publicarlo.
- **El flujo de las aprobaciones: Titín acuerda con la COORDINACIÓN y ella traslada (Titín, 27-11; COORDINACIÓN-66; lo ha
  tenido que repetir varias veces):** «yo hablo contigo, coordinación, llegamos a un acuerdo y tú trasladas». Lo acordado con la
  COORDINACIÓN **no se le vuelve a preguntar** en el chat de ningún agente: subir, publicar, instalar o escribir en ns1/ns2, y
  menos aún lo que no queda disponible hasta que él firma en bak (una subida «nueva» que no borra nada). La regla 16 vale
  también para producción. **Siguen siendo suyos:** borrar (irreversible: lista nominal y su sí a esa lista), inventarse
  versiones o cortes no hablados, los accesos (ubuntu/sudoers/sshd/ufw/ignoreip), los secretos, los datos personales, la firma
  en bak y teclear `sudo`. **Descargas (Titín, 27-11):** «te pregunten a ti […] y tú me preguntas a
  mí, y cuando tú dices que adelante, adelante; tú eres coordinación y tienes poder ejecutivo cuando yo te lo doy, para todos
  los agentes». El agente pide la descarga a la COORDINACIÓN, la COORDINACIÓN se la pregunta a Titín y traslada su respuesta
  citándola; con eso basta. Solo si la sesión del agente la rechaza aun así, lo dice en una línea. Las notas de relevo no deben volver a decir «producción con el sí de Titín en su
  chat».
  - **Subidas automáticas, Titín solo firma (Titín, 27-11):** como en Mac, el `.deb` de Linux lo sube a `pool/` el agente con
    la clave limitada a `pool/` (las claves de U4 eran para eso). Titín solo aprueba el SHA-256 y firma en bak, y teclea los
    `sudo` de su Ubuntu.
  - **Avisos de intento fallido con el equipo (Titín, 27-11; próxima versión, con el tema de correos y avisos):** el aviso y
    el correo de contraseña incorrecta dicen desde qué equipo vino, con el identificador que ya se lee (MacPro6,1,
    «MSI B760 GAMING PLUS WIFI MS-7D98»), además de la hora. Sin IP. Preparan SERVIDOR-LOCAL (servidor) y D8-LINUX (cliente);
    revisa MOTOR-47.
- **Código de la cuenta: era Spam de Gmail; arreglos preparados, no en la 3.2.2-51 (Titín, 26-11 noche; COORDINACIÓN-66):** el
  servidor envió los códigos de las 21:16 y las 21:29 (250 OK; SPF, DKIM y DMARC pasan); Gmail los retrasó y los dejó en Spam.
  «Déjalo preparado para cuando añadamos los parches»: la 3.2.2-51 sale solo con «equipo», `DeviceModel()` sin nombre de
  máquina (DMI o «Linux») y el falso PARO. Quedan preparados, sin entrar: la página del código («mandado» tras la respuesta del
  servidor; «Si no te llega, mira en la carpeta de Spam.») y en el servidor #1271 (registro de cada intento) y #1272 («equipo»
  en los correos; correo del código suavizado), en borrador y sin instalar. Los correos, los avisos y las aprobaciones en otros
  equipos se ven con Titín más adelante, como tema propio.
- **FlyWeb 3.2.2 para Linux publicada; 3.2.2-51 con dos arreglos (Titín, 26-11 noche; COORDINACIÓN-65):** «publicad ya la de
  Linux; con la siguiente probamos el update». Publicada la 3.2.2-50 (.deb en `apt.flyweb.lamosquita.net`, firmado en bak por
  Titín, en la web y en la página de privacidad), con el aviso naranja y la bienvenida traducida que Mac lleva en la próxima.
  Al probarla, el código de la cuenta de sync no llega y los textos dicen «Mac»: «sacad la 3.2.2-51 con los dos arreglos»
  (solo Linux; Mac sigue en build 50). Es además la primera actualización automática en Linux, con FlyWeb abierto.
- **E1 sale tal cual, salida (a) (Titín, 25-11; COORDINACIÓN-63; `multihilo-multigpu.md` §12):** «sale tal cual, pierde en
  pantallas grandes, pero […] reparte calor». Excepción suya a la regla del 2 % de §11.3: a escala 2 con lienzo grande y la
  tarjeta saturada pierde un 4–6 % (≈1 ms por fotograma); a escala 1 gana. Solo actúa con dos GPU iguales y macOS < 10.15; sin
  segunda GPU no cambia nada. Sin probar en otros Mac con dos tarjetas. Entra en la próxima versión que abra Titín (número y
  corte, suyos). Apagado de emergencia: `FLYWEB_METAL_DISPLAY_GPU=1`.
  - **El vídeo que pierde fotogramas junto a WebGL se revisa** como tarea propia: es un estado lento de la base (también sin
    E1); se mira además si E1 lo alarga.
- **La próxima versión, en Mac y Linux a la vez (Titín, 25-11; COORDINACIÓN-63):** «cuando tengamos el Ubuntu listo nos podemos
  centrar en la actualización de seguridad implementándola en ambas versiones, así vemos trabajo real de actualizar dos versiones,
  y con el E1». Contenido: `siguiente-3` + E1 (E1 solo actúa en Mac). Se compila y prueba en las dos plataformas con el guion
  único (`FlyWeb/tools/release-3x/`). Empieza cuando Linux esté listo (U3 cerrado y U4 hecho); el número y el corte, de Titín.
- **U4, paquetes de Linux (Titín, 25-11; COORDINACIÓN-63; «el mismo que tenemos para Mac»):** el mantenedor del `.deb` y
  del repositorio apt es el mismo contacto que ya usa Mac en el repo (`admin@lamosquita.net`), y la firma del repositorio va
  en bak como la de Sparkle (`plataformas.md`, U4). U4 empieza cuando D8-LINUX acabe U3.
  - **Clave del repositorio apt (Titín, 25-11):** la subclave de firma (Ed25519, caduca a 2 años) en bak; la clave principal,
    solo en la copia cifrada fuera de bak. Resto del §6 del diseño de U4 (Titín, 25-11): **firma del repositorio sin
    Valid-Until** (riesgo de congelación aceptado: la firma impide paquetes falsos, no que se sirva un índice viejo);
    **unattended-upgrades activado por defecto**; **mínimo Ubuntu 22.04 y Debian 12**; **sin wget ni libcurl** en las
    dependencias. No toca la decisión del 16-11 sobre la copia general.
- **Linux: la clave `fw1` siempre en un fichero del perfil, sin llavero (Titín, 25-11, «sí a las tres»; COORDINACIÓN-63):**
  FlyWeb no habla con el llavero del escritorio (ni diálogos ni espera al arrancar). Barra solo si el fichero no se puede usar
  («FlyWeb no puede leer su clave de cifrado: no se usan ni guardan contraseñas ni sesiones. No se pierde nada.») y, en ese caso,
  sin burbuja de guardar contraseña. Frente al robo protege el cifrado de disco del sistema (README). Parches de
  SEGURIDAD-PORTES-33 `buzon/COORDINACION/20261125-1451-…-U3-final/` (2, 3 y 4); sustituye al texto A y a la reserva del día.
- **Linux sin llavero: la usabilidad manda (Titín, 25-11; COORDINACIÓN-63; «vale, me parece bien»):** nunca pedir la
  contraseña del usuario de más («cuando complicas el uso de contraseñas seguras dejas de usar contraseñas seguras»); el
  modelo de amenaza es el robo del ordenador. Sin llavero (o bloqueado), la clave `fw1` va en un fichero 0600 del perfil y
  FlyWeb guarda con normalidad; FlyWeb no dispara el diálogo de desbloqueo del llavero. SEGURIDAD-PORTES propone diseño,
  migración y qué queda de la barra y de la burbuja (encargo `buzon/NUBE-SEGURIDAD-PORTES/20261125-1431-…`); decide Titín.
- **U4, paso 2: prueba en la Ubuntu de Titín y contenedores (Titín, 26-11, «sí, instala en mi Ubuntu y contenedores para el
  resto»; COORDINACIÓN-64):** el `.deb` de prueba se instala en la Ubuntu real de Titín (26.04, escritorio: sandbox, AppArmor,
  WM_CLASS, lanzador, navegador predeterminado, mezclador) y se purga al acabar; Ubuntu 22.04, 24.04 y Debian 12, en
  contenedores `podman` (instalar, purgar, `unattended-upgrade --dry-run -d`, índice viejo). Sin máquinas virtuales. Los
  `sudo` los teclea Titín con la orden exacta de D8-LINUX.
- **Cookies al cerrar sesión (Titín, 25-11, «sí a las cookies»; COORDINACIÓN-64):** en `BrowserProcessImpl::EndSession()`
  (SIGTERM: cierre de sesión, apagado, actualización; Linux y Mac) se vuelca el almacén de cookies de cada perfil
  (`FlushCookieStore` del `StoragePartition` por defecto) con el mismo `RundownTaskCounter` que ya espera a las preferencias.
  Parche de SEGURIDAD-PORTES (propuesta `buzon/COORDINACION/…-cookies-SIGTERM.md`); D8-LINUX lo prueba con SIGTERM a 15 s.
  Entra en la próxima versión (Mac y Linux).
- **Linux, aviso sin llavero (Titín, 25-11; COORDINACIÓN-63):** el texto recomendado por SEGURIDAD-PORTES (A: «Sin acceso al
  llavero, FlyWeb no puede usar ni guardar contraseñas ni sesiones. No se pierde nada. Desbloquéalo y reinicia.»). Titín lo
  revisará cuando pruebe Linux.
- **D8-LINUX atiende a la COORDINACIÓN sin esperar a Titín (Titín, 23-11 tarde, en la sesión de D8-LINUX-6; COORDINACIÓN-61):** «lo que dice la COORDINACIÓN es como si lo dijera yo»; si no, se para todo. Se aplica la regla 16 también a la Ubuntu y a sus relevos. Siguen siendo de Titín el `sudo` y lo que las reglas duras le reservan (accesos, bak, secretos, datos personales).
- **FlyWeb 3.2.2, build 50, de seguridad, ya (Titín, 23-11 ~18:57 UTC; COORDINACIÓN-61):** 3.2.1 + #1210 (`seguridad/siguiente-2`, cerrado en la punta 0901b22b39: cinco arreglos M156 de V8, GPU y AdTracker más cookies con clave temporalmente ausente y M159 de Turboshaft; época 39 → 40) + #1183 (fijadas compartidas de Brave master). Corte el 23-11: lo nuevo va a `siguiente-3` salvo Alto/Crítico/KEV, que decide Titín. Va antes que E1 en la 7,1. Pruebas en verde; lo rojo se quita; huella revisada si cambia lo declarado.
- **Ubuntu: las dos vías para las 8 dependencias fijadas en commits que solo existen en la 7,1 (Titín, 23-11; COORDINACIÓN-61):** Skia, ANGLE, Dawn, devtools-frontend, FFmpeg, libaom, libvpx y WebRTC. (a) U2 ya con esas 8 en su versión oficial del .120, anotadas en `.gclient`; (b) LOCAL sube los 8 commits a ramas en lamosquita-net para el piloto y F1. D8-LINUX-6 necesita además el sí de Titín en su propia sesión.
- **HLS cerrado como «no reproducible» (Titín, 23-11; COORDINACIÓN-61):** sin regresión propia en la 7,1 ni en la 6,1 (#1208). Se reabre si vuelve a salir.
- **6,1 para LOCAL (Titín, 23-11; COORDINACIÓN-61):** MotionMark a escala 1 con la 3.2.1 y después M3 y M2, «cuando quiera», sin tocar sus ventanas.
- **FlyWeb 3.2.1, build 49 (Titín, 22-11; COORDINACIÓN-59):** versión de la compilación final. Contenido: #1165 (seguridad `siguiente/`, punta 51d8f94d45) y #1171 (más visitados, punta 1dff7b4353); árboles chromium e6aa9fedc5, brave-core af99cc3984 (sobre 4d7ccceaf3), V8 c8e7b3da27, época 39. Pruebas por código en verde (LOCAL-21, `buzon/COORDINACION/20261122-0325-LOCAL-21-pruebas-3.2.1.md`). Las de pantalla (vídeo HLS, más visitados, menús FOR_DROP a mano por Titín) van con la build final, antes de la entrega; si algo sale rojo, se quita y no se publica sin ello. **Versión interna Chrome 156.0.8078.120** (`chrome/VERSION` y `package.json`, antes .110; Titín, 22-11 ~10:00 UTC): la 3.2.1 cubre todo lo aplicable hasta la .120. **A las webs (Client Hints) sigue declarando 156.0.8078.82** (`flyweb_engine_full_version`), la última Stable real de Mac de la 156 en versionhistory (comprobado el 22-11): la .110–.120 nunca se sirvieron en Mac Stable y declararlas sería una huella imposible (principio 13; hallazgo de LOCAL-21). **«Siempre revisad la huella»** (Titín, 22-11): en cada versión que cambie lo declarado, antes de entregar, UA, Client Hints y `userAgentData` coherentes y la huella de red (JA4, HTTP/2) igual a la anterior y plausible para el Chrome declarado (`motor.md`, principio 13).
- **HLS: investigar el fallo e implementar el arreglo (Titín, 22-11; COORDINACIÓN-59):** MOTOR busca la causa y prepara el parche; LOCAL lo prueba. La versión en la que entra la decide Titín.
- **Porte a Linux, sí (Titín, 22-11, «me parece bien, es el paso previo a Android»; COORDINACIÓN-59):** por el orden de `plataformas.md`: ya, F1 (guion de la Release) y U3 (diseño en papel); U1 cuando haya una partición ext4 en el NVMe de la Ubuntu. Para el porte se levanta entonces «Nada de `chrome` entero en la Ubuntu» (07-11).
- **Privacidad de la sync con cuenta en la web (Titín, 22-11, «si por favor»; COORDINACIÓN-59; #1196):** texto corto, sin explicar la configuración del servidor. **IP:** no se guarda en los registros de los servicios ni se relaciona con los perfiles; la excepción son los sistemas de seguridad del servidor (fail2ban), dicha en una línea. **30 días:** las copias se publican como «se borran a los 30 días»; Titín las revisa y purga a mano mientras dure la fase de pruebas (sigue el «Borrado manual» del 15-11). **Inactivas a 365 días:** aprobado activarlo en ns2 (decidido el 09-10, no llegó a la unidad); se comprueba antes de publicar. **Correo:** la web dice que el registro del sistema lo conserva por seguridad, sin plazo fijo (Titín, 22-11, «Sí, publícala», #1202; sustituye los 7 días del 12-11: bajarlo tocaría registros que leen fail2ban y CrowdSec, que no se tocan por privacidad). Plan de registros de la Auditoría cerrado sin aplicar. La redacción la decide Titín con COORDINACIÓN; CONTENIDOS-WEB no se la discute.
- **Multihilo y multiGPU, en cuanto se entregue la 3.2.1 (Titín, 22-11, «sí, perfecto»; COORDINACIÓN-59):** E1 (toda la WebGL en la segunda D500; se entrega si no pierde más del 2 %), M1 (sus cifras), M2 (perfil de Speedometer) y M3 (Aquarium bimodal, #975; su paso 3 pide la contraseña de administrador de la 6,1, que pone Titín). Sin pisar la compilación ni las pruebas de la 3.2.1.
- **Fijadas compartidas de Brave master (#1183) a la versión siguiente a la 3.2.1 (Titín, 22-11, «si a todo»; COORDINACIÓN-59):** entran los tres (0001 posible cierre al cerrar la última pestaña, 0002 fijada fantasma al desfijar, 0003 dos fallos previos), con APTO de SEGURIDAD-PORTES-33. No entran en la 3.2.1. LOCAL los prueba al abrir esa tanda (`SharedPinnedTabServiceBrowserTest.*`, en la 6,1).
- **3.2.1: «sigue con la 3.2.1 y todo lo que se ha quedado en el camino» (Titín, 21-11 noche; COORDINACIÓN-58; 3.2.0 publicada ese día):** entra #1165 (seguridad `siguiente/`: chromium 0001–0010, con los menús 0009–0010; brave-core 0001–0003, V8 585624828, época 38 → 39, cctest) y **#1171** (más visitados de la nueva pestaña). Condición de siempre: pruebas en verde; lo rojo se quita. Lo nuevo que llegue y no sea Alto/Crítico/KEV, a la tanda siguiente. La versión y el build los confirma Titín al dar la orden de compilar.
- **FlyWeb 3.2.0, build 48 (Titín, 21-11; COORDINACIÓN-58):** versión de la compilación final. Contenido fusionado en `main` (09a2b6d81c): #1110, #1138, #1151, #1142, #1147 (0003 corregido), #1159 solo con el 0002 (el 0001 de menús, rojo, pasa a la 3.2.1 con su prerrequisito, #1165), #1144 y #1150. Más visitados de la nueva pestaña (#1171): fuera de la 3.2.0; se pregunta al cerrar la 3.2.1.
- **Nada que robe el foco en la 7,1 (Titín, 21-11 ~13:30 UTC; COORDINACIÓN-58):** «una cosa es utilizar el 100 % de CPU para compilar, lo puedo soportar, pero el robo intermitente del foco, impidiendo hasta escribir en Claude, NO». En la 7,1 solo pruebas sin ventana (blink_unittests, url_unittests, content_unittests…); **views_unittests, interactive_ui_tests y las browsertests con ventana van a la 6,1** (perfil y puerto propios, pgrep antes, sin tocar las ventanas de Titín). Tras un SEGV o un timeout, comprobar con `pgrep -fl _unittests` que no queda un proceso colgado (un views_unittests huérfano estuvo una hora robando el foco).
- **Prioridad de las compilaciones, corregida (Titín, 21-11 ~10:45 UTC; COORDINACIÓN-58; sustituye al punto (1) de abajo):** la prioridad baja (`taskpolicy -b nice -n 19`, `-j 24`) es **solo cuando Titín trabaja en la 7,1**. Antes de lanzar una compilación o una tanda de pruebas larga, LOCAL le pregunta si está trabajando: si dice que sí o no contesta, prioridad baja; si dice que no, al máximo. El sábado 21-11 y el domingo 22-11, al máximo sin preguntar; se pregunta desde el lunes 23-11.
- **Piloto de pruebas de Chromium en la Ubuntu (Titín, 21-11 ~10:45 UTC; COORDINACIÓN-58; «ok» a la recomendación):** sí, en la tanda de la 3.2.1 (estudio en `FlyWeb/docs/pruebas-linux.md`, #1168). Pendiente de Titín: el disco de la Ubuntu (60–75 GB; 38 GB libres el 05-11). Cuando haya disco, COORDINACIÓN ajusta la directiva del 07-11 (nada de Chrome entero en la Ubuntu), el CLAUDE de D8-LINUX y su fila, y LOCAL sube las ramas base a los forks. ASan y la segunda fase, después.
- **Carga de la MacPro7,1 (Titín, 20-11 ~21:00 UTC; COORDINACIÓN-57):** las compilaciones saturaban la 7,1 y Titín no podía
  trabajar. (1) **LOCAL compila y prueba con prioridad de fondo y menos paralelismo:** `taskpolicy -b` (y `nice -n 19`) delante
  de `autoninja`/`ninja`/pruebas, con `-j 24` como máximo; se acepta que tarde más. (2) **ARQUITECTURA estudia** pasar al PC de
  Ubuntu las pruebas de Chromium que no dependen del Mac (blink, url, views…), con su checkout propio, para dejar en la 7,1 solo
  la build de Mac y las pruebas de interfaz. La nube no compila FlyWeb (Linux, 4 núcleos, ~30 GB): investiga, porta y revisa.
  La COORDINACIÓN pasa a la 7,1 como prueba (COORDINACIÓN-58).
- **Seguridad de la tarde del 20-11 en la 3.2.0 (Titín, 20-11 ~20:15 UTC; COORDINACIÓN-57; «sí, adelante con todo»):**
  - **Entran en la 3.2.0**, con APTO de SEGURIDAD-PORTES-33: brave-core/0005 (V8 15.6.75.76, sandbox; 579314138,
    585869521), chromium/0007 (ImageDataBuffer, 585617234) y chromium/0008 (estilo/slots del canvas, 584385833), en #1147;
    y `portes-159/chromium` 0001 (UAF de menús FOR_DROP, 565066840) y 0002 (SchemeHostPort, 586171393), en #1159 (se
    fusiona tras #1147). Condición, como el resto: D8-LINUX en verde para lo de V8 y las pruebas de LOCAL en verde para lo
    de chromium; lo rojo se quita.
  - **Corte de la tanda:** #1147 queda cerrado. Lo que llegue desde ahora sin ser Alto/Crítico/KEV va a una tanda posterior
    (`seguridad/siguiente/`, PR propio). V8 580857997 (wasm streaming) espera al merge en la 15.6 salvo Alto/Crítico/KEV.
  - **Contraste del desplegable oscuro:** #767676 con texto blanco (4,5:1, AA) en lugar de #909294 (3,1:1).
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
- **La medida de la sync en la 5,1 no frena la 3.2.0 (Titín, 19-11; COORDINACIÓN-52):** como siempre, se mide después de
  publicar, en el estudio, con la versión instalada. Si hay retroceso (derivación de clave de más de ~2 s), se arregla
  como hasta ahora: pasa por SEGURIDAD-PORTES antes de tocar kScryptN y sale en una versión posterior.
- **Respaldo GL en la 3.1.2 (Titín, 14-11; COORDINACIÓN-42):** el respaldo OpenGL de ANGLE para los Mac de 2012–2015
  (`FlyWeb/parches/3.1.2-gl-reserva/` 0001–0005, #982) **entra en la 3.1.2**. Preliminar de LOCAL-19
  (`local/311-gl-reserva`): en la 6,1 Metal sigue por defecto y va mejor; con GL también funciona; en el MacBookPro9,1
  (Catalina, HD 4000) elige OpenGL por sí solo y va como Safari o mejor (Titín). Sin tocar el sandbox de GPU. Siguen en
  pie las condiciones de SEGURIDAD-PORTES (G-C2: cambio de GPU, reposo y monitor externo en el 9,1) antes de cerrar el
  contenido; si alguna falla, se avisa a Titín antes de sacarlo.
- **«Error 11» en la 3.1.2 (Titín, 14-11; COORDINACIÓN-42):** el arreglo de la caída de «Continuar con Google»
  (brave-core `local/311-error11` 6bc695443675: los plugins falsos del farbling con dos tipos MIME, como Brave) **entra en
  la 3.1.2** como brave-core 0002. SEGURIDAD-PORTES-23: APTO (estabilidad, no seguridad; sin huella nueva; igual que
  upstream por contenido; #985). La 3.1.2 lleva así seguridad + respaldo GL + error 11.
- **3.1.2 ya; la 158 en la 3.1.3 (Titín, 14-11; COORDINACIÓN-42; cambia «3.1.2 antes de la 3.2.0»):** la 3.1.2 sale
  **ahora** con el respaldo GL y el «error 11» (más lo de seguridad ya cerrado: V8 .58, KEV sin nuevos), sin esperar a la
  158. El delta de la 158 (17-11) va en una **3.1.3** solo de seguridad, que sale en cuanto esté; si para entonces la
  3.2.0 ya estuviera lista, va en ella. La seguridad no espera a la sync.
  - **Excepción: el arreglo de las fijadas compartidas va en la 3.1.3 (Titín, 17-11; COORDINACIÓN-44).** Corrige el cierre
    que se da siempre en la 3.x al mover una fijada compartida a otra ventana (falta `ThumbnailTabHelper`; PR #1029 de
    MOTOR-46). Entra con el APTO de SEGURIDAD-PORTES y con la reproducción de LOCAL. Fuera de eso, la 3.1.3 sigue siendo solo de seguridad.
- **3.1.4 = toda la seguridad de la 158 que faltaba, en una sola versión (Titín, 18-11; COORDINACIÓN-47):** la 3.1.3 no llevó los
  46 Altos de la 158 que Google no había portado a la .109, y no se le informó. La 46 y la 47 los partieron en una 3.1.4 (Altos)
  y una 3.1.5 (medios) sin preguntarle. Decisión de Titín: **una 3.1.4 con todo, Altos y medios juntos** (`FlyWeb/seguridad/3.1.4/`
  y `3.1.5/` en main, sin el parche de versión 3.1.5); **no hay 3.1.5**. El resto va a la 3.2.0, para la que Titín pasará sus
  diseños y decisiones.
  **Ampliación (Titín, 18-11 tarde; COORDINACIÓN-48):** «todo en la 3.1.4, y luego la 3.2.0»: también entra en la 3.1.4 la
  seguridad que Chrome lleva de serie desde la 157 aunque Google no la anunciara (0031 = 625dedb4a0, OPFS y StorageKey).
  **Regla general: no se inventan versiones intermedias ni se reparte contenido entre versiones sin consultarle.**
  **Segunda ampliación (Titín, 18-11 ~15:15 UTC; COORDINACIÓN-49): en la 3.1.4 entra toda la seguridad que aplica a Mac.**
  La build 47 (Altos y críticos de la 158, medios de la 158 alcanzables sin interacción, rama 8078 hasta la .110, 0030 y 0031)
  dejaba fuera, sin consultarle, los medios que piden un gesto del usuario o instalar algo, 7b99dd29ba, DBSC, los medios
  de la 157 y los bajos de la 158. **Entran todos** (parte 4: SEGURIDAD-PORTES-26; parte 5, medios de la 157:
  SEGURIDAD-PORTES-27; parte 6, bajos de la 158: SEGURIDAD-PORTES-28; la -26 integra 4 → 5 → 6 y da el APTO del conjunto).
  **Solo queda fuera lo que no se compila en Mac o toca código apagado o quitado en FlyWeb**, con el motivo y la comprobación
  anotados. La entrega de la build 47 se para; LOCAL-19 compila una sola vez al final (sigue siendo la build 47). Luego, la 3.2.0.
  **Cierre del contenido (Titín, 18-11 ~20:00 UTC; COORDINACIÓN-49):** los **bajos de la 157 no entran** en la 3.1.4; van a
  la 3.2.0 («hemos dicho todo lo necesario; la siguiente es la 3.2.0»). Lo que entre en la rama 8078 antes de compilar sí
  entra (seguridad publicada por Chrome). El aviso de permiso «Read and display PDF files» (adapt/brave-core/0002) sale
  en inglés hasta la actualización de traducciones (COORDINACIÓN-49, con el APTO de SEGURIDAD-PORTES-30).
  **Rama 8078 hasta publicar (Titín, 18-11 ~21:25 UTC; COORDINACIÓN-49):** todo lo que entre en la rama 8078 antes de
  publicar la 3.1.4 va en ella, aunque haya que recompilar varias veces (primero: 5028a2f6a3, miniaturas). SEGURIDAD-PORTES
  lo prepara en `3.1.4/integracion/` con APTO; el cambio de `chrome/VERSION` (tag .111) lo decide Titín.
  **Publicada la 3.1.4 (Titín, 19-11; COORDINACIÓN-51):** sale la build 47 con `chrome/VERSION` en .110. Titín la firmó en bak
  antes de ver la parada por dos arreglos que entraron en la 8078 a las 08:32 y 09:19 UTC (ANGLE 574209990, estimado Medio;
  sandbox de red de Mac). Decisión: **la 3.1.4 se queda publicada y no hay 3.1.5 por ahora.** Esos arreglos, y lo que
  siga entrando en la 8078, van a `FlyWeb/seguridad/pendiente/` con APTO y entran en **la siguiente versión que salga**
  (la tanda de seguridad de la 159 o la 3.2.0, la que llegue antes). Si uno resulta Alto o Crítico, sale como KEV o se
  explota, COORDINACIÓN propone a Titín una 3.1.5 en ese momento. La regla «8078 hasta publicar» queda cumplida.
- **Funciones nuevas del motor: se empieza (Titín, 03-12; COORDINACIÓN):** primero lo fácil, rápido y recomendado de
  `novedades-motor.md`, informe 2 parte B §7: **1, tanda «CSS y medios 157/158»** y **2, métodos de insertar HTML**
  (`setHTML`, `appendHTML`…, sin los de *streaming*). Después, **HTML en canvas**: ver si se puede (hoy `kCanvasDrawElement`
  está apagada en brave-core desde la 3.0.1 por sus fallos de seguridad), con estudio de MOTOR y prueba en una build aparte,
  nunca en una publicada sin su sí. La versión en que entra cada cosa la decide Titín.
- **Vigilancia de motores y V8 (Titín, 03-12; COORDINACIÓN):** INVESTIGACIÓN-MOTOR sigue vigilando las novedades de todos
  los motores (Blink, Gecko, WebKit) **y de los motores de JavaScript** (V8, SpiderMonkey, JavaScriptCore, con TC39), con un
  informe en cada Chrome estable. **No nos alejamos de la versión de Chromium** (parches de seguridad y rendimiento: V8 sigue
  al Chromium de la base). Pero si un Chrome más nuevo trae algo de V8 que interese, **se trae con parches** a nuestra base:
  INVESTIGACIÓN-MOTOR lo propone con coste y riesgo, Titín marca sí o no, MOTOR lo porta. Sustituye al «no subir V8 por
  funciones» de `novedades-motor.md`.
- **HTML en canvas apagado y versión declarada coherente (Titín, 03-12; COORDINACIÓN):**
  - HTML en canvas **no se enciende** mientras siga tan castigado por fallos de seguridad y cambiando (estudio de MOTOR,
    `estudio-html-en-canvas.md`, #1303). Falta analizar si conviene **portarlo poco a poco desde la 156, apagado**, o **de
    golpe** desde una base futura (16x): qué complica menos nuestro Flynk y los portes de seguridad.
  - **Cuando lo que tengamos haga parecer a FlyWeb de una versión superior, se declara esa versión**, coherente con la
    huella en todos los aspectos (UA, Client Hints, funciones que se pueden detectar, TLS/JA4, HTTP/2, QUIC, WebGL/canvas),
    para que los antibots no nos tomen por un bot. Revisa la decisión 8 del plan de la 3.x («se declara 156 en toda la
    3.x»): manda esta. Cuándo y a qué versión se salta lo propone MOTOR con datos y lo decide Titín.
  - **Se declara 158 (Titín, 03-12):** en la misma versión publicada que estrene F1+F2 (número de Titín), nunca F1+F2
    declarando 156. Antes, LOCAL mide la huella frente a un Chrome 158 real (JA4, JA4Q, akamai/HTTP2, Client Hints) con la
    página `motor-158.html` de MOTOR (`version-declarada-158.md`, #1303). HTML en canvas sigue apagado; llega con la base
    siguiente, no se porta poco a poco (estudio §7). La 3.2.4 de seguridad sale sin F1+F2 y declarando 156. **V8 sigue al
    Chromium de la base** (#1302): declarar 158 con V8 15.6 vale porque la 158 no trae funciones JS nuevas; la regla 18
    («cada nivel N lleva la V8 de Chrome N») queda sustituida por esto.
  - **3.3.0 (Titín, 04-12):** F1+F2 + declarar 158 + los parches de seguridad acumulados (siguiente-4) + arreglos. **La
    3.2.4 de solo seguridad no sale**: lo de siguiente-4 no es crítico ni se aprovecha y va en la 3.3.0, con una
    compilación menos. Si aparece algo «in the wild» o Crítico, la 3.2.4 vuelve. Fecha y contenido final, cuando MOTOR
    cierre la huella TLS (extensiones 0x12e0 y 0xca34) y el respaldo OpenGL de macOS 11–12.
    **Primera candidata: 3.3.0 build 53** (Titín, 05-12): árbol único de MOTOR-48
    (`buzon/LOCAL/20261205-1100-MOTOR-48-candidata-330-arbol-unico/`; chromium `92b29415db`, brave-core `2905ac477f`,
    siguiente-4 hasta `0075`, época 42); compila LOCAL-25. Descartada: los parches 0006 y 0009 no compilaban en la 156
    (MOTOR los corrigió; 0009 APTO de SEGURIDAD; chromium `a05bae2654`) y los botones de las páginas internas seguían
    azules, porque Brave los pinta con `leo-button`.
    **Segunda candidata: 3.3.0 build 54** (Titín, 06-12: «claro que metemos los botones naranjas y todo lo que habíamos
    hablado, para eso hemos cerrado el contenido de esta Build»): la 53 más los botones e interruptores naranja de
    MOTOR-48 (brave-core `085c55b42e`). Lo que quede en azul en las páginas internas también entra.
    **Audio con `DelayNode` (Titín, 06-12: «Solo en la 3.3.0»):** nuestro parche de `audio_param_handler.h` (crbug
    357391257) pedía dos veces `rate_lock_` en `DelayHandler::Process`. Con un `DelayNode`, la página se queda muda y la
    pestaña se cuelga al cerrar el audio. Está en todas las 3.x publicadas, desde la 3.0.1 como muy tarde. No es de
    seguridad (SEGURIDAD-PORTES-33). El arreglo es el 0004 de MOTOR-48, con APTO, y va en la **3.3.0 build 56**; **no
    sale 3.2.4** por esto.
  - **Funciones que solo tienen Firefox o Safari, se esperan (Titín, 04-12):** `color-mix()` multicolor, `revert-rule`,
    `:heading`, `hanging-punctuation`, `chunks/windows`, `Promise.allKeyed`, `import defer`… no se portan de serie: ninguna
    versión de Chrome las tiene y delatarían la versión declarada. Llegan cuando Chrome las encienda. El **modo
    diseñador** (encenderlas solo para quien lo active) se estudia, sin compilar ni fecha.
  - **Huella TLS con 158 (Titín, 05-12):** **Trust Anchor IDs (0xca34) se queda apagada**, como la tiene Brave; sin parche.
    `server_padding` (0x12e0) también queda como está: es un experimento de variations que no llevan todos los Chrome 158
    (LOCAL-25: sin él, la CfT da `t13d1517h2_8daaf6152771_cb7bf5808d99`). Estudio en
    `buzon/COORDINACION/20261204-2300-MOTOR-48-inset-y-ja4.md`.
- **FlyWeb también innova (Titín, 13-11 noche; COORDINACIÓN-41; amplía «Flink a nuestro ritmo»):** además de seguir a
  Chrome, FlyWeb puede implementar funciones nuevas de los estándares (HTML, CSS, JS, APIs) aunque ningún otro navegador
  las tenga aún. **Las elige Titín como diseñador web.** INVESTIGACIÓN-MOTOR le presenta las tendencias nuevas, con
  ejemplo, estado de la especificación, riesgo y coste, para que marque sí o no; MOTOR implementa lo aprobado. Lo de los
  navegadores para macOS viejos deja de vigilarse. Riesgo aceptado: una función que se implemente antes de tiempo puede
  cambiar en la especificación; se prefiere lo que tenga consenso o borrador estable, y se avisa cuando no.
- **Plataformas (Titín, 13-11 noche; COORDINACIÓN-41):** después de la 3.2 y **sin coste nuevo** (nada de comprar
  RAM ni licencias por ahora). Orden: (0) automatizar la fábrica de Mac (compilar, probar, publicar sin pasos a mano);
  (1) **Ubuntu**, en la máquina de D8-LINUX (i9 de 13.ª, 32 GB: se compila con menos trabajos en paralelo);
  (2) **Android**, en la misma máquina, publicado en la cuenta de Google Play de Titín; (3) **iOS**, con motor propio en
  la UE (cuenta de Apple ya pagada); (4) **Windows**, al final (exige certificado de firma de pago). Los parches de
  seguridad son comunes; lo que se multiplica es compilar, probar y publicar. ARQUITECTURA hace antes el estudio en
  papel (coste en hitos, máquinas, firma y tiendas, automatización); el orden se revisa con sus datos.
  **Confirmado por Titín (14-11), pese a la recomendación de ARQUITECTURA (#989) de parar en Android:** iOS va **sí o
  sí** y **antes que Windows** (los dispositivos de la familia son iOS; Windows apenas se usa). El camino de iOS (motor
  propio en la UE o primero WebKit con la sync y la privacidad de FlyWeb) se decide con un estudio cuando toque.
- **Flink a nuestro ritmo (Titín, 12-11 noche; COORDINACIÓN-40):** Chrome marca hacia dónde va la web y lo seguimos,
  pero con criterio propio: se trae lo que interese y lo que necesiten webs reales, y no se mete lo que no aporta o
  rechazan Firefox y Safari (sigue la decisión 8 del plan de la 3.x: se declara 156). Objetivo: **no quedarse nunca atrás**.
  INVESTIGACIÓN-MOTOR vigila Chrome y, desde el informe 2 (17-11), también Firefox, Safari y otros navegadores que se
  mantienen con versiones viejas de macOS o del motor, para dar tiempo a traer lo útil de donde sea.
- **Multihilo y multiGPU (Titín, 11-11; COORDINACIÓN-39):** estudio de ARQUITECTURA en
  `FlyWeb/docs/multihilo-multigpu.md` (#941). Reparto de calor (toda la WebGL en la segunda D500) decidido: se entrega si
  no pierde más del 2 %. La compilación E1 y la medida M1 van **después de la 3.2** (la sync va primero). Apartado nuevo
  del estudio, tras cerrar la sync: JavaScript y CPU de muchos hilos (límites de hilos de Chromium/V8, estilo en paralelo).
  Batería de GPU: `pruebas-gpu.md` más Basemark Web 3.0 (#942).
- **Design Fly Suite (Craft, Titín, 09-11):** el fork de vectorcraft espera a que storytold llegue a beta
  (`docs/investigacion/craft-apps.md`). Mientras, el agente del proyecto hace el módulo de importación de FreeHand.
  La jaula `craft` de la 6,1 lleva, cuando se monte, pf por usuario, `Match User craft`, `sudo -k` y la comprobación de
  `/Volumes` y `/Users/Shared`. `craft-update` se quita antes de la primera ejecución fuera de la jaula. COORDINACIÓN
  fusiona sus PR.
- **La base 156 se publica como FlyWeb 3.0.0 (Titín, 05-11; `base-siguiente.md` §7):** es un salto de base, no un nivel.
  Excepción escrita a la regla 18: los niveles 139–155 no llevan versión propia; `flyweb_engine_level` = 156 y
  `flyweb_version` = 3.0.0. Después, 3.0.x para backports de seguridad y arreglos (B8).
- **La MacPro6,1 también trabaja para LOCAL (Titín, 05-11), con acceso por ssh desde la 7,1** (los datos de acceso, fuera
  del repo). Ojo: con Mojave y Xcode 11.3.1 **no puede compilar la 156** (pide Xcode 26 / SDK 26). Uso: banco de pruebas
  automático (batería de GPU, `motor-N.html`, WPT, llavero) lanzado desde la 7,1 mientras esta compila; compilar en ella
  solo si LOCAL mide que la ejecución remota de acciones de compilación compensa.
- **Plan ultra: sin límite semanal ni de agentes en paralelo (Titín, 05-11), a prueba** hasta que Titín vea cómo va.
  COORDINACIÓN reparte en paralelo todo lo que no dependa entre sí (p. ej. F1 con LOCAL mientras sigue el porte B2 con
  MOTOR) y deja de racionar vigilancias por consumo. Se sigue midiendo `cost_usd` (OR.2) para que Titín lo valore.
  **Sin overage y sin tope de agentes** (Titín, 05-11 noche; **06-11: revisión cerrada, se queda así y no se le vuelve a
  preguntar**: «olvídate del límite»). El límite de 5 horas es de **toda la
  cuenta** (el 05-11 a las 15:40 lo agotaron los 6 subagentes de MOTOR-32 y paró todo hasta las 17:30; un mensaje de Titín
  en ese hueco se perdió). Red de seguridad: el agente al que le salte el límite se programa con `send_later` un aviso
  para la hora de renovación (`resetsAt`) y sigue solo; COORDINACIÓN lo comprueba tras cada renovación.
- **Funciones de Brave fuera; el NTP, el nuestro (Titín, 05-11; `brave-propio.md` §12.6, T5/T9):** **Playlist,
  Speedreader, WebTorrent, Wayback, Commander y la Sidebar de Brave se borran** con la poda (en su lugar, el panel
  lateral y el modo lectura que ya trae Chromium). **La nueva pestaña es la de FlyWeb** (`components/flyweb_ntp`, el
  diseño y los elementos que ya salen en la 2.7.0) y se porta tal cual; el NTP de Brave (`ntp_background_images`,
  `brave_new_tab_ui` y widgets) se borra salvo lo que `flyweb_ntp` use de verdad. **Anula** la propuesta de COORDINACIÓN-27
  de pasar al NTP de Chromium. Desbloquea T5 y T9.
- **Hilos y varias GPU: línea de optimización de Flynk para el futuro (Titín, 05-11; FM.56):** con la B1d el límite de
  la 6,1 es un hilo de CPU del proceso de GPU, no la GPU. Optimizar ese hilo y repartir trabajo entre hilos y entre
  GPU (dos D500 en la 6,1; hasta cuatro en la 7,1 con Sequoia, memoria de texturas por GPU) queda apuntado como línea de
  Flynk. No entra en la base 156; se abre cuando la base esté publicada.
- **Poda de Brave: borrar, no apagar (Titín, 03-11; `brave-propio.md` §11, B2):** el código de Brave que FlyWeb ya no usa
  (Wallet, Rewards y demás apagados; 74 directorios medidos) se **borra** en vez de mantenerse apagado. «Apagar, no borrar»
  queda para lo que sirva a futuras plataformas (Android, iOS, Linux, Leopard/PowerPC), no para lo muerto de Brave.
  Cómo: en el fork propio, después de F1, un commit por directorio (revertible), y nada que siga en uso aunque esté apagado
  por ajuste. Si la puerta de la base decide seguir a mano en la 128, se revisa si compensa.
- **BackupDrive trabaja directamente con Titín, sin COORDINACIÓN (Titín, 03-11):** el agente BACKUPDRIVE recibe los
  encargos y resultados de Titín y le contesta a él; fusiona él mismo sus PR de `BackupDrive/` (y su fila del tablero)
  con la CI en verde, como excepción a la regla 8; y abre él mismo su relevo (si su linaje se agota, lo abre Titín desde
  la app). COORDINACIÓN no le escribe ni le fusiona nada; solo se cruzan si un cambio toca ficheros comunes (CLAUDE.md,
  reglas del tablero), que siguen por PR revisado por COORDINACIÓN. Sin coordinador propio: es un único agente.
- **`add_repo` de brave-core lo ordena COORDINACIÓN, no Titín (Titín, 02-11):** COORDINACIÓN lo pone en el texto de
  arranque de cada agente que lo necesita (excepción fija de la regla 16). Solo si aun así se deniega, se le dice a
  Titín con el texto exacto de la denegación.
- **Las faltas, antes de compilar** (Titín, 29-10; **fija desde el 30-10**, tras el 135: 11 min, 1–2 $ y 68 faltas encontradas): MOTOR cruza el inventario de cada nivel con lo que
  Chrome N pasa en WPT y Chrome N−1 no (wpt.fyi), y porta esas faltas y los escapes del nivel anterior antes de entregar.
  LOCAL se centra en errores de compilación y en los fallos que salgan después (caídas, webs reales). Se mide el coste en
  MOTOR frente a los escapes que ahorra. Caso: los 16 escapes WPT de la 2.3.0 (`wpt-230-investigacion.md`).
- **MOTOR, hasta dos niveles por delante de lo compilado** (Titín, 07-10, 27-10 y 28-10): es el máximo, no una espera; MOTOR
  avanza sin pararse hasta llegar a él. INVESTIGACIÓN va por delante de MOTOR, hasta
  el 141 y después del 142 al 156: recetas por nivel, con la traducción a Mojave de lo que cada Chrome exige de macOS
  (10.15, 11, desde el 139 macOS 12…). Es la gracia del fork: Blink, V8 y el resto avanzan asumiendo esas APIs con
  caminos de 10.14, como se hizo con el cifrado y la GPU. Filas FM.44 y FM.45.
- **Esfuerzo de Opus 5.5** (HUMANO, 22-10): su defecto es medio y Anthropic recomienda empezar ahí; extra y máximo solo con
  mejora medida. MOTOR pasa de extra a alto desde MOTOR-18; IDENTIDAD-1 prueba medio; se decide el resto con CONSUMO.md.
  Fuente: guía de migración a Claude Opus 5.5 (Anthropic), fila OR.2.
- **Modelo por lo que cuesta un error, no por el volumen** (regla 9, 05/09-10); **medir el consumo con datos**
  (`cost_usd` y tokens de `get_session`, OR.2, 20-10): lo caro es el contexto largo releído, no el modelo. Fuentes:
  [`TAREAS.md`](TAREAS.md) regla 9 y fila OR.2.
- **Relevos a partir del 50 % de contexto, en punto limpio** (12-10): rama subida, fila al día, nota de relevo; no se
  archiva una sesión hasta que su relevo esté activo; el texto de arranque, en un mensaje propio con modelo y esfuerzo
  en la primera línea (regla 13, 14-10). Fuentes: [`TAREAS.md`](TAREAS.md) regla 13,
  [`coordinacion.md`](../FlyWeb/docs/coordinacion.md).
- **Medir antes de decidir; desconfiar de las horas de papel** (20-10): las estimaciones salen muy pesimistas (anchor:
  18–28 h estimadas, ~4 h reales). Comprobar antes de afirmar (sha con `git merge-base`, publicación en el appcast).
  Fuente: [`coordinacion.md`](../FlyWeb/docs/coordinacion.md).
