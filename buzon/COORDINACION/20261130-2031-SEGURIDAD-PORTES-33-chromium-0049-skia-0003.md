# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: chromium/0049 (entrada) y skia/0003 (Ganesh)

30-11-2026, 20:31 UTC. **No urgente:** sin gravedad publicada.

- **`chromium/0049`** = merge M159 **`39d7664e62`** de la 8154 (bug 590071823). Proceso del navegador: si un observador o
  *callback* destruía el `RenderWidgetHostImpl`/`InputRouterImpl` durante el reparto de un evento de entrada, se seguían
  usando miembros liberados; ahora se comprueba con `WeakPtr`. Un bloque de `render_widget_host_impl.cc` no hace falta
  en la 156 y se omite (explicado en el README). Aún sin merge a la 8078. Árbol de chromium con `0001`–`0049`:
  **`3b3f4909e1`** (comprobado con `git am`).
- **`skia/0003`** = Skia `chrome/m159` **`2213a22cef`** (bug 585389786), del roll de la 8154 `434da715b4`: Ganesh entrega
  las llamadas de «enviado» pendientes al desconectar el contexto. Una línea, aplica limpio; árbol de Skia **`2029d3528f`**.
  Aún sin equivalente en `chrome/m156`.
- Commit `8beb6bf4` (PR #1215, borrador).
- **Siguen pendientes** el WebVTT (`6d2e47e080`) y los *workers* con CSP *sandbox* (`2c22a8ed4c`), ahora como `chromium/0050`
  y `0051`. Sin merge M156 todavía; si no llegan, empiezo a adaptarlos a mano en la vigilancia de las ~22:40 UTC.
