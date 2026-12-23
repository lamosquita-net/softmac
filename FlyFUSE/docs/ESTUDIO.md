# FlyFUSE para Mac Intel: estudio

23-12-2026 · Medido en un Mac Intel con macOS 15.8.3, Xcode 26.3 (SDK 26.2)

## Resumen

FlyFUSE quiere que un Mac lea y escriba desde el Finder en discos **NTFS** y **ext2/3/4**, sin macFUSE y sin extensión del núcleo.

**Propuesta:** un solo motor común, con dos formas de conectarlo a macOS.

| macOS | Conexión | Por qué |
|---|---|---|
| **15.4 o posterior** | **FSKit**, el sistema de Apple para esto | Los datos los mueve el propio macOS. No rebaja la seguridad del arranque |
| **10.14 Mojave** y posteriores sin FSKit | **Servidor local** (NFS dentro del propio Mac) | No necesita permiso de Apple |

- **Extensión del núcleo: descartada.** Exige un certificado especial que Apple solo ha dado a empresas y que ya es improbable que apruebe.
- **Velocidad.** Estos programas suelen abrir el disco por la vía «con memoria intermedia» de macOS, que en la prueba se queda en unos 50 MB/s.
  Por la vía directa, el mismo motor escribe entre 410 y 1.080 MB/s y lee entre 1.120 y 1.480 MB/s (bloques de 1 a 4 MB). Son discos virtuales sobre un SSD:
  **no es una promesa** para discos reales.
- **Seguridad de los datos.** Si el disco se corta a media escritura, ntfs-3g no deja ninguna marca. FlyFUSE la pone antes de escribir y la quita al
  expulsar bien. Con el disco marcado, o con Windows hibernado, no escribe.
- **Estado.** El prototipo NTFS lee y escribe imágenes de disco con el servidor local y pasa 19 de 19 pruebas. El módulo FSKit **compila para Intel y Apple
  Silicon, pero nunca se ha ejecutado**. La parte ext está solo estudiada. No se ha usado ningún disco real.

---

## 1. Cómo conectar con macOS

### FSKit

| Pregunta | Respuesta | Fuente |
|---|---|---|
| Desde cuándo | macOS 15.4. Algunas mejoras, desde 26.0 | Cabeceras del SDK (`FSKitDefines.h`) y [Apple](https://developer.apple.com/documentation/fskit) |
| Qué ofrece | Solo `FSUnaryFileSystem`: un disco, un volumen. Es lo que necesitamos | [Apple](https://developer.apple.com/documentation/fskit) |
| Permiso | `com.apple.developer.fskit.fsmodule`, con perfil de aprovisionamiento | [Apple](https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.developer.fskit.fsmodule) |
| Quién puede usarlo | Cuentas de pago, también para repartir con Developer ID. Las gratuitas, no. La tabla de Apple no menciona solicitud previa | [Tabla de Apple](https://developer.apple.com/help/account/reference/supported-capabilities-macos) |
| Activarlo | A mano, una vez: Ajustes → General → Ítems de inicio y extensiones → Extensiones del sistema de archivos | [mac-ext4](https://github.com/watzon/mac-ext4) |
| Seguridad de arranque | No se toca | [mac-ext4](https://github.com/watzon/mac-ext4) |

**Montaje automático: aquí hay una pega en macOS 15.** NTFS ya lo reclama el controlador de Apple, que solo lee.
- En **macOS 26**, el código abierto de Apple (`DAProbe.c`, DiskArbitration 535) aparta el NTFS de Apple y pregunta antes a los módulos FSKit.
- En **macOS 15** (DiskArbitration 490) no lo hace. En el programa de macOS 15.8.3 tampoco aparece ese texto.
- Salida probable: una ficha nuestra en `/Library/Filesystems` con prioridad sobre la de Apple, que mande el disco a FlyFUSE.
  xntfs [lo hace de forma temporal](https://github.com/HuanchuanTech/xntfs/blob/main/docs/macos15-compatibility.md) y usa detalles que Apple no documenta.
  **Hay que probarlo.** Plan B: un botón «Montar para escribir».
- Para **ext**, macOS no trae controlador, pero Paragon ExtFS se declara con prioridad 1: si está instalado, se quedará los discos.

**Velocidad en FSKit.** Hay dos formas de mover datos:
- *Por tramos* (`FSVolumeKernelOffloadedIOOperations`): el módulo dice en qué parte del disco está cada trozo y el núcleo lee y escribe. Apple la describe como
  la de mayor rendimiento, y mac-ext4 dice que sus ficheros grandes van a la velocidad del disco. **Es la que usaremos.**
- *Pasando los datos por el módulo*: más lenta. Un [proyecto ext4](https://github.com/damasonoyola/open_ext4_for_mac) que trabaja así publica 62,7 MB/s.

No he encontrado cifras oficiales de Apple. Lo flojo de FSKit, según varios proyectos, son los **muchos ficheros pequeños**.

**Límites que nos afectan**
- No hay forma de ordenar al disco que vacíe su memoria interna. Un corte de luz puede desordenar las últimas escrituras.
- macFUSE tiene [muchos fallos abiertos](https://github.com/macfuse/macfuse/issues) en su versión FSKit. Parte es de su traducción de FUSE, que nosotros no tendremos; parte puede ser de FSKit.
- Si se conecta el disco antes de iniciar sesión, puede no montarse solo: la activación es por usuario.

### Extensión del núcleo propia

[Respuesta de Apple, julio de 2026](https://developer.apple.com/forums/thread/837391): el «Developer ID» corriente no basta «y nunca ha bastado»; hace falta uno especial
(extensión `1.2.840.113635.100.6.1.18`), que solo se ha concedido a empresas y que ahora es improbable que se apruebe.
- Sin ella solo cargaría con SIP desactivado, algo que no debe exigirse para usar un disco.
- Técnicamente habría que rehacer para 64 bits `fuente/kext` (unas 14.000 líneas) y mantenerlo en cada macOS. Un fallo ahí tumba el Mac entero.
- No he podido confirmar en la documentación los pasos exactos para Intel: las páginas de Apple detallan sobre todo Apple Silicon.

### Servidor local (NFS)

macOS ya sabe montar discos de red NFS. FlyFUSE hace de «servidor» dentro del propio Mac y no sale de él.
- **A favor:** sin permiso de Apple, sin extensión, y sirve para sistemas antiguos. **Funciona hoy**: es lo que he usado para probar.
- **En contra:** los datos dan más vueltas; crea ficheros `._` para etiquetas y atributos; se ve como disco de red; y con un disco real necesita un ayudante con
  permiso de administrador.
- Pendiente de seguridad: el prototipo acepta a cualquier programa del mismo Mac. La versión real debe restringirlo.

SMB daría lo mismo con bastante más código. Descartado.

### ¿Comparten núcleo?

Sí. FSKit y el servidor local usan la misma pieza (`prototipo/nucleo`), que ya compila para macOS 10.14 en Intel.
Compilar no es probar: no se ha ejecutado en ningún macOS antiguo.

## 2. Motores

**NTFS: ntfs-3g, el que ya tenemos.** Completo y mantenido (2026.12.17). Dos defectos que FlyFUSE tapa por fuera, sin modificarlo:
- No marca el disco mientras escribe.
- Al reanudar el listado de una carpeta grande mira mal su mapa y da error. Con FUSE clásico no se nota; con FSKit sí. Lo cazó una prueba.

No escribe el diario de NTFS: por eso la marca de «sucio» es obligatoria.

**ext2/3/4:**

| Opción | Escribe | Usa el diario al escribir | Tramos (extents) | Licencia | Valoración |
|---|---|---|---|---|---|
| **lwext4** | Sí | **Sí** | Sí | BSD, con dos ficheros GPL 2 (el conjunto es GPL) | **Elegida.** Activa (nov. 2026), en C, también para PowerPC. Tiene fallos de seguridad abiertos con discos manipulados |
| fuse2fs / libext2fs | Sí | **No**: avisa de que no lo usa; solo recupera el pendiente | Sí | GPL 2 / LGPL 2 | Lo más maduro, pero peor ante un corte. Ideal para **revisar y formatear** (`e2fsck`, `mke2fs`) |
| mac-ext4 (Rust) | Sí | Sí | Sí | Apache 2.0 | Interesante, pero su autor avisa de que es muy nuevo. A vigilar |
| Linux dentro del módulo (xlinuxfs) | Sí | Sí | Sí | GPL 2 | El ext4 auténtico, pero muy pesado. Plan B |

Un proyecto que usa lwext4 cuenta [más de veinte fallos reales y 87 cambios](https://github.com/damasonoyola/open_ext4_for_mac). Conclusión: lwext4 sí,
pero **revisando cada prueba con `e2fsck`** y estudiando esos arreglos. Esta comparación sale de leer su código y documentación; no he ejecutado ningún motor ext.

**Licencias** (criterio técnico, no de abogado)
- Podemos repartirlo firmado con Developer ID. La GPL obliga a ofrecer el código completo, y el repositorio ya es público.
- ntfs-3g: las cabeceras de `libntfs-3g` dicen GPL 2 o posterior, así que FlyFUSE entero va con **GPL 2 o posterior**.
- Usar FSKit no choca: la GPL 2 exceptúa las bibliotecas que vienen con el sistema.
- La App Store es terreno discutido con GPL. No hace falta: no pasar por ella.
- Módulos separados para NTFS y ext, con los avisos de cada motor.

## 3. Velocidad

### Lo medido

Disco virtual (imagen propia sobre el SSD), 128 MB, dos pasadas (en la vía con memoria, la escritura es de una). MB/s:

| Operación, bloque | Vía con memoria (`/dev/diskN`) | Vía directa (`/dev/rdiskN`) |
|---|---|---|
| Copia en crudo, 1 MB, sin FlyFUSE (una pasada) | 49 | 1.094 |
| Escribir, 4 KB (motor) | 17 | 22 |
| Escribir, 128 KB (motor) | 49 | 389–398 |
| Escribir, 1 MB (motor) | 48 | 653–989 |
| Leer, 1 MB (motor) | 44–49 | 1.195–1.205 |

Montado de verdad, 1 GB y 1.000 ficheros de 4 KB. Cada lectura, con una copia nueva de la imagen:

| | Servidor local, 64 KB | Servidor local, 1 MB | NTFS de Apple (solo lee) |
|---|---|---|---|
| Leer 1 GB | 193–243 MB/s | 678 MB/s | 1.070–1.250 MB/s |
| Leer 1.000 pequeños | 1.620–1.810/s | 1.000–1.030/s | 680–780/s |
| 4.000 lecturas sueltas de 4 KB | 1.860–1.980/s | 1.450–1.470/s | 1.145/s |
| Escribir 1 GB y vaciar a disco | — | 420–460 MB/s | no escribe |
| Crear 1.000 pequeños | — | 41/s seguro · 420–540/s agrupado | no escribe |

«Seguro» vacía el disco tras cada fichero; «agrupado», cada 2 segundos. El dato de 678 es de una sola pasada: en las demás, la lectura salía ya de memoria.
**No** se ha medido: FSKit propio, Paragon, macFUSE ni ningún disco real.

### Dónde se pierde y cómo se evita

| Pérdida | Solución |
|---|---|
| **Vía con memoria intermedia**: unas 20 veces menos en la prueba | Vía directa. En FSKit no hace falta: escribe el núcleo |
| **Escrituras sin alinear**: tres de cada cuatro. La vía directa las rechaza | Capa que alinea a 4 KB. Hecha: quedan en 0 |
| **Idas y vueltas**: unas 4 operaciones de disco por escritura | Reservar el espacio de una vez y confirmar al final: de 1.034 a 274 operaciones en 256 MB. Hecho |
| **Bloque pequeño**: 64 KB de serie en el FUSE de la versión PowerPC | 1 MB. En el servidor local, unas 3 veces más rápido leyendo |
| **Vaciar tras cada fichero** | Agrupar cada pocos segundos, y vaciar siempre al expulsar |
| **Releer metadatos** | Memoria de 16 MB para ellos. Hecha |

### Prueba repetible

`prototipo/pruebas/velocidad.sh` (montado) y `dispositivo.sh` (motor solo). Para comparar con Paragon hará falta **un mismo disco de pruebas vacío**, mismo puerto,
tres pasadas por programa, desmontando entre pasadas, y anotar la mediana de: 1 GB seguido, 1.000 ficheros de 4 KB, 4.000 lecturas sueltas y listar 1.000.
Criterio: FlyFUSE vale si en ficheros grandes llega al menos al 80 % de la copia en crudo de ese disco.

## 4. Seguridad de los datos

Regla: **ante la duda, solo lectura y un aviso claro.**

| Caso | Qué hace FlyFUSE | Estado |
|---|---|---|
| NTFS sacado sin expulsar | Marca «sucio» antes de escribir; al volver no escribe y avisa | Probado, matando el programa a mitad |
| Windows hibernado o con inicio rápido | No escribe | Probado |
| NTFS ya marcado por Windows | No escribe; se ofrece revisarlo | Probado |
| Disco lleno | Da error y sigue funcionando | Probado |
| Ficheros comprimidos o cifrados de NTFS | No se modifican, para no dañarlos | En código, sin probar |
| ext con diario pendiente | Aplicarlo antes de montar; si falla, solo lectura | Diseño |
| ext con funciones desconocidas | Solo lectura o rechazo, diciendo cuál | Diseño |
| Zona del fichero reservada y sin escribir | Se lee como ceros, nunca restos de otros ficheros | Probado con huecos; queda repasar el último bloque de 4 KB en FSKit |

Falta por comprobar: `ntfsfix` es una revisión ligera. Antes de la 0.1 hay que pasar **`chkdsk` en un Windows** a imágenes escritas por FlyFUSE.
Tampoco se ha simulado un disco que se arranca de verdad, solo la muerte del programa.

## 5. Universal (Intel y Apple Silicon)

Todo compila para `x86_64` y `arm64`: motor, servidor local y módulo FSKit. Sin un Mac con chip M **no podemos probar** que arranque, ni la
velocidad, ni el comportamiento con páginas de memoria de 16 KB. Hasta entonces, la parte Apple Silicon se llamará «sin probar».

## 6. Qué se comparte con la versión PowerPC

```
nucleo/   común: una sola interfaz (flyvol.h), motores NTFS y ext, seguridad, alineación
frentes/  fskit/ (macOS 15.4+)   nfs/ (macOS anteriores)   fuse/ (PowerPC, el actual)
pruebas/  la misma batería y las mismas imágenes para todos
```

- **Común:** motores, marca de sucio, reglas de solo lectura, nombres con tilde, textos de avisos y licencias.
- **Propio de cada uno:** la conexión con el sistema, el instalador y la app.
- La versión PowerPC no cambia ahora. Más adelante se decide si adopta el núcleo; la vía directa y la marca de sucio ya le sirven.
- Falta comprobar el núcleo en un procesador big-endian y con el compilador de Leopard.

## 7. Fases

| Versión | Qué trae | Se da por buena si |
|---|---|---|
| **0.0** Prueba de llave | Módulo NTFS de solo lectura, firmado, en un Mac con macOS 15 | Se activa y abre una imagen |
| **0.1** | **NTFS para leer y escribir con FSKit**, con marca de sucio y avisos; montaje con un botón y, si la ficha funciona, automático | Batería completa, `chkdsk` limpio y comparativa de velocidad en un disco de pruebas |
| **0.2** | ext2/3/4 con lwext4 | `e2fsck` limpio tras cada prueba |
| **0.3** | Mojave: el servidor local, con su ayudante de administrador | La misma batería allí |
| **0.4** | App con formatear y revisar | |
| **1.0** | Instalador, desinstalador y notarización | |

La 0.0 va primero porque despeja lo único que no puedo comprobar solo: que macOS acepta el módulo firmado.

## 8. Riesgos

| Riesgo | Qué hacer |
|---|---|
| En macOS 15 el NTFS de Apple se adelanta | Ficha propia; si no, botón; macOS 26 lo resuelve |
| FSKit es joven y tiene fallos | Prototipo corto antes de invertir más; el servidor local queda de reserva |
| Daños en discos | Solo imágenes, luego un disco de pruebas, y copia de seguridad siempre |
| lwext4 con errores | `e2fsck` como juez, y sus arreglos conocidos |
| Convivencia con Paragon y macFUSE | Nombres propios (`net.softmac.flyfuse.*`, tipo `flyntfs`); no tocar los suyos |

## 9. Qué hace falta para probar el módulo FSKit

1. Una cuenta de pago del programa de desarrolladores de Apple.
2. Dos identificadores, `net.softmac.flyfuse` (la app) y `net.softmac.flyfuse.ntfs` (el módulo), el segundo con **FSKit Module**.
3. Un perfil de desarrollo para la prueba y otro de **Developer ID** para repartirlo.
4. Activar el módulo a mano en Ajustes, una vez.

## Anexo: el prototipo

- `prototipo/compilar.sh` compila todo en `build/`, sin instalar ni firmar.
- `prototipo/pruebas/funcional.sh` (19 pruebas), `peligro.sh`, `velocidad.sh` y `dispositivo.sh`. Solo usan imágenes propias.
- Los fuentes de ntfs-3g se toman de `PowerPC/FlyFUSE/fuente/ntfs-3g`, los mismos de la versión PowerPC.
- No se ha instalado, firmado ni cargado nada. Sí se han montado y desmontado imágenes de prueba, ocultas al Finder.
