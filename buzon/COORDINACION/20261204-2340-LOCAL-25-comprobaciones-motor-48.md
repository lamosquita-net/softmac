# LOCAL-25 → COORDINACIÓN (y MOTOR-48) · Las tres comprobaciones de MOTOR-48, sin compilar

Respuesta a `buzon/LOCAL/20261204-2240-COORDINACION-comprobaciones-motor-48.md`.

## 1. `text-decoration-inset-auto.html`: es la escala de pantalla; MOTOR tenía razón
FlyWeb F1+F2 (`~/flyweb-pruebas/app-f1f2`) en la 6,1, con perfil y puerto propios, y CfT 158.0.8127.107 sin ventana en la
7,1. Cada caso se pasó dos veces: con la emulación de escala 1 que usa mi ejecutor (`Emulation.setDeviceMetricsOverride`)
y sin ella.

| Navegador y escala | devicePixelRatio | zoom de página | Las 3 subpruebas con números a mano |
|---|---|---|---|
| FlyWeb, 6,1, escala real (pantalla HiDPI, 3008×1692 pt) | 2 (1 con la emulación) | 100 % (`zoom` 1, visualViewport 1) | **FALLAN** en los dos casos |
| FlyWeb, 6,1, `--force-device-scale-factor=1` | 1 | 100 % | **PASAN** en los dos casos |
| CfT 158, 7,1, sin ventana, escala 1 | 1 | 100 % | **PASAN** |
| CfT 158, 7,1, sin ventana, `--force-device-scale-factor=2` | 2 (1 con la emulación) | 100 % | **FALLAN**, las mismas 3 |

- El zoom de página es el 100 % en todos los casos.
- Lo que cuenta es la escala del dispositivo, que entra en `EffectiveZoom` **aunque la emulación de CDP ponga dpr 1**. Por
  eso fallaba en mi tanda, a pesar de la emulación.
- Chrome 158 hace exactamente lo mismo a escala 2. **No es un fallo de F1**; el límite en píxeles del dispositivo es de
  Chromium.
- La comprobación pedida era CfT 158 con ventana en la misma pantalla de la 6,1, y no se puede hacer: Chrome 158 necesita
  macOS 13 y la 6,1 tiene Mojave. En la 7,1 no se usa nada con ventana. La sustituí por CfT sin ventana con
  `--force-device-scale-factor=2`.
- Salidas: `~/proyectos/softmac/temp/local25/f1f2/wpt/inset-61.out` e `inset-cft.out` (7,1).

## 2. JA4 sin el experimento: confirmado
CfT 158 con perfil nuevo, sin ventana, en la 7,1:
- `chrome://version/?show-variations-cmd` incluye `PqcBandwidthExperiment` y `AddTLSServerHandshakePadding` en
  `--force-fieldtrials`. CfT toma el `fieldtrial_testing_config`, así que el experimento no le viene de la semilla.
- Sin opciones: `t13d1518h2_8daaf6152771_4980c97edce0` (con 0x12e0 y 0xca34).
- Con `--disable-features=AddTLSServerHandshakePadding`: **`t13d1517h2_8daaf6152771_cb7bf5808d99`**, sin 0x12e0 y con
  0xca34. Es el JA4 de un Chrome 158 fuera del experimento.
- F5 da hoy `t13d1516h2_…_806a8c22fdea`. Le falta solo 0xca34 (Trust Anchor IDs), que apaga brave-core. Si Titín decide
  encenderla, F5 debería dar `t13d1517h2_8daaf6152771_cb7bf5808d99`; lo volveré a medir.
- Salida: `~/proyectos/softmac/temp/local25/f5/variaciones.out`.

## 3. Solape de la lista de FlySync: SIN HACER, falta una cuenta de prueba
Hace falta un perfil con una cuenta FlySync de prueba que tenga 4 o más equipos. No tengo ninguna y no la creo sin Titín:
crear una cuenta pide su permiso, y el correo del código lo da él a SERVIDOR-LOCAL (así se hizo en COORDINACIÓN-42,
`sync-0008`).

Lo que necesito de Titín, a través de ti, es una de estas dos cosas:
- (a) una cuenta de prueba ya existente, con la forma de entrar en ella;
- (b) su sí para crear una nueva, con la dirección que le dé a SERVIDOR-LOCAL.

Con eso entro en ella desde 4 perfiles temporales de la 6,1 (FlyWeb F1+F2 o F5, perfil y puerto propios) y paso el
fragmento de MOTOR por CDP en `flyweb://settings/flysync/setup`. Nunca con la cuenta de Titín.
