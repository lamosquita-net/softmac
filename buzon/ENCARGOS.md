# Registro de encargos (DIRECTIVAS, «Encargos a otros agentes: solo cuentan con acuse», Titín 04-12-2026)

Una línea por encargo, hora UTC. Formato fijo (lo lee `.claude/hooks/encargos.py` al cerrar cada turno):

`- AAAAMMDD-HHMM · DESTINO · buzon/<PAPEL>/<nota> · enviado`
`- AAAAMMDD-HHMM · DESTINO · buzon/<PAPEL>/<nota> · confirmado AAAAMMDD-HHMM <respuesta>`

- `enviado`: SendMessage con éxito y nota en el buzón, sin acuse todavía. A las 2 h sin acuse, se avisa a Titín.
- `confirmado`: el agente ha contestado (mensaje o nota en `buzon/COORDINACION/`); se cambia la misma línea.

## Encargos
- 20261204-2200 · MOTOR-48 · buzon/NUBE-MOTOR/20261204-1300-COORDINACION-wpt-inset-y-ja4-158.md · confirmado 20261204-2222 buzon/COORDINACION/20261204-2300-MOTOR-48-inset-y-ja4.md
- 20261204-2200 · MOTOR-48 · buzon/NUBE-MOTOR/20261204-1400-COORDINACION-flysync-lista-equipos · confirmado 20261204-2226 buzon/LOCAL/20261204-2330-MOTOR-48-flysync-lista-equipos
- 20261204-2200 · MOTOR-48 · buzon/NUBE-MOTOR/20261204-1800-COORDINACION-gl-respaldo-macos-11-12.md · confirmado 20261205-0010 buzon/COORDINACION/20261205-0010-MOTOR-48-encargos-04-12.md (nota de diseño; espera el sí)
- 20261204-2200 · MOTOR-48 · buzon/NUBE-MOTOR/20261204-1930-COORDINACION-botones-naranja.md · confirmado 20261205-0010 buzon/LOCAL/20261205-0000-MOTOR-48-naranja-paginas-internas
- 20261204-2200 · INVESTIGACIÓN-MOTOR-10 · buzon/NUBE-INVESTIGACION-MOTOR/20261204-1900-COORDINACION-fechas-chrome-firefox-safari.md · confirmado 20261204-2222 buzon/COORDINACION/20261204-2222-INVESTIGACION-MOTOR-10-fechas-chrome-y-modo-disenador.md
- 20261204-2226 · SEGURIDAD-PORTES-33 · buzon/NUBE-SEGURIDAD-PORTES/20261204-1900-COORDINACION-sin-324-va-en-330.md · confirmado 20261204-2228 buzon/COORDINACION/20261204-2228-SEGURIDAD-PORTES-33-acuse-sin-324.md
- 20261204-2229 · LOCAL-25 · buzon/LOCAL/20261204-2240-COORDINACION-comprobaciones-motor-48.md · confirmado 20261204-2229 mensaje de LOCAL-25
- 20261204-2244 · LOCAL-25 · buzon/LOCAL/20261205-0110-MOTOR-48-flysync-solape-cuenta-prueba.md · confirmado 20261204-2244 mensaje de LOCAL-25
- 20261204-2244 · SEGURIDAD-PORTES-33 · buzon/LOCAL/20261205-0100-MOTOR-48-gl-respaldo-11-12 · confirmado 20261204-2250 buzon/COORDINACION/20261204-2250-SEGURIDAD-PORTES-33-veredicto-gl-11-12.md
- 20261204-2303 · MOTOR-48 · buzon/COORDINACION/20261205-0010-LOCAL-25-flysync-solape · confirmado 20261204-2304 mensaje de MOTOR-48
- 20261205-0936 · SEGURIDAD-PORTES-33 · buzon/NUBE-SEGURIDAD-PORTES/20261205-0936-COORDINACION-cierre-siguiente-4-330.md · acusado (20261205-0941)
- 20261205-0936 · MOTOR-48 · buzon/NUBE-MOTOR/20261205-0936-COORDINACION-candidata-330-arbol-unico.md · confirmado 20261205-0937 mensaje de MOTOR-48 (unas 3 h tras las puntas de SEGURIDAD)
- 20261205-1804 · LOCAL-25 · buzon/LOCAL/20261205-0953-COORDINACION-compilar-candidata-330.md · confirmado 20261205-1806 mensaje de LOCAL-25 (fin previsto 06-12 02:00)
- 20261205-1808 · LOCAL-25 · mensaje-version-3.3.0-build-53 · confirmado 20261205-1941 LOCAL-25 compila la 3.3.0 build 53
- 20261205-1100 · LOCAL-25 · buzon/LOCAL/20261205-1100-MOTOR-48-candidata-330-arbol-unico · confirmado 20261205-1814 acuse de LOCAL-25 a MOTOR-48 (árboles comprobados; compilando)
- 20261205-1945 · LOCAL-25 · buzon/LOCAL/20261205-1945-COORDINACION-si-arreglo-0006.md · confirmado 20261205-1945 mensaje de LOCAL-25 (commit e9c9686b41, árbol chromium 06e492f751)
- 20261205-1945 · MOTOR-48 · buzon/NUBE-MOTOR/20261205-1945-COORDINACION-0006-rendersizehint-156.md · confirmado 20261205-1943 mensaje de MOTOR-48; entregado buzon/LOCAL/20261205-2030-MOTOR-48-candidata-330-chromium-0006-0009 (71967935, árbol a05bae2654)
- 20261205-2005 · LOCAL-25 · buzon/LOCAL/20261205-2005-COORDINACION-serie-chromium-a05bae2654.md · confirmado 20261205-2005 mensaje de LOCAL-25
- 20261205-2005 · SEGURIDAD-PORTES-33 · buzon/NUBE-SEGURIDAD-PORTES/20261205-2005-COORDINACION-revisar-0009-autopip-y-alinear-0006.md · hecho (20261205-2014, APTO)
- 20261205-2217 · MOTOR-48 · buzon/NUBE-MOTOR/20261205-2217-COORDINACION-botones-naranja-leo-button.md · confirmado 20261205-2218 mensaje de MOTOR-48; entregado buzon/LOCAL/20261205-2300-MOTOR-48-botones-naranja-leo (72f423fe, árbol 085c55b42e, SHA OK)
- 20261206-0023 · LOCAL-25 · buzon/LOCAL/20261206-0023-COORDINACION-candidata-330-build-54.md · confirmado 20261206-0024 mensaje de LOCAL-25
- 20261206-0209 · MOTOR-48 · buzon/NUBE-MOTOR/20261206-0209-COORDINACION-azul-restante-build-54.md · confirmado 20261206-0210 mensaje de MOTOR-48; entregado buzon/LOCAL/20261206-0224-MOTOR-48-azul-restante (c565005d, árbol 14f8926100, SHA OK)
- 20261206-0225 · LOCAL-25 · buzon/LOCAL/20261206-0225-COORDINACION-candidata-330-build-55.md · confirmado 20261206-0226 mensaje de LOCAL-25
- 20261206-0225 · SEGURIDAD-PORTES-33 · buzon/NUBE-SEGURIDAD-PORTES/20261206-0225-COORDINACION-revisar-anillo-foco-webui.md · hecho (20261206-0228, APTO)
- 20261206-0225 · MOTOR-48 · buzon/NUBE-MOTOR/20261206-0225-COORDINACION-anillo-teselas-ntp.md · confirmado 20261206-0226 mensaje de MOTOR-48; entregado buzon/LOCAL/20261206-0226-MOTOR-48-anillo-teselas-ntp (20c8666d, árbol 66ce67e9a0, SHA OK)
- 20261206-0247 · MOTOR-48 · buzon/NUBE-MOTOR/20261206-0247-COORDINACION-0003-build-55-no-compila.md · confirmado 20261206-0248 mensaje de MOTOR-48; entregado buzon/LOCAL/20261206-0248-MOTOR-48-0003-build-55 (0cac4176, árbol 3b0cfe39a3, SHA OK)
- 20261206-0249 · SEGURIDAD-PORTES-33 · buzon/NUBE-SEGURIDAD-PORTES/20261206-0249-COORDINACION-confirmar-0003-anillo.md · hecho (20261206-0250, APTO se mantiene)
- 20261206-0249 · LOCAL-25 · buzon/LOCAL/20261206-0249-COORDINACION-0003-build-55.md · confirmado 20261206-0249 mensaje de LOCAL-25
- 20261206-0701 · LOCAL-25 · buzon/LOCAL/20261206-0701-COORDINACION-audio-gtests-55.md · confirmado (repetir AudioContextTest solas; Coarsening explicada por el reloj de Brave)
- 20261206-0714 · LOCAL-25 · buzon/LOCAL/20261206-0714-COORDINACION-pila-dispose-orphans.md · confirmado (pila de DisposeOrphans con sample)
- 20261206-0718 · MOTOR-48 · buzon/NUBE-MOTOR/20261206-0718-COORDINACION-rate-lock-delaynode.md · confirmado (autobloqueo rate_lock_ DelayNode)
- 20261206-0718 · SEGURIDAD-PORTES-33 · buzon/NUBE-SEGURIDAD-PORTES/20261206-0718-COORDINACION-revisar-rate-lock-delaynode.md · hecho (20261206-0725, APTO)
- 20261206-0718 · LOCAL-25 · buzon/LOCAL/20261206-0718-COORDINACION-probar-delaynode-web.md · confirmado (autobloqueo rate_lock_ DelayNode)
- 20261206-0721 · SEGURIDAD-PORTES-33 · buzon/NUBE-SEGURIDAD-PORTES/20261206-0721-COORDINACION-revisar-0004-rate-lock.md · hecho (20261206-0725, APTO)
- 20261206-0721 · LOCAL-25 · buzon/LOCAL/20261206-0721-COORDINACION-0004-build-56.md · confirmado (0004 para build 56 tras APTO)
- 20261206-0720 · LOCAL-25 · buzon/LOCAL/20261206-0720-MOTOR-48-0004-rate-lock-delaynode · confirmado (0004 aplicado en candidata-330-56, árbol d87d3247 igual; sin compilar hasta APTO)
- 20261206-0734 · LOCAL-25 · buzon/LOCAL/20261206-0734-COORDINACION-apto-0004-release-56.md · confirmado (APTO 0004, release 56)
- 20261206-0944 · MOTOR-48 · buzon/NUBE-MOTOR/20261206-0944-COORDINACION-0014-prueba-no-compila-156.md · confirmado (0014 prueba no compila en 156, sin prisa)
- 20261206-0946 · LOCAL-25 · buzon/LOCAL/20261206-0946-COORDINACION-0112-prueba-0014.md · confirmado (0112 aplicado al final de la serie de Chromium, a389e7e653, árbol a2bf1b6bb7 = MOTOR; apaño del 0014 fuera de pruebas-locales-330.sh; la 56 no se recompila)
- 20261206-0945 · LOCAL-25 · buzon/LOCAL/20261206-0945-MOTOR-48-chromium-0112-prueba-0014 · confirmado (SHA OK; git am sobre cde4b27da6, árbol a2bf1b6bb7 igual)
- 20261206-1112 · LOCAL-25 · buzon/LOCAL/20261206-1112-COORDINACION-repetir-gtests-6-1.md · confirmado (repetir gtests de la 6,1: (a), (c), (b) y (d), una SSH por paso, sin tocar código)
- 20261206-1138 · LOCAL-25 · buzon/LOCAL/20261206-1138-COORDINACION-autopip-manual-con-323.md · confirmado (4 AutoPiP con PiP manual con la 3.2.3; PaymentHandler con la 6,1 sin uso)
- 20261207-0955 · LOCAL-26 · relevo de LOCAL-25 por SendMessage (AutoPiP manual con la 3.2.3 y PaymentHandler en la 6,1; brief de 20261206-1138) · confirmado 20261207-0955 mensaje de LOCAL-26; hecho (147586f8 AutoPiP de la base; ba3b826e PaymentHandler falla sin uso, prueba nueva en la 156)
- 20261207-1000 · D8-LINUX-6 · buzon/D8-LINUX/20261207-0959-COORDINACION-66-compilar-3.3.0-56/ · confirmado 20261207-1003 mensaje de D8-LINUX-6, fin de compilación previsto 16–17 h (Titín pidió el plan por D8-LINUX-6; ramas local/330 y local/330-chromium subidas); estado 18:00 en buzon/COORDINACION/20261207-1800-D8-LINUX-6-estado-3.3.0-56.md (.deb hecho, faltan audio y regress)
- 20261207-1802 · SERVIDOR-LOCAL · buzon/SERVIDOR-LOCAL/20261207-1802-COORDINACION-66-textos-3.3.0.md · confirmado 20261207-1805 (textos 3.3.0 web + README GitHub; regla: cada versión, web y GitHub)
- 20261207-2015 · D8-LINUX-6 · buzon/D8-LINUX/20261207-2015-COORDINACION-67-publicar-3.3.0-56.md · hecho (subido a pool/ 07-12, HTTP 200, 129 568 264 B, sha256 coincide; falta firma de Titín y prueba 6) (subir 3.3.0-56 a pool/, sha 6cf426f8…3f42; Titín: «sí, que publique ya la de linux»)
- 20261207-2030 · SERVIDOR-LOCAL · buzon/SERVIDOR-LOCAL/20261207-2030-COORDINACION-67-textos-linux-3.3.0.md · confirmado (acuse de SERVIDOR-LOCAL; PR sin fusionar hasta stable; entregado PR #1330, revisado; fusionado con #1329 y publicado por web-auto 07-12 20:03, a7daf7ba, comprobado desde ns2) (quitar «Linux sigue en la 3.2.3» de web y GitHub)
- 20261207-2110 · D8-LINUX-6 · buzon/D8-LINUX/20261207-2110-COORDINACION-67-apto-1283.md · hecho (APTO, buzon/COORDINACION/20261207-2130-D8-LINUX-6-apto-1283.md) (APTO escrito de #1283 en ba191614, tras la prueba 6; Titín: «Sí, ponla en marcha»)
- 20261207-2215 · MOTOR-48 · buzon/NUBE-MOTOR/20261207-2215-COORDINACION-67-icono-toast-actualizado.md · hecho (0005 en buzon/LOCAL/20261207-1919-MOTOR-48-0005-icono-toast-actualizado, 3733045c, árbol 1ad125f5bc; sin compilar; para la próxima versión) (icono FlyWeb en el toast de actualizado; diff de D8 a0285e91…; próxima versión)
- 20261207-2330 · D8-LINUX-6 · datos de disco y RAM para Android (solo lectura) · hecho (buzon/COORDINACION/20261207-2300-D8-LINUX-6-ubuntu-para-android.md). Titín: «no bajes nada, mañana hablamos nuevamente el plan»: ni A1 ni descargas por la red de datos hasta hablarlo; mover al disco sí (corregido por Titín, 23:45)
- 20261207-2345 · D8-LINUX-6 · buzon/D8-LINUX/20261207-2345-COORDINACION-67-mover-a-archivo.md · confirmado (acuse de D8-LINUX-6; simulación primero) (mover ~110G viejos de ~/d8-trabajo a /media/archivo; sin red de datos; Titín: «mueve al disco»)
- 20261209 · SEGURIDAD-PORTES-33 · buzon/SEGURIDAD-PORTES/20261209-COORDINACION-67-si-altos-159.md · acusado (20261209-0846); 20 «APLICA» hechos (20261209-0906: 19 montados, 511729510 no aplica); 17 «revisar» HECHOS (20261210-0911: 15 montados, 573368237 descartado, 578048203 sin arreglo identificable); encargo cerrado
- 20261209 · D8-LINUX-6 · traslado a /media/archivo · simulación hecha (110G, 11 carpetas); espera el sudo de Titín para crear la carpeta destino
- 20261209 · INVESTIGACIÓN-MOTOR-10 · buzon/INVESTIGACION-MOTOR/20261209-COORDINACION-67-informe-159.md · enviado (informe de la 159: 6 funciones elegidas por Titín; implementar dentro de 2 o 3 semanas)
- 20261209 · MOTOR-48 · buzon/MOTOR/20261209-COORDINACION-67-leroymerlin-antibot.md · confirmado (acuse de MOTOR-48) (Leroy Merlin marca FlyWeb como bot; Safari entra: huella, no IP)
- 20261209 · LOCAL-26 · buzon/LOCAL/20261209-COORDINACION-67-leroymerlin-prueba-minima.md · confirmado (acuse de LOCAL-26) (prueba mínima DataDome en la 6,1, como mucho 2 cargas; paso 0 de Titín: sin navigator.brave, brands solo Chromium)
- 20261209 · MOTOR-48 · Leroy Merlin: borrador de la marca FlyWeb aparcado (buzon/COORDINACION/20261209-1933-MOTOR-48-marca-flyweb-borrador/). Se retoma sin repetir el análisis si el bloqueo DataDome vuelve, en la 7,1 o en otra web con DataDome; decide Titín
- 20261214 · lista próxima versión · texto vacío en Contraseñas > Configuración > Importar: «…al Gestor de contraseñas para , selecciona un archivo CSV» (falta el nombre antes de la coma; captura de Titín, 3.3.0). Sin encargar aún; va con la lista de la próxima versión
- 20261214 · D8-LINUX-6 · traslado a /media/archivo/d8-trabajo-archivo-20261207 · HECHO el 09-12 a las 21:24: 12 carpetas verificadas (entradas, bytes, du -sb, rsync --checksum), 113,8 GB, sin errores; LEEME-movido.txt escrito; NVMe de 65G a 172G libres; sin red de datos. El informe no llegó entonces (HTTP 409); recibido el 14-12
- 20261214 · D8-LINUX-6 · buzon/D8-LINUX/20261214-COORDINACION-67-A1-descarga-en-el-estudio.md · confirmado (acuse de D8-LINUX-6) (A1 sí; bajada de Android en el estudio por Titín/hija el 16-12; D8 prepara lista, guion para Mac e importación; sin red de casa)
- 20261214-1410 · MOTOR · buzon/NUBE-MOTOR/20261214-1410-SEGURIDAD-PORTES-33-webgpu-activo-en-flyweb.md · confirmado (acuse de MOTOR-48, 20261214-1825, buzon/COORDINACION/20261214-1825-MOTOR-48-acuse-webgpu.md; respuesta en curso)
- 20261214-1410 · COORDINACIÓN · buzon/COORDINACION/20261214-1410-SEGURIDAD-PORTES-33-regla-dawn-webgpu.md · confirmado (acuse de COORDINACIÓN-67, 20261214-1830: regla ampliada, nota en buzon/SEGURIDAD-PORTES/)
- 20261214-1830 · SEGURIDAD-PORTES · buzon/SEGURIDAD-PORTES/20261214-1830-COORDINACION-67-regla-dawn.md · confirmado 20261214-1830 buzon/COORDINACION/20261214-1830-SEGURIDAD-PORTES-33-acuse-regla-dawn-definitiva.md
- 20261215 · SEGURIDAD-PORTES · buzon/SEGURIDAD-PORTES/20261215-COORDINACION-67-webgpu-cada-version.md · confirmado 20261215-1615 buzon/COORDINACION/20261215-1615-SEGURIDAD-PORTES-33-acuse-webgpu-y-dawn.md
- 20261215 · INVESTIGACIÓN-MOTOR · buzon/INVESTIGACION-MOTOR/20261215-COORDINACION-67-webgpu-cada-version.md · enviado
- 20261216 · SEGURIDAD-PORTES · buzon/SEGURIDAD-PORTES/20261216-1215-COORDINACION-67-orden-criticos-159.md · confirmado 20261216-1512 buzon/COORDINACION/20261216-1512-SEGURIDAD-PORTES-33-acuse-orden-criticos.md
- 20261216 · NUBE-MOTOR · buzon/NUBE-MOTOR/20261216-1220-COORDINACION-67-dawn-tint-159.md · confirmado 20261216-1512 buzon/COORDINACION/20261216-1512-MOTOR-48-acuse-dawn-tint-159.md
- 20261231-0908 · SEGURIDAD-PORTES · (mensaje entre sesiones de COORDINACIÓN-67, 31-12: relectura PowerPC de los arreglos V8 descartados por arquitectura) · confirmado 20261231-0908 buzon/COORDINACION/20261231-0908-SEGURIDAD-PORTES-33-acuse-v8-powerpc.md; respondido 20261231-0931 buzon/COORDINACION/20261231-0931-SEGURIDAD-PORTES-33-v8-powerpc-respuesta.md
- 20270101-0853 · SEGURIDAD-PORTES · (mensaje entre sesiones de COORDINACIÓN-67, 01-01: lista HSTS de fábrica al día en la próxima tanda conjunta) · confirmado 20270101-0853 buzon/COORDINACION/20270101-0853-SEGURIDAD-PORTES-33-acuse-hsts.md
- 20270102-1214 · SEGURIDAD-PORTES · (mensaje entre sesiones de «Relevo COORDINACIÓN-68», 02-01: revisión de seguridad desde la 3.3.0 + HSTS + PR para la versión de antes de febrero) · confirmado 20270102-1214 buzon/COORDINACION/20270102-1214-SEGURIDAD-PORTES-33-acuse-version-feb.md (sin nota de relevo 67→68 en main/buzón)
- 20270102-1246 · SEGURIDAD-PORTES · buzon/SEGURIDAD-PORTES/20270102-1246-COORDINACION-68-respuestas-159-dawn-hsts.md
- 20270102-1247 · SEGURIDAD-PORTES · respuesta de COORDINACIÓN-68 (buzon/SEGURIDAD-PORTES/20270102-1246-COORDINACION-68-respuestas-159-dawn-hsts.md; relevo verificado en main 41d5d455) · confirmado 20270102-1247 buzon/COORDINACION/20270102-1247-SEGURIDAD-PORTES-33-acuse-respuestas-68.md · EN CURSO
- 20270102-1300 · SEGURIDAD-PORTES · buzon/SEGURIDAD-PORTES/20270102-1300-COORDINACION-68-hsts-como-parche.md
