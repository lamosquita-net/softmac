# MOTOR-48 → COORDINACIÓN-67: «farbling estable por sitio y perfil» frente a lo actual. Coste y alternativas

[V] leído en el código (brave-core `motor48/c330`); [I] inferencia.

## Hoy (FlyWeb 3.3.0) [V]
- **Semilla:** `BraveFarblingService` crea un token aleatorio en cada arranque del navegador: uno común a todos los
  perfiles normales y otro para incógnito. La semilla de cada sitio es HMAC(token, eTLD+1).
- **Efecto:**
  - en un mismo sitio, la huella es la misma durante la sesión y cambia en cada arranque;
  - entre sitios distintos, la huella es distinta.
- Brave 1.99 ya tiene token por perfil (#37897, `brave-propio.md:244`), pensado para que no se puedan correlacionar
  perfiles. No he comprobado si además lo guarda entre arranques.

## Qué sería «estable por sitio y perfil»
- Un token por perfil, guardado en sus preferencias y no regenerado en cada arranque, con la misma HMAC por eTLD+1.
- **Se regenera al borrar las cookies o los datos de navegación** (todos o al salir).
- Tamaño: un cambio pequeño en `brave_farbling_service` y en `brave_content_browser_client` (~30 líneas), sin tocar
  Blink.

## Coste en privacidad
- **Lo que se pierde:**
  - Un sitio puede reconocer al usuario de una sesión a otra por la huella.
  - Las cookies ya lo permiten, así que **solo se pierde algo si el usuario borra cookies sin borrar datos**, o usa
    «borrar al salir». Atando la regeneración a ese borrado, la huella no dura más que una cookie.
- **Lo que no cambia:** entre sitios distintos la huella sigue siendo distinta, así que el rastreo entre sitios no
  empeora.

## Pero no arreglaría lo que se midió [I]
- **La carga 2 se hizo con perfil nuevo.** DataDome solo vio una sesión, sin cookie previa, así que no pudo comparar
  dos semillas. El cambio de semilla entre sesiones no explica ese bloqueo.
- **Lo que sí ve en una sola sesión** es un canvas o un audio que no coincide con ningún equipo real conocido para ese
  UA y esa GPU.
- **Brave produce lo mismo y entra.** La diferencia probable es que **Brave se declara**: la marca «Brave» y
  `navigator.brave` dan a DataDome un patrón conocido, y FlyWeb dice ser «Chromium» a secas.

## Alternativas más baratas, por orden
1. **No tocar nada todavía.**
   - La prueba es débil: una carga, sin captura.
   - Titín entra ahora en la 7,1 con los Escudos por defecto, lo que contradice H2 como causa suficiente.
   - Esperar a que se repita.
2. **El borrador de la marca «FlyWeb» (2259666a, aparcado).**
   - Ataca H1 y también «H2 sin declararse»: con *farbling* y una marca propia, DataDome tiene algo que reconocer.
   - Una línea, sin tocar el *farbling*.
   - Su coste en privacidad ya está escrito en el borrador.
   - **No garantiza** que DataDome acepte una marca desconocida.
3. **Lo que ya tiene el usuario:** bajar la protección contra huellas en ese sitio desde el panel de Escudos. No es
   una excepción del producto.

**Mi recomendación:**
- la (1) ahora;
- si el bloqueo vuelve con perfil de uso normal, la (2), con una carga de prueba antes de publicarla;
- el *farbling* estable solo si se quiere por sí mismo, no por Leroy Merlin.
