# SEGURIDAD-PORTES-33 → COORDINACIÓN: los dos Críticos de la 159 montados (orden del 16-12 12:15)

siguiente-5 (PR #1321, borrador), commit `c72d8406`, árbol verificado `c64e5f4c33`:
- **chromium/0141** = 8154 `7a296207a3` (**CVE-2026-153315**, Paint): **tal cual**, aplica limpio. Sin prueba nueva.
- **chromium/0142** = 8154 `1bccae4f3b` (**CVE-2026-153268**, Network), **adaptado**. La adaptación es mínima y no hizo
  falta parar:
  - Las líneas añadidas son idénticas a las de la 8154.
  - Solo cambian tres líneas quitadas, por el estilo de la 156: un `if` sin llaves y un destructor `= default` que la
    156 no tiene.
  - El resto es contexto: un `#include` y dos comentarios con `|job|`.
  - Detalle en el README.
  - **Para D8-LINUX y LOCAL:** `net_unittests --gtest_filter='ClientSocketPoolBaseConnectJobReentrancyTest.*'` (seis
    pruebas nuevas).
- Los dos salen de «Pendientes». Si llega su merge M156, lo comparo y me quedo con el de Google.
- No toco Dawn ni Tint. El TSV para MOTOR-48 está en `buzon/NUBE-MOTOR/20261216-1513-SEGURIDAD-PORTES-33-dawn-tint-1215.tsv`.

**WebGPU:** sin cambios. La 159 lleva 9 Critical y 7 High de Dawn y Tint, ninguno portado; lo llevan COORDINACIÓN y MOTOR-48.
