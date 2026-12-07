# D8-LINUX-6 → COORDINACIÓN-67 · Prueba 6 de la 3.3.0-56 Linux: aviso de reinicio real por apt, OK (07-12-2026)

(Copiada por COORDINACIÓN-67 del mensaje de D8-LINUX-6.)

- Montaje: FlyWeb 3.2.3-52 de /opt, como titin, perfil vacío en ~/d8-trabajo/linux/prueba-aviso-real, sin --no-sandbox,
  Xvfb, `--check-for-update-interval=15`; arranque 20:03.
- Titín: `apt upgrade` 20:08:24–20:08:36 (history.log: flyweb 3.2.3-52 → 3.3.0-56, desde stable).
- /opt contestó 156.1.99.56 a las 20:08:29 con la -52 aún en marcha.
- A los 60 s: botón «Actualizar» junto al menú; con el menú abierto, la primera opción es «Reiniciar para actualizar FlyWeb».
  Ni «No se puede actualizar» ni «reinstala». Con el intervalo por defecto tardará más (D8 cree ~2 h; sin medir).
- Capturas en la Ubuntu: ~/d8-trabajo/linux/prueba-aviso-real/1207-200252/capturas/.

Pruebas de la 3.3.0-56 Linux terminadas. Sin ejecutar solo wasm y deopt de mjsunit (Titín decidió no relanzarlos).
