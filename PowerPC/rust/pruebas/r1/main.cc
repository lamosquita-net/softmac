// R1: la mitad en C++. Sin argumentos hace los puntos 1 a 4; con «panico», el 5.
#include "lib.rs.h"
#include "puente.h"
#include <atomic>
#include <csignal>
#include <cstdio>
#include <cstring>
#include <pthread.h>
#include <stdexcept>
#include <thread>
#ifdef __ALTIVEC__
#include <altivec.h>
#undef vector
#undef bool
#undef pixel
#endif
namespace r1 {
void Saco::mete(rust::Str s, int64_t n) { t_ += std::string(s) + ":" + std::to_string(n) + "/"; n_++; }
size_t Saco::cuenta() const { return n_; }
const std::string &Saco::texto() const { return t_; }
std::unique_ptr<Saco> saco() { return std::make_unique<Saco>(); }
rust::String falla(bool si) { if (si) throw std::runtime_error("fallo de C++"); return "vale"; }
Banderas banderas_cpp(const Banderas &x, bool v) { Banderas y = x; if (v) { y.a = !x.a; y.b = !x.b; y.c = !x.c; } y.n = x.n * 2; y.m = x.m + 5; return y; }
bool es_par_cpp(int32_t n) { if (n < 0) throw std::runtime_error("negativo en C++"); return n % 2 == 0; }
bool gira_cpp(bool &x) { x = !x; return x; }
uint32_t bits_cpp(const rust::Vec<bool> &v, rust::Slice<const bool> t) { uint32_t n = 1; for (bool b : v) n = n * 2 + b; for (bool b : t) n = n * 3 + b; return n; }
void llena_cpp(rust::Vec<bool> &v, uint32_t n) { for (int i = 0; i < 12; i++) v.push_back(n >> i & 1); }
static std::atomic<int> vivos{0};
struct Propia { std::vector<uint32_t> v; Propia() { vivos++; } ~Propia() { v.clear(); vivos--; } };
static thread_local Propia propia;
uint32_t hilo_cpp(uint32_t n) { for (uint32_t i = 0; i < 200; i++) propia.v.push_back(i * n); uint32_t s = 0; for (uint32_t x : propia.v) s = s * 31 + x; return s; }
int32_t vivos_cpp() { return vivos; }
Ficha doble_ficha(const Ficha &f) { Ficha g = f; g.nombre = std::string(f.nombre) + "+C++"; g.edad *= 2; g.saldo /= 3; g.peso *= 2; g.notas.push_back(99); return g; }
std::unique_ptr<std::vector<double>> numeros() { return std::make_unique<std::vector<double>>(std::vector<double>{1.5, -0.0, 1e300, 1.0 / 3}); }
}
#define SUMA(f) r.f = x.f + a + b + y.f;
#define TIPO(T, r_, c_, t_, CAMPOS, SUMAS) \
  struct T { CAMPOS }; \
  extern "C" T r_(uint8_t, T, uint16_t, T); \
  extern "C" uint32_t t_() { return sizeof(T) * 1000 + alignof(T) * 100; } \
  extern "C" T c_(uint8_t a, T x, uint16_t b, T y) { T r = r_(a, x, b, y); x = r; SUMAS return r; }
TIPO(A, r_a, c_a, t_a, uint8_t a; uint16_t b; uint32_t c; uint64_t d; double e;, SUMA(a) SUMA(b) SUMA(c) SUMA(d) SUMA(e))
TIPO(B, r_b, c_b, t_b, double a; uint8_t b;, SUMA(a) SUMA(b))
TIPO(C, r_c, c_c, t_c, uint64_t a; int16_t b;, SUMA(a) SUMA(b))
TIPO(D, r_d, c_d, t_d, uint8_t a; float b;, SUMA(a) SUMA(b))
TIPO(E, r_e, c_e, t_e, uint8_t a;, SUMA(a))
TIPO(F, r_f, c_f, t_f, double a; double b; double c; double d; int32_t e; int64_t f;, SUMA(a) SUMA(b) SUMA(c) SUMA(d) SUMA(e) SUMA(f))
TIPO(G, r_g, c_g, t_g, float a; double b; uint8_t c;, SUMA(a) SUMA(b) SUMA(c))
TIPO(H, r_h, c_h, t_h, uint16_t a; uint8_t b;, SUMA(a) SUMA(b))
TIPO(I, r_i, c_i, t_i, int64_t a;, SUMA(a))
TIPO(J, r_j, c_j, t_j, double a;, SUMA(a))
TIPO(K, r_k, c_k, t_k, float a;, SUMA(a))

struct L1 { double a[1]; }; struct N1 { L1 x; }; struct F1 { float a[1]; }; struct F2 { float a[2]; };
extern "C" double r_muchos(double, L1, uint8_t, F1, N1, E, F2, K, J, int64_t, F1, uint16_t);
extern "C" double c_muchos(double a, L1 b, uint8_t c, F1 d, N1 e, E f, F2 g, K h, J i, int64_t j, F1 k, uint16_t l) {
  double v[] = {a, b.a[0], (double)c, d.a[0], e.x.a[0], (double)f.a, g.a[0], g.a[1], h.a, i.a, (double)j, k.a[0], (double)l}, s = 0; for (double x : v) s = s * 5 + x;
  return s + r_muchos(a, b, c, d, e, f, g, h, i, j, k, l); }

struct Mano { bool a; uint16_t n; bool b, c; uint32_t d; bool e; };
extern "C" Mano r_mano(Mano *, Mano, bool *, bool);
extern "C" uint32_t t_mano() { return sizeof(Mano) * 100 + alignof(Mano); }
extern "C" Mano c_mano(Mano *p, Mano v, bool *q, bool s) { v.c = !v.c; Mano r = r_mano(p, v, q, s); p->b = *q; *q = r.a != s; r.d += p->a; return r; }

static std::string pasada(uint32_t vueltas) {
  std::string s;
  auto pon = [&](const char *t, const std::string &v) { s += t; s += ": "; s += v; s += "\n"; };
  pon("por valor", std::string(r1::por_valor()));
  pon("sueltos", std::string(r1::sueltos()));
  r1::Ficha f; f.nombre = "Titular"; f.edad = 40; f.saldo = 1234567890123LL; f.peso = 72.3; f.notas.push_back(4000000000u); f.notas.push_back(5);
  f = r1::engorda(std::move(f));
  char b[400]; snprintf(b, sizeof b, "%s %u %lld %.17g %u %u", std::string(f.nombre).c_str(), f.edad, (long long)f.saldo, f.peso, (unsigned)f.notas.size(), f.notas[2]); pon("ficha", b);
  auto c = r1::contador(88172645463325252ULL); uint64_t u = 0; for (int i = 0; i < 1000; i++) u ^= c->suma(i); pon("contador", std::to_string(u));
  for (long long d : {7LL, 0LL}) try { pon("divide", std::to_string(r1::divide(-9000000000000LL, d))); } catch (const rust::Error &e) { pon("divide", e.what()); }
  pon("json", std::string(r1::lee_json(R"({"z":1,"lista":[1,-2,3.5,"\u00f1",9007199254740993,18446744073709551615,0.1,1e-7],"obj":{"clave":[true,null]}})")));
  try { r1::lee_json("{\"a\":[1,2,}"); } catch (const rust::Error &e) { pon("json malo", e.what()); }
  std::vector<uint8_t> d(100001); for (size_t i = 0; i < d.size(); i++) d[i] = i * i >> 3; pon("sha256", std::string(r1::resumen(rust::Slice<const uint8_t>(d.data(), d.size()))));
  pon("enteros", std::string(r1::enteros(0xfedcba9876543210ULL, 12345678901ULL)));
  pon("ida y vuelta", std::string(r1::ida_y_vuelta()));
  std::string t1; for (int i = 0; i < 16; i++) {
    r1::Banderas x; x.a = i & 1; x.n = 0x01020304u * i; x.b = i & 2; x.c = i & 4; x.m = 0xabc; x = r1::banderas(x, i & 8); bool q = r1::cambia(x);
    snprintf(b, sizeof b, "%d%d%d%d,%x,%x ", x.a ? 1 : 0, x.b ? 1 : 0, x.c ? 1 : 0, q ? 1 : 0, (unsigned)x.n, x.m); t1 += b; }
  for (int n : {4, 5, -6}) try { t1 += r1::es_par(n) ? "par " : "impar "; } catch (const rust::Error &e) { t1 += e.what(); }
  for (int i = 0; i < 2; i++) { bool x = i; bool y = r1::gira(x); t1 += x ? "si" : "no"; t1 += y ? "/si " : "/no "; }
  rust::Vec<bool> lb; bool tb[] = {true, false, false, true, true}; for (int i = 0; i < 9; i++) lb.push_back(i % 4 == 1);
  lb = r1::listas(std::move(lb), rust::Slice<const bool>(tb, 5)); r1::niega(rust::Slice<bool>(tb, 5)); for (bool x : lb) t1 += x ? '1' : '0'; t1 += ' '; for (bool x : tb) t1 += x ? '1' : '0';
  pon("bool", t1); pon("bool a mano", std::string(r1::a_mano()));
  pon("hilos de Rust", std::string(r1::hilos(vueltas)));
  uint32_t t = 0;
  for (uint32_t v = 0; v < vueltas; v++) { std::thread h[8]; uint32_t r[8]; for (int i = 0; i < 8; i++) h[i] = std::thread([&r, i, v] { r[i] = r1::trabajo_en_hilo_de_cpp(v + i) ^ r1::hilo_cpp(v + i); }); for (int i = 0; i < 8; i++) { h[i].join(); t = t * 33 + r[i]; } }
  pon("hilos de C++", std::to_string(t) + " vivos " + std::to_string(r1::vivos_cpp()));
  return s;
}

static std::atomic<bool> sigue{true}; static std::atomic<unsigned> senales{0}, av_mal{0}, av_vueltas{0};
static void senal(int) { senales++; }
static void altivec() {   // suma lo mismo con vectores y sin ellos
#ifdef __ALTIVEC__
  while (sigue) {
    __vector unsigned int v = (__vector unsigned int){1, 2, 3, 4}, k = (__vector unsigned int){5, 7, 11, 13};
    uint32_t e[4] = {1, 2, 3, 4}, m[4] = {5, 7, 11, 13}; union { __vector unsigned int v; uint32_t e[4]; } u;
    for (int i = 0; i < 100000; i++) { v = vec_xor(vec_add(v, k), vec_rl(v, k)); for (int j = 0; j < 4; j++) e[j] = (e[j] + m[j]) ^ (e[j] << m[j] | e[j] >> (32 - m[j])); }
    u.v = v; if (memcmp(u.e, e, 16)) av_mal++; av_vueltas++;
  }
#endif
}
int main(int argc, char **argv) {
  setvbuf(stdout, nullptr, _IOLBF, 0);
  if (argc > 1 && !strcmp(argv[1], "panico")) { printf("antes\n"); r1::revienta(argc + 5); printf("SIGUE CON DATOS MALOS\n"); return 0; }
  std::string uno = pasada(200); fputs(uno.c_str(), stdout);
  struct sigaction a; memset(&a, 0, sizeof a); a.sa_handler = senal; a.sa_flags = SA_RESTART; sigaction(SIGUSR1, &a, nullptr);   // sin SA_SIGINFO, a propósito
  std::thread v(altivec); pthread_t yo = pthread_self(), tv = v.native_handle();
  std::thread s([=] { while (sigue) { pthread_kill(yo, SIGUSR1); pthread_kill(tv, SIGUSR1); std::this_thread::sleep_for(std::chrono::microseconds(500)); } });
  int iguales = 0; for (int i = 0; i < 5; i++) iguales += pasada(200) == uno;
  sigue = false; s.join(); v.join();
  printf("con AltiVec y señales: %d de 5 iguales, señales %s, vectores mal %u\n", iguales, senales > 100 ? "si" : "POCAS", av_mal.load());
  fprintf(stderr, "dato: %u señales, %u vueltas de AltiVec\n", senales.load(), av_vueltas.load());
  return iguales != 5 || av_mal;
}
