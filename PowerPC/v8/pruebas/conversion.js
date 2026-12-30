// ¿Cuánto cuesta |0 sobre un double? Cada caso, compilado de antemano (sin OSR ni azar), 20 M de vueltas.
var N = 2e7;
function mide(n, f, a, b) {
  %PrepareFunctionForOptimization(f); f(1000, a, b); f(1000, a, b); %OptimizeFunctionOnNextCall(f); f(1000, a, b);
  var t = performance.now(), r = f(N, a, b), ms = performance.now() - t;
  print(n + ': ' + Math.round(ms) + ' ms, ' + (ms * 1e6 / N).toFixed(1) + ' ns por vuelta, suma ' + r + ', optimizada ' + !!(%GetOptimizationStatus(f) & 16));
}
mide('enteros pequeños, a=(a+3)|0, sin salirse', function (n, a, b) { for (var i = 0; i < n; i++) a = (a + 3) | 0; return a; }, 0, 0);
mide('solo double, a=a+b', function (n, a, b) { for (var i = 0; i < n; i++) a = a + b; return a; }, 0.5, 1.25);
mide('double a entero, cabe en 32 bits', function (n, a, b) { var s = 0; for (var i = 0; i < n; i++) { a = a + b; s ^= a | 0; } return s; }, 0.5, 1.25);
mide('double a entero, NO cabe en 32 bits', function (n, a, b) { var s = 0; for (var i = 0; i < n; i++) { a = a + b; s ^= a | 0; } return s; }, 1e12, 1.25);
mide('entero a double', function (n, a, b) { for (var i = 0; i < n; i++) a = a + i * b; return a; }, 0.5, 1.25);
// El mismo bucle de «enteros», con la función avisada antes de que hay números grandes
function g(n, a) { for (var i = 0; i < n; i++) a = (a + i * 3) | 0; return a; }
%PrepareFunctionForOptimization(g); g(100000, 0); g(100000, 0); %OptimizeFunctionOnNextCall(g); g(10, 0);
var t = performance.now(); g(5e7, 0); print('bucle «enteros» avisado de números grandes: ' + Math.round(performance.now() - t) + ' ms');
function h(n, a) { for (var i = 0; i < n; i++) a = (a + i * 3) | 0; return a; }
%PrepareFunctionForOptimization(h); h(100, 0); h(100, 0); %OptimizeFunctionOnNextCall(h); h(10, 0);
t = performance.now(); h(5e7, 0); print('bucle «enteros» sin avisar: ' + Math.round(performance.now() - t) + ' ms');
