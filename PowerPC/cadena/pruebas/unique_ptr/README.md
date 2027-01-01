# Qué ve un objeto al destruirse: nuestra libstdc++ frente a la libc++ de Chromium
Chromium se prueba solo con libc++. Si un objeto, al destruirse, mira a quien lo guarda, las dos bibliotecas pueden enseñarle cosas distintas, y eso no da error
al compilar. [`orden.cc`](orden.cc) lo mide. libc++: la de Chromium 116, compilada en la 7,1. libstdc++: la de nuestra cadena, ejecutada en el G5
([`segunda-tanda-g5.txt`](../../resultados/segunda-tanda-g5.txt)); con GCC y con clang sale lo mismo.

| Operación | libc++ (Chromium) | libstdc++ (la nuestra) | |
|---|---|---|---|
| `~unique_ptr`, objeto y tabla | ya no está | antes, sigue ahí; **ahora, ya no está** | **Arreglado** (`gcc-retoques.py`) |
| `unique_ptr::reset`, `= nullptr`, `= otro` | ya no está | ya no está | Igual |
| `shared_ptr`, las tres | | | Igual |
| `variant = otro`, `~function`, `deque`, `list::erase`, `list::pop_front`, `unordered_map::clear` | | | Igual |
| `function = nullptr` | ya no está | antes, sigue ahí; **ahora, ya no está** | **Arreglado**. `= function()` y `= otra` ya eran iguales |
| `list::clear`, `~list` | la lista ya está vacía | antes, quedaban todos, con los ya borrados; **ahora, ya está vacía** | **Arreglado** |
| Lo que un destructor mete en la lista durante `clear()`, o en la función durante `= nullptr` | se queda | antes, se perdía; **ahora, se queda** | **Arreglado** |
| `map::erase`, `unordered_map::erase` | el tamaño ya ha bajado | el tamaño aún no | Distinto solo en `size()`: el elemento ya no se encuentra |
| `vector::clear`, `~vector` | del último al primero | del primero al último | Distinto el orden; en los dos `size()` no baja hasta el final |
| `map::clear`, `~map` | 1, 3, 2 | 3, 2, 1 | Distinto el orden |
| `vector::pop_back` | queda 1 | quedan 0 | Distinto; la nuestra es la más segura |
| `~optional`, `reset` | sigue ahí | ya no está | Distinto; la nuestra es la más segura |

**Las que siguen distintas se quedan así por decisión de COORDINACIÓN.** Ningún fallo visto en el G5 se ha atribuido a ellas.

`compilar.sh carpeta` lo comprueba todo en la 7,1 ([`fijo.cc`](fijo.cc) no compila si `~unique_ptr` vuelve atrás; los otros dos solo se ven ejecutando) y deja el lote del G5.
