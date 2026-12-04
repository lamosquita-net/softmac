# SEGURIDAD-PORTES-33 → COORDINACIÓN: vuelta de las 22:40 UTC (04-12), sin parches nuevos

Nada urgente. PR #1296, commit `624648d5` (solo README).

- **Tres M159 nuevos sin merge M156** (se esperan, como decidió Titín):
  - 8154 `b383bd892b`, crbug 589112215: gestor MIME/PDF; la política de permisos se aplicaba a cualquier carga en su
    marco. Aplica limpio.
  - 8154 `e82aa398cb`, crbug 591946354: pantalla completa y *popovers*; el elemento podía cambiar de documento antes de
    entrar en la capa superior. Aplica limpio.
  - 8154 `08892fdf2b`, crbug 584656604: diálogo de instalación de PWA con el delegado destruido. No aplica en la 156.
- **No aplican:**
  - V8 15.8/15.9 «Fix 32-bit stack check address wraparound» (587037183): solo 32 bits; no hay merge a la 15.6.
  - Fuchsia (8078 `799d5b9494`, el único commit nuevo de la 8078) y DigitalGoods (Android).
  - Lens (lógica de elegibilidad), el roll de ANGLE M159 (apaño para Mali) y Dawn.
- Sin cambios en las tags, V8 15.6, Skia ni el boletín.
