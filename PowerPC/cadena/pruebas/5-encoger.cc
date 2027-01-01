// shrink_to_fit() sin excepciones (-fno-exceptions, como Chromium) tiene que devolver memoria. Con la libstdc++ de origen no hacía nada.
#include <cstdio>
#include <deque>
#include <string>
#include <vector>

static long vivos;
template <class T> struct Cuenta {
  using value_type = T;
  Cuenta() = default;
  template <class U> Cuenta(const Cuenta<U> &) {}
  T *allocate(std::size_t n) { vivos += long(n * sizeof(T)); return static_cast<T *>(::operator new(n * sizeof(T))); }
  void deallocate(T *p, std::size_t n) { vivos -= long(n * sizeof(T)); ::operator delete(p); }
  template <class U> bool operator==(const Cuenta<U> &) const { return true; }
};
constexpr bool vector_encoge() { std::vector<int> v; v.reserve(100); v.push_back(7); v.shrink_to_fit(); return v.capacity() == 1 && v[0] == 7; }
static_assert(vector_encoge(), "shrink_to_fit de vector no hace nada sin excepciones");

template <class C> static bool encoge(C c, int n, int quedan) {
  for (int i = 0; i < n; i++) c.push_back(typename C::value_type('a' + i % 20));
  while (int(c.size()) > quedan) c.pop_back();
  long antes = vivos; c.shrink_to_fit(); bool bien = vivos < antes && int(c.size()) == quedan;
  for (int i = 0; i < quedan; i++) bien = bien && c[i] == typename C::value_type('a' + i % 20);
  return bien;
}
// El deque de GCC solo encoge si sobra sitio por delante y, con el de detrás, suma un bloque entero (128 int). Es así también con excepciones.
static bool deque_encoge() {
  std::deque<int, Cuenta<int>> c;
  for (int i = 0; i < 50000; i++) c.push_back(i);
  for (int i = 0; i < 100; i++) c.pop_front();
  while (c.size() > 120) c.pop_back();
  long antes = vivos; c.shrink_to_fit(); bool bien = vivos < antes && c.size() == 120;
  for (int i = 0; i < 120; i++) bien = bien && c[i] == i + 100;
  return bien;
}
int main() {
  bool v = encoge(std::vector<int, Cuenta<int>>(), 5000, 30), d = deque_encoge();
  bool s = encoge(std::basic_string<char, std::char_traits<char>, Cuenta<char>>(), 5000, 40), b = encoge(std::vector<bool, Cuenta<bool>>(), 5000, 30);
  std::printf("RESULTADO: %s (vector %d, deque %d, string %d, vector<bool> %d; sin liberar %ld)\n", v && d && s && b && !vivos ? "BIEN" : "MAL", v, d, s, b, vivos);
  return !(v && d && s && b && !vivos);
}
