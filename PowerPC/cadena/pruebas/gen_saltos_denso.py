# Como Blink: muchas funciones pequeñas con llamadas al azar. gen_saltos_denso.py carpeta funciones ficheros bytes_por_funcion
import sys,random
out,n,k,sz=sys.argv[1],*map(int,sys.argv[2:5]); random.seed(970); per=n//k
for j in range(k):
    L=[".machine ppc\n.text\n"]
    for i in range(j*per,(j+1)*per):
        c=[random.randrange(per*k) for _ in range(4)]
        L.append(".align 2\n.globl _f%d\n_f%d:\n"%(i,i)+"".join("\tbl _f%d\n"%x for x in c)+"\tblr\n\t.space %d\n"%(sz-20))
    L.append(".subsections_via_symbols\n"); open(f"{out}/d{j:03d}.s","w").write("".join(L))
