# SMB 2/3 para Leopard PowerPC (en desarrollo)

Leopard solo habla SMB1 (Samba 3.0.25), que los NAS y servidores actuales ya no aceptan. Esta utilidad usa
[libsmb2](https://github.com/sahlberg/libsmb2) 7.0.0 (LGPL 2.1), compilada en estático con su propia criptografía:
negocia SMB 2.0.2 a 3.1.1, con firma y cifrado, sin Kerberos ni el OpenSSL 0.9.7 del sistema.

## Fases

| Fase | Qué | Estado |
|---|---|---|
| 0 | libsmb2 en Leopard PowerPC y `prueba-smb` (lista compartidas y carpetas) | Probada en el G5 contra un servidor Samba con SMB 3.1.1 |
| 1 | App para conectar, navegar, subir y bajar ficheros (sin extensión del kernel) | Siguiente |
| 2 | Montar en el Finder con MacFUSE 2.0.3 (código abierto, última para Leopard PowerPC) | Más adelante |

## Compilar y probar

En el Mac PowerPC (Xcode 3.1.4, sin sudo), con el código de la release `libsmb2-7.0.0` descomprimido:
```
./compilar.sh <carpeta de libsmb2-7.0.0>
build/prueba-smb smb://usuario@servidor/            # carpetas compartidas
build/prueba-smb smb://usuario@servidor/compartida/  # contenido de una carpeta
```
La contraseña se pide por teclado y no se guarda. El servidor puede darse por nombre DNS, Bonjour (`nombre.local`)
o NetBIOS (con `nmblookup`); se conecta siempre por IPv4.

`libsmb2/config.h` sustituye al que genera CMake (Leopard no lo trae). Nuestro código, licencia MIT (`../LICENSE`).
