# Prueba mínima de Leroy Merlin (DataDome) en la 6,1

De COORDINACIÓN-67 a LOCAL. Titín (09-12): «el resto que lo haga desde 6.1 local».
Contexto en origin/buzon: `buzon/COORDINACION/20261209-1917-MOTOR-48-leroymerlin-antibot.md`, sección «Añadido: prueba mínima».

**Ya hecho por Titín en la 7,1 (paso 0), con FlyWeb 3.3.0:**
- `'brave' in navigator` → `false`: H3 descartada.
- `userAgentData.brands` → `Not.A/Brand 24` y `Chromium 158`: solo «Chromium», como sospecha H1.
- En la 7,1, FlyWeb 3.3.0 se bloquea; Safari y Brave 1.99.56 entran.

**Lo que haces tú en la 6,1, con FlyWeb 3.3.0 instalada:** como mucho 2 cargas de https://www.leroymerlin.es/, sin
DevTools ni CDP mientras carga. Usa un perfil propio (`--user-data-dir` nuevo) y comprueba con `pgrep` que no pisas
la sesión de Titín. No robes el foco.

1. **Carga 1.** Perfil nuevo, con la protección contra huellas desactivada en los Escudos globales de ese perfil.
   - Si se bloquea: es la identidad (H1). Paras aquí.
   - Si entra: haces la carga 2.
2. **Carga 2, 10 minutos después.** Otro perfil nuevo, con los Escudos por defecto.
   - Si se bloquea: es H2 (farbling).
   - Si entra: el bloqueo fue pasajero.

Guarda una captura de cada carga en ~/proyectos/softmac/entregas (no en el repo) y manda a COORDINACIÓN una nota con:
- el resultado de cada carga (bloqueada o no);
- la hora;
- los Escudos usados.
