# Cuenta las CFString con texto UTF-16 de un ejecutable ppc y las enseña. Uso: mira.py fichero [cuántas se esperan]
import struct,sys
d=open(sys.argv[1],'rb').read(); n=struct.unpack('>7I',d[:28])[4]; p=28; secs=[]
for _ in range(n):
    c,s=struct.unpack('>2I',d[p:p+8])
    if c==1:
        for q in range(p+56,p+56+68*struct.unpack('>I',d[p+48:p+52])[0],68):
            secs.append((d[q:q+16].rstrip(b'\0'),)+struct.unpack('>3I',d[q+32:q+44]))
    p+=s
def lee(a,k): return next((d[o+a-v:o+a-v+k] for _,v,z,o in secs if v<=a<v+z),b'')
t=[lee(ptr,2*l).decode('utf-16-be','replace') for s,v,z,o in secs if s==b'__cfstring'
   for i in range(0,z,16) for _,f,ptr,l in [struct.unpack('>4I',d[o+i:o+i+16])] if f==0x7d0]
print(len(t),t)
if len(sys.argv)>2 and (len(t)!=int(sys.argv[2]) or len(set(t))!=len(t)): sys.exit("MAL: se esperaban "+sys.argv[2]+" distintas")
