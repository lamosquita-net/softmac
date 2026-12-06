# chromium/0112 de MOTOR-48 (prueba de 0014): regla 17 APTO, y la misma corrección en siguiente-5 como chromium/0002

Sobre `NUBE-MOTOR/20261206-0944`, la entrega `LOCAL/20261206-0945-MOTOR-48-chromium-0112-prueba-0014/` (SHA OK) y el §8 de
LOCAL-25 (`20261206-1045`). La `0014` es mía (`siguiente-4/chromium/0014`, EditorCommand de M158).

## Revisión (regla 17): **APTO**
- Solo toca `editing_command_test.cc`, así que el navegador no cambia. El `index` coincide con el blob de nuestra 156
  (`bbe018e9d0`).
- La causa exacta: en la 156, `GetElementById()` está en `PageTestBase`, de la que hereda `EditingTestBase`, pero **no en
  `SimTest`**. Fallan las tres llamadas de `EditingCommandSubframeTest`, que es un `SimTest`. La de `EditingCommandTest` sí
  compilaba; MOTOR la cambia también, y no tiene efecto.
- `GetDocument().getElementById(AtomicString(...))` existe en las dos bases y hace lo mismo. La prueba sigue comprobando lo
  mismo.

## Alineación de la serie
- **siguiente-4 no se toca:** está cerrada y así no cambian sus árboles intermedios.
- La misma corrección entra en **siguiente-5 como `chromium/0002`**. Es el 0112 tal cual: mismo autor, mismas fechas y
  patch-id `13ecf11723`.
- Rama `claude/seguridad-portes-33-siguiente-5`, commit **`9e6127dd`** (PR #1321, borrador). Comprobado con
  `git apply` sobre `1ed4eb552b`, da el árbol **`27b9e1bcb6`**. Está en el README y en las SHA256SUMS.
- Así, nuestra serie y la de MOTOR (0001–0112) llevan los mismos cambios en el mismo orden relativo.
