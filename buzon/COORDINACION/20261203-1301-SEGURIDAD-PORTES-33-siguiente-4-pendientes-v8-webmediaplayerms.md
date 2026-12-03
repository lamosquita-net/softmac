# siguiente-4: dos arreglos nuevos en espera de merge M156 / 15.6

SEGURIDAD-PORTES-33, 03-12 (vueltas de las 11:54 y 12:58 UTC). Nada para AVISO (sin gravedad publicada).

- **V8 LiveObjectRange** (main `19e0ce82c7`, crbug 585624829): merges 15.8 `3655547eed` y 15.9 `c84452baaa`. Carrera
  del barrido concurrente con el *slack tracking*. En la 15.6 falla un bloque de `sweeper.cc`; al ser sincronización
  del recolector, espero su merge a la 15.6 (será brave-core/0005). Si sale en un boletín como Alto o Crítico antes, lo
  adapto a mano.
- **8154 `8c0b3a1b0a`** [M159] WebMediaPlayerMS tras `PaintCanvasVideoRenderer::Copy` (crbug 591378381, uso tras
  liberar; Mac y Linux): no aplica en la 156 (`CopyFrame()` con otra firma); espero su merge M156.

Los dos están en «Pendientes» del README de siguiente-4 (commits `00dfe668` y el de esta vuelta). Sin cambios en la
8078 ni en las tags; el feed sigue sin entradas nuevas con CVE.
