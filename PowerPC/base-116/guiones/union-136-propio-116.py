#!/usr/bin/env python3
"""Lo que la base 116 necesita para V8 13.6 y la 128 ya traía hecho.
Uso: union-136-propio-116.py <src origen> <carpeta destino>
1. FunctionCallbackInfo::Holder() ya no existe: en funciones se usa This(); en propiedades sigue Holder().
2. FastApiTypedArray ya no existe: sin sobrecargas rápidas de WebGL (union-136.py) nadie lo usa."""
import os, re, sys, glob
src, dst = sys.argv[1:3]
R = 'third_party/blink/renderer/'
def escribir(f, t):
    p = os.path.join(dst, f); os.makedirs(os.path.dirname(p), exist_ok=True)
    open(p, 'w', encoding='utf-8').write(t)
def leer(f): return open(os.path.join(src, f), encoding='utf-8').read()

PAT = re.compile(r'(\w*CallbackInfo)\s*(<[^&;{}]*?>)?\s*&|([>.]\s*)Holder\(\)')
ficheros = []
for base, exts in (('gin', None), (R, None), ('content/renderer', None), ('extensions/renderer', None), ('third_party/pdfium/fxjs', None)):
    for d, _, fs in os.walk(os.path.join(src, base)):
        ficheros += [os.path.relpath(os.path.join(d, x), src) for x in fs if x.endswith(('.h', '.cc', '.cpp'))]
for f in sorted(ficheros):
    try: t = leer(f)
    except UnicodeDecodeError: continue
    if 'Holder()' not in t or 'CallbackInfo' not in t: continue
    clase = None; cambios = []; dudas = 0
    for m in PAT.finditer(t):
        if m[1]:
            clase = m[1]; continue
        antes = t[max(0, m.start() - 40):m.start()]
        if re.search(r'info_for_function_-$', antes): cambios.append(m)
        elif re.search(r'info_for_property_-$', antes): pass
        elif re.search(r'\binfo$', antes):
            if clase == 'FunctionCallbackInfo': cambios.append(m)
            elif clase == 'CallbackInfo':
                dudas += 1; print('GENERICO', f, t[:m.start()].count('\n') + 1)
    if cambios:
        for m in reversed(cambios): t = t[:m.start()] + m[3] + 'This()' + t[m.end():]
        escribir(f, t); print(len(cambios), f)

# Plantillas que reciben los dos tipos.
def cambia(f, *pares):
    p = os.path.join(dst, f); t = open(p, encoding='utf-8').read() if os.path.exists(p) else leer(f)
    for a, b in pares:
        if t.count(a) != 1: sys.exit(f'{f}: {t.count(a)} veces: {a[:80]!r}')
        t = t.replace(a, b)
    escribir(f, t); print('cambia', f)
cambia(R + 'platform/bindings/v8_binding.h',
 ('// Dictionary\ntemplate <class CallbackInfo>\n', '''// FlyWeb: V8 13.2 removed FunctionCallbackInfo::Holder(); This() is the
// receiver there, and Holder() still is for property callbacks.
inline v8::Local<v8::Object> CallbackReceiver(
    const v8::FunctionCallbackInfo<v8::Value>& info) {
  return info.This();
}
template <typename T>
v8::Local<v8::Object> CallbackReceiver(
    const v8::PropertyCallbackInfo<T>& info) {
  return info.Holder();
}

// Dictionary
template <class CallbackInfo>
'''),
 ('  V8SetReturnValue(info, ToV8(value, info.Holder(), info.GetIsolate()));', '  V8SetReturnValue(info,\n                   ToV8(value, CallbackReceiver(info), info.GetIsolate()));'))
cambia(R + 'bindings/core/v8/custom/v8_window_custom.cc',
 ('static void LocationAttributeGet(const CallbackInfo& info) {\n  v8::Local<v8::Object> holder = info.Holder();',
  'static void LocationAttributeGet(const CallbackInfo& info) {\n  v8::Local<v8::Object> holder = CallbackReceiver(info);'))
cambia(R + 'core/typed_arrays/nadc_typed_array_view.h',
 ('''  // NOLINTNEXTLINE(google-explicit-constructor)
  template <typename U>
  NADCTypedArrayView(const v8::FastApiTypedArray<U>& rhs)
      : size_(rhs.length()) {
    U* data = nullptr;
    bool is_aligned = rhs.getStorageIfAligned(&data);
    DCHECK(is_aligned);
    data_ = data;
  }

''', ''), ('#include "v8/include/v8-fast-api-calls.h"\n', ''))

# -Wshorten-64-to-32 en el objetivo que compila mksnapshot: NumberOfElementsImpl devuelve size_t.
cambia('v8/src/objects/elements.cc',
 ("""        nof_elements =
            Subclass::NumberOfElementsImpl(isolate, *object, *backing_store);
""", """        nof_elements = static_cast<uint32_t>(
            Subclass::NumberOfElementsImpl(isolate, *object, *backing_store));
"""))
