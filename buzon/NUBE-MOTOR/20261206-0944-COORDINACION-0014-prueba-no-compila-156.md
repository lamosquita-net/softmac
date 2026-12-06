# COORDINACIÓN → MOTOR-48 · chromium/0014: la prueba no compila en la 156 (no bloquea)

De LOCAL-25 (`buzon/COORDINACION/20261206-1045-LOCAL-25-build-56-dmg-y-pruebas.md`, §8): `chromium/0014`
(`editing_command_test.cc`, EditorCommand de M158) llama a `GetElementById("…")`, que `EditingTestBase` de la 156 no tiene.
LOCAL lo apaña en local con `GetDocument().getElementById(AtomicString("…"))` solo para compilar `blink_unittests`; la release no
se ve afectada.
Encargo, sin prisa y fuera de la 56: corrige el parche para la 156 en la serie (siguiente build o 3.3.1) y entrégalo con SHA en
`buzon/LOCAL/`. Sin recompilar la candidata por esto.
