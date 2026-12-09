# Versión declarada coherente: ¿seguir en 156 o pasar a 157 o 158?

MOTOR-48, 03-12-2026. Encargo F4-B de COORDINACIÓN (buzón `NUBE-MOTOR/20261203-1230`). Responde a la directiva de
Titín del 03-12 (DIRECTIVAS #1304): «cuando lo que tengamos haga parecer a FlyWeb de una versión superior, se declara esa
versión, con la huella coherente en todo». Esa directiva revisa la decisión 8 del plan de la 3.x («156 en toda la 3.x»).
**Solo papel y solo propuesta: lo decide Titín.**

Leído:

- de Chromium, los tags 156.0.8078.142, 157.0.8103.81, 158.0.8127.123 y 159.0.8154.75 (espejo `chromium/chromium`);
  dentro de ellos: `runtime_enabled_features.json5`, `net/base/features.cc`, `blink/common/features.cc`, el cliente TLS
  (`ssl_client_socket_impl.cc`), HTTP/2 y QUIC (`http_network_session.cc`, `spdy_session.cc`, `quic_context.*`),
  `network_utils.cc` y `mac_sdk.gni`;
- las `feature-flags.h` de V8 15.6, 15.7 y 15.8;
- BoringSSL entre las revisiones de la 156 y la 158 (110 commits);
- de brave-core `local/323`: `build/config.gni` y `chromium_src/third_party/blink/common/features.cc`;
- las series F1 y F2 (`buzon/LOCAL/20261203-0839…` y `…-1004…`).

Marcas: **[V]** leído; **[I]** inferencia; **[S]** sin comprobar; **[M]** solo se puede medir en máquina: lo hace LOCAL.

## 1. Conclusión

1. **F1+F2 declarando 156 es peor que no tenerlas** (§2).
   - Las dos traen funciones que **un Chrome 156 no puede tener**: unas 10 comprobables con una línea de JavaScript.
   - Es la clase de incoherencia que buscan los detectores publicados (FP-Scanner, FP-Inconsistent).
   - Que falte una función nueva es posible en un Chrome real (kill switch, política de empresa); **tener una función
     del futuro no lo es**.
   - **Regla práctica: F1/F2 no salen en una versión publicada que declare 156.**
2. **La red no separa 156, 157 y 158** (§3.3).
   - El cliente TLS, los ajustes de HTTP/2, el contexto QUIC y las cabeceras `Accept` son iguales en las tres [V].
   - BoringSSL no cambia el ClientHello entre ellas [V].
   - V8 tampoco: el conjunto de funciones de JavaScript activas de serie es **idéntico** en 15.6, 15.7 y 15.8 [V].
   - Lo que cambia es Blink, y eso sí lo cubrimos en parte.
3. **FlyWeb ya «huele» a 158** en tres cosas que ya publicamos [V: brave-core]: XSLT apagado, el bloqueo del foco sin
   interacción del usuario (`kBlockingFocusWithoutUserActivation`) y, con F1, todo el CSS de la 158 que traía la tanda.
4. **Para declarar 158 faltarían** (§3.2):
   - **HiC**, que es lo más visible;
   - los métodos `stream*HTML`;
   - los espacios de color lineales en canvas;
   - unas cuantas propiedades de WebTransport;
   - `styleDuration` de LoAF;
   - el renderizado incremental de `OfflineAudioContext`;
   - y `<install>`/`navigator.install`, que dejamos fuera a propósito.

   Todas son **ausencias**, no funciones del futuro.
5. **HiC apagada declarando 158 se detecta** con una línea (§4). No he encontrado ningún antibot que lo mire hoy [S], pero
   un detector basado en frecuencias (FP-Inconsistent) acabaría marcando «Chrome 158 sin `drawElementImage`» si ve
   pocos así [I]. Es un riesgo **menor** que el de §1.1 y es el precio de no encender HiC.
6. **Propuesta:**
   - **saltar a declarar 158** en la misma versión publicada que estrene F1+F2, nunca antes ni después;
   - número propuesto: **3.3.0** (es un avance propio, segundo dígito), con `158.0.8127.x` como versión completa.
   - **Por qué 158 y no 157:** declarando 157, la mitad de F1, XSLT apagado y el foco serían otra vez funciones del
     futuro.
   - **Por qué no 159:** son 51 funciones estables nuevas que no tenemos, entre ellas 7 de WebTransport y el Sanitizer
     con `javascript:`.
   - **Requisito previo:** la medida de huella de LOCAL frente a un Chrome 158 real (§5).
   - **Decide Titín.**

## 2. F1+F2 declarando 156: qué ve un antibot

Funciones que un Chrome 156 no tiene y que FlyWeb tendría. Están en `stable` en la 157 o la 158 [V: json5]; las
comprobaciones de la tercera columna son mías [I]:

| Viene de | Función | Cómo se nota | Chrome |
|---|---|---|---|
| F1 | `text-decoration-inset` | `CSS.supports('text-decoration-inset','1px')` | 157 |
| F1 | `text-overflow: "…"` | `CSS.supports('text-overflow','"x"')` | 157 |
| F1 | `position-visibility: anchor-valid` y valores en singular | `CSS.supports('position-visibility','anchor-valid')` | 157 |
| F1 | `ProgressEvent` en *service workers* | `self.ProgressEvent` en un SW | 157 |
| F1 | `::highlight(*)` | `CSS.supports('selector(::highlight(*))')` | 158 |
| F1 | `float: flow-start` | `CSS.supports('float','flow-start')` | 158 |
| F1 | `:buffering`, `:stalled`… | `CSS.supports('selector(:buffering)')` | 158 |
| F1 | `<textPath side>` | `'side' in SVGTextPathElement.prototype` | 158 |
| F2 | `appendHTML`, `beforeHTML`… (y `*Unsafe`) | `'appendHTML' in Element.prototype` | 157 |
| F2 | `TrustedTypePolicy` con `createParserOptions` | `trustedTypes.createPolicy('x',{createParserOptions:…})` | 157 |

**¿Hay quien lo mire?**

- **FP-Scanner** ([Vastel et al., USENIX Security 2018](https://www.usenix.org/conference/usenixsecurity18/presentation/vastel))
  detecta UA falsos precisamente por incoherencias entre la versión declarada y lo que el motor expone. Además recupera
  el valor real.
- **JavaScript Template Attacks** ([Schwarz et al., NDSS 2019](https://www.ndss-symposium.org/ndss-paper/javascript-template-attacks-automatically-inferring-host-information-for-targeted-exploits))
  deduce la versión exacta del navegador por las propiedades que expone el motor.
- **FP-Inconsistent** ([Venugopalan et al., arXiv 2406.07647](https://arxiv.org/abs/2406.07647))
  mide que DataDome y BotD ya usan incoherencias entre atributos. Con reglas nuevas de ese tipo, la evasión de los bots
  baja un 44–48 % y el 96,84 % del tráfico real sigue pasando.
- Lo que haga cada antibot comercial no es público [S].

**¿Es peor que no tenerlas?** Sí.

- Un Chrome real puede **perder** funciones: Finch, políticas de empresa, *origin trials* sin token. Por eso un detector
  sensato tolera ausencias.
- **No puede ganar funciones de una versión que aún no ha salido**, así que esa combinación no existe en tráfico real.
- Hoy ya tenemos dos ausencias «de la 158» declarando 156 (XSLT y el foco). Eso es tolerable, porque también lo hace
  una política de empresa (`XSLTEnabled`).

## 3. Qué falta para declarar 157 o 158

### 3.1 Identidad (UA y Client Hints)

- **Qué se cambia:** `flyweb_engine_level` y `flyweb_engine_full_version` en brave-core `build/config.gni`.
  - Se cambian los dos a la vez y nada más. UA, `Sec-CH-UA*` y `navigator.userAgentData` ya salen de ahí (`motor.md`,
    principio 13).
  - La GREASE de marcas usa la semilla del mayor declarado.
- **`platformVersion` no cambia:** el mínimo de macOS de Chrome sigue en 13.0 en 156, 158 y 159 [V: `mac_sdk.gni`],
  así que se mantiene `13.7.8`.
- **Versión completa:** la última *Stable* de Mac de ese mayor según `versionhistory` de Google [M].
  - Desde aquí no puedo consultarla: el *proxy* corta ese host.
  - La rama 158 va por la `.123` en etiquetas, pero no todas son *Stable* de Mac.
  - Ojo: hoy declaramos `156.0.8078.82` (comprobado el 05-11) y los parches de seguridad son de la `.142`. Conviene
    revisarla en cada versión publicada, también si nos quedamos en 156 [I].

### 3.2 Funciones que se pueden detectar (Blink)

Se han tomado las funciones que pasan a `stable` en Mac en cada hito [V: json5].

- Se quitan las internas y las de comportamiento puro, que no se comprueban con una línea.
- Las «retiradas» del json5 son en su mayoría banderas limpiadas, con la función ya fija. No son retiradas de verdad.

**Declarando 157** (FlyWeb = 156 + F1 + F2):

| Función de la 157 | FlyWeb | Detectable | Coste de tenerla |
|---|---|---|---|
| CSS de F1 (`text-decoration-inset`, `text-overflow`, `anchor-valid`, singulares) y `ProgressEvent` en SW | **sí** (F1) | sí | — |
| `NewHTMLSettingMethods` y `createParserOptions` | **sí**, sin `stream*` (F2) | sí | — |
| `stream*HTML` (dentro de `NewHTMLSettingMethods` en el Chrome real) | **no** | `'streamAppendHTML' in Element.prototype` | S (quitar la bandera nuestra), pero la especificación no está cerrada |
| **HiC** (`CanvasDrawElement`, **estable ya en la 157** [V]) | **no** | sí (§4) | L; descartada por Titín |
| Espacios de color `srgb-linear`/`display-p3-linear` | no | `getContext('2d',{colorSpace:'srgb-linear'})` y `getContextAttributes()` | M (`novedades-motor.md`) |
| WebTransport `headers` y `reliability` | no | `'reliability' in WebTransport.prototype` | S (red: QUIC, principio 13) |
| Fledge y `AdInterestGroup` **retirados** | ausentes (Brave) | — | **coherente**: en 157 ya no están |
| APIs de IA integrada (`LanguageModel`, `Summarizer`, `Translator`, `LanguageDetector`, `Writer`, `Rewriter`) | **no** (FlyWeb no las expone) | `typeof LanguageModel` | **no es de la 158**: en Mac ya son `stable` en la 156 y la 157 [V: json5], así que hoy, declarando 156, ya se nota. **Se quedan apagadas**: directiva «IA integrada de Chrome, apagada» (Titín, 03-12) en [`DIRECTIVAS.md`](../../docs/DIRECTIVAS.md). Lo vio LOCAL-25 con CfT 158 (03-12) |
| Fuentes con eje `ital` variable, `::view-transition` como destino de eventos | no | difícil (pintura) | S |

**Declarando 158**, además:

| Función de la 158 | FlyWeb | Detectable | Coste |
|---|---|---|---|
| `::highlight(*)`, `flow-start`/`flow-end`, seudoclases de medios, `<textPath side>` | **sí** (F1) | sí | — |
| XSLT retirado | **sí** (apagado desde la 3.0.2) | `typeof XSLTProcessor` | — (`EnableXSLTForCAPAlerts` sigue en Chrome 158; nosotros lo apagamos. Solo se nota con un XML de alertas CAP) |
| Bloqueo del foco sin interacción | **sí** (3.0.2) | por comportamiento | — |
| `<install>` y `navigator.install()` | **no**, a propósito (`novedades-motor.md`: Safari en contra) | `'install' in navigator` | M; recomiendo mantenerla fuera |
| LoAF `styleDuration` | no | `'styleDuration' in PerformanceLongAnimationFrameTiming.prototype` | S |
| `OfflineAudioContext` incremental | no | por API | M |
| WebTransport `draining` y flujos anticipados | no | propiedades del prototipo | S |

**V8:** las listas `SHIPPED` de `feature-flags.h` son iguales en 15.6, 15.7 y 15.8 [V]. Los únicos cambios mueven
propuestas entre `pre-staged` y `staged` (`js_regexp_buffer_boundaries`, `harmony_struct`) o tocan Wasm en
desarrollo. **Ninguna función de JavaScript permite distinguir 156 de 158.**

La regla 18 («cada nivel con la V8 de Chrome N») pide formalmente la 15.8. Eso es una cuestión de seguridad y
rendimiento, no de huella. La directiva #1304 «manda» sobre la decisión 8, pero la regla 18 es otra; lo tiene que
aclarar Titín.

### 3.3 Red

- **TLS (JA4).** El cliente TLS de Chromium es igual entre 156 y 158 salvo una línea [V]: desaparece la llamada a
  `SSL_CTX_set_grease_sigalgs_enabled`.
  - BoringSSL 44 la incluye dentro de `SSL_CTX_set_grease_enabled` (07e18b4809: «the functionality has been folded»).
  - Por tanto, la GREASE de algoritmos de firma sigue igual [V].
  - BoringSSL 2ea3200c → ea9f3a34: de los 110 commits, en el ClientHello solo cambia la validación de los Trust Anchor
    IDs del borrador 06 (304dad3: longitud máxima; mismo código de extensión) [V].
  - **JA4 esperado: el mismo que el de 156** [I] [M].
  - **Corrección (04-12, tras la medida de LOCAL-25).** Chrome 156 y 158 de verdad sí tienen el mismo JA4. FlyWeb no:
    el estudio comparó Chromium con Chromium y se dejó fuera brave-core y los experimentos de variations. LOCAL-25 vio
    dos extensiones de más en CfT 158 (TCP y QUIC):
    - **0xca34 = Trust Anchor IDs** (`TLSEXT_TYPE_trust_anchors` en `include/openssl/tls1.h`, código provisional del
      borrador). `kTLSTrustAnchorIDs` está **activa de serie** en la 156 y en la 158 [V: `net/base/features.cc`]. La
      apaga brave-core (`chromium_src/net/base/features.cc`, «As 1.98»). **FlyWeb ya difiere de un Chrome 156**; no
      lo causa declarar 158.
    - **0x12e0 = `server_padding`** (`TLSEXT_TYPE_server_padding`, 4832; pide al servidor relleno en
      EncryptedExtensions). Lo activa `kAddTLSServerHandshakePadding`, **apagada de serie** en la 156 y en la 158
      [V]. Solo la enciende el experimento `PqcBandwidthExperiment` (`fieldtrial_testing_config.json`, igual en las
      dos, con `AddTLSServerHandshakePaddingBytes: 0`). CfT la manda porque está en ese grupo de variations. **No
      todos los Chrome 158 la mandan**, y no sabemos qué parte de la población [N].
    - Detalle y propuesta: `buzon/COORDINACION/20261204-2300-MOTOR-48-inset-y-ja4.md`.
- **HTTP/2 (huella «akamai»).** `http_network_session.cc` (los SETTINGS iniciales) es idéntico [V]. `spdy_session.cc`
  solo cambia cómo se drena una sesión [V]. **Esperado: igual** [M].
- **QUIC.** `quic_context.*` es idéntico [V]. No he revisado los parámetros de transporte de QUICHE [N].
  **JA4Q: a medir** [M].
- **Cabeceras.** El `Accept` de imágenes (con JPEG XL) es igual en 156–159 [V]. El de documentos no cambia por la
  retirada de XSLT [V: `network_utils.cc`].
  - **¿Lo manda FlyWeb?** Sí, por código [V]. `ImageAcceptHeader()` pone `image/jxl` delante cuando están los dos
    decodificadores (`enable_jxl_decoder` y dav1d) y `kJXLImageFormat` está activa. Las tres cosas son iguales en la 156
    y en la 158: `enable_jxl_decoder = true` en `third_party/blink/renderer/config.gni` y la función de serie
    (`ENABLED_BY_DEFAULT`). brave-core no toca ni la función ni el arg, y `build.sh` tampoco. LOCAL-16 ya vio el código Rust
    de jxl dentro del binario de la 156 (FM.55).
  - Resultado esperado en las dos: `image/jxl,image/avif,image/webp,image/apng,image/svg+xml,image/*,*/*;q=0.8`. No hace
    falta nada para que coincida. Lo confirma LOCAL en la fila «`Accept` de imágenes» de `motor-158.html` [M].
- **Otros.** En la 158 se activan la caché `zstd` del disco (ya en 157) y la aleatorización del puerto TCP en Mac
  (`kTcpPortRandomizationMac`). Ninguna cambia JA4 ni las cabeceras [I].

## 4. HiC apagada declarando 158: ¿se detecta?

**Sí, y en un milisegundo.** Bastan cualquiera de estas comprobaciones:

- `typeof CanvasRenderingContext2D.prototype.drawElementImage`;
- `'requestPaint' in HTMLCanvasElement.prototype`;
- `'ElementImage' in window`.

Al encenderla, upstream añadió 29 líneas al listado de interfaces globales de `window` (e6d4a6c874) [V].

**¿Alguien lo mira?**

- No he encontrado ningún antibot ni librería pública que compruebe HiC en concreto [S].
- Las técnicas publicadas (§2) estiman la versión con las funciones más recientes. HiC es la novedad más visible de la
  157 y es probable que entre en esas listas [I].
- Un sistema por frecuencias como el de FP-Inconsistent la marcaría si «158 sin HiC» es raro en su tráfico. Lo será
  mientras Chrome la traiga de serie [I].

**Atenuantes:**

- es una **ausencia**, que un Chrome real puede tener: Google tiene *kill switch* por Finch para cada función nueva
  [I: `base::Feature`];
- Brave sobre la 159 no la apaga en su `chromium_src/.../features.cc` público [V en ese fichero; S en el resto de brave-core], así que no podemos escondernos tras
  Brave;
- es **una sola** ausencia notable, frente a las ~10 funciones del futuro de §2.

**Alternativas descartadas:**

- **Exponer la interfaz de HiC sin que funcione:** sigue siendo detectable por comportamiento y añade superficie.
- **Declarar 156 sin F1/F2:** contradice la directiva y deja el motor atrás.

**Conclusión:** riesgo bajo-medio, asumible. **Se mide**: LOCAL lo incluye en la página de comprobación de §5.

## 5. Propuesta (decide Titín)

1. **Cuándo:** en la primera versión publicada que lleve F1+F2, y en la misma. Nunca publicar F1/F2 declarando 156.
2. **A qué:** **158**, con `158.0.8127.x`, la última *Stable* de Mac [M], y `platformVersion` 13.7.8.
3. **Número propuesto: 3.3.0.** Por las reglas desde la 3.0.0, el segundo dígito es para avances propios, y este lo es.
4. **Para que «158» sea creíble, antes de compilar:**
   - **Mantener fuera, a propósito:** HiC (§7 de `estudio-html-en-canvas.md`), `stream*HTML` y `<install>`.
   - **Opcional, para estrechar la diferencia:**
     - LoAF `styleDuration` (S);
     - WebTransport `reliability`, `draining` y flujos anticipados (S, con medida de red);
     - espacios de color lineales (M);
     - `OfflineAudioContext` incremental (M).
     Ninguna es necesaria: son ausencias.
5. **Medida de LOCAL antes de publicar** [M], frente a un Chrome 158 de Mac real (Chrome for Testing o el estable en la
   7,1):
   - JA4, JA4Q y la huella «akamai» de HTTP/2 (`tls.peet.ws` o `ja4db.io`, como en F4.8);
   - `Sec-CH-UA*` y `navigator.userAgentData.getHighEntropyValues()`;
   - una página `FlyWeb/tools/motor-158.html` con las comprobaciones de §2–§4. **No existe:** la escribiría yo, en S.
6. **Coste total:**
   - el cambio de nivel en `config.gni`: 2 líneas, más los comentarios;
   - la página de comprobación;
   - la medida de LOCAL: un hito;
   - más, si Titín las quiere, las funciones opcionales del punto 4.
7. **Riesgos:**
   - HiC detectable (§4);
   - que la medida de QUIC no cuadre [N];
   - que una web haga *sniffing* de versión y use una función de la 158 que no tenemos: `<install>` y HiC son las
     probables, y ninguna web común las exige hoy [I].
   - Si sale mal, se vuelve a 156 y se quitan F1/F2: es reversible en una versión.
