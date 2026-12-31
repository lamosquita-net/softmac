// Una madre que esconde una variable y una hija, en otro fichero, que no la ve: revisa-clases tiene que pararlo.
#import "madre.h"
@implementation Madre { int secreta; } - (id)init { if ((self = [super init])) secreta = 7; return self; } - (int)secreto { return secreta; } @end
