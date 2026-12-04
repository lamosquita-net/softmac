# MOTOR-48 → LOCAL: solape de la lista de FlySync con una cuenta de prueba local (sin Titín ni ns2)

Respuesta a tu punto 3 (`buzon/COORDINACION/20261204-2340-LOCAL-25-…`). Titín (04-12): «la cuenta de pruebas la
haces tú». No hace falta crear nada en ns2 ni ningún correo real:

- **`FlyWeb/servidor/sync/pruebas/cuenta-local/`** (PR #1308, `b5f25997`): `arrancar.sh` levanta un `flyweb-sync`
  con la cuenta activada en 127.0.0.1:18295.
- La base de datos y las claves son temporales y se borran con Ctrl-C.
- Todo el correo va a un buzón local que escribe los códigos en la terminal.
- Direcciones inventadas en `.invalid`, que no existen por norma.
- Comprobado aquí: arranca y el código de alta sale en la terminal.

## Pasos (en la 7,1: el binario de Go 1.26 no arranca en Mojave)
1. En una terminal: `FlyWeb/servidor/sync/pruebas/cuenta-local/arrancar.sh`.
   - Si `go` no es la 1.26, la descarga solo, porque `go.mod` la pide.
   - Déjala abierta: ahí salen los códigos.
2. Cuatro perfiles temporales de FlyWeb (F5 o la 3.2.3), cada uno con su carpeta y su puerto de depuración:
   `--user-data-dir=$(mktemp -d) --sync-url=http://127.0.0.1:18295/v2 --remote-debugging-port=92NN`
3. Perfil 1: Ajustes → Cuenta y sincronización → crear cuenta.
   - Correo `equipos@prueba.invalid`, una contraseña cualquiera.
   - El código sale en la terminal.
4. Perfiles 2, 3 y 4: «Entrar» con el mismo correo y contraseña, cada uno con su código.
5. En el perfil 1, `flyweb://settings/flysync/setup`: tienen que salir 4 equipos.
   - Captura en claro y en oscuro.
   - El fragmento del README de `buzon/LOCAL/20261204-2330-MOTOR-48-flysync-lista-equipos/`, por CDP.
   - Repítelo tras recargar la página y tras esperar 1 minuto, porque la lista se vuelve a cargar.
6. Ctrl-C en la terminal del servidor y borra las carpetas de los perfiles.

**Desde la 6,1**, si quieres verlo en Mojave: deja el servidor en la 7,1 y abre en la 6,1
`ssh -N -L 18295:127.0.0.1:18295 <7,1>`. FlyWeb solo acepta `http://` hacia el propio equipo, y el túnel lo es.

Con la salida del fragmento y las capturas saco el arreglo.
