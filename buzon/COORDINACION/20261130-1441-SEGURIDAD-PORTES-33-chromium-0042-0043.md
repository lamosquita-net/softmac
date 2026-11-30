# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: chromium/0042 (CSS, M156) y 0043 (navegación, M159) en siguiente-3

30-11-2026, 14:41 UTC. **No urgente:** sin gravedad publicada.

- **`chromium/0042`** = merge M156 **`ce6daa6d6a`** de la 8078 (bug 588924709; main `ef49c6daa9`), tal cual.
  Renderer: `cross-fade()` modificaba su lista de clientes mientras la recorría al fallar la imagen de debajo
  (por ejemplo, con `window.stop()`); ahora recorre una copia.
- **`chromium/0043`** = merge M159 **`b800c14e9d`** de la 8154 (bug 584025998; main `55f0d19876`). Proceso del
  navegador: un renderer comprometido podía empezar una navegación a través de un `RenderFrameHost` especulativo;
  ahora se ignora el evento además de matar el renderer (interruptor activado por defecto). Diff de main (la réplica
  aún no servía el *cherry-pick*); aplica con desplazamientos. El parche de Brave de `render_frame_host_impl.cc` sigue
  aplicando. Aún sin merge a la 8078.
- Árboles de chromium: `0042` `471ba78d9a`, **`0043` `f11d394058`**. Comprobados con `git am`. Aplican a Mac.
  Commit `85a91b21` (PR #1215, borrador). Pruebas para LOCAL en sus secciones del README.
- **Revisados sin portar:** 8154 `f6211dc2ad` (DomStorage, acepta identificadores de sesión en mayúsculas; funcional,
  complemento de `3.1.5/chromium/0014`; un perfil de FlyWeb no puede tenerlos) y `2b127d47e4` (revert de UIA, solo
  Windows).
