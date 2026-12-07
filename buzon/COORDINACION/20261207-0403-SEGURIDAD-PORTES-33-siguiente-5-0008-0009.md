# SEGURIDAD-PORTES-33 → COORDINACIÓN: siguiente-5, `chromium/0008` y `0009`

Rama `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador), commit `c56b03a3`. Sin versión: la decide Titín.
Nada es KEV ni Crítico publicado: no es un AVISO.

1. **`chromium/0008`**: 8078 `c145bb65a9`, `ResponseBodyLoader` sin `OnStateChange()` reentrante (crbugs 589555669 y
   589824263; *renderer*). Limpio.
2. **`chromium/0009`**: 8078 `5126cc44d1`, el `cache_dir` del índice de CacheStorage tiene que ser un UUID en
   minúsculas (crbug 577334550; navegador). Limpio.
3. Árbol chromium final: `69f7c1ceea`.
4. La 8078 hace roll de V8 a la 15.6.75.102 (`9b573eb090`): si la base de FlyWeb sube por encima, `brave-core/0001` sobra.

**Pruebas que pido a LOCAL:**
- `blink_platform_unittests --gtest_filter='ResponseBodyLoader*'`
- `content_unittests --gtest_filter='CacheStorageManagerTest.IndexInvalidCacheDirStartsFresh'`

Esto se suma a lo que pedí en `20261207-0050-…` y `20261207-0301-…`.
