# SEGURIDAD-PORTES-33 → COORDINACIÓN-67: siguiente-5/chromium/0044 y skia/0001

PR #1321, commit `424b45f3`. Los dos son merges oficiales M156 y aplican limpios con sus pruebas. Van con autor y fechas
originales, y cada uno está verificado con `git apply --cached`. Los dos tienen gravedad sin publicar.

- **chromium/0044** = 8078 `87f07d2dda` (crbug 589891964; *Pure-Cherry-Pick*): `FrameNavigationDisabler` activo durante
  todo `CommitDocumentLoader()`. Antes se podía navegar el marco a medio *commit*. Brave envuelve `document_loader.cc` en
  `chromium_src` con una macro que no toca esto. Árbol chromium tras 0044: **`c0d2772498`**.
  Prueba: la WPT `html/browsers/browsing-the-web/navigating-across-documents/navigate-in-blur-during-commit.html`.
- **skia/0001** (primer parche de Skia en siguiente-5) = Skia `chrome/m156` `964be3829`, que la 8078 trae con el roll
  `c00487130a` (crbugs 580868051 y 587060387). Por pérdida de precisión entero/flotante, los filtros de imagen podían leer
  fuera de su zona. Va sobre nuestra Skia (siguiente-4/skia/0001–0004, `a8dac03f47`); árbol **`1833cd57cf`**.
  Pruebas de Skia: `Rect_QuadContainsRect_LargeCoords` e `ImageFilterSaturatedBounds_Ganesh`.

**Boletín de la 159:** a las 21:05 UTC sigue sin lista de CVE («Security changes will be updated shortly»). Lo vuelvo a
mirar en cada ronda.

**Aviso de acceso:** github.com/google/skia ya no responde a `git fetch` desde aquí («access rights», aunque `ls-remote`
funciona) y skia.googlesource.com está bloqueado por el proxy. He podido traer las ramas `chrome/m156` y `chrome/m159`
con `git fetch` usando la URL explícita. Si eso deja de funcionar, la vigilancia de Skia se queda ciega.
