/* Cuántas escrituras de control cuesta crear ficheros pequeños (GPL 2 o posterior). Disco en memoria. cuantas imagen n bytes */
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include "flyvol.h"
static char *D; static int64_t T; static long w_, kb;
static int64_t rd(void*c,void*b,int64_t n,int64_t o){ if(o+n>T) return -1; memcpy(b,D+o,n); return n; }
static int64_t wr(void*c,const void*b,int64_t n,int64_t o){ if(o+n>T) return -1; w_++; kb+=n; if(getenv("TRAZA")) printf("%lld+%lld\n",o,n); memcpy(D+o,b,n); return n; }
int main(int c,char**a){ int f=open(a[1],O_RDONLY); struct stat s; fstat(f,&s); T=s.st_size; D=mmap(NULL,T,PROT_READ|PROT_WRITE,MAP_PRIVATE,f,0); int n=atoi(a[2]), t=atoi(a[3]); fv_disk k={0,T,512,rd,wr,0}; flyvol*v; if(fv_open_disk(&k,1,&v)) return 1; if(getenv("FV_AGRUPA")&&fv_agrupa(v)) return 2;
	uint64_t i; for(int j=0;j<n;j++){ char x[40]; sprintf(x,"fichero %d",j); fv_extent e[8]; int m; if(fv_create(v,FV_ROOT,x,0,&i)||fv_mapw(v,i,0,t,e,8,&m,1)||fv_finw(v,i,0,t,1,1)||(!getenv("TARDE")&&fv_asienta(v,i))) return 3; if(getenv("DONDE")){ static int64_t p; printf("%lld (%+lld)\n",(long long)e[0].physical,(long long)(e[0].physical-p)); p=e[0].physical; } }
	long q=w_; fv_close(v); printf("%d de %d bytes: %ld escrituras antes de cerrar, %ld en total (%ld KB): %.2f por fichero\n",n,t,q,w_,kb>>10,(double)w_/n); return 0; }
