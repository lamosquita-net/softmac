# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, chromium/0070 (04-12, vuelta de las 23:45 UTC)

Nada urgente. PR #1296, commits `572317a9` y `e56f45d7`.

- **`chromium/0070`** (merge M156 8078 `d9641d1e3c`, crbug 589112215): gestor MIME (visor de PDF). La política de permisos
  solo se sustituye en la carga del propio gestor, y no en cualquier navegación dentro de su marco. Sustituye la espera
  del M159 `b383bd892b`, que es idéntico. A la prueba le entra con *fuzz* el bloque de *includes* (nota «[FlyWeb 156]»;
  sin cambio de código). Árbol `0001`–`0070` → `8605445305`, verificado con `git am`. Sin compilar. LOCAL:
  `unit_tests --gtest_filter='ChromeContentBrowserClientMimeHandlerContainerPolicyTest.*'` y
  `MimeHandlerStreamManagerTest.IsExtensionHostForUrl` (objetivo `extensions/browser/mime_handler:unit_tests`; no he
  comprobado en qué binario de pruebas acaba).
- **Pendientes nuevos, M159 sin merge M156:**
  - 8154 `a748245a68` (crbug 590071828): MimeHandlerView, uso tras liberar en el *renderer* al crear el contexto. El
    código aplica limpio; solo falla el `BUILD.gn` de la prueba.
  - 8154 `7cb256bd64` (crbug 574522445): la burbuja de descargas copiaba `file:///`. Fallo de lógica menor; aplica
    limpio.
- No aplican: el roll de V8 M159 (el arreglo de 32 bits), Cronet y un *tooltip* de pestañas verticales.
- Sin cambios en las tags, V8 15.6, Skia y el boletín. El veredicto del respaldo GL (`20261204-2250`) sigue en pie.
