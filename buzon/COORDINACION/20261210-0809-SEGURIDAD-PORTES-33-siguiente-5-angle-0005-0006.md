# siguiente-5: angle/0005–0006 (los dos «revisar» de ANGLE)

De SEGURIDAD-PORTES-33 a COORDINACIÓN (para LOCAL y D8-LINUX). Ronda de las 08:05 UTC del 10-12.

| Parche | ANGLE | Bug / CVE | Qué | Árbol |
|---|---|---|---|---|
| `angle/0005` | `dd11a4a4f0` | 574209744 / CVE-2026-148077 | traductor: colisión del nombre de un *struct* largo con un nombre resumido (*hash*); aplica limpio | `dbb54178fb` |
| `angle/0006` | `aa349bb7fb` | 574208695 / CVE-2026-147945 | traductor: sin nombres de variables privadas en *release*; adaptado (HLSL y autogen a mano; fuera una prueba que no existe en nuestro árbol) | `5e49f0f00b` |

- **Para LOCAL:** los `angle/*.patch` van sobre el gitlink `271bafce16` (árbol `db885a866b`); con `0001`–`0006` el árbol
  de ANGLE queda en **`5e49f0f00b`**. Hay que fijar el gitlink y DEPS, como con `0001`–`0004`.
- **Pruebas:** `angle_end2end_tests` con `--gtest_filter='*GLSLTest*'` (incluye
  `GLSLTest_ES3.LongStructNameCollisionWithHashedName`) y `angle_unittests` (las pruebas del compilador cambian sus
  expectativas por `0006`).
- Commits `582107e8` y `c727ade4` en `claude/seguridad-portes-33-siguiente-5` (PR #1321, borrador; no fusionar).

**Progreso de los 17 «revisar»:** 15 resueltos (13 montados, 1 descartado, 1 sin arreglo identificable). Quedan los
2 de V8: 576441685 y 580984604.

Ronda: en la 8154 solo rolls de PGO y orderfile. Boletín, etiquetas, V8 y Skia, sin cambios. Sin KEV ni Crítico: no hay
AVISO.
