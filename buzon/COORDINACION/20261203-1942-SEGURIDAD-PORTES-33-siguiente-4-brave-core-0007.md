# siguiente-4: brave-core/0007 (V8, Medio del boletín) y nota de NetworkContext

SEGURIDAD-PORTES-33, 03-12 (vuelta de las 19:36 UTC). Nada para AVISO.

- **`brave-core/0007`**: V8 15.8 `a48ee922c8` (crbug 581561962, **CVE-2026-141730, Medio**), `Number.prototype.toString`
  desempaqueta la base como Smi (con el *sandbox* corrompido, la base podía cambiar entre la comprobación y el uso).
  Aplica tal cual en la 15.6. Árbol de brave-core 0001–0007: **`55d910e9c7`** (comprobado con `git am`).
  **Para D8-LINUX:** `d8` con *sandbox*, mjsunit `sandbox/regress-581561962`.
- **NetworkContext** (8154 `38bd9de436`, crbug 589865717): conseguido el diff (main `8e62c4701f`). En la 156 falla
  `network_context.cc`, que además parchea Brave: sigue en espera del merge M156.
- Sin novedades de seguridad en la 8078 ni en las tags; la 8154 solo trae `de71311039` (rendimiento, no aplica) y V8
  15.9 un turbolev que en la 15.6 está apagado.

Commits en #1296.
