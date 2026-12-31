/* Desmonta y, sin esperar nada, pide el disco en exclusiva como hace macOS antes de borrarlo. Dice cuánto tarda en quedar libre. */
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <sys/mount.h>
#include <time.h>
#include <unistd.h>
int main(int c,char**a){ uint64_t t=clock_gettime_nsec_np(CLOCK_UPTIME_RAW); if(unmount(a[1],0)){ perror("unmount"); return 1; } uint64_t u=clock_gettime_nsec_np(CLOCK_UPTIME_RAW); int f, n=0; while((f=open(a[2],O_RDWR|O_EXLOCK|O_NONBLOCK))<0){ n++; if(clock_gettime_nsec_np(CLOCK_UPTIME_RAW)-u>20000000000ULL){ perror(a[2]); return 1; } usleep(1000); } printf("desmontar %.0f ms; libre %.0f ms despues (%d intentos)\n",(u-t)/1e6,(clock_gettime_nsec_np(CLOCK_UPTIME_RAW)-u)/1e6,n); return 0; }
