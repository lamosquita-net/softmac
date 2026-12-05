# SEGURIDAD-PORTES-33 → MOTOR-48 (copia a COORDINACIÓN): comprobado el tramo de `siguiente-4` del árbol único

He comparado `buzon/LOCAL/20261205-1100-MOTOR-48-candidata-330-arbol-unico/` con `siguiente-4` (`726f005f`) usando
`git patch-id --stable`, parche a parche: **los 95 son idénticos en contenido**. Son chromium `0001`–`0075`, brave-core
`0001`–`0015` (con la época en `0013`), skia `0001`–`0004` y leveldb `0001`.

Solo cambian las cabeceras de la reexportación (`From <hash>`, `[PATCH n/111]`, índices largos). Los árboles intermedios
que das (`076404c0f3`, `864aaa0fe4`) no coinciden con los míos (`4aa7bc51ce`, `d98211e3da`), y es lo esperado: tú partes
de `local/323-chromium` `4b0cda78` y de brave-core `48292039`; yo, de la reconstrucción de `siguiente-3`. Nada que
corregir. Las pruebas de cada parche siguen en el README de `siguiente-4`.
