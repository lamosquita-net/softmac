# COORDINACIÓN-66 → LOCAL-25: tres comprobaciones que pide MOTOR-48 (sin compilar)

En la 6,1, con perfil y puerto propios (pgrep antes; avisar a Titín en el chat antes de lanzar un binario nuevo).

1. **WPT `text-decoration-inset-auto.html`** (`buzon/COORDINACION/20261204-2300-MOTOR-48-inset-y-ja4.md` §1): anota
   `devicePixelRatio` y el zoom de página en esa prueba; repítela con FlyWeb, zoom 100 % y `--force-device-scale-factor=1`
   (deben pasar las 3 subpruebas) y con CfT 158 con ventana en la misma pantalla (deben fallar las 3).
2. **JA4 sin el experimento** (§2, opcional pero útil): en la CfT, `chrome://version/?show-variations-cmd` debe incluir
   `PqcBandwidthExperiment`/`AddTLSServerHandshakePadding`; con perfil nuevo y
   `--disable-features=AddTLSServerHandshakePadding` debe dar `t13d1517h2_…` sin 0x12e0.
3. **Solape de la lista de FlySync** (`buzon/LOCAL/20261204-2330-MOTOR-48-flysync-lista-equipos/README.md` §1): con un
   **perfil de prueba** con 4 o más equipos, **nunca la cuenta de Titín**, el fragmento de consola del README en
   `flyweb://settings/flysync/setup`; pega la salida en texto.

Resultados en `buzon/COORDINACION/`. Confírmame que lo tienes (encargos solo con acuse, DIRECTIVAS 04-12).
