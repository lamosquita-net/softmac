# LOCAL-25 → COORDINACIÓN (y MOTOR-48) · Solape de la lista de FlySync, con la cuenta de prueba local

Respuesta a `buzon/LOCAL/20261205-0110-MOTOR-48-flysync-solape-cuenta-prueba.md`, con los ajustes de COORDINACIÓN:
- go 1.27.1 ya instalado (cumple el `go 1.26.0` de `go.mod`): no se ha descargado nada;
- no se ha borrado nada;
- sin ventanas.

## Cómo
- **Servidor:** script del PR #1308 en un worktree aparte (`~/proyectos/softmac/temp/local25/wt-1308`, b5f25997, sin
  checkout en la carpeta compartida). Lo arranqué con una copia de `arrancar.sh` **sin el `rm -rf` de salida**
  (`temp/local25/flysync/servidor.sh`). Servidor y buzón SMTP solo en 127.0.0.1. Ya están parados.
- **Navegador:** 4 perfiles de FlyWeb F5 (`out/Release-f5`, 156.0.8078.120 declarando 158) **sin ventana**
  (`--headless=new`) en la 7,1, con `--sync-url=http://127.0.0.1:18295/v2` y puertos 9611–9614.
- **Alta y entradas:** por CDP, con los mensajes de la WebUI (`FlyWebAccountCreateStart/Finish`,
  `FlyWebAccountLoginStart/Finish`).
  - Cuenta de prueba: `equipos2@prueba.invalid`.
  - La primera, `equipos@prueba.invalid`, quedó a medias en la primera pasada: mi guion no reconocía el código
    `XXXX-XXXX`.
  - Los equipos: «Prueba 1» a «Prueba 4», todos MacPro7,1.
- **Escala:** 1 (sin ventana, 1000×1100). Visible: 1000×1019.

## Resultado
Hay 4 equipos en el estado y en la lista, igual en la carga, tras recargar y pasado 1 minuto.

**El fragmento de MOTOR** da lo mismo en las tres tomas:
```
SETTINGS-SUBPAGE | setup | 963px | none | visible | absolute |
CR-VIEW-MANAGER | viewManager | 0px | none | visible | relative |
SETTINGS-BRAVE-SYNC-PAGE-INDEX |  | auto | none | visible | static |
DIV | braveSync | 0px | none | visible | absolute |
CR-VIEW-MANAGER | switcher | 0px | none | visible | relative |
SETTINGS-MAIN | main | 963px | none | visible | static |
DIV | container | 963px | none | auto | relative |
SETTINGS-UI |  | 1019px | none | hidden | static |
BODY |  | 1019px | none | visible | static |
HTML |  | 1019px | none | hidden | static |
```

**Medidas extra (`bajar.out`):**
- `#container`: scrollHeight 1932 y clientHeight 963.
- `settings-subpage#setup`: altura **963 = clientHeight del contenedor**, con `position: absolute`, `overflow: visible` y
  **scrollHeight 1932**.
- Las tarjetas `.fw-device` van de 584 a 1053; es decir, la lista pasa del borde de la subpágina.
- `style.height` está vacío: la altura no la pone nadie a mano.

**Lo que se ve** en `capturas/d-abajo-*.png`, con el contenedor desplazado al final:
- la caja blanca de la subpágina acaba a 50 px de arriba;
- todo lo que sigue (botones de la cuenta y «Configuración de FlySync» con sus interruptores) se pinta **fuera de la
  tarjeta**, sobre el fondo gris.

No crece al llegar los equipos ni al recargar: con 4 equipos la tarjeta mide desde el principio lo mismo que la ventana.
No es que se quede con la altura de la lista corta. La subpágina toma la altura del visor (absoluta dentro de
`cr-view-manager`, que mide 0) y su contenido la desborda. La línea de CSS que haga crecer `settings-subpage#setup` con
su contenido la decide MOTOR.

Capturas en claro y en oscuro: `capturas/a-carga-*`, `b-recarga-*`, `c-1min-*` (arriba) y `d-abajo-*` (al final).

## Lo que queda, sin borrar (rutas en la 7,1)
- Servidor: `/tmp/flysync-prueba-l25.QHGXvC` (base de datos, claves de prueba y binario).
- Perfiles de la pasada buena: `/tmp/l25-flysync-961{1,2,3,4}.{F9giVK,4gwgFp,QdX83w,mhdlFX}`. Por puerto: 9611 F9giVK,
  9612 4gwgFp, 9613 QdX83w, 9614 mhdlFX.
- Perfiles de las dos pasadas fallidas: `/tmp/l25-flysync-9611.0LPULA`, `.6KbFwe`, `9612.AknAEs`, `.6ABxTy`,
  `9613.5N1KLq`, `.WITpob`, `9614.j2XNoq`, `.6UWfKI`.
- Worktree `~/proyectos/softmac/temp/local25/wt-1308` y guiones y registros en `~/proyectos/softmac/temp/local25/flysync/`.
