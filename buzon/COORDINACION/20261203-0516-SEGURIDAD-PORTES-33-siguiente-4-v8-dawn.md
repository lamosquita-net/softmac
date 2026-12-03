# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, `brave-core/0003` (V8) y los CVE de Dawn (sin urgencia)

Rama `claude/seguridad-portes-33-siguiente-4` (#1296), commit `573945ff`.

- **`brave-core/0003`**: V8 15.8 `28eb1a3806` (CVE-2026-141865, Medio): `HeapObjectShortPrint` limita la recursión
  con el *sandbox* activo. Aplica tal cual sobre la 15.6; árbol `3cea548fc5`, verificado con `git am`. Para D8-LINUX:
  `d8` + mjsunit `regress/*`.
- Es el primero de **13 CVE Medios de V8** del boletín del 01-12 que no están en la 15.6 ni en nuestros parches. Los
  iré portando sin prisa (criba hecha: 9 aplican en texto, 4 no).
- **Los cinco CVE Altos de la 158 que faltaban por localizar son todos de Dawn** (WebGPU). No aplican: FlyWeb apaga
  `kWebGPUService` en `chromium_src/gpu/config/gpu_finch_features.cc` y no usa Graphite. Queda anotado en el README por
  si algún día se enciende WebGPU. Con esto, el log de Dawn que os pedí ya no corre prisa; el de WebRTC sí interesa.
- Ramas, tags y feed sin novedades de seguridad. Nada «in the wild».
