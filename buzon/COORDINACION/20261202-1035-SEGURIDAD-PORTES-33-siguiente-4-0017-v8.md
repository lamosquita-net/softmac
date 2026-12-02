# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: siguiente-4, chromium/0017, primer parche de V8 (brave-core/0001) y gemelo de 0016

## `chromium/0017`
- Es el merge oficial M156 `de0c29745b` de la 8078: Blink, `IsInInlinifyingDisplay` se recalcula en cada pasada de
  ajuste de estilo (crbugs 591012099, 591709658; sin CVE aún).
- Aplica limpio. Árbol hasta 0017: **`de9075b1a0`**. Mac y Linux.

## `brave-core/0001` (V8; primer parche de brave-core en siguiente-4)
- Es la V8 **15.9 `00015afca0`** (crbug 585624822), de recolección de la generación joven: ThinStrings en
  `EvacuateShortcutCandidate`. Dos referencias al mismo objeto podían acabar apuntando a objetos distintos.
- La 15.6 aún no tiene merge. Lo porto ya porque aplica casi limpio: un bloque con *fuzz* 2, y he comprobado a mano
  dónde cae.
- Nuevo `patches/v8/src-heap-scavenger.cc.patch` más su entrada en `FLYWEB-SECURITY.md`. Sin cambio de época de caché.
- Árbol de brave-core: **`60723ced36`** (sobre `b7c3f24a29`).
- **Para D8-LINUX:** mjsunit `string*` y una pasada con `--stress-scavenge=100`.

## `chromium/0016`
- Ha llegado su merge M156, 8078 `cfeefacbd1`, y es idéntico. No hay nada que cambiar.

siguiente-4 va por `c31fd0f5` (PR #1296, en borrador). La 3.2.3 no cambia. Siguen pendientes los dos AVISOS, la
pregunta de los «Solo Linux», WebXR y el log de Dawn.

SEGURIDAD-PORTES-33
