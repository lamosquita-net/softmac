# Objective-C con ARC en Leopard de 32 bits (31-12-2026)

ARC funciona en el G5 con nuestro clang 23 para 10.5, también con variables y propiedades fuera de `@interface`, como las escribe Chromium.
`compila.sh carpeta` compila los 25 casos de siempre y dos más, comprueba que 6 usos peligrosos se rechazan y deja los programas para el G5.

**En el G5** ([`definitiva-g5.txt`](../../resultados/definitiva-g5.txt)), con `-O0` y con `-O2`, sin quejas de `malloc`:

| Programa | Qué prueba | Resultado |
|---|---|---|
| `arc` | Lo básico de ARC, excepciones | Bien |
| `oculta` | Variables escondidas y sin solapes, con una hija detrás; bloques; literales y subíndices | Bien |
| `hilos` | Unos hilos sueltan objetos mientras otros los leen por una `__weak`, con objetos propios y de CoreFoundation | Con `-O2`, 33 millones de objetos y 15 millones de lecturas: ninguna a un objeto muerto, ninguno sin liberar |
| `carrera` | El orden exacto en que un objeto podía destruirse con otro hilo usándolo, forzado 20 veces | Bien, 20 de 20; con la biblioteca de antes, destruidos los 20 ([`segunda-tanda-g5.txt`](../../resultados/segunda-tanda-g5.txt)) |
| `pisa-sin-revisar` | El peligro de verdad: una hija que no ve la variable de su madre | La madre lee 99 donde guardó 7 |
| `pisa-revisado` | El mismo, con la comprobación de arranque | Se cierra antes de `main` y dice qué clase es |

## Cómo se usa
`montar.sh` deja en `cadena/flyweb` lo necesario. Con `ppc-clang` y `ppc-clang++`:

```
-fobjc-exceptions -fobjc-arc -fobjc-fragile-hidden-ivars -fobjc-ignore-class-type-args -fblocks
-Werror=objc-property-implementation -include cadena/flyweb/leopard-objc.h
```

Al enlazar: `cadena/flyweb/libarc.a -framework Foundation -lobjc`. Después, siempre: `python3 cadena/flyweb/revisa-clases.py programa framework...`

| Pieza | Qué hace |
|---|---|
| `-fobjc-arc` | clang ya la admite para 10.5 en PowerPC, sin rodeos |
| `-fobjc-fragile-hidden-ivars` | Variables en `@implementation` o en una extensión y propiedades automáticas. Las coloca detrás de las declaradas. Apagada de fábrica |
| `-fobjc-ignore-class-type-args` | `NSHashTable<NSString*>` y otras clases que el SDK 10.5 declara sin parámetros. Apagada de fábrica |
| `parches/sdk-parametros.py` | `NSArray`, `NSDictionary`, `NSSet` y `NSEnumerator` sí los llevan en nuestra copia del SDK: `lista[0].propiedad` compila |
| `leopard-objc.h` | `@YES`, `lista[0]`, `diccionario[clave]` |
| [`arc.m`](../../arc/arc.m) → `libarc.a` | Las funciones de ARC, las referencias `__weak` y los bloques. 218 líneas, más la biblioteca de bloques de compiler-rt |
| [`revisa-clases.py`](../../arc/revisa-clases.py) | Al enlazar: falla si una clase hija pisa las variables de su madre |
| [`revisa-clases.c`](../../arc/revisa-clases.c) → `.o` | Lo mismo al arrancar, para las versiones de laboratorio: ve también las madres del sistema. Con `FLYWEB_REVISA_CLASES=1` dice cuántas ha mirado |

## Las variables fuera de `@interface`
En el entorno antiguo cada clase lleva fijo el sitio de sus variables, contando las de su madre. Si la madre esconde alguna, una hija compilada en
otro fichero no la ve y **las dos escriben en la misma memoria**. Hay tres defensas:

1. En el mismo fichero, clang da error si la hija ya se había usado («after its subclass … has been used»).
2. Entre ficheros, `revisa-clases.py` para la compilación.
3. Al arrancar, `revisa-clases.o` cierra el programa antes de `main`.

**Queda por hacer en Chromium:** en las clases que tienen hijas, pasar las variables a `@interface` con un parche. Recuento aproximado en
`base content ui gpu media net skia sandbox services components printing device mojo` (sin pruebas, iOS, `third_party`, `chrome/` ni `brave/`):

| Base | Clases con variables escondidas | De ellas, con clases hijas |
|---|---|---|
| 116 | 56 de 115 | 5 |
| 156 | 84 de 141 | 6 |

## Las referencias `__weak`
Lo delicado: un hilo suelta la última referencia mientras otro lee la débil. La biblioteca cambia `-[NSObject release]` para que, cuando la cuenta
llega a cero, la vuelva a mirar con la tabla cerrada, tenga o no débiles en ese momento. Los objetos de CoreFoundation se cuentan aparte y se vigilan en su función `finalize`.
Está explicado al principio de `arc.m`.

No admiten `__weak`, y el programa se cierra con un mensaje: los bloques y los objetos que no descienden de `NSObject` (`NSProxy`).
Sin proteger entre hilos: una clase que lleve su propia cuenta de referencias sin llamar a `[super release]`.

## Lo que hay que saber aunque funcione
- **Un `@throw` de Objective-C no libera los objetos de las funciones que atraviesa**, ni llama a los destructores de C++. Un `throw` de C++ sí libera.
  FlyWeb tiene que capturarlo en la frontera con Cocoa.
- **Lo que devuelve una función vive hasta que se vacía la «autorelease pool»**; los sistemas modernos se lo ahorran. Más memoria en bucles largos.
- GCC no tiene ARC: estos ficheros van siempre con clang.
- Sin probar: objetos asociados (`objc_setAssociatedObject` no está en 10.5 y no lo hemos escrito), Cocoa con ventanas **y** ARC a la vez, y un G4.
