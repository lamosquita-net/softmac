// Lo cambiado, con C++11 a 23: un borrador cuyo «pointer» no se puede copiar (~unique_ptr tiene que moverlo), listas con y sin asignador
// propio, y function.
#include <functional>
#include <list>
#include <memory>
#include <string>
struct D { using pointer = std::unique_ptr<int>; void operator()(pointer) {} };
void f(std::unique_ptr<int, D>* p) { p->~unique_ptr(); }
template <class T> struct A { using value_type = T; int n; A(int i) : n(i) {} template <class U> A(const A<U>& a) : n(a.n) {} T* allocate(std::size_t); void deallocate(T*, std::size_t);
  template <class U> bool operator==(const A<U>& a) const { return n == a.n; } template <class U> bool operator!=(const A<U>& a) const { return n != a.n; } };
template class std::list<std::string>; template class std::list<int, A<int>>; template class std::function<int(std::string)>;
