import re,glob,sys,collections
T=collections.defaultdict(lambda: collections.defaultdict(list)); O=[]; D=("be","antes","sin970","970")
for d in D:
    for p in("medir","medir-typed-arrays","conversion","motor-extra"):
        for f in sorted(glob.glob(sys.argv[1]+"/%s-%s-[123].txt"%(p,d))):
            for l in open(f,errors="replace"):
                m=re.match(r"(.+?):\s+([\d.]+) ?(ms|ns)?",l)
                if m:
                    k=(p,m[1]); T[k][d].append(float(m[2])); k in O or O.append(k)
for k in O: print("%-19s %-44s"%k," ".join("%s %s |"%(d,"/".join("%g"%x for x in T[k][d])) for d in D if T[k][d]))
