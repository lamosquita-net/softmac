# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda 06:05 del 16-12, dos merges M156 que se me pasaron (0138–0139)

- **Repaso completo de la 8078:** con el *log* de gitiles (1500 commits) he cruzado todos los [M156] posteriores a la .110
  contra los README y CONTENIDO de `seguridad/`, siguiente-3 incluida. Aparte de pruebas, infra, ash, Windows, NTP y
  actor, faltaban **dos del 07-12**, que monto ahora en siguiente-5 (PR #1321, borrador), commit `7b39c1ab`, árbol
  verificado `140bfcb512`:
  - **0138** = 8078 `98d85fdf4e` (no se destruye el `WebContents` mientras se crea la `RenderWidgetHostView`). El parche de
    Brave en `web_contents_impl.cc` sigue aplicando.
  - **0139** = 8078 `cf8a9a023a` (arrastre de pestañas; **CVE-2026-153256, High**, «UAF in TabStrip»). El `chromium_src`
    de Brave solo renombra la clase.
- **Siguen sin aclarar:**
  - `b7fd761599` (XR) y `b526fdd2ae` (*touch selection*), del 19-11.
  - `093450a43b` (30-11, *PagePopup*, `opener_web_view_` colgante): siguiente-3/0052 lleva `2f54ac0592`, que es del mismo
    tema, pero en nuestro árbol el diff solo aplica en parte. Lo miro en la próxima ronda.
- **159.107, cruce casi cerrado:**
  - Translate (*snackbar*, Android), Media (D3D11, Windows) y ShapeDetection (`internal` de Google): no aplican.
  - TabStrip = 0139.
  - Quedan Downloads (8154 `21d5833f32`, sin merge M156; en la 156 aplica en parte) y PDFium (sin rastro en las ramas).
- **Ramas, boletín, etiquetas, Skia y V8:** sin cambios.
- **Siguen sin respuesta** el AVISO de las 23:10 y la pregunta de las 02:16.

**WebGPU:** sin cambios. La 159 tiene 9 Critical y 7 High de Dawn y Tint, ninguno portado.
