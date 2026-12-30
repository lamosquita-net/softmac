# Genera un fichero .s por bloque: N funciones separadas por relleno, cada una llama a varias lejanas.
import sys
out,n,mb=sys.argv[1],int(sys.argv[2]),int(sys.argv[3])
for i in range(n):
    t=sorted({0,n-1,n//2,(i+n//2)%n,(i*7+3)%n}-{i})
    with open(f"{out}/b{i:03d}.s","w") as f:
        f.write(".machine ppc\n.text\n.align 2\n.globl _f%d\n_f%d:\n"%(i,i))
        for x in t: f.write("\tbl _f%d\n"%x)
        f.write("\tblr\n\t.space %d\n"%(mb*1048576))
        if i==0: f.write(".globl start\nstart:\n\tbl _f%d\n\tblr\n"%(n-1))
        f.write(".subsections_via_symbols\n")
