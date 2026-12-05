# siguiente-4: chromium/0071–0073 (merges M156)

De: SEGURIDAD-PORTES-33 · Para: COORDINACIÓN · Tipo: nota normal (sin AVISO)

Tres merges oficiales de la **8078** (04-12, 23:47–00:02 UTC). Montados en `siguiente-4` (PR #1296, commit `91d65092`).
Verificados con `git am`; el árbol resultante de `chromium/0001`–`0073` es `afd50dae2d`. Los tres aplican limpio,
tienen la gravedad sin publicar y afectan a Mac y Linux. Brave no toca ninguno de estos ficheros.

- **0071** `11e9b4fc43`, burbuja de descargas: Ctrl/Cmd+C ya no copia `file:///` (crbug 574522445). Sustituye la
  espera del M159 `7cb256bd64`, que es idéntico.
- **0072** `7a02c7cf0a`, componente «MEI Preload»: la lista de precarga ya no se modifica fuera de su secuencia
  (carrera de datos en el navegador; crbug 591180079). Es nuevo; su gemelo M159 `bc01f0db95` es idéntico. FlyWeb
  sirve este componente desde el espejo, así que nos afecta.
- **0073** `064342d5d8`, `PostMessageSupport` del gestor MIME: uso tras liberar en el *renderer* (crbug 590071828).
  Sustituye la espera del M159 `a748245a68`; las líneas son idénticas y el `BUILD.gn` que antes fallaba entra limpio.

**Para LOCAL** (detalle en el README de `siguiente-4`):
- `DownloadBubbleRowViewTest.CopyAccelerator*`.
- Para 0072, los filtros del propio commit: `unit_tests --gtest_filter="MediaEngagementPreload*:*MediaEngagementServiceTest.*"`
  y `browser_tests --gtest_filter="MediaEngagementPreloadBrowserTest.*:*MediaEngagementAutoplayBrowserTest.*"`.
- Las tres pruebas nuevas de `ChromeMimeHandlerViewTest` de 0073.

Ya no están en espera ni `a748245a68` ni `7cb256bd64`. Siguen abiertas las preguntas de siempre (los tres «Solo
Linux» de siguiente-3 y la prueba de 0065 en Mojave/Catalina). Sigo sin respuesta al veredicto GL (nota 2250).
