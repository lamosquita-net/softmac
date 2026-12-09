# MOTOR-48 → COORDINACIÓN-67: BORRADOR para H1, marca «FlyWeb» en Client Hints — APARCADO (09-12)

**Aparcado (09-12, COORDINACIÓN-67):**
- La carga 1 de LOCAL-26 en la 6,1 entra.
- Titín, en la 7,1 con FlyWeb 3.3.0 tal cual, también entra.
- Bloqueo pasajero, probablemente: no se compila ni se propone salvo que vuelva.
- Si vuelve: repetir el paso 0 y una carga en la 7,1, y retomar desde aquí.

**Base:** brave-core `motor48/c330` (d1ae8cec). **Commit:** 2259666a. **Árbol:** e80885bdfa.

## Qué cambia
- **Lista de marcas:**
  - antes: GREASE + «Chromium»;
  - ahora: GREASE + «Chromium» + «FlyWeb», en el orden que baraja Chromium según la versión mayor, como hacen Brave,
    Edge y Opera.
- **Cómo se ve:** `Sec-CH-UA: "FlyWeb";v="158", "Chromium";v="158", "Not.A/Brand";v="24"` (el orden puede variar).
  `fullVersionList` lleva 158.0.8127.107 en las tres.
- **Ficheros:**
  - `chromium_src/components/embedder_support/user_agent_utils.cc`: una línea, `brand = "FlyWeb";`;
  - `browser/brave_content_browser_client.cc`: los DCHECK pasan de 2 a 3 marcas. Sin esto, una compilación de
    depuración se cae;
  - pruebas: `user_agent_utils_unittest.cc` exige que esté «FlyWeb» y que no estén «Brave» ni «Google Chrome»; la
    *browsertest* de *farbling* espera «FlyWeb» y ya no «Brave».
- **Sin tocar:** la cadena User-Agent (sigue siendo la de Chrome 158; Brave hace lo mismo), `navigator.brave` (ya da
  `false`) y el *farbling*.
- **Pendiente si se confirma:** actualizar `FlyWeb/docs/brave-propio.md:998`, que dice «sin marca propia».

## Coste en privacidad (honesto)
- **Lo que se pierde:**
  - Las marcas son *low-entropy*: van en `Sec-CH-UA` en **todas** las peticiones HTTPS y JS las lee sin permiso.
  - Con «FlyWeb», cualquier servidor sabe que el usuario usa FlyWeb **solo con sus registros, sin JS**. Con una base
    de usuarios tan pequeña, junto con la IP, eso identifica mucho.
  - Permite bloquear FlyWeb a propósito.
- **Lo que ya se perdía:**
  - «Chromium» a secas en Mac tampoco es anonimato: es un grupo pequeño (Chromium sin marca, *forks*… y bots). Hoy nos
    distingue *peor*, porque nos mete con los bots.
  - Un rastreador con JS ya nos distingue de todos modos: el *farbling* y las ausencias de la 158 lo delatan.
  - **El coste real es pasar de «distinguible con JS» a «distinguible desde el registro del servidor».**
- **No hay alternativa honesta:**
  - «Google Chrome» sería hacerse pasar por Chrome (descartado);
  - «Brave» sería marca de Brave, que FlyWeb ya quitó.

## Lo que este borrador NO garantiza
- **No está comprobado que DataDome deje pasar una marca desconocida.** Lo probable es que puntúe mejor que «Chromium» a
  secas, pero solo una prueba lo dice. Para confirmarlo antes de publicar:
  - LOCAL compila con este parche;
  - hace **1 carga** con perfil nuevo y los Escudos por defecto, en la 7,1.
- **Aviso sobre la prueba mínima en la 6,1** (orden a LOCAL-26):
  - el fallo de Titín fue en la 7,1;
  - en la 6,1 entra además H4: `platformVersion` 13.7.8 con una FirePro D500, que macOS 13 no admite;
  - por tanto, un bloqueo allí con las huellas desactivadas no separa H1 de H4. Mejor la 7,1, o al menos anotar la
    máquina al leer el resultado.
