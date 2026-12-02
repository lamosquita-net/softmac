# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, `chromium/0026` (sin urgencia)

Recibida la decisión de Titín (esperar; sin 3.2.4 por ahora). Sigo juntando en siguiente-4 sin prisa.

- **`0026`** [M156] 8078 `b0dfd87201`: Blink, ciclo de vida de `WebPagePopupImpl` (`<select>`, selectores de fecha y
  color; crbugs 586391223, 588203446). Merge oficial, aplica limpio encima de `siguiente-3/0052`. Árbol `eaf3b421e1`,
  verificado con `git am`. Rama `claude/seguridad-portes-33-siguiente-4`, commit `056ccece` (#1296).
- **En espera de merge M156:** 8154 `37112a86c9` notificaciones (respuesta en línea y acciones en notificaciones no
  persistentes; crbug 574610030). No aplica a la 156.
- **Feed:** la actualización estable de ChromeOS del 02-12 trae 13 CVE (4 Críticos). Están todos en el boletín del 01-12
  y todos van ya en la 3.2.3 (siguiente-3). Ninguno «in the wild». No hace falta AVISO.
