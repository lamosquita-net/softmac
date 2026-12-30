// Verifica en la 7,1 los saltos de un Mach-O ppc/ppc64: sigue cada `bl` de las funciones _fN por los puentes
// del enlazador y comprueba que acaba en otra _fN. Con --esperado, además, que es la que tocaba:
// lee los .s de los generadores (llamadas en orden). Uso: verifica_saltos binario [fichero.s...]
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iterator>
#include <map>
#include <string>
#include <unordered_map>
#include <vector>
typedef uint64_t u64; typedef uint32_t u32;
static std::vector<unsigned char> d;
static u32 r4(size_t o){ return u32(d.at(o))<<24|d.at(o+1)<<16|d.at(o+2)<<8|d.at(o+3); }
static u64 r8(size_t o){ return u64(r4(o))<<32|r4(o+4); }
struct Sec{ u64 a,s; u32 of; };
static std::vector<Sec> code;
static u32 word(u64 a){ for(auto&c:code) if(a>=c.a&&a+4<=c.a+c.s) return r4(c.of+(a-c.a));
  fprintf(stderr,"dirección fuera del código: %llx\n",a); exit(2); }
static u64 hop(u64 a,u32 w){ int64_t x=int32_t((w&0x3fffffc)<<6)>>6; return a+x; }
int main(int n,char**v){
  std::ifstream f(v[1],std::ios::binary); d.assign(std::istreambuf_iterator<char>(f),{});
  if(d.size()<28) return puts("sin binario"),2;
  bool b64=r4(0)==0xfeedfacf; if(!b64&&r4(0)!=0xfeedface) return puts("no es Mach-O ppc"),2;
  size_t o=b64?32:28; u32 nc=r4(16); std::unordered_map<u64,int> at; std::unordered_map<int,u64> dir;
  for(u32 i=0;i<nc;i++){ u32 c=r4(o),z=r4(o+4);
    if(c==1||c==0x19){ bool w=c==0x19; u32 k=r4(o+(w?64:48)); size_t p=o+(w?72:56);
      for(u32 j=0;j<k;j++,p+=w?80:68){ u32 fl=r4(p+(w?64:56)); if(!(fl&0x80000400)) continue;
        code.push_back(w?Sec{r8(p+32),r8(p+40),r4(p+48)}:Sec{r4(p+32),r4(p+36),r4(p+40)}); } }
    if(c==2){ u32 so=r4(o+8),ns=r4(o+12),st=r4(o+16),w=b64?16:12;
      for(u32 j=0;j<ns;j++){ size_t e=so+size_t(j)*w; if((d[e+4]&0xee)!=0xe) continue; const char*s=(char*)&d[st+r4(e)];
        if(s[0]=='_'&&s[1]=='f'&&s[2]>='0'&&s[2]<='9'&&strspn(s+2,"0123456789")==strlen(s+2)){ u64 a=b64?r8(e+8):r4(e+8); at[a]=atoi(s+2); dir[atoi(s+2)]=a; } } }
    o+=z; }
  std::unordered_map<int,std::vector<int>> esp;
  for(int i=2;i<n;i++){ std::ifstream s(v[i]); std::string l; int cur=-1;
    while(std::getline(s,l)){ if(l.size()>3&&l[0]=='_'&&l[1]=='f'&&l.back()==':') cur=atoi(l.c_str()+2); else if(l.back()==':') cur=-1;
      else if(cur>=0&&!l.compare(0,6,"\tbl _f")) esp[cur].push_back(atoi(l.c_str()+6)); } }
  std::map<int,long> h; long calls=0,bad=0; u64 far=0;
  for(auto&k:dir){ u64 p=k.second; size_t j=0; if(esp.count(k.first)) for(int q=0;q<4&&word(p)>>26!=18;q++) p+=4; /* salta el prólogo */ for(u32 w; w=word(p),w>>26==18&&(w&1); p+=4,j++){
      u64 t=hop(p,w); int c=0; while(!at.count(t)&&c<50){ u32 q=word(t); if(q>>26!=18||(q&1)) break; t=hop(t,q); c++; }
      bool ok=at.count(t)&&(esp.empty()||(j<esp[k.first].size()&&esp[k.first][j]==at[t]));
      if(!ok&&bad++<5) printf("MAL _f%d llamada %zu en %llx -> %llx\n",k.first,j,p,t);
      far=std::max(far,t>p?t-p:p-t); h[c]++; calls++; }
    if(!esp.empty()&&j!=esp[k.first].size()&&bad++<5) printf("MAL _f%d: %zu llamadas\n",k.first,j); }
  printf("funciones %zu, llamadas %ld, destino %s, salto mayor %.1f MB, malas %ld; por número de puentes:",dir.size(),calls,esp.empty()?"sin contrastar":"contrastado con el .s",far/1048576.0,bad);
  for(auto&k:h) printf(" %d:%ld",k.first,k.second); puts(""); return bad||!calls; }
