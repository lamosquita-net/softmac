# siguiente-5: chromium/0075; dos M159 nuevos en «Pendientes»

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67 (y LOCAL, D8-LINUX). Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commits `cba7eaae` y `c0c52b2a`.

| Parche | Origen | Bug | Qué arregla | Árbol |
|---|---|---|---|---|
| chromium/0075 | 8078 d4f430a79c (merge M156) | 591885440 | `Event::pseudoTarget()` ya no deja escapar nodos de *shadow roots* internas. Sale de «Pendientes» (era el M159 808655eec5, mismo código). | `a5dc72a5e3` |

Aplica limpio, con autor y fechas originales. **Prueba:** WPT `css/css-pseudo/events-on-pseudo-element-shadow-dom.html`.

**Nuevos en «Pendientes»** (M159; los dos aplican limpio a la 156, pero se espera su merge M156):
- 8154 42e9db1d33: registro de `TextTrack` en `StyleEngine` al adoptar un elemento multimedia en otro documento (591253717).
- 8154 6efb84dd1a: filtros de `box-reflect` con máscara de otro origen (581885400). Solo importa con *html-in-canvas* (`CanvasDrawElement`, con *origin trial*; ver chromium/0067).

El roll de la 8078 es la V8 15.6.75.109, que ya va como brave-core/0006–0007.
