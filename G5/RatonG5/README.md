# Ratón G5 (RatonG5) 0.4

Utilidad de ratón para Mac OS X 10.5 y 10.4 en PowerPC (G5 y G4), en sustitución de USB Overdrive. 32 bits (`ppc`).

- **Rueda:** sentido invertible (vertical y horizontal) y tres modos: *del sistema*, *por líneas* (1–12 líneas por paso)
  o *suave* (cada paso se reparte en eventos de píxeles, con distancia y duración ajustables y frenado).
  Con Cmd, Ctrl, Opción o Mayúsculas pulsadas la rueda solo se invierte, para no romper el zoom de las apps.
- **Puntero:** velocidad del sistema hasta 6 (el panel de Apple llega a 3) o sin aceleración (lineal).
  Solo se toca si se marca «Ajustar el puntero desde aquí».
- **Curva propia (0.3):** el sistema pasa a lineal y el agente escala cada movimiento con
  `ganancia = sensibilidad · (1 + aceleración · max(0, v − umbral)^exponente)`, limitada por el tope, y recoloca el
  puntero. Al desactivarla se devuelve la aceleración del panel de Apple.
- **Red de seguridad (0.3.2):** cada cambio del puntero (velocidad, aceleración o curva) se aplica al momento pero
  queda a prueba 15 s, con cuenta atrás en el panel: si no se pulsa **«Guardar»** con el ratón (a propósito sin
  tecla Retorno: el clic demuestra que el ratón se puede usar), el agente vuelve solo a lo anterior, aunque el panel
  esté cerrado. Al salir del panel con cambios a prueba pregunta «Guardar / Descartar». **Ctrl + Opción + Cmd +
  Mayúsculas** a la vez quitan la curva y el control del puntero en cualquier momento, solo con el teclado (el panel
  lo recuerda junto al botón «Restablecer puntero»). Límites: velocidad mínima 0,2 y tope de la curva ×10.
- **Botones (0.2):** derecho, central y los botones 4 y 5 (el izquierdo nunca) a: clic izquierdo, derecho o central, doble clic;
  atrás/adelante (Cmd-← / Cmd-→, que valen en Safari y en los Firefox de PPC; el Finder de 10.5 usa Cmd-[ y Cmd-]
  y se puede poner como atajo); Exposé (todas o de la app), mostrar el escritorio, Dashboard (pulsando el atajo que
  tenga el usuario en el sistema, F9–F12 de serie); un atajo de teclado grabado en el panel; o abrir una aplicación.

## Piezas
- `agente/RatonG5Agent.c`: agente en C (CGEventTap de sesión + IOHIDSetAccelerationWithKey). Lo arranca launchd.
- `panel/RatonG5Pane.m`: panel de Preferencias del Sistema (Cocoa, interfaz en código).
- `comun/ajustes.h`: claves del dominio `net.softmac.ratong5` y avisos entre panel y agente.

## Instalar (usuario final)
`RatonG5-<versión>.dmg` → doble clic en `RatonG5.prefPane` → abrir el panel. Al mostrarse, el panel arranca el agente
que lleva dentro (`Contents/Resources/RatonG5Agent.app`) y lo deja programado para cada inicio de sesión: en Leopard
con un LaunchAgent cargado en la sesión gráfica (`launchctl load -S Aqua`), en Tiger con un ítem de inicio de sesión.
Si el panel cambia de sitio o de versión, lo rehace. «Desinstalar…» en el panel lo deshace todo (a la Papelera).
Instrucciones para el usuario: `LEEME.txt` (va en el DMG).

## Compilar (en el G5, sin sudo)
```
./compilar.sh     # gcc-4.2, SDK 10.5 con mínimo 10.4 → build/RatonG5.prefPane
./crear-dmg.sh    # → build/RatonG5-<versión>.dmg
./instalar.sh     # para pruebas: copia el panel a ~/Library/PreferencePanes (lo anterior a ~/Cuarentena-RatonG5/)
./desinstalar.sh  # lo mueve a ~/Cuarentena-RatonG5/<fecha>/ (no borra nada)
```
Requisito: Preferencias del Sistema → Acceso Universal → «Permitir acceso para dispositivos de ayuda».
Registro: `grep RatonG5 /var/log/system.log`.

Si el ratón queda inservible y tampoco sirve el teclado, desde otro Mac por SSH:
`defaults write net.softmac.ratong5 ControlarPuntero -bool NO; defaults write net.softmac.ratong5 CurvaPropia -bool NO; killall RatonG5Agent`
(launchd vuelve a arrancar el agente con esos ajustes).

## Tiger (10.4)
El mismo binario vale para Leopard y Tiger: se compila con el SDK 10.5 y `-mmacosx-version-min=10.4`, y lo único que
no existe en Tiger, `CGEventCreateScrollWheelEvent` (rueda en píxeles), queda enlazado en débil. En Tiger el modo
*suave* reparte cada paso en eventos de una línea (≈ 10 px por línea), copiados del último evento real de la rueda;
el resto funciona igual. El agente arranca como ítem de inicio de sesión. **Pendiente de probar en el G4** (sin red
ni monitor por ahora): los avisos para el usuario están en `LEEME.txt`.
