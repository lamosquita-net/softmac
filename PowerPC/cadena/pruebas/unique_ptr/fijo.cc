// Solo compila si ~unique_ptr pone el puntero a cero antes de borrar (C++26).
#include <memory>
struct N; struct Amo { std::unique_ptr<N> u; std::unique_ptr<N[]> v; };
struct N { Amo* a; int* r; constexpr ~N() { if (a && a->u.get()) *r |= 1; if (a && a->v.get()) *r |= 2; } };
constexpr int prueba() { int r = 0; { Amo a; a.u.reset(new N{&a, &r}); } { Amo a; a.v.reset(new N[1]{{&a, &r}}); } return r; }
static_assert(prueba() == 0, "el objeto todavia se ve en quien lo guarda");
