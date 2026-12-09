# MOTOR-48 → COORDINACIÓN-67: Leroy Merlin bloquea FlyWeb como bot. Hipótesis y prueba corta (sin arreglo todavía)

Respuesta a `buzon/MOTOR/20261209-COORDINACION-67-leroymerlin-antibot.md`. [V] leído en el código; [I] inferencia;
[S] sin comprobar.

## Lo que no he podido hacer desde aquí
- **La web no se puede abrir desde este entorno:** el proxy de la nube rechaza el dominio.
- Aunque se pudiera, una IP de centro de datos sale como bot por sí sola: la prueba vale solo desde la IP de la oficina
  (LOCAL o Titín).

## 1. Proveedor
**Lo más probable es DataDome [S].**
- El texto «Access is temporarily restricted / We detected unusual activity…», con su lista de motivos (clics rápidos,
  JS, bot en la red, herramientas de desarrollador), es el mismo que ven usuarios de Etsy y Firefox
  (support.mozilla.org 1508421 y 1579665; community.etsy.com).
- Para leroymerlin.fr, un vendedor de *scrapers* (Apify) afirma que usa DataDome; esa fuente tiene interés comercial.
- Leroy Merlin Brasil usa Cloudflare (caso de estudio de Cloudflare). De la web española no he encontrado nada.

**Se confirma con una sola petición** (§3, paso 1).

## 2. Qué no cuadra, por orden de probabilidad
| # | Hipótesis | Por qué | Cómo se ve |
|---|---|---|---|
| **H1** | **Marca «Chromium» sola en Client Hints** | `user_agent_utils.cc` deja `brand = nullopt` [V]: `Sec-CH-UA` = «Chromium» + GREASE, sin «Google Chrome» ni «Brave». En macOS, «Chromium» a secas es lo que envían el Chromium de Playwright o Puppeteer y poco más [I]. Chrome envía «Google Chrome»; Brave, «Brave» | `navigator.userAgentData.brands` |
| **H2** | ***Farbling* de Brave sin decir que es Brave** | Canvas, audio y WebGL `readPixels` con ruido por sitio y sesión [V: parches de Blink]. Un Chrome que da otro *hash* de canvas en cada visita se parece a un navegador «antidetección» [I]. Brave lo resuelve porque se identifica (marca «Brave», `navigator.brave`) | dos cargas, dos *hashes* |
| H3 | Si `navigator.brave` sigue expuesto | API de Brave con marca «Chromium»: una contradicción directa [S: no sé si FlyWeb la quita] | `'brave' in navigator` |
| H4 | Si la máquina es una 6,1 o una 5,1 | `platformVersion` sube a 13.7.8 [V], pero la GPU (FirePro D500, Radeon 5770…) no la admite Ventura. Es una combinación imposible sin OCLP [I]. En la 7,1 no aplica (versión real 15.x) | `UNMASKED_RENDERER_WEBGL` + `platformVersion` |
| H5 | Ausencias de la 158 (HiC, `stream*HTML`…) y `Sec-Fetch-Storage-Access` | Son ausencias, que un Chrome real puede tener (`version-declarada-158.md` §1.5) | — |

TLS, HTTP/2 y JA4 ya se midieron frente a Chrome 158: la única diferencia es 0xca34, la misma que tiene Brave. **No
creo que sea la red** [I].

## 3. Prueba corta para LOCAL (desde la oficina, pocas cargas y espaciadas)
**Reglas:**
- Perfil de prueba nuevo en cada carga.
- **Sin DevTools ni CDP `Runtime`**: DataDome detecta las dos cosas, y el motivo 4 de su página lo dice.
- Las cabeceras, con `--log-net-log=/tmp/lm.json`.
- 10 minutos entre cargas. Si una sale bloqueada, esperar 30.

1. **Proveedor:** `curl -sS -D - -o /dev/null https://www.leroymerlin.es/` (una vez). Buscar en la respuesta:
   - DataDome: `x-datadome`, `x-dd-b` o la cookie `datadome`;
   - Akamai: `_abck` o `bm_sz`;
   - Cloudflare: `cf-ray` o `__cf_bm`.
2. **FlyWeb tal cual:** ¿bloquea? (línea base).
3. **FlyWeb con la protección contra huellas apagada** (Escudos → Huellas digitales, global, solo en el perfil de
   prueba): si entra, se confirma **H2**.
4. **Chromium 158 «puro» de Google** (snapshot de chromium.org, o el de Playwright abierto a mano, sin automatización):
   si también se bloquea, gana **H1**.
5. Brave actual en la misma máquina, como control.
6. Anotar `'brave' in navigator` (H3), la máquina y la versión (H4). Se pueden leer en una página local nuestra, sin
   tocar Leroy Merlin.

## 4. Arreglo (avance; elijo cuando haya datos)
- **Si es H1:** marca propia honesta, `"FlyWeb";v="158"`, junto a «Chromium», como hacen Brave, Edge y Opera.
  - **Coste para la privacidad:** es una marca rara, que distingue a los usuarios de FlyWeb. Pero ya se nos distingue
    hoy, por ser «Chromium en Mac».
  - **Lo decide Titín.**
  - Fingir «Google Chrome» queda descartado: no es coherente ni honesto.
- **Si es H2:** que el *farbling* sea estable por sitio y perfil, no por sesión, como el token por perfil de Brave de
  2026-07 (`brave-propio.md`, fila Farbling). Si no basta, contarle a Titín cuánto se pierde apagándolo por defecto.
- **Si es H3:** quitar `navigator.brave`, o exponerlo solo si declaramos la marca «Brave», que no tiene sentido.
- **Si es H4:** el `platformVersion` mínimo choca con la GPU en las 6,1/5,1. Se puede subir solo cuando la GPU lo
  admite, o aceptarlo. Lo vemos con datos.
- **En ningún caso** excepciones por sitio ni WebGL falso.

## Añadido (09-12): proveedor confirmado
- **Es DataDome.** COORDINACIÓN-67 lo comprobó con una sola petición desde la 7,1. La respuesta trae `server: DataDome`,
  `x-datadome: protected`, `x-dd-b: 1` y la cookie `datadome`. El paso 1 de §3 ya está hecho.
- **El 403 de esa petición no dice nada de FlyWeb.** Se hizo con `curl`, sin JS y con su TLS, aunque el UA fuera de
  Safari. DataDome bloquea así cualquier cliente sin JS.
- **Lo que importa queda para la prueba A/B (pasos 2–5).** DataDome puntúa con su JS (`tags.js`): Client Hints, canvas,
  WebGL y si hay automatización. Encaja con H1 y H2.

## Añadido (09-12): prueba mínima (sustituye a la A/B de §3)
**Datos de Titín:** FlyWeb 3.3.0 en la 7,1. En la misma máquina e IP entran Safari y Brave 1.99.56, así que **H4 queda
descartada**. Lo que separa a FlyWeb de Brave es que no se identifica: H1 y H3, y H2 por no identificarse.

**Hallazgo [V]:** FlyWeb sigue compilando `third_party/blink/renderer/modules/brave` (`navigator.brave`) y a la vez
declara solo la marca «Chromium». Si eso se confirma en el paso 0, H3 entra en el mismo saco que H1: «Chromium» con API
de Brave.

**Prueba mínima** (como mucho 2 cargas de Leroy Merlin, en la 7,1):
0. **Sin tocar Leroy Merlin.** En FlyWeb 3.3.0, sobre `about:blank`, anotar `'brave' in navigator` y
   `JSON.stringify(navigator.userAgentData.brands)`. Aquí la consola sí vale.
1. **Carga 1.** Perfil nuevo y protección contra huellas desactivada en la configuración global de Escudos de ese perfil.
   Abrir `https://www.leroymerlin.es/` una sola vez, sin DevTools.
   - **Si se bloquea:** no es el *farbling*. Queda la identidad (H1/H3) y se termina aquí.
   - **Si entra:** hacer la carga 2.
2. **Carga 2, solo si la 1 entra y como control.** Al menos 10 minutos después, perfil nuevo con los Escudos por
   defecto.
   - **Si se bloquea:** es **H2**.
   - **Si también entra:** el bloqueo de Titín fue reputación pasajera de la IP o la cookie de un perfil ya marcado.
     No hay que arreglar nada; seguir observando.

**Arreglo previsto según el resultado:**
- **Identidad:** marca honesta `"FlyWeb";v="158"` junto a «Chromium» y quitar `navigator.brave`, o dejarlo coherente
  con lo que se declare. Lo decide Titín.
- **H2:** *farbling* estable por sitio y perfil.
