# Cadena cruzada 7,1 → Power Mac G5 (bloque 1 de FlyWeb para el G5)

Compila **y enlaza** en la MacPro7,1 (macOS 15, x86_64) para `powerpc-apple-darwin9` (Leopard 10.5, 32 bits). No instala nada en
el sistema. El plan está en [`FlyWeb/docs/g5-plan.md`](../../FlyWeb/docs/g5-plan.md).

**Estado (30-12-2026): EN OBRAS.** Ejecutado en el G5 (Leopard 10.5.9), compilado y enlazado en la 7,1 con clang: C, Objective-C con
Cocoa y un binario de 117 MB con 900.000 llamadas de punta a punta. Los tres bien: [`resultados/lote1-g5.txt`](resultados/lote1-g5.txt).
Faltan las pruebas con C++20.

| Pieza | Origen y versión | Licencia | Estado en la 7,1 |
|---|---|---|---|
| Enlazador, ensamblador, `ar`, `lipo`, `otool` | `iains/darwin-xtools` 0.7.0r1 (`7e5dec82`): ld64-236.3 y cctools-855 | APSL 2.0 y otras; solo herramienta | Compila; ppc y ppc64 |
| clang | LLVM 23.1.8 + 32 parches de `cmstuberg/llvm-darwin-ppc` (`a3eee2cc`) + 2 nuestros (`parches/`) | Apache 2.0 con excepción | Compila, 12 min; solo ppc |
| GCC 15.3 y libstdc++ | `iains/gcc-15-branch` (`1cd019ef`) | GPL 3, biblioteca con excepción | Compila C en ppc y ppc64; bibliotecas en curso |
| SDK 10.5 | Xcode 3.1.4 del G5, lo copia codeG5. **Nunca al repositorio** | Apple | Copiado, 11.976 entradas; se apartan sus dos enlaces absolutos |
| GMP 6.2.1, MPFR 4.1.0, MPC 1.2.1 | gcc.gnu.org, con el sha512 de `contrib/prerequisites.sha512` | LGPL 3 (GMP también GPL 2); solo para compilar GCC | Compiladas dentro de GCC |

La rama que GitHub muestra por defecto en darwin-xtools (2.2.4) no es la buena: la 0.7.0r1, de julio de 2026, es la que cubre 10.5–10.8.

## Uso
`./montar.sh` lo hace todo; `./montar.sh xtools llvm` repite pasos sueltos. Las descargas van con versión y sha256 fijos.

## Saltos largos
Un salto de PowerPC alcanza ±32 MB. El enlazador inserta grupos de puentes. **Hallazgo:** tal como viene, los pone cada 30 MB y deja
solo 2 MB para ellos, y con un millón de funciones falla:

```
ld: bl PPC branch out of range (33968652 max is +/-32MB): from _f733 (0x00017194) to _f246337 (0x0207C3A4)
```

`montar.sh` baja la separación a 24 MB. Comprobado en la 7,1 leyendo el binario (`pruebas/verifica_saltos.cc` sigue cada salto y lo
contrasta con el `.s`):

| Ensayo | Código | Llamadas | Malas | Puentes por llamada | Enlazar |
|---|---|---|---|---|---|
| 96 funciones de 1 MB, ppc | 96 MB | 471 | 0 | hasta 4 | 1 s |
| 96 funciones de 1 MB, ppc64 | 96 MB | 471 | 0 | hasta 4 | 1 s |
| 1.000.000 de funciones, 4 llamadas al azar cada una, ppc | 133 MB | 4.000.000 | 0 | hasta 5 | 23 s, con la 7,1 cargada |

- `-static` no sirve: deriva a `ld_classic`, que no se compila en 64 bits. No nos hace falta.
- Si algún día no bastara: `-mlongcall` de GCC evita los puentes a cambio de código más grande.

## Fallos encontrados y arreglados
- **clang se cerraba con cualquier clase Objective-C que hereda variables** (`FieldOffset == CharUnits::Zero()`), o sea, casi todo
  Cocoa. `parches/llvm-23-objc-ivars-heredadas.patch`.
- **clang usa el entorno Objective-C moderno si no se le dice otra cosa**, y Leopard de 32 bits no lo tiene. Hace falta
  `-fobjc-runtime=macosx-fragile-10.5`; `ppc-clang` ya lo pone.
- **`dsymutil` no leía binarios `ppc7400` ni `ppc970`**, y GCC lo llama al configurar sus bibliotecas («C compiler cannot create
  executables»). `parches/llvm-23-macho-subtipos-ppc.patch`. En ppc64 no puede: `dsymutil-g5` avisa y sigue.
- Las herramientas de PowerPC no pueden ir en el PATH sin prefijo: tapan `ar` y `ranlib` del Mac y rompen GCC.

## G4, G5 y 64 bits
- Por defecto `ppc7400`: corre en G4 y G5. Solo `G5_CPU=ppc970` (o `-mcpu=970`) ata el binario al G5.
- El enlazador, el ensamblador y el multilib de GCC admiten ppc64. El clang de cmstuberg lo rechaza a propósito.
