// Prueba 3: recorre >64 MB de código con saltos de punta a punta y lanza excepciones de un extremo al otro.
#include <chrono>
#include <cstdio>
#include <stdexcept>
typedef unsigned (*Fn)(unsigned);
extern Fn *const tablas[]; extern const unsigned esperado, llamadas; extern Fn const lejana;
void lanza_lejos(int);            // 3-lejos.cc: se enlaza al otro extremo
extern "C" int vuelve_cerca(int); // la llama lejos
extern "C" __attribute__((noinline)) int vuelve_cerca(int x){ if(x<0) throw std::runtime_error("de lejos a cerca"); return x+1; }
int main(){ setvbuf(stdout,nullptr,_IOLBF,0); int fallos=0;
  long d=(char*)lanza_lejos-(char*)main; printf("distancia entre main y la función lejana: %.1f MB\n",d/1048576.0); if(d<64L*1048576){puts("FALLO distancia");fallos++;}
  auto t=std::chrono::steady_clock::now(); unsigned r=1; for(int j=0;tablas[j];j++) for(Fn*f=tablas[j];*f;f++) r=(*f)(r);
  double s=std::chrono::duration<double>(std::chrono::steady_clock::now()-t).count();
  printf("%s %u llamadas, total %08x, esperado %08x, %.3f s\n",r==esperado?"BIEN ":"FALLO",llamadas,r,esperado,s); fallos+=r!=esperado;
  for(int k=0;k<2;k++){ int ok=0; try{ lanza_lejos(k?-5:5); }catch(const std::exception&e){ ok=1; printf("capturada: %s\n",e.what()); } printf("%s excepción de punta a punta %d\n",ok?"BIEN ":"FALLO",k); fallos+=!ok; }
  printf("RESULTADO 3-grande: %s (%d fallos)\n",fallos?"FALLO":"BIEN",fallos); return fallos!=0; }
