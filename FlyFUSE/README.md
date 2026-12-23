# FlyFUSE para Mac Intel

Para leer y **escribir** desde el Finder en discos de Windows (**NTFS**) y de Linux (**ext2, ext3 y ext4**), sin instalar macFUSE ni
extensiones del núcleo.

> **En estudio.** Todavía no hay nada que instalar. No uses el prototipo con discos de verdad: solo se ha probado con imágenes de disco.

## Estado

| Parte | Cómo está |
|---|---|
| NTFS, leer y escribir | Prototipo. Pasa 19 de 19 pruebas con imágenes, montadas con el servidor local |
| Conexión por **FSKit** (macOS 15.4 o posterior) | Módulo de solo lectura. Compila, **sin ejecutar**: necesita firma |
| Conexión por **servidor local** (para Mojave) | Funciona en macOS 15. Compila para 10.14, **sin probar** allí |
| ext2/3/4 | Solo estudiado |
| Apple Silicon | Compila, **sin probar** |

El porqué de cada decisión, las medidas y las fases están en [`docs/ESTUDIO.md`](docs/ESTUDIO.md).

## Qué comparte con la versión PowerPC

[`PowerPC/FlyFUSE`](../PowerPC/FlyFUSE/) es la versión para Leopard, y funciona de otra manera: usa una extensión del núcleo. De momento las dos
comparten los fuentes de ntfs-3g. La idea es que compartan también `prototipo/nucleo`: motores, avisos de seguridad y reglas de solo lectura.

## Compilar y probar

Hace falta Xcode con el SDK de macOS 15.4 o posterior, y la carpeta `PowerPC/FlyFUSE/fuente/ntfs-3g` de este repositorio.

    prototipo/compilar.sh                 # todo queda en build/; no instala ni firma nada
    prototipo/pruebas/funcional.sh        # 19 pruebas; crea y monta una imagen propia
    prototipo/pruebas/peligro.sh          # hibernación y corte a media escritura
    prototipo/pruebas/velocidad.sh 1024   # velocidad montado, con 1 GB; necesita unos 10 GB libres
    prototipo/pruebas/dispositivo.sh      # vía con memoria intermedia frente a vía directa

| Carpeta | Qué es |
|---|---|
| `prototipo/nucleo` | Interfaz común (`flyvol.h`) y motor NTFS |
| `prototipo/nfs` | Servidor local. Solo escucha en `127.0.0.1`, pero acepta a cualquier programa del mismo Mac: solo para pruebas |
| `prototipo/fskit` | Módulo FSKit |
| `prototipo/pruebas` | Baterías de pruebas y medidas |

## Licencia

**GPL 2 o posterior** ([`LICENSE`](LICENSE)), la de [ntfs-3g](https://github.com/tuxera/ntfs-3g), de Tuxera y otros autores, que se usa sin modificar.
macFUSE, Paragon, Windows y NTFS son marcas de sus dueños; FlyFUSE no tiene relación con ellos.
