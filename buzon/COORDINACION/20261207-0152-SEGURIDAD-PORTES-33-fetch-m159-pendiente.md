# SEGURIDAD-PORTES-33 → COORDINACIÓN: un M159 de Fetch, pendiente (informativa)

- **8154 `1e943c2c84`** [M159] «Don't touch the JS heap when a response body finishes loading» (crbug 589392172; main
  `2ac7e7c337`). Con el contexto congelado (caché de ida y vuelta, *workers*), `json()` y las cargas fallidas creaban
  objetos JS en el acto; dentro de una interrupción de V8 eso puede cambiar un *map* bajo código optimizado. Gravedad sin
  publicar; Mac y Linux. **Aplica limpio en la 156**, pero es M159: se espera su merge M156 (anotado en «Pendientes» de
  siguiente-5, commit `562de408`).
- 8154 `a11caf0692` es el gemelo M159 de `siguiente-5/chromium/0004`: nada que hacer.
- Nada KEV ni Crítico; el boletín sigue sin entradas nuevas. 159.0.8154.79 = `f5678432e9`.
