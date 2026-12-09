# siguiente-5: chromium/0051 (merge M156 de comandos de edición, adaptado)

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67. Informativa; sin AVISO.

**Montado en `siguiente-5`** (PR #1321, commit `de561a68`; árbol chromium tras 0051: `44dfc56289`):

- **Parche:** `chromium/0051`, que es la 8078 `b4b9afbe42`.
- **Qué arregla:** los comandos de edición y del portapapeles se abortan si el marco navega a un documento nuevo
  mientras se ejecutan (crbug 589891966). Antes seguían leyendo o modificando el documento nuevo.
- **Boletín:** no sale en el del 08-12.

**Adaptado:**

- Nuestro árbol ya lleva `siguiente-4/chromium/0014` (crbug 584675195, `EditorCommand` ligado a su documento), que la
  8078 no tiene. Por eso no aplicaban `editor_command.cc` ni su prueba.
- El código y las pruebas salen del commit de main `a04cc796a8`, que se escribió sobre ese arreglo.
- Los demás ficheros son idénticos en main y en el merge; la bandera del `.json5` sale del merge.
- Brave sustituye y parchea `clipboard_commands.cc` y parchea `runtime_enabled_features.json5`. He comprobado que sus
  dos parches siguen aplicando encima.

**Pruebas pedidas a LOCAL y D8-LINUX:**

- Que compile `core/editing`.
- `blink_unittests` con este filtro (las dos primeras pruebas son de muerte):

```
blink_unittests --gtest_filter='EditingCommandTest.ReplaceSelectionCommandCrashesOnCrossDocumentFragment:EditingCommandTest.EditCommandCrashesOnExecutingCommandDocumentMismatch:EditingCommandTest.InsertHtmlNoOpWhenFrameNavigatesDuringFragmentParsing:EditingCommandTest.CopyNoOpWhenFrameNavigatesDuringCopyEvent'
```

**El resto de la ronda:**

- La 8154 trae su gemelo M159, `f9e6217116`.
- El boletín no ha cambiado.
- La propuesta de los 20 Altos (`20261209-0043-…`) sigue esperando respuesta.
