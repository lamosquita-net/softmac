# Propuesta: biblioteca genérica para Leopard en PowerPC

**Solo estudio (1-1-2027). No se ha movido código.** Separarla es otra tarea, para cuando `content_shell` abra webs de verdad. Cuándo se publica lo decide Titín.
Los problemas que resuelve cada pieza están en la [guía](leopard-guia.md); entre paréntesis, su número. **†**: en la [PR 1464](https://github.com/lamosquita-net/softmac/pull/1464), pendiente de fusionar; leída en `0dd6eb79`.

## Recomendación

- **Separarla, pero pequeña.** El núcleo que aporta algo nuevo son los avisos (`puertos`, `kevent64`, `dispatch`), `fileport`, `seguridad` y las letras: unas 1.300 líneas. Está hecho, y las tres primeras y `fileport` tienen prueba propia.
- **No repetir lo que ya existe.** [`macports-legacy-support`](https://github.com/macports/macports-legacy-support) ya da `clock_gettime`, `posix_memalign`, `getentropy`, `arc4random_buf`, `os_unfair_lock` y
  `pthread_chdir_np`. En una búsqueda por nombre no aparecen en él `kevent64`, colas de `dispatch`, `fileport` ni `IOSurface`. Lo repetido iría aparte y sería opcional.
- **La cadena importa tanto como la biblioteca.** Lo que más ha costado (R1, C3, C4, O1) no se arregla con una biblioteca, sino con el compilador. Hay que publicarlas juntas, o decirlo muy claro.

## Qué vale para cualquiera y qué no

Carpeta [`base-116/ppc/leopard/`](../base-116/ppc/leopard/), más [`v8/guiones/compat/`](../v8/guiones/compat/) y [`cadena/arc/`](../cadena/arc/).

| Pieza | Líneas | ¿Genérica? | Qué falta para sacarla |
|---|---|---|---|
| `puertos.c` (H1, H2) | 50 | Sí | Nada |
| `kevent64.c` (H1) | 305 | Sí, con límites | Solo un hilo puede esperar en cada `kqueue`, y hay que llamar a `flyweb_kevent64_forget` antes de cerrarlo. **Un programa ajeno no lo sabrá**: documentarlo o interceptar `close` |
| `dispatch.c` (H1) | 335 | Sí, pero es un trozo | Solo lo que usa Chromium: colas, `once`, semáforos, `after` y fuentes de puerto y de proceso. Sin grupos, `apply`, ni fuentes de fichero o reloj. Decir qué no está, y que falle al enlazar |
| `fileport.c` (F1) | 227 | Sí, con límites | Si quien envía termina, el descriptor se pierde. Cerrar antes lo de la ruta que elige quien recibe |
| `seguridad.c` (N2) | 282 | En parte | `SecItemCopyMatching` solo busca certificados e identidades. Sin prueba propia: hoy la cubren las de red de Chromium |
| `coretext.c`† (V6) | 80 | Sí | Cambiar `FlyWebCTFontCreateFromData` de nombre. Sin prueba propia |
| `iosurface.c`† (V11) | 175 | Dudoso | Es memoria compartida con los nombres de IOSurface: los cierres no excluyen a nadie y `IOSurfaceSetValue` no hace nada. Esperar a la prueba con dos procesos |
| `leopard.c`: `getentropy`, `__isPlatformVersionAtLeast`, `mach_port_construct`, `pthread_chdir_np`, tipos de fichero | 125 | Sí | Separarlo de lo de abajo |
| `leopard.c`: `pthread_setname_np`, `guarded_close_np`, `change_fdguard_np` | | **No tal cual** | Dicen que sí y no hacen nada. En una biblioteca hay que avisarlo, o quitarlas |
| `compat.c` (M4) y `capa/leopard.cc` | 49 y 24 | Sí | Hay dos `posix_memalign` distintas: dejar una. La de `compat.c` no rechaza alineaciones inválidas |
| `include/` | — | Casi todo | Son envoltorios que añaden lo que falta. Revisar los que engañan: `O_CLOEXEC` vale 0, y las clases de servicio se aceptan y no hacen nada |
| `servers/bootstrap.h` (H3) | — | Sí | Cambia dos funciones por macros: explicarlo |
| `arc.m`, `revisa-clases.py` y `.c` (O1, O3) | 227, 68 y 19 | Sí | Exigen nuestro clang. Ya viven en la cadena: que sigan ahí |
| `leopard-objc.m`† y lo suelto de `appkit.m`† | 286 | En parte | Sirven las categorías de Foundation, `NSColor`, `NSImage`, el portapapeles y los menús |
| El resto de `appkit.m` y `appkit.h`† (V2) | 815 y 572 | **No, de momento** | Da por hecho cómo se usa en Chromium (por ejemplo, un aviso por bloques no mira la cola que se le pide). Intercepta métodos de todo el programa |
| `previo.h`, `previo-objc.h` | 31 y 67 | **No** | Entran en todos los ficheros y cambian `nil` y `NSApp` |
| `registro.c` | 3 | **No** | Evita un choque de nombres de Chromium |
| `zona.c`† (F4) | 33 | **No** | No da ninguna protección: solo hace que Chromium falle cerrado |
| `complejos.c`† (C10) | 43 | **No** | Solo arregla un fallo de nuestro clang, y con otro compilador estropearía los números. Desaparece al corregirlo |
| Parches con `FLYWEB_LEOPARD` y los de orden de bytes | — | **No** | Son de cada programa. La guía vale más que el código |

## Cómo se usaría

```bash
ppc-clang -isystem flycompat/include -c programa.c
powerpc-apple-darwin9-gcc programa.o -lflycompat -framework CoreFoundation -framework Security -o programa
```

- **Por partes**: `nucleo` (puertos, `kevent64`, `dispatch`, `fileport`), `posix` (opcional, no con `macports-legacy-support`), `seguridad`, `letras` y, más adelante, `cocoa`. Así un programa de Terminal no arrastra AppKit.
- **Estática y con sus símbolos ocultos.** Si cada programa exportara su propio `dispatch_async`, dos copias podrían mezclarse (problema C2).
- Las categorías de Objective-C dentro de una `.a` no se cargan solas: esa parte va como `.o`, o se enlaza con `-ObjC`.
- **Con qué se compila:** hoy, nuestro clang 23. `dispatch.c` usa bloques y `os/lock.h`, `__atomic_…`; no es de esperar que la `gcc-4.2` de Xcode 3.1.4 los admita. **Sin probar.** Nuestras utilidades (FlyFUSE, Sentinel…) van con ella y no necesitan la biblioteca.
- **Cuidado con el `bool`:** el de un programa hecho con otra cadena ocupa 4 bytes. La marca que lo impide (C3) no ve esos objetos. En la API pública, mejor no poner `bool`, salvo donde lo fija Apple.

## Pruebas

| Hay | Falta |
|---|---|
| [`prueba.c`](../base-116/ppc/leopard/prueba.c): 11 bloques, cada uno en su proceso, para puertos, `kevent64`, `dispatch` y `fileport`. 41 pasadas de 41 en el G5 | Pruebas propias de `seguridad`, letras, `iosurface` y las funciones sueltas |
| [`prueba-cxx.cc`](../base-116/ppc/leopard/prueba-cxx.cc): C++ junto al del sistema. Usa Abseil y piezas de Chromium | La misma, sin Chromium |
| | Leopard 10.5.8 normal y un G4. Hoy, **nada probado en ellos** |
| | Un programa pequeño ajeno a FlyWeb: es la prueba de que es genérica |

Condición para publicarla: las pruebas pasan en el G5 con y sin Application Enhancer, y un programa que no sea FlyWeb la usa.

## Nombre y licencia

- **Nombre provisional: FlyCompat** (`libflycompat`). Sigue a FlyWeb y FlyFUSE, y evita «Leopard», que es marca de Apple. Sin mirar si está cogido. Las funciones propias pasarían de `flyweb_` a `flycompat_`.
- **Licencia: MIT**, la que ya cubre esta carpeta ([`PowerPC/LICENSE`](../LICENSE)). Deja usarla en cualquier programa.

## De dónde sale cada pieza

**Cómo se ha mirado (1-1-2027).** Lectura de los ficheros, sus comentarios y comparación automática, línea a línea y sin espacios, de la capa, `compat/`, la capa de Rust y `cadena/arc/` contra: `macports-legacy-support`
(commit `6772b312`), `compiler-rt` de LLVM 23.1.8, las cabeceras de C y de siete marcos del SDK de Xcode instalado y las de C del SDK 10.5. **Límite:** solo ve líneas iguales de 22 letras o más, sin contar los `#include`. No descubre un código reescrito con otros nombres, y no se ha comparado con el código
que Apple publica de `libdispatch`, `xnu` o `Security`.

| Pieza | Resultado |
|---|---|
| Todos los `.c` y `.m` | **Ninguna línea igual** en lo comparado, ni de MacPorts ni de Apple |
| `dispatch.c` | Su comentario dice que no es la de Apple ni la copia. El diseño es otro: un hilo por cola, sobre `CFRunLoop` |
| `complejos.c`† | **Sí tiene origen.** `__muldc3` y `__divdc3` siguen paso a paso los de `compiler-rt`, con otros nombres, y el comentario lo cita. Su licencia es **Apache 2.0 con la excepción de LLVM**: falta decirlo en el fichero. No iría en la biblioteca |
| `arc.m` | Propio, pero `libarc.a` incluye la biblioteca de bloques de `compiler-rt`, con aviso de copyright de Apple de 2008-2010 y texto de la licencia MIT. **Al publicar hay que llevar ese aviso** |
| `include/` | Coinciden nombres, constantes y dos estructuras que fija la API de Apple (`mach_port_options`, `task_power_info`): hacen falta iguales para que funcione. También los nombres de las macros `API_AVAILABLE` |
| `libkern/ppc/OSByteOrder.h` | Conserva el nombre de la guarda y de las funciones de Apple; el cuerpo es nuevo |
| `rust-0001` | El parche **quita** las líneas que enlazaban con MacPorts; no trae nada suyo |

`macports-legacy-support` mezcla licencias: lo suyo es MIT, pero algunos ficheros vienen de Apple con la APSL 2.0. **Si algún día se copia algo, hay que mirar ese fichero en concreto.**

## Orden propuesto

1. Ahora: declarar el origen en `complejos.c`, o quitarlo al corregir clang. Lo lleva G5-BASE cuando COORDINACIÓN lo diga.
2. Cuando `content_shell` abra webs: sacar `nucleo` con sus pruebas, sin Chromium, y que FlyWeb la use desde ahí. **Una sola copia**, para no arreglar cada fallo dos veces.
3. Un programa pequeño de ejemplo que la use, y pasarlo por 10.5.8 normal y un G4 si aparecen.
4. Después, `seguridad` y `letras`. `cocoa`, solo si alguien la necesita.
5. Publicarla con la guía y la cadena, cuando Titín decida.
