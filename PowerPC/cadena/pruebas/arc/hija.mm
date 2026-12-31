#import "madre.h"
#include <cstdio>
@interface Hija : Madre { @public int suya; } @end
@implementation Hija @end
int main() { @autoreleasepool { Hija *h = [[Hija alloc] init]; h->suya = 99; printf("la madre lee %d (debe 7)\n", [h secreto]); return [h secreto] != 7; } }
