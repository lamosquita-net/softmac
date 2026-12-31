# Objective-C con ARC en Leopard de 32 bits (31-12-2026)

Pregunta de [`g5-plan.md`](../../../../FlyWeb/docs/g5-plan.md) §6.4: ¿lo compila nuestro clang 23 para 10.5?

**Respuesta: a secas, no; pero lo que falta es poco y no es ARC.** Clang ya sabe generar ARC para el entorno antiguo. Saltándose dos
comprobaciones, un programa con ARC pasa sus 14 comprobaciones en el G5, con `-O0` y con `-O2`
([`arc-g5.txt`](../../resultados/arc-g5.txt)). El obstáculo de verdad son las variables y propiedades declaradas fuera de `@interface`.

`compila.sh carpeta` repite todo (con `G5` apuntando a la cadena) y deja el lote para el G5.

## Dónde para

| Qué | Quién lo rechaza | Qué haría falta |
|---|---|---|
| `-fobjc-arc` para 10.5 | `Darwin::CheckObjCARC` (pide 10.6) y `ObjCRuntime::allowsARC` (el entorno antiguo, 10.7) | Cambiar esas dos condiciones y `hasNativeWeak`. Hoy se salta con `-Xclang -fobjc-runtime=macosx-fragile-10.7 -Xclang -fobjc-arc` |
| Funciones de ARC | No están en Leopard (`objc_retain`, `objc_storeStrong`, `objc_initWeak`…) | Una biblioteca pequeña. `sondeo.mm` es la mínima para esta prueba, **no la definitiva** |
| **Variables en `@implementation` o en una extensión; `@synthesize` sin variable declarada** | `SemaDeclObjC.cpp` y `SemaObjCProperty.cpp` | Lo más serio: cambio en clang, abajo |
| `@property` automática | **No da error, solo un aviso, y falla al ejecutarse** | Lo mismo, y `-Werror=objc-property-implementation` siempre |
| `NSArray<NSString*>` | El SDK 10.5 no declara esas clases con parámetros | Cabeceras retocadas por un guion, o que clang ignore los parámetros. Sin probar |
| `@YES`, `@[]`, `a[0]` | El `YES` del SDK y los métodos de subíndice | Resuelto para compilar con `cabecera.h` y `-fobjc-subscripting-legacy-runtime`. Los métodos hay que escribirlos |
| Bloques (`^{ }`) | Compilan; falta `_NSConcreteStackBlock` y compañía | La biblioteca de bloques de compiler-rt. Sin probar |

Compilan 20 de los 25 casos de `compila.sh`.

## Las variables fuera de `@interface`

En el entorno antiguo, cada clase fija el sitio de sus variables al compilar, contando las de su madre. Si la madre esconde alguna, una hija
compilada en otro fichero no la ve y **las dos escriben en la misma memoria**. Por eso clang lo prohíbe.

Recuento aproximado, con un guion que lee el texto, en `base content ui gpu media net skia sandbox services components printing device mojo`
(sin pruebas, iOS ni `third_party`; **no incluye `chrome/` ni `brave/`**):

| Base | Clases afectadas | Ficheros `.mm` | De ellas, con clases hijas |
|---|---|---|---|
| 116 | 56 de 115 | 45 de 92 | 5 |
| 156 | 84 de 141 | 69 de 116 | 6 |

**Propuesta (sin hacer).** Que clang las admita, colocándolas detrás de las declaradas: sin hijas no hay peligro. En las 5 o 6 clases con hijas, pasar
las variables a `@interface` con un parche. Y una comprobación al arrancar que recorra las clases y pare si una hija empieza antes de donde acaba su
madre: así un descuido en la base siguiente se ve al momento y no como memoria dañada.

## Lo que hay que saber aunque funcione

- **Un `@throw` de Objective-C no libera los objetos de las funciones que atraviesa**: 20 lanzados, 20 sin liberar (en Intel, 0). El entorno antiguo
  salta con `setjmp`; por lo mismo, no cabe esperar que se ejecuten los destructores de C++. Un `throw` de C++ sí libera.
- **Lo que devuelve una función vive hasta que se vacía la «autorelease pool»**; los sistemas modernos se lo ahorran. Más memoria en bucles largos.
- Las referencias `__weak` de `sondeo.mm` funcionan en un hilo y con objetos propios. Las definitivas tienen que aguantar varios hilos y objetos de
  CoreFoundation: es la parte delicada de la biblioteca.
- Sin probar: GCC (no tiene ARC), bloques, Cocoa con ventanas, varios hilos.
