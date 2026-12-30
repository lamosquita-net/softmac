/* Tiene un disco (imagen) abierto por bloques, con todo el principio leído, los segundos que se digan */
#include <fcntl.h>
#include <stdlib.h>
#include <unistd.h>
int main(int c,char**a){ int f=open(a[1],O_RDONLY); static char b[4096]; for(int i=0;i<5000;i++) if(read(f,b,4096)<1) break; write(1,"x",1); usleep(atof(a[2])*1e6); return f<0; }
