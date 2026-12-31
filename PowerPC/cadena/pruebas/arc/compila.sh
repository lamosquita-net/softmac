#!/bin/bash
# ¿Qué admite nuestro clang con ARC y el entorno Objective-C antiguo de 32 bits? Compila cada caso y deja el lote del G5 en $1.
set -uo pipefail
P=$(cd "$(dirname "$0")" && pwd); S=${1:?carpeta de salida}; export G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena}; mkdir -p "$S/casos"
K=$P/../../ppc-clang++; T=$G5/cadena/bin/powerpc-apple-darwin9
# El «driver» no deja usar -fobjc-arc por debajo de 10.6 ni el entorno antiguo de 10.5. Con -Xclang y «fragile-10.7» sí genera el código.
ARC=(-std=c++20 -fobjc-exceptions -Xclang -fobjc-runtime=macosx-fragile-10.7 -Xclang -fobjc-arc -Xclang -fobjc-arc-exceptions -Xclang -fobjc-subscripting-legacy-runtime)
echo "-fobjc-arc a secas: $("$K" -fobjc-arc -c -x objective-c++ /dev/null -o /dev/null 2>&1 | head -1)"
caso() { local n=$1 c=$2; printf '#include "%s/cabecera.h"\n#include <vector>\n%s\n' "$P" "$c" > "$S/casos/$n.mm"
  if "$K" -O2 "${ARC[@]}" -Werror=objc-property-implementation -c "$S/casos/$n.mm" -o "$S/casos/$n.o" 2> "$S/casos/$n.err"; then echo "BIEN  $n"
  else echo "NO    $n: $(grep -m1 'error:' "$S/casos/$n.err" | sed 's/.*error: //')"; fi; }
I='@interface C:NSObject'; M='@implementation C'
caso 'locales y retorno' 'id f(){ NSMutableArray*a=[[NSMutableArray alloc] init]; [a addObject:@"x"]; return a; }'
caso '@autoreleasepool' 'void f(){ @autoreleasepool { NSLog(@"x"); } }'
caso '__weak local' 'id f(id o){ __weak id w=o; return w; }'
caso 'variable en @interface' "$I{ NSString*s; } -(id)s; @end $M -(id)s{return s;} @end"
caso 'variable __weak en @interface' "$I{ __weak id s; } -(id)s; @end $M -(id)s{return s;} @end"
caso 'variable de C++ en @interface' "$I{ std::vector<int> v; } @end $M -(int)n{return (int)v.size();} @end"
caso 'variable en @implementation' "$I @end $M { NSString*_s; } -(id)s{return _s;} @end"
caso 'variable en una extensión' "$I @end @interface C(){ NSString*_s; } @end $M -(id)s{return _s;} @end"
caso '@property con su variable' "$I{ NSString*_p; } @property(nonatomic,copy) NSString*p; @end $M @synthesize p=_p; @end"
caso '@property sin variable, con @synthesize' "$I @property(nonatomic,strong) NSString*p; @end $M @synthesize p=_p; @end"
caso '@property automática' "$I @property(nonatomic,strong) NSString*p; @end $M @end"
caso '@property weak con su variable' "$I{ __weak id _p; } @property(nonatomic,weak) id p; @end $M @synthesize p=_p; @end"
caso 'struct de C++ con objetos' 'struct S{ NSString*s; __weak id w; }; std::vector<S> v; void f(id o){ v.push_back({@"a",o}); }'
caso 'puentes con CoreFoundation' 'CFStringRef f(NSString*s){ return (__bridge_retained CFStringRef)s; } NSString*g(CFStringRef c){ return (__bridge_transfer NSString*)c; }'
caso 'bloques' 'typedef void(^B)(void); B f(id o){ __weak id w=o; return ^{ NSLog(@"%@ %@",o,w); }; }'
caso '@try y @finally' 'int f(id o){ @try{ id x=[o copy]; NSLog(@"%@",x);} @catch(NSException*e){ return 1; } @finally { NSLog(@"f"); } return 0; }'
caso 'try de C++' 'void h(); int f(id o){ id x=[o copy]; try{ h(); NSLog(@"%@",x);} catch(...){ return 1;} return 0; }'
caso 'literales @[] @{} @YES' 'id f(){ return @{@"a":@[@1,@YES,@2.5]}; }'
caso 'subíndices' 'id f(NSArray*a,NSDictionary*d){ return @[a[0],d[@"k"]]; }'
caso 'for-in' 'int f(NSArray*a){ int n=0; for(NSString*s in a) n+=[s length]; return n; }'
caso '@synchronized' 'void f(id o){ @synchronized(o){ NSLog(@"%@",o);} }'
caso 'NSError**' 'BOOL g(NSError*__autoreleasing*e); id f(){ NSError*e=nil; g(&e); return e; }'
caso 'objc_direct' '__attribute__((objc_direct_members)) @interface C:NSObject -(int)n; @end @implementation C -(int)n{return 1;} @end int f(C*c){return [c n];}'
caso '@available' 'int f(){ if(@available(macOS 10.13,*)) return 1; return 0; }'
caso 'NSArray<NSString*>*' 'NSArray<NSString*>*g(){return nil;}'
echo; echo "Funciones que piden esos casos y que no están en Leopard:"
for l in libobjc.A libSystem.B; do "$T-nm" -arch ppc7400 -g "$G5/sdk/MacOSX10.5.sdk/usr/lib/$l.dylib" 2>/dev/null || "$T-nm" -arch ppc -g "$G5/sdk/MacOSX10.5.sdk/usr/lib/$l.dylib"; done | awk '{print $NF}' | sort -u > "$S/leopard.txt"
for o in "$S"/casos/*.o; do "$T-nm" -u "$o"; done | awk '{print $NF}' | grep -E '^_(objc_|_NSConc|_isPl)' | sort -u | grep -vxFf "$S/leopard.txt" | tr '\n' ' '; echo
printf '_main\n' > "$S/exporta.txt"; mkdir -p "$S/lote"
for O in O0 O2; do
  "$K" -$O "${ARC[@]}" -ffile-prefix-map="$G5"=. -c "$P/arc.mm" -o "$S/arc-$O.o" && "$K" -$O -fobjc-exceptions -ffile-prefix-map="$G5"=. -c "$P/sondeo.mm" -o "$S/sondeo-$O.o" &&
  "$T-g++" -mmacosx-version-min=10.5 -o "$S/lote/arc-$O" "$S/arc-$O.o" "$S/sondeo-$O.o" -nodefaultrpaths -static-libstdc++ -static-libgcc "-Wl,-exported_symbols_list,$S/exporta.txt" -framework Foundation -lobjc && "$T-strip" -S "$S/lote/arc-$O"
done
if LC_ALL=C grep -a -r -l "$HOME" "$S/lote"; then echo "FALLO: esos programas llevan rutas de esta máquina"; exit 1; fi
