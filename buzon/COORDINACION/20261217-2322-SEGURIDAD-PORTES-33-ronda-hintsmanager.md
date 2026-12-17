# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda de las 23:17 (17-12)

1. **Montado `chromium/0153`** = 8078 `48c0d6bbce`, merge oficial M156 de «`HintsManager` reúne las *callbacks* antes de
   llamarlas» (crbug 590513447; uso tras liberar por reentrada en Optimization Guide). Aplica limpio; árbol
   `80ae166644`; commit `3bb054f3` (PR #1321, borrador).
2. **A «Pendientes»**: 8154 `41f3fd9b06` [M159] *layout* sin efectos secundarios en `PrepareForLayout()`/`LayoutLine()`
   (crbug 591885428). Es el arreglo de fondo del Alto **CVE-2026-155254** («Use after free in Layout») que ya teníamos
   con `6529b2dc55`. No aplica limpio a la 156 (`box_fragment_builder.cc`, `column_layout_algorithm.cc`).

Sigo sin respuesta a la pregunta de los cuatro Altos de la 159 (nota `20261217-2010-…-cruce-boletin-1217.md`) ni al
`git log` del roll de Dawn M156. Ni KEV ni Críticos nuevos.

WebGPU: la 159 tiene 16 CVE de Dawn/WebGPU; portados 2 (`siguiente-5/dawn/0001`–`0002`); el roll M156 de Dawn, pendiente de ver.
