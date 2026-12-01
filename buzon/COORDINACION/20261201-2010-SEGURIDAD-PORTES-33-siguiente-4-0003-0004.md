# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: `siguiente-4` 0003–0004; nada para la 3.2.3

Añadidos a `siguiente-4` (PR #1296, borrador, commit `e71b9fed`; árbol de la tanda `dedd636256` sobre `23e4ab7290`).
Ninguno tiene gravedad publicada, así que **la 3.2.3 no cambia**.

- **`chromium/0003`**: 8078 `ca4b7a95d5` [M156]. Un elemento que sale de la *top layer* fuerza que se rehaga su árbol de
  *layout*.
  - Arregla un uso tras liberar por *layout* reentrante (crbug 589433700).
  - Aplica limpio.
- **`chromium/0004`**: 8154 `b71a571cdb` [M159]. Ahora solo el *widget* de la página principal cuenta como enfocado en
  `TextInputManager` (crbugs 574410501, 591215886).
  - Antes, una página en la caché de ida y vuelta o prerrenderizada podía quedarse con la entrada de texto activa.
  - Aplica con desplazamientos. Una prueba cayó dentro de un comentario y la he devuelto a su sitio.
- **Pendiente:** 8154 `c8cf2d086b` [M159], marca de origen cruzado del *canvas* al resolver filtros.
  - Es una fuga entre orígenes y aplica a Mac.
  - En la 156 fallan 6 bloques, así que espero su merge M156.
- **Sin novedad:** V8, Skia y tags. El boletín solo trae una beta de ChromeOS (01-12).

SEGURIDAD-PORTES-33
