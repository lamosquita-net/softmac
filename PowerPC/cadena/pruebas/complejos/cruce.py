# Escribe en la carpeta $1 lado.c (se compila con GCC y con clang, -DL=...) y principal.c: cada compilador llama al otro con complejos de
# cada tipo, con otros argumentos delante y detrás, con resultado y con argumentos variables.
import sys
TIPOS=[("char","char"),("short","short"),("int","int"),("llong","long long"),("float","float"),("double","double"),("ldouble","long double")]
DELANTE=["","i","iii","iiiii","iiiiii","iiiiiii","iiiiiiii","iiiiiiiiii","d","fi","id","dddd","l","il","d"*14]
CT={"i":"int","d":"double","f":"float","l":"long long"}
lado=["#include <stdarg.h>","#define C2(a,b) a##_##b","#define C1(a,b) C2(a,b)","#define C(a) C1(a,L)"]; pr=["#include <stdio.h>","int mal, casos;"]; pasos={}
for n,t in TIPOS:
    T=t+" _Complex"
    for i,d in enumerate(DELANTE):
        for var in (0,1) if d and d[0]!="f" else (0,):
            k=f"{n}_{i}_{var}"; ar="".join(f"{CT[c]} a{j}, " for j,c in enumerate(d)); tip="".join(CT[c]+", " for c in d)
            suma="+".join(f"{j+1}*(a{j}=={j+2})" for j in range(len(d))) or "0"; total=len(d)*(len(d)+1)//2; val="".join(f"{j+2}, " for j in range(len(d)))
            if var:
                firma=f"{CT[d[0]]} a0, ..."; tipo=f"{CT[d[0]]}, ..."
                cuerpo="va_list p; va_start(p,a0); "+"".join(f"{'double' if c=='f' else CT[c]} a{j}=va_arg(p,{'double' if c=='f' else CT[c]}); " for j,c in enumerate(d) if j)+f"{T} z=va_arg(p,{T}); int f=va_arg(p,int); va_end(p);"
                val="".join(f"({CT[c]}){j+2}, " for j,c in enumerate(d))
            else: firma=f"{ar}{T} z, int f"; tipo=f"{tip}{T}, int"; cuerpo=""
            lado.append(f"{T} C(eco_{k})({firma}) {{ {cuerpo} {T} r; __real__ r = __imag__ z + (f==77); __imag__ r = __real__ z + (({suma})=={total}); return r; }}")
            lado.append(f"int C(llama_{k})({T} (*e)({tipo})) {{ volatile {t} a=23,b=41; {T} z; __real__ z=a; __imag__ z=b; z=e({val}z, 77); return __real__ z!=42 || __imag__ z!=24; }}")
            for x in("gcc","clang"): pr.append(f"{T} eco_{k}_{x}({tipo}); int llama_{k}_{x}({T} (*)({tipo}));")
            pasos.setdefault(n,[]).append((k,d,var))
pr.append("#define P(a,b) { int m=llama_##a(eco_##b); casos++; x+=m; mal+=m; if(m) printf(\"  MAL %s -> %s\\n\", #a, #b); }"); pr.append("int main(void) { int x;")
for a,b in(("gcc","gcc"),("clang","clang"),("gcc","clang"),("clang","gcc")):
    for n,_ in TIPOS:
        pr.append("x=0; "+" ".join(f"P({k}_{a},{k}_{b})" for k,_,_ in pasos[n])+f' printf("%-5s llama a %-5s  %-8s %s\\n","{a}","{b}","{n}", x ? "MAL" : "bien");')
pr.append('printf("%s: %d casos, %d mal\\n", mal ? "MAL" : "BIEN", casos, mal); return !!mal; }')
open(sys.argv[1]+"/lado.c","w").write("\n".join(lado)+"\n"); open(sys.argv[1]+"/principal.c","w").write("\n".join(pr)+"\n")
