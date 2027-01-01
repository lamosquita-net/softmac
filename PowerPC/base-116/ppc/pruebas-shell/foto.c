// Fotografía solo las ventanas de un proceso, no la pantalla. Uso: foto <pid> <prefijo>   Deja <prefijo>-<n>.png y dice el tamaño.
#include <ApplicationServices/ApplicationServices.h>
#include <stdio.h>
#include <stdlib.h>
static int num(CFDictionaryRef d, CFStringRef k) { int v = -1; CFNumberRef n = CFDictionaryGetValue(d, k); if (n) CFNumberGetValue(n, kCFNumberIntType, &v); return v; }
int main(int c, char** a) {
  if (c < 3) return 2;
  CFArrayRef l = CGWindowListCopyWindowInfo(kCGWindowListOptionAll, kCGNullWindowID);
  int n = 0;
  for (CFIndex i = 0; l && i < CFArrayGetCount(l); i++) {
    CFDictionaryRef d = CFArrayGetValueAtIndex(l, i);
    if (num(d, kCGWindowOwnerPID) != atoi(a[1])) continue;
    CGImageRef im = CGWindowListCreateImage(CGRectNull, kCGWindowListOptionIncludingWindow, num(d, kCGWindowNumber), kCGWindowImageBoundsIgnoreFraming);
    if (!im) { printf("ventana %d: sin imagen\n", num(d, kCGWindowNumber)); continue; }
    size_t w = CGImageGetWidth(im), h = CGImageGetHeight(im);
    printf("ventana %d, capa %d: %zux%zu\n", num(d, kCGWindowNumber), num(d, kCGWindowLayer), w, h);
    if (w > 100 && h > 100) {
      char f[1024]; snprintf(f, sizeof f, "%s-%d.png", a[2], n++);
      CFURLRef u = CFURLCreateFromFileSystemRepresentation(NULL, (const UInt8*)f, strlen(f), false);
      CGImageDestinationRef s = CGImageDestinationCreateWithURL(u, CFSTR("public.png"), 1, NULL);
      if (s) { CGImageDestinationAddImage(s, im, NULL); CGImageDestinationFinalize(s); CFRelease(s); }
      CFRelease(u);
    }
    CGImageRelease(im);
  }
  return n ? 0 : 1;
}
