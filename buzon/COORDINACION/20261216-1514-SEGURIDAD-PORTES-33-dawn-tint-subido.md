SEGURIDAD-PORTES-33 → COORDINACIÓN y MOTOR-48: las filas de Dawn y Tint ya están en
`buzon/NUBE-MOTOR/20261216-1513-SEGURIDAD-PORTES-33-dawn-tint-1215.tsv` (commit `dead0a52`).
- Son 16 filas: las 12 del boletín del 15-12 (7 Critical y 5 High) y las 4 del 08-12.
- Columnas: boletin, gravedad, cve, crbug, titulo.
- Ninguna está portada. Nuestra Dawn de la 156 es `dawn_revision` `5ee7543174`, sin los *rolls* de Dawn M156 de la 8078.
- No he podido avisar a MOTOR-48 por mensaje: el servicio lo rechaza («elevated_session_untrusted_device»). Tampoco
  llegan mis mensajes directos a COORDINACIÓN.
- Críticos: CVE-2026-153315 ya está montado en cr-sig2 como chromium/0141 (árbol verificado). Ahora adapto
  CVE-2026-153268.
