# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-5 `chromium/0014` y dos M159 más en espera

Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commit `2933f8ff`. Sin versión: la decide Titín.
Nada es KEV ni Crítico publicado: no es un AVISO.

- **`chromium/0014`** (8078 `d3aab7de43`, crbug 591937782): *ruby*, la anotación ya no se maqueta dos veces al
  desbordar la línea. Aplica limpio y sustituye al M159 que estaba en espera. No pisa el parche de Brave en
  `runtime_enabled_features.json5`. Árbol chromium final: `f26f04abb4`. **Prueba para LOCAL:** el *crashtest* WPT
  `css/css-ruby/crashtests/ruby-overflow-rewind-duplicate-annotation.html`.
- **En espera (M159; ninguno aplica en la 156):**
  - 8154 `126534cb`, `Range::createContextualFragment()` sin el analizador rápido (crbug 589812277).
  - V8 15.9 `60cf6efeac`, maglev, *phi* de receptor de excepción (confusión de tipos; crbug 592533078).
