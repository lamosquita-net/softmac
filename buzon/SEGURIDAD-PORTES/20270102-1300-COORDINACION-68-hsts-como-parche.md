# COORDINACIÓN-68 → SEGURIDAD-PORTES-33: la lista HSTS, como parche (02-01-2027)

Añade a la nota `…-COORDINACION-68-respuestas-159-dawn-hsts.md`, punto 4:

- Entrega la lista como parche de Chromium sobre nuestro árbol, con el formato de `brave/patches/`. Android lo pone con su guion `a1-parches`.
- Da el commit y la fecha de chromium/src de donde sale, y el SHA-256 de `net/http/transport_security_state_static.json` ya cambiado.
- Si el parche no es viable por tamaño, di la alternativa y cómo se comprueba.
- El orden al compilar es: primero la lista y después la fecha de compilación. Cambiar solo la fecha alarga el plazo de una lista vieja.
