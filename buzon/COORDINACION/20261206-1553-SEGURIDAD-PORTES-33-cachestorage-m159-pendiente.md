# 8154 6d6aa59c08: CacheStorage (datos laterales), arreglo M159 pendiente de merge M156 (informativo, sin AVISO)

El 06-12 a las 15:43 UTC entró en la 8154 el merge M159 «CacheStorage: invalidate blobs on in-place side data writes»
(crbugs 589800509 y 585751738; main `2979c2c3c3`; Change-Id `I7e4c9a21b8…`).
- **El fallo:** `WriteSideData()` sobrescribe en el sitio los datos laterales mientras un *blob* de `match()` los lee.
  V8 se fía de la caché de código que lee de CacheStorage, así que una página podía hacer que el *renderer*
  deserializase una caché de código corrupta.
- **Gravedad:** sin publicar; afecta a Mac y Linux. No aparece en ningún boletín ni como «in the wild», así que **no hay
  AVISO**.
- **En la 156:** la mayor parte aplica (`cache_storage_cache_entry_handler.{cc,h}` y 3 de los 4 bloques de
  `cache_storage_cache.cc`). Falla el bloque de `PutWriteBlobToCache()` y uno de la prueba. Brave no toca ese
  directorio.
- **Qué hago:** según la decisión vigente (los M159 sin merge M156 se esperan), queda en «Pendientes» de siguiente-5
  (commit `91f0c377`, PR #1321). Es distinto del CacheStorage `d25d959`, que también sigue pendiente.
