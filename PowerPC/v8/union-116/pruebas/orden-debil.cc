// Carrera entre crear un objeto y el marcador concurrente de cppgc (crbug 511218177), con el ObjectStartBitmap de verdad de V8.
// Un hilo apunta el comienzo del objeto en el mapa de bits y publica un puntero al medio del objeto, como Member. El otro lee el puntero y
// busca la cabecera. Si el puntero se ve antes que el bit, sale la cabecera de otro objeto.
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/mman.h>
#include <sys/time.h>
#include <atomic>
#include <new>
#include "src/heap/cppgc/object-start-bitmap.h"

using cppgc::internal::AccessMode;
using cppgc::internal::ConstAddress;
using cppgc::internal::kAllocationGranularity;
using cppgc::internal::kPageSize;
using Mapa = cppgc::internal::PlatformAwareObjectStartBitmap;

constexpr int kPaginas = 16, kMax = 16 * 2048;
static char* paginas;
static Mapa* mapa[kPaginas];
static char* huecos;                       // aquí se publican los punteros
static int casos, salto_celda, salto_hueco, modo;  // colocación en memoria
static std::atomic<unsigned> vuelta{0}, listo{0}, hecho{0};
static volatile int basura;
static std::atomic<bool> fin{false};
static unsigned long long vistos, malos;

static double ahora() { timeval t; gettimeofday(&t, 0); return t.tv_sec + t.tv_usec * 1e-6; }
static std::atomic<char*>* hueco(int i) { return reinterpret_cast<std::atomic<char*>*>(huecos + size_t(i) * salto_hueco); }
// Objeto i: en la celda i*salto del mapa, a partir de la 256 para no pisar el propio mapa. En el primer grano de cada celda hay siempre
// otro objeto: es el que se encuentra por error.
static char* objeto(int i) {
  int celda = i * salto_celda, pagina = celda / 1700;
  return paginas + pagina * kPageSize + (size_t(256 + celda % 1700) * 8 + 3) * kAllocationGranularity;
}
static void preparar() {
  for (int p = 0; p < kPaginas; p++) mapa[p]->Clear();
  for (int i = 0; i < casos; i++) {
    char* o = objeto(i);
    mapa[(o - paginas) / kPageSize]->SetBit<AccessMode::kNonAtomic>(reinterpret_cast<ConstAddress>(o - 3 * kAllocationGranularity));
    hueco(i)->store(nullptr, std::memory_order_relaxed);
  }
}
static void escribe() {
  for (int i = 0; i < casos; i++) {
    char* o = objeto(i);
    mapa[(o - paginas) / kPageSize]->SetBit<AccessMode::kAtomic>(reinterpret_cast<ConstAddress>(o));
    hueco(i)->store(o + 2 * kAllocationGranularity, std::memory_order_relaxed);
  }
}
static void* lee(void*) {
  for (unsigned v = 1;; v++) {
    while (vuelta.load(std::memory_order_acquire) != v) if (fin.load()) return 0;
    // Con el mapa ya en la caché de este procesador, al otro le cuesta más escribir el bit que el puntero: es cuando se adelanta.
    for (int i = 0; i < casos; i++) { char* o = objeto(i); basura = basura + mapa[(o - paginas) / kPageSize]->CheckBit<AccessMode::kAtomic>(reinterpret_cast<ConstAddress>(o)); }
    listo.store(v, std::memory_order_seq_cst);
    // Modo 0: detrás del que escribe, insistiendo. 1: al revés, una sola lectura. 2: salteado, una sola lectura.
    const int veces = modo ? 1 : 64;
    for (int j = 0; j < casos; j++) {
      const int i = modo == 1 ? casos - 1 - j : modo == 2 ? int(j * 4099LL % casos) : j;
      char* p = nullptr;
      for (int n = 0; n < veces && !p; n++) p = hueco(i)->load(std::memory_order_relaxed);
      if (!p) continue;
      vistos++;
      Mapa* m = mapa[(p - paginas) / kPageSize];
      if (reinterpret_cast<char*>(m->FindHeader<AccessMode::kAtomic>(reinterpret_cast<ConstAddress>(p))) != p - 2 * kAllocationGranularity) malos++;
    }
    hecho.store(v, std::memory_order_release);
  }
}
// ¿Se ven cambiadas de orden dos escrituras de un mismo procesador? Uno escribe x=1, y=2; el otro, y=1, x=2. Que acaben las dos en 1 es
// imposible si cada uno escribe en orden.
static std::atomic<int>*cx, *cy; static int lineas; static int forma;
static const char* const formas[] = {"release (sin arreglar)", "seq_cst (c055ccbcde)", "exchange acq_rel (faa4a23b32)", "release y barrera detras (FlyWeb)"};
static void dos(std::atomic<int>* a, std::atomic<int>* b) {
  for (int i = 0; i < lineas; i++) {
    if (forma == 1) a[i * 64].store(1, std::memory_order_seq_cst);
    else if (forma == 2) a[i * 64].exchange(1, std::memory_order_acq_rel);
    else a[i * 64].store(1, std::memory_order_release);
    if (forma == 3) std::atomic_thread_fence(std::memory_order_release);
    b[i * 64].store(2, std::memory_order_relaxed);
  }
}
static void* otro(void*) {
  for (unsigned v = 1;; v++) {
    while (vuelta.load(std::memory_order_acquire) != v) if (fin.load()) return 0;
    listo.store(v, std::memory_order_seq_cst); dos(cy, cx); hecho.store(v, std::memory_order_release);
  }
}
static void escrituras(double seg) {
  lineas = 512; cx = reinterpret_cast<std::atomic<int>*>(huecos); cy = cx + lineas * 64 + 32 * 33;
  for (forma = 0; forma < 4; forma++) { fin = false; vuelta = listo = hecho = 0;
    pthread_t h; pthread_create(&h, 0, otro, 0); unsigned long long pares = 0, cambiados = 0; double t = ahora();
    for (unsigned v = 1; ahora() - t < seg; v++) {
      for (int i = 0; i < lineas; i++) { cx[i * 64].store(0); cy[i * 64].store(0); }
      vuelta.store(v); while (listo.load() != v) {}
      dos(cx, cy); while (hecho.load() != v) {}
      std::atomic_thread_fence(std::memory_order_seq_cst);
      for (int i = 0; i < lineas; i++) { pares++; cambiados += cx[i * 64].load() == 1 && cy[i * 64].load() == 1; }
    }
    fin = true; pthread_join(h, 0);
    printf("escrituras cambiadas de orden, %s: %llu de %llu\n", formas[forma], cambiados, pares); fflush(stdout);
  }
}
// Uso: orden-debil [segundos por colocación]; con «orden» detrás, solo la medida de las escrituras.
int main(int c, char** a) {
  double seg = c > 1 ? atof(a[1]) : 5;
  char* bruto = static_cast<char*>(mmap(0, (kPaginas + 1) * kPageSize, PROT_READ | PROT_WRITE, MAP_ANON | MAP_PRIVATE, -1, 0));
  paginas = reinterpret_cast<char*>((reinterpret_cast<uintptr_t>(bruto) + kPageSize - 1) & ~uintptr_t(kPageSize - 1));
  for (int p = 0; p < kPaginas; p++) mapa[p] = new (paginas + p * kPageSize) Mapa;
  huecos = static_cast<char*>(mmap(0, size_t(kMax) * 512, PROT_READ | PROT_WRITE, MAP_ANON | MAP_PRIVATE, -1, 0));
  if (c > 2) { escrituras(seg); return 0; }
  pthread_t l; pthread_create(&l, 0, lee, 0);
  unsigned long long tv = 0, tm = 0; unsigned v = 0;
  // Celda del mapa y separación entre punteros, en bytes de una máquina de 32 bits.
  static const int colocacion[][2] = {{1, 4}, {1, 128}, {1, 260}, {16, 128}, {16, 388}, {128, 4}, {128, 128}, {128, 388}};
  for (modo = 0; modo < 3; modo++) for (auto& k : colocacion) {
    salto_celda = k[0]; salto_hueco = k[1] * sizeof(void*) / 4; casos = kPaginas * 1700 / salto_celda - 1; if (casos > 8192) casos = 8192;
    vistos = malos = 0; double t = ahora(); unsigned v0 = v;
    while (ahora() - t < seg) {
      preparar(); v++;
      vuelta.store(v, std::memory_order_seq_cst);
      while (listo.load(std::memory_order_acquire) != v) {}
      escribe();
      while (hecho.load(std::memory_order_acquire) != v) {}
    }
    printf("modo %d celda %3d hueco %3d: %u vueltas, %llu objetos leidos, %llu cabeceras equivocadas\n", modo, k[0], k[1], v - v0, vistos, malos);
    fflush(stdout); tv += vistos; tm += malos;
  }
  fin = true; pthread_join(l, 0);
  // Coste de apuntar un objeto, sin nadie leyendo.
  salto_celda = 1; casos = 8192; double t = ahora(); int n = 0;
  for (; n < 400; n++) for (int i = 0; i < casos; i++) { char* o = objeto(i); mapa[(o - paginas) / kPageSize]->SetBit<AccessMode::kAtomic>(reinterpret_cast<ConstAddress>(o)); }
  printf("apuntar: %.1f ns por objeto\n", (ahora() - t) * 1e9 / (double(n) * casos));
  escrituras(seg);
  printf("%s %llu de %llu\n", tm ? "FALLO" : "BIEN", tm, tv);
  return tm != 0;
}
