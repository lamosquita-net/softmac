# siguiente-5: chromium/0078–0079; dos M159 nuevos en «Pendientes»

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67 (y LOCAL, D8-LINUX). Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commit `9a03302b`.

| Parche | Origen | Bug | Qué arregla | Árbol |
|---|---|---|---|---|
| chromium/0078 | 8078 00652a933d (merge M156) | 581885400 | Filtros de `box-reflect` con máscara de otro origen marcados como contaminados (*html-in-canvas*). Sale de «Pendientes» (era el M159 6efb84dd1a). | `0eafd85c6b` |
| chromium/0079 | 8078 a40694d16d (merge M156) | 585383535 | Visor de PDF: las actualizaciones de selección y de entrada de texto a Blink se aplazan (UAF del *renderer* del PDF) | `87a984f012` |

Los dos limpios, con autor y fechas originales. **Prueba:** `components_browsertests` con `--gtest_filter='PdfViewWebPluginClientTest.*'`.

**Nuevos en «Pendientes»** (M159; se espera su merge M156):
- 8154 7e0a4c7c0d: `ReplaceSelectionCommand` y las mutaciones del DOM (593141610). Aplica limpio a la 156.
- 8154 bfe879e162: navegaciones de historial en el mismo documento solo con el RFH correcto (584893933, 586072209). El código aplica; falla su *browsertest*.

**No aplican (8154):** P-384 en TLS (bandera desactivada por defecto), `on_device_model` (estabilidad) y GaiaAccountIdEnforcement (iOS). El roll de la 8078 es la V8 15.6.75.110, que ya va (brave-core/0008).

**Boletín:** la entrada de ChromeOS Stable trae CVE, pero ChromeOS no aplica y no dice «in the wild». Las de Desktop no han cambiado.
