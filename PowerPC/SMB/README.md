# FlyShare PPC: SMB 2/3 para Leopard PowerPC

Leopard solo habla SMB1 (Samba 3.0.25), que los NAS y servidores actuales ya no aceptan. FlyShare PPC conecta con
ellos por SMB 2.0.2 a 3.1.1, con firma y cifrado, usando [libsmb2](https://github.com/sahlberg/libsmb2) 7.0.0
(LGPL 2.1), compilada en estático con su propia criptografía: sin Kerberos ni el OpenSSL 0.9.7 del sistema.

Requisitos: Mac OS X 10.5 Leopard (o Sorbet Leopard) en PowerPC. Para montar en el Finder, además,
[MacFUSE 2.0.3](https://code.google.com/archive/p/macfuse/) (código abierto, el último para Leopard PowerPC).

## Qué hace

- **Conectar** por nombre DNS, Bonjour (`nombre.local`), NetBIOS (con `nmblookup`) o dirección; siempre por IPv4.
  Contraseña en el llavero (opcional) y últimos servidores recordados.
- **Navegar** por las compartidas y sus carpetas; **subir** y **bajar** ficheros y carpetas (también arrastrando),
  con progreso y «Cancelar»; carpeta nueva y renombrar.
- **Montar en el Finder** (con MacFUSE): la compartida aparece como un disco y cualquier programa abre y guarda en
  ella. Lo sirve `flyshare-montar`, dentro de la app; la contraseña le llega por la entrada estándar, nunca en los
  argumentos. Se expulsa como cualquier disco. Sin ficheros «._» en el servidor.
- **Nada se borra en el servidor ni se sustituye sin avisar.** Eliminar (y vaciar la papelera del Finder en un disco
  montado) mueve a la carpeta «Papelera de FlyShare» de la raíz de la compartida; al guardar encima de un fichero, el
  antiguo va también allí. Esa carpeta se vacía desde el propio servidor. Una bajada cancelada deja un
  `.flyshare-parcial`.

## Fases

| Fase | Qué | Estado |
|---|---|---|
| 0 | libsmb2 en Leopard PowerPC y `prueba-smb` | Probada en el G5 contra Samba con SMB 3.1.1 |
| 1 | App: conectar, navegar, subir, bajar, renombrar, papelera | Probada en el G5 |
| 2 | Montar en el Finder con MacFUSE 2.0.3 | Probada en el G5 |

## Compilar

En el Mac PowerPC (Xcode 3.1.4, sin sudo), con el código de la release `libsmb2-7.0.0` descomprimido:
```
./compilar.sh <carpeta de libsmb2-7.0.0>      # libsmb2.a, prueba-smb y «FlyShare PPC.app»
./crear-dmg.sh <carpeta de libsmb2-7.0.0>     # build/FlyShare-PPC-<versión>.dmg
build/prueba-smb smb://usuario@servidor/       # prueba en Terminal: compartidas, o una carpeta con /compartida/
```
`flyshare-montar` solo se compila si MacFUSE está instalado (usa su libfuse); sin él, la app funciona igual pero sin
montar. `libsmb2/config.h` sustituye al que genera CMake. El icono: `recursos/` (`hacer-icns.py`).

Nuestro código, licencia MIT (`../LICENSE`). libsmb2 va enlazada en estático (LGPL 2.1): su código y este guion
permiten volver a enlazar la app con otra libsmb2. Cada release lleva adjunto el tarball exacto de libsmb2 compilado.
