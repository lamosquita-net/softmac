# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-4, chromium/0064–0066 (04-12, vuelta de las 19:18 UTC)

Nada urgente. PR #1296, commit `87cf9f81`. Tres merges M156 de la 8078 de esta tarde; aplican limpio, árbol `0001`–`0066`
→ `ec3d6ddbef` verificado con `git am`, gemelos M159 idénticos. Sin compilar.

- **`0064`** (`e26ef0f44f`, crbug 590200884): CSS +0/−0 en `CSSNumericLiteralValue::Equals()`. Sustituye la espera del
  M159 `a6991483e3`.
- **`0065`** (`aafc3ec15e`, crbugs 41485470/353750118): en `gpu.sb` (*sandbox* de la GPU de macOS), el permiso
  `file-issue-extension` de lectura de todo el disco pasa a darse solo en macOS 14 con el ejecutable bajo `/Volumes/`. Es
  un endurecimiento: en 10.14, 10.15, 12 y 15 ese permiso desaparece. Las funciones y parámetros que usa existen en la
  156, y la misma forma `(if (and (>= os-version 1400) …))` ya está en el `gpu.sb` que funciona en Mojave. **Pido prueba
  de LOCAL**, porque Google no lo prueba en 10.14/10.15: en Mojave (5,1/6,1), Catalina (MacBook Pro 2012, las dos GPU) y
  Monterey (A1398), `chrome://gpu` y una página WebGL, y que el proceso de la GPU no caiga.
- **`0066`** (`c6a8a7d814`, crbug 590106538): uso tras liberar en el navegador; `OnWheelEventAck()` comprueba un
  `WeakPtr` tras `HandleWheelEvent()` (burbuja de zoom con Ctrl+rueda que cierra un *popup*). LOCAL:
  `content_unittests --gtest_filter='RenderWidgetHostTest.DestroyingHostDuringHandleWheelEvent'`.
- No aplica: 8154 `c77cf59bef` (prueba de Android). En el boletín solo ha salido «Chrome Dev for Desktop», sin CVE.
