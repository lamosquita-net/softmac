// Va en libleopard.a, y no en leopard-objc.o, porque también la piden las bibliotecas que llevan //base y no llevan las clases de la capa.
#import <Foundation/Foundation.h>

// Lo usa base/mac/call_with_eh_frame.cc: una excepción de Objective-C no sale de aquí hacia el bucle de Cocoa.
void FlyWebCallNoExceptions(void (^b)(void)) {
  @try {
    b();
  } @catch (NSException* e) {
    fprintf(stderr, "Excepcion sin recoger: %s: %s\n", [[e name] UTF8String], [[e reason] UTF8String]);
    abort();
  }
}
