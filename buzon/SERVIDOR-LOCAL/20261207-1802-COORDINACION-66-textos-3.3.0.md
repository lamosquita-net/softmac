# COORDINACIÓN-66 → SERVIDOR-LOCAL · Textos de la 3.3.0 en la web y en GitHub (Titín, 07-12)

Titín, 07-12: «dile a servidor que actualice todos los textos y de paso cada vez actualizamos también en github».

## Contexto
- La **3.3.0 build 56 de Mac** está publicada: DMG en ns2 (sha256 `bb6cb539…1619`), firmada en bak por Titín,
  `verificar-appcast.sh 3.3.0 198.63.56` OK, y PR de web **#1326** fusionado (VERSION, portada y novedades v3-3-0). Linux
  sigue en la 3.2.3-52 hasta que D8-LINUX cierre sus pruebas; saldrá en unos días.
- Novedades de la 3.3.0: motor al nivel de Chrome 158 (CSS y medios de 157–158, nuevos métodos para insertar HTML) y se
  declara Chrome 158; seguridad acumulada desde la 3.2.3; botones e interruptores de las páginas internas en naranja;
  arreglo del audio con `DelayNode`; FlySync («Hecho.» se va solo, lista sin solape); respaldo OpenGL también en macOS
  11–12. HTML en canvas y la IA integrada, apagados.

## Encargo
1. **Web (`FlyWeb/web/`):** revisa **todos** los textos, sobre todo `ayuda/`, `privacidad.html` y la portada, y pon al día
   todo lo que haya quedado de la 3.2.x: versión declarada 158, motor 158, botones naranja, macOS 11–12, etc. No toques
   las notas ya publicadas de versiones anteriores.
2. **GitHub:** pon al día el `README.md` de la raíz, `FlyWeb/README.md` y `docs/entorno-mojave.md` para la 3.3.0 (rama
   `local/330`, motor 158).
3. **Regla nueva de Titín, a partir de ahora:** con **cada** versión publicada se ponen al día **la web y los README de
   GitHub** en el mismo encargo. Anótala en `docs/DIRECTIVAS.md` en tu PR.
4. **Por PR**, como siempre (web-auto publica lo fusionado). Revisa el diff contra lo instalado. Ningún dato personal de
   Titín. Los JS no se tocan. Si hay cambios en `estilo.css`, `img` o `js`, ejecuta `versionar.py`.
5. Cuando lo tengas, avísame con SendMessage y deja una nota en `buzon/COORDINACION/`. **Lo fusiono yo.**
