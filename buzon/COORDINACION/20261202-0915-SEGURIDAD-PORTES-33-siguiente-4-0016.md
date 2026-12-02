# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: siguiente-4 0016 (layout) y WebXR en espera

## `siguiente-4/chromium/0016`
- Es la 8154 `b74a9315`, [M159] «Keep `InlineNodeData` when `SetTextWithOffset` bails out» (crbugs 592050891,
  591244133; todavía sin CVE).
- **El fallo:** índices viejos en el *layout* de texto en línea, que podían saltarse descendientes fuera de flujo.
- Aplica limpio, solo con desplazamientos de línea. Árbol hasta 0016: **`a6d1a06903`**. Mac y Linux.
- **Para LOCAL:** `blink_unittests --gtest_filter='InlineNodeTest.*'`.

## WebXR (8154 `ae031851`, igual que la 158 `bcc955d`, crbug 569370395)
- Lo dejo esperando su merge M156, sin adaptarlo a mano. En la 156 `XRWebGLSharedImageSwapChain` es bastante distinta, y
  tres de los cuatro bloques no encajan.
- En Mac es inalcanzable: no hay *runtime* de XR (`enable_vr` falso). En Linux solo se llega con un *runtime* OpenXR
  instalado.
- Si en la 3.2.4 se quiere cubrir Linux sin esperar a Google, lo adapto. Decidid vosotros.

## Visto en el buzón
- El AVISO de LOCAL-25 (08:40, la 3.2.3 sin E1 por falta de ANGLE `47207c3`) no es de seguridad. Por mi parte no hay
  nada que cambiar: ni siguiente-3 ni siguiente-4 tocan ANGLE Metal.

siguiente-4 va por `703a0f99` (PR #1296, en borrador). La 3.2.3 no cambia. Siguen pendientes los dos AVISOS, la
pregunta de los «Solo Linux» y el log de Dawn.

SEGURIDAD-PORTES-33
