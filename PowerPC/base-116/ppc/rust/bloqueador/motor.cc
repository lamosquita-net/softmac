// El bloqueador como lo usa el navegador: brave_shields::AdBlockEngine con su reglamento por defecto y el adicional.
// motor_gn <entrada> <salida> [limpia]    escribe peticiones.txt y csp.txt, con la misma forma que r2: se comparan con los de r2 en Intel
// «limpia» suelta las expresiones sin usar cada segundo y a los 2 (en el navegador, cada 30 y a los 180): mismas respuestas y menos memoria.
#include <mach/mach.h>
#include <malloc/malloc.h>
#include <sys/time.h>

#include <algorithm>
#include <cstdio>
#include <fstream>
#include <map>
#include <sstream>
#include <string>
#include <vector>

#include "base/at_exit.h"
#include "base/hash/md5.h"
#include "base/i18n/icu_util.h"
#include "base/mac/scoped_nsautorelease_pool.h"
#include "brave/components/brave_shields/browser/ad_block_engine.h"
#include "brave/components/brave_shields/common/adblock_domain_resolver.h"
#include "net/base/registry_controlled_domains/registry_controlled_domain.h"
#include "url/gurl.h"
#include "url/origin.h"

namespace {
using blink::mojom::ResourceType;
using brave_shields::AdBlockEngine;

std::string Lee(const std::string& f) {
  std::ifstream i(f, std::ios::binary);
  if (!i) { fprintf(stderr, "no se puede leer %s\n", f.c_str()); exit(2); }
  std::stringstream s;
  s << i.rdbuf();
  return s.str();
}
double Ahora() { timeval t; gettimeofday(&t, nullptr); return t.tv_sec + t.tv_usec / 1e6; }
void Dato(const char* que, double desde) {
  malloc_statistics_t m;
  malloc_zone_statistics(nullptr, &m);
  task_basic_info t;
  mach_msg_type_number_t n = TASK_BASIC_INFO_COUNT;
  task_info(mach_task_self(), TASK_BASIC_INFO, reinterpret_cast<task_info_t>(&t), &n);
  fprintf(stderr, "%-34s %8.2f s   malloc %7.2f MB   residente %7.2f MB\n", que, Ahora() - desde, m.size_in_use / 1048576.0, t.resident_size / 1048576.0);
}
const std::map<std::string, ResourceType> kTipos = {
    {"main_frame", ResourceType::kMainFrame}, {"sub_frame", ResourceType::kSubFrame}, {"stylesheet", ResourceType::kStylesheet},
    {"script", ResourceType::kScript}, {"image", ResourceType::kImage}, {"font", ResourceType::kFontResource},
    {"other", ResourceType::kSubResource}, {"object", ResourceType::kObject}, {"media", ResourceType::kMedia},
    {"xhr", ResourceType::kXhr}, {"ping", ResourceType::kPing}, {"", ResourceType::kCspReport}};

std::string Motor(AdBlockEngine& e, const GURL& u, ResourceType tipo, const std::string& host, bool* r, bool* x, bool* i, std::string* redir, std::string* ree) {
  e.ShouldStartRequest(u, tipo, host, false, r, x, i, redir, ree);
  std::string s;
  s += *r ? 'R' : '-';
  s += *x ? 'E' : '-';
  s += *i ? 'I' : '-';
  if (!redir->empty()) s += " redir=" + base::MD5String(*redir);
  if (!ree->empty()) s += " url=" + *ree;
  return s;
}
std::string Csp(AdBlockEngine& e, const GURL& u, ResourceType tipo, const std::string& host) {
  std::stringstream s(e.GetCspDirectives(u, tipo, host).value_or(""));
  std::vector<std::string> v;
  for (std::string l; std::getline(s, l, ',');) v.push_back(l);
  std::sort(v.begin(), v.end());
  std::string t;
  for (auto& x : v) t += (t.empty() ? "" : ",") + x;
  return t;
}
// Las que siguen compiladas ahora mismo; a las soltadas se les queda el texto vacío.
size_t Vivas(AdBlockEngine& e) {
  const auto i = e.GetDebugInfo();
  size_t n = 0;
  for (const auto& r : *i.FindList("regex_data")) n += !r.GetDict().FindString("regex")->empty();
  return n;
}
}  // namespace

int main(int argc, char** argv) {
  base::mac::ScopedNSAutoreleasePool reserva;
  base::AtExitManager fin;
  base::i18n::InitializeICU();
  if (argc < 3) return 2;
  const std::string E = argv[1], S = argv[2];
  const double inicio = Ahora();
  if (!adblock::SetDomainResolver(brave_shields::AdBlockServiceDomainResolver)) return 1;
  AdBlockEngine d, a;
  if (argc > 3 && std::string(argv[3]) == "limpia") {
    adblock::RegexManagerDiscardPolicy p;
    p.cleanup_interval_sec = 1;
    p.discard_unused_sec = 2;
    d.SetupDiscardPolicy(p);
    a.SetupDiscardPolicy(p);
    printf("con limite\n");
  }
  const std::string rec = Lee(E + "/recursos.json");
  for (auto [motor, nombre, antes] : {std::tuple(&d, "/defecto.txt", ""), std::tuple(&a, "/adicional.txt", "\n")}) {
    const std::string t = antes + Lee(E + nombre);
    motor->Load(false, std::vector<unsigned char>(t.begin(), t.end()), rec);
  }
  Dato("los dos motores", inicio);
  std::ofstream o(S + "/peticiones.txt"), c(S + "/csp.txt");
  std::stringstream s(Lee(E + "/peticiones.tsv"));
  size_t n = 0;
  const double t0 = Ahora();
  for (std::string l; std::getline(s, l); n++) {
    const size_t p = l.find('\t'), q = l.find('\t', p + 1);
    const GURL u(l.substr(q + 1));
    const std::string host = GURL(l.substr(p + 1, q - p - 1)).host(), nombre = l.substr(0, p);
    if (!u.is_valid()) { o << n << " no es una URL\n"; continue; }
    if (!kTipos.count(nombre)) { fprintf(stderr, "tipo desconocido: %s\n", nombre.c_str()); return 2; }
    const ResourceType tipo = kTipos.at(nombre);
    const bool tercero = !net::registry_controlled_domains::SameDomainOrHost(
        u, url::Origin::CreateFromNormalizedTuple("https", host, 80), net::registry_controlled_domains::INCLUDE_PRIVATE_REGISTRIES);
    std::string r = tercero ? "3 " : "1 ";
    for (AdBlockEngine* e : {&d, &a}) {
      bool b = false, x = false, i = false;
      std::string red, ree;
      r += Motor(*e, u, tipo, host, &b, &x, &i, &red, &ree) + " ";
    }
    bool b = false, x = false, i = false;
    std::string red, ree;
    if (tercero) r += Motor(d, u, tipo, host, &b, &x, &i, &red, &ree);
    if (!i) r += "+" + Motor(a, ree.empty() ? u : GURL(ree), tipo, host, &b, &x, &i, &red, &ree);
    o << n << " " << r << "\n";
    if (tipo == ResourceType::kMainFrame || tipo == ResourceType::kSubFrame) {
      const std::string k = Csp(d, u, tipo, host) + " || " + Csp(a, u, tipo, host);
      if (k != " || ") c << n << " " << k << "\n";
    }
    if (n % 20000 == 0) Dato((std::to_string(n) + ": " + std::to_string(Vivas(d) + Vivas(a)) + " expresiones").c_str(), t0);
  }
  Dato("todo", inicio);
  printf("%zu peticiones\n", n);
  for (AdBlockEngine* e : {&d, &a}) printf("expresiones: %zu en memoria, %d compiladas en total\n", Vivas(*e), *e->GetDebugInfo().FindInt("compiled_regex_count"));
  return 0;
}
