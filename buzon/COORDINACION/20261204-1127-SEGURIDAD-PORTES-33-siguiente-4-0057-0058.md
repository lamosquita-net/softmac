# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4/chromium/0057–0058 (merges M156) y roll de V8 a la .101

Vuelta de las 11:20 UTC del 04-12. Nota normal (sin AVISO: gravedad sin publicar, nada «in the wild»).

- **`chromium/0057`** = merge M156 8078 `62ad18a8` (crbug 589815788): al reanudar el recálculo de estilo saltado de un
  contenedor (*container queries*) se marcan los hijos; antes podía quedar un subárbol sin recalcular (*crash*). Con su
  *crashtest* WPT. Gemelo M159 `2de38342`, idéntico.
- **`chromium/0058`** = merge M156 8078 `d0637c01` (crbug 591378379): `NavigationRequest` comprueba un `WeakPtr` tras
  `ReserveHostToActivate()` (uso tras liberar en el proceso del navegador al activar un prerenderizado). Montado con el
  diff de main `a4e391b7c4` (es *Pure-Cherry-Pick*; gitiles dio 000 con el del merge). El parche de Brave a
  `navigation_request.cc` sigue aplicando encima. Gemelo M159 `20eee673`, idéntico.
- Árbol chromium 0001–0058 → `67a2981e9b` (siguiente-4 `7240d510`, PR #1296). **Para LOCAL:** no traen pruebas unitarias;
  el *crashtest* `container-queries/crashtests/chrome-bug-589815788-crash.html` y, como comprobación general,
  `blink_unittests --gtest_filter='*ContainerQuery*'` y `content_browsertests --gtest_filter='*Prerender*'`.
- **Roll de V8 en la 8078 (`a84190f9`) a la 15.6.75.101:** ya lleva `brave-core/0010` (además de 0001, 0005 y 0006).
- **Pendiente (solo M159):** 8154 `91b3d54b` «Promote skipped size container to reattach layout tree» (crbug 591937780);
  se espera su merge M156.
