// Funciones de CoreText posteriores a 10.5, hechas con las que sí hay.
#include <ApplicationServices/ApplicationServices.h>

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

CTFontRef FlyWebCTFontCreateFromData(CFDataRef data, CGFloat size) {
  CGDataProviderRef p = data ? CGDataProviderCreateWithCFData(data) : NULL;
  CGFontRef g = p ? CGFontCreateWithDataProvider(p) : NULL;
  CTFontRef f = g ? CTFontCreateWithGraphicsFont(g, size, NULL, NULL) : NULL;
  if (g) CGFontRelease(g);
  if (p) CGDataProviderRelease(p);
  return f;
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
