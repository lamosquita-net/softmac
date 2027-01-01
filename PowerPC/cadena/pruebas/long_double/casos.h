enum { MAX = 400 };
struct Caso { const char* q; long double x, y; };
int de_gcc(Caso*); int de_clang(Caso*); int de_clang_errno(Caso*); int de_clang_O0(Caso*);
