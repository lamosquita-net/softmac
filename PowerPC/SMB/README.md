# FlyShare PPC: SMB 2/3 para Leopard PowerPC

Leopard solo habla SMB1 (Samba 3.0.25), que los NAS y servidores actuales ya no aceptan. FlyShare PPC conecta con
ellos por SMB 2.0.2 a 3.1.1, con firma y cifrado, usando [libsmb2](https://github.com/sahlberg/libsmb2) 7.0.0
(LGPL 2.1), compilada en estático con su propia criptografía: sin Kerberos ni el OpenSSL 0.9.7 del sistema.

Requisitos: Mac OS X 10.5 Leopard (o Sorbet Leopard) en PowerPC. Para montar en el Finder, además, nuestro
FlyFUSE (`PowerPC/FlyFUSE`) o [MacFUSE 2.0.3](https://code.google.com/archive/p/macfuse/), el último de Google
para Leopard PowerPC.

## Qué hace

- **Servidores y discos guardados** (0.2), como los favoritos de «Conectarse al servidor» del Finder: la ventana
  principal lista cada servidor y cada compartida que has montado, con su usuario; la contraseña va al llavero. Con
  un clic se navega o se monta sin volver a escribir nada, y la casilla «Al abrir» monta esa compartida al abrir
  FlyShare. Se pueden tener abiertos varios servidores a la vez. Si la contraseña ha cambiado, sale la hoja de
  conectar ya rellena, solo para corregirla.
- **Conectar** por nombre DNS, Bonjour (`nombre.local`), NetBIOS (con `nmblookup`) o dirección; siempre por IPv4.
  También vale `smb://servidor/compartida`, y `servidor:puerto` para un NAS que no use el 445.
- Los errores más corrientes (contraseña mala, servidor apagado, compartida que no existe) salen explicados en
  castellano, con el mensaje técnico debajo.
- **Navegar** por las compartidas y sus carpetas; **subir** y **bajar** ficheros y carpetas (también arrastrando),
  con progreso y «Cancelar»; carpeta nueva y renombrar.
- **Montar en el Finder** (con FlyFUSE o MacFUSE): la compartida aparece como un disco y cualquier programa abre y guarda en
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
| 2 | Montar en el Finder con MacFUSE 2.0.3 | Probada en el G5 (también con FlyFUSE) |
| 3 | 0.2: servidores y discos guardados, varios servidores a la vez, montar al abrir, `servidor:puerto`, errores en castellano; monta servidores que no dan el espacio libre | Probado en el G5 contra un servidor SMB 2 de pruebas; falta la prueba con NAS reales |

## Compilar

En el Mac PowerPC (Xcode 3.1.4, sin sudo), con el código de la release `libsmb2-7.0.0` descomprimido:
```
./compilar.sh <carpeta de libsmb2-7.0.0>      # libsmb2.a, prueba-smb y «FlyShare PPC.app»
./crear-dmg.sh <carpeta de libsmb2-7.0.0>     # build/FlyShare-PPC-<versión>.dmg
build/prueba-smb smb://usuario@servidor/       # prueba en Terminal: compartidas, o una carpeta con /compartida/
```
`flyshare-montar` solo se compila si MacFUSE está instalado (usa su libfuse); sin él, la app funciona igual pero sin
montar. `libsmb2/config.h` sustituye al que genera CMake. El icono: `recursos/` (`hacer-icns.py`); los
discos montados llevan el de FlyFUSE (`FlyFUSE-disco.icns`, copia de `../FlyFUSE/recursos`).

Nuestro código, licencia MIT (`../LICENSE`). libsmb2 va enlazada en estático (LGPL 2.1): su código y este guion
permiten volver a enlazar la app con otra libsmb2. Cada release lleva adjunto el tarball exacto de libsmb2 compilado.
