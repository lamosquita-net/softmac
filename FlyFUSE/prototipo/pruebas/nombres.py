import os,sys
r=sys.argv[1]; mal=0
def c(ok,t):
    global mal
    if not ok: mal+=1; print('MAL',t)
import unicodedata; L=lambda r: [unicodedata.normalize('NFC',x) for x in __import__('os').listdir(r)]
N=['a:b','Icon\r','q?','x*y','"c"','<m>','p|q','b\\s','fin.','fin ','...','ñandú:é.','\x01c','normal','a.b','sp ace','._a:b','x'*80+':','a\uf022b','Icon\uf00d','a\uf020']
for n in N:
    p=os.path.join(r,n)
    with open(p,'w',newline='') as f: f.write(n)
    c(open(p,newline='').read()==n,('leer',n)); c(n in L(r),('listar',n))
    try: os.open(p,os.O_CREAT|os.O_EXCL|os.O_WRONLY); c(0,('doble',n))
    except FileExistsError: pass
    q=os.path.join(r,'R'+n); os.rename(p,q); c(open(q,newline='').read()==n and not os.path.exists(p),('renombrar',n)); os.rename(q,p)
    d=os.path.join(r,'d'+n); os.mkdir(d); open(os.path.join(d,n),'w').close(); c(L(d)==[n],('carpeta',n)); os.remove(os.path.join(d,n)); os.rmdir(d)
open(r+'/tmp','w').write('nuevo'); os.rename(r+'/tmp',r+'/a:b'); c(open(r+'/a:b').read()=='nuevo','encima')
print('nombres',len(N),'mal',mal)
