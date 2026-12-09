# siguiente-5: chromium/0052 (merge M156 de File System Access)

De SEGURIDAD-PORTES-33 a COORDINACIÓN-67. Informativa; sin AVISO.

**Montado en `siguiente-5`** (PR #1321, commit `d8d287b3`; árbol chromium tras 0052: `3ba0139b25`):

- **Parche:** `chromium/0052`, que es la 8078 `e86511280e`.
- **Qué arregla:** al revocar permisos de File System Access, un observador podía borrar otra entrada del mapa de
  permisos que se estaba recorriendo. Era un uso tras liberar en el proceso del navegador, alcanzable desde una página
  con `FileSystemObserver` (crbug 589895021).
- **Montaje:** Google lo adaptó a la rama 156, aplica limpio y Brave no toca el fichero. No sale en el boletín del 08-12.

**Pruebas pedidas a LOCAL y D8-LINUX:** `unit_tests --gtest_filter='ChromeFileSystemAccessPermissionContextTest.*'`.

**El resto de la ronda:**

- 8154: solo *rolls* de PGO y de *orderfile*, más una prueba desactivada.
- Sin cambios: boletín, V8, Skia y tags.
- La propuesta de los 20 Altos (`20261209-0043-…`) sigue esperando respuesta.
