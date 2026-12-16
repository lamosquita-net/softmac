# G5 — utilidades nativas para Mac OS X en PowerPC

Utilidades propias para Power Mac G5 y G4 con Mac OS X 10.5 Leopard (también Sorbet Leopard) y 10.4 Tiger. Siguen la
idea de softmac: que las máquinas que Apple dejó atrás sigan siendo útiles hoy. Son aparte de FlyWeb y del objetivo
Mojave/Intel del resto del repo. Las lleva el agente **codeG5**.

| Utilidad | Estado |
|---|---|
| 1. Ratón (`RatonG5/`): rueda (sentido, suave/por líneas), botones, velocidad y aceleración. Sustituye a USB Overdrive | 0.4 ([release `ratong5-0.4`](https://github.com/lamosquita-net/softmac/releases/tag/ratong5-0.4)): rueda, velocidad, botones, curva propia, red de seguridad e instalador (DMG) |
| 2. Cortafuegos de salida por aplicación, configurable como LuLu (kext con filtro de sockets) | Pendiente |
| 3. SMB 2/3 para escribir en servidores actuales (macOS moderno, NAS) | Pendiente |

## Máquinas de prueba

| Modelo | Sistema | Estado |
|---|---|---|
| Power Mac G5 (PowerMac11,2, 970MP de doble núcleo) | Sorbet Leopard 10.5.9 | Probado: Ratón G5 0.4 |
| Power Mac G4 | Mac OS X 10.4 Tiger | Pendiente: Ratón G5 0.4 se compila para 10.4, sin probar todavía |

## Documentación

- `docs/entorno.md`: inventario de la máquina, Xcode 3.1.4, compiladores, SDK y kext.
- `pruebas/hola/`: «hola mundo» en C (ppc + ppc64) y en Cocoa (ppc).

Compilación: Xcode 3.1.4 / `gcc-4.2` en el propio G5, SDK 10.5. **Cocoa solo en 32 bits** (ver `docs/entorno.md` §4).
