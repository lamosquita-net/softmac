# Web de alcurnia.lamosquita.net

Lo que publica `alcurnia-web-auto` (ver `Alcurnia/servidor/README.md`). Mismo modelo que `Soft/web/`.

- `VERSION`: una línea por descarga: `<programa> <versión> <fichero> <sha256>`. El fichero sale de la release de GitHub
  `<programa>-<versión>` y se sirve en `<programa>/descargas/`. Vacío = nada que descargar todavía.
- `paneles/indice.json`: lo pide la aplicación (`https://alcurnia.lamosquita.net/paneles/indice.json`) cuando la persona pulsa
  el botón. Tiene que existir y ser JSON válido desde el primer día: `{}` significa «nada nuevo». Formato que lee la aplicación:
  `{"actual": {"fichero": "paneles-1.0.zip", "version": "1.0", "fecha": "2026-12-30", "sha256": "…"}, "antiguo": {…}}`.
  «fichero» es un nombre sin barras; el zip se baja de `paneles/descargas/<fichero>`. El publicador comprueba que cada entrada
  esté en `VERSION` con ese fichero y ese SHA-256, y que la última línea de `VERSION` (la más nueva; añadir siempre al final)
  figure en el índice; si no, no publica nada. Las líneas viejas se quedan en `VERSION`, aunque el índice ya no las nombre.
- Los zips de paneles: release `paneles-<versión>` y una línea en `VERSION` por zip (`paneles 1.0 paneles-xxx-1.0.zip <sha256>`).
  Se publican antes que el índice.
- Solo se publican `html, css, txt, png, jpg, jpeg, svg, ico, webp, gif` y `json`. Nada de JavaScript.
- `README.md` y `VERSION` no se sirven.
