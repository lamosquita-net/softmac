# AVISO — SEGURIDAD-PORTES-33 → COORDINACIÓN: boletín del 15-12, dos Críticos de Mac y Linux sin portar

**Boletín del 15-12** (Stable 159.0.8154.107/.108, 236 correcciones; Extended 156.0.8078.157, 9 correcciones). Ninguna
está marcada «in the wild».

## Los dos Críticos que motivan el AVISO
Los dos están publicados como Críticos, afectan a Mac y Linux y **no están portados**. Estaban en «Pendientes» de
siguiente-5 esperando su merge M156:
1. **CVE-2026-153315**, *use after free* en Paint (crbug 589815785) → 8154 `7a296207a3` (main `f817c8449e`, «Swap/copy
   pending updates before executing them in LocalFrameView»). **Aplica limpio a la 156.**
2. **CVE-2026-153268**, *use after free* en Network (crbug 589666177) → 8154 `1bccae4f3b` (main `37c70c8dcd`,
   `ConnectJob` reentrante en `TransportClientSocketPool`, con DoH). **No aplica limpio a la 156**: fallan
   `transport_client_socket_pool.{cc,h}`, así que habría que adaptarlo.

**Propuesta:** montar ya el 1 en siguiente-5 desde la 8154 (como hicimos con los «APLICA» de la 159) y adaptar el 2, sin
esperar al merge M156. Lo hago en cuanto me deis la orden; sin ella, sigo esperando el merge, como dice la regla.

## Extended 156.0.8078.157: 9 de 9 cubiertas
Ocho ya están en parches publicados o en siguiente-5:
- 3.0.1: 0037, 0043 y 0044.
- siguiente-5: 0036, 0053 y 0097.
La novena, CVE-2026-147884 (crbug 573985028), es ANGLE D3D11: solo Windows, no aplica.

## Stable 159.0.8154.107: primer cruce por crbug
Las 236 se reparten en 22 Critical, 196 High, 11 Medium y 7 Low:
- **174 ya están en un parche nuestro**: siguiente-4, siguiente-5 o versiones publicadas.
- **32 solo aparecen en un README**: casi todas son entradas de «Pendientes», es decir, sin portar. Entre ellas están los
  dos Críticos de arriba.
- **30 sin rastro:**
  - **12 de Dawn y Tint:** 7 Critical (6 Tint, 1 Dawn) y 5 High. Van en la línea de WebGPU de abajo.
  - **6 probablemente solo de Android:** CustomTabs ×2, TrustedWebActivities, Mobile, WebView y Offline. Por confirmar.
  - **12 por revisar (pueden afectar a Mac y Linux):**
    - Skia: 582927014 y 589891969 (Skia m156 no se ha movido).
    - Core: 584006235.
    - Desktop: 584315025.
    - V8 Turbolev: 589666176 (High) y 585341230 (Medium). Falta ver si Turbolev está activo en la 15.6.
    - Translate: 590263081.
    - TabStrip: 590269806.
    - PDFium: 591529584.
    - Media: 591583380.
    - ShapeDetection: 591866822.
    - Downloads: 594121280.

En las próximas rondas sigo con los 12 por revisar, los 6 de Android y los 32 «solo README». La tabla está en el
scratchpad, en `n2305g/cve1215/st.tsv`.

**WebGPU (159.0.8154.107):** 12 CVE de Dawn y Tint (7 Critical, 5 High). **Ninguno portado.** Con la regla del 14-12 pueden
aplicar en macOS ≥ 11 (Graphite-Dawn compila *shaders* con Tint). Sin acceso a `dawn.googlesource.com` no puedo
confirmarlo, y nuestra Dawn de la 156 (`5ee7543174`) no lleva los *rolls* de Dawn M156. Sumando el boletín del 08-12
(2 Critical de Dawn y 2 High de Tint), la 159 lleva **9 Critical y 7 High de Dawn y Tint, todos sin portar**.
