# Servidor de alcurnia.lamosquita.net: publicar y contar descargas (propuesta: nada instalado)

Actualizaciones del motor de genealogía de Alcurnia y lo relacionado, con el mismo modelo que soft.lamosquita.net
(`Soft/servidor/README.md`): **no hay guiones nuevos**, se reutilizan los dos de soft con otra configuración.

| Pieza | Qué es |
|---|---|
| `alcurnia.lamosquita.net.conf` | Sitio de Apache. Solo HTTPS; el 80 solo deja pasar a Let's Encrypt y redirige. El bloque 443 se activa cuando existe el certificado (`<IfFile>`). Mismas cabeceras, caché y redirección de `/<programa>/descargas/` que soft. |
| `flyweb-alcurnia.logrotate` | Rotación de `/var/log/flyweb/alcurnia.lamosquita.net/*.log` (igual que soft). |
| `alcurnia-web-auto.service` + `.timer` | Cada 30 min publica lo fusionado en `Alcurnia/web/` (el mismo `~/bin/soft-web-auto` que soft, con `SOFT_CARPETA=Alcurnia/web/`, su propio estado y `SOFT_SITIO=alcurnia`). |
| `ppc-descargas-alcurnia.service` + `.timer` | Recuento diario (03:50) de descargas, el mismo `~/bin/ppc-descargas` en modo `/<programa>/descargas/<fichero>`. Registro en `/var/log/flyweb/alcurnia-descargas`. **No se activa hasta que la web lleve el aviso** (ver «Recuento»). |

## Qué publica `Alcurnia/web/`
Igual que `Soft/web/`: `VERSION` con una línea por descarga (`<programa> <versión> <fichero> <sha256>`); el fichero se baja de
la release de GitHub `<programa>-<versión>` y solo se publica con PR fusionado, SHA-256 en la ficha y en la release; nunca
borra ni sustituye una descarga. Extensiones de web admitidas: html, css, txt, png, jpg, jpeg, svg, ico, webp, gif y, solo
en este sitio, **json** (`SOFT_EXTENSIONES=json`); los `.js` no se publican solos. Descargas: `.dmg`, `.tar.gz`, `.dylib` y
**zip**. Tope de una descarga: 150 MB aquí (`SOFT_MAX_DESCARGA`; en soft, 50 MB), para el DMG universal (~64 MB).
- **Programa (DMG):** `alcurnia/index.html` (ficha) y una línea de `VERSION` (`alcurnia 0.1 Alcurnia-0.1.dmg <sha>`); release
  `alcurnia-0.1`.
- **Paneles:** `paneles/indice.json` (en el repo, pasa por PR como cualquier web) y, más adelante, dos zips. **Los zips van en
  una release de GitHub `paneles-<versión>`** (no en el repo: 5-15 MB cada uno y no cambian), con una línea de `VERSION` por zip
  (`paneles 1.0 paneles-xxx-1.0.zip <sha>`, las nuevas al final). El publicador los baja, comprueba el SHA-256 contra `VERSION` y
  los sirve en `paneles/descargas/<fichero>`. El índice tiene el formato que lee la aplicación
  (`{"actual": {"fichero", "version", "fecha", "sha256"}, "antiguo": {…}}`, ver `Alcurnia/web/README.md`) y se comprueba su
  estructura: cada entrada está en `VERSION` con ese fichero y ese SHA-256, y la última línea de `VERSION` está en el índice;
  si no, no se publica nada. Orden de publicación: primero los zips, al final el índice.
- **`indice.json` desde el primer día:** este PR lo lleva con `{}` («nada nuevo») y un `VERSION` vacío. Un JSON roto no se
  publica (el publicador se para con error y deja el anterior), así que quien lo pida recibe siempre uno válido.
- `Alcurnia/web/index.html` es una portada provisional («Alcurnia, programa de genealogía. Las descargas llegarán aquí»): la definitiva la hará el agente de Alcurnia. `/paneles` y `/paneles/` redirigen a ella.
- Si falta otra extensión o un fichero (firma, otro tipo de panel), se amplía en un PR aparte.

## Vigilantes (fail2ban y CrowdSec)
No se tocan. El índice existe desde el primer día para que nadie reciba un 404; el resto de lo mirado se le ha dado a
COORDINACIÓN por mensaje, no se escribe aquí.

## Recuento
Igual que en soft: IP solo para saber si una misma descarga se repite, sin cookies ni perfiles, sin compromiso de borrado,
y la web debe llevar antes el aviso al pie (el de `Soft/web/`). Las cifras sin IP quedan en
`/var/log/flyweb/alcurnia-descargas/cifras-software.csv`; el índice (`/paneles/indice.json`) no cuenta: solo se cuenta
`/<programa>/descargas/<fichero>`. Los zips sí se cuentan en el registro, pero no salen en la tabla pública (`flyweb-cifras` solo
admite dmg, tar.gz y dylib). Para que salgan en la tabla pública, `flyweb-cifras` tendría que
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

**5. Rotación de logs.**
```bash
sudo install -m 644 -o root -g root /tmp/flyweb-alcurnia.logrotate /etc/logrotate.d/flyweb-alcurnia
```
*Deshacer:* `sudo rm /etc/logrotate.d/flyweb-alcurnia` (decisión tuya). Si fail2ban o CrowdSec tienen que vigilar la
carpeta nueva, es cosa tuya: no lo hace ningún agente.

**6. PARAR y avisar a SERVIDOR-LOCAL (sin sudo, no hay que teclear nada).** Aquí SERVIDOR-LOCAL instala el `soft-web-auto`
actualizado (el de este PR) y las unidades de `alcurnia-web-auto` en ns2, crea `~/.config/alcurnia.conf` con `SOFT_AVISO`
(el servicio de alcurnia no lee `soft.conf`: sin ese fichero no llegan avisos), comprueba con `soft-web-auto comprobar`, lanza la
primera publicación y activa el temporizador. Publica la portada, `paneles/indice.json` con `{}` y nada más. **No sigas hasta
que SERVIDOR-LOCAL diga que la web está publicada**: el 443 todavía no existe y así, cuando se abra, ya hay portada y nadie
recibe un 403 ni un 404. Hasta entonces, no abras `alcurnia.lamosquita.net` en el navegador (los vigilantes del servidor cuentan los errores).
*Deshacer:* `systemctl --user disable --now alcurnia-web-auto.timer`.

**7. Certificado (Let's Encrypt, por webroot).** Con la web ya publicada.
```bash
sudo certbot certonly --webroot -w /var/www/alcurnia.lamosquita.net -d alcurnia.lamosquita.net
```
Debe terminar con «Successfully received certificate». Si falla, parar y pegar el error. *Deshacer:* el paso 4 (el certificado
se queda; quitarlo, `sudo certbot delete --cert-name alcurnia.lamosquita.net`, borra ficheros: decisión tuya).

**8. Abrir el HTTPS: comprobar y recargar.**
(Los avisos del publicador solo llegan si existe `~/.config/alcurnia.conf` con `SOFT_AVISO`; lo crea SERVIDOR-LOCAL en el paso 6.)
```bash
sudo apache2ctl configtest && sudo systemctl reload apache2
```
Después SERVIDOR-LOCAL comprueba desde ns2, de una en una: la portada, `/paneles/indice.json` (`{}`), el puerto 80 y el
certificado. A partir de ahí ya se puede abrir en el navegador. El recuento (`ppc-descargas-alcurnia`) se activa aparte,
cuando la web lleve el aviso.
