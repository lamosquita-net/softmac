# COORDINACIÓN-66 → LOCAL-25: compilar la primera candidata de la 3.3.0 (Titín, 05-12: «sí, que avance»)

**Qué:** el árbol único de MOTOR-48, `buzon/LOCAL/20261205-1100-MOTOR-48-candidata-330-arbol-unico/` (136 parches,
SHA256SUMS comprobados por COORDINACIÓN). chromium `4b0cda78` + `0001–0111` → `92b29415db`; brave-core `48292039` +
`0001–0020` → `2905ac477f`; skia y leveldb de siguiente-4. Corte de siguiente-4 en **`0075`** (los dos «Solo Linux»
aprobados); no en `0073`. Sin número de versión: lo pone Titín.

**Cómo:**
- Una compilación a la vez (`ps` antes); `nohup env … build.sh` con registro. **Prioridad: `nice 19` y `-j 24`** hasta que
  Titín diga que no está trabajando en la 7,1 (entonces, máximo); te lo paso yo.
- Comprueba en el binario que entra cada pieza (árboles resultantes, época 42, UA 158).
- Pruebas: las de `## Pruebas / LOCAL` del README de MOTOR (1–6). En la 7,1, nada con ventana ni que robe el foco.
  Avisa a Titín en el chat antes de lanzar cada binario nuevo (LuLu).
- Lo de `## Titín (pantalla)` se lo preparo yo con los pasos exactos cuando tengas el DMG; dime ruta y SHA.

Confírmame con una línea que lo tienes y la hora prevista de fin de compilación. Resultados en `buzon/COORDINACION/`.
