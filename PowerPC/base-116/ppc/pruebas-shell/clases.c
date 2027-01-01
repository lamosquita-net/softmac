// Carga el marco de content_shell y mira que ninguna clase empiece antes de donde acaba su madre, contando las del sistema. Uso: clases <marco>
#include "../../../cadena/arc/revisa-clases.c"
#include <dlfcn.h>
int main(int c, char** v) {
  if (c < 2 || !dlopen(v[1], RTLD_LAZY | RTLD_GLOBAL)) { fprintf(stderr, "clases: %s\n", c < 2 ? "falta el marco" : dlerror()); return 2; }
  setenv("FLYWEB_REVISA_CLASES", "1", 1); revisa(); return 0;
}
