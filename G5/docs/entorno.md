# G5 — entorno de desarrollo (codeG5, 16-12-2026)

Inventario del Power Mac G5 de Titín, sacado por SSH con una sola sesión. Es la base para las utilidades nativas de
`G5/`: ratón, cortafuegos de salida y SMB 2/3. Son utilidades propias, aparte de FlyWeb.

## 1. Máquina y sistema

| Dato | Valor |
|---|---|
| Modelo | PowerMac11,2: 970MP de doble núcleo a 2,0 GHz, `hw.cpu64bit_capable = 1` |
| Memoria | `hw.memsize` = 15 032 385 536 bytes (14 GiB visibles para el sistema) |
| Sistema | **Sorbet Leopard**: `sw_vers` 10.5.9 (9L31b), Darwin 9.8.0, `xnu-1228.15.4~1/RELEASE_PPC` |
| Shell | bash 4.3.30 (la de Sorbet) |
| Disco | Arranque de 931 GiB con **896 GiB libres** (4 % usado) |
| Herramientas de serie | OpenSSL 0.9.7l, curl 7.16.4 (solo TLS 1.0: no sirven para bajar nada de la web actual), OpenSSH 5.2p1, Python 2.5.1, Perl 5.8.8 |
| Reloj | Va unos 100 s por detrás del Mac de Sequoia (lo avisa `tar`). No afecta a nada de lo hecho |

## 2. Acceso por SSH

- La «Sesión remota» ya estaba activa. El G5 se anuncia por Bonjour (`_ssh._tcp`) y se le llama por su nombre `.local`, no por IP, porque la IP la da el DHCP.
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
- La clave se instala desde el Mac moderno. Así la contraseña del G5 la teclea solo Titín:
  `cat ~/.ssh/codeg5_rsa.pub | ssh g5 'mkdir -p .ssh && chmod 700 .ssh && cat >> .ssh/authorized_keys && chmod 600 .ssh/authorized_keys'`.

## 3. Xcode y compiladores

- **Xcode 3.1.4** (build 9M2809, DevToolsCore-1204.0) está **instalado** en `/Developer`. `xcode-select` apunta a
  `/Developer`. La imagen de instalación (`xcode314_2809_developerdvd.dmg`) sigue en la carpeta de usuario.
  Paquetes instalados: herramientas de línea de órdenes, SDK, gcc 3.3, 4.0 y 4.2, y Extras.
- **Compiladores en el PATH:** `gcc`/`g++` (= 4.0.1, build 5493), `gcc-4.2`/`g++-4.2` (4.2.1, build 5577) y
  `xcodebuild`, `make`, `as`, `ld`, `lipo`, `otool`, `libtool` y `gdb`. En `/Developer/usr/bin` también está
  **llvm-gcc-4.2**. **No hay clang.**
- La pieza que faltaba en `g5-viabilidad.md` (§9, punto 1) ya consta: **sí hay compilador**.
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
El código en C sin Cocoa puede ser ppc64. Las kext van en ppc, como el núcleo de PPC. Arreglar la biblioteca supondría
cambiar un fichero del sistema que trae Sorbet, y eso no está propuesto.

## 5. Pruebas de compilación (`G5/pruebas/hola/`)

`compilar.sh` usa `gcc-4.2` con `-isysroot /Developer/SDKs/MacOSX10.5.sdk -mmacosx-version-min=10.5`:

```
Hola desde C en el G5 (ppc, 32 bits, big-endian)
Hola desde C en el G5 (ppc64, 64 bits, big-endian)
Cocoa OK: AppKit 949.5, 32 bits, ventana visible
```

- La prueba de C genera un binario universal ppc + ppc64 y lo ejecuta en las dos arquitecturas.
- La de Cocoa es una app con `LSUIElement`: no se activa ni roba el foco. Muestra una ventana flotante 3 s y sale.
- **Por SSH, `open` falla** (`LSOpenFromURLSpec` -10810), pero el ejecutable lanzado directamente sí llega al
  WindowServer si Titín tiene la sesión gráfica abierta. Basta para hacer pruebas por SSH.

## 6. Gestores de paquetes

No hay **MacPorts** (`/opt/local`), **Tigerbrew** ni **Fink** (`/sw`). En `/usr/local/bin` solo están `about`,
`shadowless`, `stuff` y `unstuff`. Además, las herramientas del sistema no hablan TLS moderno: las fuentes de terceros
(`libsmb2`, MacFUSE para PPC…) hay que bajarlas en el Mac moderno y pasarlas al G5 por SSH.

## 7. Extensiones del kernel (kext)

- **Se pueden cargar:** `kern.securelevel = 0`, sin `boot-args`, y Leopard no exige firma de kext. Hay 97 cargadas
  (`kextstat`) y 240 en `/System/Library/Extensions`. `/Library/Extensions` no existe en 10.5, así que las de
  terceros van también en `/System/Library/Extensions`.
- **Kext de terceros ya cargadas** (las únicas que no son de Apple):
  - `com.usboverdrive.driver.hid` 3.0.1: **USB Overdrive**, la que va a sustituir la utilidad de ratón. Su panel está
    en `/Library/PreferencePanes`.
  - `at.obdev.nke.LittleSnitch` 2.1.05: **Little Snitch 2**, una NKE de filtro de sockets. Tiene además
    `littlesnitchd` y dos agentes en `/Library/LaunchAgents` y `/Library/LaunchDaemons`. Es el cortafuegos de pago
    «que ya no funciona». **Sigue cargado en el núcleo:** el cortafuegos propio tendrá que convivir con él o
    reemplazarlo, y quitarlo es una decisión de Titín.
- Otras piezas instaladas que tocan el sistema: **Application Enhancer** (`/Library/PreferencePanes`), SwitchResX y
  servicios de Adobe CS4.

## 8. Periféricos y red (para las utilidades)

- **Ratón:** Logitech «USB Optical Mouse», HID estándar (`PrimaryUsage` 2). **Teclado:** Trust Keyboard.
- **Sistemas de ficheros:** `smbfs` (SMB1), `afpfs`, `nfs`, `webdav` y `ftp` en `/System/Library/Filesystems`.
  `mount_afp`, `mount_nfs`, `mount_smbfs` y `smbclient` (Samba de Leopard) están en el PATH. Hay ahora mismo una
  unidad del NAS montada por SMB1.
- **En la red local**, el NAS se anuncia por **AFP** (`_afpovertcp._tcp`) además de SMB. Es la primera vía
  provisional que hay que probar para escribir en él (utilidad 3).

## 9. Pendiente

- Utilidad 1 (ratón): diseño propuesto a Titín, a la espera de su sí.
- Utilidad 2 (cortafuegos): decidir antes qué se hace con la NKE de Little Snitch 2 que sigue cargada.
- Utilidad 3 (SMB 2/3): probar AFP contra el NAS, y SFTP/AFP/NFS contra el Mac de Sequoia, antes de portar nada.
