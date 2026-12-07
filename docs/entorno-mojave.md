# Máquinas y entorno de compilación

Máquinas de referencia:

| Máquina | CPU | RAM | Sistema | Uso |
|---|---|---|---|---|
| MacPro7,1 | Xeon W Cascade Lake, 16 núcleos / 32 hilos (con AVX-512), SSD PCIe 2 TB | 96 GB | macOS 15 Sequoia, Xcode 26.3 | **host principal**: compila FlyWeb para Mac (Chromium 156, motor 158; rama `local/330`) y trabajo diario |
| MacPro6,1 | Xeon E5 Ivy Bridge, 12 núcleos / 24 hilos (con AVX) | 64 GB | Mojave 10.14, Xcode 11.3.1 | probar FlyWeb en Mojave; compilar BackupDrive y apps Cocoa |
| MacPro5,1 | 2× Xeon Westmere, 8 núcleos / 16 hilos (sin AVX) | 48 GB | Mojave 10.14 | pruebas de «peor caso»: sin AVX y GPU antigua |
| PC con Ubuntu | x86_64 | — | Ubuntu | compila, empaqueta y prueba FlyWeb para Linux |

## FlyWeb en la MacPro7,1

- Versión actual: **3.3.0**, ramas `local/330` (brave-core) y `local/330-chromium` (Chromium 156, con el motor web al
  nivel de Chrome 158).
- Se compila con el **Xcode 26.3 del sistema** y su SDK, con `mac_deployment_target` y `mac_min_system_version` en
  **10.14**, solo `x86_64`.
- Los shaders internos de Metal de ANGLE se compilan con el `metal` de **Xcode 15.4**, guardado aparte junto a los demás
  SDK antiguos (no se instala como Xcode del sistema).
- Guion único de compilación para Mac y Linux: [`FlyWeb/tools/release-3x/`](../FlyWeb/tools/release-3x/README.md).
  Ver también [`FlyWeb/README.md`](../FlyWeb/README.md).

## Herramientas en Mojave (MacPro6,1 / 5,1)

- Xcode 11.3.1 + Command Line Tools 11.3.1 (SDK 10.15). Todo se compila con
  `MACOSX_DEPLOYMENT_TARGET=10.14` y solo para `x86_64`.
- **Go 1.20.14**: es la última versión de Go que funciona en Mojave (Go 1.21 exige 10.15).
  Instalador: `go1.20.14.darwin-amd64.pkg` desde <https://go.dev/dl/>.
  No actualizar Go en estas máquinas.

Comprobar:

```sh
xcodebuild -version        # Xcode 11.3.1
go version                 # go1.20.14 darwin/amd64
```

## Limitaciones conocidas

- **FlyWeb:** Xcode 11.3.1 no sirve para Chromium 156, así que se compila en la MacPro7,1 y se prueba en Mojave.
- **MacPro5,1:** no tiene AVX. Cualquier binario que se distribuya debe compilarse sin exigir AVX; el paso `revisar` de
  `flyweb-release.sh` lo comprueba.
