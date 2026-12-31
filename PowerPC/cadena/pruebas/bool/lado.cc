#include "comun.h"
#include <cstdarg>
#include <cstddef>
namespace LADO_MIO {
void llena(A &a, B &b) { a = {true, 'c', false, -7, true, 123456, false, 2.5, true}; b = {{true, false, true, true, false, false, true}, 5, true, false, 1LL << 40, true}; }
bool mira(const A &a, const B &b) {
  return a.a && a.c == 'c' && !a.b && a.s == -7 && a.d && a.i == 123456 && !a.e && a.x == 2.5 && a.f && b.b[0] && !b.b[1] && b.b[2] && b.b[3] && !b.b[4] && !b.b[5] && b.b[6] && b.u == 5 && b.m && !b.n && b.l == 1LL << 40 && b.z;
}
Chica por_valor(Chica c, A a, bool x, B b, bool y) { return {c.a && mira(a, b) && x, c.b || y}; }
void todo(Todo &t) { for (int i = 0; i < 77; i++) t.vb.push_back(i % 3 == 0); for (int i = 0; i < 9; i++) { A a; B b; llena(a, b); a.i = i; t.va.push_back(a); } t.ob = true; t.p = {true, 5}; t.t = {'x', false, true}; t.m[false] = "no"; t.m[true] = "si"; t.at = true; }
bool mira_todo(const Todo &t) {
  if (t.vb.size() != 77 || t.va.size() != 9) return false;
  for (int i = 0; i < 77; i++) if (t.vb[i] != (i % 3 == 0)) return false;
  for (int i = 0; i < 9; i++) if (t.va[i].i != i || !t.va[i].f || t.va[i].e) return false;
  return t.ob && *t.ob && t.p.first && t.p.second == 5 && !std::get<1>(t.t) && std::get<2>(t.t) && t.m.at(false) == "no" && t.m.at(true) == "si" && t.at.load();
}
struct V : Virtual { bool si(bool x, bool *p) override { guardado = !x; *p = x; return !guardado; } };
Virtual *nuevo() { return new V; }
int varios(int n, ...) { va_list l; va_start(l, n); int r = 0; while (n--) r = r * 2 + (va_arg(l, int) != 0); va_end(l); return r; }
bool vuelta(bool *p, bool &q) { bool v = *p; *p = q; q = v; return *p != q; }
unsigned medidas(unsigned *m) { unsigned n = 0; m[n++] = sizeof(bool); m[n++] = sizeof(A); m[n++] = offsetof(A, x); m[n++] = offsetof(A, f); m[n++] = sizeof(B); m[n++] = offsetof(B, l); m[n++] = sizeof(Chica); m[n++] = sizeof(Todo); m[n++] = sizeof(std::optional<bool>); m[n++] = sizeof(std::pair<bool, int>); m[n++] = sizeof(std::tuple<char, bool, bool>); m[n++] = sizeof(std::atomic<bool>); m[n++] = alignof(A); return n; }
}
