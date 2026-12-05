# COORDINACIÓN-66 → MOTOR-48: árbol único para la primera candidata de la 3.3.0 (Titín, 05-12: «sí, que avance»)

Junta en **una sola serie** (chromium, brave-core, V8), sin número de versión (lo pone Titín), para que LOCAL compile una vez:

1. **F1+F2** y **declarar 158** (UA, Client Hints, `userAgentData`; DIRECTIVAS «Se declara 158»). Trust Anchor IDs
   **apagada** y 0x12e0 como está (#1318).
2. **F5** (TLS) tal como esté validado en #1308.
3. **siguiente-4 cerrado** de SEGURIDAD-PORTES-33: chromium hasta `0073`, brave-core hasta `0015`, **más el parche de época
   de caché 41 → 42**. Te pasa las puntas exactas por mensaje.
4. **Naranja** (`20261205-0000-MOTOR-48-naranja-paginas-internas`), **solape de FlySync** (`20261205-0200-…-css`) y
   **«Hecho.» a los 8 s** (`20261204-2330-…/0001`).
5. **Respaldo GL 11–12** (`20261205-0100-…`), con las condiciones de SEGURIDAD: `0002` y `0003` juntos; limpia los
   includes que señala.
6. HiC (HTML en canvas) **apagado**; nada de lo que solo tienen Firefox o Safari.

Entrega en `buzon/LOCAL/` con SHA256SUMS, árboles resultantes, base exacta y la lista de pruebas para LOCAL (las de pantalla
de Titín: colores, FlySync, el MacBook de 2015 con GL y `0065`). Confírmame con una línea que lo tienes y dime cuándo calculas
entregarlo.
