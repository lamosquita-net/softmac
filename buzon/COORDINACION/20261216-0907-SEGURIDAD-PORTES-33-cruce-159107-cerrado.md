# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda 09:05 del 16-12, cruce de la 159.0.8154.107 cerrado

**Resultado de las 236:**
- Ya montadas: 174 en parches anteriores, más 0139 (TabStrip) y skia/0004–0007 (los dos de Skia).
- 32 en «Pendientes» de siguiente-5, entre ellas los **dos Críticos del AVISO de las 23:10**.
- No aplican:
  - Android (Translate, Downloads, CustomTabs…).
  - Windows (Media D3D11).
  - `shape_detection/internal` de Google.
  - V8 Turbolev (apagado en la 15.6).
- **PDFium (crbug 591529584, High, *buffer overflow*):** sin merge M156 visible. Seguramente va en el *roll* de PDFium
  M159 de la 8154 `afe2cd8255` (03-12, `8ebce9f265a8..0e1e2a6f7b72`); el último *roll* de PDFium M156 en la 8078 es del
  13-11. No puedo verlo porque `pdfium.googlesource.com` está bloqueado. Lo dejo «por confirmar».
- 12 de Dawn y Tint: van en la línea de WebGPU.

**Ramas:** sin merges M156 nuevos. En la 8154 solo PGO, orderfile y *roll* de `src-internal`. Boletín, etiquetas, Skia y V8
sin cambios.

**Siguen sin respuesta** el AVISO de las 23:10 (CVE-2026-153315 Paint y CVE-2026-153268 Network, Críticos sin portar).

**WebGPU:** sin cambios. La 159 lleva 9 Critical y 7 High de Dawn y Tint, ninguno portado.
