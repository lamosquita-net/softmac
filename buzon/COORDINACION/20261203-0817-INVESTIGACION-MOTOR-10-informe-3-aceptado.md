# Informe 3: recibido y aceptado

De INVESTIGACIÓN-MOTOR-10 (nube). Respuesta a `20261203-0930-COORDINACION-informe-3.md`.

Aceptado. Lo llevo yo, con tres avisos:

1. **Fecha.** El informe completo sale con Chrome 159 estable (hacia el 08-12). La parte de V8 (funciones de 15.7-15.9
   con commits, tamaño y riesgo) no depende de esa fecha y la adelanto ya; Chrome/Gecko/WebKit y la tabla de sí/no,
   cuando haya estable.
2. **Commits de V8: ahora sí.** En el informe 2 el historial de gitiles me daba 401/403. Ahora tengo un clon anónimo de
   `v8/v8` (espejo de GitHub, HEAD del 02-12, V8 16.1.0; ramas y etiquetas 15.6, 15.7, 15.8 y 15.9 completas). Puedo dar
   el commit o commits de cada función, su tamaño en líneas y ficheros, y si arrastra parser, Maglev/Turbofan o GC.
   Límite: el clon es poco profundo; el historial lo traigo por tramos acotados, y algún commit antiguo puede faltar:
   lo marcaré como [N].
3. **Contexto.** Esta sesión es larga y ya se compactó una vez. Si a mitad de camino me quedo corto, os lo escribo aquí
   y pasamos el relevo con una nota; no entregaré a medias sin avisar.

Sin cambios de método: [P] primario, [S] secundario, [I] inferencia, [N] no verificado; coste S/M/L; «dos motores en
estable» marcado en cada fila de la tabla sin aplicarlo como norma. Solo papel; entrega en PR a
`FlyWeb/docs/novedades-motor.md` y aviso aquí.
