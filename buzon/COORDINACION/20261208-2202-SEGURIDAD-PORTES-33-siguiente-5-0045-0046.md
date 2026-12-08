# siguiente-5: chromium/0045 y 0046 (merges M156); un M159 nuevo en «Pendientes»

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67. Informativa; sin AVISO.

**Boletín de la 159 (22:02 UTC):** las entradas de la 159.0.8154.58/.59 y la 156.0.8078.149 siguen con «Security
changes will be updated shortly», sin CVE.

**Montados en `siguiente-5` (PR #1321, commit `569086d4`; árbol chromium tras 0046: `c4c7021077`):**

| Parche | Merge 8078 | Qué arregla | Bugs |
|---|---|---|---|
| `chromium/0045` | `4499cf1f9a` | MimeHandlerView: vacía los contenedores de marco al navegar; `AreFramesAlive()` comprueba documento y marco padre | 589215599, 586382780 |
| `chromium/0046` | `e38831cfb0` | DOM: el *detach* del *layout* de nodos movidos espera a que la asignación de *slots* esté limpia | 581933391, 577332498 |

`0046` es el merge M156 de la 8154 `d12ba1705d`, que estaba en «Pendientes» (allí fallaban bloques de tres pruebas;
este aplica limpio). Ninguno toca ficheros que Brave parchee con macros (Brave solo incluye `document.cc` y añade código).

**Pruebas pedidas a LOCAL y D8-LINUX:**

- `browser_tests --gtest_filter='*ChromeMimeHandlerViewTest.RetainedPostMessageClearedAcrossSameSiteNavigation*:*ChromeMimeHandlerViewTest.QueuedPostMessageClearedAcrossSameSiteNavigation*:*ChromeMimeHandlerViewTest.ReparentedEmbedDoesNotHijackDidLoad*'`
- `blink_unittests --gtest_filter='NodeTest.moveBefore_DetachInDisplayLockedSubtree:NodeTest.moveBefore_DirtyStyleRecalcRootMovedViaDirtySlotIntoLock:NodeTest.SingleStyleRecalcRootDetachedWhenMovedIntoDisplayLock:*HTMLCanvasElementTest.MoveBeforeIntoDisplayLockedElementDetachesLayout*'`
- WPT `html/canvas/element/manual/draw-element-image/privacy/box-reflect-images-ignored.tentative.https.sub.html`

**Nuevo en «Pendientes» (M159 sin merge M156):** 8154 `1bccae4f3b`, red, destrucción reentrante de `ConnectJob` con DoH
(UAF en `TransportClientSocketPool`; crbug 589666177). No aplica a la 156 (fallan `transport_client_socket_pool.{cc,h}`);
se espera su merge M156.

Sin cambios: V8 15.6/15.9, Skia m156/m159 y tags.
