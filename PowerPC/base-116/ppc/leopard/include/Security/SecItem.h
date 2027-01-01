// Lo que Security ganó después de 10.5, hecho en seguridad.c con la API de Leopard (llaveros y CSSM).
#ifndef FLYWEB_SECITEM_H_
#define FLYWEB_SECITEM_H_
#include <CoreFoundation/CoreFoundation.h>
#include <Security/SecBase.h>
#include <Security/cssmtype.h>
#ifdef __cplusplus
extern "C" {
#endif
typedef struct OpaqueSecTrustRef *SecTrustRef;
enum { errSecSuccess = 0, errSecUnimplemented = -4, errSecParam = -50, errSecAllocate = -108 };

extern const CFStringRef kSecClass, kSecClassCertificate, kSecClassIdentity, kSecReturnRef, kSecMatchLimit,
    kSecMatchLimitAll, kSecMatchSearchList, kSecAttrCanSign, kSecAttrSubject;
extern const CFStringRef kSecPolicyOid, kSecPolicyAppleSSL, kSecPolicyAppleX509Basic;

// Solo certificados e identidades, siempre todos y por referencia. Otra petición devuelve errSecUnimplemented.
OSStatus SecItemCopyMatching(CFDictionaryRef query, CFTypeRef *result);

CFDataRef SecCertificateCopyData(SecCertificateRef certificate);
// El emisor, normalizado igual que el atributo del titular en los llaveros.
CFDataRef SecCertificateCopyNormalizedIssuerSequence(SecCertificateRef certificate);
SecCertificateRef SecCertificateCreateWithData(CFAllocatorRef allocator, CFDataRef data);
SecIdentityRef SecIdentityCopyPreferred(CFStringRef name, CFArrayRef key_usage, CFArrayRef valid_issuers);

SecPolicyRef SecPolicyCreateSSL(Boolean server, CFStringRef hostname);
SecPolicyRef SecPolicyCreateBasicX509(void);
CFDictionaryRef SecPolicyCopyProperties(SecPolicyRef policy);

typedef uint32_t SecTrustOptionFlags;
enum {
  kSecTrustOptionAllowExpired = 1,
  kSecTrustOptionLeafIsCA = 2,
  kSecTrustOptionFetchIssuerFromNet = 4,
  kSecTrustOptionAllowExpiredRoot = 8,
  kSecTrustOptionRequireRevPerCert = 16,
  kSecTrustOptionUseTrustSettings = 32,
  kSecTrustOptionImplicitAnchors = 64
};
OSStatus SecTrustSetOptions(SecTrustRef trust, SecTrustOptionFlags options);
bool SecTrustEvaluateWithError(SecTrustRef trust, CFErrorRef *error);
CFIndex SecTrustGetCertificateCount(SecTrustRef trust);
CFArrayRef SecTrustCopyCertificateChain(SecTrustRef trust);

typedef CFStringRef SecKeyAlgorithm;
typedef CFIndex SecKeyOperationType;
enum { kSecKeyOperationTypeSign = 0 };
extern const SecKeyAlgorithm kSecKeyAlgorithmRSASignatureRaw, kSecKeyAlgorithmRSASignatureDigestPKCS1v15SHA1,
    kSecKeyAlgorithmRSASignatureDigestPKCS1v15SHA256, kSecKeyAlgorithmRSASignatureDigestPKCS1v15SHA384,
    kSecKeyAlgorithmRSASignatureDigestPKCS1v15SHA512, kSecKeyAlgorithmRSASignatureDigestPSSSHA256,
    kSecKeyAlgorithmRSASignatureDigestPSSSHA384, kSecKeyAlgorithmRSASignatureDigestPSSSHA512,
    kSecKeyAlgorithmECDSASignatureDigestX962SHA1, kSecKeyAlgorithmECDSASignatureDigestX962SHA256,
    kSecKeyAlgorithmECDSASignatureDigestX962SHA384, kSecKeyAlgorithmECDSASignatureDigestX962SHA512;
// PSS devuelve siempre false: quien llama pone el relleno y usa RSASignatureRaw.
Boolean SecKeyIsAlgorithmSupported(SecKeyRef key, SecKeyOperationType operation, SecKeyAlgorithm algorithm);
CFDataRef SecKeyCreateSignature(SecKeyRef key, SecKeyAlgorithm algorithm, CFDataRef data, CFErrorRef *error);
#ifdef __cplusplus
}
#endif
#endif
