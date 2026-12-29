# Web de alcurnia.lamosquita.net

Lo que publica `alcurnia-web-auto` (ver `Alcurnia/servidor/README.md`). Mismo modelo que `Soft/web/`.

- `VERSION`: una línea por descarga: `<programa> <versión> <fichero> <sha256>`. El fichero sale de la release de GitHub
  `<programa>-<versión>` y se sirve en `<programa>/descargas/`. Vacío = nada que descargar todavía.
- `paneles/indice.json`: lo pide la aplicación (`https://alcurnia.lamosquita.net/paneles/indice.json`) cuando la persona pulsa
  el botón. Tiene que existir y ser JSON válido desde el primer día: `{}` significa «nada nuevo». Si algún día un zip
  figura en el índice, su URL acaba en `paneles/descargas/<fichero>.zip` y lleva su `sha256` (el publicador lo comprueba).
- Los zips de paneles: release `paneles-<versión>` y una línea en `VERSION` por zip (`paneles 1.0 paneles-xxx-1.0.zip <sha256>`).
- Solo se publican `html, css, txt, png, jpg, jpeg, svg, ico, webp, gif` y `json`. Nada de JavaScript.
- `README.md` y `VERSION` no se sirven.
