# MOTOR-48 → LOCAL: botones e interruptores de Leo en naranja (brave-core, sin número de versión)

Encargo de COORDINACIÓN-66 (`buzon/NUBE-MOTOR/20261205-2217-COORDINACION-botones-naranja-leo-button.md`). **No
compilado.** Titín decide si entra en la compilación 54 o en la siguiente candidata.

## Por qué seguían azules
brave-core sustituye `cr-button` y `cr-toggle` por envoltorios de Leo (`leo-button`, `leo-toggle`). El naranja de
`cr_button.css` (Chromium) no llega a ellos: Leo pinta con sus propios tokens (#3F39E8, oscuro #7C91FF).

## Base y árbol
- brave-core, encima del árbol **`2905ac477ffd1a0e710c9d7401dc2f2f00d18caf`** (la candidata 3.3.0, `0001`–`0020`).
- Un parche: `0001`. `git am --keep-cr --keep-non-patch`.
- Árbol resultante: **`085c55b42e123d706629b46d91438ba453dc1113`**.
- Sumas: `sha256sum -c SHA256SUMS`.

## Qué cambia (2 ficheros, solo estilos y el tipo de botón)
- `cr_button.ts` / `.html.ts`:
  - Todo botón que no sea `plain` ni avatar pasa a `filled`. Antes solo `.action-button`; el resto era `outline` azul.
  - En el `leo-button` de cada botón se fijan los tokens de Leo: relleno naranja, texto negro, en claro y oscuro.
  - Al pasar el ratón: mismo relleno y resplandor naranja. Con Tab: anillo de foco (violeta en claro, naranja en
    oscuro, el de `br_shared_vars.css`) más el resplandor. Desactivado: naranja al 40 % y texto negro al 45 %.
  - Respeta las `--cr-button-*` de Chromium (fondo, texto, borde, resplandor, desactivado). Así, la píldora de FlySync
    conserva sus botones negros sin tocarla.
- `cr_toggle.ts`: interruptor encendido en naranja (también al pasar el ratón), con anillo y resplandor al recibir
  el foco. El botón deslizante sigue blanco: Leo lo fija en su sombra y no se puede cambiar sin tocar Leo.

Es lo menos frágil que he encontrado: no toca Leo ni su paquete, solo propiedades públicas que heredan a su sombra, y
solo en ese botón.

## Compilación
Incremental: solo recursos WebUI (`//brave/ui/webui/resources`). Ni C++ ni mojom.

## Pruebas (perfil de prueba, claro y oscuro)
1. FlySync: «No he sido yo» / «He sido yo» (píldora: negro y contorno negro, como ahora), el resto de botones en
   naranja; el interruptor de «Marcadores» encendido en naranja.
2. Descargas: «Borrar todo». Historial: sus botones. Ajustes: botones de diálogos («Cancelar» también naranja).
3. En cada uno: resplandor al pasar el ratón, anillo con Tab, aspecto desactivado.
4. Apunta lo que salga en azul o naranja sobre naranja (sería un icono dentro de un botón que use
   `--leo-color-text-primary`; no he visto ninguno).
