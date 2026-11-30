# Estado de los servicios de FlyWeb en ns1 y ns2 (SV.2)

Informe de SERVIDOR-LOCAL (SERVIDOR-LOCAL-2), **09-10-2026, ~13:55 (hora peninsular); puesto al día a las 15:00** (1.9 publicada y `web-auto` nuevo). Sustituye al del 05-10 (auditoría E1),
que quedó atrás. **Fuente: ns1 y ns2**, mirados desde dentro como usuario `servidor` en tres sesiones SSH de solo
lectura, una por paso y nunca a la vez (ns2, ns1 y otra vez ns2); comprobaciones web desde el propio ns2 con
`--resolve …:443:127.0.0.1`. Cambios aplicados, uno a uno: [`CAMBIOS.md`](CAMBIOS.md). Lo que no se ha vuelto a mirar
hoy va marcado «(05-10)».

## Aviso

**Ojo, FilesMatch global (30-11):** el `apache2.conf` de ns2 niega en todos los sitios, entre otros, `.csv`, `phpp`, `.conf`, `.log`, `.tmp`, `.old` y los nombres con «.php.». `cifras.csv` se sirve por una excepción `<Files "cifras.csv">` en el vhost de `flyweb.` (`e0/apache/flyweb-vhosts.conf`); cualquier otro fichero público con uno de esos nombres necesita la suya, o dará 403. Además, un `conf-enabled/wordpress-security.conf` global añade `X-Frame-Options` y `Referrer-Policy`, deja `Server: Apache` y páginas de error sin firma.

## Servicios

| Servicio | En producción | Qué falta |
|---|---|---|
| `flyweb.lamosquita.net` (web) | 200. Diseño del HUMANO (06-10), JS en `js/` root:root instalados por el HUMANO. **FlyWeb 1.9** publicada por `web-auto` a las 14:30; la portada enlaza la 1.9. En `descargas/`: 1.0 (sin enlazar), 1.3 a 1.9 (`web-auto` borró la 1.2 por el límite de 10). Registros con IP, 14 días | PR #120 (enlaces a `novedades.html`), del HUMANO |
| `flyweb-web-auto` | Temporizador de usuario de `servidor`, cada 10 min; `~servidor/bin/flyweb-web-auto` `9d66aa97…` (= repo; instalado el 20-10 a las 17:27, PR #324: respaldo de `viene_de_pr`; antes `e3638f84…`, PR #119). A las 14:30 publicó la 1.9 sola. `comprobar` (14:54): publicaría `novedades.html` y `ayuda/index.html` | — |
| `flyweb-cifras` | Temporizador cada hora; `~servidor/bin/flyweb-cifras` `67e9ef48…` (= repo; desde el 19-10: sin la oficina en la web, IP distintas en un `ip.csv` privado y **solo descargas completas**; 14 días recontados el 20-10); sube `cifras.csv` con `flyweb-desplegar cifras` (última subida 13:16). `cifras.csv` 200 | — |
| `components.` (go-update) | `flyweb-components` activo, solo `127.0.0.1:8192`; binario `0e776013…`; unidad `84d379be…` (= repo). `_estado.json` 200 | — |
| `proxy.` (Safe Browsing, diccionarios) | Raíz 404. Safe Browsing funciona desde el 05-10 con clave nueva (IPv4 + IPv6 /64) (05-10) | — |
| `updates.` (Sparkle) | `stable/appcast.xml` 200; anuncia **1.9, 1.8.1, 1.8, 1.7.1 y 1.7**. En `updates/`: 1.2 a 1.9 (**10 DMG, el límite**). `stable/` es de `flywebsubida` (lo escribe bak). **Desde el 09-10 (E2-06) solo sirve `FlyWeb-<versión>.dmg` y `stable/appcast.xml`; lo demás, 403** | Ver «Siguiente» (límite de 10 DMG) |
| `sync.` (flyweb-sync) | `flyweb-sync` activo, solo `127.0.0.1:8295`; binario `6b690b21…`; unidad `e9b1b783…` (= repo). Raíz 404. En uso real | Copia de `sync.db` en bak: decisión del HUMANO (05-10) |
| DNS (ns1) | `named` activo. Zona `lamosquita.net` `e46b2ca9…`, serie **2026100501**, `named-checkzone` OK. `flyweb.`, `components.`, `proxy.`, `updates.` y `sync.` → 51.91.19.170; sin AAAA | — |

Certificado TLS de `flyweb.lamosquita.net` (certbot, ECDSA; es el de los servidores, **no** el de firma de Apple con el que se compila FlyWeb): **caduca el 3-01-2027 13:09 UTC** (86 días hoy; certbot lo renueva solo unas semanas antes, hacia principios de diciembre). Cubre 5 nombres
(`flyweb.`, `components.`, `proxy.`, `updates.`, `sync.`) (05-10). Renovación: temporizador de certbot, y `certbot renew
--dry-run` correcto el 05-10 (HUMANO). fail2ban activo con 13 jaulas; apache con `configtest` en Syntax OK.

## Qué coincide con el repo

| | Producción (09-10) | Repo |
|---|---|---|
| `/usr/local/sbin/flyweb-desplegar` | `fc63d884…` (instalado por el HUMANO el 09-10, 14:42; antes `e4faf154…`; acepta `novedades.html`) | `acceso/flyweb-desplegar`: **igual** |
| `~servidor/bin/flyweb-web-auto` | `9d66aa97…` (20-10; antes `e3638f84…` y `61dccb69…`) | `web-auto/flyweb-web-auto`: **igual** |
| `~servidor/bin/flyweb-cifras` | `67e9ef48…` (20-10; antes `38b45710…`, `f8a4259f…` y `6ad19661…`) | `cifras/flyweb-cifras`: **igual** |
| `/etc/systemd/system/flyweb-components.service` | `84d379be…` | `systemd/flyweb-components.service`: **igual** |
| `/etc/systemd/system/flyweb-sync.service` | `e9b1b783…` | `systemd/flyweb-sync.service`: **igual** |
| `/etc/logrotate.d/flyweb` | `418ab467…` | `e0/logrotate/flyweb`: **igual** |
| `/opt/flyweb-components/flyweb-components` | `0e776013…` | `CAMBIOS.md`: igual |
| `/opt/flyweb-sync/flyweb-sync` | `6b690b21…` | `CAMBIOS.md`: igual |
| `lamosquita.conf` (`/etc/apache2/sites-available/`) | `aa2dee3c…` (tras E2-06; antes `1e63fc85…`) | `CAMBIOS.md`: igual. Se comparte con otros sitios del HUMANO: de FlyWeb solo se toca lo que ponen los `e2/*.sh` |
| `sudo -l` de `servidor` | `apachectl configtest`, `reload apache2`, `daemon-reload`, `restart` de `flyweb-components` y `flyweb-sync`, `start`/`stop`/`enable`/`disable` de `flyweb-sync`, `sudoedit` de `lamosquita.conf`, las dos unidades y `logrotate.d/flyweb`, `ss -ltnp`, `certbot certificates`, `fail2ban-client status`, `cscli decisions list`, `ls -l /var/lib/private/flyweb-sync/` y `flyweb-desplegar`. **Sin `apachectl -S`** | `acceso/sudoers-ns2` `71c123e7…` (las mismas órdenes) |
| Ficheros de claves | `/etc/apache2/flyweb-{components,proxy}-keys.conf`, root 0600 (no legibles por `servidor`) | Fuera del repo (modelos `.ejemplo`) |

Privacidad (comprobada hoy): **0 direcciones IPv4** en los registros de `components`, `proxy`, `updates` y `sync`; los
registros de FlyWeb listados son `0640 root:adm`; `/var/log/flyweb-deploy/desplegar.log` existe y registra cada despliegue.

## Hallazgos del 05-10, uno a uno

1. **IP de cliente en un registro «sin IP»:** resuelto (E2-01); hoy, 0 IP en esos cuatro registros.
2. **Appcast con versiones malas:** resuelto el 05-10 (157.64.2 y .3 retiradas; firmador con `retirar`).
3. **Sobrante en el vhost de `components.`:** resuelto (E2-01).
4. **Registros legibles por cualquier usuario:** resuelto (`create 0640 root adm`; los actuales, también).
5. **IPv6 de ns2** (`2001:41d0:203:54aa::/64` es la *Subnet-Router anycast*, RFC 4291): sin cambios; HUMANO, sin prisa, antes de publicar AAAA.
6. **Sin rastro de despliegue:** resuelto; `desplegar.log` activo.
7. **Incidente del 05-10 (`apachectl -S`):** resuelto con clave nueva y sudoers sin `-S` (comprobado hoy con `sudo -l`). La clave de servicio de `components.`: decisión del HUMANO.

## Siguiente

- **Pasada de `web-auto` de las 15:02:** publicará `novedades.html` y `ayuda/index.html` (PR #119). Después, el HUMANO puede fusionar el PR #120 (enlaces a `novedades.html`); si algo no llega a la web: `~servidor/.local/state/flyweb-web-auto/registro.log`.
- **Límite de 10 DMG en `updates/`:** ya están los 10 (1.2 a 1.9). Con la 1.10 hay que quitar el más antiguo con `flyweb-desplegar borrar` (SERVIDOR-LOCAL, tras la subida de PUBLICACIÓN y con el appcast ya sin esa versión), no a mano.
- **PR #99** (borrador, COORDINACIÓN): privacidad con `sync.` y `web-auto` que se para si un JS difiere de `main`. Al fusionarse, reinstalar `~servidor/bin/flyweb-web-auto` (comprobar suma) y anotarlo.
- **E2-06 aplicado el 09-10 (~15:07)** (PR #121, sin fusionar aún: hay que fusionarlo para que `e0/` y `e2/` reflejen producción). Un canal nuevo de Sparkle (p. ej. `updates/beta/appcast.xml`) necesita su propio `<Directory>`; si no, da 403.
- **Puntos del auditor sin decidir (HUMANO):** que `web-auto` vigile en cada pasada el DMG y las páginas publicadas (hoy sale antes si nada cambió); quitar `FW_EDITAR` o vhosts en `flyweb.conf` propio; `$INCLUDE` para que `servidor` no edite toda la zona; `servidor` fuera de `adm`; claves fuera de los `Define`. Los que tocan sudoers o accesos, solo con orden escrita del HUMANO.
- **Salvaguarda contra baneos** puesta por el HUMANO y el auditor el 07-10 en los tres servidores: falta el detalle para anotarlo en `CAMBIOS.md`.
- **Sudo de `claude` en bak:** el HUMANO lo limitó el 07-10 a `systemctl start flyweb-firma.service`; no hace falta para publicar.
