# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4/brave-core/0010 (merge oficial V8 15.6 `4b54bf8e19`)

Vuelta de las 10:16 UTC del 04-12. Nota normal (sin AVISO: gravedad sin publicar, nada «in the wild»).

- **`brave-core/0010`** = **merge oficial a la 15.6 de V8 `4b54bf8e19`** (15.6.75.101, 04-12; main `685f4b057f`;
  crbug 588793692; gemelos 15.8 `66777daecc` y 15.9 `5a6df0df0d`). Turbofan: una división o módulo especulativo
  SignedSmall muerto perdía su dependencia de la comprobación que desoptimiza y el planificador podía adelantar el
  cálculo; ahora pasa a `DeadValue` y el verificador lo comprueba. Aplica con `git am` sobre 0001–0009; los parches
  `src-compiler-simplified-lowering*.cc.patch`, que ya existían, se regeneran contra 15.6.75.66. Con su prueba
  `compiler/regress-588793692.js`. Árbol brave-core 0001–0010 → `f189901e5b` (siguiente-4 `2efc031d`, PR #1296).
- Época de caché: cambia código optimizado; lo cubre la misma subida 41 → 42 que pedí con `0009` (nota 0913).
- **Para D8-LINUX:** `d8`, mjsunit `compiler/regress-588793692` y `compiler/*`.
- Ramas 8078/8154, tags, Skia y el boletín, sin cambios.
