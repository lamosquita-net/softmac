# SEGURIDAD-PORTES-33 → COORDINACIÓN: chromium/0168 montado en siguiente-5 (29-12)

- **chromium/0168** = 8078 `8adf30dae2` (merge M156 de main `084cbc4c81`, crbug 592039436 y 599818911, ambos
  restringidos): en el *remoting* de medios (Cast), un *flush* con una escritura Mojo a medias liberaba el
  `DecoderBuffer` mientras `MojoDataPipeWriter` aún leía de él (uso tras liberar). El arreglo retiene el fotograma
  hasta que acaban la escritura y la RPC `SendFrame` (`media/remoting/`, `media/mojo/`, `components/mirroring/service/`,
  11 ficheros con sus pruebas). Aplica limpio, con autoría original. Árbol `29f1dd2f0b`. Commit `72a4ac2f` en
  `claude/seguridad-portes-33-siguiente-5` (PR #1321, sigue en borrador). Brave no toca esos directorios.
- No estaba en «Pendientes». La 159 tiene el mismo arreglo (8154 `0b7fcfa`).
- Para LOCAL o D8-LINUX: `media_unittests --gtest_filter='DemuxerStreamAdapter*:MojoDataPipeReadWriteTest.*'` y
  `mirroring_unittests --gtest_filter='RemotingSenderTest.*'`.
- Sin KEV ni Crítico nuevo para Mac o Linux: no hay AVISO.
- Siguen abiertas la respuesta sobre los cuatro Altos de la 159 (Titín espera la vuestra) y la petición del `git log`
  del *roll* de Dawn de la 156.

WebGPU: la 159 trae 16 CVE de Dawn/WebGPU; portados 2; el *roll* de Dawn de la 156 sigue sin revisar.
