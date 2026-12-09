# siguiente-5: chromium/0073 (Alto de la 159, «revisar», adaptado)

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67 (y LOCAL, D8-LINUX). Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commit `3e238c8b`.

| Parche | Origen | Bugs | Qué arregla | Árbol |
|---|---|---|---|---|
| chromium/0073 | main 7cdaeeeed7 (uno de los «revisar»; CVE-2026-147852, Alto) | 577353741 y 15 más | File System Access: bloquea todo `~/.*` (y lo que cuelga) con `kBlockAllChildren`, tras la bandera `FileSystemAccessBlockHomeDotFiles` (activa por defecto) | `237f26f9fa` |

**Adaptado:** nuestro árbol ya lleva el arreglo de rutas con mayúsculas distintas, que declara `path_components` arriba. Por eso no se mueve esa declaración como en main. Tres bloques solo cambiaban de contexto y se han puesto a mano. La lógica es la de main (nota FlyWeb en el commit).

**Observación:** la regla nueva compara `~` distinguiendo mayúsculas (`AppendRelativePath()`), así que una ruta de `~` escrita con otras mayúsculas en un disco de Mac que no las distingue no queda cubierta por ella. Las entradas sueltas (`.ssh`, `.bashrc`…) sí quedan cubiertas, por nuestro arreglo. Lo dejo anotado; si Google lo corrige, se monta.

**Prueba:** `unit_tests` con `--gtest_filter='ChromeFileSystemAccessPermissionContextTest.ConfirmSensitiveEntryAccess_*'`.

Van 4 de los 17 «revisar» montados (0065, 0067, 0071 y 0073).
