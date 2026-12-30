/* Carpetas grandes, nombres raros, enlaces y cambios de nombre en ext, comparados con un modelo (GPL 2 o posterior). Disco en memoria.
 * carpetas imagen semilla operaciones salida */
#include <fcntl.h>
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>
#include "flyvol.h"
static char *D; static int64_t T;
static int64_t rd(void*c,void*b,int64_t n,int64_t o){ if(o+n>T) return -1; memcpy(b,D+o,n); return n; }
static int64_t wr(void*c,const void*b,int64_t n,int64_t o){ if(o+n>T) return -1; memcpy(D+o,b,n); return n; }
static unsigned S; static unsigned az(unsigned n){ S=S*1664525u+1013904223u; return (S>>8)%n; }
#define NO(x) do { int e_=(x); if(e_){ printf("MAL línea %d: %d (op %d)\n",__LINE__,e_,K); exit(1); } } while(0)
static int K;
#define N 6000
#define ND 6
static struct { char *n; int d; uint64_t ino; int tipo, m; } F[N]; static uint64_t C[ND]; static flyvol*v;   /* tipo 1 fichero, 2 enlace simbólico, 3 carpeta */
static flyvol *abre(void){ fv_disk k={0,T,512,rd,wr,0}; flyvol*x; NO(fv_open_disk(&k,1,&x)); if(getenv("FV_AGRUPA")) NO(fv_agrupa(x)); return x; }
static char *nombre(void){ static int u; char b[300]; int l=az(6)?az(24):az(230), q=sprintf(b,"%d%s",u++,az(4)?"":az(2)?"ñandú é ":"e\xcc\x81 "); while(l-->0) b[q++]='a'+az(26); b[q]=0; return strdup(b); }
static int nl(int i){ int c=0; for(int k=0;k<N;k++) if(F[k].n&&F[k].ino==F[i].ino) c++; return c; }
struct li { int d, vistos, corta, extra; uint64_t ck; char *m; };
static int cb(void*x,uint64_t i,const char*n,int d,uint64_t s){ struct li*l=x; l->ck=s; int k=atoi(n), ok=0; for(int j=0;j<N;j++) if(F[j].n&&F[j].d==l->d&&F[j].ino==i&&atoi(F[j].n)==k&&(F[j].tipo==3)==!!d){ ok=1; if(l->m[j]) l->extra++; l->m[j]=1; break; } if(!ok) l->extra++; l->vistos++; return l->corta&&l->vistos%l->corta==0; }
static void repasa(void){ static char m[N]; for(int d=0;d<ND;d++){ int h=0, eof=0; for(int j=0;j<N;j++) h+=F[j].n&&F[j].d==d; struct li l={d,0,az(2)?1+az(90):0,0,0,m}; memset(m,0,N); while(!eof) NO(fv_readdir(v,C[d],l.ck,cb,&l,&eof)); if(l.vistos!=h+(d==0?3:0)||l.extra!=(d==0?3:0)){ printf("MAL carpeta %d: %d nombres, vistos %d, sobran %d (op %d)\n",d,h,l.vistos,l.extra,K); exit(1); } }
	for(int j=0;j<N;j++) if(F[j].n){ uint64_t i; fv_attr a; char s[1100]; NO(fv_lookup(v,C[F[j].d],F[j].n,&i)); if(i!=F[j].ino) NO(90); NO(fv_getattr(v,i,&a)); if(F[j].tipo!=3&&(int)a.nlink!=nl(j)) NO(91); if(F[j].tipo==2){ NO(fv_readlink(v,i,s,sizeof s)); if((int)strlen(s)!=F[j].m) NO(92); } } }
int main(int c,char**a){ if(c<5) return 2; int f=open(a[1],O_RDONLY); struct stat s; fstat(f,&s); T=s.st_size; D=mmap(NULL,T,PROT_READ|PROT_WRITE,MAP_PRIVATE,f,0); S=atoi(a[2])*7919; int n=atoi(a[3]); v=abre(); C[0]=FV_ROOT; for(int d=1;d<ND;d++){ char b[20]; sprintf(b,"999999%d",d); NO(fv_create(v,d>3?C[1]:C[0],b,1,&C[d])); if(d>3){ /* anidada: cuenta en el modelo */ F[N-d].n=strdup(b); F[N-d].d=1; F[N-d].ino=C[d]; F[N-d].tipo=3; } }
	int fase=0; for(K=0;K<n;K++){ if(K%1500==0) fase=az(3); int j=az(N-10), q=az(20); uint64_t i;
		if(!F[j].n){ if(fase==2&&az(3)) continue; char*x=nombre(); int d=az(3)?1:az(ND), t=az(12)==0?3:az(8)==0?2:1; if(t==2){ char l[1000]; int m=1+az(az(2)?70:900); memset(l,'x',m); l[m]=0; NO(fv_symlink(v,C[d],x,l,&F[j].ino)); F[j].m=m; } else NO(fv_create(v,C[d],x,t==3,&F[j].ino)); if(fv_create(v,C[d],x,0,&i)!=EEXIST) NO(93); F[j].n=x; F[j].d=d; F[j].tipo=t; }
		else if(q<(fase==2?14:7)){ NO(fv_remove(v,C[F[j].d],F[j].n)); if(fv_lookup(v,C[F[j].d],F[j].n,&i)!=ENOENT) NO(94); free(F[j].n); F[j].n=NULL; }
		else if(q<16){ char*x=nombre(); int d=az(2)?F[j].d:(int)az(ND), k=az(N-10); if(az(3)==0&&F[k].n&&k!=j&&F[k].tipo!=3&&F[j].tipo!=3&&F[k].ino!=F[j].ino){ d=F[k].d; free(x); x=F[k].n; F[k].n=NULL; char ap[256]; int g=az(2); NO(fv_rename(v,C[F[j].d],F[j].n,C[d],x,g?ap:NULL)); if(g) NO(fv_remove(v,C[d],ap)); } else NO(fv_rename(v,C[F[j].d],F[j].n,C[d],x,NULL)); free(F[j].n); F[j].n=x; F[j].d=d; }
		else if(q==16&&F[j].tipo==1){ int k=az(N-10); if(!F[k].n){ char*x=nombre(); int d=az(ND); NO(fv_link(v,F[j].ino,C[d],x)); F[k]=F[j]; F[k].n=x; F[k].d=d; } }
		else if(q==17&&az(20)==0) NO(fv_sync(v)); else if(q==18&&az(60)==0){ NO(fv_close(v)); v=abre(); }
		if(K%2500==2499) repasa(); }
	repasa(); NO(fv_close(v)); f=open(a[4],O_RDWR|O_CREAT|O_TRUNC,0600); for(int64_t h=0,r;h<T&&(r=write(f,D+h,T-h))>0;) h+=r; close(f); printf("carpetas %s: %d operaciones bien\n",a[2],n); return 0; }
