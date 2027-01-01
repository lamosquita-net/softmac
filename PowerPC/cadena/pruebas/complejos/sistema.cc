// Funciones con complejos de libSystem (10.5) y de libgcc, y std::complex. Compara con el valor conocido.
#include <cmath>
#include <complex>
#include <cstdio>
#ifdef __ppc__   // 10.5 tiene dos variantes de cada función con long double; sin el sufijo, la de 64 bits. Lo pone <complex.h>, que en C++ no da estas
#define LARGA(f) __asm("_" #f "$LDBL128")
#else
#define LARGA(f)
#endif
extern "C" { double cabs(double _Complex); double carg(double _Complex); double _Complex csqrt(double _Complex); double _Complex cexp(double _Complex);
  double _Complex clog(double _Complex); double _Complex cpow(double _Complex, double _Complex); double _Complex conj(double _Complex); double cimag(double _Complex);
  float cabsf(float _Complex); float _Complex cexpf(float _Complex); long double cabsl(long double _Complex) LARGA(cabsl); long double _Complex csqrtl(long double _Complex) LARGA(csqrtl); }
static int mal, n;
static void ve(const char* q, long double a, long double b, long double er, long double ei) { bool ok = std::fabs((double)(a - er)) < 1e-5 && std::fabs((double)(b - ei)) < 1e-5; n++; mal += !ok; printf("  %-22s %12.6f %12.6f  %s\n", q, (double)a, (double)b, ok ? "bien" : "MAL"); }
#define Z(q, e, r, i) { auto z = e; ve(q, __real__ z, __imag__ z, r, i); }
#define D(q, e, r) ve(q, e, 0, r, 0);
#define S(q, e, r, i) { auto z = e; ve(q, z.real(), z.imag(), r, i); }
#define HAZC(T) static T _Complex c(T a, T b) { volatile T x = a, y = b; T _Complex z; __real__ z = x; __imag__ z = y; return z; }
HAZC(float) HAZC(double) HAZC(long double)
__attribute__((noinline)) static double _Complex por(double _Complex a, double _Complex b) { return a * b; }
__attribute__((noinline)) static double _Complex entre(double _Complex a, double _Complex b) { return a / b; }
__attribute__((noinline)) static float _Complex porf(float _Complex a, float _Complex b) { return a * b; }
__attribute__((noinline)) static float _Complex entref(float _Complex a, float _Complex b) { return a / b; }
__attribute__((noinline)) static long double _Complex entrel(long double _Complex a, long double _Complex b) { return a / b; }
int main() {
  D("cabs", cabs(c(3., 4.)), 5) D("carg", carg(c(1., 1.)), 0.785398163397L) Z("csqrt", csqrt(c(3., 4.)), 2, 1) Z("cexp", cexp(c(1., 2.)), -1.131204383757L, 2.471726672005L)
  Z("clog", clog(c(3., 4.)), 1.609437912434L, 0.927295218002L) Z("cpow", cpow(c(1., 2.), c(2., 0.)), -3, 4) Z("conj", conj(c(3., 4.)), 3, -4) D("cimag", cimag(c(3., 4.)), 4)
  D("cabsf", cabsf(c(3.f, 4.f)), 5) Z("cexpf", cexpf(c(1.f, 2.f)), -1.131204383757L, 2.471726672005L) D("cabsl", cabsl(c(3.L, 4.L)), 5) Z("csqrtl", csqrtl(c(3.L, 4.L)), 2, 1)
  Z("a*b", por(c(1., 2.), c(3., 4.)), -5, 10) Z("a/b (__divdc3)", entre(c(-5., 10.), c(3., 4.)), 1, 2) Z("a*b float", porf(c(1.f, 2.f), c(3.f, 4.f)), -5, 10)
  Z("a/b float (__divsc3)", entref(c(-5.f, 10.f), c(3.f, 4.f)), 1, 2) Z("a/b long (__divtc3)", entrel(c(-5.L, 10.L), c(3.L, 4.L)), 1, 2)
  { auto z = por(c((double)INFINITY, (double)NAN), c(1., 1.)); bool ok = std::isinf(__real__ z) || std::isinf(__imag__ z); n++; mal += !ok; printf("  %-48s  %s\n", "inf*b (__muldc3)", ok ? "bien" : "MAL"); }
  using C = std::complex<double>; C v(__real__ c(3., 4.), 4), u(1, 2);
  D("std::abs", std::abs(v), 5) D("std::arg", std::arg(C(1, 1)), 0.785398163397L) S("std::sqrt", std::sqrt(v), 2, 1) S("std::exp", std::exp(u), -1.131204383757L, 2.471726672005L)
  S("std::log", std::log(v), 1.609437912434L, 0.927295218002L) S("std::pow", std::pow(u, C(2, 0)), -3, 4) S("std a/b", C(-5, 10) / v, 1, 2) D("std::abs float", std::abs(std::complex<float>(3, 4)), 5)
  printf("%s: %d casos, %d mal\n", mal ? "MAL" : "BIEN", n, mal); return !!mal; }
