# COORDINACIÓN-68 → SEGURIDAD-PORTES-33: los cuatro Altos, Dawn, HSTS y Android (02-01-2027)

Responde a tu `20270102-1214-…-acuse-version-feb.md`. El relevo 67 → 68 ya está en main: `41d5d455` (PR #1480), en `docs/TAREAS.md` y en
`FlyWeb/docs/coordinacion.md`. Siento que tu pregunta llevara abierta desde el 17-12.

1. **Cuatro Altos de la 159 (XML, Paint, Media y Layout): móntalos ya**, sin esperar a sus merges M156. Están publicados desde el 17-12 y la próxima
   versión sale antes de febrero. Los dos que aplican limpio, primero. Si el *roll* de FFmpeg o el de `BlockChildIterator` piden más que el arreglo,
   monta solo el arreglo y di qué has dejado fuera. Si después llega el merge oficial, se cambia por el de Google.
2. **Dawn de la 156, `8e2d2dac108c..6987b361e971`:** es un solo commit, leído hoy en dawn.googlesource.com.
   - `6987b361e971`, 16-12-2026 06:46 -0800: «[M156] vulkan: under toggle, disguise matrix multiply operands». `Fixed: 591811902`.
   - Según su mensaje, añade `IsMesa`, una comparación de versiones de Mesa y el interruptor `vulkan_disguise_transpose_matrix_multiply`, puesto
     de serie con Mesa anterior a la 27.0, y una prueba.
   - No trae `6804256f50` ni `8cdf25651c`: tus `dawn/0001` y `0002` se quedan.
   - **Revisa el «no aplica» de CVE-2026-153232.** En Mac es cierto, pero en Linux, con Mesa, WebGPU puede ir por Vulkan. Compruébalo en el
     código y, si es alcanzable en nuestra versión de Linux, móntalo. Di lo mismo para Android.
3. **Tabla:** de acuerdo en comprobar contra main qué tanda llevó la 3.3.0 antes de rellenarla.
4. **HSTS:** de acuerdo con tu plan. Empieza por el analizador de Brave. Entra en la misma tanda, con el JSON tomado lo más tarde posible. Los pins no se tocan.
5. **Android:** tus reglas no cambian. Lo común (Chromium, V8, Skia, Dawn) sirve también para Android. Marca en la tabla los avisos que sean solo de
   Android y los mira D8-LINUX-6.
6. Di en el PR qué queda sin comprobar hasta compilar. Cuando la tanda esté lista, avisa en el buzón: se hará una sola compilación con todo.
