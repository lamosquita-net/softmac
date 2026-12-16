# G5 — entorno de desarrollo (codeG5, 16-12-2026)

Inventario técnico de un Power Mac G5 de desarrollo, sacado por SSH con una sola sesión. Es la base para las utilidades nativas de
`PowerPC/`: ratón, cortafuegos de salida y SMB 2/3. Son utilidades propias, aparte de FlyWeb.

## 1. Máquina y sistema

| Dato | Valor |
|---|---|
| Modelo | PowerMac11,2: 970MP de doble núcleo a 2,0 GHz, `hw.cpu64bit_capable = 1` |
| Sistema | **Sorbet Leopard**: `sw_vers` 10.5.9 (9L31b), Darwin 9.8.0, `xnu-1228.15.4~1/RELEASE_PPC` |
| Shell | bash 4.3.30 (la de Sorbet) |
| Herramientas de serie | OpenSSL 0.9.7l, curl 7.16.4 (solo TLS 1.0: no sirven para bajar nada de la web actual), OpenSSH 5.2p1, Python 2.5.1, Perl 5.8.8 |

## 2. Acceso por SSH

- Con la «Sesión remota» activa, el G5 se anuncia por Bonjour (`_ssh._tcp`): conviene llamarlo por su nombre `.local`, no por IP, si la IP la da el DHCP.
- El servidor es **OpenSSH 5.2**. Con el cliente OpenSSH 9.9 de macOS 15 el intercambio de claves ya se negocia sin
  tocar nada (`diffie-hellman-group-exchange-sha256`, `aes128-ctr`, `umac-64`). Solo hay que habilitar
  `ssh-rsa`, para la clave del servidor y para la de usuario.
- La clave es **RSA de 4096 bits**, propia del agente, porque Leopard no admite ed25519. Entrada en `~/.ssh/config`
  del Mac de trabajo:

  ```
  Host g5
    HostName <nombre Bonjour del G5>.local
    IdentityFile ~/.ssh/codeg5_rsa
    IdentitiesOnly yes
    HostKeyAlgorithms +ssh-rsa
    PubkeyAcceptedAlgorithms +ssh-rsa
  ```
- La clave se instala desde el Mac moderno; la contraseña del G5 la teclea solo su usuario:
  `cat ~/.ssh/codeg5_rsa.pub | ssh g5 'mkdir -p .ssh && chmod 700 .ssh && cat >> .ssh/authorized_keys && chmod 600 .ssh/authorized_keys'`.

## 3. Xcode y compiladores

- **Xcode 3.1.4** (build 9M2809, DevToolsCore-1204.0) está **instalado** en `/Developer`. `xcode-select` apunta a
  `/Developer`. Imagen de instalación: `xcode314_2809_developerdvd.dmg`.
  Paquetes instalados: herramientas de línea de órdenes, SDK, gcc 3.3, 4.0 y 4.2, y Extras.
- **Compiladores en el PATH:** `gcc`/`g++` (= 4.0.1, build 5493), `gcc-4.2`/`g++-4.2` (4.2.1, build 5577) y
  `xcodebuild`, `make`, `as`, `ld`, `lipo`, `otool`, `libtool` y `gdb`. En `/Developer/usr/bin` también está
  **llvm-gcc-4.2**. **No hay clang.**
- **SDK:** `MacOSX10.5.sdk` (ppc7400, ppc64, i386, x86_64), `MacOSX10.4u.sdk` (ppc, ppc64, i386, x86_64) y
  `MacOSX10.3.9.sdk` (solo ppc).
- **Arquitecturas del sistema:** `libSystem`, Cocoa y AppKit traen **ppc7400 y ppc64**.

## 4. Hallazgo: Cocoa de 64 bits no arranca en Sorbet

`/usr/lib/libsqlite3.0.dylib` es de Sorbet (fechada en 2022) y trae **solo ppc7400**. CFNetwork la necesita, y Cocoa
carga CFNetwork. Por eso **cualquier proceso ppc64 que use Cocoa muere al arrancar**:

```
dyld: Library not loaded: /usr/lib/libsqlite3.0.dylib
  Referenced from: .../CFNetwork.framework/Versions/A/CFNetwork
  Reason: no suitable image found.  Did find:
	/usr/lib/libsqlite3.0.dylib: mach-o, but wrong architecture
```

**Consecuencia:** las apps y los paneles de preferencias de las utilidades se compilan en **32 bits (`-arch ppc`)**.
El código en C sin Cocoa puede ser ppc64. Las kext van en ppc, como el núcleo de PPC.

**Arreglado (16-12-2026):** `PowerPC/libsqlite3/` añade la parte ppc64 (SQLite 3.7.12, mismas opciones) a la biblioteca de
Sorbet sin tocar su parte de 32 bits. Instalada y probada: Cocoa arranca en 64 bits. Las utilidades siguen en 32 bits
para servir también en G4 y en Sorbet sin el arreglo.

## 5. Pruebas de compilación (`PowerPC/pruebas/hola/`)

`compilar.sh` usa `gcc-4.2` con `-isysroot /Developer/SDKs/MacOSX10.5.sdk -mmacosx-version-min=10.5`:

```
Hola desde C en el G5 (ppc, 32 bits, big-endian)
Hola desde C en el G5 (ppc64, 64 bits, big-endian)
Cocoa OK: AppKit 949.5, 32 bits, ventana visible
```

- La prueba de C genera un binario universal ppc + ppc64 y lo ejecuta en las dos arquitecturas.
- La de Cocoa es una app con `LSUIElement`: no se activa ni roba el foco. Muestra una ventana flotante 3 s y sale.
- **Por SSH, `open` falla** (`LSOpenFromURLSpec` -10810), pero el ejecutable lanzado directamente sí llega al
  WindowServer si el mismo usuario tiene la sesión gráfica abierta. Basta para hacer pruebas por SSH.

## 6. Gestores de paquetes

No hay **MacPorts** (`/opt/local`), **Tigerbrew** ni **Fink** (`/sw`). Además, las herramientas del sistema no hablan TLS moderno: las fuentes de terceros
(`libsmb2`, MacFUSE para PPC…) hay que bajarlas en el Mac moderno y pasarlas al G5 por SSH.

## 7. Extensiones del kernel (kext)

- **Se pueden cargar:** `kern.securelevel = 0`, sin `boot-args`, y Leopard no exige firma de kext. Hay 97 cargadas
  (`kextstat`) y 240 en `/System/Library/Extensions`. `/Library/Extensions` no existe en 10.5, así que las de
  terceros van también en `/System/Library/Extensions`.
- **Kext de terceros que conviene revisar antes:** las de **USB Overdrive** (`com.usboverdrive.driver.hid`), que la
  utilidad de ratón sustituye, y la NKE de filtro de sockets de **Little Snitch 2** (`at.obdev.nke.LittleSnitch`),
  que chocaría con el cortafuegos propio. Si están, se quitan antes de instalar las utilidades (con `sudo`, a cargo
  del usuario, y moviéndolas a una carpeta de cuarentena, no borrándolas).

## 8. Periféricos y red (para las utilidades)

- **Ratón:** cualquier ratón USB HID estándar (`PrimaryUsage` 2); en las pruebas, uno de 3 botones con rueda.
- **Sistemas de ficheros:** `smbfs` (SMB1), `afpfs`, `nfs`, `webdav` y `ftp` en `/System/Library/Filesystems`.
  `mount_afp`, `mount_nfs`, `mount_smbfs` y `smbclient` (Samba de Leopard) están en el PATH. Leopard solo habla SMB1:
  con servidores que ya no lo admiten, AFP, NFS o SFTP son las vías provisionales que hay que probar (utilidad 3).

## 9. Pendiente

- Utilidad 2 (cortafuegos): diseño y riesgos de la kext antes de escribir código.
- Utilidad 3 (SMB 2/3): probar AFP, NFS y SFTP antes de portar `libsmb2`.
- `libsqlite3` en ppc64 (§4), si se decide.
