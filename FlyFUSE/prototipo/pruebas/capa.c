/* Prueba de flyio: varios hilos leen, escriben y sincronizan a la vez, cada uno en su zona, contra una copia en memoria.
 * capa fichero semilla segundos bloques   (el fichero lo crea la prueba: no usar con discos) */
#include "flyio.h"
#include <fcntl.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#define H 6
#define Z (12<<20)
static struct flyio *f; static unsigned char *m; static time_t fin; static int malo; static long total; static unsigned sem;
static void *hilo(void*x){ long k=(long)x, n=0; unsigned s=sem*100+k; unsigned char *b=malloc(1<<20); off_t base=k*(off_t)Z, sec=0;
	while(time(NULL)<fin && !malo){ int q=rand_r(&s)%100; size_t l=q<30?65536:q<60?4096:q<70?1<<20:1+rand_r(&s)%100000; off_t o; if(rand_r(&s)%2){ o=sec; sec=(sec+l)%(Z-(1<<20)); } else o=rand_r(&s)%(Z-(1<<20));
		if(q%2){ for(size_t i=0;i<l;i++) b[i]=rand_r(&s)>>7; if(flyio_pwrite(f,b,l,base+o)!=(ssize_t)l){ perror("esc"); malo=1; } memcpy(m+base+o,b,l); }
		else { if(flyio_pread(f,b,l,base+o)!=(ssize_t)l){ perror("lee"); malo=1; } else if(memcmp(b,m+base+o,l)){ printf("DISTINTO hilo %ld en %lld+%zu\n",k,(long long)(base+o),l); malo=1; } }
		if(rand_r(&s)%200==0 && flyio_sync(f)) malo=1; n++; }
	__sync_add_and_fetch(&total,n); free(b); return NULL; }
int main(int c,char**a){ if(c<5) return 2; off_t t=H*(off_t)Z+5000; sem=atoi(a[2]); int d=open(a[1],O_RDWR|O_CREAT|O_TRUNC,0600); ftruncate(d,t); m=calloc(1,t); f=flyio_open(a[1],1,t,atoi(a[4])); if(!f){ perror("abre"); return 1; }
	fin=time(NULL)+atoi(a[3]); pthread_t p[H]; for(long i=0;i<H;i++) pthread_create(&p[i],NULL,hilo,(void*)i); for(int i=0;i<H;i++) pthread_join(p[i],NULL); if(flyio_close(f)) malo=1;
	unsigned char *b=malloc(t); if(pread(d,b,t,0)!=t||memcmp(b,m,t)){ puts("el fichero final NO coincide"); malo=1; } printf("%s: %ld operaciones, %s bloques\n",malo?"MAL":"BIEN",total,a[4]); return malo; }
