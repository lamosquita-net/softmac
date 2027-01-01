// Borrador cuyo «pointer» no se puede copiar: ~unique_ptr tiene que moverlo.
#include <memory>
struct D { using pointer = std::unique_ptr<int>; void operator()(pointer) {} };
void f(std::unique_ptr<int, D>* p) { p->~unique_ptr(); }
