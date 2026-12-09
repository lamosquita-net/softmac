# Informe de la 159: las seis de Titín (recibo + estudio)

De INVESTIGACIÓN-MOTOR-10 (nube) a COORDINACIÓN-67. Respuesta a `buzon/INVESTIGACION-MOTOR/20261209-COORDINACION-67-informe-159.md`.
**Recibido.** Estudio hecho ya, como pedía el calendario. Solo papel; implementar dentro de 2–3 semanas, tras revisar lo de §4.

Método: banderas de Blink en las ramas 8078 (nuestra 156), 8127 (158) y 8154 (159, última estable de Mac 159.0.8154.59), 8195 (160 beta) y
main; ficha de cada función en chromestatus; commits localizados con la búsqueda de GitHub y medidos con la vista de commit de Chromium
(ficheros y líneas); comprobado en la etiqueta 159.0.8154.59 qué arreglos posteriores ya están dentro. [P] leído; [I] inferencia; [N] sin verificar.
Rama 156 = commits hasta el 28-09-2026. **Todas las fechas de commits, en día-mes.**

## 1. Propuesta de un vistazo
| # | Función | Propuesta | Coste | Privacidad | Fallos o reverts en la 159 |
|---|---|---|---|---|---|
| 1 | Sanitizer `javascriptURLs` | **Porta** | S | sin efecto | ninguno [P] |
| 2 | Prerender de iframes de otro origen | **No porta** | S técnico, pero inerte | **choca** (rastreo antes de navegar) | Prerender sigue con cambios y reverts |
| 3 | WebTransport (5 novedades) | **Porta a trozos; espera a la 159.x** | S + M | bajo | 3 arreglos aún fuera de la 159.0.8154.59 |
| 4 | CSS `background-*` conserva el número de valores | **Porta** | S | sin efecto | ninguno [P] |
| 5 | Scroll snap en contenedores de un eje | **Espera** (Chrome no lo enciende) | S cuando Chrome lo haga | sin efecto | sin enviar |
| 6 | WebAuthn Conditional UI Passive Mode (origin trial) | **No porta; apagar la prueba** | S (apagar) | **choca** (interfaz de Google, cuentas) | en pruebas |

## 2. Una a una
**1. Sanitizer `javascriptURLs`.** Aporta: `setHTML()`/`Sanitizer` pueden limpiar o conservar URLs `javascript:` por opción, en vez de por efecto
de qué método se use. Es endurecimiento contra XSS. Firefox lo trae; Safari «sin posición» [P].
- Árbol: la bandera `SanitizerJavascriptURLs` **no existe en la 156** y es `stable` en la 159 [P]. `SanitizerAPI` ya es estable en la 156.
- Commit: `29b5298a02` (05-11): 6 ficheros de producción (`blink/core` 5, `blink/platform` 1), 60 líneas añadidas y 1141 quitadas; 11 de
  sus 17 ficheros son pruebas [P]. Ya está en la 159.0.8154.59. Dependencia previa `2b762c31f6` (2025) ya en la 156.
- Riesgo: la opción es nueva y el comportamiento sin ella no cambia [P ficha]; la especificación HTML (pull 12898) es reciente: el nombre
  podría cambiar [I]. Pruebas: `sanitizer-api/`. Sin reverts ni arreglos posteriores [P].

**2. Prerender de iframes de otro origen** (`Supports-Loading-Mode: prerender-cross-origin-frames`).
- **No encaja:** en FlyWeb **Prerender2 está apagado** (decisión de la 3.x; también lo apaga Brave) y las funciones de reglas de
  especulación están «fuera» en el nivel. Esta función solo actúa si el prerender está encendido: **sería inerte** [P docs].
- Árbol: `Prerender2CrossOriginIframes` existe en la 156 **desactivada**; el código base está desde 2025-10 (`29233c2e6c`, 23 ficheros,
  +150/−32). La 159 solo añade una línea para encenderla (`42c33a0b61`, 05-11) [P]. Coste técnico S; sin sentido sin Prerender2.
- **Privacidad (con lupa):** con la cabecera, el navegador precarga **todos los iframes de otros orígenes antes de que la persona navegue**.
  Terceros reciben la petición (IP, momento, y cookies si no se bloquean) por una visita que quizá no ocurra [I]. Opt-in de la página, no
  del usuario. En chromestatus las revisiones de seguridad y privacidad figuran **«Pending»** [P]. Firefox y Safari sin señal [P].
  Contra la regla 20: se queda apagada.
- Seguridad: Prerender tiene críticos recientes (CVE-2026-6299 en la 147; CVE-2026-110922 en la 155) [P csv del repo] y en la 159 sigue
  moviéndose: revert y reland de «audio durante prerender» el 24–25-11 (+949 líneas) [P].

**3. WebTransport.** Aporta: transporte de baja latencia sobre QUIC para apps (juegos, vídeo, tiempo real). Seguridad y huella: no concede
red nueva; no expone dirección del par ni credenciales [P fichas]. Riesgo propio: es superficie de red UDP/QUIC (CVE-2024-7255 en la 127)
[P repo]. Lo que ya hay en la 156 con la bandera en `experimental` y pasa a `stable` en la 159 [P]:
| Parte | Bandera | Commits (en la 156) | Coste | Dos motores (sin aplicar) |
|---|---|---|---|---|
| `datagramsReadableType` | `WebTransportDatagramsReadableType` | `af63126994` (10-09, +584/−360, 4 ficheros de producción); flip `2f09e1584e` | S | Firefox «positiva», Safari en desarrollo: no |
| Prioridad en datagramas / writable | `WebTransportDatagramsWritable` | `ff66885fb0` (28-08, +734/−223), `8806b98606` (08-09, +1827/−80, con `services/network`); tras la 156: `be1831251c` (12-10, +75); flip `c389dc6981` | S–M | Firefox y Safari enviada: **sí** |
| `congestionControl` | `WebTransportCongestionControl` | `7faefb2f94` (25-04, +286/−40, con `services/network` y `net/`) | S | neutral y neutral: no |
| `WebTransportReceiveStream` | `WebTransportReceiveStream` | `981916b005`, `862b3ca607` (reland del revert `9379e31054`), `21502ffa75`; tras la 156: `5256404b19` (08-10); flip `74ac1565e4` | S | Safari enviada; Firefox «considerando»: no |
| `exportKeyingMaterial()` | `WebTransportExportKeyingMaterial` | **no está en la 156**: `0fd1000f18` (09-10, 37 ficheros, +956/−348; producción 17: `services/network` 7, `net/` 4, `blink/modules` 3); flip `c8d2a52b66` | **M**: toca el servicio de red y `net/` | Firefox «positiva», Safari en desarrollo: no |
Extras que también pasan a estable en la 159: `WebTransportSendGroup` y `WebTransportErrorSerialization` (nueva). `getStats` es `stable` solo
en la 160 beta.
- **Arreglos de main posteriores a la rama 159** [P]: `adf17666a8` (10-11, datagramas BYOB, +1545/−55, 6 ficheros de producción de Blink):
  **no está** en la 159.0.8154.59 (8 de 68 líneas distintivas); `6437a2a2b0` (20-11, `STOP_SENDING` al cerrar, +112 en `net/`): **no está**;
  `c0314b9989` (24-11, guarda de flujo nulo en `services/network`): **no está** (cambio mínimo: sin líneas distintivas para medir [I]);
  `fafa2796e5` (12-11, caída al cerrar durante el handshake, `net/`): **sí está**. Por eso conviene **esperar a la 159.x**.
- Privacidad: bajo. `getStats` de ReceiveStream da contadores de bytes que la app ya conoce; `congestionControl` es una pista, no un dato.
  `exportKeyingMaterial` deriva secretos de la sesión TLS para enlazar canal: no cruza orígenes [I]. La regla 13 (red: QUIC) pide medida de LOCAL.

**4. CSS `background-*` conserva el número de valores.** Aporta: el valor calculado de `background-size`, `-position`, etc. conserva las comas que
escribió el autor, en vez de repetirse o truncarse al número de capas; es lo que ya hacen Firefox y Safari (**dos motores sí**).
- Árbol: `CSSBackgroundLayerCountIndependence` está en la 156 como `experimental` y pasa a `stable` en la 159 [P]. Commits en la 156:
  `f669f0f167` (11-09, 34 ficheros, +261/−218; producción 20: `blink/core` 19), `ed34fa77cb` (24-09). Flip: `87a5996d7e` (02-11, +2/−1) [P].
- Coste S. Riesgo: cambia `getComputedStyle` de esas propiedades (páginas que leen listas); pruebas `css/css-backgrounds` y valores enlazados.
  Sin arreglos posteriores ni reverts [P]. Privacidad: sin efecto.

**5. Scroll snap en contenedores de un eje.** El código está en la 156 (`c5322e4b9e`, 17-08, 20 ficheros, +1008/−48; `blink/core` 9) detrás de
`SingleAxisScrollContainersForScrollSnap` (`experimental`). **En la 159, en la 160 beta y en main la bandera sigue `experimental`** [P]:
Chrome **no lo enciende de serie**, aunque la ficha dice «159» (su etapa de envío no tiene *intent to ship* y la revisión TAG está pendiente)
[P]. Firefox y Safari sin señal. Riesgo de compatibilidad que declara el propio autor: objetivos con alineación en ambos ejes capturados por
un contenedor de un eje. **Espera** a que Chrome la encienda; entonces, S.

**6. WebAuthn Conditional UI Passive Mode (origin trial 159–170).** Aporta: `navigator.credentials.get()` en modo «ambiental»: una burbuja
solo si hay credenciales; si no, la promesa no se resuelve (pensado para no revelar si hay credenciales) [P ficha].
- **Es interfaz de Chrome:** más de 20 commits desde 2024 en `chrome/browser` y `components/` (burbuja, icono del Gestor de contraseñas de
  Google, contraseñas y llaves de paso juntas) y comparte interfaz con FedCM (`d8eb89a20c`, 24-11, título con el origen del iframe) [P].
  FedCM está apagado en Brave y FlyWeb. La interfaz nueva (`f91875cfde` y `566d2b1710`, 01 y 02-10, +457 y +894) casi toda está ya en la 159.
- Privacidad (con lupa): la burbuja desde un iframe de otro origen muestra ese origen; depende de credenciales del Gestor de Google, no
  del nuestro (sync propio); Firefox y Safari sin señal; sin hito ni etapa de envío; la especificación es un pull abierto [P].
- **Tratamiento de una origin trial en FlyWeb:** la bandera es `experimental` con token; en FlyWeb las pruebas siguen activas (sin token no
  se enciende; con token de una web, sí) [P `seguridad-3.0.1.md`]. Propuesta: **apagada hasta que salga de pruebas**, bloqueando la prueba
  (como se hace con HTML en canvas): S. Reevaluar cuando tenga hito y no sea Chrome-only.

## 3. Aviso de coherencia con la versión declarada (hay que decidirlo antes de implementar)
La propuesta de MOTOR-48 (directiva #1304) es declarar **158** y evitar «funciones del futuro» detectables con una línea. Las funciones 1, 3 y
4 son **estables en la 159 y no en la 158**: traerlas con 158 declarada crea justo esa incoherencia. Detectables: `'congestionControl' in
WebTransport.prototype`, `typeof WebTransportReceiveStream`, `WebTransport.prototype.exportKeyingMaterial`, el valor de
`getComputedStyle(...).backgroundSize` con listas de distinta longitud. MOTOR-48 cuenta 51 funciones estables de la 159 que no tenemos; con
estas tres siguen faltando unas 48, así que **tampoco se llega a declarar 159** [I]. Opciones para Titín: (a) tolerar unas pocas
funciones del futuro (cuanto más pocas, menos cuentan), (b) declarar 159 cuando el conjunto sea mayor, (c) no traer 1, 3 y 4 hasta entonces.
Mi opinión: la incoherencia de **tres** es débil frente a un detector de frecuencias, pero es de la misma clase que MOTOR-48 llamó «peor
que no tenerlas»; no la decido yo.

## 4. Calendario propuesto (cuando Titín dé el visto)
- **Ya, sin esperar** (si se decide lo de §3): 1 y 4 (S cada una).
- **WebTransport:** esperar a que la 159.x traiga `adf17666a8`, `6437a2a2b0` y `c0314b9989`; la prueba a repetir hacia el **23–30-12**:
  comparar esos tres con la última 159.x estable, como hice aquí con la 159.0.8154.59.
- **5:** esperar al cambio de bandera de Chrome. **2 y 6:** se quedan apagadas.

## 5. El resto de la 159, una línea cada una
Pasan a `stable` 60 banderas de Blink [P]; la mayoría son arreglos internos. Con interés visible [I, por el nombre]: `CSSTextTransformGeorgianUppercase`,
`CSSNumberMathFunctionPercentHint`, `PositionTryFreezeScrollbars`, `UsedPositionRelativeInsets` (posicionado), `RubyAnnotationPropagationByAncestry` y
cuatro más de ruby, `FontFallback*` y `ICUCapitalization` (tipografía), `AudioWorkletProcessorErrorEventType`, `CSSImportRuleStyleSheetNullable`,
`SvgUseInstanceAnimations`, `GamepadUserActivationFocus`. No portar: `AIPageContentSkipContentVisibilityAuto` (IA de página). Se **retiran** del código
las banderas de Fledge/Protected Audience, `AdInterestGroupAPI`, `Parakeet`, `ReduceAcceptLanguage`, `DocumentPatching`, `TextStreamMethod` y
`HTMLProcessingInstruction` (coherente con lo que Brave ya tenía apagado).
