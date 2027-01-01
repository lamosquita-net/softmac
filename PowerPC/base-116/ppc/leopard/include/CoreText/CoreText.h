// Lo de CoreText y CoreGraphics posterior a 10.5 que usan Skia y Chromium. El código está en coretext.c.
#include_next <CoreText/CoreText.h>
#ifndef FLYWEB_CORETEXT_H_
#define FLYWEB_CORETEXT_H_
#include <CoreGraphics/CoreGraphics.h>
#ifdef __cplusplus
extern "C" {
#endif
#define kCTFontOrientationDefault kCTFontDefaultOrientation
#define kCTFontOrientationHorizontal kCTFontHorizontalOrientation
#define kCTFontOrientationVertical kCTFontVerticalOrientation
#define kCTFontTraitItalic kCTFontItalicTrait
#define kCTFontTraitBold kCTFontBoldTrait
#define kCTFontTraitMonoSpace kCTFontMonoSpaceTrait
#define kCTFontColorGlyphsTrait ((CTFontSymbolicTraits)(1 << 13))  // 10.5 no dibuja letras de color: nunca lo pone
#define kCTFontFormatAttribute CFSTR("NSCTFontFormatAttribute")     // 10.5 no lo conoce y da NULL: Skia lo deduce
enum { kCTFontFormatUnrecognized, kCTFontFormatOpenTypePostScript, kCTFontFormatOpenTypeTrueType, kCTFontFormatTrueType,
       kCTFontFormatPostScript, kCTFontFormatBitmap };

void CTFontDrawGlyphs(CTFontRef font, const CGGlyph glyphs[], const CGPoint positions[], size_t count, CGContextRef context);
CFArrayRef CTFontManagerCopyAvailableFontFamilyNames(void);
// En lugar de CTFontManagerCreateFontDescriptorFromData: en 10.5 un descriptor no puede guardar una letra que solo está en memoria.
CTFontRef FlyWebCTFontCreateFromData(CFDataRef data, CGFloat size);

// Están en la CoreGraphics de 10.5, sin cabecera.
void CGContextSetAllowsFontSubpixelPositioning(CGContextRef c, bool v);
void CGContextSetShouldSubpixelPositionFonts(CGContextRef c, bool v);
void CGContextSetAllowsFontSubpixelQuantization(CGContextRef c, bool v);
void CGContextSetShouldSubpixelQuantizeFonts(CGContextRef c, bool v);
#ifdef __cplusplus
}
#endif
#endif
