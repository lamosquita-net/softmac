# Cadena cruzada 7,1 → Power Mac G5 (bloque 1 de FlyWeb para el G5)

Compila **y enlaza** en la MacPro7,1 (macOS 15, x86_64) para `powerpc-apple-darwin9` (Leopard 10.5, 32 bits). No instala nada en
el sistema. El plan está en [`FlyWeb/docs/g5-plan.md`](../../FlyWeb/docs/g5-plan.md).

**Estado (30-12-2026): EN OBRAS.** Nada se ha ejecutado todavía en el G5.

| Pieza | Origen y versión | Licencia | Estado en la 7,1 |
|---|---|---|---|
| Enlazador, ensamblador, `ar`, `lipo`, `otool` | `iains/darwin-xtools` 0.7.0r1 (`7e5dec82`): ld64-236.3 y cctools-855 | APSL 2.0 y otras; solo herramienta | Compila; ppc y ppc64 |
| clang | LLVM 23.1.8 + 32 parches de `cmstuberg/llvm-darwin-ppc` (`a3eee2cc`) | Apache 2.0 con excepción | Compilando |
| GCC 15.3 y libstdc++ | `iains/gcc-15-branch` (`1cd019ef`) | GPL 3, biblioteca con excepción | Faltan GMP, MPFR y MPC (permiso pedido) |
| SDK 10.5 | Xcode 3.1.4 del G5, lo copia codeG5. **Nunca al repositorio** | Apple | Pendiente |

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

## G4, G5 y 64 bits
- Por defecto `ppc7400`: corre en G4 y G5. Solo `G5_CPU=ppc970` (o `-mcpu=970`) ata el binario al G5.
- El enlazador, el ensamblador y el multilib de GCC admiten ppc64. El clang de cmstuberg lo rechaza a propósito.
