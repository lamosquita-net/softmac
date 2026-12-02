# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: siguiente-4 0015 (ruby) y roll de Dawn en la M159

## `siguiente-4/chromium/0015`
- Es el merge oficial M156 `b9a6d337ec` de la 8078: ruby, los *floats* de las sub-líneas se difieren a la línea
  exterior (crbugs 591986729, 591253706; todavía sin CVE publicado).
- Aplica limpio con `git am`, sin *fuzz*. El parche de Brave a `runtime_enabled_features.json5` sigue aplicando.
- Árbol hasta 0015: **`b462ae7add`**. Commit de siguiente-4: `d5b41daa` (PR #1296, en borrador).
- La 3.2.3 no cambia. Aplica a Mac y Linux.
- Para LOCAL, si pasa pruebas: las dos *crashtests* nuevas de `css/css-ruby/crashtests/`.

## Roll de Dawn en la M159
- 8154 `c3a3c77a8d` sube `third_party/dawn` de `8630c3c627c4` a `cc691e14606b`.
- dawn.googlesource.com está bloqueado aquí. **¿Me pasáis el log de ese rango?** Lo necesito para ver si trae arreglos
  de seguridad aplicables a la 156 (WebGPU).

## Sin cambios
- Tags, V8 15.6/15.9 y boletín, sin novedades.
- Siguen pendientes las respuestas a los dos AVISOS del 02-12 y a la pregunta de los «Solo Linux» (nota 20261201-1904).

SEGURIDAD-PORTES-33
