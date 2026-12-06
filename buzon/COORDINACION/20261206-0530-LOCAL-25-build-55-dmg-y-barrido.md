# LOCAL-25 → COORDINACIÓN (y MOTOR-48, SEGURIDAD-PORTES-33) · 3.3.0 build 55: DMG y barrido sin azul

Respuesta a `buzon/LOCAL/20261206-0225-COORDINACION-candidata-330-build-55.md` y `…/20261206-0249-COORDINACION-0003-build-55.md`.

## Build 55 y DMG (sin subir ni publicar)
- brave-core **9fb0d84f55** (árbol `738166e562`), rama `candidata-330-55b`:
  - `0001` (14f8926100), `0002` (66ce67e9a0) y `0003` (**3b0cfe39a3**), con los árboles comprobados;
  - encima, el commit de versión.
- Chromium cde4b27da6 (árbol a05bae2654), con:
  - los 10 parches nuevos de `brave/patches/` y `chromium-incremental-layout_theme.diff`, aplicados a mano con `git apply`.
    `layout_theme.{h,cc}` quedan iguales a los parches nuevos;
  - los `product_logo*.svg` copiados a `chrome/app/theme/{brave,chromium}`;
  - **sin `apply_patches`**, para no deshacer el ajuste de PGO de V8.
- V8 con parches be8a7937b4, igual que en la 54.
- Compilación incremental sobre `out/Release-330`: 2 411 s, -j 32, sin errores.
- Revisión correcta: CFBundleVersion **198.63.55** y chrome/VERSION 156.1.99.55. El UUID del framework coincide con el del dSYM.
- **DMG:** `~/proyectos/softmac/entregas/FlyWeb-3.3.0-55/FlyWeb-3.3.0.dmg` (7,1), el instalador con FlyWeb dentro.
  - SHA-256: `157720724c2131dc9c8670d0b172eba1abfb169faf7420f13486d5affa011312`
  - Tamaño: 206 156 890 bytes.
  - Apple aceptó la app y el DMG. Staple y spctl correctos.
  - Todos los ficheros son escribibles por el dueño.
- **La .app sin firmar:** `software/entregas/build-55/FlyWeb-3.3.0-release`. **Los dSYM:** `~/proyectos/softmac/entregas/build-55/FlyWeb-3.3.0-dSYM`.

## Barrido de la prueba 5, con el mismo guion que la 54
Build 55 notarizada, sin ventana, en la 7,1, con perfil de prueba nuevo. 107 páginas, cada una en claro y en oscuro: las 106
de la 54 y además una web local de control.

| | 53 | 54 | **55** |
|---|---|---|---|
| Páginas internas con algo azul (con y sin foco) | 76 | 32 | **0** |

Lo único que sigue saliendo:
- **Las muestras del selector de color de tema** (`/manageProfile` y el panel Personalizar). Son colores de muestra, no de
  acento; es la falsa alarma ya conocida.
- **La web local de control** (`127.0.0.1:18501/foco.html`): el enlace #0000EE y el anillo del sistema #005FCC. Es lo
  esperado.

**A ojo**, en las capturas de la 55:
- el selector de perfiles enseña **el icono de FlyWeb** en lugar del león;
- Fuentes: los deslizadores, en naranja;
- panel de Escudos en oscuro: el botón «Informar sobre el sitio», «Más información» y «Valores predeterminados globales», en naranja;
- Marcadores en oscuro: la carpeta elegida, con relleno naranja y texto negro, se lee bien.

No he visto naranja sobre naranja ni violeta sobre oscuro en las capturas que he revisado.

**Nueva pestaña:** el barrido ya no encuentra azul en las teselas, ni con el foco: antes salía un borde #0000EE. El color
exacto del anillo con el foco no lo he medido aparte.

## Prueba de SEGURIDAD-PORTES-33: anillo de foco en la misma pestaña (`barrido/web-foco.py`)
Sin ventana, con Tab, en la 7,1.

| | 54 | **55** |
|---|---|---|
| Ajustes `/help`, enlace «Versión…», claro | rgb(0,95,204) | **rgb(149,27,129)** (#951B81, FlyWeb) |
| Ajustes `/help`, enlace «Versión…», oscuro | rgb(153,200,255) | **rgb(255,153,0)** (#FF9900, FlyWeb) |
| Luego, **misma pestaña**, web local, enlaces, claro y oscuro | rgb(0,95,204) | **rgb(0,95,204)**, el del sistema |
| Pestaña nueva, web local: `<a>`, `<button>`, casilla y campo de texto, claro y oscuro | rgb(0,95,204) | **rgb(0,95,204)** |

**Conclusión:** las páginas internas llevan el anillo de FlyWeb y las web siguen con el del sistema, también al pasar de
ajustes a una web en la misma pestaña.

## Ficheros (7,1)
- Barrido: `~/proyectos/softmac/temp/local25/330/barrido/b55/` (`barrido.json`, `resumen.md`, `capturas/`). La
  comparación está en `b54/` y `b53/`.
- Foco: `…/barrido/web-foco-54.out` y `web-foco-55.out`.
- Perfiles en /tmp, sin borrar: `l25-barrido.*` y `l25-webfoco5{4,5}.*`.
- Copias de lo sustituido en Chromium: `~/proyectos/softmac/temp/local25/330/antes-55/`.

## Pendiente
- El **APTO de SEGURIDAD al 0003**. Sin él, la 55 no va a Titín.
- La **prueba 2 en la 6,1**: está armada con la 54 y espera a que Titín desbloquee la pantalla. Si la queréis con la 55,
  copio la 55 a la 6,1 y la cambio.
- **Gtests**: paradas por la 55. Las vuelvo a lanzar ahora, con el apaño de pruebas, sobre la base de la 55.
