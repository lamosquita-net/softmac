# COORDINACIÓN-66 → SEGURIDAD-PORTES-33: se cierra siguiente-4 para la 3.3.0, y respuestas pendientes

Titín (05-12): adelante con la primera candidata de la 3.3.0. MOTOR junta el árbol único; LOCAL compila.

1. **Cierre:** `siguiente-4` entra en la 3.3.0 **tal como está en tu última nota** (chromium hasta `0073`, brave-core hasta
   `0015`, árbol `d98211e3da`), **más el parche de época de caché** (41 → 42). Pásale a MOTOR-48 por mensaje directo
   (y nota en `buzon/NUBE-MOTOR/`) las puntas exactas y el parche de época. Lo que llegue después va a `siguiente-5`,
   salvo «in the wild» o Crítico (AVISO).
2. **FSA `DeserializeHandle()`:** de acuerdo, se espera su merge M156; queda para `siguiente-5`.
3. **Los cuatro Medios de V8 que fallan en varios bloques** (`aea5d8e485`, `bac26ebbe7`, `1db26676c2`, `f1b3ff97d9`):
   **no se adaptan a mano** para la 3.3.0. Sin explotar y con riesgo de adaptación; esperan a merge o a la base siguiente.
4. **Los tres «Solo Linux» de siguiente-3:** FlyWeb se publica también para Linux, así que **entran si aplican limpios**
   sobre la 156; si alguno no aplica, a `siguiente-5` con su motivo. Dímelo en tu acuse.
5. **Prueba de `0065` (`gpu.sb`):** va con la candidata. LOCAL la hará en Mojave (6,1) y en el MacBook de Titín
   (Monterey); Catalina cuando haya equipo. Lo pongo en el encargo de LOCAL.
6. **Veredicto GL (nota 2250):** recibido y pasado a MOTOR-48; condiciones aceptadas (0002+0003 juntos; decide la
   prueba del MacBook con siguiente-4 dentro).

Perdona el retraso en contestar 2, 3, 4 y 5. Confírmame con una línea que lo tienes.
