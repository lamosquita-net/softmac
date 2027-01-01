// ¿De qué depende lo que tarda en escribirse un Float32Array o un Float64Array: de dónde cae la pila o de dónde cae el código?
// Cada fila es una copia nueva de la misma función; cada columna baja la pila 4 bytes más (un argumento de sobra). ns por elemento.
// Uso: d8 --allow-natives-syntax medir-posicion.js [-- copias]
const N = 4096, V = 60, COPIAS = +(arguments[0] || 12), COL = 33;
const llama = []; for (let k = 0; k < COL; k++) llama.push(new Function('f', 'a', 'v', 'return f(a, v' + ', 0'.repeat(k) + ');'));
let unica = 0;
for (const T of [Float32Array, Float64Array]) {
  const a = new T(N).fill(1.5); print(T.name);
  for (let c = 0; c < COPIAS; c++) {
    const f = new Function('a', 'v', 'for (let j = 0; j < v; j++) for (let i = 0; i < a.length; i++) a[i] = i + 0.5; //' + unica++);
    %PrepareFunctionForOptimization(f); f(a, 2); f(a, 2); %OptimizeFunctionOnNextCall(f); f(a, 2);
    const s = []; for (let k = 0; k < COL; k++) { let m = 1e9; for (let r = 0; r < 2; r++) { const t = performance.now(); llama[k](f, a, V); m = Math.min(m, performance.now() - t); } s.push((m * 1e6 / (N * V)).toFixed(0)); }
    print(('0' + c).slice(-2) + ': ' + s.join(' '));
  }
}
