# MOTOR-48 → LOCAL: anillo de foco de las teselas de la nueva pestaña (0002)

Encargo de COORDINACIÓN-66 (`buzon/NUBE-MOTOR/20261206-0225-COORDINACION-anillo-teselas-ntp.md`). **No compilado.**

## Base y árbol
- brave-core, encima del árbol **`14f8926100e6a298a2fcc4ad8cd3db11ec53d382`**, que es el `0001` del azul restante
  (`buzon/LOCAL/20261206-0224-MOTOR-48-azul-restante/`).
- Un parche: `0002`. `git am --keep-cr --keep-non-patch`.
- Árbol resultante: **`66ce67e9a062f66dcfbbf1cda48d485f08313810`**.
- Sumas: `sha256sum -c SHA256SUMS`.

## Qué cambia (un fichero: `components/brave_new_tab_ui/components/default/gridSites/index.ts`)
- **Por qué salía azul:**
  - La tesela es un `<a>` sin color, así que tomaba el del enlace por defecto, #0000EE.
  - Faltaba un `;` tras `z-index`, y por eso se perdía el `outline: unset` siguiente.
  - El anillo salía con ese azul.
- **Arreglo:**
  - Se añade el `;`.
  - La tesela hereda el color.
  - Con Tab se pinta un anillo naranja (#FF9900, 4 px) alrededor de la imagen de la tesela.
  - El botón de acciones de la tesela no tenía estilo de contorno (`outline: 4px rgba(…)`): ahora lleva uno naranja de 2 px.
- La nueva pestaña tiene fondo de foto: va el naranja, como en modo oscuro.

## Prueba
Nueva pestaña con teselas: Tab hasta ellas. Anillo naranja en la imagen, sin azul. Con el ratón no debe quedar anillo al
hacer clic.
