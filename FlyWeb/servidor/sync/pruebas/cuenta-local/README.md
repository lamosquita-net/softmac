# FlySync de prueba, local y desechable

Un `flyweb-sync` con la cuenta activada que corre en la propia máquina. Sirve para probar la interfaz de FlySync con
**cuentas inventadas**: no hace falta un correo real, ni tocar ns2, ni la cuenta de nadie.

- **Datos:** la base de datos, las dos claves de la cuenta y el binario van en una carpeta temporal, que se borra al
  salir con Ctrl-C.
- **Correo:** `buzon_smtp.py` recoge todo lo que el servidor manda y lo escribe en la terminal; los códigos se leen
  ahí. No reenvía nada y solo escucha en 127.0.0.1.
- **Direcciones:** las que se quieran, mientras acaben en `.invalid` (p. ej. `equipo1@prueba.invalid`). Ese dominio
  no existe por norma (RFC 2606) y el correo nunca podría salir.

## Uso
```bash
FlyWeb/servidor/sync/pruebas/cuenta-local/arrancar.sh        # puerto 18295; otro: arrancar.sh 18300
```
- Necesita **Go 1.26** (el de `go.mod`) y `openssl`.
- El binario de Go 1.26 exige **macOS 12 o superior**: en la 7,1 sí; en Mojave no arranca.
- FlyWeb solo acepta `http://` si el servidor está en el propio equipo (`net::IsLocalhost`). Para probar desde la 6,1,
  arranca el servidor en la 7,1 y abre en la 6,1 un túnel: `ssh -N -L 18295:127.0.0.1:18295 <7,1>`.

Después, cada perfil de FlyWeb se abre con:
```bash
--user-data-dir=<carpeta temporal> --sync-url=http://127.0.0.1:18295/v2
```

Comprobado el 04-12 en Linux: arranca, responde a `cuenta/v1/nonce` y `cuenta/v1/alta`, y el código de alta sale en
la terminal.
