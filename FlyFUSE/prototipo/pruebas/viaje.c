/* Ida y vuelta de 128 bytes entre dos hilos: TCP interno o canal local; durmiendo o esperando despierto (GPL 2 o posterior). Sin disco ni montajes. */
#include <arpa/inet.h>
#include <netinet/tcp.h>
#include <pthread.h>
#include <stdio.h>
#include <sys/socket.h>
#include <time.h>
#include <unistd.h>
static int gira; static double ya(void){ return clock_gettime_nsec_np(CLOCK_UPTIME_RAW)/1e3; }
static int lee(int s,char*b){ if(gira){ char x; double t=ya()+2000; while(recv(s,&x,1,MSG_PEEK|MSG_DONTWAIT)<=0&&ya()<t); } int n=0; while(n<128){ ssize_t r=read(s,b+n,128-n); if(r<=0) return -1; n+=r; } return 0; }
static void *eco(void*x){ int s=(int)(long)x; char b[128]; while(!lee(s,b)) write(s,b,128); return 0; }
int main(void){ for(int loc=0;loc<2;loc++) for(gira=0;gira<2;gira++){ int p[2]; if(loc) socketpair(AF_UNIX,SOCK_STREAM,0,p); else { int l=socket(AF_INET,SOCK_STREAM,0),u=1; struct sockaddr_in a={.sin_family=AF_INET,.sin_addr.s_addr=htonl(INADDR_LOOPBACK)}; socklen_t n=sizeof a; bind(l,(void*)&a,n); listen(l,1); getsockname(l,(void*)&a,&n); p[0]=socket(AF_INET,SOCK_STREAM,0); if(connect(p[0],(void*)&a,n)) return 1; p[1]=accept(l,0,0); close(l); for(int k=0;k<2;k++) setsockopt(p[k],IPPROTO_TCP,TCP_NODELAY,&u,sizeof u); }
		pthread_t t; pthread_create(&t,0,eco,(void*)(long)p[1]); char b[128]={0}; double a=ya(); int N=20000; for(int i=0;i<N;i++){ write(p[0],b,128); if(lee(p[0],b)) return 1; } printf("%-12s %-10s %6.1f us\n",loc?"canal local":"TCP interno",gira?"despierto":"durmiendo",(ya()-a)/N); shutdown(p[0],2); pthread_join(t,0); close(p[0]); close(p[1]); } return 0; }
