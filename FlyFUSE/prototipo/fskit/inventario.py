#!/usr/bin/env python3
# inventario.py sacar carpeta fichero.json [omitir]  |  inventario.py igual a.json b.json      Solo lee.
import sys,os,json,hashlib,random,time
IGN=('.fseventsd','.Spotlight-V100','.Trashes','.TemporaryItems','System Volume Information','$RECYCLE.BIN','.DS_Store')
if sys.argv[1]=='igual':
    a,b=(json.load(open(x)) for x in sys.argv[2:4]); m=[k for k in set(a['f'])|set(b['f']) if a['f'].get(k)!=b['f'].get(k)]; h=[k for k in a['h'] if a['h'][k]!=b['h'].get(k)]
    for k in m[:5]+h[:5]: print('   distinto:',k[:80],a['f'].get(k),b['f'].get(k))
    print('%s: %d entradas, %d distintas; contenido de %d ficheros (%.0f MB), %d distintos'%('MAL' if m or h else 'BIEN',len(a['f']),len(m),len(a['h']),a['mb'],len(h))); sys.exit(bool(m or h))
R,J=sys.argv[2:4]; om=sys.argv[4] if len(sys.argv)>4 else None; f={}; e=0
def mal(x): global e; e+=1
for d,ds,fs in os.walk(R,onerror=mal):
    ds[:]=sorted(x for x in ds if x not in IGN and x!=om)
    for n in ds+fs:
        if n in IGN or n.startswith('._'): continue
        p=os.path.join(d,n)
        try: s=os.lstat(p); f[os.path.relpath(p,R)]=[-1 if n in ds else s.st_size,int(s.st_mtime)]
        except OSError: e+=1
    if len(f)>300000: print('demasiados ficheros: solo los primeros'); break
viejo=json.load(open(os.environ['MUESTRA']))['h'] if os.environ.get('MUESTRA') else None
if viejo is None: c=sorted(k for k in f if 0<=f[k][0]<=1<<30); random.Random(3).shuffle(c)
else: c=list(viejo)
h={}; t=0; T=time.time()
for k in c:
    if viejo is None and (t>1500<<20 or time.time()-T>30): break
    try:
        q=hashlib.sha256()
        with open(os.path.join(R,k),'rb') as g:
            while b:=g.read(1<<20): q.update(b); t+=len(b)
        h[k]=q.hexdigest()
    except OSError as x: h[k]='error %s'%x.errno
json.dump({'f':f,'h':h,'mb':t/1e6},open(J,'w')); print('  %d entradas, %d leídas enteras (%.0f MB a %.0f MB/s), %d errores'%(len(f),len(h),t/1e6,t/1e6/max(time.time()-T,.001),e))
