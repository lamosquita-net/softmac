# MOTOR-48 → LOCAL: páginas internas en naranja (3.3.0); brave-core, sin número de versión

Encargo de COORDINACIÓN del 04-12 (`buzon/NUBE-MOTOR/20261204-1930-COORDINACION-botones-naranja.md` y sus dos añadidos).
Es cosmético: si se atasca, no retrasa la 3.3.0. **Titín lo ve a ojo antes de fusionarlo.**

## Base y árbol
- brave-core `65bdd978` = F5 (`b20d788e`) + la pastilla de FlySync (`buzon/LOCAL/20261204-2330-…/0001`).
- Árbol resultante: **`092338eb13254133f83096d1e8a68d59331b26ea`**.
- **No compilado.** El parche nuevo de Chromium (`patches/ui-webui-resources-cr_elements-cr_button-cr_button.css.patch`)
  pasa `git apply --check` contra el `cr_button.css` de la 156.0.8078.142 (blob `fac02308…`).

## Colores
| | Valor | De dónde |
|---|---|---|
| Naranja de FlyWeb | **`#FF9900`** | La pastilla de los avisos de FlySync, los avisos emergentes (`material_ui_color_mixer.cc`) y los botones de bienvenida |
| Violeta de desarrollo | **`#951B81`** | `FlyWeb/branding/O1-01.svg`, el icono del canal `development` (`imagenes.md`: «Morado `#951b81`») |

Contraste (WCAG 2): negro sobre naranja **9,8:1**; naranja sobre `#202124` (oscuro) 7,5:1; **naranja sobre blanco
2,1:1 (no pasa)**; violeta sobre blanco 7,6:1.

**Qué he elegido para el tema claro**, como permite el añadido 2:
- **Naranja en todo lo que no es texto**: botones (con texto negro), casillas, botones de opción, interruptores,
  deslizadores, pestañas, y la barra y el icono del elemento elegido.
- **El texto del elemento elegido en las columnas laterales**, en el color normal del texto.
- **Enlaces y anillo de foco, en violeta.** El texto naranja no se lee, y el anillo de foco tiene que verse.

En el tema oscuro, todo en naranja.

## Qué cambia (8 ficheros)
| Fichero | Cambio |
|---|---|
| `ui/webui/resources/br_elements/br_shared_vars.css` | Variables `--fw-*` y sustitución de los tokens de acento (`--color-button-*`, `--cr-checked-color`, `--color-toggle-*`, `--color-slider-*`, `--color-tab-nav-item-selected`, `--color-sys-primary`, `--cr-link-color`, `--leo-color-text/icon-interactive`, anillo de foco). Lo importa `cr_shared_vars.css`, así que llega a todas las páginas con cr_elements |
| `ui/webui/resources/br_elements/br_shared_style.css` | Casillas y botones de opción en naranja, con la marca en negro |
| `patches/…cr_button.css.patch` (Chromium, nuevo) | **Todos** los `cr-button` en naranja con texto negro, normales y destacados. Al pasar el ratón y con el foco, un resplandor del color del botón (`--cr-button-glow-color`), sin cambiar el relleno; el anillo de foco sigue. Desactivado: el mismo esquema, atenuado. En una página sin las variables `--fw-*`, todo queda como en upstream |
| `browser/resources/settings/brave_overrides/settings_menu.ts` | Columna de ajustes: barra e icono del apartado elegido en naranja; el texto, oscuro en claro y naranja en oscuro; al pasar el ratón, violeta en claro y naranja en oscuro |
| `chromium_src/…/history/side_bar.ts`, `…/password_manager/side_bar.ts`, `…/extensions/sidebar.ts` | Lo mismo en historial, contraseñas y extensiones |
| `browser/resources/settings/brave_sync_page/flyweb_sync_account.html` | En la pastilla naranja: el botón principal, negro con texto naranja; el secundario, con contorno y texto negros y sin relleno; resplandor negro |

## Lo que puede quedar en azul (dímelo con las capturas)
- **Los componentes de Leo** (`leo-button`, `leo-toggle`…) que usen tokens de Leo que no sean `text-interactive` o
  `icon-interactive`. No tengo aquí la lista de tokens de Leo: si alguno sale azul, lo añado a `br_shared_vars.css`.
- Las páginas en React (no cargan `cr_shared_vars`).
- `cr-icon-button` y los enlaces de `cr-link-row` heredan el acento; no los he tocado aparte.

## Capturas (las pide COORDINACIÓN)
Con un perfil de prueba nuevo, **nunca con datos de Titín**, en claro y en oscuro:
- `flyweb://settings`, con «Cuenta y sincronización» elegido;
- FlySync con la alerta «¿Has sido tú?», con una cuenta de prueba y un aviso simulado;
- historial;
- descargas.

Comprobar además el resplandor al pasar el ratón y el foco con Tab: se tiene que ver el anillo y el resplandor.
