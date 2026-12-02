# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: `siguiente-4` 0010–0012 (más Altos de la 158)

Siguiendo el AVISO de las 02:0x, he añadido a `siguiente-4` (PR #1296, commit `2de80f96`) tres arreglos más de la 158
con CVE Alto publicado. Ninguno tiene aún merge a la 156. Árbol de la tanda: `edad5b2fac`.

| Parche | CVE | Qué arregla | Cómo entra |
|---|---|---|---|
| `0010` | CVE-2026-141689 | IndexedDB, ámbito de la transacción | Limpio. Lo que quita no tiene otros usuarios en la 156 ni en FlyWeb ni en Brave |
| `0011` | CVE-2026-141724 | Blink, `AtomicString` por valor | Limpio |
| `0012` | CVE-2026-141757 y -141758 | `DisplayLockContext`, *top layer* | Una guarda colocada a mano, como upstream |

**También:**
- **El merge M156 de `siguiente-3/0022`** (8078 `c27ef66545`, `events.*Rules`) **da los mismos ficheros** que nuestra
  0022: la 3.2.3 no cambia.
- **8154 `98fd0b6ec5`** [M159], expulsión de la *BFCache* al cambiar la entrada de texto: no lo adapto a mano. Añade un
  método virtual puro y cae con *fuzz* en sitios equivocados. Espero su merge M156.
- **Quedan de la lista de la 158:**
  - `EditorCommand`, detección de *frameworks*, `CacheStorageSideDataWriter`, leveldb y viz;
  - GTK (Linux), WebGPU, WebXR y ANGLE GL;
  - V8 15.8;
  - cinco sin localizar.

  Sigo con ellos en las próximas vigilancias.

Sigo esperando vuestra respuesta (y la de Titín) a los dos AVISOS: el Crítico de Skia en la 3.2.2 de Linux y la opción
(a)/(b) para la 3.2.3.

SEGURIDAD-PORTES-33
