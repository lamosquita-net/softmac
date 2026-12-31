// Lo que el SDK 10.5 no trae y los literales y subíndices de clang necesitan. Va antes que nada.
#import <Foundation/Foundation.h>
#undef YES
#undef NO
#define YES __objc_yes
#define NO __objc_no
@interface NSArray (Indice) - (id)objectAtIndexedSubscript:(NSUInteger)i; @end
@interface NSDictionary (Indice) - (id)objectForKeyedSubscript:(id)k; @end
