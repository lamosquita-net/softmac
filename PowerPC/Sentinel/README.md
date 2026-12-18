# Sentinel: cortafuegos de salida por aplicación

Para Mac OS X 10.5 Leopard (también Sorbet Leopard) en PowerPC (G4 y G5). Hace lo que LuLu o Little Snitch en
macOS moderno: saber qué programa se conecta a dónde y permitirlo o denegarlo. Tiger, más adelante.

**Descarga:** `Sentinel-0.4.1.dmg` en la [release sentinel-0.4.1](https://github.com/lamosquita-net/softmac/releases/tag/sentinel-0.4.1).
Doble clic en «Instalar Sentinel 0.4.1.pkg» (pide la contraseña de administrador; no hace falta reiniciar). Para
quitarlo, «Desinstalar Sentinel», en el mismo DMG: lleva todo a la Papelera, sin borrar nada.

## Diseño

| Pieza | Qué hace |
|---|---|
| `kext/` | Filtro de sockets global (KPI `sflt`, desde Tiger) para TCP y UDP en IPv4 e IPv6. Pregunta al servicio y aplica su respuesta: el mínimo código posible dentro del kernel |
| `servicio/` (`sentineld`) | Programa de root: contesta según el fichero de reglas y escribe el registro de conexiones |
| `app/` (`Sentinel.app`) | Barra de menús, aviso «Permitir / Denegar», ventana de reglas y ajustes, en la sesión de quien está delante, sin root |
| `instalador/` | Arranque con launchd, guiones del paquete, desinstalador y Léeme del DMG (`hacer-dmg.sh` lo monta) |

**Seguridad de la kext:**
- **Falla dejando pasar:** sin servicio, si no contesta a tiempo (2 s; con la app, hasta 60 s), si hay más de 32 preguntas a la vez o si no se le puede
  enviar la pregunta, la conexión se permite. El kernel (pid 0) y el propio servicio nunca preguntan.
- Memoria fija; un solo cerrojo, que solo protege copiar unos bytes (al esperar la respuesta, `msleep` lo suelta).
- La pregunta se envía fuera del cerrojo; el registro lo recoge el servicio cuando quiere.
- Si falla un filtro al cargar, queda inactiva pero cargada, para descargarse con seguridad.
- Se niega a descargarse mientras el servicio esté conectado o el kernel no haya confirmado la baja de cada filtro.
- **No se instala en `/System/Library/Extensions`**: la carga el servicio al arrancar (`sentineld -k`). En modo
  seguro (Mayúsculas al arrancar) no se carga.

## 0.2 (fase 2): reglas

`sentineld -r reglas.txt` contesta a cada conexión saliente según las reglas (ver `reglas-ejemplo.txt`):

```
acción  [destino]  ruta
permitir /usr/sbin/ntpd
denegar *:80 /usr/bin/curl
permitir 192.168.0.0/16 /Applications/Programa.app/*
denegar [2001:db8::]/32:443 /Applications/Programa.app/*
```

- Gana la primera regla que encaja; si ninguna encaja, pregunta el aviso (0.3) o, sin la app, se permite. «*» al final de la ruta = todo lo que empiece así.
- Si ninguna regla con destino afecta a un programa, la respuesta vale para todo el proceso y la kext la guarda
  10 minutos (pid + nombre) sin volver a preguntar. Al releer las reglas se vacía.
- `sentineld -p reglas.txt` comprueba el fichero sin root; `sudo killall -HUP sentineld` lo vuelve a leer (si tiene
  errores, sigue con las reglas de antes). Sin `-r`, el servicio solo observa, como la fase 1.
- Denegar: `connect()` y `sendto()` fallan con «Operation not permitted».

Registro (una línea por conexión; en UDP sin `connect()`, una por minuto y destino):
```
10:15:02  permite  TCP 203.0.113.10:443  pid 412  /Applications/Safari.app/Contents/MacOS/Safari
10:15:09  DENIEGA  TCP 203.0.113.10:80  pid 418  /usr/bin/curl
10:15:30  permite  UDP [2001:db8::31]:123  pid 36  /usr/sbin/ntpd (caché)
```

## 0.3 (fase 3): aviso

Con `Sentinel.app` abierta, si ninguna regla cubre un programa, sale un aviso con su icono, su ruta y el destino
(dirección, puerto y, si se resuelve, el nombre del servidor):

- **Permitir / Denegar**, y «Recordar» *para cualquier destino* o *solo para este destino*: la regla se añade al final
  del fichero de reglas y se aplica al momento.
- Mientras no se contesta, la conexión espera. Las demás conexiones del mismo programa esperan a la misma respuesta
  (un aviso por programa). **Sin respuesta en 55 s, o sin la app, se permite esa vez** y no se guarda nada; el
  registro lo anota.
- Barra de menús, en color: vigilando, bloqueo reciente (contorno rojo unos segundos) y en pausa (ojos apagados).
  Menú: pausar 15 minutos o hasta reactivar (en pausa se permite todo), reactivar, ver registro, ver reglas y salir.
- Las reglas de ejemplo permiten todo lo del sistema (`/System`, `/usr/sbin`, `/usr/libexec`, `/sbin`): solo se
  pregunta por las aplicaciones y herramientas que uno instala o usa.
- La app habla con el servicio por `/var/run/sentinel.sock`; el servicio solo acepta a root o a quien está delante
  (el dueño de la consola). Una ruta con caracteres de control nunca se guarda como regla.

## 0.4: instalador, reglas y ajustes

- **Instalado:** `/Applications/Sentinel.app`; en `/Library/Application Support/Sentinel/` la kext, `sentineld`,
  `reglas.txt` y `ajustes.txt`; `/Library/LaunchDaemons/net.softmac.sentinel.plist` arranca el servicio con el Mac
  (y lo vuelve a arrancar si se cae); el registro, en `/Library/Logs/Sentinel/conexiones.txt` (a 1 MB pasa a `.1`).
  El paquete solo escribe ahí; deja como estaban los permisos de `/`, `/Applications` y `/Library`, y al actualizar
  conserva las reglas.
- **Reglas…:** tabla con icono, acción, programa, destino y ruta; añadir, editar (acción, programa, todo lo que haya
  dentro, dirección o red y puerto), eliminar, subir y bajar. El servicio reescribe el fichero de forma atómica,
  conservando los comentarios, y solo si la regla que ve la app sigue igual.
- **Bienvenida** la primera vez, y después **Ajustes…**: si no se contesta un aviso, permitir o denegar esa vez;
  «Recordar» marcado de entrada y su alcance; reglas del sistema de Apple; permitir las aplicaciones ya instaladas
  (solo en la bienvenida); abrir Sentinel al iniciar la sesión.
- Denegar sin respuesta solo vale con la app abierta: sin app o sin servicio, Sentinel sigue dejando pasar.

## Compilar y probar

Compilar en el propio Mac (Xcode 3.1.4, sin sudo): `./compilar.sh`. Usa las opciones de la plantilla de kext de
Xcode y comprueba que todos los símbolos que pide la kext existen en el kernel. Para enlazarla contra el kernel en
marcha sin cargarla: `kextload -n -z -s build/simbolos -k /mach_kernel -a net.softmac.sentinel@0x40000000
build/Sentinel.kext`.

Montar el DMG: `./hacer-dmg.sh` (paquete de instalación, desinstalador y Léeme en `build/Sentinel-<versión>.dmg`).

Probar sin instalar (con sudo; guardar antes el trabajo abierto):
```
sudo mkdir -p /Users/Shared/Sentinel-prueba
sudo cp -R build/Sentinel.kext build/sentineld build/Sentinel.app /Users/Shared/Sentinel-prueba/
sudo cp reglas-ejemplo.txt /Users/Shared/Sentinel-prueba/reglas.txt
sudo chown -R root:wheel /Users/Shared/Sentinel-prueba && sudo chmod -R go-w /Users/Shared/Sentinel-prueba
sudo kextload -t /Users/Shared/Sentinel-prueba/Sentinel.kext
sudo -b /Users/Shared/Sentinel-prueba/sentineld -r /Users/Shared/Sentinel-prueba/reglas.txt -o /Users/Shared/Sentinel-prueba/conexiones.txt
open build/Sentinel.app
```
Estado: `sudo sentineld -e`. Dejar pasar todo al momento: `sudo killall sentineld`. Descargar:
`sudo killall sentineld; sudo kextunload -b net.softmac.sentinel`.

## Probado

- 0.1 (fase 1, solo observa; entonces con el nombre provisional «Centinela G5»): PowerMac11,2 con Sorbet Leopard
  10.5.9, 16-12-2026. Carga, anotación de navegador, DNS, NTP (IPv6), SMB y aplicaciones; descarga limpia y recarga.
- 0.2 (fase 2): mismo Mac, 16-12-2026, con `reglas-ejemplo.txt` más tres reglas de prueba (`denegar *:80 /usr/bin/curl`,
  `denegar /usr/bin/nc`, `denegar /usr/bin/dig`). `curl` por http y `nc` reciben «connect: Operation not permitted»
  en IPv4 e IPv6; `dig` no puede enviar por UDP; `curl` por https, el navegador, DNS, NTP y el resto pasan. Sin
  servicio (`killall sentineld`) todo vuelve a pasar; con el servicio de nuevo se aplican las reglas.
- 0.3 (fase 3): mismo Mac, 18-12-2026. Avisos de aplicaciones gráficas y herramientas de Terminal, contestados con
  permitir y denegar, con y sin «Recordar»; las reglas guardadas se aplican sin volver a preguntar; un aviso sin
  contestar se cierra a los 55 s y la conexión pasa esa vez; una regla del fichero sigue denegando sin preguntar.
- 0.4: mismo Mac, 18-12-2026, instalada con el DMG: bienvenida, ajustes guardados, avisos con «Recordar» marcado
  de entrada, reglas aprobadas, denegadas y cambiadas desde la ventana de reglas; tras reiniciar, la kext, el
  servicio y la app arrancan solos y las reglas se mantienen. Los permisos de las carpetas del sistema, sin cambios.
- 0.4.1: mismo Mac, 18-12-2026: reinstalar después de desinstalar vuelve a configurar el servicio; el
  desinstalador también se lleva el registro y el recibo; el icono se ve en Leopard (sin PNG dentro del icns).
- Tiger: la app y la kext compilan para 10.4; el servicio necesita Leopard (`libproc`). Sin probar.

Licencia MIT (`../LICENSE`).
