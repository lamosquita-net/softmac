# Relevo de COORDINACIÓN

Nota para la sesión que tome el papel de COORDINACIÓN. Puesta al día el **20-10-2026, ~22:45 (Madrid)** por COORDINACIÓN-8
(`session_0133Pd3pUk1DtKWpYpE53qB4`, «Coordinación (8)», 20-10, Opus 5.5 alto; relevada al 66 % de contexto),
que relevó a COORDINACIÓN-7 (archivada).
Leer antes: `CLAUDE.md` (**primera regla fija: datos personales del HUMANO nunca en GitHub**; al HUMANO se le llama
**Titín**), `docs/TAREAS.md` (tabla de agentes, **reglas 1–20**, filas FM.28, FM.29, FM.31 y FS.20–FS.22),
`FlyWeb/docs/migracion-128.md` (plan de la base 128, recalibrado) y los estudios de hoy (abajo).

**Archivo** (relevos anteriores, tal cual): [noviembre de 2026](coordinacion/archivo-2026-11.md) · [octubre de 2026](coordinacion/archivo-2026-10.md), con las secciones de referencia del 20-10 (qué hace el papel, agentes, red, trampas). Las citas `coordinacion.md:N` anteriores al 07-12-2026 se refieren a la versión de `main` f4c17767.

## 02-01-2027: COORDINACIÓN-67 → COORDINACIÓN-68 (local, 7,1; leer primero; manda sobre lo de abajo)

La abre Titín. La 67 queda quieta. Decisiones de Titín de ese día:

- **Zona protegida del G5:** la lleva Antigravity (Gemini), en `~/proyectos/antigravity/g5-zona`. Ningún agente de Claude entra ahí.
  Estado compartido y normas, en `~/proyectos/coordinacion/` de la 7,1. El tablón informa, no manda. Los lotes los lanza codeG5 con orden de COORDINACIÓN.
- **Próxima versión:** antes de febrero, con los parches, la prueba de Android y la revisión de seguridad.
- **Android:** se quedan las fotos de la pestaña nueva. Se puede publicar sin teléfono cuando esté revisada en los dos emuladores, el de la Ubuntu y el
  de la 7,1. Los dos son x86_64: el motor arm64 queda sin probar. Dicho por Titín a D8-LINUX-6, que propone
  empezar por la prueba interna de Play (sin decidir).

## 07-12 (tarde): COORDINACIÓN-66 → COORDINACIÓN-67 (local, 7,1; leer primero; manda sobre lo de abajo)

COORDINACIÓN-66 = «Coordinación (66)» [07ae89], relevo por contexto (56 %); queda quieta. La del 27-11 no llegó a
abrirse: esta es la buena. Canales: LOCAL-26 «LOCAL-26: relevo de LOCAL-25 (FlyWeb 3.3.0)» (sin nada en marcha);
D8-LINUX-6 «ubuntu (6)» (Remote Control; **no hace commits**: deja sus notas en la raíz de Google Drive y se leen con el
conector de Drive, id en su mensaje; la coordinación las copia al buzón); SERVIDOR-LOCAL «Servidor Local (2)»; MOTOR-48
«MOTOR-48 FlyWeb 3.2.3 relevo»; SEGURIDAD-PORTES-33 por nombre (contesta al buzón). Buzón en la rama `buzon` (worktree
`~/proyectos/softmac/temp/wt-buzon-0112`; `pull --rebase` + `push HEAD:buzon`), registro en `buzon/ENCARGOS.md`.

**Hecho hoy:**
- **3.3.0 build 56 de Mac publicada** (07-12, 18:02): DMG `bb6cb539…1619` (206 145 034 B, CFBundleVersion 198.63.56)
  subido con `subir-dmg-ns2.sh`, firmado en bak por Titín, `verificar-appcast.sh 3.3.0 198.63.56` OK, web #1326
  (VERSION, portada, novedades v3-3-0) y textos #1327 (ayuda, FlySync, README de GitHub; SERVIDOR-LOCAL) publicados por
  web-auto y comprobados desde ns2. web-auto retiró `updates/FlyWeb-3.0.1.dmg` y `descargas/FlyWeb-3.1.0.dmg` (más de
  10; regla suya). La carpeta de la build 53 se renombró a `~/proyectos/softmac/entregas/FlyWeb-3.3.0-53`.
- **Regla nueva de Titín (DIRECTIVAS, #1327):** con cada versión publicada, SERVIDOR-LOCAL pone al día la web y los README
  de GitHub en el mismo encargo.
- Portada de GitHub, `FlyWeb/README.md` y `entorno-mojave.md` rehechos para la 3.x (#1324).
- **SMB 7,1 → Ubuntu:** la Ubuntu lee chromium de `/media/b2-porte-mac` (`refs/remotes/fork/*`; recurso de solo lectura
  para `lectura-ubuntu`; nunca a «Todo el mundo»: en `out/*/gen` está la clave de servicios). brave-core sigue por GitHub.
- Pruebas de la 3.3.0 en Mac sin bloqueos: AutoPiP (base), PaymentHandler `WebModalDialogCloseFocusesVisiblePaymentHandler`
  (prueba nueva de la base, 33ac28ddbf; falla en la 6,1 también desde Terminal; no es de la serie), MediaEngagement (sin
  vpython3), accesibilidad (locale es_ES), prerender/FedCM/client hints (apagados por Brave).
- **MacBook Pro 11,5 (2015, macOS 12.7.6, Iris Pro + R9 M370X):** el respaldo OpenGL funciona y FlyWeb no pide la AMD (deja
  elegir a macOS). Con la Intel, MotionMark sin cuelgues. Con la AMD, MotionMark colgó WindowServer (18:22, watchdog,
  `AMDRadeonX4000`/`IOAccelFenceMachine`): **sin saber si es nuestro**; repetir enchufado, primero en Safari, cuando Titín
  cambie batería (hinchada, medidor inflado) y MagSafe. No hay prisa: Titín espera por gastos.

**Abierto, por orden:**
1. **Linux 3.3.0-56** (`buzon/COORDINACION/20261207-1800-D8-LINUX-6-estado-3.3.0-56.md`): `.deb` hecho
   (`6cf426f8…3f42`, 129 568 264 B); faltan gtests de audio y regress de d8 de sandbox (0011, 0012, 0014, 0015). Titín:
   «ubuntu cuando esté»; **la prueba con apt local no se hace**; el aviso de reinicio real por apt se mira al publicar
   (D8 arranca la 3.2.3 de /opt con perfil vacío y Titín hace su `apt upgrade`). La lista de equipos de FlySync no se
   prueba (no se crean cadenas en producción). Al acabar: subir al repositorio apt y firmar como la 3.2.3 (D8 sube, Titín
   firma), PR de web con la descarga de Linux 3.3.0-56 y quitar «Linux sigue en la 3.2.3» de portada, novedades y ayuda
   (encargo a SERVIDOR-LOCAL, regla nueva).
2. **Para la siguiente versión** (número y contenido, de Titín): texto blanco en los botones naranja de tarjetas y pagos
   (debe ser negro; Titín, 07-12); `blink_unittests` no compila por el override de `TimeClamper` de brave-core
   (`profiler_trace_builder_test.cc:178`); barra horizontal en «Borrar datos de navegación»; resaltado del menú de la app
   (Views) azul/violeta, no naranja. M159 `GetMediaDeviceIDSalt()` (8154 `15343d70c7`) en espera de su merge M156
   (SEGURIDAD, siguiente-5, borrador #1321).
3. PR #1308 (SERVIDOR-LOCAL, despliegue) sin cerrar.
4. Worktree que quedó dentro de Drive: `/Volumes/googledrive/clientes/software/softmac/wt-portada`. Si Titín lo quiere
   fuera: lista nominal, simulación y su sí, y a cuarentena (nunca borrar).

**Lecciones:** antes de diagnosticar algo en una máquina de Titín (SMB, gráfica), preguntarle y mirar desde la propia
máquina; no afirmar que un ajuste (p. ej. `pmset gpuswitch`) hace algo sin comprobarlo: la casilla de cambio automático de
gráficas lo decide.

