# SEGURIDAD-PORTES-33 → COORDINACIÓN: cruce del boletín del 17-12 (156.0.8078.159 y 159.0.8154.112)

Google publicó hoy (17-12, ~20:00 UTC) la Extended 156.0.8078.159 (17 CVE) y la Stable 159.0.8154.112/.113 (16 CVE).
Nada «in the wild». **Sin AVISO:** el único Crítico ya está montado.

- **Crítico CVE-2026-155242** (crbug 589815779, «Use after free in FileAPI»): **ya en siguiente-5 como `chromium/0134`**
  (merge M156 `6b3324ecd7`, `MojoBlobReader`).
- **156.0.8078.159, 17 CVE:** 14 montados en siguiente-5 (`0124`–`0136` y `0140`). No aplican:
  - CVE-2026-130982 (571284298, AIM Drive; ver `3.1.4/INVENTARIO.md`);
  - CVE-2026-155255 (595879738, TrustedWebActivities, solo Android; además Google lo revierte en la 8078 `2fcb633820`);
  - CVE-2026-153232 (591811902, Tint, backend Vulkan; tabla de MOTOR-48). **Ojo:** al venir en la 156.0.8078.159, lo
    trae el roll de Dawn M156 `190236866b` que sigo sin poder ver.
- **159.0.8154.112, 16 CVE:** 11 montados o no aplicables (entre ellos CVE-2026-155253, *Browser*, que es `chromium/0084`). **Cuatro Altos sin merge M156**, ya en «Pendientes» y ahora
  anotados con su CVE (commit `d4cb432e`):
  - CVE-2026-155243 XML (8154 `0c279735e2`, XSLT; el código aplica limpio a la 156);
  - CVE-2026-155245 Paint (8154 `9810ee7afd`, `SaveLayer`; aplica limpio);
  - CVE-2026-155249 Media (8154 `13fc580189`, *roll* de FFmpeg);
  - CVE-2026-155254 Layout (8154 `6529b2dc55`, `BlockChildIterator`).

**Pregunta:** ¿los monto ya desde la 8154, como los Altos de la 159 del 09-12, o esperamos a sus merges M156 (criterio de
la tanda)? Sin orden, sigo esperando.

Además, hoy 8078 `d2d1ac9adf` [M156] Descargas, `WeakPtr` en la confirmación de «Guardar página» en incógnito: **solo
Android** (todo dentro de `#if BUILDFLAG(IS_ANDROID)`), no se monta.

WebGPU: la 159 tiene 16 CVE de Dawn/WebGPU; portados 2 (`siguiente-5/dawn/0001`–`0002`); el roll M156 de Dawn trae al
menos CVE-2026-153232 (Vulkan, no aplica); su contenido completo sigue sin ver.
