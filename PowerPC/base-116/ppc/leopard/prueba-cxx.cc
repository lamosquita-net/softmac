// C++ nuevo en un proceso que también carga el libstdc++ de 10.5 (por AppKit) y una biblioteca nuestra con su propia copia.
// Si las copias se mezclan, se cae al arrancar o al escribir.
#include <CoreFoundation/CoreFoundation.h>
#include <mach/mach.h>
#include <servers/bootstrap.h>
#include <unistd.h>
#include <iomanip>
#include <iostream>
#include <locale>
#include <map>
#include <sstream>
#include <stdexcept>
#include <string>
#include <vector>
#include "base/test/test_trace_processor_impl.h"
#define SI(x) do { if (!(x)) { std::cout << "MAL linea " << __LINE__ << ": " << #x << std::endl; return 1; } } while (0)

int main() {
  std::cout << "cout " << 3.5 << ' ' << std::hex << 255 << std::dec << ' ' << std::setw(4) << 7 << std::endl;
  std::ostringstream o;
  o.imbue(std::locale::classic());
  o << "a" << 1 << ' ' << 2.25 << ' ' << 12345678901234LL;
  SI(o.str() == "a1 2.25 12345678901234");
  std::istringstream i("42 0.5 hola");
  int n; double d; std::string s;
  SI(i >> n >> d >> s && n == 42 && d == 0.5 && s == "hola");
  std::map<std::string, std::vector<std::string>> m;
  for (int v = 0; v < 2000; v++) m[std::to_string(v % 100)].push_back(std::string(v % 50, 'x'));
  SI(m.size() == 100 && m["7"].size() == 20);
  bool cazada = false;
  try { std::string("a").at(5); } catch (const std::out_of_range& e) { cazada = *e.what() != 0; }
  SI(cazada);
  std::cout << "C++: bien" << std::endl;

  // Un nombre que launchd no conoce se registra, se encuentra y desaparece con el puerto.
  std::string nombre = "org.flyweb.prueba." + std::to_string(getpid());
  mach_port_t arranque, p = 0, w = 0, yo = mach_task_self();
  SI(!task_get_bootstrap_port(yo, &arranque));
  SI(!bootstrap_check_in(arranque, nombre.c_str(), &p) && p);
  SI(!bootstrap_look_up(arranque, nombre.c_str(), &w) && w == p);
  SI(!mach_port_deallocate(yo, w) && !mach_port_mod_refs(yo, p, MACH_PORT_RIGHT_RECEIVE, -1));
  SI(bootstrap_look_up(arranque, nombre.c_str(), &w));
  std::cout << "arranque: bien" << std::endl;

  base::test::TestTraceProcessorImpl t;  // vive en la biblioteca: cadenas, vectores y variantes van y vuelven
  auto r = t.ExecuteQuery("select 'una cadena bastante larga, que no cabe dentro' as a, 6 * 7 as b, 0.5 as c");
  auto* q = absl::get_if<0>(&r);
  if (!q) { std::cout << "MAL: " << absl::get<1>(r) << std::endl; return 1; }
  for (auto& f : *q) for (auto& c : f) std::cout << "[" << c << "] ";
  std::cout << std::endl;
  SI(q->size() == 2 && (*q)[1].size() == 3 && (*q)[1][1] == "42");
  SI(absl::holds_alternative<std::string>(t.ExecuteQuery("esto no es SQL")));
  std::cout << "TODO bien" << std::endl;
}
