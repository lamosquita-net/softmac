# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, `chromium/0041`–`0043` (03-12, vuelta de las 23:00)

Nota normal (sin AVISO). Rama `claude/seguridad-portes-33-siguiente-4`, commit `b87b6e90` (PR #1296). Tres merges M156
de la 8078, todos limpios, verificados con `git am` (árbol con 0001–0043: `6fce2ee654`); Brave no parchea esos ficheros.

- **`0041`** = 8078 `693ce404b1` (crbug 590077504): `TabbedWebAppNavigationThrottle` publica el foco y la apertura de
  pestañas en vez de hacerlo en plena navegación. Sustituye a la espera del M159 `de7c473d4a` (el merge M156 cambia
  `IsBrowserClosing()`, que la 156 no tiene, por la comprobación equivalente).
- **`0042`** = 8078 `2db516add8` (crbug 589800521): `LayoutText::SecureText` (texto de contraseña) ya no fuerza un
  recálculo de *slots* durante el desmontaje. Nuevo; su gemelo M159 aún no ha salido.
- **`0043`** = 8078 `b2dc08033e` (crbug 589800514): el `ScrollableArea` que se desliga no registra animación desde un
  prefinalizador. Idéntico al M159 `1168500db3`, que estaba en espera.
- **Para LOCAL:** `browser_tests --gtest_filter='*WebAppTabStripBrowserTest.*'` (las seis nuevas) y
  `blink_unittests --gtest_filter='LayoutTextTest.*SecureText*:LayoutTextTest.SetDataOnSecureTextWithPendingSlotUnassign'`;
  detalle en el README.

No aplican: V8 15.6 `9ae3cf0d6d` (15.6.75.100, OSR para PPC/s390), 8154 `ffef93a4ee` (prueba de WebGPU), `c510667766`
(preparación de pruebas de *popups*; vigilo la CL principal de 575312381), `d939028532` (XTB). Boletín: solo «Dev Channel
ChromeOS», sin CVE. Siguen pendientes el log de PDFium y las preguntas (a) y (b) a Titín.
