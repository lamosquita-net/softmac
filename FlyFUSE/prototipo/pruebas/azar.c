/* SPDX-License-Identifier: GPL-2.0-or-later */
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
int main(int c,char**a){ int f=open(a[1],O_RDONLY); off_t n=lseek(f,0,SEEK_END)/4096; char b[4096]; if(c<2||f<0||n<1) return 1; srandom(1); for(int i=0;i<4000;i++) if(pread(f,b,4096,(random()%n)*4096)!=4096) return 1; return 0; }
