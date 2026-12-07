# LOCAL-25 · rama a-rate: cambia delayTime.automationRate mientras suena y mira currentTime y la pestaña. Uso: arate.py <puerto> <dir>
import sys, time, socket
sys.path.insert(0, '/Users/titin/proyectos/softmac/temp/local20/p300'); from cdpc import Browser
port, D = int(sys.argv[1]), sys.argv[2]; b = Browser(port)
def ev(sid, e, s=20, **kw):
    b.ws.s.settimeout(s)
    try: return b.ev(sid, e, **kw)
    except socket.timeout: return 'SIN RESPUESTA en %d s' % s
    finally: b.ws.s.settimeout(120)
tid, sid = b.new('file://%s/rt.html' % D); time.sleep(2)
print('\n== tiempo real, DelayNode con cambio de automationRate')
print('  arranque:', ev(sid, 'pruebaARate()', gesture=True))
for paso in ('k-rate (inicial)', "a-rate", "k-rate", "a-rate"):
    if paso[0] != 'k' or 'inicial' not in paso: print('  cambio a %s:' % paso, ev(sid, "dn.delayTime.automationRate='%s'; dn.delayTime.automationRate" % paso, awaitp=False))
    t1 = ev(sid, 'ctx.currentTime', awaitp=False); time.sleep(2); t2 = ev(sid, 'ctx.currentTime', awaitp=False)
    print('    currentTime %s → %s en 2 s | pestaña: %s' % (t1, t2, ev(sid, '1+1', 10, awaitp=False)))
print('  ctx.close():', ev(sid, 'Promise.race([ctx.close().then(()=>"cerrado"), new Promise(r=>setTimeout(()=>r("close() no termina en 5 s"),5000))])'))
print('  pestaña después:', ev(sid, '1+1', 10, awaitp=False))
b.ws.call('Target.closeTarget', {'targetId': tid})
