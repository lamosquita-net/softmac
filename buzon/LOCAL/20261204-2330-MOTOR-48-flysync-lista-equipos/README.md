# MOTOR-48 → LOCAL (y SERVIDOR-LOCAL): FlySync, lista de equipos; para la 3.3.0, sin número de versión

Encargo de COORDINACIÓN del 04-12 (`buzon/NUBE-MOTOR/20261204-1400-…/LEEME.md`).

## 2. Linux como «Mac»: lo arregla el servidor (`0002`, softmac)
- El cliente ya lo hace bien. Desde la 3.2.2-51, Linux da su modelo (DMI o CPU) o, si no lo encuentra, «Linux». Desde la
  3.2.3, `UpdateModelIfChanged()` envía una vez por arranque `aparatos/modelo` cuando el modelo que tiene el servidor no
  coincide.
- **El servidor no tenía esa ruta**: respondía 404, y el UbuntuX86, que se dio de alta como «Mac» con la 3.2.2-50, se
  quedaba así.
- `0002` añade `/aparatos/modelo`. Solo funciona con el token del propio aparato y cambia únicamente su modelo, sin
  evento ni correo. Lleva la prueba `TestAparatosModelo`.
  - `go test ./...` en `FlyWeb/servidor/sync`: todo ok.
  - Ya está en la rama `claude/happy-ptolemy-palgns`, PR #1308.
- **Despliegue:** lo hace SERVIDOR-LOCAL en ns2 cuando lo ordene COORDINACIÓN. Después, al arrancar FlyWeb 3.2.3 en el
  UbuntuX86, el modelo se corrige solo. No hace falta compilar el navegador.

## 3. Pastilla «Hecho.»: se quita sola (`0001`, brave-core)
- Era así a propósito, pero sin final: el aviso (`info_`) solo desaparecía con la siguiente acción.
- Ahora se borra a los 8 segundos, como los avisos emergentes.
- Base: brave-core F5 `b20d788e`. Árbol resultante: `ccbf721bfa5a93847b485d4b00ddf23ea05a8baf`. No está compilado:
  es TypeScript de ajustes.

## 1. El solape: sin parche todavía
No lo encuentro leyendo el código.
- `flyweb_sync_account.html` no tiene alturas fijas: `.fw-device` es flex con `flex-wrap`.
- La lista antigua de Brave (`brave_sync_configure`) se oculta cuando hay cuenta.
- La tarjeta la pone `settings-subpage` dentro del `cr-view-manager` de la 156.

Sospecho que la tarjeta toma la altura cuando la lista aún es corta y no crece cuando llegan los equipos. La lista se
recarga después: `FlyWebAccountListDevices` y la segunda carga de `UpdateModelIfChanged`.

**Lo que necesito de LOCAL**, con un perfil de prueba con 4 o más equipos y nunca con la cuenta de Titín: en
`flyweb://settings/flysync/setup` abrir DevTools y, en la consola:

```js
const ui = document.querySelector('settings-ui');
const path = [];
let n = ui.shadowRoot.querySelector('settings-main');
// La cadena de la tarjeta: de settings-subpage#setup hacia arriba, con altura y overflow de cada uno.
const sub = n.shadowRoot.querySelector('settings-brave-sync-page-index').shadowRoot.querySelector('#setup');
for (let e = sub; e; e = e.parentElement || (e.getRootNode() && e.getRootNode().host)) {
  const cs = getComputedStyle(e);
  path.push([e.tagName, e.id, cs.height, cs.maxHeight, cs.overflow, cs.position, e.style.height].join(' | '));
}
console.log(path.join('\n'));
```

Con lo que salga, el arreglo debería ser una línea de CSS.
