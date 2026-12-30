// Prueba el depurador (main_thread_debugger.cc usa el receptor de función): consola, punto de parada y foto de memoria.
// Uso: node --experimental-websocket depurador.mjs <puerto de --remote-debugging-port>
const puerto = process.argv[2];
const lista = await (await fetch(`http://127.0.0.1:${puerto}/json`)).json();
const w = new WebSocket(lista.find(x => x.type == 'page').webSocketDebuggerUrl);
await new Promise(s => (w.onopen = s));
let n = 0;
const espera = {}, avisos = [];
w.onmessage = m => {
  const d = JSON.parse(m.data);
  if (d.id) espera[d.id](d); else avisos.push(d);
};
const pide = (method, params = {}) => new Promise(s => {
  espera[++n] = s;
  w.send(JSON.stringify({ id: n, method, params }));
});
const evalua = async e => {
  const r = await pide('Runtime.evaluate', { expression: e, includeCommandLineAPI: true, returnByValue: true });
  return JSON.stringify(r.result?.result?.value ?? r.result?.exceptionDetails?.exception?.description ?? r);
};
setTimeout(() => { console.log('MAL sin respuesta en 30 s'); process.exit(1); }, 30000);
await pide('Runtime.enable');
await pide('Debugger.enable');
console.log('$, $$ y $x:', await evalua('[$("p").id, $$("p").length, $x("//p").length]+""'));
console.log('getEventListeners:', await evalua('addEventListener("k",()=>1);Object.keys(getEventListeners(window))+""'));
console.log('monitorEvents:', await evalua('monitorEvents(window,"k");dispatchEvent(new Event("k"));unmonitorEvents(window);1'));
console.log('getAccessibleName:', await evalua('getAccessibleName($("p"))'));
const parada = evalua('(function f(z){debugger;return z+1})(41)');
await new Promise(s => setTimeout(s, 700));
const marco = avisos.find(e => e.method == 'Debugger.paused').params.callFrames[0];
const z = await pide('Debugger.evaluateOnCallFrame', { callFrameId: marco.callFrameId, expression: 'z' });
console.log('parada en:', marco.functionName, 'z =', z.result.result.value);
await pide('Debugger.resume');
console.log('sigue:', await parada);
await pide('HeapProfiler.enable');
await pide('HeapProfiler.takeHeapSnapshot');
let k = 0;
for (const e of avisos) if (e.method == 'HeapProfiler.addHeapSnapshotChunk') k += e.params.chunk.length;
console.log('foto de memoria:', k > 1e5 ? 'bien' : 'MAL ' + k);
process.exit(0);
