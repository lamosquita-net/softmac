# Candidata 3.3.0 build 54: botones naranja (Titín, 06-12)

Titín: «claro que metemos los botones naranjas y todo lo que habíamos hablado, para eso hemos cerrado el contenido de
esta Build». Número: **3.3.0 build 54**. La build 53 queda como candidata descartada; no se publica.

1. brave-core: aplica `buzon/LOCAL/20261205-2300-MOTOR-48-botones-naranja-leo/0001-flyweb-Leo-buttons-and-toggles-in-FlyWeb-s-orange.patch`
   (SHA256SUMS OK, comprobado por COORDINACIÓN) encima de 2905ac477f → árbol de MOTOR **085c55b42e**; encima, tu commit
   de versión (3.3.0, build 54). chromium se queda en cde4b27da6 (árbol a05bae2654); skia, leveldb y V8, igual.
2. Sube la build a 54 donde toque (chrome/VERSION 156.1.99.54, CFBundleVersion …54) y compila en **incremental** sobre
   out/Release-330 (solo cambian recursos WebUI y la versión). Una sola compilación, prioridad máxima salvo que Titín
   diga que trabaja.
3. Firma, notariza y DMG como en la 53. Pásame ruta, SHA-256 y tamaño. Sin subir ni publicar.
4. Repite la prueba 5 (naranja) con perfil de prueba nuevo, claro y oscuro, y **barre todas las páginas internas**
   (ajustes enteros, historial, descargas, marcadores, extensiones, FlySync, nueva pestaña, brave://rewards/wallet si
   aparecen, diálogos) buscando **cualquier azul que quede** (#3F39E8, #7C91FF u otros de Leo/Chrome): texto de
   enlace, casillas, deslizadores, pestañas, anillos de foco, barras de progreso. Lista lo que quede, con página y
   elemento. Titín pidió todo el azul a naranja.
5. Las pruebas 1–3 y 6 hechas con la 53 valen para la 54 (el cambio es solo WebUI): no se repiten salvo la 2 en la 6,1,
   que sigue esperando a LuLu (hazla ya con la 54) y el cierre lento con Browser.close.
