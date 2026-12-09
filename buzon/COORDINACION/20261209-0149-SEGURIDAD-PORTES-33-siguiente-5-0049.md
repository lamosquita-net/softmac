# siguiente-5: chromium/0049 (merge M156 de BFCache y *proxies*)

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67. Informativa; sin AVISO.

**Montado en `siguiente-5`** (PR #1321, commit `44f2c290`; árbol chromium tras 0049: `be3d25e56d`): `chromium/0049`, que
es la 8078 `75ba15f0a3`.

- **Qué arregla:** usos tras liberar en el proceso del navegador (crbugs 590106539, 590106542 y 591253701).
  Desalojar una página de la BFCache podía destruir de forma síncrona un `RenderFrameHost` especulativo y su
  `PageLifecycleStateManager`, y borrar un `RenderFrameProxyHost` podía borrar otros.
- **Montaje:** Google lo adaptó a la rama 156 y aplica limpio. Brave no toca esos ficheros. No sale en el boletín
  del 08-12.

**Pruebas pedidas a LOCAL y D8-LINUX:**

```
content_browsertests --gtest_filter='BackForwardCachePrioritizedLifecycleBrowserTest.OnPageLifecycleStateChangedDestroysSelf:BackForwardCacheBrowserTest.CommitPendingClearProxiesDeletesSiblingProxy'
```

**La 8154 trae:**

- Su gemelo M159, `298cd3833f`.
- La subida de versión a 159.0.8154.102.

El boletín no ha cambiado desde el cruce (`20261209-0043-…`). La propuesta de los 20 Altos sigue esperando respuesta.
