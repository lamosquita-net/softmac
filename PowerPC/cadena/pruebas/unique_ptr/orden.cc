// Qué ve un objeto, al destruirse, si mira a quien lo guarda: «ya no está» o «sigue ahí». Una línea por operación, para comparar
// nuestra libstdc++ (G5) con la libc++ de Chromium (Mac). Las que llevan mide() o vacia() deciden la salida:
// tienen que ver el hueco ya vacío, como con libc++.
#include <array>
#include <cstdio>
#include <deque>
#include <functional>
#include <list>
#include <map>
#include <memory>
#include <optional>
#include <set>
#include <string>
#include <unordered_map>
#include <variant>
#include <vector>
static std::function<std::string()>* mira; static std::string visto; static bool puesto;
struct N { int id = 0; bool vivo = true; N(int i = 1) : id(i) {} N(N&& o) : id(o.id) { o.vivo = false; } N& operator=(N&& o) { id = o.id; o.vivo = false; return *this; }
  ~N() { if (puesto && vivo) { visto += (visto.empty() ? "" : " | ") + std::to_string(id) + ":" + (*mira)(); } } };
template <class F, class M> void prueba(const char* n, M m, F f) { std::function<std::string()> g = m; mira = &g; visto.clear(); puesto = true; f(); puesto = false; printf("%-28s %s\n", n, visto.c_str()); }
template <class T> static auto grande(T s) { return [s, t = std::array<int, 9>{}] { (void)t; }; }  // no cabe dentro de std::function
static const char* si(bool b) { return b ? "sigue ahí" : "ya no está"; }
static std::string num(size_t n) { return "quedan " + std::to_string(n); }
int main() {
  int mal = 0; auto mide = [&] { if (visto.find("ya no está") == std::string::npos || visto.find("sigue") != std::string::npos) mal++; };
  auto vacia = [&] { if (visto != "1:quedan 0 | 2:quedan 0 | 3:quedan 0") mal++; };
  alignas(16) char h[256];
#define DESTRUYE(n, T, pon, ver) { using X = T; X* c = new (h) X; pon; prueba(n, [c]() -> std::string { return ver; }, [c] { c->~X(); }); }
#define HAZ(n, T, pon, ver, haz) { T* c = new T; pon; prueba(n, [c]() -> std::string { return ver; }, [c] { haz; }); delete c; }
  using U = std::unique_ptr<N>; using UA = std::unique_ptr<N[]>; using S = std::shared_ptr<N>; using O = std::optional<N>; using F = std::function<void()>;
  DESTRUYE("~unique_ptr", U, c->reset(new N), si(c->get())) mide();
  DESTRUYE("~unique_ptr (tabla)", UA, c->reset(new N[1]), si(c->get())) mide();
  HAZ("unique_ptr::reset", U, c->reset(new N), si(c->get()), c->reset()) mide();
  HAZ("unique_ptr = nullptr", U, c->reset(new N), si(c->get()), *c = nullptr) mide();
  HAZ("unique_ptr = otro", U, c->reset(new N), si(c->get() && c->get()->id == 1), *c = U(new N(2)))
  DESTRUYE("~shared_ptr", S, c->reset(new N), si(c->get()))
  HAZ("shared_ptr::reset", S, c->reset(new N), si(c->get()), c->reset())
  HAZ("shared_ptr = otro", S, c->reset(new N), si(c->get() && c->get()->id == 1), *c = S(new N(2)))
  DESTRUYE("~optional", O, c->emplace(1), si(c->has_value()))
  HAZ("optional::reset", O, c->emplace(1), si(c->has_value()), c->reset())
  using V = std::variant<std::monostate, N>;
  HAZ("variant = otro", V, c->emplace<N>(1), si(c->index() == 1), *c = std::monostate())
  { auto s = std::make_shared<N>(); F* c = new (h) F([s] {}); s.reset(); prueba("~function", [c]() -> std::string { return si(bool(*c)); }, [c] { c->~F(); }); }
  HAZ("function = nullptr", F, { auto s = std::make_shared<N>(); *c = [s] {}; }, si(bool(*c)), *c = nullptr) mide();
  HAZ("function = nullptr (grande)", F, *c = grande(std::make_shared<N>()), si(bool(*c)), *c = nullptr) mide();
  HAZ("function = function()", F, { auto s = std::make_shared<N>(); *c = [s] {}; }, si(bool(*c)), *c = F())
  HAZ("function = otra", F, { auto s = std::make_shared<N>(); *c = [s] {}; }, si(bool(*c)), *c = [] {})
#define VARIOS(T, mete) \
  HAZ(#T "::clear", T, for (int i = 1; i < 4; i++) mete, num(c->size()), c->clear()) \
  DESTRUYE("~" #T, T, for (int i = 1; i < 4; i++) mete, num(c->size())) \
  HAZ(#T "::erase", T, for (int i = 1; i < 4; i++) mete, num(c->size()), c->erase(c->begin()))
  using vector = std::vector<N>; using list = std::list<N>; using deque = std::deque<N>; using map = std::map<int, N>; using unordered_map = std::unordered_map<int, N>;
  VARIOS(vector, c->emplace_back(i)) VARIOS(deque, c->emplace_back(i)) VARIOS(map, c->emplace(i, i)) VARIOS(unordered_map, c->emplace(i, i))
  HAZ("list::clear", list, for (int i = 1; i < 4; i++) c->emplace_back(i), num(c->size()), c->clear()) vacia();
  DESTRUYE("~list", list, for (int i = 1; i < 4; i++) c->emplace_back(i), num(c->size())) vacia();
  HAZ("list::erase", list, for (int i = 1; i < 4; i++) c->emplace_back(i), num(c->size()), c->erase(c->begin()))
  HAZ("vector::pop_back", vector, c->emplace_back(1), num(c->size()), c->pop_back())
  HAZ("list::pop_front", list, c->emplace_back(1), num(c->size()), c->pop_front())
  HAZ("deque::pop_front", deque, c->emplace_back(1), num(c->size()), c->pop_front())
  // Lo que un destructor guarde mientras se vacía tiene que seguir ahí después, y la lista, servir.
  static std::list<std::shared_ptr<void>>* l = new std::list<std::shared_ptr<void>>; static F* g = new F;
  l->emplace_back((void*)h, [](void*) { l->push_back(nullptr); }); l->clear(); bool b = l->size() == 1 && std::next(l->begin()) == l->end() && !l->front();
  l->push_back(nullptr); b = b && l->size() == 2; l->clear(); b = b && l->empty() && l->begin() == l->end(); if (!b) mal++; printf("%-28s %s\n", "list::clear y se añade", b ? "bien" : "MAL");
  { std::shared_ptr<void> s((void*)h, [](void*) { *g = [] { puesto = true; }; }); *g = grande(s); } *g = nullptr; b = bool(*g); if (b) { puesto = false; (*g)(); b = puesto; } if (!b) mal++;
  printf("%-28s %s\n", "function = nullptr y se pone", b ? "bien" : "MAL");
  printf(mal ? "MAL: %d\n" : "BIEN\n", mal); return mal; }
