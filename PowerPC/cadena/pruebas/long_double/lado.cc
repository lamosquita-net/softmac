// Todo lo que en <cmath>, <complex>, <random> y los builtins trabaja con long double. Se compila con GCC y con clang, con LADO distinto: los
// dos tienen que dar los mismos bits. En el Mac (REFERENCIA) escribe los valores de Intel, con 64 bits de mantisa: más que un double.
#include "casos.h"
#include <cmath>
#include <complex>
#include <cstdio>
#include <cstdlib>
#include <random>
#include <string>
using L = long double; using C = std::complex<L>;
static volatile L va = 0.7L, vb = 1.3L, vc = 2.9L; static volatile double vd = 0.7; static volatile float vf = 0.7f;
static void pon(Caso* t, int& n, const char* q, L x, L y = 0) { t[n].q = q; t[n].x = x; t[n++].y = y; }
static void pon(Caso* t, int& n, const char* q, C z) { pon(t, n, q, z.real(), z.imag()); }
static L texto(const char* f, L x) { char s[99]; __builtin_snprintf(s, 99, f, x); L r = 0; __builtin_sscanf(s, "%Lf", &r); return r; }
int LADO(Caso* t) { int n = 0, i; const L a = va / 1 , b = vb / 1, c = vc / 1; const C z(a, b), w(c, a); L p; std::mt19937 g(7);
#define S(f, ...) pon(t, n, "std::" #f, std::f(__VA_ARGS__));
#define B(f, ...) pon(t, n, "__builtin_" #f, __builtin_##f(__VA_ARGS__));
#define Z(f, ...) pon(t, n, "std::" #f " z", std::f(__VA_ARGS__));
#define U(f) S(f, a) B(f##l, a)
#define D(f, x, y) S(f, x, y) B(f##l, x, y)
  U(acos) U(asin) U(atan) U(asinh) U(atanh) U(cbrt) U(ceil) U(cos) U(cosh) U(erf) U(erfc) U(exp) U(exp2) U(expm1) U(fabs) U(floor) U(ilogb) U(lgamma) U(llrint) U(llround) U(log)
  U(log10) U(log1p) U(log2) U(logb) U(lrint) U(lround) U(nearbyint) U(rint) U(round) U(sin) U(sinh) U(sqrt) U(tan) U(tanh) U(tgamma) U(trunc) S(acosh, b) B(acoshl, b)
  D(atan2, a, b) D(copysign, a, -b) D(fdim, c, b) D(fmax, a, b) D(fmin, a, b) D(fmod, c, a) D(hypot, a, b) D(nextafter, a, b) D(nexttoward, a, b) D(pow, b, c) D(remainder, c, a) D(ldexp, a, 5)
  D(scalbn, a, 5) D(scalbln, a, 5L) S(fma, a, b, c) B(fmal, a, b, c)
  { L q = std::frexp(c, &i); pon(t, n, "std::frexp", q, i); q = __builtin_frexpl(c, &i); pon(t, n, "__builtin_frexpl", q, i); q = std::modf(c, &p); pon(t, n, "std::modf", q, p);
    q = __builtin_modfl(c, &p); pon(t, n, "__builtin_modfl", q, p); q = std::remquo(c, a, &i); pon(t, n, "std::remquo", q, i & 7); q = __builtin_remquol(c, a, &i); pon(t, n, "__builtin_remquol", q, i & 7); }
  pon(t, n, "nexttoward double", std::nexttoward(double(vd), b) > vd); pon(t, n, "nexttoward float", std::nexttoward(float(vf), b) > vf); pon(t, n, "sin y cos", std::sin(c), std::cos(c));
  S(abs, z) S(arg, z) Z(cos, z) Z(cosh, z) Z(exp, z) Z(log, z) Z(log10, z) Z(pow, z, w) Z(sin, z) Z(sinh, z) Z(sqrt, z) Z(tan, z) Z(tanh, z) Z(acos, z) Z(asin, z) Z(atan, z) Z(acosh, z) Z(asinh, z) Z(atanh, z)
  S(proj, z) S(conj, z) pon(t, n, "complejo / complejo", z / w);
  S(stold, std::string("0.3")) S(strtold, "0.3", nullptr) pon(t, n, "snprintf y sscanf", texto("%.40Lf", a)); pon(t, n, "to_string", std::stold(std::to_string(c)));
  { std::uniform_real_distribution<float> f(1, 2); std::uniform_real_distribution<double> d(1, 2); std::uniform_real_distribution<L> l(1, 2); std::normal_distribution<double> m(1, 2);
    std::poisson_distribution<int> s(20); std::gamma_distribution<double> u(2, 1); std::exponential_distribution<L> e(1);
    pon(t, n, "*uniforme float", f(g)); pon(t, n, "*uniforme double", d(g)); pon(t, n, "*uniforme long double", l(g)); pon(t, n, "*normal", m(g)); pon(t, n, "*poisson", s(g)); pon(t, n, "*gamma", u(g)); pon(t, n, "*exponencial", e(g)); }
  return n; }
#ifdef REFERENCIA
int main() { static Caso t[MAX]; int n = LADO(t); puts("static const double referencia[][4] = {"); for (int i = 0; i < n; i++) { double x = t[i].x, y = t[i].y; printf("{%a, %a, %a, %a},\n", x, double(t[i].x - x), y, double(t[i].y - y)); } puts("};"); }
#endif
