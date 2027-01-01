#include_next <Security/Security.h>
#include <Security/SecItem.h>
#if defined(__cplusplus) && !defined(FLYWEB_SECURITY_CXX_)
#define FLYWEB_SECURITY_CXX_
// Desde 10.6 se admite también un certificado suelto.
static inline OSStatus SecTrustCreateWithCertificates(SecCertificateRef certificate, CFTypeRef policies,
                                                      SecTrustRef *trust) {
  CFArrayRef uno = CFArrayCreate(NULL, (const void **)&certificate, 1, &kCFTypeArrayCallBacks);
  OSStatus e = SecTrustCreateWithCertificates(uno, policies, trust);
  CFRelease(uno);
  return e;
}
#endif
