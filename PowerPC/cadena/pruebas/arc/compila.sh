#!/bin/bash
# ARC en Leopard de 32 bits: compila cada caso, comprueba que lo peligroso se rechaza y deja el lote del G5 en $1.
set -uo pipefail
P=$(cd "$(dirname "$0")" && pwd); S=${1:?carpeta de salida}; export G5=${G5:-$HOME/proyectos/softmac/temp/g5-cadena-definitiva}; mkdir -p "$S/casos"
K=$P/../../ppc-clang++; T=$G5/cadena/bin/powerpc-apple-darwin9
D=$G5/cadena/flyweb; mal=0
ARC=(-std=c++20 -fobjc-exceptions -fobjc-arc -fobjc-fragile-hidden-ivars -fobjc-ignore-class-type-args -fblocks -Werror=objc-property-implementation -include "$D/leopard-objc.h")
caso() { local n=$1 c=$2; printf '#include <vector>\n%s\n' "$c" > "$S/casos/$n.mm"
  if "$K" -O2 "${ARC[@]}" -c "$S/casos/$n.mm" -o "$S/casos/$n.o" 2> "$S/casos/$n.err"; then echo "BIEN  $n"
  else mal=1; echo "NO    $n: $(grep -m1 'error:' "$S/casos/$n.err" | sed 's/.*error: //')"; fi; }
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
caso 'elemento con su tipo' 'int f(NSArray<NSArray<NSString*>*>*a, NSDictionary<NSString*,NSString*>*d){ return a[0][1].length + d[@"k"].length + a.lastObject.count; }'
caso 'clase con parámetros que el SDK no tiene' 'NSHashTable<NSString*>*g(){return nil;}'
# Lo que tiene que dar error: variables ocultas cuando ya se ha usado una hija, y todo ello sin la opción.
no() { local n=$1 e=$2 c=$3; shift 3; printf '#import <Foundation/Foundation.h>\n%s\n' "$c" > "$S/casos/no.mm"
  if "$K" -O2 "${ARC[@]}" "$@" -c "$S/casos/no.mm" -o "$S/casos/no.o" 2> "$S/casos/no.err"; then mal=1; echo "FALLO se admite: $n"; elif grep -q "$e" "$S/casos/no.err"; then echo "BIEN  se rechaza: $n"; else mal=1; echo "FALLO otro error: $n"; head -3 "$S/casos/no.err"; fi; }
U="$I{ int a; } @end @interface H:C{ @public int h; } @end int f(H*x){ return x->h; }"
no 'variable en @implementation, con una hija ya usada' 'after its subclass' "$U $M { int o; } @end"
no 'variable en una extensión, con una hija ya usada' 'after its subclass' "$U @interface C(){ int o; } @end $M @end"
no 'propiedad automática, con una hija ya usada' 'after its subclass' "$I @property(nonatomic,strong) id p; @end @interface H:C{ @public int h; } @end int f(H*x){ return x->h; } $M @end"
no 'variable oculta sin la opción' 'inconsistent number' "$I @end $M { int o; } @end" -fno-objc-fragile-hidden-ivars
no 'propiedad automática sin la opción' 'property' "$I @property(nonatomic,strong) id p; @end $M @end" -fno-objc-fragile-hidden-ivars
no 'NSHashTable<NSString*> sin la opción' 'parameterized' 'NSHashTable<NSString*>*g(){return nil;}' -fno-objc-ignore-class-type-args
printf '_main\n' > "$S/exporta.txt"; mkdir -p "$S/lote"
SOLO=(-nodefaultrpaths -static-libstdc++ -static-libgcc "-Wl,-exported_symbols_list,$S/exporta.txt" -framework Foundation -lobjc)
for O in O0 O2; do for f in arc oculta hilos; do
  "$K" -$O "${ARC[@]}" -ffile-prefix-map="$G5"=. -ffile-prefix-map="$P"=arc -c "$P/$f.mm" -o "$S/$f-$O.o" &&
  "$T-g++" -mmacosx-version-min=10.5 -o "$S/lote/$f-$O" "$S/$f-$O.o" "$D/revisa-clases.o" "$D/libarc.a" "${SOLO[@]}" && "$T-strip" -S "$S/lote/$f-$O" && python3 -I "$D/revisa-clases.py" "$S/lote/$f-$O" || mal=1
done; done
# La carrera de las __weak, con el orden forzado. Sin ARC.
"$K" -O2 -fobjc-exceptions -c "$P/carrera.mm" -o "$S/carrera.o" && "$T-g++" -mmacosx-version-min=10.5 -o "$S/lote/carrera" "$S/carrera.o" "$D/libarc.a" "${SOLO[@]}" && "$T-strip" -S "$S/lote/carrera" || mal=1
# Una hija que no ve la variable que esconde su madre: el guion lo para al enlazar; sin él, la memoria se pisa.
for f in madre hija; do "$K" -O2 "${ARC[@]}" -c "$P/$f.mm" -o "$S/$f.o" || mal=1; done
"$T-g++" -mmacosx-version-min=10.5 -o "$S/lote/pisa-sin-revisar" "$S"/{madre,hija}.o "$D/libarc.a" "${SOLO[@]}"; "$T-g++" -mmacosx-version-min=10.5 -o "$S/lote/pisa-revisado" "$S"/{madre,hija}.o "$D/revisa-clases.o" "$D/libarc.a" "${SOLO[@]}"
"$T-strip" -S "$S"/lote/pisa-*; if python3 -I "$D/revisa-clases.py" "$S/lote/pisa-revisado"; then mal=1; echo "FALLO revisa-clases no lo ve"; else echo "BIEN  revisa-clases para el enlace"; fi
if LC_ALL=C grep -a -r -l "$HOME" "$S/lote"; then echo "FALLO: esos programas llevan rutas de esta máquina"; mal=1; fi
exit $mal
