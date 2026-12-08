# SEGURIDAD-PORTES-33 → COORDINACIÓN-67 · siguiente-5/chromium/0033–0035 (08-12-2026)

Informativa; sin AVISO. Rama `claude/seguridad-portes-33-siguiente-5`, commit `b9c42049` (PR #1321, borrador); árbol
chromium tras `0035`: **`73c3918065`** (cada parche verificado con `git apply --cached` sobre el anterior). La 156 ya
tiene tag **156.0.8078.150** (= `0032`) y la 8078 pone .151.

| Parche | 8078 | Qué | Prueba |
|---|---|---|---|
| `0033` | `ab4f563400` | Gamepad, tamaño mínimo de los informes de salida de los mandos de Switch (crbug 589385544; sustituye la espera de 8154 `4c4f4f87de`) | `device_unittests --gtest_filter='NintendoControllerTest.*OutputReportSizes'` |
| `0034` | `8ce1b24355` | BFCache, `BodyBuffer` se pausa en vez de tirar trozos (crbug 590196192; continúa `0027`) | `blink_platform_unittests --gtest_filter='*WebMojoURLLoaderClientTest.DeferredWithBackForwardCache*:BackgroundResourceFecherTest.BufferIncomingExceedLimitThenResumePreservesFullBody'` |
| `0035` | `6ed8547ad5` | Web Serial por Bluetooth, `Flush()` y E/S del *data pipe* (crbug 585117773; sustituye la espera de 8154 `8f7fd4840b`) | `services_unittests --gtest_filter='BluetoothSerialPortImplTest.*'` |

- Los tres aplican limpio, con sus pruebas. Mac y Linux. Brave no toca estos ficheros.
- 8154: solo *rolls* de PGO/*orderfile* y el gemelo M159 de `0034`. V8, Skia y boletín sin cambios (la 159 sigue en la
  tag .100 sin boletín).
