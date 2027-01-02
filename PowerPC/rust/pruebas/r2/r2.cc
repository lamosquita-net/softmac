// R2: el bloqueador de la 1.15.2 visto desde C++, con las piezas de FlyWeb: wrapper.cc de brave-core, GURL, el buscador de dominios de net y el JSON de base.
// r2 <entrada> <salida> [<salida de Intel>]   todo; con la tercera carpeta lee también los .dat de Intel
// r2 sitio <entrada> <motor> <sitio>         uno solo
// r2 panico-url | panico-medio | panico-hilo      errores de Rust a propósito: el proceso tiene que acabar ahí
#include <mach/mach.h>
#include <malloc/malloc.h>
#include <math.h>
#include <cmath>
#include <pthread.h>
#include <sys/time.h>

#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <memory>
#include <sstream>
#include <string>
#include <vector>

#include "base/mac/scoped_nsautorelease_pool.h"
#include "base/at_exit.h"
#include "base/hash/md5.h"
#include "base/i18n/icu_util.h"
#include "base/json/json_reader.h"
#include "base/json/json_writer.h"
#include "base/values.h"
#include "brave/components/adblock_rust_ffi/src/wrapper.h"
#include "net/base/registry_controlled_domains/registry_controlled_domain.h"
#include "url/gurl.h"
#include "url/origin.h"

extern "C" {
unsigned char* r2_escribe(C_Engine* e, bool comprimido, size_t* n);
void r2_suelta(unsigned char* p, size_t n);
void r2_falla_en_medio(void (*vuelve)());
}

namespace {

using net::registry_controlled_domains::INCLUDE_PRIVATE_REGISTRIES;

// Lo mismo que components/brave_shields/common/adblock_domain_resolver.cc.
void Resuelve(const char* host, uint32_t* start, uint32_t* end) {
  const auto host_str = std::string(host);
  const auto domain = net::registry_controlled_domains::GetDomainAndRegistry(
      host_str, INCLUDE_PRIVATE_REGISTRIES);
  const size_t match = host_str.rfind(domain);
  if (match != std::string::npos) {
    *start = match;
    *end = match + domain.length();
  } else {
    *start = 0;
    *end = host_str.length();
  }
}

std::string Lee(const std::string& f) {
  std::ifstream i(f, std::ios::binary);
  if (!i) {
    fprintf(stderr, "no se puede leer %s\n", f.c_str());
    exit(2);
  }
  std::stringstream s;
  s << i.rdbuf();
  return s.str();
}
double Ahora() {
  timeval t;
  gettimeofday(&t, nullptr);
  return t.tv_sec + t.tv_usec / 1e6;
}
// Memoria: la que ocupa el proceso y la que malloc tiene dada. Va por stderr, que no se compara.
size_t Dada() {
  malloc_statistics_t m;
  malloc_zone_statistics(nullptr, &m);
  return m.size_in_use;
}
double inicio;
void Dato(const char* que, double desde) {
  task_basic_info t;
  mach_msg_type_number_t n = TASK_BASIC_INFO_COUNT;
  task_info(mach_task_self(), TASK_BASIC_INFO, reinterpret_cast<task_info_t>(&t), &n);
  fprintf(stderr, "%-34s %8.2f s   malloc %7.2f MB   residente %7.2f MB\n", que, Ahora() - desde, Dada() / 1048576.0, t.resident_size / 1048576.0);
}

struct Peticion {
  std::string tipo, pagina, host, url, url_host;
  bool tercero, valida;
};
std::vector<Peticion> LeePeticiones(const std::string& f) {
  std::vector<Peticion> v;
  std::stringstream s(Lee(f));
  for (std::string l; std::getline(s, l);) {
    size_t a = l.find('\t'), b = l.find('\t', a + 1);
    Peticion p;
    p.tipo = l.substr(0, a);
    p.pagina = l.substr(a + 1, b - a - 1);
    // brave_ad_block_tp_network_delegate_helper.cc trabaja con la GURL y el host de la página; ad_block_engine.cc calcula «de otro sitio» así.
    GURL u(l.substr(b + 1));
    p.valida = u.is_valid();
    p.url = u.is_valid() ? u.spec() : std::string();
    p.url_host = u.host();
    p.host = GURL(p.pagina).host();
    p.tercero = !net::registry_controlled_domains::SameDomainOrHost(
        u, url::Origin::CreateFromNormalizedTuple("https", p.host, 80), INCLUDE_PRIVATE_REGISTRIES);
    v.push_back(std::move(p));
  }
  return v;
}

std::string Motor(adblock::Engine& e, const Peticion& p, const std::string& url, const std::string& host, bool* r, bool* x, bool* i, std::string* redir, std::string* reescrita) {
  e.matches(url, host, p.host, p.tercero, p.tipo, r, x, i, redir, reescrita);
  std::string s;
  s += *r ? 'R' : '-';
  s += *x ? 'E' : '-';
  s += *i ? 'I' : '-';
  if (!redir->empty()) s += " redir=" + base::MD5String(*redir);
  if (!reescrita->empty()) s += " url=" + *reescrita;
  return s;
}
// Una línea por petición: cada motor por su lado y los dos seguidos, como AdBlockService::ShouldStartRequest en modo estándar.
std::string Responde(adblock::Engine& d, adblock::Engine& a, const Peticion& p) {
  if (!p.valida) return "no es una URL";
  std::string s = p.tercero ? "3 " : "1 ";
  for (adblock::Engine* e : {&d, &a}) {
    bool r = false, x = false, i = false;
    std::string red, ree;
    s += Motor(*e, p, p.url, p.url_host, &r, &x, &i, &red, &ree) + " ";
  }
  bool r = false, x = false, i = false;
  std::string red, ree;
  if (p.tercero) s += Motor(d, p, p.url, p.url_host, &r, &x, &i, &red, &ree);
  if (!i) {
    GURL u(ree.empty() ? p.url : ree);
    s += "+" + Motor(a, p, u.spec(), u.host(), &r, &x, &i, &red, &ree);
  }
  return s;
}

void Ordena(base::Value& v) {
  if (v.is_dict()) {
    for (auto p : v.GetDict()) Ordena(p.second);
  } else if (v.is_list()) {
    std::sort(v.GetList().begin(), v.GetList().end());
  }
}
// El motor entrega conjuntos sin orden fijo: se leen como los lee FlyWeb y se ordenan.
std::string Resume(const std::string& json, const char* clave = nullptr) {
  auto v = base::JSONReader::Read(json);
  if (!v) return "JSON MALO";
  Ordena(*v);
  std::string t;
  if (v->is_dict()) {
    for (auto p : v->GetDict()) {
      std::string u;
      base::JSONWriter::Write(p.second, &u);
      size_t n = p.second.is_list() ? p.second.GetList().size() : p.second.is_dict() ? p.second.GetDict().size() : u.size();
      t += std::string(p.first) + "=" + std::to_string(n) + ":" + base::MD5String(u).substr(0, 12) + " ";
    }
    return t;
  }
  base::JSONWriter::Write(*v, &t);
  return std::to_string(v->GetList().size()) + ":" + base::MD5String(t);
}

// Las directivas salen de un conjunto, unidas con comas y sin orden fijo.
std::string Csp(adblock::Engine& e, const Peticion& p) {
  std::stringstream s(e.getCspDirectives(p.url, p.url_host, p.host, p.tercero, p.tipo));
  std::vector<std::string> v;
  for (std::string l; std::getline(s, l, ',');) v.push_back(l);
  std::sort(v.begin(), v.end());
  std::string t;
  for (auto& x : v) t += (t.empty() ? "" : ",") + x;
  return t;
}

std::unique_ptr<adblock::Engine> Carga(const std::string& lista, const std::string& recursos, const char* nombre) {
  double t = Ahora();
  auto e = std::make_unique<adblock::Engine>(lista.data(), lista.size());
  Dato((std::string("cargar ") + nombre).c_str(), t);
  t = Ahora();
  e->useResources(recursos);
  Dato("  recursos", t);
  return e;
}

// wrapper.h no deja sacar el puntero. Está solo en la clase: es su primer y único campo.
C_Engine* Dentro(adblock::Engine& e) {
  static_assert(sizeof(adblock::Engine) == sizeof(C_Engine*));
  return *reinterpret_cast<C_Engine**>(&e);
}
std::string Dat(adblock::Engine& e, bool comprimido) {
  size_t n;
  unsigned char* p = r2_escribe(Dentro(e), comprimido, &n);
  std::string s(reinterpret_cast<char*>(p), n);
  r2_suelta(p, n);
  return s;
}

// Complejos en C++: __divdc3, __muldc3 y las de float. Rust trae las suyas, que devuelven de otra forma (C20 de leopard-guia.md).
template <class T, class C>
std::string Complejos() {
  static volatile T v[] = {3, -4, 0.5, 7, INFINITY, NAN, 1, 2};
  std::string s;
  for (int i = 0; i < 8; i += 2)
    for (int j = 0; j < 8; j += 2) {
      C a, b;
      __real__ a = v[i]; __imag__ a = v[i + 1];
      __real__ b = v[j]; __imag__ b = v[j + 1];
      C m = a * b, d = a / b;
      char t[160];
      // No cuentan los bits de un NaN, el signo del cero ni el último redondeo: el G5 multiplica y suma de una vez.
      auto n = [](double x) { return x != x ? 9999.0 : std::fabs(x) < 1e-6 ? 0.0 : x; };
      snprintf(t, sizeof t, "%.6g,%.6g;%.6g,%.6g ", n(__real__ m), n(__imag__ m), n(__real__ d), n(__imag__ d));
      s += t;
    }
  return s;
}

std::string E, S, I;
bool mal = false;

void Todo() {
  inicio = Ahora();
  Dato("al empezar", inicio);
  const std::string td = Lee(E + "/defecto.txt"), ta = Lee(E + "/adicional.txt"), rec = Lee(E + "/recursos.json");
  Dato("textos leídos", inicio);
  size_t m0 = Dada();
  auto d = Carga(td, rec, "por defecto"), a = Carga("\n" + ta, rec, "adicional");
  fprintf(stderr, "los dos motores: %.2f MB de malloc\n", (Dada() - m0) / 1048576.0);

  double t = Ahora();
  auto pet = LeePeticiones(E + "/peticiones.tsv");
  Dato("leer peticiones (GURL y net)", t);
  size_t m1 = Dada();
  t = Ahora();
  std::vector<std::string> resp;
  {
    std::ofstream o(S + "/peticiones.txt");
    for (size_t i = 0; i < pet.size(); i++) {
      resp.push_back(Responde(*d, *a, pet[i]));
      o << i << " " << resp.back() << "\n";
    }
  }
  Dato("peticiones", t);
  fprintf(stderr, "  %zu peticiones, %.1f microsegundos cada una (cuatro consultas); expresiones compiladas y respuestas: %.2f MB\n", pet.size(), (Ahora() - t) * 1e6 / pet.size(), (Dada() - m1) / 1048576.0);

  t = Ahora();
  {
    std::ofstream o(S + "/csp.txt");
    for (size_t i = 0; i < pet.size(); i++)
      if (pet[i].valida && (pet[i].tipo == "main_frame" || pet[i].tipo == "sub_frame")) {
        std::string x = Csp(*d, pet[i]) + " || " + Csp(*a, pet[i]);
        if (x != " || ") o << i << " " << x << "\n";
      }
  }
  Dato("CSP", t);

  t = Ahora();
  std::vector<std::string> sitios;
  {
    std::ofstream o(S + "/ocultar.txt");
    std::stringstream s(Lee(E + "/sitios.txt"));
    for (std::string l; std::getline(s, l);) {
      sitios.push_back(l);
      GURL u("https://" + l + "/");
      if (!u.is_valid()) { o << l << " no vale\n"; continue; }
      o << l << " " << Resume(d->urlCosmeticResources(u.spec())) << "| " << Resume(a->urlCosmeticResources(u.spec())) << "\n";
    }
  }
  Dato("ocultar por sitio", t);

  t = Ahora();
  {
    std::ofstream o(S + "/nombres.txt");
    std::stringstream s(Lee(E + "/nombres.txt"));
    std::vector<std::string> cl, id;
    int n = 0;
    auto suelta = [&] {
      for (adblock::Engine* e : {d.get(), a.get()}) o << n << " " << e->hiddenClassIdSelectors(cl, id, {".ad-banner", "#ad_top"}) << "\n";
      cl.clear();
      id.clear();
      n++;
    };
    for (std::string l; std::getline(s, l);) {
      (l[0] == '.' ? cl : id).push_back(l.substr(1));
      if (cl.size() + id.size() == 50) suelta();
    }
    suelta();
  }
  Dato("ocultar por clase", t);

  {   // Las expresiones regulares que el motor ha compilado, y cuántas veces usó cada una.
    std::ofstream o(S + "/expresiones.txt");
    for (adblock::Engine* e : {d.get(), a.get()}) {
      auto f = e->getAdblockDebugInfo();
      std::vector<std::string> v;
      for (auto& r : f.regex_data) v.push_back(std::to_string(r.usage_count) + " " + r.regex);
      std::sort(v.begin(), v.end());
      o << "== " << f.compiled_regex_count << " compiladas, " << v.size() << " en la lista\n";
      for (auto& x : v) o << x << "\n";
    }
  }
  {
    std::ofstream o(S + "/varios.txt");
    for (auto* l : {&td, &ta}) {
      auto m = adblock::engineFromBufferWithMetadata(l->data(), std::min<size_t>(l->size(), 20000));
      o << m.first.title.value_or("(sin título)") << " | " << m.first.homepage.value_or("(sin página)") << " | " << m.first.expires << "\n";
    }
    for (const char* x : {"! Title: uno\n! Expires: 3 days\n! Homepage: https://x.es\n", "! Expires: 12 hours\n", ""}) {
      adblock::FilterListMetadata m{std::string(x)};
      o << m.title.value_or("-") << " " << m.homepage.value_or("-") << " " << m.expires << "\n";
    }
    o << "horas por defecto " << adblock::kSubscriptionDefaultExpiresHours << "\n";
    adblock::Engine v("-anuncio-$tag=uno\n||malo.com^$important\n");
    o << v.tagExists("uno");
    for (int k = 0; k < 3; k++) {
      if (k == 1) v.addTag("uno");
      if (k == 2) v.removeTag("uno");
      bool r = false, x = false, i = false;
      std::string red, ree;
      v.matches("https://x.com/-anuncio-", "x.com", "y.com", true, "image", &r, &x, &i, &red, &ree);
      o << " " << r << v.tagExists("uno");
    }
    o << "\n" << Complejos<double, _Complex double>() << "\n" << Complejos<float, _Complex float>() << "\n";
  }

  // .dat: lo que se escribe aquí, y releerlo. Con la salida de Intel, lo mismo con los suyos.
  std::vector<std::string> rutas = {S};
  if (!I.empty()) rutas.push_back(I);
  std::pair<adblock::Engine*, std::string> motores[] = {{d.get(), "defecto"}, {a.get(), "adicional"}};
  for (auto& m : motores)
    for (bool c : {false, true}) {
      t = Ahora();
      std::ofstream(S + "/" + m.second + (c ? ".comprimido.dat" : ".crudo.dat"), std::ios::binary) << Dat(*m.first, c);
      Dato((std::string("escribir ") + m.second + (c ? " comprimido" : " crudo")).c_str(), t);
    }
  d.reset();
  a.reset();
  Dato("motores soltados", inicio);
  std::ofstream o(S + "/dat.txt");
  size_t propias = 0;
  for (size_t k = 0; k < rutas.size(); k++)
    for (const char* c : {".crudo.dat", ".comprimido.dat"}) {
      t = Ahora();
      adblock::Engine x, y;
      const std::string dx = Lee(rutas[k] + "/defecto" + c), dy = Lee(rutas[k] + "/adicional" + c);
      size_t m2 = Dada();
      bool b1 = x.deserialize(dx.data(), dx.size()), b2 = y.deserialize(dy.data(), dy.size());
      Dato((std::string(k ? "leer de Intel " : "leer propio ") + c).c_str(), t);
      fprintf(stderr, "  %.2f MB de malloc\n", (Dada() - m2) / 1048576.0);
      x.useResources(rec);
      y.useResources(rec);
      size_t n = 0, dist = 0, sit = 0;
      // Una de cada tres y las de la cola, que son las de reglas y los casos raros.
      for (size_t i = 0; i < pet.size(); i += (i > pet.size() / 2 ? 1 : 3), n++)
        if (Responde(x, y, pet[i]) != resp[i] && dist++ < 5) fprintf(stderr, "  distinta %zu: %.60s, antes %.60s\n", i, Responde(x, y, pet[i]).c_str(), resp[i].c_str());
      std::stringstream antes(Lee(S + "/ocultar.txt"));
      for (size_t i = 0; i < sitios.size(); i++) {
        std::string l;
        std::getline(antes, l);
        GURL u("https://" + sitios[i] + "/");
        if (i % 10 == 0 && u.is_valid() && l != sitios[i] + " " + Resume(x.urlCosmeticResources(u.spec())) + "| " + Resume(y.urlCosmeticResources(u.spec()))) sit++;
      }
      // Solo los propios van a la salida que se compara: así es la misma en los dos equipos.
      if (k == 0) propias = dist;
      if (k == 0) o << c << " leído " << b1 << b2 << ", " << n << " peticiones, distintas " << dist << ", sitios distintos " << sit << "\n";
      else fprintf(stderr, "INTEL %s leído %d%d, %zu peticiones, distintas %zu, sitios distintos %zu\n", c, b1, b2, n, dist, sit);
      if (!b1 || !b2 || (k && dist != propias) || sit) mal = true;
    }
  // Un .dat cortado o cambiado tiene que rechazarse, no cerrar el programa.
  o.close();
  std::string roto = Lee(S + "/defecto.crudo.dat");
  adblock::Engine z;
  std::ofstream o2(S + "/dat.txt", std::ios::app);
  o2 << "cortado " << z.deserialize(roto.data(), roto.size() / 2);
  roto[4] = 9;
  o2 << ", de otra versión " << z.deserialize(roto.data(), roto.size()) << ", basura " << z.deserialize("hola", 4) << "\n";
  Dato("todo", inicio);
}

void EnHilo(void* (*f)(void*)) {   // los hilos de FlyWeb: la pila normal de un hilo, no la del principal
  pthread_t h;
  pthread_create(&h, nullptr, f, nullptr);
  pthread_join(h, nullptr);
}
struct TestigoCpp { ~TestigoCpp() { fprintf(stderr, "C++ deshace su marco\n"); } };
void UrlMala() {
  adblock::Engine e("||malo.com^\n");
  bool r = false, x = false, i = false;
  std::string a, b;
  TestigoCpp t;
  e.matches("https://malo.com/\xff\xfe", "malo.com", "y.com", true, "image", &r, &x, &i, &a, &b);   // no es UTF-8: el unwrap() de engine_match falla
  printf("SIGUE CON DATOS MALOS\n");
}
}  // namespace

int main(int argc, char** argv) {
  base::mac::ScopedNSAutoreleasePool reserva;
  base::AtExitManager fin;
  setvbuf(stdout, nullptr, _IOLBF, 0);
  base::i18n::InitializeICU();
  if (!adblock::SetDomainResolver(Resuelve) || adblock::SetDomainResolver(Resuelve)) { printf("el resolvedor de dominios no se pone bien\n"); return 1; }
  const std::string q = argc > 1 ? argv[1] : "";
  if (q.rfind("panico", 0) == 0) {
    printf("antes\n");
    if (q == "panico-url") UrlMala();
    if (q == "panico-hilo") EnHilo([](void*) -> void* { UrlMala(); return nullptr; });
    if (q == "panico-medio") r2_falla_en_medio([] { TestigoCpp t; UrlMala(); });
    printf("SIGUE CON DATOS MALOS\n");
    return 0;
  }
  if (q == "sitio" && argc > 4) {   // r2 sitio <entrada> <motor: defecto o adicional> <sitio>: lo que se oculta e inyecta en uno solo
    adblock::Engine e(Lee(std::string(argv[2]) + "/" + argv[3] + ".txt"));
    e.useResources(Lee(std::string(argv[2]) + "/recursos.json"));
    printf("%s %s\n", argv[4], Resume(e.urlCosmeticResources("https://" + std::string(argv[4]) + "/")).c_str());
    return 0;
  }
  if (q == "complejos") { printf("%s\n%s\n", Complejos<double, _Complex double>().c_str(), Complejos<float, _Complex float>().c_str()); return 0; }
  if (argc < 3) return 2;
  E = argv[1];
  S = argv[2];
  if (argc > 3) I = argv[3];
  EnHilo([](void*) -> void* { Todo(); return nullptr; });
  printf("%s\n", mal ? "MAL: los .dat de Intel" : "hecho");
  return mal;
}
