// «objetos y texto» de medir.js, por partes. ms, menos es mejor.
const N = 200000, claves = []; for (let i = 0; i < 5000; i++) claves.push('k' + i);
const m = (n, f) => { const t = performance.now(); const r = f(); print(n + ': ' + (performance.now() - t).toFixed(1)); return r; };
let g;
m('concatenar', () => { let s = 0; for (let i = 0; i < N; i++) s += ('k' + (i % 5000)).length; return s; });
m('concatenar y guardar', () => { const o = {}; for (let i = 0; i < N; i++) o['k' + (i % 5000)] = i; return g = o; });
m('guardar con clave hecha', () => { const o = {}; for (let i = 0; i < N; i++) o[claves[i % 5000]] = i; return g = o; });
m('leer con clave hecha', () => { let s = 0; for (let i = 0; i < N; i++) s += g[claves[i % 5000]]; return s; });
m('crear objetos', () => { const a = new Array(5000); for (let i = 0; i < N; i++) a[i % 5000] = {a: i, b: [i]}; return a; });
m('recorrer', () => { let s = 0; for (let j = 0; j < 20; j++) for (const k in g) s += g[k]; return s; });
