/* Pruebas del motor con el disco en memoria (GPL 2 o posterior). No toca ningún disco: parte de una imagen vacía.
 *   memoria cortes imagen          corta un «guardar encima» en cada escritura posible y mira qué queda
 *   memoria azar imagen semilla n  operaciones al azar, con tramos en desorden, comparadas con un modelo */
#include <fcntl.h>
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>
#include "flyvol.h"
static char *D; static int64_t T; static long escritas, tope=-1;
static int64_t rd(void*c,void*b,int64_t n,int64_t o){ if(o+n>T) return -1; memcpy(b,D+o,n); return n; }
static int64_t wr(void*c,const void*b,int64_t n,int64_t o){ if(o+n>T) return -1; if(tope>=0 && escritas>=tope) _exit(99); escritas++; memcpy(D+o,b,n); return n; }
static flyvol *abre(int rw){ fv_disk k={0,T,512,rd,wr,0}; flyvol*v=NULL; int e=fv_open_disk(&k,rw,&v); if(e){ printf("no abre: %d\n",e); return NULL; } if(rw && getenv("FV_AGRUPA") && fv_agrupa(v)) return NULL; return v; }
#define NO(x) do { int e_=(x); if(e_){ printf("MAL línea %d: %d\n",__LINE__,e_); exit(1); } } while(0)
static void pon(flyvol*v,const char*n,int c,int t){ uint64_t i; char*b=malloc(t); memset(b,c,t); NO(fv_create(v,FV_ROOT,n,0,&i)); if(fv_write(v,i,0,b,t)!=t) NO(1); free(b); }
struct ve { flyvol*v; int viejo, nuevo, otros, malos; char nom[400]; };
static int mira(void*x,uint64_t ino,const char*n,int dir,uint64_t s){ struct ve*e=x; char*l=e->nom+strlen(e->nom); snprintf(l,e->nom+400-l,"%s\n",n); return 0; }
#define TV 30000
#define TN 50000
static int comprueba(void){      /* 0 si queda entero el viejo o el nuevo */
	flyvol*v=abre(0); if(!v) return 3; struct ve e={.v=v}; int eof; if(fv_readdir(v,FV_ROOT,0,mira,&e,&eof)) return 4; static char b[TN+1];
	for(char*n=strtok(e.nom,"\n");n;n=strtok(NULL,"\n")){ uint64_t i; fv_attr a; if(fv_lookup(v,FV_ROOT,n,&i)||fv_getattr(v,i,&a)){ e.malos++; continue; } int64_t r=fv_read(v,i,0,b,sizeof b); int c=r>0?b[0]:0, ok=1; for(int64_t k=0;k<r;k++) if(b[k]!=c) ok=0;
		if(ok&&c=='V'&&r==TV) e.viejo++; else if(ok&&c=='N'&&r==TN) e.nuevo++; else e.otros++; }
	return e.viejo||e.nuevo ? (e.malos?10:0) : 5; }
static int hijo(int (*f)(void)){ pid_t p=fork(); if(!p) _exit(f()); int s; waitpid(p,&s,0); return WIFEXITED(s)?WEXITSTATUS(s):200+WTERMSIG(s); }
static int guarda(void){ flyvol*v=abre(1); if(!v) return 1; int e=fv_rename(v,FV_ROOT,"temporal",FV_ROOT,"documento",NULL); if(!e) e=fv_close(v); return e; }
static int cortes(void){
	flyvol*v=abre(1); pon(v,"documento",'V',TV); pon(v,"temporal",'N',TN); NO(fv_close(v)); char*b=malloc(T); memcpy(b,D,T); int n, mal=0, raro=0;
	for(n=0;;n++){ memcpy(D,b,T); tope=n; escritas=0; int r=hijo(guarda); tope=-1; if(r!=99){ if(r) mal++; break; } int c=hijo(comprueba); if(c==10) raro++; else if(c){ mal++; printf("corte %d: %d\n",n,c); } }
	int c=hijo(comprueba); printf("cortes: %d puntos, %d pierden datos, %d con un nombre a medias, final %d\n",n,mal,raro,c); return mal||c; }
/* ---- azar ---- */
#define NF 6
#define MX ((3<<20)+8192)
static struct { int hay; uint64_t ino; int64_t t; char*d; } F[NF]; static char nom[NF][16];
static uint32_t S; static uint32_t az(uint32_t n){ S=S*1664525u+1013904223u; return (S>>8)%n; }
static int trz; /* con TRAZA=1 cuenta cada operación */
#define Z(...) do { if(trz) printf(__VA_ARGS__); } while(0)
static void cmpf(flyvol*v,int f){ static char*b; if(!b) b=malloc(MX); fv_attr a; NO(fv_getattr(v,F[f].ino,&a)); if((int64_t)a.size!=F[f].t){ printf("MAL tamaño %d: %lld y era %lld\n",f,(long long)a.size,(long long)F[f].t); exit(1); }
	int64_t r=fv_read(v,F[f].ino,0,b,MX); if(r!=F[f].t||memcmp(b,F[f].d,r)){ int64_t k=0; while(k<r&&b[k]==F[f].d[k]) k++; printf("MAL contenido %d en %lld de %lld (leído %lld)\n",f,(long long)k,(long long)F[f].t,(long long)r); exit(1); } }
static void tramos(flyvol*v,int f){      /* como macOS: páginas enteras, varios trozos en vuelo, terminan en desorden */
	int64_t o=az(4)?F[f].t:az(MX/2), l=1+az(600000); if(o+l>MX) l=MX-o; if(l<=0) return; for(int64_t k=0;k<l;k++) F[f].d[o+k]=az(255)+1; if(o+l>F[f].t) F[f].t=o+l;
	Z("%d tramos %lld+%lld\n",f,(long long)o,(long long)l);
	int64_t p=o&~4095LL, fin=o+l, ini=p; struct { int64_t a,b; } q[64]; int n=0; fv_extent e[4]; static struct { int64_t f,l,n; } x[4096]; int nx=0, m;
	#define PAGINAS(F_,L_,N_) do { int64_t z=N_, u=F[f].t-(L_); if(u<0) u=0; if(u>z) u=z; memcpy(D+(F_),F[f].d+(L_),u); memset(D+(F_)+u,0,z-u); } while(0)
	/* A veces la primera página ya la tenía macOS de antes: la escribe SIN preguntar, y pregunta solo por las siguientes. */
	int vieja=p<o && az(2) && !fv_extents(v,F[f].ino,p,4096,e,4,&m) && m==1 && e[0].physical>=0 && e[0].length==4096; if(vieja){ PAGINAS(e[0].physical,p,4096); p+=4096; if(p>=fin){ NO(fv_finw(v,F[f].ino,ini,fin-ini,1,0)); return; } }
	while(p<fin&&n<64){ int64_t t=(1+az(40))*4096; if(n==63||p+t>fin) t=fin-p; q[n].a=p; q[n++].b=p+t; p+=t; }
	for(int i=0;i<n;i++) for(int64_t a=q[i].a;a<q[i].b;){ NO(fv_mapw(v,F[f].ino,a,q[i].b-a,e,4,&m,a==q[i].a)); if(!m) NO(77); for(int j=0;j<m;j++){ if(e[j].physical<0) NO(78); if(az(2)) PAGINAS(e[j].physical,e[j].logical,e[j].length); else { x[nx].f=e[j].physical; x[nx].l=e[j].logical; x[nx++].n=e[j].length; } a=e[j].logical+e[j].length; } }
	while(nx){ nx--; PAGINAS(x[nx].f,x[nx].l,x[nx].n); }      /* y otras, con retraso */
	if(vieja) q[0].a=ini; while(n){ int i=az(n); NO(fv_finw(v,F[f].ino,q[i].a,q[i].b-q[i].a,1,1)); q[i]=q[--n]; } }
static int azar(int s,int n,int vuelca){
	trz=getenv("TRAZA")!=NULL; S=s; flyvol*v=abre(1); if(!v) return 1; for(int f=0;f<NF;f++){ F[f].d=calloc(1,MX); sprintf(nom[f],"f%d",f); } static char b[70000];
	for(int k=0;k<n;k++){ int f=az(NF), q=az(12); if(!F[f].hay){ NO(fv_create(v,FV_ROOT,nom[f],0,&F[f].ino)); F[f].hay=1; F[f].t=0; memset(F[f].d,0,MX); }
		if(q<5) tramos(v,f);
		else if(q==5){ int64_t o=az((uint32_t)F[f].t+5000), l=1+az(sizeof b-1); if(o+l>MX) l=MX-o; if(l<=0) continue; Z("%d write %lld+%lld (era %lld)\n",f,(long long)o,(long long)l,(long long)F[f].t); for(int i=0;i<l;i++) b[i]=az(256); if(fv_write(v,F[f].ino,o,b,l)!=l) NO(79); memcpy(F[f].d+o,b,l); if(o+l>F[f].t) F[f].t=o+l; }
		else if(q==6||q==7){ int64_t t=az(3)?az(MX):az(9000); Z("%d truncate %lld -> %lld\n",f,(long long)F[f].t,(long long)t); NO(fv_truncate(v,F[f].ino,t)); if(t<F[f].t) memset(F[f].d+t,0,F[f].t-t); F[f].t=t; }
		else if(q==8){ Z("%d borra\n",f); NO(fv_remove(v,FV_ROOT,nom[f])); F[f].hay=0; }
		else if(q==9){ int g=az(NF); if(g!=f){ Z("%d sobre %d\n",f,g); NO(fv_rename(v,FV_ROOT,nom[f],FV_ROOT,nom[g],NULL)); char*d=F[g].d; F[g]=F[f]; F[f].d=d; F[f].hay=0; } }
		else if(q==10){ Z("sync\n"); NO(fv_sync(v)); } else if(!az(3)){ Z("cierra y abre\n"); NO(fv_close(v)); v=abre(1); if(!v) return 1; for(int g=0;g<NF;g++) if(F[g].hay){ uint64_t i; NO(fv_lookup(v,FV_ROOT,nom[g],&i)); if(i!=F[g].ino) NO(80); } }
		if(trz) for(int g=0;g<NF;g++) if(F[g].hay) cmpf(v,g);
		f=az(NF); if(F[f].hay) cmpf(v,f); }
	fv_info i,j; for(int f=0;f<NF;f++) if(F[f].hay) cmpf(v,f); NO(fv_close(v)); v=abre(1); fv_statfs(v,&i); if(vuelca){ NO(fv_close(v)); printf("azar %d: %d operaciones bien\n",s,n); return 0; } for(int f=0;f<NF;f++) if(F[f].hay){ cmpf(v,f); NO(fv_remove(v,FV_ROOT,nom[f])); } fv_statfs(v,&j); NO(fv_close(v));
	printf("azar %d: %d operaciones bien; libres %llu y, tras borrar todo, %llu\n",s,n,i.bfree,j.bfree); return 0; }
/* llenar el disco por tramos: tiene que decir «no hay sitio», dejarlo sano y sin marca, y devolverlo todo al borrar */
static int lleno(void){ flyvol*v=abre(1); uint64_t i; fv_info a,b; fv_extent e[32]; int m,r=0; int64_t o=0; pon(v,"antes",'A',5000); fv_statfs(v,&a); NO(fv_create(v,FV_ROOT,"lleno",0,&i));
	while(!(r=fv_mapw(v,i,o,1<<20,e,32,&m,1))){ if(!m) NO(77); int64_t n=0; for(int k=0;k<m;k++) n+=e[k].length; NO(fv_finw(v,i,o,n,1,1)); o+=n; }
	fv_statfs(v,&b); printf("llenar: error %d (28 es «no hay sitio») a los %lld KB, libres %llu bloques\n",r,(long long)o>>10,b.bfree); int q=fv_remove(v,FV_ROOT,"lleno"); fv_statfs(v,&b); int z=fv_close(v); v=abre(1); printf("borrar %d, cerrar %d, vuelve a abrir para escribir: %s, libres %llu de %llu\n",q,z,v?"sí":"NO",b.bfree,a.bfree); return r!=ENOSPC||q||z||!v||b.bfree<a.bfree; }
/* la marca de sucio: puesta mientras se trabaja, quitada en reposo y al terminar */
static int marca(void){ fv_info i; flyvol*v=abre(1),*w; pon(v,"m",'M',9000); NO(fv_sync(v)); w=abre(0); fv_statfs(w,&i); int a=i.dirty; sleep(7); NO(fv_sync(v)); w=abre(0); fv_statfs(w,&i); int b=i.dirty; uint64_t k; NO(fv_create(v,FV_ROOT,"n",0,&k)); NO(fv_sync(v)); w=abre(0); fv_statfs(w,&i); int c=i.dirty; NO(fv_reposo(v)); w=abre(0); fv_statfs(w,&i); int d=i.dirty;
	printf("marca: trabajando %d, en reposo %d, otra vez trabajando %d, al expulsar %d -> %s\n",!!a,!!b,!!c,!!d,a&&!b&&c&&!d?"BIEN":"MAL"); return !(a&&!b&&c&&!d); }
int main(int c,char**a){ if(c<3) return 2; int f=open(a[2],O_RDONLY); struct stat s; if(f<0||fstat(f,&s)) return 2; T=s.st_size; D=mmap(NULL,T,PROT_READ|PROT_WRITE,MAP_SHARED|MAP_ANON,-1,0); { int64_t h=0,r; while(h<T&&(r=read(f,D+h,T-h))>0) h+=r; } close(f);
	int r=!strcmp(a[1],"cortes")?cortes():!strcmp(a[1],"lleno")?lleno():!strcmp(a[1],"marca")?marca():azar(atoi(a[3]),atoi(a[4]),c>5); if(c>5){ f=open(a[5],O_RDWR|O_CREAT|O_TRUNC,0600); write(f,D,T); close(f); } return r; }
