/* Prueba la entrada que usará FSKit: disco por funciones que RECHAZAN todo lo no alineado al sector. Lista y suma todos los ficheros. */
#include <CommonCrypto/CommonDigest.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/ioctl.h>
#include <sys/disk.h>
#include <unistd.h>
#include "flyvol.h"
static int fd, malas; static uint32_t SEC;
static int64_t r(void*c,void*b,int64_t n,int64_t o){ if((n|o)&(SEC-1)) malas++; return pread(fd,b,n,o); }
static int64_t w(void*c,const void*b,int64_t n,int64_t o){ malas+=1000; return -1; }
typedef struct { uint64_t ino; int dir; char *n; } ent; typedef struct { ent *e; int n; uint64_t ck; } lista;
static int cb(void*x,uint64_t i,const char*n,int d,uint64_t nx){ lista*l=x; l->e=realloc(l->e,(l->n+1)*sizeof(ent)); l->e[l->n++]=(ent){i,d,strdup(n)}; l->ck=nx; return l->n%50==0; } /* corta cada 50: prueba las cookies */
static void rec(flyvol*v,uint64_t dir,const char*p){ lista l={0}; int eof=0; while(!eof) if(fv_readdir(v,dir,l.ck,cb,&l,&eof)) exit(3);
	for(int i=0;i<l.n;i++){ char q[4096]; snprintf(q,4096,"%s/%s",p,l.e[i].n); if(l.e[i].dir){ rec(v,l.e[i].ino,q); continue; } if(!strncmp(l.e[i].n,"._",2)) continue;
		CC_MD5_CTX m; CC_MD5_Init(&m); char *b=malloc(100003); int64_t o=0,g; while((g=fv_read(v,l.e[i].ino,o,b,100003))>0){ CC_MD5_Update(&m,b,(CC_LONG)g); o+=g; } if(g<0) exit(4); unsigned char h[16]; CC_MD5_Final(h,&m); for(int k=0;k<16;k++) printf("%02x",h[k]); printf(" %s\n",q); } }
int main(int c,char**a){ SEC=atoi(a[2]); fd=open(a[1],O_RDONLY); struct stat s; fstat(fd,&s); int64_t T=s.st_size; if(!S_ISREG(s.st_mode)){ uint64_t n=0; uint32_t b=0; ioctl(fd,DKIOCGETBLOCKCOUNT,&n); ioctl(fd,DKIOCGETBLOCKSIZE,&b); T=n*b; } fv_disk k={0,T,SEC,r,w,0}; flyvol*v; int e=fv_open_disk(&k,0,&v); if(e){ fprintf(stderr,"%s\n",strerror(e)); return 1; } rec(v,FV_ROOT,"."); fv_close(v); fprintf(stderr,"peticiones mal alineadas o escrituras: %d\n",malas); return malas; }
