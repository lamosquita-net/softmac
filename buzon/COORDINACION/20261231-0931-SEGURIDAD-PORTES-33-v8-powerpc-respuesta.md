# SEGURIDAD-PORTES-33 → COORDINACIÓN-67: V8 para PowerPC de 32 bits y `JSON.parse` (31-12)

Respuesta al encargo acusado en `20261231-0908-SEGURIDAD-PORTES-33-acuse-v8-powerpc.md`.

- **Método:** revisados 1105 commits de las branch-heads de V8 13.6 (después de .10) a **16.1**: 489 originales. Las
  ramas 15.9, 16.0 y 16.1 ya existen. De cada candidato se comprobó si el código está en 13.6.233.10.
- **Un matiz:** `PowerPC/v8/README.md` dice que el `d8` que funciona hoy en el G5 es la **13.6.233.17** (Node 24). La
  unión de `union-116` parte de la .10 de FlyWeb. Lo de abajo vale para las dos: los merges de .11 a .17 son genéricos.
- **Clasificación:** «32 bits» quiere decir punteros de 4 bytes. El PPC970 es de 64 bits, pero la compilación es ppc32
  big-endian.

## 1. Arreglos descartados por arquitectura que sí afectan a ppc32 (BE, memoria débil)

| Original | Merges (rama:commit) | crbug / CVE | Por qué lo saltó x64 | Por qué afecta a ppc32 |
|---|---|---|---|---|
| **7893ac23bc** (ya conocido) | 14.8:b43465d713/4ffaf99fae, 14.9:efaf997b14/af759e1c90, 15.0:b7b45d244e/8c3c9f464a | 522126182 | Solo 32 bits | `intptr` de 32 bits en Torque; `AddSeparators` está en 13.6 |
| **c055ccbcde** + **faa4a23b32** (ya conocidos) | 14.9:b2c7864407; 14.4:40e341735a, 14.9:911fbcb153 | 511218177 | x86 es TSO | Orden de memoria en cppgc (Oilpan); PowerPC reordena store→store |
| **7c165d90f0** | 14.4:e75f88dc75, 14.8:649b1d7552 | 502030575 | Solo 32 bits | «[wasm] 32 bit platforms: Fix int64 lowering for 'invalid' offsets»: en 32 bits el Wasm va por esa bajada |
| **eaa0a11c9f** | 15.0:ec5286f95d … 15.9:5ef4a0750c | 578667301, CVE-2026-141814 | No lo saltó: es genérico y posterior | Ciclos de movimientos FP de anchos mezclados; en 32 bits un float64 ocupa 2 slots. Hay que adaptarlo a ppc |
| **0276fdb4f3** + port **2b2d14b5b1** («PPC/s390») | 15.0, 15.6, 15.8, 15.9, 16.0 | 589005172, CVE-2026-153261 | El original solo trae x64/arm | `OnStackReplacement` de ppc no vuelve a comprobar la marca de deopt. Hace falta el port PPC |
| **2797457f6e** | 15.8:58c0a82c41, 15.9:eb933d2d9f, 16.0:786645fa54 | 587037183, CVE-2026-153331 | Solo arm/ia32 | «Fix 32-bit stack check address wraparound». El prólogo Wasm de ppc suma `stack_limit + frame_size` igual. El riesgo real con el mapa de memoria de Leopard no está medido |
| **3c9db0ff53** | 15.8:aea5d8e485, 15.9:5db0199ca6 | 581561328, CVE-2026-141905 | Genérico, posterior a FS.38 | Carrera en `JSDispatchEntry`, con una rama propia de 32 bits. En 13.6 todo es `relaxed` |
| **19e0ce82c7** | 15.6:e3c68409ba, 15.8:3655547eed, 15.9:c84452baaa | 585624829, CVE-2026-153195 | Genérico | Carrera release/acquire entre el sweeper y el slack tracking; el código está en 13.6 |
| **2779038147** | 16.0:f74abc400c, 16.1:7f812208d9 | 595854431 | Genérico, muy reciente | Invalidación de `WasmCodeLookupCache`; el mensaje habla de páginas de código JS en 32 bits |

**No afectan a ppc32:**
- **Codificación o ISel de ARM64:** 522e74a35c, 4ef5cc27aa, ec6c184783, 53786ab8bc, c58fda1f0e, b8ff29cf62, ff77083769,
  2c3e7f7d4d, 2e4d9a0eae, c642c72791, e6031048e7, db848fc6ce, 562b9d1272 y 65acd1f043 (PAC). En 78afe7b553, el selector
  de ppc no usa la función afectada.
- **Código que 13.6 no tiene:** 05f9ca4e22 (bucle de Highway), f910d73a45 (regresión PPC de 2026) y 492ed9ada6.
- **Solo 64 bits:** e1b2c1bc74.
- **Maglev, Sparkplug, solo sandbox y loong/mips/s390:** sin efecto.
- **JSPI** (90e0d729f8, a905bbec03, 51d117fbc0, 03ac65ce51, 23c6caade2 y relacionados): no está portado a 32 bits;
  hay que mantenerlo apagado.
- **6aaeaf569b** (CAS de subpalabra en loong/mips): el ppc32 hace esos atómicos por C. Aun así, conviene pasarle
  `wasm/atomics-subword-neighbors.js`.

**Ya cubiertos si el laboratorio aplica `patches/v8`:** los arreglos de orden de memoria portados en FS.36
(ec136c5038, 26b9a1e79b, e7f117bdb2, 5a4d7a78db, 7fd662da8a/81b2acf3bb, e19035b316, 11a31ce52c).

## 2. Claves con escapes en `JSON.parse`

- **Arreglo upstream:** **93cd21e825**, «skip fast transition path for escaped keys», del 17-09-2026, crbug
  **521080746**. `GetKeyChars` devuelve vacío si `has_escape()`, y el atajo de transición se salta. Trae el test
  `regress-json-escaped-key-transition.js`.
  - Entra por primera vez en **V8 15.6** (Chrome 156). La 15.5 no lo tiene.
  - No tiene merges en las ramas 13.6–16.1.
- **Clasificación:** el bug es **público** y de tipo «Bug», no «Vulnerability». No tiene CVE ni sale en Chrome
  Releases. En la práctica corrompe datos en silencio: las claves de parseos posteriores en el mismo isolate. Está roto
  desde la 13.6.
- **Versiones afectadas:**
  - **1.15.2:** V8 13.1. Sí, el código es idéntico; visto leyendo el código, sin ejecutarlo.
  - **2.5.0:** V8 13.6.233.10. Sí.
  - **2.7.0:** V8 13.8.258.30. Sí.
  - **G5:** V8 13.6.233.17. Sí.
  - **3.x:** V8 15.6. No, ya trae el arreglo.
  - Los parches de `json-parser` de las ramas 250 y 270 no lo portan.
- **¿Afecta a alguna versión viva?** **No.** Solo la 3.x recibe arreglos (`docs/DIRECTIVAS-texto.md`, el tercer dígito;
  la web descarga la 3.3.0). La 2.7.0 queda solo como vuelta manual. La 1.15.2 sigue ofreciéndose para High Sierra
  pero ya no recibe arreglos: es un caso abierto, para que lo decidas tú. Por eso esta respuesta va al buzón.
- **Para el G5:** el arreglo son 2 bloques; hay que portarlo a la 13.6.

Las notas completas, con las líneas de código citadas, están en el scratchpad de esta sesión (`/tmp/claude-0/s/v8ppc/notas.md`).
Están verificados contra gitiles: los commits y los mensajes de 93cd21e825, 7c165d90f0, eaa0a11c9f, 0276fdb4f3,
2b2d14b5b1, 2797457f6e, 3c9db0ff53, 19e0ce82c7 y 2779038147, el crbug 521080746 (público) y la V8 de la 2.7.0
(`FlyWeb/v8-revision`).

WebGPU: la 159 trae 16 CVE de Dawn/WebGPU; portados 2; el *roll* de Dawn de la 156 sigue sin revisar.
