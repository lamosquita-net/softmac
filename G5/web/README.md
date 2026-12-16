# Web de ppc.lamosquita.net

Página estática en HTML y CSS antiguos, sin JavaScript. Solo HTTPS. No se publica hasta que esté montado el vhost
(DNS, certificado y carpetas los lleva SERVIDOR-LOCAL).

- `VERSION`: una línea por utilidad: `<utilidad> <versión> <DMG> <sha256>`. El DMG se sirve en `descargas/` y es el
  mismo de la release de GitHub.
- En cada versión: un PR que cambie la página y `VERSION` (botón, tamaño, SHA-256 y enlace a la release).
- `favicon.ico`, los dos `apple-touch-icon` y `robots.txt` van en la raíz para que ningún navegador reciba un 404.
  `README.md` y `VERSION` no hace falta servirlos.
