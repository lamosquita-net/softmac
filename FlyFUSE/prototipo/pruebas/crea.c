/* Crea N ficheros pequeños con el motor a solas (sin macOS por medio) sobre una IMAGEN y cuenta las operaciones de disco. crea imagen N */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "flyvol.h"
static double t(void){ return clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW)/1e9; }
int main(int c, char **a){ flyvol *v; uint64_t d,i; fv_counters k; char n[32],b[4096]; int N=c>2?atoi(a[2]):1000,r=fv_open(a[1],1,&v); if(r){ printf("abrir %s\n",strerror(r)); return 1; }
	memset(b,'x',4096); snprintf(n,32,"c%d",rand()); if((r=fv_create(v,FV_ROOT,"chicos",1,&d))){ printf("carpeta %s\n",strerror(r)); return 1; } fv_get_counters(v,&k,1); double x=t();
	for(int j=0;j<N;j++){ snprintf(n,32,"%d",j); if((r=fv_create(v,d,n,0,&i))||fv_write(v,i,0,b,4096)!=4096){ printf("crear %s\n",strerror(r)); return 1; } }
	r=fv_sync(v); x=t()-x; fv_get_counters(v,&k,1); uint64_t p=0,s=0; fv_extent e; int m;
	for(int j=0;j<N;j++){ snprintf(n,32,"%d",j); if(!fv_lookup(v,d,n,&i)&&!fv_extents(v,i,0,4096,&e,1,&m)&&m){ if(p&&e.physical!=(int64_t)p+4096) s++; p=e.physical; } }
	printf("%d ficheros: %.0f por segundo; %.1f lecturas y %.1f escrituras por fichero; %llu saltos en el disco; sync %d, cerrar %d\n",N,N/x,(double)k.reads/N,(double)k.writes/N,s,r,fv_close(v)); return 0; }
