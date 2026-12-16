# G5 — utilidades nativas para el Power Mac G5 (Sorbet Leopard)

Utilidades propias para un Power Mac G5 (PowerMac11,2) con Sorbet Leopard (Mac OS X 10.5.8 modernizado). Son aparte
de FlyWeb y aparte del objetivo Mojave/Intel del resto del repo. Las lleva el agente **codeG5**.

| Utilidad | Estado |
|---|---|
| 1. Ratón (`RatonG5/`): rueda (sentido, suave/por líneas), botones, velocidad y aceleración. Sustituye a USB Overdrive | 0.3.2 en pruebas: rueda, velocidad, botones y curva propia |
| 2. Cortafuegos de salida por aplicación, configurable como LuLu (kext con filtro de sockets) | Pendiente |
| 3. SMB 2/3 para escribir en Sequoia, Google Drive y el NAS | Pendiente |

- `docs/entorno.md`: inventario de la máquina, Xcode 3.1.4, compiladores, SDK y kext.
- `pruebas/hola/`: «hola mundo» en C (ppc + ppc64) y en Cocoa (ppc).

Compilación: Xcode 3.1.4 / `gcc-4.2` en el propio G5, SDK 10.5. **Cocoa solo en 32 bits** (ver `docs/entorno.md` §4).
