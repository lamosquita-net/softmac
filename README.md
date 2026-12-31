# softmac

Software para Macs que Apple ha dejado atrás, en un único repositorio.

- **Objetivo garantizado:** macOS 10.14 Mojave, Mac Intel de 64 bits (x86_64).
- **Debería funcionar:** macOS 10.15 a 12 Monterey, sin garantía.
- **FlyWeb también para Linux:** Ubuntu 22.04 o superior y Debian 12 o superior, PC de 64 bits (amd64).
- **Soft PowerMac | Software nativo para Mac OS X en PowerPC:** 10.5 Leopard y 10.4 Tiger en Power Mac G5 y G4 (carpeta [`PowerPC/`](PowerPC/)).

## Proyectos

| Carpeta | Qué es | Base | Licencia |
|---|---|---|---|
| [`FlyWeb/`](FlyWeb/) | Navegador actual para Mojave (y Linux) | [Brave](https://github.com/brave/brave-core) sobre Chromium 156, con el motor web al nivel de Chrome 158 y sin los servicios de Brave | MPL-2.0 (Brave) + BSD-3 y terceros (Chromium) |
| [`FlyHand/`](FlyHand/) | Plugin de Illustrator para abrir documentos de FreeHand 3 a 11/MX | [libfreehand](https://wiki.documentfoundation.org/DLP/Libraries/libfreehand) | MPL-2.0 |
| [`FontFly/`](FontFly/) | Editor de tipografías en castellano: dibujar letras o pegarlas de Illustrator, kerning, pesos, ligaduras y conversión de Type 1 y otras a OTF, TTF y WOFF2. Beta ([descarga](https://github.com/lamosquita-net/softmac/releases/tag/fontfly-0.11)) | código propio, con [fontTools](https://github.com/fonttools/fonttools) | MIT |
| [`FlyFUSE/`](FlyFUSE/) | Leer, escribir y formatear discos NTFS y ext2/3/4 desde el Finder, de Mojave en adelante ([descarga](https://github.com/lamosquita-net/softmac/releases/tag/flyfusemac-1.0)) | [ntfs-3g](https://github.com/tuxera/ntfs-3g), [e2fsprogs](https://e2fsprogs.sourceforge.net) y código propio | GPL-2.0 o posterior |
| [`BackupDrive/`](BackupDrive/) | Copia de seguridad bidireccional con Google Drive | fork de [rclone](https://rclone.org) v1.67.0 (`bisync`) | MIT |
| [`PowerPC/`](PowerPC/) | Soft PowerMac, software nativo para Mac OS X en PowerPC: [Ratón G5](PowerPC/RatonG5/) (rueda, botones y velocidad del ratón; [descarga](https://ppc.lamosquita.net/)) y [libsqlite3 ppc64](PowerPC/libsqlite3/) para que Cocoa arranque en 64 bits en Sorbet Leopard. Próximamente, [Sentinel](PowerPC/Sentinel/) (cortafuegos de salida) y SMB 2/3 | código propio | MIT |
| [`Alcurnia/`](Alcurnia/) | Alcurnia, programa de genealogía con interfaz propia para Mac. Prototipo 0.0.24: árbol, fichas, fotos, documentos, fuentes, PDF y ADN (también comparar dos ficheros en bruto sacar los grupos paterno y materno y calcular los orígenes); los datos no salen del ordenador | núcleo de [Gramps](https://github.com/gramps-project/gramps) | GPL-3.0 o posterior |

## FlyWeb

Navegador basado en Chromium 156 y Brave, con el motor web al nivel de Chrome 158 (versión 3.3.0) y los parches de seguridad de Chromium y V8 portados en cada versión.
Funciona en Mojave, que las versiones oficiales de Chrome y Brave ya no soportan.

- **Descarga, novedades y ayuda:** [flyweb.lamosquita.net](https://flyweb.lamosquita.net/). Allí está la última
  versión publicada para Mac (DMG firmado y notarizado por Apple) y para Linux (`.deb` y repositorio apt).
- **Actualizaciones:** en Mac avisa la propia app; en Linux llegan por `apt`.
- **Código:** Chromium es demasiado grande para este repositorio. El código del navegador vive en dos forks públicos,
  con una rama por versión:
  [`lamosquita-net/brave-core`](https://github.com/lamosquita-net/brave-core) (`local/<versión>`, por ejemplo
  `local/330` para la 3.3.0) y [`lamosquita-net/chromium`](https://github.com/lamosquita-net/chromium)
  (`local/<versión>-chromium`). En [`FlyWeb/`](FlyWeb/) están la documentación, los parches, las herramientas de
  compilación y publicación, y la web.

## Licencias

**Cada software va con su propia licencia**, la que herede de su proyecto de origen:
[`FlyWeb/LICENSE`](FlyWeb/LICENSE) (MPL-2.0), [`FlyHand/LICENSE`](FlyHand/LICENSE) (MPL-2.0),
[`FlyFUSE/LICENSE`](FlyFUSE/LICENSE) (GPL-2.0 o posterior),
[`BackupDrive/LICENSE`](BackupDrive/LICENSE) (MIT), [`FontFly/LICENSE`](FontFly/LICENSE) (GPL-3.0 o posterior), [`PowerPC/LICENSE`](PowerPC/LICENSE) (MIT) y
[`Alcurnia/LICENSE`](Alcurnia/LICENSE) (GPL-3.0 o posterior). El [`LICENSE`](LICENSE) (MIT) de la raíz cubre solo el código
propio del repositorio que no esté en una carpeta con licencia propia (documentación, scripts comunes).

## Organización del repositorio

- [`docs/`](docs/): directivas, tareas y notas de trabajo comunes. El entorno de compilación está en
  [`docs/entorno-mojave.md`](docs/entorno-mojave.md).
- `buzon/` y `COORDINACION/`: notas de trabajo entre los equipos que preparan cada versión.
- `vigia/`: guiones que avisan de los cambios en los forks y en este repositorio.
- La disposición en disco (git en local, ficheros de trabajo en red) está en [`CLAUDE.md`](CLAUDE.md).
