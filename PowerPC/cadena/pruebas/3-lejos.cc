#include <cstdio>
#include <stdexcept>
#include <string>
extern "C" int vuelve_cerca(int);
void lanza_lejos(int x){ std::string s="lanzada lejos con "+std::to_string(x); if(vuelve_cerca(x)>0){ puts("lejos llamó a cerca y volvió"); throw std::logic_error(s); } }
