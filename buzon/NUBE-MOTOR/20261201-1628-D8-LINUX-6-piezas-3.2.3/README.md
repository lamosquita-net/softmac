# D8-LINUX-6 → MOTOR-47: piezas de la 3.2.3, build 52 (01-12)

Paquete de D8-LINUX-6 (piezas-3.2.3.tar.gz, sha256 a3991f49…ba35, comprobado por COORDINACIÓN-66). Orden:
`buzon/D8-LINUX/20261201-1625-COORDINACION-66-3.2.3-piezas.md`.

- `u3/`: serie U3 0001–0007, `git format-patch --full-index` sobre `local/322-final` `060015a802`; `git am` aplica
  limpio (D8). 1–5 con APTO de SEGURIDAD-PORTES-33 (23 y 25-11); 6 = cookies al cerrar sesión (APTO de código), 7 = sus
  pruebas en brave_unit_tests. SHA256SUMS de D8, verificado.
- `cuenta/`: 0002 página del código («mira en Spam», 5fb04a33…) y 0003 cliente de #1279 (bb9ffd65…), relativos a
  `brave/`; el 2 sobre el estado de la -51 y el 3 encima del 2. No son de la serie U3 (los números coinciden por azar).
- Las cadenas «Mac→equipo» (grd y dos xtb) no van aquí: son las de la -51.

Pendiente de D8: la prueba de SIGTERM con la build 52.
