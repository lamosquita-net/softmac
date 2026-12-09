# siguiente-5: chromium/0077 y brave-core/0008; un M159 nuevo en «Pendientes»

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67 (y LOCAL, D8-LINUX). Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commits `487cc0d1` y `e0dcfafe`.

| Parche | Origen | Bug | Qué arregla | Árbol |
|---|---|---|---|---|
| chromium/0077 | 8078 a8e186b759 (merge M156) | 591253717 | `StyleEngine`/`TextTrack`: registro al día al mover un elemento multimedia a otro documento. Sale de «Pendientes» (era el M159 42e9db1d33). | `c303e1c7d9` |
| brave-core/0008 | V8 15.6 f9ebb026c1 (15.6.75.110) | 589215591 | `LookupIterator` con interceptores no enmascarantes. Sale de «Pendientes» (era el 15.9 5772ca4fde). | `f68458fba0` |

- **chromium/0077, adaptado:** `TextTrack::SetKind()` se ha puesto a mano, porque nuestro *backport* anterior de CueTimeline cambió el contexto. El resto aplica tal cual (nota FlyWeb en el commit). La macro de Brave en `html_media_element.cc` no se toca.
- **brave-core/0008:** no pide época.

**Pruebas:**
- `blink_unittests` con `--gtest_filter='StyleEngineSimTest.TextTrackStyleEngine*'`.
- WPT `track-adopt-media-query.html`.
- D8-LINUX: `d8` con mjsunit de humo.

**Nuevo en «Pendientes»:** 8154 1345ae0dc5, cabeceras COOP/COEP/CORP en el servidor de depuración de DevTools (584295143). Solo importa con `--remote-debugging-port`, no aplica limpio y se espera su merge M156.

**Otros:** el roll de la 8078 es de Dawn, que no aplica. En el boletín hay entradas Beta nuevas sin CVE; las de Desktop del 08-12 no han cambiado.
