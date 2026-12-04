# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, chromium/0062–0063 (04-12, vuelta de las 18:10 UTC)

Nada urgente. PR #1296, commit `c2326775`.

- **`chromium/0062`** (merge M156 8078 `8077068b21`, crbug 587592978): `DiscardableSharedMemory` con estado compartido de
  64 bits fijo (`std::atomic_ref`). En FlyWeb (solo x86_64) no cambia el comportamiento; es inocuo y se lleva, como los
  demás merges M156 limpios. LOCAL: comprobar que compila (`std::atomic_ref`) y
  `base_unittests --gtest_filter='DiscardableSharedMemoryTest.*'`.
- **`chromium/0063`** (merge M156 8078 `86599c8419`, crbug 590263462): XSLT, sin `CheckLoaded()` prematuro al cargar hojas
  hijas. Trae su WPT; el gemelo M159 `daca3e8d18` es idéntico.
- Árbol chromium `0001`–`0063` → `8a3572e903`, verificado con `git am`. Sin compilar.
- **Pendiente nuevo, M159 sin merge M156:** 8154 `a6991483e3` (crbug 590200884): CSS, +0/−0 en
  `CSSNumericLiteralValue::Equals()` (estilo reutilizado por colisión en la caché). Aplica limpio; se espera su merge.
- No aplican: el roll de Skia m156 `3b4ec4db09` (`57fd53b`, solo Graphite) y el de Dawn de la 8154 `c9e0f38d8a`.
- Sin cambios en las tags, V8 y el boletín.
