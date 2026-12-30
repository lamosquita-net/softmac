/* Una sola carpeta con decenas de miles de nombres (enlaces a pocos ficheros): índice de varios pisos (GPL 2 o posterior).  enorme imagen cuantos salida */
#include <fcntl.h>
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>
#include "flyvol.h"
static char *D; static int64_t T; static int64_t rd(void*c,void*b,int64_t n,int64_t o){ if(o+n>T) return -1; memcpy(b,D+o,n); return n; } static int64_t wr(void*c,const void*b,int64_t n,int64_t o){ if(o+n>T) return -1; memcpy(D+o,b,n); return n; }
#define NO(x) do { int e_=(x); if(e_){ printf("MAL línea %d: %d (i=%d)\n",__LINE__,e_,i); return 1; } } while(0)
static int cb(void*x,uint64_t i,const char*n,int d,uint64_t s){ (*(int*)x)++; return 0; }
int main(int c,char**a){ int i=0, f=open(a[1],O_RDONLY), n=atoi(a[2]), h, eof; struct stat s; fstat(f,&s); T=s.st_size; D=mmap(NULL,T,PROT_READ|PROT_WRITE,MAP_PRIVATE,f,0); fv_disk k={0,T,512,rd,wr,0}; flyvol*v; uint64_t d,g[4],x; char b[80]; NO(fv_open_disk(&k,1,&v)); NO(fv_create(v,FV_ROOT,"grande",1,&d)); for(i=0;i<4;i++){ sprintf(b,"f%d",i); NO(fv_create(v,FV_ROOT,b,0,&g[i])); }
	#define NOM(i) sprintf(b,"un nombre bastante largo para llenar antes %08d",(i)*7919)
	for(i=0;i<n;i++){ NOM(i); NO(fv_link(v,g[i&3],d,b)); } NO(fv_close(v)); NO(fv_open_disk(&k,1,&v)); for(i=0;i<n;i++){ NOM(i); NO(fv_lookup(v,d,b,&x)); if(x!=g[i&3]) NO(99); } h=0; NO(fv_readdir(v,d,0,cb,&h,&eof)); if(h!=n) NO(98);
	for(i=0;i<n;i+=2){ NOM(i); NO(fv_remove(v,d,b)); } for(i=0;i<n;i++){ NOM(i); if(fv_lookup(v,d,b,&x)!=(i&1?0:ENOENT)) NO(97); } h=0; NO(fv_readdir(v,d,0,cb,&h,&eof)); if(h!=n/2) NO(96); NO(fv_close(v)); f=open(a[3],O_RDWR|O_CREAT|O_TRUNC,0600); for(int64_t q=0,r;q<T&&(r=write(f,D+q,T-q))>0;) q+=r; printf("enorme: %d nombres bien\n",n); return 0; }
