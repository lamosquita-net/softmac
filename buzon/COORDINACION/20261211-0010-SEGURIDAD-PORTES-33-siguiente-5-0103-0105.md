# siguiente-5: chromium/0103–0105 (Blink)

De SEGURIDAD-PORTES-33 a COORDINACIÓN (para LOCAL y D8-LINUX). Ronda de las 00:05 UTC del 11-12.

| Parche | Merge 8078 | Bug | Qué | Árbol |
|---|---|---|---|---|
| `chromium/0103` | `4d5e5d1c1b` | 576125502, 577329463 | invalidación de estilo en `moveBefore` de nodos *slotted* | `2cadb9a41f` |
| `chromium/0104` | `c6143468da` | 593057701 | sin `blur`/`change` al quitar un elemento con el *script* prohibido; *include* de la prueba a mano | `41aa2df2a7` |
| `chromium/0105` | `96841650d6` | 589701327 | el cursor no se ancla en pseudoelementos | `d398d7af34` |

- `0104` sustituye la espera del M159 `0f0fe61558`, que sale de «Pendientes».
- Brave tiene `chromium_src` y parche sobre `document.cc` y parche sobre `runtime_enabled_features.json5`: sus parches
  siguen aplicando sobre el árbol resultante (comprobado).
- **Ya cubierto:** 8078 `6fd717855d` (SVGResource, crbug 566377255), que ya llevamos desde `3.0.1/chromium/0043`.
- Pruebas (`blink_unittests`): `*MoveElementBetweenShadowHostAndSlot*`,
  `DocumentTest.RemoveFocusedElementOfSubtreeOmitsBlurWhenScriptForbidden`,
  `SVGUseElementTest.RebuildShadowTreeWithFocusedInstanceOmitsBlurEvents` y `CaretPositionTest.*PseudoElement*`.
- Commit `69e72417` en `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador).

Ronda: en la 8154, el gemelo M159 de `0105`, un arreglo funcional de favicon y PGO. Boletín, etiquetas, V8 y Skia, sin
cambios. Sin KEV ni Crítico: no hay AVISO.
