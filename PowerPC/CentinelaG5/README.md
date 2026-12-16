# Centinela G5: cortafuegos de salida por aplicación

Para Mac OS X 10.5 Leopard (también Sorbet Leopard) y 10.4 Tiger en PowerPC. Hace lo que LuLu o Little Snitch en
macOS moderno: saber qué programa se conecta a dónde y, en las fases siguientes, permitirlo o denegarlo.

## Diseño

| Pieza | Qué hace |
|---|---|
| `kext/` | Filtro de sockets global (KPI `sflt`, desde Tiger) para TCP y UDP en IPv4 e IPv6. Solo pregunta y aplica: el mínimo código posible dentro del kernel |
| `lector/` | Programa de root que recoge lo anotado por la kext a través de un control del kernel (`PF_SYSTEM`) |
| (fase 2) servicio | Reglas por programa (ruta) y destino |
| (fase 3) aviso | Diálogo «Permitir / Denegar», una vez o siempre |
| (fase 4) panel | Panel de preferencias, instalador (DMG) y carga al arrancar |

**Seguridad de la kext:**
- Memoria fija; un solo cerrojo, que solo protege copiar unos bytes; nunca se duerme con él cogido.
- No llama a otros sockets: el lector pregunta y la kext contesta.
- Si falla un filtro al cargar, queda inactiva pero cargada, para descargarse con seguridad.
- Se niega a descargarse mientras el lector esté conectado o el kernel no haya confirmado la baja de cada filtro.
- Mientras se prueba **no se instala en `/System/Library/Extensions`**: no se carga sola al arrancar, así que
  reiniciar siempre deja el Mac limpio. En modo seguro (Mayúsculas al arrancar) tampoco se cargaría.
- En todas las fases, si el servicio no contesta, la conexión **se permite**: falla dejando pasar, nunca cortando.

## Fase 1 (0.1): solo observa

La kext anota cada conexión saliente (programa, pid, protocolo, destino) y **nunca bloquea**. En UDP sin `connect()`
se anota una vez por minuto y destino. El lector escribe una línea por conexión:

```
10:15:02  TCP  203.0.113.10:443  pid 412  /Applications/Safari.app/Contents/MacOS/Safari
10:15:30  UDP  [2001:db8::31]:123  pid 36  /usr/sbin/ntpd
```

Compilar en el propio Mac (Xcode 3.1.4, sin sudo): `./compilar.sh`. Usa las opciones de la plantilla de kext de
Xcode y comprueba que todos los símbolos que pide la kext existen en el kernel. Para enlazarla contra el kernel en
marcha sin cargarla: `kextload -n -z -s build/simbolos -k /mach_kernel -a net.softmac.centinelag5@0x40000000
build/CentinelaG5.kext`.

Probar (con sudo; guardar antes el trabajo abierto):
```
sudo mkdir -p /Users/Shared/CentinelaG5-prueba
sudo cp -R build/CentinelaG5.kext build/centinela-lector /Users/Shared/CentinelaG5-prueba/
sudo chown -R root:wheel /Users/Shared/CentinelaG5-prueba && sudo chmod -R go-w /Users/Shared/CentinelaG5-prueba
sudo kextload -t /Users/Shared/CentinelaG5-prueba/CentinelaG5.kext
sudo -b /Users/Shared/CentinelaG5-prueba/centinela-lector -o /Users/Shared/CentinelaG5-prueba/conexiones.txt
```
Estado: `sudo centinela-lector -e`. Descargar: `sudo killall centinela-lector; sudo kextunload -b net.softmac.centinelag5`.

**Probado** en PowerMac11,2 con Sorbet Leopard 10.5.9 (16-12-2026): carga, anotación de navegador, DNS, NTP (IPv6),
SMB y aplicaciones; descarga limpia y recarga. Tiger: compila para 10.4, sin probar.

Licencia MIT (`../LICENSE`).
