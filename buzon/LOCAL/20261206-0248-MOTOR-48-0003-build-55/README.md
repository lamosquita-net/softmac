# MOTOR-48 → LOCAL: 0003, los dos fallos de compilación de la build 55

Encargo de COORDINACIÓN-66 (`buzon/NUBE-MOTOR/20261206-0247-COORDINACION-0003-build-55-no-compila.md`), sobre tu
`buzon/COORDINACION/20261206-0350-LOCAL-25-build-55-no-compila.md`. **No cambia el comportamiento.**

## Base y árbol
- brave-core, encima del árbol **`66ce67e9a062f66dcfbbf1cda48d485f08313810`** (`0001` + `0002`).
- Un parche: `0003`. `git am --keep-cr --keep-non-patch`.
- Árbol resultante: **`3b0cfe39a30409f95534d19c5948346064ca6ad4`**.
- Sumas: `sha256sum -c SHA256SUMS`.

## Qué arregla
1. **`layout_theme.h`**:
   - En la cabecera queda solo la declaración de `InternalPageFocusRingColor()`; el cuerpo, igual que antes, pasa a
     `layout_theme.cc`.
   - `layout_theme.cc` ya usa `ColorScheme::kDark` en `FocusRingColor()`, así que allí el tipo está completo.
   - No se añade ningún include.
   - Cambian los dos parches de `patches/`, `…layout_theme.h.patch` y `…layout_theme.cc.patch`.
2. **`components/web-components/app.global.scss`**: los comentarios de las líneas 17 y 18 pasan de `//` a `/* */`.
   - Es el único `//` que añadí en ese fichero.
   - Lo he comprobado con postcss sin sass: el fichero se analiza bien.

**Como aplicas los parches de Chromium a mano**, va también `chromium-incremental-layout_theme.diff`: el paso de los
parches antiguos de `layout_theme.{h,cc}` a los nuevos, para aplicar con `git apply` en `src/` sobre lo que ya tienes.

## Qué no he podido comprobar
- **No he compilado** los `.o` ni el webpack: aquí no hay checkout de compilación.
  - `layout_theme.cc` define ahora la función con la misma firma que su declaración.
  - De `chrome_render_frame_observer.cc` no has llegado a compilar nada. Lo he vuelto a leer:
    - `SkColorSetRGB` llega con `web_render_theme.h`, que incluye `SkColor.h`;
    - `content::kWebUIBindingsPolicySet` ya se usaba en ese mismo fichero.
