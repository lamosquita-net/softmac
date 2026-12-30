#!/usr/bin/env python3
"""Adapta gin y Blink de FlyWeb 1.15.2 (Chromium 116) a la API de V8 13.6.
Uso: union-136.py <src origen> <carpeta destino>   Escribe en destino solo los ficheros que cambia.
Cada sustitución debe encontrarse exactamente una vez: si no, se para."""
import os, re, sys
src, dst = sys.argv[1:3]
def leer(f): return open(os.path.join(src, f), encoding='utf-8').read()
def escribir(f, t):
    p = os.path.join(dst, f); os.makedirs(os.path.dirname(p), exist_ok=True)
    open(p, 'w', encoding='utf-8').write(t); print('cambia', f)
def cambia(f, *pares):
    t = leer(f)
    for a, b in pares:
        n = t.count(a)
        if n != 1: sys.exit(f'{f}: {n} veces: {a[:90]!r}')
        t = t.replace(a, b)
    escribir(f, t)
R = 'third_party/blink/renderer/'

# 13.6 (e0ae83721): el CppHeap se entrega al crear el isolate.
cambia('gin/isolate_holder.cc',
 ('#include "v8/include/v8-isolate.h"\n', '#include "v8/include/v8-cppgc.h"\n#include "v8/include/v8-isolate.h"\n'),
 ('    v8::AddHistogramSampleCallback add_histogram_sample_callback) {\n  params->create',
  '    v8::AddHistogramSampleCallback add_histogram_sample_callback,\n    std::unique_ptr<v8::CppHeap> cpp_heap) {\n  params->create'),
 ('  params->array_buffer_allocator = g_array_buffer_allocator;\n  return params;',
  '  params->array_buffer_allocator = g_array_buffer_allocator;\n  // V8 takes ownership of the CppHeap.\n  params->cpp_heap = cpp_heap.release();\n  return params;'),
 ('    v8::AddHistogramSampleCallback add_histogram_sample_callback)\n    : IsolateHolder(',
  '    v8::AddHistogramSampleCallback add_histogram_sample_callback,\n    std::unique_ptr<v8::CppHeap> cpp_heap)\n    : IsolateHolder('),
 ('                                             add_histogram_sample_callback),\n',
  '                                             add_histogram_sample_callback,\n                                             std::move(cpp_heap)),\n'),
 ('  //  TODO(https://crbug.com/1347092): Refactor such that caller need not\n  //  provide params when creating a snapshot.\n', ''),
 ('    // Note SnapshotCreator calls isolate->Enter() in its construction.\n',
  '    // SnapshotCreator initializes the Isolate using the CreateParams and calls\n    // isolate->Enter() in its construction. The Isolate is still owned by the\n    // IsolateHolder.\n    params->external_references = g_reference_table;\n'),
 ('std::make_unique<v8::SnapshotCreator>(isolate_, g_reference_table)', 'std::make_unique<v8::SnapshotCreator>(isolate_, *params)'))
cambia('gin/public/isolate_holder.h',
 ('      v8::AddHistogramSampleCallback add_histogram_sample_callback = nullptr);',
  '      v8::AddHistogramSampleCallback add_histogram_sample_callback = nullptr,\n      std::unique_ptr<v8::CppHeap> cpp_heap = {});'),
 ('#include "v8/include/v8-callbacks.h"\n', '#include "v8/include/v8-callbacks.h"\n#include "v8/include/v8-cppgc.h"\n'))

H = R + 'platform/heap/thread_state.'
cambia(H + 'cc',
 ("""      : v8::EmbedderRootsHandler(v8::EmbedderRootsHandler::RootHandling::
                                     kDontQueryEmbedderForAnyReference),
        isolate_(isolate) {}

  bool IsRoot(const v8::TracedReference<v8::Value>& handle) final {
    NOTREACHED_NORETURN();
  }
""", '      : isolate_(isolate) {}\n'),
 ('  isolate->AttachCppHeap(cpp_heap_.get());\n  CHECK_EQ(cpp_heap_.get(), isolate->GetCppHeap());\n',
  '  CHECK(!owning_cpp_heap_);\n  CHECK_EQ(cpp_heap_, isolate->GetCppHeap());\n'),
 ("""  CHECK_EQ(cpp_heap_.get(), isolate_->GetCppHeap());
  isolate_->DetachCppHeap();
  isolate_->SetEmbedderRootsHandler(nullptr);
  isolate_ = nullptr;
}
""", """  CHECK(!owning_cpp_heap_);
  CHECK_EQ(cpp_heap_, isolate_->GetCppHeap());
  isolate_->SetEmbedderRootsHandler(nullptr);
  isolate_ = nullptr;
  cpp_heap_ = nullptr;
}

std::unique_ptr<v8::CppHeap> ThreadState::ReleaseCppHeap() {
  return std::move(owning_cpp_heap_);
}

void ThreadState::SetCppHeap(std::unique_ptr<v8::CppHeap> cpp_heap) {
  CHECK(!owning_cpp_heap_);
  CHECK(!cpp_heap_);
  CHECK(!isolate_);
  owning_cpp_heap_ = std::move(cpp_heap);
  cpp_heap_ = owning_cpp_heap_.get();
}

namespace {
void RecoverCppHeap(std::unique_ptr<v8::CppHeap> cpp_heap) {
  ThreadState::Current()->SetCppHeap(std::move(cpp_heap));
}
}  // namespace

void ThreadState::RecoverCppHeapAfterIsolateTearDown() {
  isolate_->SetReleaseCppHeapCallbackForTesting(RecoverCppHeap);
}
"""),
 ('    : cpp_heap_(v8::CppHeap::Create(', '    : owning_cpp_heap_(v8::CppHeap::Create('),
 ('CustomSpaces::CreateCustomSpaces()))),\n', 'CustomSpaces::CreateCustomSpaces()))),\n      cpp_heap_(owning_cpp_heap_.get()),\n'),
 ('  cpp_heap_->Terminate();\n', '  owning_cpp_heap_.reset();\n'))
cambia(H + 'h',
 ('  void DetachFromIsolate();\n', '  void DetachFromIsolate();\n  // Releases ownership of the CppHeap, which moves to the v8::Isolate.\n  std::unique_ptr<v8::CppHeap> ReleaseCppHeap();\n'),
 ('  static ThreadState* AttachCurrentThreadForTesting(v8::Platform*);\n',
  '  static ThreadState* AttachCurrentThreadForTesting(v8::Platform*);\n\n  void RecoverCppHeapAfterIsolateTearDown();\n  void SetCppHeap(std::unique_ptr<v8::CppHeap> cpp_heap);\n'),
 ('  std::unique_ptr<v8::CppHeap> cpp_heap_;\n',
  '  // Owned here only until the v8::Isolate is created, which then takes it.\n  std::unique_ptr<v8::CppHeap> owning_cpp_heap_;\n  // Always points to the current CppHeap, whoever owns it.\n  v8::CppHeap* cpp_heap_;\n'))

P = R + 'platform/bindings/v8_per_isolate_data.'
cambia(P + 'cc',
 ('    v8::AddHistogramSampleCallback add_histogram_sample_callback)\n    : v8_context',
  '    v8::AddHistogramSampleCallback add_histogram_sample_callback,\n    std::unique_ptr<v8::CppHeap> cpp_heap)\n    : v8_context'),
 ('          add_histogram_sample_callback),\n', '          add_histogram_sample_callback,\n          std::move(cpp_heap)),\n'),
 ('    v8::AddHistogramSampleCallback add_histogram_sample_callback) {\n  TRACE',
  '    v8::AddHistogramSampleCallback add_histogram_sample_callback,\n    std::unique_ptr<v8::CppHeap> cpp_heap) {\n  TRACE'),
 ('                           add_histogram_sample_callback);\n', '                           add_histogram_sample_callback, std::move(cpp_heap));\n'))
cambia(P + 'h',
 ('                                 v8::AddHistogramSampleCallback);', '                                 v8::AddHistogramSampleCallback,\n                                 std::unique_ptr<v8::CppHeap>);'),
 ('\n                   v8::AddHistogramSampleCallback);', '\n                   v8::AddHistogramSampleCallback,\n                   std::unique_ptr<v8::CppHeap>);'),
 # El depurador se destruye después del isolate: los finalizadores del CppHeap lo usan.
 ('  // This isolate_holder_ must be', '  // Must outlive isolate_holder_: destroying the isolate now runs the CppHeap\n  // finalizers, and AsyncTaskContext loads the ThreadDebugger in its destructor.\n  std::unique_ptr<ThreadDebugger> thread_debugger_;\n\n  // This isolate_holder_ must be'),
 ('  Vector<base::OnceClosure> end_of_scope_tasks_;\n  std::unique_ptr<ThreadDebugger> thread_debugger_;\n', '  Vector<base::OnceClosure> end_of_scope_tasks_;\n'))
cambia(R + 'bindings/core/v8/v8_initializer.cc',
 ('snapshot_mode, create_histogram_callback,\n      add_histogram_sample_callback);',
  'snapshot_mode, create_histogram_callback,\n      add_histogram_sample_callback, ThreadState::Current()->ReleaseCppHeap());'))
cambia(R + 'core/workers/worker_backing_thread.cc',
 ('kDontUseSnapshot, nullptr,\n      nullptr);', 'kDontUseSnapshot, nullptr,\n      nullptr, ThreadState::Current()->ReleaseCppHeap());'),
 ('  backing_thread_->ShutdownOnThread();\n\n', '\n'),
 ('  V8PerIsolateData::Destroy(isolate_);\n  isolate_ = nullptr;\n',
  '  V8PerIsolateData::Destroy(isolate_);\n  isolate_ = nullptr;\n\n  // Shutdown scheduler and GCSupport at the very end: Isolate shutdown invokes\n  // all Oilpan pre-finalizers and finalizers.\n  backing_thread_->ShutdownOnThread();\n'),
 ('#include "third_party/blink/renderer/platform/runtime_enabled_features.h"\n',
  '#include "third_party/blink/renderer/platform/heap/thread_state.h"\n#include "third_party/blink/renderer/platform/runtime_enabled_features.h"\n'))

# 13.2: SetRAILMode y UpdateLoadStartTime pasan a SetIsLoading.
f = R + 'platform/scheduler/main_thread/main_thread_scheduler_impl.cc'
t = leer(f)
t, n = re.subn(r'v8::RAILMode RAILModeToV8RAILMode\(.*?\n}\n\n', '', t, flags=re.S)
a = 'isolate()->SetRAILMode(RAILModeToV8RAILMode(new_policy.rail_mode()));'
b = 'isolate()->UpdateLoadStartTime();'
if (n, t.count(a), t.count(b)) != (1, 1, 1): sys.exit(f)
escribir(f, t.replace(a, 'isolate()->SetIsLoading(new_policy.rail_mode() == RAILMode::kLoad);').replace(b, 'isolate()->SetIsLoading(true);'))

# 13.4: dos sobrecargas con NoAllocDirectCall y el mismo número de argumentos tumban el renderer.
W = [R + 'modules/webgl/webgl_rendering_context_base.idl', R + 'modules/webgl/webgl2_rendering_context_base.idl']
OP = re.compile(r'(\[[^\[\]]*\]\s*)?[\w?<>]+\s+(\w+)\(', re.S)
textos = [leer(w) for w in W]; veces = {}
for t in textos:
    for m in re.finditer(r'\[NoAllocDirectCall[^\]]*\]\s*[\w?<>]+\s+(\w+)\(', t): veces[m[1]] = veces.get(m[1], 0) + 1
rep = {k for k, v in veces.items() if v > 1}
print('sobrecargas sin NoAllocDirectCall:', len(rep), ' '.join(sorted(rep)))
for w, t in zip(W, textos):
    t2 = re.sub(r'\[NoAllocDirectCall\]\s*([\w?<>]+\s+(\w+)\()', lambda m: m[1] if m[2] in rep else m[0], t)
    quedan = [m[1] for m in re.finditer(r'\[NoAllocDirectCall[^\]]*\]\s*[\w?<>]+\s+(\w+)\(', t2) if m[1] in rep]
    if quedan: sys.exit(f'{w}: quedan {quedan}')
    if t2 != t: escribir(w, t2)

# El clang 17 de la 116 da -Wshadow (error) en los enum locales de wasm/value-type.h; los clang nuevos, no.
cambia('v8/BUILD.gn',
 ("""  if (is_clang) {
    cflags += [ "-Wunreachable-code" ]
""", """  if (is_clang) {
    cflags += [ "-Wunreachable-code" ]

    # FlyWeb: clang 17 (Chromium 116) flags the unscoped enumerators that
    # src/wasm/value-type.h repeats inside a class; newer clangs do not.
    cflags += [ "-Wno-shadow" ]
"""))
