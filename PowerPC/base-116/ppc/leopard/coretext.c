// Funciones de CoreText posteriores a 10.5, hechas con las que sí hay.
#include <ApplicationServices/ApplicationServices.h>
#include <CommonCrypto/CommonDigest.h>
#include <pthread.h>
#include <stdlib.h>
#include <string.h>

void CTFontDrawGlyphs(CTFontRef font, const CGGlyph glyphs[], const CGPoint positions[], size_t count, CGContextRef context) {
  CGFontRef g = CTFontCopyGraphicsFont(font, NULL);
  if (!g) return;
  CGContextSetFont(context, g);
  CGContextSetFontSize(context, CTFontGetSize(font));
  CGContextShowGlyphsAtPositions(context, glyphs, positions, count);
  CGFontRelease(g);
}

static void junta(const void *d, void *conjunto) {
  CFTypeRef n = CTFontDescriptorCopyAttribute((CTFontDescriptorRef)d, kCTFontFamilyNameAttribute);
  if (n) { CFSetAddValue((CFMutableSetRef)conjunto, n); CFRelease(n); }
}
static CFComparisonResult compara(const void *a, const void *b, void *x) { return CFStringCompare(a, b, 0); }

CFArrayRef CTFontManagerCopyAvailableFontFamilyNames(void) {
  CFMutableArrayRef r = CFArrayCreateMutable(NULL, 0, &kCFTypeArrayCallBacks);
  CTFontCollectionRef c = CTFontCollectionCreateFromAvailableFonts(NULL);
  CFArrayRef d = c ? CTFontCollectionCreateMatchingFontDescriptors(c) : NULL;
  if (d) {
    CFMutableSetRef s = CFSetCreateMutable(NULL, 0, &kCFTypeSetCallBacks);
    CFArrayApplyFunction(d, CFRangeMake(0, CFArrayGetCount(d)), junta, s);
    CFIndex n = CFSetGetCount(s);
    const void **v = malloc((n + 1) * sizeof *v);
    if (v) {
      CFSetGetValues(s, v);
      for (CFIndex i = 0; i < n; i++) CFArrayAppendValue(r, v[i]);
      free(v);
      CFArraySortValues(r, CFRangeMake(0, n), compara, NULL);
    }
    CFRelease(s);
    CFRelease(d);
  }
  if (c) CFRelease(c);
  return r;
}

// CTFontCreateWithGraphicsFont con una letra que solo está en memoria da en 10.5 una letra rota (sin tablas ni medidas) o Lucida Grande. Por ATS sale bien.
// ATS la tiene activa mientras no se suelte, y no se sabe cuándo deja de usarse la última copia: se queda activa y los mismos datos no se activan dos veces.
typedef struct Letra { struct Letra* sig; unsigned char huella[CC_SHA256_DIGEST_LENGTH]; ATSFontRef r; } Letra;
CTFontRef FlyWebCTFontCreateFromData(CFDataRef data, CGFloat size) {
  static pthread_mutex_t m = PTHREAD_MUTEX_INITIALIZER; static Letra* todas;
  CFIndex n = data ? CFDataGetLength(data) : 0; unsigned char h[CC_SHA256_DIGEST_LENGTH]; Letra* l;
  if (!n) return NULL;
  CC_SHA256(CFDataGetBytePtr(data), (CC_LONG)n, h);
  pthread_mutex_lock(&m);
  for (l = todas; l && memcmp(l->huella, h, sizeof h); l = l->sig) {}
  if (!l && (l = malloc(sizeof *l))) {
    ATSFontContainerRef c = 0; ItemCount k = 0;
    if (!ATSFontActivateFromMemory((void*)CFDataGetBytePtr(data), n, kATSFontContextLocal, kATSFontFormatUnspecified, NULL, kATSOptionFlagsDefault, &c) &&
        !ATSFontFindFromContainer(c, kATSOptionFlagsDefault, 1, &l->r, &k) && k) { memcpy(l->huella, h, sizeof h); l->sig = todas; todas = l; }
    else { if (c) ATSFontDeactivate(c, NULL, kATSOptionFlagsDefault); free(l); l = NULL; }
  }
  pthread_mutex_unlock(&m);
  return l ? CTFontCreateWithPlatformFont(l->r, size, NULL, NULL) : NULL;
}

// Pinta un punto opaco en el espacio de destino y lee el resultado. Solo para destinos RGB, que son los que usa Chromium.
CGColorRef CGColorCreateCopyByMatchingToColorSpace(CGColorSpaceRef s, CGColorRenderingIntent i, CGColorRef c, CFDictionaryRef o) {
  if (!s || !c || CGColorSpaceGetNumberOfComponents(s) != 3) return NULL;
  if (CFEqual(CGColorGetColorSpace(c), s)) return CGColorRetain(c);
  uint8_t p[4] = {0, 0, 0, 0};
  CGContextRef x = CGBitmapContextCreate(p, 1, 1, 8, 4, s, kCGImageAlphaNoneSkipLast | kCGBitmapByteOrder32Big);
  CGColorRef opaco = x ? CGColorCreateCopyWithAlpha(c, 1) : NULL;
  if (!opaco) { CGContextRelease(x); return NULL; }
  CGContextSetRenderingIntent(x, i);
  CGContextSetFillColorWithColor(x, opaco);
  CGContextFillRect(x, CGRectMake(0, 0, 1, 1));
  CGColorRelease(opaco);
  CGContextRelease(x);
  CGFloat v[4] = {p[0] / 255.f, p[1] / 255.f, p[2] / 255.f, CGColorGetAlpha(c)};
  return CGColorCreate(s, v);
}
