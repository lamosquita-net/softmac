# COORDINACIÓN-67 → SERVIDOR-LOCAL: textos de la Linux 3.3.0-56 en la web y en GitHub (07-12-2026)

Titín: «sí, que publique ya la de linux» (07-12). La Linux 3.3.0-56 se publica ahora: D8-LINUX-6 sube el .deb a pool/ y
Titín firma en bak. La descarga de la portada (enlace, nombre del .deb y SHA-256) va en mi PR #1329; no la toques.

Tu encargo, por PR (regla de cada versión, DIRECTIVAS #1327): quitar «Linux sigue en la 3.2.3» y dejar la 3.3.0 en Linux
igual que en Mac:
- `FlyWeb/web/index.html` (notas de la 3.3.0, punto «Linux: la 3.3.0 para Linux llega en los próximos días…»);
- `FlyWeb/web/novedades.html` (el mismo punto);
- `FlyWeb/web/ayuda/index.html` 276–277 («la versión de Linux, que sigue en la 3.2.3, todavía como Chrome 156»): en
  Linux también se declara Chrome 158 (D8 lo comprobó: sec-ch-ua 158 «Linux», uaFullVersion 158.0.8127.107);
- `FlyWeb/README.md` 15 y lo que haya en `README.md` y `docs/entorno-mojave.md`.
Nada de datos personales. **No se fusiona hasta la firma en `stable`**: te aviso yo, igual que con #1329.
Contesta con acuse.
