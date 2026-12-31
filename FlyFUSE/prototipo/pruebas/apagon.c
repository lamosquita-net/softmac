/* Apagones a mitad de faena (GPL 2 o posterior). Disco en memoria: no toca la imagen.
 * DESORDEN=1: de lo escrito desde la última barrera llega solo una parte, al azar. JUEZ=fichero (ext): e2fsck repasa la imagen tras cada corte.
 * apagon imagen semilla cortes [libreMB]   Deja NV ficheros guardados y el disco casi lleno; crea, borra, renombra y escribe otros,
 * y corta en un punto al azar. Lo que ya estaba guardado y no se tocó tiene que seguir igual; lo borrado, si aún se ve, con lo suyo. */
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>
#include <pthread.h>
#include "flyvol.h"
static char *D; static int64_t T; static volatile long esc_, tope=-1;
/* 0: entera; 1: nada; 2: es justo la que se corta, y queda escrito solo un trozo */
static int fuera(void){ long e=__sync_fetch_and_add(&esc_,1); return tope<0||e<tope?0:e==tope?2:1; }
static int64_t trozo(int f,int64_t n){ return f==0?n:f==1?0:n<=512?0:(random()%(n/512))*512; }
static int64_t rd(void*c,void*b,int64_t n,int64_t o){ if(o+n>T) return -1; memcpy(b,D+o,n); return n; }
static char *D2; /* lo que ve el motor, que tras el corte no se entera de nada */
static int64_t rd2(void*c,void*b,int64_t n,int64_t o){ if(o+n>T) return -1; memcpy(b,D2+o,n); return n; }
/* Con DESORDEN, lo escrito desde la última barrera espera en una lista; al cortar, cada trozo llega o no. */
static int des; static struct pe { struct pe*s; int64_t o,n; char*b; } *P0,**PU=&P0; static pthread_mutex_t pm=PTHREAD_MUTEX_INITIALIZER; static int cortado;
static void lleva(int azar_){ for(struct pe*p=P0,*q;p;p=q){ q=p->s; if(!azar_||random()%2) memcpy(D+p->o,p->b,p->n); free(p->b); free(p); } P0=NULL; PU=&P0; }
static void esc1(const void*b,int64_t n,int64_t o){ int f=fuera(); if(!des){ memcpy(D+o,b,trozo(f,n)); return; } pthread_mutex_lock(&pm); if(f&&!cortado){ cortado=1; lleva(1); } if(!f&&!cortado){ struct pe*p=malloc(sizeof *p); p->s=NULL; p->o=o; p->n=n; p->b=malloc(n); memcpy(p->b,b,n); *PU=p; PU=&p->s; } pthread_mutex_unlock(&pm); }
static int barr(void*c){ if(des){ pthread_mutex_lock(&pm); if(!cortado) lleva(0); pthread_mutex_unlock(&pm); } return 0; }
static int64_t wr(void*c,const void*b,int64_t n,int64_t o){ if(o+n>T) return -1; esc1(b,n,o); memcpy(D2+o,b,n); return n; }
static unsigned S; static unsigned az(unsigned n){ S=S*1664525u+1013904223u; return (S>>8)%n; }
#define NO(x) do { int e_=(x); if(e_){ printf("MAL línea %d: %d\n",__LINE__,e_); fflush(stdout); _exit(1); } } while(0)
#define NV 300
static int tam(int i){ return 1+(i*7919)%30000; }
static int cara(int i){ return 1+i%250; }
static flyvol *abre(int rw,int dos){ fv_disk k={0,T,512,dos?rd2:rd,wr,barr}; flyvol*v=NULL; int e=fv_open_disk(&k,rw,&v); if(e) return NULL; if(rw&&getenv("FV_AGRUPA")) NO(fv_agrupa(v)); return v; }
/* escribe como macOS: por tramos, directo al disco */
static void datos(flyvol*v,uint64_t i,int c,int t){ fv_extent e[32]; int m; for(int o=0;o<t;){ int l=t-o; NO(fv_mapw(v,i,o,l,e,32,&m,1)); int h=0; for(int k=0;k<m;k++){ { char*q=malloc(e[k].length); memset(q,c,e[k].length); esc1(q,e[k].length,e[k].physical); free(q); } memset(D2+e[k].physical,c,e[k].length); h+=e[k].length; } if(h>l) h=l; NO(fv_finw(v,i,o,h,1,1)); o+=h; } }
static void crea(flyvol*v,uint64_t d,const char*n,int c,int t){ uint64_t i; NO(fv_create(v,d,n,0,&i)); datos(v,i,c,t); fv_asienta(v,i); }
static char est[NV]; /* 0 intacto, 1 borrado, 2 renombrado, 3 sustituido */
static long obra(int s){ S=s*7717+3; flyvol*v=abre(1,1); if(!v) NO(9); uint64_t d,d2; char a[64],b[64]; NO(fv_lookup(v,FV_ROOT,"d",&d)); NO(fv_create(v,FV_ROOT,"d2",1,&d2)); fv_info f;
	for(int k=0;k<260;k++){ int q=az(10), i=az(NV); sprintf(a,"guardado con nombre %03d",i); fv_statfs(v,&f); int hay=f.bfree*f.bsize>400000;
		if(q<4||!hay){ if(!est[i]){ est[i]=1; NO(fv_remove(v,d,a)); } }
		else if(q<7){ sprintf(b,"nuevo %d",k); crea(v,az(3)?d:d2,b,251,1+az(60000)); }
		else if(q==7&&!est[i]){ est[i]=2; sprintf(b,"otro nombre %03d",i); NO(fv_rename(v,d,a,az(2)?d:d2,b,NULL)); }
		else if(q==8&&!est[i]){ est[i]=3; sprintf(b,"tmp%d",k); crea(v,d,b,252,40000); NO(fv_rename(v,d,b,d,a,NULL)); }
		else if(az(8)==0) NO(fv_sync(v)); if(az(20)==0) usleep(1000); }
	NO(fv_close(v)); return esc_; }
struct ve { flyvol*v; int visto[NV], mal, raros, n; };
static int mira(void*x,uint64_t ino,const char*n,int dir,uint64_t s){ struct ve*e=x; static char b[70000]; int i=-1, g=!strncmp(n,"guardado",8), o=!strncmp(n,"otro",4); if(dir) return 0; e->n++; if(g) i=atoi(n+20); else if(o) i=atoi(n+12);
	flyvol*v=e->v; int64_t r=fv_read(v,ino,0,b,sizeof b); int c=r>0?(unsigned char)b[0]:0; for(int64_t k=0;k<r;k++) if((unsigned char)b[k]!=c){ c=-1; break; }
	if(i>=0){ int bien=r==tam(i)&&c==cara(i), nuevo=g&&est[i]==3&&r==40000&&c==252; if(bien||nuevo) e->visto[i]=1; else { if(est[i]==1) e->raros++; else { e->mal++; if(e->mal<3) printf("   «%s» (estado %d) leído %lld con %d\n",n,est[i],(long long)r,c); } e->visto[i]=1; } }
	return 0; }
static struct { uint64_t i; char n[80]; int d; } L[4000]; static int nL;
static int junta(void*x,uint64_t ino,const char*n,int dir,uint64_t s){ if(nL<4000){ L[nL].i=ino; L[nL].d=dir; strlcpy(L[nL++].n,n,80); } return 0; }
static int repara(void){ fv_disk k={0,T,512,rd,wr,barr}; int h=0; tope=-1; des=0; int e=fv_recupera(&k,&h); if(e){ printf("   reparar: %d\n",e); return 30; } if(!h) return 0; e=fv_recupera(&k,&h); if(e||h){ printf("   segunda vez: %d %d\n",e,h); return 31; } return 0; }
/* REPARA=1 (NTFS): antes de mirar, se aplica el diario al disco */
static int revisa(void){ if(getenv("GUARDA")&&tope>=0){ char x[999]; snprintf(x,999,"%s-%ld.img",getenv("GUARDA"),tope); int f=open(x,O_RDWR|O_CREAT|O_TRUNC,0600); for(int64_t k=0,r;k<T&&(r=write(f,D+k,T-k))>0;) k+=r; close(f); } if(getenv("REPARA")){ int e=repara(); if(e) return e; } flyvol*v=abre(0,0); if(!v) return 2; static struct ve e; e.v=v; uint64_t d,d2; int eof, r=0; const char*c[2]={"d","d2"};
	for(int k=0;k<2;k++){ if(fv_lookup(v,FV_ROOT,c[k],&d)){ if(!k) return 3; continue; } nL=0; if(fv_readdir(v,d,0,junta,NULL,&eof)) return k?6:3; int m=nL; for(int j=0;j<m;j++) mira(&e,L[j].i,L[j].n,L[j].d,0); }
	int faltan=0, falt2=0; for(int i=0;i<NV;i++) if(!e.visto[i]){ if(est[i]==0||est[i]==3) faltan++; else if(est[i]==2) falt2++; } if(faltan||falt2||e.mal) printf("   faltan %d sin tocar, %d renombrados; %d con contenido malo\n",faltan,falt2,e.mal); fflush(stdout);
	return faltan||e.mal?4:falt2?7:e.raros?5:0; }
/* La misma imagen cortada: 1) la arregla e2fsck solo con el diario; 2) la abre FlyFUSE para escribir y la cierra. Las dos tienen que quedar perfectas. */
static int ver(const char*f,int lee){ int h=open(f,O_RDWR|O_CREAT,0600); if(lee){ for(int64_t k=0,r;k<T&&(r=read(h,D+k,T-k))>0;) k+=r; } else for(int64_t k=0,r;k<T&&(r=write(h,D+k,T-k))>0;) k+=r; close(h); return 0; }
static int juez(const char*f){ char o[900]; char*c0=malloc(T); memcpy(c0,D,T); int r=0; ver(f,0); snprintf(o,900,"/usr/local/sbin/e2fsck -fy -E journal_only %s >%s.txt 2>&1; /usr/local/sbin/e2fsck -fn %s >>%s.txt 2>&1",f,f,f,f); if(system(o)){ r=20; goto f; } ver(f,1); if((r=revisa())&&r!=5){ r=21; goto f; }
	memcpy(D,c0,T); memcpy(D2,c0,T); des=0; flyvol*v=abre(1,1); if(!v){ r=22; goto f; } if(fv_close(v)){ r=23; goto f; } ver(f,0); snprintf(o,900,"/usr/local/sbin/e2fsck -fn %s >%s.txt 2>&1",f,f); r=system(o)?24:0;
f:	memcpy(D,c0,T); free(c0); if(r==20||r==24){ snprintf(o,900,"head -12 %s.txt",f); fflush(stdout); system(o); } return r==5?0:r; }
int main(int c,char**a){ des=getenv("DESORDEN")!=NULL; if(c<4) return 2; int f=open(a[1],O_RDONLY); struct stat s; fstat(f,&s); T=s.st_size; D=mmap(NULL,T,PROT_READ|PROT_WRITE,MAP_PRIVATE,f,0); D2=mmap(NULL,T,PROT_READ|PROT_WRITE,MAP_PRIVATE,f,0); int sem=atoi(a[2]), n=atoi(a[3]); int64_t deja=(c>4?atoi(a[4]):6)*1048576LL;
	flyvol*v=abre(1,1); uint64_t d,g; char x[64]; NO(fv_create(v,FV_ROOT,"d",1,&d)); for(int i=0;i<NV;i++){ sprintf(x,"guardado con nombre %03d",i); crea(v,d,x,cara(i),tam(i)); }
	fv_info q; fv_statfs(v,&q); NO(fv_create(v,FV_ROOT,"relleno",0,&g)); NO(fv_alloc(v,g,(int64_t)(q.bfree*q.bsize)-deja)); NO(fv_close(v)); barr(0); fflush(stdout);
	int p[2]; pipe(p); pid_t h=fork(); if(!h){ esc_=0; long t=obra(sem); barr(0); write(p[1],&t,sizeof t); _exit(revisa()); } long tot=0; read(p[0],&tot,sizeof tot); int st; waitpid(h,&st,0); int fin=WEXITSTATUS(st); if(!tot||fin){ printf("sin corte: %d, escrituras %ld\n",fin,tot); return 1; }
	int cu[256]={0}; srandom(sem); for(int k=0;k<n;k++){ long t=random()%tot; if(!(h=fork())){ esc_=0; tope=t; srandom(k+sem*1000); obra(sem); if(des&&!cortado) lleva(1); int r=revisa(); if((!r||r==5)&&getenv("JUEZ")){ tope=-1; int j=juez(getenv("JUEZ")); if(j) r=j; } if(r&&r!=5){ printf("   corte %ld -> %d\n",t,r); fflush(stdout); } _exit(r); } waitpid(h,&st,0); { int x=WIFEXITED(st)?WEXITSTATUS(st):255; if(x>=20&&x<255) x=20; cu[x]++; } }
	printf("apagon %d: %ld escrituras, %d cortes: sin daño %d; borrado a medias %d; no abre %d; carpeta ilegible %d; PIERDE lo guardado %d; renombrado sin nombre %d; e2fsck protesta %d; otros %d\n",sem,tot,n,cu[0],cu[5],cu[2],cu[3]+cu[6],cu[4],cu[7],cu[20],cu[1]+cu[255]); return cu[20]+cu[1]+cu[255]+ cu[4]+cu[2]+cu[3]+cu[7]>0; }
