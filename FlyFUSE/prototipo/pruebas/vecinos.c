/* ¿Pisa el motor los datos que macOS escribe por su cuenta al lado? (GPL 2 o posterior)  Disco en memoria: no toca la imagen.
 * vecinos imagen semilla n    Los tramos quedan un rato «en vuelo» mientras el motor crea carpetas y ficheros. */
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include "flyvol.h"
static char *D; static int64_t T;
static int64_t rd(void*c,void*b,int64_t n,int64_t o){ if(o+n>T) return -1; memcpy(b,D+o,n); return n; }
static int64_t wr(void*c,const void*b,int64_t n,int64_t o){ if(o+n>T) return -1; memcpy(D+o,b,n); return n; }
static unsigned S; static unsigned az(unsigned n){ S=S*1664525u+1013904223u; return (S>>8)%n; }
#define NO(x) do { int e_=(x); if(e_){ printf("MAL línea %d: %d\n",__LINE__,e_); exit(1); } } while(0)
#define V 24
static struct { uint64_t ino; int n, est, m; unsigned char c; fv_extent e[32]; } A[V];
int main(int c,char**a){ if(c<4) return 2; int f=open(a[1],O_RDONLY); struct stat s; fstat(f,&s); T=s.st_size; D=mmap(NULL,T,PROT_READ|PROT_WRITE,MAP_PRIVATE,f,0); S=atoi(a[2])*7919; int n=atoi(a[3]), malos=0, vistos=0, hechos=0; static unsigned char b[40000];
	fv_disk k={0,T,512,rd,wr,0}; flyvol*v; NO(fv_open_disk(&k,1,&v)); if(getenv("FV_AGRUPA")) NO(fv_agrupa(v)); uint64_t d; NO(fv_create(v,FV_ROOT,"d",1,&d)); char x[64];
	for(int i=0;i<n;i++){ int j=az(V), q=az(3); fv_extent*e=A[j].e;
		if(q){ uint64_t t; sprintf(x,"%s%d",az(2)?"carpeta con nombre largo ":"p",i); int dir=az(3)==0; NO(fv_create(v,az(2)?d:FV_ROOT,x,dir,&t)); if(!dir){ int l=1+az(3000); memset(b,'m',l); if(fv_write(v,t,0,b,l)!=l) NO(1); } else if(az(2)) d=t; continue; }
		if(A[j].est==0){ sprintf(x,"v%d",i); NO(fv_create(v,FV_ROOT,x,0,&A[j].ino)); A[j].n=1+az(20000); A[j].c=1+az(250); NO(fv_mapw(v,A[j].ino,0,A[j].n,e,32,&A[j].m,1)); A[j].est=1; }
		else if(A[j].est==1){ for(int h=0;h<A[j].m;h++) memset(D+e[h].physical,A[j].c,e[h].length); A[j].est=2; }      /* macOS escribe directamente en el disco */
		else if(A[j].est==2){ NO(fv_finw(v,A[j].ino,0,A[j].n,1,1)); A[j].est=3; hechos++; }
		else { int64_t r=fv_read(v,A[j].ino,0,b,sizeof b); int h=0; while(h<r&&b[h]==A[j].c) h++; vistos++; if(r!=A[j].n||h<r){ if(malos++<3) printf("  pisado: fichero de %d bytes, cambia en el %d\n",A[j].n,h); } A[j].est=0; } }
	fv_close(v); printf("%s: %d ficheros mirados, %d pisados\n",malos?"MAL":"BIEN",vistos,malos); return malos>0; }
