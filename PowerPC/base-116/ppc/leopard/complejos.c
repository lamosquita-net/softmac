// Números complejos. Nuestro clang los pasa y los devuelve en f1, f2…; el sistema y libgcc (GCC), en r3…r6. Sin esto, `std::abs` de un
// complejo lee basura sin avisar. Este fichero va con clang, y quien llama es siempre código de clang. Sobra cuando clang siga la norma de Darwin.
//
// __muldc3 y __divdc3 son versiones modificadas de compiler-rt/lib/builtins/muldc3.c y divdc3.c, del proyecto LLVM, leídas en la 23.1.8:
// reescritas en menos líneas, con los mismos pasos, y devueltas con __builtin_complex. Lo demás del fichero es nuestro.
//   Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
//   See https://llvm.org/LICENSE.txt for license information.
//   SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
#include <math.h>
#define CX static inline __attribute__((always_inline))
CX double _Complex cx(double a, double b) { return __builtin_complex(a, b); }
double cabs(double _Complex z) { return hypot(__real__ z, __imag__ z); }
float cabsf(float _Complex z) { return hypotf(__real__ z, __imag__ z); }
double carg(double _Complex z) { return atan2(__imag__ z, __real__ z); }
float cargf(float _Complex z) { return atan2f(__imag__ z, __real__ z); }
double _Complex csqrt(double _Complex z) {
  double a = __real__ z, b = __imag__ z;
  if (isinf(b)) return cx(INFINITY, b);
  if (isnan(a)) return cx(a, a);
  if (isinf(a)) return a > 0 ? cx(a, isnan(b) ? b : copysign(0, b)) : cx(isnan(b) ? b : 0, copysign(INFINITY, b));
  if (a == 0 && b == 0) return cx(0, b);
  int s = fabs(a) > 1e300 || fabs(b) > 1e300; if (s) { a /= 4; b /= 4; }
  double t = sqrt((fabs(a) + hypot(a, b)) / 2), u = fabs(b) / (2 * t), k = s ? 2 : 1;
  return a >= 0 ? cx(k * t, copysign(k * u, b)) : cx(k * u, copysign(k * t, b));
}
float _Complex csqrtf(float _Complex z) { double _Complex r = csqrt(cx(__real__ z, __imag__ z)); return __builtin_complex((float)__real__ r, (float)__imag__ r); }
// Anexo G de C99. De compiler-rt, modificadas (arriba). Los cuatro argumentos sueltos no cambian; solo la vuelta.
double _Complex __muldc3(double a, double b, double c, double d) {
  double ac = a * c, bd = b * d, ad = a * d, bc = b * c, x = ac - bd, y = ad + bc; int otra = 0;
  if (!isnan(x) || !isnan(y)) return cx(x, y);
  if (isinf(a) || isinf(b)) { a = copysign(isinf(a) ? 1 : 0, a); b = copysign(isinf(b) ? 1 : 0, b); if (isnan(c)) c = copysign(0, c); if (isnan(d)) d = copysign(0, d); otra = 1; }
  if (isinf(c) || isinf(d)) { c = copysign(isinf(c) ? 1 : 0, c); d = copysign(isinf(d) ? 1 : 0, d); if (isnan(a)) a = copysign(0, a); if (isnan(b)) b = copysign(0, b); otra = 1; }
  if (!otra && (isinf(ac) || isinf(bd) || isinf(ad) || isinf(bc))) {
    if (isnan(a)) a = copysign(0, a); if (isnan(b)) b = copysign(0, b); if (isnan(c)) c = copysign(0, c); if (isnan(d)) d = copysign(0, d); otra = 1;
  }
  return otra ? cx(INFINITY * (a * c - b * d), INFINITY * (a * d + b * c)) : cx(x, y);
}
double _Complex __divdc3(double a, double b, double c, double d) {
  int e = 0; double l = logb(fmax(fabs(c), fabs(d)));
  if (isfinite(l)) { e = (int)l; c = scalbn(c, -e); d = scalbn(d, -e); }
  double m = c * c + d * d, x = scalbn((a * c + b * d) / m, -e), y = scalbn((b * c - a * d) / m, -e);
  if (!isnan(x) || !isnan(y)) return cx(x, y);
  if (m == 0 && (!isnan(a) || !isnan(b))) return cx(copysign(INFINITY, c) * a, copysign(INFINITY, c) * b);
  if ((isinf(a) || isinf(b)) && isfinite(c) && isfinite(d)) { a = copysign(isinf(a) ? 1 : 0, a); b = copysign(isinf(b) ? 1 : 0, b); return cx(INFINITY * (a * c + b * d), INFINITY * (b * c - a * d)); }
  if (isinf(l) && l > 0 && isfinite(a) && isfinite(b)) { c = copysign(isinf(c) ? 1 : 0, c); d = copysign(isinf(d) ? 1 : 0, d); return cx(0 * (a * c + b * d), 0 * (b * c - a * d)); }
  return cx(x, y);
}
float _Complex __mulsc3(float a, float b, float c, float d) { double _Complex r = __muldc3(a, b, c, d); return __builtin_complex((float)__real__ r, (float)__imag__ r); }
float _Complex __divsc3(float a, float b, float c, float d) { double _Complex r = __divdc3(a, b, c, d); return __builtin_complex((float)__real__ r, (float)__imag__ r); }
