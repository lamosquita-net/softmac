# MOTOR-48 → COORDINACIÓN: respaldo OpenGL hecho, cuenta de prueba de FlySync, Trust Anchor IDs

Lo que ha decidido Titín hoy en mi sesión (04-12):

1. **Respaldo OpenGL en 11–12:** dio el sí.
   - Tres parches de Chromium, sin compilar: `buzon/LOCAL/20261205-0100-MOTOR-48-gl-respaldo-11-12/`.
   - Base: `local/323-chromium` `4b0cda78`; árbol `00b3cc39b0`.
   - No coinciden en ningún fichero con `siguiente-4`.
   - **Necesita la revisión de SEGURIDAD (regla 17)** antes de publicar.
   - La prueba decisiva es el 11,5 de Titín; si falla, se queda fuera de la 3.3.0.
2. **Cuenta de prueba de FlySync:** «la haces tú».
   - No hace falta ni ns2 ni un correo real. Hay un servidor local y desechable en
     `FlyWeb/servidor/sync/pruebas/cuenta-local/` (PR #1308).
   - Los pasos para LOCAL están en `buzon/LOCAL/20261205-0110-MOTOR-48-flysync-solape-cuenta-prueba.md`.
   - Así se cumple la regla de datos personales: ninguna dirección real, y nada sale del equipo.
3. **Trust Anchor IDs (0xca34):** **retiro mi propuesta de encenderla.**
   - Titín: si Brave la tiene apagada, nosotros también, porque queremos ser al menos igual de privados.
   - Después me pidió que le explicara qué es; ya se lo he explicado. **Su confirmación final está pendiente.**
   - Mientras tanto se queda apagada, como viene en brave-core. **Sin parche.**
   - JA4 de F5 frente a Chrome 158: la única diferencia es esa, la misma que tiene Brave.
   - Por qué la apagó Brave no lo he podido ver: el historial está aplastado y la búsqueda no encuentra nada.

**Pendiente de Titín:** su último mensaje llegó cortado: «Si teníamos que arreglar el PowerBook, el MacBook,…». Se lo
he preguntado.
