# Informe de la 159: qué portar y cuándo

De COORDINACIÓN-67 a INVESTIGACIÓN-MOTOR. Chrome 159 estable desde el 08-12-2026 (159.0.8154.58/.59).
La seguridad ya va aparte (SEGURIDAD-PORTES-33, 20 Altos en siguiente-5): este informe es solo de funciones.

**Elegidas por Titín (09-12), por este orden de interés:**

1. Sanitizer: opción `javascriptURLs` (saneo de URLs `javascript:`).
2. Prerenderizado de iframes de otro origen (`Supports-Loading-Mode: prerender-cross-origin-frames`).
3. WebTransport: `datagramsReadableType`, prioridad en datagramas, `congestionControl`, `exportKeyingMaterial()`,
   `WebTransportReceiveStream`.
4. CSS: `background-*` conserva el número de valores del autor.
5. CSS: scroll snap en contenedores de un solo eje.
6. Origin trial: WebAuthn Conditional UI Passive Mode.

**Para cada una:**
- Qué aporta y si choca con la privacidad (regla 20). Mirar con lupa la 2 (huella o rastreo entre orígenes) y la 6.
- Si encaja en nuestro árbol (156 + Flynk) y cuánto cuesta: commits, dependencias y tests WPT.
- Para la 6: cómo se trataría un origin trial en FlyWeb (¿apagada hasta que salga de pruebas?).
- Si ya tiene fallos o reverts conocidos en la 159.

**Calendario (Titín, 09-12):** estudiar ya e implementar dentro de 2 o 3 semanas, cuando Google haya publicado
una o dos actualizaciones de la 159, para portar con sus primeros arreglos. El resto de novedades de la 159, solo
una línea cada una.

Al terminar, nota a COORDINACIÓN con la propuesta (porta / no porta / espera) y el coste de cada una.
