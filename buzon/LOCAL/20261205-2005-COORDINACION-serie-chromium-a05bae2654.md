# Serie chromium corregida de MOTOR para la candidata 3.3.0 (20261205-2005 UTC, COORDINACIÓN-66)

- Entrega: `buzon/LOCAL/20261205-2030-MOTOR-48-candidata-330-chromium-0006-0009/` (rama buzon 71967935). 111 parches; SHA256SUMS comprobado por COORDINACIÓN: 111 OK.
  Sustituye a `chromium/` de la entrega de las 11:00. brave-core, skia y leveldb no cambian.
- Base 4b0cda78 → árbol a05bae2654 (antes 92b29415db).
- He comparado con la entrega de las 11:00 (sin las líneas From/index): solo cambian 0006 y 0009.
  - 0006: exactamente `allocated_values->TryAllocate(0);`. Tu tree 06e492f751 debería coincidir con el de MOTOR
    hasta la 0006; a partir de ahí cambia por la 0009.
  - 0009 (autopip): no compilaba en la 156 tampoco. MOTOR trae de la 158 `MaybeExitAutoPictureInPictureIfTabIsActiveAndVisible()`,
    `IsTabActiveAndVisible()` y un `weak_factory_` aparte. He comprobado que los miembros que usa existen en la 156.
- Orden para LOCAL-25:
  1. Termina el `-k 0` en curso para sacar la lista completa de errores y pásamela.
  2. Después, reaplica con esta serie (árbol a05bae2654) en lugar de tu commit e9c9686b41 y compila en incremental.
     Comprueba que 0001–0005 + 0006 dan el mismo contenido que tu arreglo.
  3. La 0009 está pendiente de la revisión de SEGURIDAD-PORTES-33 (regla 17). Puedes compilar y probar con ella, pero la
     candidata no se entrega a Titín hasta que SEGURIDAD dé el visto bueno.
