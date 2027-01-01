// Genera código con el JIT (TurboFan y expresiones regulares). d8-control tiene que pararse aquí; d8-vigila imprime 499500 y ok.
function s(n) { let a = 0; for (let i = 0; i < n; i++) a = (a + i) | 0; return a; }
%PrepareFunctionForOptimization(s); s(10); %OptimizeFunctionOnNextCall(s); print(s(1000));
for (let i = 0; i < 50; i++) /a(b+)c[d-f]/.exec('xxabbbce' + i);
print('ok');
