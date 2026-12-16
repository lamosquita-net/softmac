# Servidor de ppc.lamosquita.net: publicar y contar descargas

Estado: **propuesta, nada instalado.** Todo corre en ns2 como el usuario `servidor`, en unidades de usuario.
No toca `flyweb-web-auto` ni ningún vhost.

## `ppc-web-auto` (cada 30 min)
Publica `G5/web` de `main` y el DMG de cada línea de `VERSION`, bajado de la release `<utilidad>-<versión>`.
Exige PR fusionado, portada con el enlace y el SHA-256, y DMG con ese SHA-256. No borra ni sustituye DMG.

## `ppc-descargas` (cada día)
Lee el access log de Apache (sin cookies, sin cambiar el vhost) y apunta cada descarga real de `.dmg`.
- Cuenta: GET 200 completo, o 206 de la misma IP, User-Agent y fichero que en el día sumen el fichero.
  No cuentan HEAD, 304, descargas cortadas ni las nuestras desde 127.0.0.1. Los bots van aparte.
- `descargas-ip.tsv`: fecha, fichero, IP, User-Agent, bytes, bot. Las líneas de más de `RETENCION_DIAS`
  (propuesta: 90) **se eliminan automáticamente**.
- `totales.tsv`: día, fichero, descargas, IP únicas, bots, y «GitHub (sin IP)»: lo que ha subido ese día el
  `download_count` del DMG en las releases `ratong5-*` (API pública, sin token). Sin IP, se conserva.
  El primer día recoge todo el acumulado anterior.
- Límite: en los 206 se suman bytes, no rangos; reintentos solapados podrían contar de más.

## `~/.config/ppc.conf` en ns2 (no va al repositorio)
`PPC_AVISO=` (destinatario de los avisos; vacío, sin correo) y `RETENCION_DIAS=90`.

## Instalación
1. Titín, una vez: `sudo install -d -o servidor -g adm -m 2750 /var/log/flyweb/ppc-descargas`
2. SERVIDOR-LOCAL, sin sudo: guiones en `~/bin`, unidades en `~/.config/systemd/user`,
   `ppc-web-auto comprobar` y `systemctl --user enable --now ppc-web-auto.timer ppc-descargas.timer`.
