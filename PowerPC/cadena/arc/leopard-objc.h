// Lo que el SDK 10.5 no declara y piden los literales y los subíndices de Objective-C. Va antes que nada (-include).
#ifndef FLYWEB_LEOPARD_OBJC_H
#define FLYWEB_LEOPARD_OBJC_H
#ifdef __OBJC__
#import <Foundation/Foundation.h>
#undef YES
#undef NO
#define YES __objc_yes
#define NO __objc_no
@interface NSArray FW_O (FlyWebIndices) - (FW_OBJ)objectAtIndexedSubscript:(NSUInteger)i; @end
@interface NSMutableArray (FlyWebIndices) - (void)setObject:(id)o atIndexedSubscript:(NSUInteger)i; @end
@interface NSDictionary FW_KO (FlyWebIndices) - (FW_OBJ)objectForKeyedSubscript:(id)k; @end
@interface NSMutableDictionary (FlyWebIndices) - (void)setObject:(id)o forKeyedSubscript:(id)k; @end
#endif
#endif
