# Soft PowerMac | Software nativo para Mac OS X en PowerPC

Utilidades propias para Power Mac G5 y G4 con Mac OS X 10.5 Leopard (también Sorbet Leopard) y 10.4 Tiger. Siguen la
idea de softmac: que las máquinas que Apple dejó atrás sigan siendo útiles hoy. Son aparte de FlyWeb y del objetivo
Mojave/Intel del resto del repo. Las lleva el agente **codeG5**.

| Utilidad | Estado |
|---|---|
| 1. Ratón (`RatonG5/`): rueda (sentido, suave/por líneas), botones, velocidad y aceleración. Sustituye a USB Overdrive | 0.4 ([release `ratong5-0.4`](https://github.com/lamosquita-net/softmac/releases/tag/ratong5-0.4)): rueda, velocidad, botones, curva propia, red de seguridad e instalador (DMG) |
| 2. Cortafuegos de salida por aplicación, configurable como LuLu: **Sentinel** (`Sentinel/`, kext con filtro de sockets) | 0.4.1: instalador DMG, aviso, ventana de reglas y ajustes; probada en el G5 ([release](https://github.com/lamosquita-net/softmac/releases/tag/sentinel-0.4.1)) |
| 3. SMB 2/3 para servidores y NAS actuales: **FlyShare PPC** (`SMB/`, con libsmb2) | 0.2.2: app para navegar, subir y bajar, y montaje en el Finder con FlyFUSE o MacFUSE 2.0.3; probada en el G5 ([release](https://github.com/lamosquita-net/softmac/releases/tag/flyshareppc-0.2.2)) |
| 4. Sistemas de archivos en el Finder: **FlyFUSE-ppc** (`FlyFUSE/`, hasta la 0.6 «FlyFUSE», nuestro FUSE a partir de MacFUSE 2.0.3), con exFAT, NTFS y ext4 en un solo instalador | 0.7: exFAT y NTFS, para leer y escribir; ext2, ext3 y ext4, solo para leer; formatea, verifica y repara desde la Utilidad de Discos; lleva una app y un panel de Preferencias del Sistema; probada en el G5 ([release](https://github.com/lamosquita-net/softmac/releases/tag/flyfuse-ppc-0.7)). Pendiente: escribir en ext4 |
| Arreglo: `libsqlite3/` con la parte ppc64 que le falta a la de Sorbet, para que Cocoa arranque en 64 bits | Hecho y probado; [release `libsqlite3-ppc64-3.7.12`](https://github.com/lamosquita-net/softmac/releases/tag/libsqlite3-ppc64-3.7.12) |
| FlyWeb para el G5: cadena de compilación (`cadena/`), Rust (`rust/`) y motor de JavaScript V8 (`v8/`) | En estudio: `d8` 13.6 funciona en el G5 con JIT |

## Máquinas de prueba

| Modelo | Sistema | Estado |
|---|---|---|
| Power Mac G5 (PowerMac11,2, 970MP de doble núcleo) | Sorbet Leopard 10.5.9 | Probado: Ratón G5 0.4; libsqlite3 ppc64 (Cocoa en 64 bits); Sentinel 0.4.1; FlyShare PPC 0.2.2; FlyFUSE-ppc 0.7 |
| Power Mac G4 | Mac OS X 10.4 Tiger | Pendiente: Ratón G5 0.4 se compila para 10.4, sin probar todavía |

## Documentación

- `docs/entorno.md`: inventario de la máquina, Xcode 3.1.4, compiladores, SDK y kext.
- `pruebas/hola/`: «hola mundo» en C (ppc + ppc64) y en Cocoa (ppc).

Compilación: Xcode 3.1.4 / `gcc-4.2` en el propio G5, SDK 10.5. Las utilidades van en 32 bits (`ppc`) para que sirvan
también en G4 y en Sorbet sin el arreglo de `libsqlite3/`; con él, Cocoa ya arranca en 64 bits (ver `docs/entorno.md` §4).
