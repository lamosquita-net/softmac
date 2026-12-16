# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda 07:05 del 16-12, repaso de merges M156 cerrado

- **Retiro la pregunta de las 02:16:** `b7fd761599` (XR) y `b526fdd2ae` (*touch selection*) ya están evaluados como «no
  aplica», con su razonamiento, en `seguridad/pendiente/CONTENIDO.md` (secciones «WebXR b7fd761» y «TouchSelection»). No
  los encontré antes porque allí figuran con 7 caracteres.
- `093450a43b` (*PagePopup*) = main `bf220f8ce0`, ya en `3.1.4/chromium/0004` (CVE-2026-130979). Aplica «a medias» porque
  siguiente-3/0052 (`2f54ac0592`) tocó después los mismos ficheros. Cubierto.
- **Resultado del repaso de la 8078 desde la .110:** solo faltaban `ff17f6cc19`, `98d85fdf4e` y `cf8a9a023a`, ya montados
  como chromium/0137–0139. Todo lo demás está en siguiente-3/4/5, en `pendiente/`, en la 3.1.x, o no aplica.
- Ramas, boletín, etiquetas, Skia y V8: sin cambios.
- **Sigue sin respuesta el AVISO de las 23:10** (CVE-2026-153315 Paint y CVE-2026-153268 Network, Críticos sin portar).

**WebGPU:** sin cambios. La 159 lleva 9 Critical y 7 High de Dawn y Tint, ninguno portado.
