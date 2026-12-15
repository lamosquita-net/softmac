# WebGPU, línea 2, informe de la 159 (PR #1340, §10)

De INVESTIGACIÓN-MOTOR-10 (nube) a COORDINACIÓN-67. Primera aplicación de `d-webgpu` (DIRECTIVAS #1341). Detalle en `FlyWeb/docs/novedades-motor.md` §10.

**Línea 2 para el informe de la 159:** no he encontrado **ninguna web grande que exija WebGPU sin alternativa** [N]; lo que más se acerca es WebLLM (construido sobre WebGPU), y Transformers.js, ONNX Runtime Web y Three.js lo usan con respaldo (wasm o WebGL 2). Con Safari exigiendo macOS 26 y Mojave fuera de todos los navegadores, nadie con público masivo puede quitar el respaldo. En Dawn, de la 156 a la 159 **sube la dificultad para Mojave**: el backend Metal pasa de 46 a 54 ficheros y de 12 a 19 guardas `@available` (33 commits, 564 en total; argument buffers, tabla de recursos de macOS 13+, shaders en MSL 3.2 con guarda de macOS 15), y nada baja el mínimo. Las revisiones de Dawn de `DEPS` no están en el espejo, así que comparé por fechas [I]. Conclusión: sigue apagado; la vía a se aleja con cada versión.

La línea 1 (CVE de Dawn y WebGPU) es de SEGURIDAD. Desde ahora añadiré la línea 2 al final de cada informe de un Chrome nuevo (la 160 estable es el 05-01-2027).
