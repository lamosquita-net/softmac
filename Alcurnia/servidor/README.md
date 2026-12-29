# Servidor de alcurnia.lamosquita.net: publicar y contar descargas (propuesta: nada instalado)

Actualizaciones del motor de genealogía de Alcurnia y lo relacionado, con el mismo modelo que soft.lamosquita.net
(`Soft/servidor/README.md`): **no hay guiones nuevos**, se reutilizan los dos de soft con otra configuración.

| Pieza | Qué es |
|---|---|
| `alcurnia.lamosquita.net.conf` | Sitio de Apache. Solo HTTPS; el 80 solo deja pasar a Let's Encrypt y redirige. El bloque 443 se activa cuando existe el certificado (`<IfFile>`). Mismas cabeceras, caché y redirección de `/<programa>/descargas/` que soft. |
| `flyweb-alcurnia.logrotate` | Rotación de `/var/log/flyweb/alcurnia.lamosquita.net/*.log` (igual que soft). |
| `alcurnia-web-auto.service` + `.timer` | Cada 30 min publica lo fusionado en `Alcurnia/web/` (el mismo `~/bin/soft-web-auto` que soft, con `SOFT_CARPETA=Alcurnia/web/`, su propio estado y `SOFT_SITIO=alcurnia`). |
| `ppc-descargas-alcurnia.service` + `.timer` | Recuento diario (03:50) de descargas, el mismo `~/bin/ppc-descargas` en modo `/<programa>/descargas/<fichero>`. Registro en `/var/log/flyweb/alcurnia-descargas`. **No se activa hasta que la web lleve el aviso** (ver «Recuento»). |

## Qué publica `Alcurnia/web/` (hoy no existe en main)
Igual que `Soft/web/`: una carpeta por programa con `<programa>/index.html`, y `VERSION` con una línea por descarga
(`<programa> <versión> <fichero> <sha256>`). El fichero se baja de la release de GitHub `<programa>-<versión>` y solo se publica
con PR fusionado, SHA-256 en la ficha y en la release; nunca borra ni sustituye una descarga. Extensiones de web admitidas:
html, css, txt, png, jpg, jpeg, svg, ico, webp, gif (los `.js` no se publican solos); descargas: `.dmg`, `.tar.gz`, `.dylib`.
**Pendiente de saber qué va a publicar Alcurnia** (DMG, fichero de versión, firma, paneles sueltos): si hace falta otra
extensión o un fichero de versión para el motor (por ejemplo un `.json` o un `.zip`), se amplía en `soft-web-auto` y
`ppc-descargas` (una sola lista de extensiones cada uno) y en este sitio (`FilesMatch`), en un PR aparte. Sin
`Alcurnia/web/VERSION` el guion se para con error en cada pasada: **el temporizador no se activa hasta que exista**
(`Alcurnia/web/index.html` y `VERSION`, aunque `VERSION` esté vacío).

## Recuento
Igual que en soft: IP solo para saber si una misma descarga se repite, sin cookies ni perfiles, sin compromiso de borrado,
y la web debe llevar antes el aviso al pie (el de `Soft/web/`). Las cifras sin IP quedan en
`/var/log/flyweb/alcurnia-descargas/cifras-software.csv`; para que salgan en la tabla pública, `flyweb-cifras` tendría que
leer también ese fichero (un cambio de una línea, aparte).

## Lo que tiene que hacer Titín (en este orden; todo en ns2 como `ubuntu`: `ssh ubuntu@ns2.lamosquita.net`)
El DNS ya está (A `alcurnia` → `51.91.19.170`). Nada de esto lo hace un agente. Cada paso dice cómo deshacerlo.

**1. Comprobar el DNS (en cualquier máquina; sin sudo).**
```bash
dig +short alcurnia.lamosquita.net
```
Debe salir `51.91.19.170`.

**2. Carpetas en ns2 (las tres; sin la tercera falta el recuento).**
```bash
sudo install -d -o servidor -g servidor -m 755 /var/www/alcurnia.lamosquita.net && sudo install -d -o root -g root -m 755 /var/log/flyweb/alcurnia.lamosquita.net && sudo install -d -o servidor -g adm -m 2750 /var/log/flyweb/alcurnia-descargas
```
*Deshacer:* `sudo rmdir /var/www/alcurnia.lamosquita.net /var/log/flyweb/alcurnia.lamosquita.net /var/log/flyweb/alcurnia-descargas`
(solo quita carpetas vacías).

**3. Bajar el sitio y la rotación de logs de main y comprobar las sumas (ns2, sin sudo).**
```bash
cd /tmp && curl -fsSLO https://raw.githubusercontent.com/lamosquita-net/softmac/main/Alcurnia/servidor/alcurnia.lamosquita.net.conf && curl -fsSLO https://raw.githubusercontent.com/lamosquita-net/softmac/main/Alcurnia/servidor/flyweb-alcurnia.logrotate && sha256sum alcurnia.lamosquita.net.conf flyweb-alcurnia.logrotate
```
Las sumas tienen que coincidir con las que dé SERVIDOR-LOCAL al pedirte este paso (se calculan sobre main tras fusionar). Si
no coinciden, no sigas.

**4. HTTP mínimo: activar el sitio (solo responde el puerto 80 hasta tener certificado).**
```bash
sudo install -m 644 -o root -g root /tmp/alcurnia.lamosquita.net.conf /etc/apache2/sites-available/alcurnia.lamosquita.net.conf && sudo a2ensite alcurnia.lamosquita.net && sudo apache2ctl configtest && sudo systemctl reload apache2
```
Si `configtest` no dice `Syntax OK`, no recarga: parar y avisar. *Deshacer:*
`sudo a2dissite alcurnia.lamosquita.net && sudo systemctl reload apache2`.

**5. Certificado (Let's Encrypt, por webroot).**
```bash
sudo certbot certonly --webroot -w /var/www/alcurnia.lamosquita.net -d alcurnia.lamosquita.net
```
Debe terminar con «Successfully received certificate». Si falla, parar y pegar el error. *Deshacer:* el paso 4 (el certificado
se queda; quitarlo, `sudo certbot delete --cert-name alcurnia.lamosquita.net`, borra ficheros: decisión tuya).

**6. Sitio HTTPS: comprobar y recargar.**
```bash
sudo apache2ctl configtest && sudo systemctl reload apache2
```

**7. Rotación de logs.**
```bash
sudo install -m 644 -o root -g root /tmp/flyweb-alcurnia.logrotate /etc/logrotate.d/flyweb-alcurnia
```
*Deshacer:* `sudo rm /etc/logrotate.d/flyweb-alcurnia` (decisión tuya). Si fail2ban o CrowdSec leen los logs por carpeta (no
por patrón), `/var/log/flyweb/alcurnia.lamosquita.net/` habrá que añadirla ahí: no lo hace ningún agente.

**8. Aviso a SERVIDOR-LOCAL.** Instala **sin sudo** el `soft-web-auto` actualizado (el de este PR) y las unidades de
`alcurnia-web-auto`, comprueba con `soft-web-auto comprobar` y activa el temporizador. Después, desde ns2, de una en una:
la portada (cuando exista), el puerto 80, el certificado. El recuento (`ppc-descargas-alcurnia`) se activa aparte, con el
aviso ya publicado. *Deshacer:* `systemctl --user disable --now alcurnia-web-auto.timer`.
