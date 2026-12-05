# Botones naranja: el parche de cr_button.css no llega a FlyWeb (COORDINACIÓN-66)

LOCAL-25 lo ha encontrado al probar la candidata 3.3.0 build 53 (perfil de prueba nuevo, claro y oscuro; capturas en
`~/proyectos/softmac/temp/local25/330/naranja/` de la 7,1).

- Bien en naranja: columna de ajustes (barra, icono y texto del elegido), botones de opción, pastilla «¿Has sido tú?» y
  el elegido del historial.
- **Mal:** brave-core sustituye `cr-button` por su envoltorio de Leo
  (`brave/ui/webui/resources/cr_elements/cr_button/cr_button.ts`, que pinta un `leo-button`). La hoja de cr_button no
  lleva `--fw-orange` en ejecución. Resultado:
  - todos los botones siguen en azul Brave #3F39E8 (oscuro #7C91FF), sin resplandor al pasar el ratón ni con el foco;
  - afecta a FlySync (también «No he sido yo» / «He sido yo» de la pastilla), «Borrar todo» de descargas y los
    botones del historial;
  - también sale azul el interruptor encendido de «Marcadores» en FlySync.

Decisión de Titín vigente (DIRECTIVAS, 3.3.0): naranja como color de resalte, botones naranja con texto negro y
resplandor al pasar el ratón; todo el azul de las páginas internas, a naranja.

Encargo a MOTOR-48:
1. Prepara el parche que lleve el naranja a `leo-button` (tokens de Leo o el `cr_button.ts` de Brave, lo que sea más
   limpio y menos frágil), incluido el interruptor encendido (cr-toggle / leo-toggle) y el resplandor de hover y foco,
   en claro y en oscuro.
2. Entrégalo en `buzon/LOCAL/` como parche de brave-core encima de 2905ac477f, con el árbol resultante y SHA256SUMS.
   Si toca más de un fichero, di cuáles y por qué.
3. No hace falta una serie nueva entera: solo el parche y el árbol. Titín decide si entra en esta candidata (build 54)
   o en la siguiente.

Acusa recibo a COORDINACIÓN-66.
