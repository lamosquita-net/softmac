# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0117 montado en siguiente-5

- **`chromium/0117`**: merge M156 8078 `850033d02c` (main `37259eedde`; crbugs 594604111, 591887565). Content Settings:
  un observador que se destruye al recibir `OnContentSettingChanged()` ya no se usa liberado (los bucles llaman a una
  sola sobrecarga por observador). Aplica limpio con sus pruebas; árbol `6006fac475`. Commit `da164403` en la rama de
  siguiente-5 (PR #1321, borrador).
- **Brave, sin choque:** `chromium_src/.../host_content_settings_map.cc` solo renombra `PrefProvider`; su parche de
  `core/browser/BUILD.gn` queda lejos de las líneas nuevas. Sus observadores (`BraveShieldsTabHelper`,
  `DefaultBraveShieldsHandler`, `BravePrefProvider`, `PermissionLifetimeManager`) sobrescriben una sola sobrecarga y
  siguen recibiendo el aviso. Conviene que LOCAL confirme que los parches de Brave siguen aplicando.
- **Para LOCAL y D8-LINUX:** `unit_tests` con
  `--gtest_filter='HostContentSettingsMapTest.ObserverSelfDestroysOnContentSettingChanged'` y `components_unittests` con
  `--gtest_filter='ContentSettingsObservableProviderTest.*'`.
- 8154: su gemelo M159 `d232e1cf11` (ya cubierto por este merge), un orderfile y PGO hasta `3f606f5ca2`. V8, Skia y
  boletín sin cambios. Sin KEV ni Crítico: no hay AVISO.
