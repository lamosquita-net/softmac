# NSArray<NSString *> y compañía: el SDK 10.5 es anterior a los parámetros de clase. Se declaran en nuestra copia privada, solo para clang, para
# que «lista[0].propiedad» compile como en el Mac moderno. Solo cambian los tipos que se devuelven; los argumentos siguen siendo «id».
# GCC ve lo mismo que antes. Uso: sdk-parametros.py MacOSX10.5.sdk. Se puede repetir; para si una cabecera no es la esperada.
import sys
D = sys.argv[1] + "/System/Library/Frameworks/Foundation.framework/Versions/C/Headers/"
MACROS = """
#ifndef FW_OBJ
#if defined(__clang__) && defined(__OBJC__)
#define FW_DE <__covariant ObjectType>
#define FW_DE2 <__covariant KeyType, __covariant ObjectType>
#define FW_O <ObjectType>
#define FW_K <KeyType>
#define FW_KO <KeyType, ObjectType>
#define FW_OBJ ObjectType
#else
#define FW_DE
#define FW_DE2
#define FW_O
#define FW_K
#define FW_KO
#define FW_OBJ id
#endif
#endif
"""
CAMBIOS = {
 "NSEnumerator.h": [("@interface NSEnumerator : ", "@interface NSEnumerator FW_DE : "), ("- (id)nextObject;", "- (FW_OBJ)nextObject;")],   # NSArray aún no está declarada aquí: allObjects se queda como estaba
 "NSArray.h": [("@interface NSArray : ", "@interface NSArray FW_DE : "), ("- (id)objectAtIndex:", "- (FW_OBJ)objectAtIndex:"), ("@interface NSArray (NSExtendedArray)", "@interface NSArray FW_O (NSExtendedArray)"),
   ("- (NSArray *)arrayByAdding", "- (NSArray FW_O *)arrayByAdding", 2), ("- (id)firstObjectCommon", "- (FW_OBJ)firstObjectCommon"), ("- (id)lastObject;", "- (FW_OBJ)lastObject;"),
   ("- (NSEnumerator *)", "- (NSEnumerator FW_O *)", 2), ("- (NSArray *)sorted", "- (NSArray FW_O *)sorted", 3), ("- (NSArray *)subarray", "- (NSArray FW_O *)subarray"), ("- (NSArray *)objectsAt", "- (NSArray FW_O *)objectsAt"),
   ("@interface NSMutableArray : NSArray", "@interface NSMutableArray FW_DE : NSArray FW_O")],
 "NSDictionary.h": [("@interface NSDictionary : ", "@interface NSDictionary FW_DE2 : "), ("- (id)objectForKey:", "- (FW_OBJ)objectForKey:"), ("- (NSEnumerator *)keyEnumerator", "- (NSEnumerator FW_K *)keyEnumerator"),
   ("@interface NSDictionary (NSExtendedDictionary)", "@interface NSDictionary FW_KO (NSExtendedDictionary)"), ("- (NSArray *)allKeys", "- (NSArray FW_K *)allKeys", 2), ("- (NSArray *)allValues", "- (NSArray FW_O *)allValues"),
   ("- (NSEnumerator *)objectEnumerator", "- (NSEnumerator FW_O *)objectEnumerator"), ("- (NSArray *)objectsForKeys", "- (NSArray FW_O *)objectsForKeys"), ("- (NSArray *)keysSorted", "- (NSArray FW_K *)keysSorted"),
   ("@interface NSMutableDictionary : NSDictionary", "@interface NSMutableDictionary FW_DE2 : NSDictionary FW_KO")],
 "NSSet.h": [("@interface NSSet : ", "@interface NSSet FW_DE : "), ("- (id)member:", "- (FW_OBJ)member:"), ("- (NSEnumerator *)", "- (NSEnumerator FW_O *)", 2), ("@interface NSSet (NSExtendedSet)", "@interface NSSet FW_O (NSExtendedSet)"),
   ("- (NSArray *)allObjects", "- (NSArray FW_O *)allObjects"), ("- (id)anyObject", "- (FW_OBJ)anyObject"), ("- (NSSet *)setBy", "- (NSSet FW_O *)setBy", 3),
   ("@interface NSMutableSet : NSSet", "@interface NSMutableSet FW_DE : NSSet FW_O"), ("@interface NSCountedSet : NSMutableSet", "@interface NSCountedSet FW_DE : NSMutableSet FW_O")],
}
for f, cambios in CAMBIOS.items():
    t = open(D + f, encoding="latin-1").read()
    if "FW_OBJ" in t: print("ya estaba:", f); continue
    for viejo, nuevo, *veces in cambios:
        if t.count(viejo) != (veces or [1])[0]: sys.exit(f"{f}: hay {t.count(viejo)} de {viejo!r}")
        t = t.replace(viejo, nuevo)
    i = t.index("#import"); open(D + f, "w", encoding="latin-1").write(t[:i] + MACROS.lstrip() + t[i:]); print("cambiada:", f)
