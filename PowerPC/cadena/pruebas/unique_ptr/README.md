# Qué ve un objeto al destruirse: nuestra libstdc++ frente a la libc++ de Chromium
Chromium se prueba solo con libc++. Si un objeto, al destruirse, mira a quien lo guarda, las dos bibliotecas pueden enseñarle cosas distintas, y eso no da error
al compilar. [`orden.cc`](orden.cc) lo mide. libc++: la de Chromium 116, compilada en la 7,1. libstdc++: la de nuestra cadena, ejecutada en el G5
([`complejos-unique-ptr-g5.txt`](../../resultados/complejos-unique-ptr-g5.txt)); con GCC y con clang sale lo mismo.

| Operación | libc++ (Chromium) | libstdc++ (la nuestra) | |
|---|---|---|---|
| `~unique_ptr`, objeto y tabla | ya no está | antes, sigue ahí; **ahora, ya no está** | **Arreglado** (`gcc-retoques.py`) |
| `unique_ptr::reset`, `= nullptr`, `= otro` | ya no está | ya no está | Igual |
| `shared_ptr`, las tres | | | Igual |
| `variant = otro`, `~function`, `deque`, `list::erase`, `list::pop_front`, `unordered_map::clear` | | | Igual |
| `function = nullptr` | ya no está | **sigue ahí** | Distinto: el mismo riesgo que tenía `~unique_ptr` |
| `list::clear`, `~list` | la lista ya está vacía | **quedan todos**, con los ya borrados | Distinto: recorrer la lista desde el destructor lee memoria liberada |
| `map::erase`, `unordered_map::erase` | el tamaño ya ha bajado | el tamaño aún no | Distinto solo en `size()`: el elemento ya no se encuentra |
| `vector::clear`, `~vector` | del último al primero | del primero al último | Distinto el orden; en los dos `size()` no baja hasta el final |
| `map::clear`, `~map` | 1, 3, 2 | 3, 2, 1 | Distinto el orden |
| `vector::pop_back` | queda 1 | quedan 0 | Distinto; la nuestra es la más segura |
| `~optional`, `reset` | sigue ahí | ya no está | Distinto; la nuestra es la más segura |

**Solo se ha cambiado `~unique_ptr`.** De las demás, las que podrían importar a Chromium son `function = nullptr` y `list::clear`, y en menor medida el orden de `vector`. Ningún
fallo visto en el G5 se ha atribuido a ellas. Chromium usa sobre todo `base::OnceCallback`, no `std::function`.

`compilar.sh carpeta` lo comprueba todo en la 7,1 ([`fijo.cc`](fijo.cc) no compila si el orden vuelve atrás) y deja el lote del G5.
