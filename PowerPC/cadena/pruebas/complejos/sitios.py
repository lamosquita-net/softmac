# Dónde pone cada compilador los números complejos, byte a byte, sin ejecutar nada. Uso:
#   sitios.py genera > sitios.c                escribe las funciones
#   sitios.py compara gcc.s clang.s            sigue cada byte por los dos ensambladores y compara. Sale con 1 si algo no coincide
# Cada caso lleva otros argumentos delante (hasta acabar los registros) y un entero detrás, que también tiene que caer en su sitio.
import sys,re
TIPOS=[("char","char"),("short","short"),("int","int"),("llong","long long"),("float","float"),("double","double"),("ldouble","long double")]
DELANTE=[""]+["i"*n for n in range(1,11)]+["d","f","dd","id","dddd","dddddddddddddd","fi","l","il","C"]
CT={"i":"int","d":"double","f":"float","l":"long long","C":"float _Complex"}
def genera():
    print("int s; float _Complex cf;")
    for n,t in TIPOS:
        for k,T in (("",t+" _Complex"),("_st","struct st_"+n)):
            n2=n+k
            if k: print(f"struct st_{n} {{ {t} _Complex c; }};")
            print(f"{T} g_{n2};")
            for i,d in enumerate(DELANTE):
                pre="".join(f"{CT[c]} a{j}, " for j,c in enumerate(d)); val="".join("cf, " if c=="C" else "1, " for c in d)
                print(f"void recibe_{n2}_{i}({pre}{T} z, int f) {{ g_{n2} = z; s = f; }}")
                print(f"void fuera_{n2}_{i}({pre}{T} z, int f); void llama_{n2}_{i}(void) {{ fuera_{n2}_{i}({val}g_{n2}, s); }}")
                if d: print(f"void varios_{n2}_{i}({CT[d[0]] if d[0]!='f' else 'double'} a, ...); void variable_{n2}_{i}(void) {{ varios_{n2}_{i}({val}g_{n2}, s); }}")
            print(f"{T} da_{n2}(void) {{ return g_{n2}; }} {T} otra_{n2}(void); void toma_{n2}(void) {{ g_{n2} = otra_{n2}(); }}")
NADA=("?",)*4
class Maquina:
    def __init__(m,nombre):
        m.r={i:tuple(f"r{i}.{b}" for b in range(4)) for i in range(32)}; m.r[1]=("A","pila",0)
        m.f={i:tuple(f"f{i}.{b}" for b in range(8)) for i in range(32)}; m.mem={}; m.nombre=nombre
    def lee(m,dir,n):
        s,o=dir
        def b(k):
            if (s,k) in m.mem: return m.mem[s,k]
            return ("?" if k<0 else f"pila.{k}") if s=="pila" else f"{s}+{k}"
        return tuple(b(o+i) for i in range(n))
    def guarda(m,dir,v):
        for i,x in enumerate(v): m.mem[dir[0],dir[1]+i]=x
def num(x): return int(x,0)
def sigue(nombre,lineas):
    m=Maquina(nombre); R=lambda x:int(x[1:])
    def dire(a):
        k=re.fullmatch(r"(.*)\((r\d+|0)\)",a); d,b=k.group(1),k.group(2); v=m.r[R(b)] if b!="0" else ("A","",0)
        l=re.fullmatch(r"lo16\((\w+)([+-]\d+)?\)([+-]\d+)?",d)
        if l:
            assert v[:2]==("H",l.group(1)),(nombre,a,v); return (l.group(1),int(l.group(2) or 0)+int(l.group(3) or 0))
        if re.fullmatch(r"r\d+\.0",v[0]): v=("A","por_"+v[0][:-2],0)           # dirección recibida: la del resultado, cuando va por memoria
        assert v[0]=="A",(nombre,a,v); return (v[1],v[2]+num(d or "0"))
    carga={"lwz":4,"lhz":2,"lha":2,"lbz":1}; mete={"stw":4,"sth":2,"stb":1}
    for l in lineas:
        l=l.split(";")[0].strip()
        if not l or l.endswith(":") or l[0]==".": continue
        p=l.split(None,1); op=p[0]; a=[x.strip() for x in re.split(r",(?![^()]*\))",p[1])] if len(p)>1 else []
        act=op.rstrip("u") if op in("lwzu","stwu","lhau","lhzu","lbzu","sthu","stbu","lfdu","lfsu","stfdu","stfsu") else op
        if act in carga or act in mete or act in("lfd","lfs","stfd","stfs"):
            d=dire(a[1]); x=R(a[0])
            if act in carga: n=carga[act]; m.r[x]=("?",)*(4-n)+m.lee(d,n)
            elif act in mete: v=m.r[x]; m.guarda(d,(v if v[0] not in("A","H") else NADA)[4-mete[act]:])
            elif act=="lfd": m.f[x]=m.lee(d,8)
            elif act=="lfs": m.f[x]=("s",)+m.lee(d,4)
            elif act=="stfd": m.guarda(d,m.f[x] if m.f[x][0]!="s" else ("?",)*8)
            else: v=m.f[x]; m.guarda(d,v[1:] if v[0]=="s" else tuple(v[:4]))   # un float recibido: se nombran sus 4 primeros bytes
            if op!=act: b=R(re.search(r"\((r\d+)\)",a[1]).group(1)); m.r[b]=("A",)+d
        elif op=="lis" and a[1].startswith("ha16"): m.r[R(a[0])]=("H",re.match(r"ha16\((\w+)",a[1]).group(1),0)
        elif op in("lis","li"): m.r[R(a[0])]=NADA
        elif op=="la": m.r[R(a[0])]=("A",)+dire(a[1])
        elif op=="addi" and a[2].startswith("lo16"): m.r[R(a[0])]=("A",)+dire(f"{a[2]}({a[1]})")
        elif op=="addi": v=m.r[R(a[1])]; m.r[R(a[0])]=("A",v[1],v[2]+num(a[2])) if v[0]=="A" else NADA
        elif op=="mr": m.r[R(a[0])]=m.r[R(a[1])]
        elif op=="fmr": m.f[R(a[0])]=m.f[R(a[1])]
        elif op in("srwi","slwi") and int(a[2])%8==0:
            k=int(a[2])//8; v=m.r[R(a[1])]; m.r[R(a[0])]=("0",)*k+v[:4-k] if op=="srwi" else v[k:]+("0",)*k
        elif op in("rlwinm","rlwimi") and int(a[2])%8==0:
            k=int(a[2])//8; v=m.r[R(a[1])]; v=v[k:]+v[:k]; i,f=(eval(x,{}) for x in a[3:5]); viejo=m.r[R(a[0])] if op=="rlwimi" else ("0",)*4
            assert i%8==0 and f%8==7,(nombre,l); m.r[R(a[0])]=tuple(v[j] if i//8<=j<=f//8 else viejo[j] for j in range(4))
        elif op in("extsh","extsb"): n=2 if op=="extsh" else 1; m.r[R(a[0])]=("?",)*(4-n)+m.r[R(a[1])][4-n:]
        elif op in("mflr","mtlr","nop","vxor"): 
            if op=="mflr": m.r[R(a[0])]=NADA
        elif op in("bl","b") and a[0].startswith(("saveGPR","restGPR")): pass   # rutinas de GCC para guardar registros: no tocan los argumentos
        elif op=="bl" or op=="b":
            sitio={}
            for i in range(3,11):
                if m.r[i][0] not in("A","H"):
                    for j,x in enumerate(m.r[i]): sitio[f"r{i}.{j}"]=x
            for i in range(1,14):
                for j,x in enumerate(m.f[i]): sitio[f"f{i}.{j}"]=x
            sp=m.r[1][2]
            for (s,k),x in m.mem.items():
                if s=="pila" and k>=sp+56: sitio[f"pila.{k-sp}"]=x   # las ocho primeras palabras son las de r3-r10
            yield "llama",sitio,m
            if op=="b": return
            for i in range(3,13): m.r[i]=tuple(f"r{i}.{b}" for b in range(4))
            for i in range(14): m.f[i]=tuple(f"f{i}.{b}" for b in range(8))
        elif op=="blr":
            yield "vuelve",{**{f"r{i}.{j}":x for i in range(3,11) if m.r[i][0] not in("A","H") for j,x in enumerate(m.r[i])},**{f"f{i}.{j}":x for i in range(1,5) for j,x in enumerate(m.f[i])}},m; return
        else: sys.exit(f"{nombre}: no sé seguir «{l}»")
def funciones(f):
    act=None; d={}
    for l in open(f):
        k=re.match(r"_(\w+):",l)
        if k: act=k.group(1); d[act]=[]
        elif act: d[act].append(l)
    return d
def resumen(nombre,lineas):
    de=lambda x: x.startswith(("_g_","_s+"))
    r={}
    for clase,sitio,m in sigue(nombre,lineas):
        if clase=="llama" or nombre.startswith("da_"): 
            for k,x in sitio.items():
                if de(x): r.setdefault(x,set()).add(k)                       # byte de la variable -> dónde va (o dónde ha quedado de paso)
        if clase=="vuelve":
            for (s,k),x in m.mem.items():
                if s.startswith(("_g_","_s")) and x!="?": r[f"guarda {s}+{k}"]={x}      # byte de la variable <- de dónde viene
                if s.startswith("por_") and de(x): r.setdefault(x,set()).add(f"{s}+{k}")
    return r
def compara(a,b):
    A,B=funciones(a),funciones(b); mal=0; n=0; por={}
    for f in A:
        if not re.match(r"(recibe|llama|variable|da|toma)_",f): continue
        n+=1; x,y=resumen(f,A[f]),resumen(f,B[f]); t=re.match(r"[a-z]+_([a-z]+(_st)?)",f).group(1)
        if not f.startswith("toma_") or not t.endswith("_st"): assert x,f
        c=por.setdefault(t,[0,0]); c[0]+=1
        if x.keys()!=y.keys() or any(not x[k]&y[k] for k in x):
            mal+=1; c[1]+=1
            if "-v" in sys.argv: print("DISTINTO",f,*[f"\n  {k}: GCC {x.get(k)}, clang {y.get(k)}" for k in sorted({*x,*y}) if x.get(k)!=y.get(k)][:8])
    for t,(c,m) in por.items(): print(f"{t:<12} {c} funciones, {m} distintas")
    print(f"{'MAL' if mal else 'BIEN'}: {n} funciones, {mal} distintas"); return mal>0 or n<400
if sys.argv[1]=="genera": genera()
else: sys.exit(compara(*sys.argv[2:4]))
