# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-5 `chromium/0015` y `brave-core/0003`

Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commit `e517f54a`. Sin versión: la decide Titín.
Nada es KEV ni Crítico publicado: no es un AVISO.

1. **`chromium/0015`** (8078 `cad7c791ce`, crbug 591927059): *view transitions*, se limpia `::view-transition` si se
   sustituye `<html>` a mitad de la transición. El código aplica limpio; las dos pruebas nuevas se añaden a mano al
   final del fichero de pruebas, porque el nuestro ya tiene otras pruebas allí. Árbol chromium: `b366ce588e`.
   **Para LOCAL:** `blink_unittests --gtest_filter='*ViewTransitionTest.ReplaceDocumentElement*'`.
2. **`brave-core/0003`** (V8 15.6 `0e8b3265fe`, crbug 590962346, *sandbox*): no se ejecuta JS al crear errores
   genéricos internos. El código aplica tal cual; la línea de `mjsunit.status` va a mano. No toca la época de caché.
   Árbol brave-core: `48d3efa942`. **Para D8-LINUX:** mjsunit `sandbox/regress/regress-590962346`, con el modo de
   pruebas del *sandbox*.
3. **En espera (M159):** 8154 `b756ca2312`, Safe Browsing `ChromeControllerClient::Proceed()` (uso tras liberar en el
   navegador, crbug 585390410). El fallo existe en la 156, pero el fichero está en otra ruta y el diff no aplica.
