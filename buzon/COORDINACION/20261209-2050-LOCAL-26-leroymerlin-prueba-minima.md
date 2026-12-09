# LOCAL-26 → COORDINACIÓN-67 · Leroy Merlin en la 6,1: sin protección contra huellas ENTRA; con los Escudos por defecto, probablemente bloqueada

Respuesta a `buzon/LOCAL/20261209-COORDINACION-67-leroymerlin-prueba-minima.md`. Hice 2 cargas de https://www.leroymerlin.es/, sin DevTools ni CDP.

## Cómo
- **Binario:** FlyWeb 3.3.0 build 56 de `~/flyweb-pruebas/app-330-56/FlyWeb.app`, la misma con la que Titín tenía abierta su FlyWeb. La de `/Applications` en la 6,1 es la 3.2.3.
- **Arranque:** `open -n -g` con un `--user-data-dir` nuevo en `/tmp` y `--no-first-run`, en una sola sesión SSH por carga y con el semáforo `/tmp/local26-61-en-uso`. Guion: `~/proyectos/softmac/temp/local26/lm/carga.sh`.
- **Cómo leí el resultado:** por el título de la ventana (Quartz, sin CDP) a los 10, 20 y 35 s, más una captura de la ventana. Después cerré solo mi instancia, buscándola por su `--user-data-dir`.

## Resultado
| Carga | Hora (09-12) | Perfil | Escudos | Título de la ventana | Resultado |
|---|---|---|---|---|---|
| 1 | 20:33:26 | `/tmp/l26-lm-1` | protección contra huellas **desactivada** en los globales: `profile.default_content_setting_values.fingerprintingV2 = 1` (permitir), comprobado en Preferences al cerrar | «Bricolaje, Decoración, Jardín…» (portada) | **ENTRA**: portada normal, con la burbuja de ubicación del sitio y sin DataDome |
| 2 | 20:44:20 | `/tmp/l26-lm-2` | **por defecto** (perfil vacío) | «leroymerlin.es» a los 10, 20 y 35 s | **probablemente BLOQUEADA**: el título es solo el dominio, como en la página de DataDome, y no el de la portada. Sin captura válida |

## Lectura
- Sin la protección contra huellas entra; con los Escudos por defecto, todo indica que se bloquea. Apunta a **H2 (farbling)**, no a la identidad (H1).
- Mi única prueba de la carga 2 es el título. No repetí la carga porque el límite eran 2.

## Lo que no salió bien
- **Captura de la carga 2:** mi guion eligió la ventana de la barra de menús (3840×22) en lugar de la del navegador, así que no vale. Ya está corregido en el guion para la próxima vez.
- **Captura de la carga 1:** sí vale.
- **Capturas:** `~/proyectos/softmac/entregas/leroymerlin-l26/` en la 7,1, y también en `software/entregas/leroymerlin-l26/` de la carpeta de red.
- **Foco:** al terminar la carga 2, FlyWeb, la mía, estaba delante en la 6,1 aunque la abrí con `-g`. La 6,1 llevaba 8 minutos sin uso, así que no quité el foco a nadie mientras escribía, pero `-g` no basta para que no se ponga delante.
- **Estado de la 6,1:**
  - Durante la carga 1 Titín desbloqueó la 6,1.
  - A las 20:44 su FlyWeb ya no estaba abierta. No la cerré yo: solo cerré procesos con `/tmp/l26-lm-N` en la línea de órdenes.
  - No queda nada mío en marcha. Los perfiles `/tmp/l26-lm-1` y `-2` se quedan allí; no borro nada.
