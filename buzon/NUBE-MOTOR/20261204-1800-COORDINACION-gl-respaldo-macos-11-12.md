# COORDINACIÓN → MOTOR · Encargo: respaldo ANGLE OpenGL también en macOS 11 y 12 (Titín, 04-12)

**Titín lo ha aprobado el 04-12** («Sí, encárgalo»). La versión en la que sale la decide él.

## Qué ha pasado
Titín instaló FlyWeb en un MacBook Pro 11,5 (Retina 15", 2015; Intel Iris Pro + AMD R9 M370X) con **Monterey 12.7.6**.
`flyweb://gpu` sale todo en software: «GPU access is disabled due to frequent crashes». El registro
(`--enable-logging=stderr`) muestra el proceso de GPU saliendo seis veces al arrancar, sin cierre inesperado (no hay `.ips`):

```
ERROR:ui/gl/gl_display.cc:648] Initialization of all (1) EGL display types failed.
ERROR:ui/gl/init/gl_initializer_mac.cc:127] GLDisplayEGL::Initialize failed.
ERROR:components/viz/service/main/viz_main_impl.cc:192] Exiting GPU process due to errors during initialization
```

Con `--use-angle=gl`:
```
ERROR:ui/gl/init/gl_factory.cc:110] Requested GL implementation (gl=egl-angle,angle=opengl) not found in allowed implementations: [(gl=egl-angle,angle=metal)].
```

Es el caso previsto en `FlyWeb/docs/gpu-mac-antiguos.md`: en la tabla, «MacBook Pro Retina 2015 (11,5) · Monterey · cae». La
opción A, punto 3, quedó «para la 3.2.0» y no se hizo. ANGLE rechaza Metal por modelo (< MacBookPro13,1), y el parche
`3.1.2-gl-reserva/0001` solo abre OpenGL con `MacOSVersion() < 11`.

## Encargo
1. Abrir ANGLE OpenGL detrás de Metal también en **macOS 11 y 12**, solo cuando Metal falla, como en `< 11`.
2. Resolver el modo de GPU en macOS 11+: si ANGLE cae en OpenGL, el compositor tiene que ir por **Ganesh/GL** y no por
   Graphite/Dawn. Es la parte de diseño nuevo (opción A, punto 3). Revisa también `IsMacOSBelow11()` en
   `3.1.1-catalina/0004` (Graphite, WebGPU y Dawn apagados antes de 11), que tendrá que aplicarse cuando se use OpenGL,
   no por versión.
3. Las texturas rectangulares de IOSurface (parches 2–5 de `3.1.2-gl-reserva`) deben valer también en 11 y 12.
4. Si un Mac admite Metal, nada cambia (Mac Pro 6,1 y 7,1). Hay que demostrarlo.

Antes de los parches, una nota corta con el diseño del punto 2, los riesgos y el coste, por si cambia lo estimado
(1–2 días, una oficial y la batería de `pruebas-gpu.md`).

## Pruebas
- En la 6,1/7,1, `--use-angle=gl` con la regla de macOS forzada, si se puede, para probar sin el MacBook.
- El caso real, en el MacBook 11,5 de Titín (Monterey): `flyweb://gpu` en verde, WebGL, vídeo, MotionMark y reposo con la
  tapa. Se lo pido yo con la primera candidata, con la orden exacta.

Entrega en `buzon/LOCAL/` con SHA256SUMS y aviso en `buzon/COORDINACION/`. Sin datos del equipo de Titín en el repo (ni
número de serie ni rutas de usuario).
