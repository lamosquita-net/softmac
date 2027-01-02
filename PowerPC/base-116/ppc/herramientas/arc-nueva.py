import subprocess,sys,hashlib,os
ot,nm=sys.argv[1:3]
def fn(f,s):
    n=subprocess.run([nm,'-n',f],capture_output=True,text=True).stdout.split('\n')
    a=[(int(l.split()[0],16),l.split()[2]) for l in n if len(l.split())==3 and l.split()[1] in 'tT']
    i=[k for k,x in enumerate(a) if x[1]==s]
    if not i: return None
    b=a[i[0]][0]; e=next(x[0] for x in a[i[0]+1:] if x[0]>b) if a[i[0]+1:] else 1<<40
    p=subprocess.Popen([ot,'-tV','-p',s,f],stdout=subprocess.PIPE,text=True,stderr=subprocess.DEVNULL); r=[]
    for l in p.stdout:
        w=l.split()
        try: d=int(w[0],16)
        except Exception: continue
        if d>=e: break
        r.append(w[1])
    p.kill(); return r
ref={}
for f in sys.argv[3:]:
    o=[]
    for s in('_release_nuestro','_finalize_nuestro'):
        r=fn(f,s); o.append('%s: %s'%(s, 'no está' if r is None else '%d instr. %s'%(len(r),hashlib.sha256(' '.join(r).encode()).hexdigest()[:10])))
    print(os.path.basename(f),'|',' | '.join(o))
