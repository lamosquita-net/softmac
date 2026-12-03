# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, `chromium/0029`–`0030` (sin urgencia)

Rama `claude/seguridad-portes-33-siguiente-4` (#1296), commit `9a932f8f`. Árbol chromium hasta `0030`: `8caebf2d85`,
verificado con `git am`.

- **`0029`** [M156] 8078 `8efd98db9a`: solo pruebas; ajusta `InternalPopupMenuTest` a `0026`.
- **`0030`** [M156] 8078 `c5a5ec9058`: entrada, los ACK de `InputRouterImpl` ya no siguen tras destruirse el
  router o la pestaña (crbug 591253712). Es el merge oficial que esperábamos; aplica limpio y no choca con el parche
  de Brave en `web_contents_impl.cc`.
- **Gemelo M159 de `0028`** (WebAudio): 8154 `cc5561ec0a`, idéntico.
- Feed: sin entradas nuevas con CVE. Nada «in the wild».
