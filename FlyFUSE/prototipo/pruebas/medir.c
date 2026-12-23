/* SPDX-License-Identifier: GPL-2.0-or-later */
/* Mide el motor sin Finder ni montaje, sobre una imagen: MB/s y nº de operaciones de disco por tamaño de bloque. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <CommonCrypto/CommonDigest.h>
#include "flyvol.h"
static double t(void){ return clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW)/1e9; }
int main(int c, char **a){
	flyvol *v; fv_counters k; uint64_t ino; if(c<3){ fprintf(stderr,"medir imagen MB\n"); return 2; }
	int64_t tot=atoll(a[2])<<20; int r=fv_open(a[1],c<4,&v); if(r){ printf("abrir: %s\n",strerror(r)); return 1; }
	size_t bs[]={4096,65536,131072,1<<20,4<<20}; char *pat=valloc(4<<20); srandom(7); for(int i=0;i<1<<20;i++) ((int*)pat)[i]=(int)random();
	printf("%-22s %9s %10s %10s %10s\n","prueba","bloque","MB/s","ops disco","no alin.");
	int soloLeer=c>3; char n[32];
	if(!soloLeer){ for(int m=0;m<2;m++) for(int i=0;i<5;i++){ snprintf(n,32,"%c%zu.bin",m?'d':'w',bs[i]); fv_remove(v,FV_ROOT,n); if((r=fv_create(v,FV_ROOT,n,0,&ino))){ printf("crear %s\n",strerror(r)); return 1; }
		fv_get_counters(v,&k,1); double t0=t(); if(m&&(r=fv_alloc(v,ino,tot))){ printf("reservar %s\n",strerror(r)); return 1; }
		for(int64_t o=0;o<tot;o+=bs[i]){ const char*q=pat+(o&((4<<20)-1)); int64_t w; if(m){ w=fv_write_directo(v,ino,o,q,bs[i]); if(w>0) fv_commit(v,ino,o+w);} else w=fv_write(v,ino,o,q,bs[i]); if(w!=(int64_t)bs[i]){ printf("escribir: %s\n",strerror(-w)); return 1; } }
		fv_sync(v); double s=t()-t0; fv_get_counters(v,&k,1); printf("%-22s %8zuK %10.1f %10llu %10llu\n",m?"escribir (directo)":"escribir (motor)",bs[i]>>10,tot/1e6/s,k.writes+k.reads,k.unaligned); fflush(stdout); }
		return fv_close(v); }
	r=fv_lookup(v,FV_ROOT,"w1048576.bin",&ino); if(r) return 1; int malo=0;
	for(int i=0;i<10;i++){ uint64_t q; snprintf(n,32,"%c%zu.bin",i<5?'w':'d',bs[i%5]); if(fv_lookup(v,FV_ROOT,n,&q)){malo++;continue;} char*x=valloc(4<<20); int64_t g=fv_read(v,q,tot-(4<<20),x,4<<20); if(g!=4<<20||memcmp(x,pat,4<<20)) malo++; g=fv_read(v,q,0,x,4<<20); if(g!=4<<20||memcmp(x,pat,4<<20)) malo++; free(x); }
	printf("contenido de los 10 ficheros tras cerrar y volver a abrir: %s\n",malo?"MAL":"ok");
	for(int m=0;m<2;m++) for(int i=0;i<5;i++){ int mal=0; char *x=valloc(4<<20); fv_get_counters(v,&k,1); double t0=t();
		for(int64_t o=0;o<tot;o+=bs[i]){ int64_t g=m?fv_read(v,ino,o,x,bs[i]):fv_read_motor(v,ino,o,x,bs[i]); if(g!=(int64_t)bs[i]||memcmp(x,pat+(o&((4<<20)-1)),bs[i])) mal++; }
		double s=t()-t0; fv_get_counters(v,&k,1); printf("%-22s %8zuK %10.0f %10llu %10llu %s\n",m?"leer (extensiones)":"leer (motor)",bs[i]>>10,tot/1e6/s,k.reads,k.unaligned,mal?"MAL":"ok"); fflush(stdout); free(x); }
	fv_extent e[64]; int nt; fv_extents(v,ino,0,tot,e,64,&nt); printf("tramos del fichero: %d\n",nt);
	r=fv_close(v); printf("cerrar: %d\n",r); return r; }
