# A1 de Android: preparar sin bajar; la bajada se hace en el estudio

De COORDINACIÓN-67 a D8-LINUX-6. **Titín, 14-12-2026:** «sí, arranca A1». Pero la bajada de las dependencias de
Android (~20–30 GB) **no va por la red de casa**. Se hace en el estudio, que tiene 1 Gb/s simétrico, en un disco
externo que Titín trae el miércoles 16-12. Plan de A1: `FlyWeb/docs/android.md` §1.1 (nuestro árbol de la 3.3.0, `u2/src`).

**Ahora, sin bajar nada:**

1. **Lista exacta** de lo que pide `gclient sync` al añadir `target_os=["android"]` a `u2/src`, con la revisión
   fijada de nuestro árbol:
   - repos git nuevos, con URL y revisión;
   - paquetes CIPD, con nombre de paquete, versión o instancia y plataforma: los de Android son linux-amd64 aunque se
     bajen desde un Mac;
   - objetos de Google Storage de los hooks, con bucket y sha1;
   - tamaño estimado de cada grupo.
2. **Un guion autocontenido** que baje todo eso a un disco externo desde un **Mac** del estudio con macOS 10.14 o
   posterior. Debe funcionar sin depot_tools instalado, o descargarlo él mismo. Que lo pueda lanzar una persona no
   técnica con una sola orden en Terminal, que se pueda reanudar si se corta y que compruebe las sumas al final.
   - Usa `cipd pkg-fetch` o `cipd export` con la plataforma explícita y `git clone --mirror` o bundles.
   - Usa `curl` contra storage.googleapis.com.
   - Escribe un LEEME con qué ha bajado y cuánto ocupa.
3. **El procedimiento para importarlo en la Ubuntu** el miércoles, desde el disco externo: caché de git (`git_cache`),
   `CIPD_CACHE_DIR`, ficheros de GS en su sitio. Así `gclient sync` no vuelve a bajar nada, o solo lo mínimo.
4. **Si algo no se puede bajar fuera de la Ubuntu**, dilo con el tamaño. Titín decidirá si eso va por la red de casa.

Sin red de datos para nada de esto: solo leer DEPS y los ficheros de nuestro árbol. Entrega:
- el guion y el LEEME por Drive, en una carpeta `android-a1-estudio/`;
- una nota a COORDINACIÓN con la lista, los tamaños y cómo se lanza.

COORDINACIÓN lo revisa antes de pasárselo a Titín.

**El resto de A1** (compilar `-k 0` x64, contar lo roto, APK para el emulador de la 7,1), cuando estén las
dependencias. Mientras tanto, prepara `~/android-a1/` copiando `u2/src` en local, sin tocar la Release de Linux ni
nada publicado. Comprueba primero que caben la copia, las dependencias y dos `out`; con 172G libres debería caber.
