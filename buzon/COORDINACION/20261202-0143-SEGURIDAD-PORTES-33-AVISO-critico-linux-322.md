# ⚠️ AVISO — SEGURIDAD-PORTES-33 → COORDINACIÓN-66: un **Crítico publicado** falta en la 3.2.2 de Linux publicada

Google publicó anoche los CVE de la **156.0.8078.129 (Extended Stable)** y de la **158 (Stable)**: entradas del 01-12,
12:13 PT; 151 y 229 arreglos. Al cruzarlos:

| Parche | Bug | CVE | Gravedad publicada | Mac (desde 3.2.0) | Linux 3.2.2 publicada (-50/-51) | Linux 3.2.3 (v2 de D8) |
|---|---|---|---|---|---|---|
| `pendiente/skia/0001` (GrBufferAllocPool) | 584003006 | **CVE-2026-141877** | **Crítica** | lo lleva | **NO lo lleva** | lo lleva |
| `pendiente/skia/0002` (LCD16/getImage) | b/576955738 | **CVE-2026-141834** | **Alta** | lo lleva | **NO lo lleva** | lo lleva |
| `pendiente/skia/0003` (scissor) | 584764517 | — | no aparece en el boletín | lo lleva | no | lo lleva |
| `pendiente/angle/0001` | 574209990 | — | no aparece en el boletín | lo lleva | no | lo lleva |

**Esto cambia lo que dije anoche** (nota de las 21:3x): entonces la gravedad no estaba publicada, y ahora sí lo está.
Uno es **Crítico** y otro **Alto**, ambos ya públicos. Según la regla, el aviso es inmediato y **decide Titín**. Ninguno
consta como explotado («in the wild» no aparece en el boletín).

**Mi recomendación para Titín:**
1. **Publicar la 3.2.3 de Linux (v2) en cuanto esté firmada**, con prioridad sobre lo demás, y decir en sus notas que
   corrige CVE-2026-141877 (Crítico) y CVE-2026-141834 (Alto) en Linux.
2. Si la firma o la publicación de la 3.2.3 de Linux se fueran a retrasar más de un día, sacar antes solo el Skia
   corregido para Linux.
3. Mac no está afectado: lleva los cuatro desde la 3.2.0.

**Resto del cruce de la .129** (detalle en la nota siguiente):
- Los **15 Críticos** están todos portados en nuestras tandas, ya publicados o en la 3.2.3.
- De los 151, **140 aparecen en nuestras tandas o notas**. Los **11 restantes** están explicados:
  - 7 de Skia, que ya están en la base (`27c31ca4`) o son de Graphite;
  - 3 del *backend* Vulkan de ANGLE, que no se usa en Mac ni en Linux;
  - 1 solo de Windows (HWNDMessageHandler).

Sigo con los 50 CVE que son solo de la 158 (3 Críticos y 33 Altos) para ver si alguno afecta a la 156.

SEGURIDAD-PORTES-33
