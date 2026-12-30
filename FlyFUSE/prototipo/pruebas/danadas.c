/* Imágenes ext estropeadas: abrir, recorrer y leerlo todo, y en modo escritura crear y borrar, sin caerse ni quedarse colgado (GPL 2 o posterior).
 * danadas imagen 0|1    El disco es una copia en memoria: la imagen no se toca. */
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>
#include "flyvol.h"
static char *D; static int64_t T; static int rw; static long esc_;
static int64_t rd(void*c,void*b,int64_t n,int64_t o){ if(o<0||n<0||o+n>T) return -1; memcpy(b,D+o,n); return n; }
static int64_t wr(void*c,const void*b,int64_t n,int64_t o){ esc_++; if(o<0||n<0||o+n>T) return -1; memcpy(D+o,b,n); return n; }
typedef struct { uint64_t i; int d; char n[256]; } en; typedef struct { en*e; int n; uint64_t ck; } li;
static int cb(void*x,uint64_t i,const char*n,int d,uint64_t s){ li*l=x; l->ck=s; if(l->n>=20000) return 1; l->e=realloc(l->e,(l->n+1)*sizeof(en)); l->e[l->n].i=i; l->e[l->n].d=d; strlcpy(l->e[l->n++].n,n,256); return 0; }
static int nf, malos, vistos; static flyvol*v;
static void rec(uint64_t dir,int prof){ li l={0}; int eof=0; if(prof>8||vistos>40000) return; if(fv_readdir(v,dir,0,cb,&l,&eof)) malos++;
	for(int k=0;k<l.n;k++){ uint64_t i; fv_attr a; static char b[65536]; vistos++; if(fv_lookup(v,dir,l.e[k].n,&i)) malos++; if(fv_getattr(v,l.e[k].i,&a)){ malos++; continue; } if(a.dir){ rec(l.e[k].i,prof+1); continue; } if(a.tipo==S_IFLNK){ if(fv_readlink(v,l.e[k].i,b,sizeof b)) malos++; continue; } nf++; for(int64_t o=0;o<(4<<20);){ int64_t r=fv_read(v,l.e[k].i,o,b,sizeof b); if(r<0) malos++; if(r<=0) break; o+=r; } if(a.size>(4<<20)) fv_read(v,l.e[k].i,a.size-100,b,sizeof b); }
	if(rw) for(int k=0;k<l.n&&k<40;k++){ uint64_t i; char q[300]; if(k%3==0) fv_remove(v,dir,l.e[k].n); else if(k%3==1){ snprintf(q,300,"otro%d",k); fv_rename(v,dir,l.e[k].n,FV_ROOT,q,NULL); } else { fv_truncate(v,l.e[k].i,1234); fv_write(v,l.e[k].i,5000,q,300); } snprintf(q,300,"nuevo%d-%d",prof,k); if(!fv_create(v,dir,q,k&1,&i)&&!(k&1)) fv_write(v,i,0,D,9000); }
	free(l.e); }
int main(int c,char**a){ alarm(c>3?atoi(a[3]):25); int f=open(a[1],O_RDONLY); struct stat s; fstat(f,&s); T=s.st_size; rw=atoi(a[2]); D=mmap(NULL,T,PROT_READ|PROT_WRITE,MAP_PRIVATE,f,0); fv_disk k={0,T,512,rd,wr,0}; int e=fv_open_disk(&k,rw,&v); if(e){ printf("no abre (%d)\n",e); return 0; } rec(FV_ROOT,0); e=fv_close(v); printf("abre; %d ficheros, %d errores, cierre %d%s\n",nf,malos,e,!rw&&esc_?" ESCRIBE EN SOLO LECTURA":""); return 0; }
