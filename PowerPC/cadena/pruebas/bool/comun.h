// Lo que cruza entre los ficheros de GCC y los de clang. Todo lleva «bool» en memoria.
#include <atomic>
#include <map>
#include <optional>
#include <string>
#include <tuple>
#include <vector>
struct A { bool a; char c; bool b; short s; bool d; int i; bool e; double x; bool f; };
struct B { bool b[7]; unsigned u : 3; bool m : 1; bool n : 1; long long l; bool z; };
struct Chica { bool a, b; };
struct Virtual { virtual ~Virtual() {} virtual bool si(bool x, bool *p) = 0; bool guardado = false; };
struct Todo { std::vector<bool> vb; std::vector<A> va; std::optional<bool> ob; std::pair<bool, int> p; std::tuple<char, bool, bool> t; std::map<bool, std::string> m; std::atomic<bool> at{false}; };
#define LADO(n) namespace n { void llena(A &, B &); bool mira(const A &, const B &); Chica por_valor(Chica, A, bool, B, bool); void todo(Todo &); bool mira_todo(const Todo &); \
  Virtual *nuevo(); int varios(int n, ...); bool vuelta(bool *, bool &); unsigned medidas(unsigned *); }
LADO(de_gcc) LADO(de_clang)
