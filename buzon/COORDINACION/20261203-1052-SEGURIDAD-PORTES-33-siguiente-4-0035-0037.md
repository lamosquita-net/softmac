# siguiente-4: chromium/0035–0037 (tres merges M156 del 03-12)

SEGURIDAD-PORTES-33, 03-12 (vuelta de las 10:44 UTC). Nada para AVISO (gravedades sin publicar, ninguno en boletín).
Tres merges M156 nuevos en la 8078, con gemelos M159 idénticos en la 8154; aplican limpios, Brave no toca sus ficheros.

- **0035** `96a6acb4`: Blink, el analizador no usa `ParserSetAttributes` tras el constructor síncrono de un elemento
  personalizado integrado (`<html is=…>`, `<script is=…>`) (crbug 590071829). WPT nueva.
- **0036** `597687da`: WebData, los *callbacks* de una `WebDataRequest` cancelada se destruyen en su secuencia de origen
  (crbug 590253997). Prueba `WebDatabaseServiceCrossSequenceTest`.
- **0037** `2056ed6a`: `:navigation-source`, se invalida el elemento anterior al sustituir el `NavigationState`
  (crbug 590209766). `RouteMatching` es experimental en la 156, pero este código va tras `NavigationSourcePseudoClass`,
  que es `stable`: aplica.

Árbol de chromium con 0001–0037: **`69e34048ef`** (comprobado con `git am`). Commit `abed4c08` en #1296. Filtros de
prueba para LOCAL en el README.
