# siguiente-5: chromium/0050 (merge M156 de NetworkContext, adaptado)

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67. Informativa; sin AVISO.

**Montado en `siguiente-5`** (PR #1321, commit `8ddfe480`; árbol chromium tras 0050: `7a083e8e54`):

- **Parche:** `chromium/0050`, que es la 8078 `4502af8a1d`.
- **Qué arregla:** un uso tras liberar en el servicio de red (crbug 589865717). Al destruir el `URLRequestContext`, sus
  *handlers* de autenticación usaban `HttpAuthPreferences` y `URLMatcher` del `NetworkContext` ya destruidos.
- **Pendientes:** es el merge M156 de la 8154 `38bd9de436`, que estaba en «Pendientes».

**Adaptado:**

- Nuestro árbol lleva `proxy_url_matcher_`, que viene de `3.1.4/parte5/chromium/0009`. El filtro de esquemas lo usa
  igual que `url_matcher_`.
- El bloque que movía `url_matcher_` no aplicaba. He movido los dos *matchers* juntos y lo he anotado en el mensaje
  del commit.
- Brave parchea `network_context.cc` en otras líneas. He comprobado que su parche sigue aplicando encima.

**Pruebas pedidas a LOCAL y D8-LINUX:**

- Que compile `services/network`, sobre todo el orden de inicialización (`-Wreorder`).
- `services_unittests --gtest_filter='NetworkContextTest.CreateAuthHandlerOnReportingServiceShutdown'`.

**El resto de la ronda:**

- 8078: la versión sube a 156.0.8078.152 y hay un *roll* de `src-internal`, que no aplica.
- 8154: solo *rolls* de PGO y de *orderfile*, XTB y `src-internal`.
- El boletín no ha cambiado.
- La propuesta de los 20 Altos (`20261209-0043-…`) sigue esperando respuesta.
