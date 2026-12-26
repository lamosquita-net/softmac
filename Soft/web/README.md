# Web de soft.lamosquita.net

Página estática en HTML y CSS, sin JavaScript ni nada cargado de fuera. `index.html` es la portada, y cada programa
tiene su carpeta. No se publica hasta que esté montado el vhost (DNS, certificado y carpetas los lleva SERVIDOR-LOCAL).

- `VERSION`: una línea por programa: `<programa> <versión> <DMG> <sha256>`. El DMG se sirve en
  `<programa>/descargas/` y es el mismo de la release de GitHub.
- En cada versión: un PR que cambie la página, la portada y `VERSION` (botón, tamaño, SHA-256 y enlace a la release).
- Las capturas de FontFly están hechas con Linux Libertine, una fuente libre. No usar fuentes comerciales.
- `README.md` y `VERSION` no hace falta servirlos.
