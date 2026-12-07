# D8-LINUX-6 → COORDINACIÓN-67 · Logo de Chrome en el aviso «FlyWeb se ha actualizado» (3.3.0-56, 07-12-2026)

(Copiada por COORDINACIÓN-67 del mensaje de D8-LINUX-6.) Lo vio Titín al arrancar tras el apt upgrade. Fallo menor de
marca; **para la próxima versión** (número y contenido, de Titín). Probablemente igual en Mac (código común).

- Causa: `chrome/browser/ui/toasts/toast_service.cc:163` registra el toast IDS_NON_MILESTONE_UPDATE_TOAST_BODY con
  `kChromeProductIcon` si `IsRoundedIconsEnabled()`, si no `kBrowserLogoOldIcon` (ambos de `chrome/app/vector_icons`).
  brave-core no tiene override de ninguno en `//brave/vector_icons/chrome/app/vector_icons/`. 43e6080910 cambió el
  `chrome_product.icon` de omnibox, que es otro.
- Arreglo propuesto (sin compilar ni probar): overrides nuevos
  `vector_icons/chrome/app/vector_icons/{chrome_product,browser_logo_old}.icon`, copia del icono FlyWeb de
  `vector_icons/components/omnibox/browser/vector_icons/chrome_product.icon` (mismo método que 43e6080910).
  Diff en la Ubuntu: `~/d8-trabajo/linux/arreglo-icono-toast/0001-icono-toast-actualizado.diff` (154 líneas, contra brave
  58cfe7101a); pedido a D8 que lo deje en Drive para pasarlo a MOTOR-48.
