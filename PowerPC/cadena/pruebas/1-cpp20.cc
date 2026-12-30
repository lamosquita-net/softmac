// Prueba 1: C++20 con excepciones, hilos, variables por hilo y la biblioteca de GCC 15 en Leopard.
#include <algorithm>
#include <atomic>
#include <bit>
#include <cmath>
#include <concepts>
#include <condition_variable>
#include <coroutine>
#include <cstdio>
#include <format>
#include <future>
#include <map>
#include <memory>
#include <mutex>
#include <numeric>
#include <ranges>
#include <span>
#include <stdexcept>
#include <string>
#include <thread>
#include <vector>
static int fallos;
#define VER(c) do{ bool ok_=(c); printf("%s %s\n",ok_?"BIEN ":"FALLO",#c); if(!ok_) fallos++; }while(0)
struct Base{ virtual ~Base()=default; virtual int v() const{return 1;} };
struct Hija:Base{ int v() const override{return 2;} };
struct MiError:std::runtime_error{ int n; MiError(int x):std::runtime_error("mi error"),n(x){} };
static std::atomic<int> destruidos{0};
struct Guarda{ ~Guarda(){ destruidos++; } };
__attribute__((noinline)) static void hondo(int n){ Guarda g; if(!n) throw MiError(970); hondo(n-1); asm volatile(""); }
template<std::integral T> static T doble(T x){ return x*2; }
struct Gen{ struct promise_type{ int x=0; Gen get_return_object(){return{std::coroutine_handle<promise_type>::from_promise(*this)};}
  std::suspend_always initial_suspend(){return{};} std::suspend_always final_suspend()noexcept{return{};}
  std::suspend_always yield_value(int y){x=y;return{};} void return_void(){} void unhandled_exception(){throw;} };
  std::coroutine_handle<promise_type> h; ~Gen(){h.destroy();} int sig(){h.resume();return h.promise().x;} };
static Gen cuenta(){ for(int i=1;;i++) co_yield i*i; }
static thread_local int por_hilo=7;
static thread_local std::string cadena_hilo="hilo";
// Destructores por hilo: si la memoria ya se ha liberado, la marca no está. Uno usa otra variable por hilo al morir, y una
// clave de pthread normal también usa una thread_local desde su destructor.
static std::atomic<int> vivos{0}, creados{0}, corruptos{0}, por_clave{0};
struct Marcado{ unsigned m=0x600D600D; std::string s=std::string(100,'x'); Marcado(){vivos++; creados++;}
  ~Marcado(){ if(m!=0x600D600D||s.size()!=100||s[99]!='x') corruptos++; m=0xDEAD; vivos--; } };
static thread_local Marcado marcado1; static thread_local Marcado marcado2;
struct Usa{ ~Usa(){ if(marcado1.m!=0x600D600D) corruptos++; marcado2.s[0]='x'; } };
static thread_local Usa usa;
static thread_local int valor_clave=5;
static pthread_key_t clave;
static void fin_clave(void*){ if(valor_clave==6) por_clave++; else corruptos++; }
int main(){
  setvbuf(stdout,nullptr,_IOLBF,0);
  printf("sizeof(void*)=%zu sizeof(bool)=%zu __cplusplus=%ld compilador=%s\n",sizeof(void*),sizeof(bool),long(__cplusplus),__VERSION__);
  VER(std::endian::native==std::endian::big);
  VER(std::bit_cast<unsigned>(1.0f)==0x3f800000u);
  { int n=0; try{ hondo(100);}catch(const MiError&e){n=e.n;} VER(n==970); VER(destruidos==101); }
  { bool ok=false; try{ (void)std::vector<int>(3).at(9);}catch(const std::out_of_range&){ok=true;} VER(ok); }   // lanzada dentro de libstdc++
  { bool ok=false; Base b; try{ (void)dynamic_cast<Hija&>(b);}catch(const std::bad_cast&){ok=true;} VER(ok); }
  { std::unique_ptr<Base> p=std::make_unique<Hija>(); VER(dynamic_cast<Hija*>(p.get())&&p->v()==2); }
  { std::mutex m; long s=0; std::atomic<long long> a{0}; std::vector<std::thread> t;
    for(int i=0;i<8;i++) t.emplace_back([&]{ for(int k=0;k<20000;k++){ {std::lock_guard l(m); s++;} a+=0x100000001LL; } });
    for(auto&x:t) x.join(); VER(s==160000); VER(a==160000*0x100000001LL); }
  { int otro=0; std::string c; std::thread([&]{ por_hilo+=1; otro=por_hilo; cadena_hilo+="2"; c=cadena_hilo; }).join(); VER(otro==8&&por_hilo==7); VER(c=="hilo2"&&cadena_hilo=="hilo"); }
  { auto f=std::async(std::launch::async,[]()->int{ throw MiError(5); }); int n=0; try{ f.get(); }catch(const MiError&e){n=e.n;} VER(n==5); } // excepción entre hilos
  { std::mutex m; std::condition_variable cv; bool listo=false; std::thread t([&]{ std::lock_guard l(m); listo=true; cv.notify_one(); });
    std::unique_lock l(m); bool ok=cv.wait_for(l,std::chrono::seconds(5),[&]{return listo;}); l.unlock(); t.join(); VER(ok); }
  { std::once_flag o; int n=0; for(int i=0;i<3;i++) std::call_once(o,[&]{n++;}); VER(n==1); }
  { auto v=std::views::iota(1,11)|std::views::filter([](int x){return x%2==0;})|std::views::transform([](int x){return x*x;}); int s=0; for(int x:v) s+=x; VER(s==220); }
  VER(std::format("{:08x} {:.3f} {}",0xCAFEu,3.14159,"G5")=="0000cafe 3.142 G5");
  { Gen g=cuenta(); g.sig(); g.sig(); VER(g.sig()==9); }
  { std::map<std::string,int> m{{"b",2},{"a",1}}; VER(m.begin()->first=="a"); }
  VER(doble(21LL)==42);
  { unsigned long long x=0x0123456789abcdefULL; volatile unsigned long long d=1000003; VER(x/d==81985283229ULL||x/d*d+x%d==x); VER((long double)1/3*3==1.0L); }
  // El hilo principal tiene sus dos Marcado, vivos hasta que acabe el programa; los 400 de los hilos deben crearse y destruirse todos.
  { pthread_key_create(&clave,fin_clave); Usa&u0=usa; asm volatile(""::"r"(&u0)); int antes=vivos, creados0=creados; VER(antes==2); for(int r=0;r<20;r++){ std::vector<std::thread> t; for(int i=0;i<10;i++) t.emplace_back([]{ marcado1.s[1]='x'; (void)&usa; Usa&u=usa; asm volatile(""::"r"(&u)); valor_clave=6; pthread_setspecific(clave,&clave); }); for(auto&x:t) x.join(); }
    VER(corruptos==0); VER(creados-creados0==400); VER(vivos==antes); VER(por_clave==200); }
  { volatile double z=0; volatile float zf=0; volatile long double zl=0; // las de <cmath>: dependen de cómo se configuró libstdc++
    VER(std::isnan(z/z)&&std::isnan(zf/zf)&&std::isnan(zl/zl)&&!std::isnan(z)); VER(std::isinf(-1/z)&&std::isinf(1/zf)&&std::isinf(1/zl)&&!std::isinf(z));
    VER(std::signbit(-z)&&std::signbit(-zf)&&std::signbit(-zl)&&!std::signbit(z)); VER(std::isfinite(z)&&!std::isfinite(1/z)&&std::isnormal(1.0)&&!std::isnormal(z));
    VER(std::fpclassify(z)==FP_ZERO&&std::fpclassify(1/z)==FP_INFINITE&&std::fpclassify(1.0L)==FP_NORMAL&&std::isunordered(z/z,1.0)); }
  VER(std::this_thread::get_id()!=std::thread::id());
  printf("RESULTADO 1-cpp20: %s (%d fallos)\n",fallos?"FALLO":"BIEN",fallos); return fallos!=0; }
