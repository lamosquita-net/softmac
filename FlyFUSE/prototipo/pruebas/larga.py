# Escritura larga sobre un volumen montado (GPL 2 o posterior): larga.py e|l carpeta [MB]. Cada MB lleva su número: si uno cae en otro sitio, se nota.
import os,sys,time,random,threading
q,R=sys.argv[1:3]; MB=int(sys.argv[3]) if len(sys.argv)>3 else 2048; B=1<<20; x=random.Random(5).randbytes(B); T=time.time
def t(i,k=0): return (b'%015d%d'%(i,k))+x[16:]
def chicos(k):
    for i in range(300):
        with open(R+'/c%d'%(i%50),'wb') as f: f.write(b'%d'%i*(1+i*7))
        time.sleep(.003)
if q=='e':
    h=threading.Thread(target=chicos,args=(0,)); h.start(); t0=T(); f=os.open(R+'/largo',os.O_CREAT|os.O_RDWR); peor=0
    for i in range(MB):
        a=T(); os.write(f,t(i)); peor=max(peor,T()-a)
        if i%256==255: assert os.pread(f,B,(i//2)<<20)==t(i//2); print('  %d MB, %.1f s'%(i+1,T()-t0),flush=True)
    for i in range(0,MB,97): os.pwrite(f,t(i,1),i<<20)      # y encima, a saltos
    os.fsync(f); os.close(f); h.join(); print('  escrito %.0f MB/s, la espera más larga %.2f s'%(MB*1.048576/(T()-t0),peor))
else:
    f=os.open(R+'/largo',os.O_RDONLY); mal=os.fstat(f).st_size!=MB*B; t0=T()
    for i in range(MB): mal+=os.pread(f,B,i<<20)!=t(i,int(i%97==0))
    os.close(f)
    for i in range(250,300): mal+=open(R+'/c%d'%(i%50),'rb').read()!=b'%d'%i*(1+i*7)
    print('  %s: %d MB leídos a %.0f MB/s, %d trozos mal'%('MAL' if mal else 'BIEN',MB,MB*1.048576/(T()-t0),mal)); sys.exit(bool(mal))
