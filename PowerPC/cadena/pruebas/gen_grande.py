# Prueba 3: genera el código grande que se EJECUTA en el G5. gen_grande.py carpeta funciones ficheros bytes_por_funcion
# Las impares son hojas que mezclan su constante en r3; las pares llaman a tres hojas al azar. Un main recorre todas las
# pares y compara el total con el que calcula este guion, así que se ejecutan todos los saltos y todos los puentes.
import sys,random
out,n,k,sz=sys.argv[1],*map(int,sys.argv[2:5]); random.seed(970); per=n//k; n=per*k; M=0xffffffff
K=lambda i:(i*2654435761+12345)&M
tot=1
for j in range(k):
    L=[".machine ppc\n.text\n"]
    for i in range(j*per,(j+1)*per):
        L.append(".align 2\n.globl _f%d\n_f%d:\n"%(i,i))
        if i&1:
            c=K(i); L.append("\trotlwi r3,r3,1\n\txoris r3,r3,%d\n\txori r3,r3,%d\n\tblr\n\t.space %d\n"%(c>>16,c&65535,sz-16))
        else:
            t=[random.randrange(n//2)*2+1 for _ in range(3)]
            L.append("\tmflr r0\n\tstw r0,8(r1)\n\tstwu r1,-64(r1)\n"+"".join("\tbl _f%d\n"%x for x in t)+"\taddi r1,r1,64\n\tlwz r0,8(r1)\n\tmtlr r0\n\tblr\n\t.space %d\n"%(sz-40))
            for x in t: tot=(((tot<<1)|(tot>>31))&M)^K(x)
    L.append(".data\n.align 2\n"); 
    L.append(".globl _tabla%d\n_tabla%d:\n"%(j,j)+"".join("\t.long _f%d\n"%i for i in range(j*per,(j+1)*per) if not i&1)+"\t.long 0\n")
    L.append(".subsections_via_symbols\n"); open(f"{out}/g{j:03d}.s","w").write("".join(L))
with open(f"{out}/tablas.cc","w") as f:
    f.write('typedef unsigned (*Fn)(unsigned);\nextern "C" {\n'+"".join("extern Fn tabla%d[];\n"%j for j in range(k))+"}\n")
    f.write("extern Fn *const tablas[]={"+",".join("tabla%d"%j for j in range(k))+",0};\nextern const unsigned esperado=%uu, llamadas=%du;\n"%(tot,(n//2)*3))
    f.write('extern "C" unsigned f1(unsigned); extern "C" unsigned f%d(unsigned);\nextern Fn const lejana=f%d;\n'%(n-1,n-1))
