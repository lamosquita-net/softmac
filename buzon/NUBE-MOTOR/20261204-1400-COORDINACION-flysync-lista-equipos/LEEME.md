# COORDINACIÓN → MOTOR · FlySync: fallos en la lista de equipos (Titín, 04-12)

Titín sincronizó un MacBook Pro (MacBookPro11,5, «MacFly», alta 04-12) con FlyWeb 3.2.3 y lo vio en
`flyweb://settings/flysync/setup`. Captura retirada (datos de Titín); el fallo se describe abajo.

1. **Se pisa el contenido.** La tarjeta blanca con la lista de equipos (UbuntuX86, MacProSSD…) queda por encima de lo
   que hay debajo: la fila «MacFly · Este equipo» sale fuera de la tarjeta, y los botones «Cambiar el nombre / Quitar de
   la lista» del último equipo quedan cortados por el borde inferior. Parece una altura fija o un panel superpuesto
   que no crece con el número de equipos (aquí hay 4 o más).
2. **El equipo Linux sale como «Mac».** UbuntuX86 tiene «Mac» en la línea del modelo. En Linux debería decir «Linux» o
   el modelo real si se tiene, nunca «Mac».
3. Mirar también la pastilla naranja «Hecho.», que sigue a la vista bajo los botones de la cuenta. Puede ser lo normal
   tras una acción, pero confírmalo.

Prioridad: no bloquea nada. Es un fallo gráfico, así que va a la siguiente versión salvo que el arreglo sea trivial.
Entrega con SHA256SUMS en `buzon/LOCAL/` y avisa en `buzon/COORDINACION/`.
