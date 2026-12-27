# Servidor de ppc.lamosquita.net: publicar y contar descargas

Estado: **propuesta, nada instalado.** Todo corre en ns2 como el usuario `servidor`, en unidades de usuario.
No toca `flyweb-web-auto` ni ningún vhost.

## `ppc-web-auto` (cada 30 min)
Publica `PowerPC/web` (o `G5/web` si no existe) de `main` y el DMG de cada línea de `VERSION`, bajado de la release `<utilidad>-<versión>`.
Admite `.dmg`, `.tar.gz` y `.dylib` y nombres de utilidad con guiones; el fichero debe acabar en `-<versión>.<extensión>`.
Exige PR fusionado, portada con el enlace y el SHA-256, y fichero con ese SHA-256. No borra ni sustituye descargas.

## `ppc-descargas` (cada día)
Lo usa también soft.lamosquita.net como segunda instancia (`PPC_SUBCARPETAS=1`, ver `Soft/servidor/README.md`); sin variables, ppc cuenta igual que siempre.
Lee el access log de Apache (sin cookies, sin cambiar el vhost) y apunta cada descarga real de `.dmg`, `.tar.gz` o `.dylib`.
- Cuenta: GET 200 completo, o 206 de la misma IP, User-Agent y fichero que en el día sumen el fichero.
  No cuentan HEAD, 304, descargas cortadas ni las nuestras desde 127.0.0.1. Los bots van aparte.
- `descargas-ip-AAAA.tsv`: fecha, fichero, IP, User-Agent, bytes, bot. Un fichero por año; **no se borra nada**
  (decisión de Titín). La IP solo sirve para saber si una misma descarga varias veces: ni perfiles ni cruces.
- `totales.tsv`: día, fichero, descargas, IP únicas, bots, y «GitHub (sin IP)»: lo que ha subido ese día el
  `download_count` del fichero en las releases cuya etiqueta empieza por `ratong5-`, `libsqlite3-` o `sentinel-`
  (`PREFIJOS` en el guion; una utilidad nueva se añade ahí; solo ficheros que acaban en `-<versión>.<extensión>`) (API pública, sin token). Sin IP, se conserva.
  El primer día recoge todo el acumulado anterior.
- Límite: en los 206 se suman bytes, no rangos; reintentos solapados podrían contar de más.

## Cifras públicas (propuesta, sin hacer)
No se publican en ppc. `ppc-descargas` deja en la carpeta del registro `cifras-software.csv`, sin IP
(`fecha,tipo,dmg,descargas`; `sw` = desde ns2, `gh` = GitHub). Para el apartado «por software» de la página de cifras
de FlyWeb, `flyweb-cifras` añadiría esas líneas a su `cifras.csv`. Haría falta: admitir `sw` y `gh` en el validador de
`flyweb-desplegar` (lo instala Titín), el apartado en `cifras.html` y `cifras.js` (el JS lo instala Titín).

## `~/.config/ppc.conf` en ns2 (no va al repositorio)
`PPC_AVISO=` (destinatario de los avisos; vacío, sin correo).

## Instalación
1. Titín, una vez: `sudo install -d -o servidor -g adm -m 2750 /var/log/flyweb/ppc-descargas`
2. SERVIDOR-LOCAL, sin sudo: guiones en `~/bin`, unidades en `~/.config/systemd/user`,
   `ppc-web-auto comprobar` y `systemctl --user enable --now ppc-web-auto.timer ppc-descargas.timer`.
