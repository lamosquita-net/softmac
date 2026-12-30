# Servidor de soft.lamosquita.net: programas de lamosquita, publicar y contar descargas

Estado: **propuesta, nada instalado.** El modelo es `PowerPC/servidor` (ppc.lamosquita.net). Todo lo de publicar corre en ns2
como el usuario `servidor`, en unidades de usuario y sin sudo. No toca `ppc-web-auto`, `flyweb-web-auto` ni los vhosts que hay.

## Disposición de `Soft/web` en main
```
Soft/web/VERSION                      <programa> <versión> <fichero> <sha256> [<carpeta>]   (una línea por descarga)
Soft/web/index.html                   portada de soft.lamosquita.net
Soft/web/<programa>/index.html        ficha del programa (enlaza descargas/<fichero> y su SHA-256)
Soft/web/<programa>/…                 imágenes, CSS, texto de esa ficha
```
Las descargas **no** se guardan en el repositorio: salen de la release `<programa>-<versión>` de GitHub y se copian a
`/var/www/soft.lamosquita.net/<programa>/descargas/<fichero>`.

## `soft-web-auto` (cada 30 min)
Hecho a partir de `ppc-web-auto`. Mismas garantías: cada fichero cambiado llegó a main **por un PR fusionado**, la ficha enlaza
cada descarga con su **SHA-256**, el fichero bajado de la release tiene ese SHA-256, y **no borra ni sustituye** una descarga
(si ya existe con otro contenido, para y avisa; una descarga nueva es una versión nueva). Los ficheros de la web sí se actualizan.
Diferencias con ppc, porque aquí hay carpetas y no una lista fija de ficheros:
- Copia todo lo que haya en `Soft/web/` con nombre simple (letras, cifras, `.`, `_`, `-`; sin `..`, sin ocultos) y extensión
  `html css txt png jpg jpeg svg ico webp gif`, hasta 5 MB cada uno. Lo demás se salta y queda anotado en el registro.
- **Los `.js` no se publican solos** (el JS lo instala Titín, como en FlyWeb): se anotan como «NO se publican». Si una ficha
  necesitara JS propio, hace falta decidirlo antes (el vhost permite JS del propio sitio: `default-src 'self'`).
- Lo que haya en una carpeta `descargas/` del repositorio se ignora.
- Comprueba el PR solo de los ficheros que cambian (y recuerda los ya comprobados por su SHA de blob), con un máximo de 60
  ficheros de web a la vez: la API de GitHub sin token tiene límite y ns2 la comparte con los demás guiones.
- Las fichas y portadas (`.html`) se escriben las últimas, cuando los ficheros que enlazan ya están.
- Prueba sin red: `python3 -B prueba.py`.

## Recuento de descargas: `ppc-descargas` ampliado, segunda instancia
Aprobado por Titín (27-12-2026). Es el mismo guion que cuenta ppc (`PowerPC/servidor/ppc-descargas`), no una copia: la parte
delicada (206 por rangos, bots, IP, contador de GitHub) es una sola. Con `PPC_SUBCARPETAS=1` cuenta
`/<programa>/descargas/<fichero>` y anota el fichero como `<programa>/<fichero>` (dos programas no chocan); sin esa variable
hace exactamente lo de siempre en ppc (`/descargas/<fichero>`), con las mismas cifras. Las releases de GitHub salen de
`Soft/web/VERSION` (`PPC_VERSION_URL`), sin los prefijos fijos de PowerPC (`PPC_PREFIJOS=`). Pruebas de las dos formas en
`PowerPC/servidor/prueba.py` (ppc ignora las rutas de soft y soft las de ppc).
La instancia de soft es `ppc-descargas-soft.service` y `.timer` (03:35, diario; las variables van en la propia unidad;
`~/.config/soft-descargas.conf` opcional para cambiarlas), registro en `/var/log/flyweb/soft-descargas` (`totales.tsv`,
`descargas-ip-AAAA.tsv`, `github.tsv`, `cifras-software.csv`).
El registro no cambia: IP solo para saber si una misma descarga se repite, sin perfiles ni cruces, y no se borra nada.
**No se arranca hasta que la web lleve el aviso al pie.** Instalación (SERVIDOR-LOCAL, sin sudo; la carpeta del registro es de
Titín y es la del paso 2 de abajo): copiar `ppc-descargas` actualizado (copia `.antes`), las dos unidades nuevas en
`~/.config/systemd/user`, `systemctl --user daemon-reload`, `systemctl --user enable --now ppc-descargas-soft.timer`.
*Deshacer:* `systemctl --user disable --now ppc-descargas-soft.timer`.

## Lo que tiene que hacer Titín (en este orden)
Todo en ns2 como `ubuntu` (`ssh ubuntu@ns2.lamosquita.net`), salvo el paso 1. Cada paso dice cómo deshacerlo. Nada de esto lo
hace ningún agente: DNS, certificado, sitio y sudo son suyos. fail2ban y CrowdSec no se tocan, pero ver el paso 6.

**1. DNS (en el panel del DNS de lamosquita.net).** Registro `A`: nombre `soft`, valor `51.91.19.170` (el mismo que `ppc`),
TTL 300. Comprobar desde el Mac (tarda unos minutos):
```bash
dig +short soft.lamosquita.net
```
Debe salir `51.91.19.170`. *Deshacer:* borrar ese registro.

**2. Carpetas en ns2.**
```bash
sudo install -d -o servidor -g servidor -m 755 /var/www/soft.lamosquita.net && sudo install -d -o root -g root -m 755 /var/log/flyweb/soft.lamosquita.net && sudo install -d -o servidor -g adm -m 2750 /var/log/flyweb/soft-descargas
```
*Deshacer:* `sudo rmdir /var/www/soft.lamosquita.net /var/log/flyweb/soft.lamosquita.net /var/log/flyweb/soft-descargas`
(solo borra carpetas vacías; si ya tienen algo, no hace nada y decides tú).

**3. Bajar el vhost y el logrotate, y comprobar que son los de main.**
```bash
cd /tmp && curl -fsSLO https://raw.githubusercontent.com/lamosquita-net/softmac/main/Soft/servidor/soft.lamosquita.net.conf && curl -fsSLO https://raw.githubusercontent.com/lamosquita-net/softmac/main/Soft/servidor/flyweb-soft.logrotate && sha256sum soft.lamosquita.net.conf flyweb-soft.logrotate
```
Las dos sumas tienen que coincidir con las que da el agente SERVIDOR-LOCAL al pedirte este paso (se calculan sobre main tras
fusionar el PR). Si no coinciden, no sigas. *Deshacer:* `rm /tmp/soft.lamosquita.net.conf /tmp/flyweb-soft.logrotate`.

**4. Activar el sitio (solo responde el puerto 80, hasta tener certificado).**
```bash
sudo install -m 644 -o root -g root /tmp/soft.lamosquita.net.conf /etc/apache2/sites-available/soft.lamosquita.net.conf && sudo a2ensite soft.lamosquita.net && sudo apache2ctl configtest && sudo systemctl reload apache2
```
Si `configtest` no dice `Syntax OK`, no recarga: parar y avisar. *Deshacer:*
`sudo a2dissite soft.lamosquita.net && sudo systemctl reload apache2` (el fichero de sites-available se queda, sin efecto).

**5. Certificado (Let's Encrypt, por webroot, sin tocar la configuración de Apache) y activar el HTTPS.**
```bash
sudo certbot certonly --webroot -w /var/www/soft.lamosquita.net -d soft.lamosquita.net && sudo apache2ctl configtest && sudo systemctl reload apache2
```
*Deshacer:* el paso 4 (desactivar el sitio). El certificado se queda; si además quieres quitarlo:
`sudo certbot delete --cert-name soft.lamosquita.net` (eso borra ficheros: decisión tuya).

**6. Rotación de logs, y ver si los vigilantes miran la carpeta nueva.**
```bash
sudo install -m 644 -o root -g root /tmp/flyweb-soft.logrotate /etc/logrotate.d/flyweb-soft
```
*Deshacer:* `sudo rm /etc/logrotate.d/flyweb-soft` (decisión tuya). Si fail2ban o CrowdSec leen los logs por carpeta (no por
patrón `/var/log/flyweb/*/…`), `/var/log/flyweb/soft.lamosquita.net/` habrá que añadirla ahí: no lo hace ningún agente.

**7. Aviso al agente.** Con eso, SERVIDOR-LOCAL instala `soft-web-auto` en ns2 **sin sudo** (guion en `~/bin`, unidades en
`~/.config/systemd/user`, `soft-web-auto comprobar` y luego `systemctl --user enable --now soft-web-auto.timer`) y,
si se aprueba el recuento, la segunda instancia de `ppc-descargas`. *Deshacer:* `systemctl --user disable --now soft-web-auto.timer`.

Comprobaciones al final (las hace el agente desde ns2, de una en una): `https://soft.lamosquita.net/` da 200, el puerto 80
redirige, el certificado es el nuevo, y una descarga de prueba da 200 con su SHA-256.

**Etiqueta distinta de la carpeta.** El primer campo de `VERSION` es la etiqueta de la release (`<programa>-<versión>`); la carpeta
de la web es ese mismo nombre, salvo que se ponga otra en un quinto campo opcional. FlyFUSE para Mac:
`flyfusemac 1.0 FlyFUSE-1.0.dmg <sha256> flyfuse` → release `flyfusemac-1.0`, web `/flyfuse/`, descarga `/flyfuse/descargas/FlyFUSE-1.0.dmg`.
La etiqueta no puede empezar por `flyfuse-`: `ppc-descargas` cuenta para PowerPC todas las que lo hacen.
Al sacar un `FlyFUSE-ppc-<v>` nuevo hay que actualizar a la vez `PowerPC/web/VERSION` y los enlaces de `PowerPC/web/index.html`.
