#pragma once
#include "cxx.h"
#include <cstdint>
#include <memory>
#include <string>
#include <vector>
namespace r1 {
struct Ficha;
struct Banderas;
class Saco { public: void mete(rust::Str s, int64_t n); size_t cuenta() const; const std::string &texto() const; private: std::string t_; size_t n_ = 0; };
std::unique_ptr<Saco> saco();
rust::String falla(bool si);
Banderas banderas_cpp(const Banderas &x, bool da_vuelta);
bool es_par_cpp(int32_t n);
bool gira_cpp(bool &x);
uint32_t bits_cpp(const rust::Vec<bool> &v, rust::Slice<const bool> t);
void llena_cpp(rust::Vec<bool> &v, uint32_t n);
uint32_t hilo_cpp(uint32_t n);
int32_t vivos_cpp();
Ficha doble_ficha(const Ficha &f);
std::unique_ptr<std::vector<double>> numeros();
}
