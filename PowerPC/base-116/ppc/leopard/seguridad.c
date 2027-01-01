// La parte de Security posterior a 10.5 que usa net/, con la API de Leopard. Ver include/Security/SecItem.h.
#include <Security/Security.h>
#include <stdlib.h>
#include <string.h>

#define TEXTO(x) const CFStringRef x = CFSTR(#x)
TEXTO(kSecClass); TEXTO(kSecClassCertificate); TEXTO(kSecClassIdentity); TEXTO(kSecReturnRef);
TEXTO(kSecMatchLimit); TEXTO(kSecMatchLimitAll); TEXTO(kSecMatchSearchList); TEXTO(kSecAttrCanSign); TEXTO(kSecAttrSubject);
TEXTO(kSecPolicyOid); TEXTO(kSecPolicyAppleSSL); TEXTO(kSecPolicyAppleX509Basic);
TEXTO(kSecKeyAlgorithmRSASignatureRaw);
TEXTO(kSecKeyAlgorithmRSASignatureDigestPKCS1v15SHA1); TEXTO(kSecKeyAlgorithmRSASignatureDigestPKCS1v15SHA256);
TEXTO(kSecKeyAlgorithmRSASignatureDigestPKCS1v15SHA384); TEXTO(kSecKeyAlgorithmRSASignatureDigestPKCS1v15SHA512);
TEXTO(kSecKeyAlgorithmRSASignatureDigestPSSSHA256); TEXTO(kSecKeyAlgorithmRSASignatureDigestPSSSHA384);
TEXTO(kSecKeyAlgorithmRSASignatureDigestPSSSHA512);
TEXTO(kSecKeyAlgorithmECDSASignatureDigestX962SHA1); TEXTO(kSecKeyAlgorithmECDSASignatureDigestX962SHA256);
TEXTO(kSecKeyAlgorithmECDSASignatureDigestX962SHA384); TEXTO(kSecKeyAlgorithmECDSASignatureDigestX962SHA512);

// ---- Llaveros ----
OSStatus SecItemCopyMatching(CFDictionaryRef query, CFTypeRef *result) {
  *result = NULL;
  const void *clase = CFDictionaryGetValue(query, kSecClass);
  if (!clase || CFDictionaryGetValue(query, kSecReturnRef) != kCFBooleanTrue ||
      CFDictionaryGetValue(query, kSecMatchLimit) != kSecMatchLimitAll)
    return errSecUnimplemented;
  CFTypeRef donde = CFDictionaryGetValue(query, kSecMatchSearchList);
  const Boolean identidades = CFEqual(clase, kSecClassIdentity);
  if (!identidades && !CFEqual(clase, kSecClassCertificate)) return errSecUnimplemented;

  CFDataRef titular = CFDictionaryGetValue(query, kSecAttrSubject);
  if (identidades && titular) return errSecUnimplemented;
  SecKeychainAttribute a = {kSecSubjectItemAttr, titular ? CFDataGetLength(titular) : 0,
                            titular ? (void *)CFDataGetBytePtr(titular) : NULL};
  SecKeychainAttributeList cuales = {1, &a};
  CFTypeRef busca = NULL;
  OSStatus e = identidades
                   ? SecIdentitySearchCreate(donde, CSSM_KEYUSE_SIGN, (SecIdentitySearchRef *)&busca)
                   : SecKeychainSearchCreateFromAttributes(donde, kSecCertificateItemClass, titular ? &cuales : NULL,
                                                           (SecKeychainSearchRef *)&busca);
  if (e) return e;
  CFMutableArrayRef lista = CFArrayCreateMutable(NULL, 0, &kCFTypeArrayCallBacks);
  for (;;) {
    CFTypeRef uno = NULL;
    e = identidades ? SecIdentitySearchCopyNext((SecIdentitySearchRef)busca, (SecIdentityRef *)&uno)
                    : SecKeychainSearchCopyNext((SecKeychainSearchRef)busca, (SecKeychainItemRef *)&uno);
    if (e) break;
    if (uno) {
      CFArrayAppendValue(lista, uno);
      CFRelease(uno);
    }
  }
  CFRelease(busca);
  if (e != errSecItemNotFound || CFArrayGetCount(lista) == 0) {
    CFRelease(lista);
    return e;
  }
  *result = lista;
  return errSecSuccess;
}

// ---- Certificados ----
CFDataRef SecCertificateCopyData(SecCertificateRef certificate) {
  CSSM_DATA d = {0, NULL};
  if (!certificate || SecCertificateGetData(certificate, &d) || !d.Data) return NULL;
  return CFDataCreate(NULL, d.Data, d.Length);
}

CFDataRef SecCertificateCopyNormalizedIssuerSequence(SecCertificateRef certificate) {
  CSSM_CL_HANDLE cl;
  CSSM_DATA der, *valor = NULL;
  CSSM_HANDLE pregunta = 0;
  uint32 cuantos = 0;
  if (SecCertificateGetCLHandle(certificate, &cl) || SecCertificateGetData(certificate, &der) ||
      CSSM_CL_CertGetFirstFieldValue(cl, &der, &CSSMOID_X509V1IssuerName, &pregunta, &cuantos, &valor))
    return NULL;
  CFDataRef d = cuantos && valor ? CFDataCreate(NULL, valor->Data, valor->Length) : NULL;
  if (valor) CSSM_CL_FreeFieldValue(cl, &CSSMOID_X509V1IssuerName, valor);
  CSSM_CL_CertAbortQuery(cl, pregunta);
  return d;
}

SecCertificateRef SecCertificateCreateWithData(CFAllocatorRef allocator, CFDataRef data) {
  if (!data || !CFDataGetLength(data)) return NULL;
  CSSM_DATA d = {CFDataGetLength(data), (uint8 *)CFDataGetBytePtr(data)};
  SecCertificateRef c = NULL;
  if (SecCertificateCreateFromData(&d, CSSM_CERT_X_509v3, CSSM_CERT_ENCODING_DER, &c)) return NULL;
  return c;
}

SecIdentityRef SecIdentityCopyPreferred(CFStringRef name, CFArrayRef key_usage, CFArrayRef valid_issuers) {
  SecIdentityRef i = NULL;
  if (SecIdentityCopyPreference(name, 0, valid_issuers, &i)) return NULL;
  return i;
}

// ---- Normas y confianza ----
static SecPolicyRef norma(const CSSM_OID *oid) {
  SecPolicySearchRef busca = NULL;
  SecPolicyRef p = NULL;
  if (SecPolicySearchCreate(CSSM_CERT_X_509v3, oid, NULL, &busca)) return NULL;
  if (SecPolicySearchCopyNext(busca, &p)) p = NULL;
  CFRelease(busca);
  return p;
}

SecPolicyRef SecPolicyCreateBasicX509(void) { return norma(&CSSMOID_APPLE_X509_BASIC); }

SecPolicyRef SecPolicyCreateSSL(Boolean server, CFStringRef hostname) {
  SecPolicyRef p = norma(&CSSMOID_APPLE_TP_SSL);
  if (!p) return NULL;
  // Las opciones llevan un puntero al nombre, y no consta que SecPolicySetValue de 10.5 lo copie: con nombre, no hay norma. Chromium
  // no lo usa (en net/ llama siempre sin nombre y lo comprueba él).
  if (hostname) {
    CFRelease(p);
    return NULL;
  }
  CSSM_APPLE_TP_SSL_OPTIONS o;
  memset(&o, 0, sizeof o);
  o.Version = CSSM_APPLE_TP_SSL_OPTS_VERSION;
  if (!server) o.Flags |= CSSM_APPLE_TP_SSL_CLIENT;
  CSSM_DATA d = {sizeof o, (uint8 *)&o};
  if (SecPolicySetValue(p, &d)) {
    CFRelease(p);
    return NULL;
  }
  return p;
}

CFDictionaryRef SecPolicyCopyProperties(SecPolicyRef policy) {
  CSSM_OID oid = {0, NULL};
  CFStringRef valor;
  if (SecPolicyGetOID(policy, &oid)) oid.Length = 0;
#define ES(x) (oid.Length == (x).Length && !memcmp(oid.Data, (x).Data, oid.Length))
  if (ES(CSSMOID_APPLE_TP_SSL)) {
    valor = CFRetain(kSecPolicyAppleSSL);
  } else if (ES(CSSMOID_APPLE_X509_BASIC)) {
    valor = CFRetain(kSecPolicyAppleX509Basic);
  } else {  // Otra: su OID en hexadecimal, que no coincide con ninguna de las de arriba.
    CFMutableStringRef s = CFStringCreateMutable(NULL, 0);
    for (CSSM_SIZE i = 0; i < oid.Length; i++) CFStringAppendFormat(s, NULL, CFSTR("%02x"), oid.Data[i]);
    valor = s;
  }
  CFDictionaryRef d = CFDictionaryCreate(NULL, (const void **)&kSecPolicyOid, (const void **)&valor, 1,
                                         &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
  CFRelease(valor);
  return d;
}

OSStatus SecTrustSetOptions(SecTrustRef trust, SecTrustOptionFlags options) {
  CSSM_APPLE_TP_ACTION_DATA a = {CSSM_APPLE_TP_ACTION_VERSION, options};  // Mismos valores que CSSM_TP_ACTION_*.
  CFDataRef d = CFDataCreate(NULL, (const UInt8 *)&a, sizeof a);
  OSStatus e = SecTrustSetParameters(trust, CSSM_TP_ACTION_DEFAULT, d);
  CFRelease(d);
  return e;
}

static void falla(CFErrorRef *error, OSStatus e) {
  if (error) *error = CFErrorCreate(NULL, kCFErrorDomainOSStatus, e, NULL);
}

bool SecTrustEvaluateWithError(SecTrustRef trust, CFErrorRef *error) {
  SecTrustResultType r = kSecTrustResultInvalid;
  OSStatus e = SecTrustEvaluate(trust, &r);
  if (!e && (r == kSecTrustResultProceed || r == kSecTrustResultUnspecified)) return true;
  if (!e && SecTrustGetCssmResultCode(trust, &e)) e = 0;
  falla(error, e ? e : CSSMERR_TP_NOT_TRUSTED);
  return false;
}

CFArrayRef SecTrustCopyCertificateChain(SecTrustRef trust) {
  SecTrustResultType r;
  CFArrayRef cadena = NULL;
  CSSM_TP_APPLE_EVIDENCE_INFO *estado;
  if (SecTrustGetResult(trust, &r, &cadena, &estado)) return NULL;
  return cadena;
}

CFIndex SecTrustGetCertificateCount(SecTrustRef trust) {
  CFArrayRef cadena = SecTrustCopyCertificateChain(trust);
  if (!cadena) return 0;
  CFIndex n = CFArrayGetCount(cadena);
  CFRelease(cadena);
  return n;
}

// ---- Firmas ----
// CSSM no pone la cabecera DigestInfo de PKCS#1: la espera hecha.
static const struct {
  const CFStringRef *algoritmo;
  uint8 resumen, largo, cabecera[19];
} kPkcs1[] = {
    {&kSecKeyAlgorithmRSASignatureDigestPKCS1v15SHA1, 20, 15,
     {0x30, 0x21, 0x30, 0x09, 0x06, 0x05, 0x2b, 0x0e, 0x03, 0x02, 0x1a, 0x05, 0x00, 0x04, 0x14}},
    {&kSecKeyAlgorithmRSASignatureDigestPKCS1v15SHA256, 32, 19,
     {0x30, 0x31, 0x30, 0x0d, 0x06, 0x09, 0x60, 0x86, 0x48, 0x01, 0x65, 0x03, 0x04, 0x02, 0x01, 0x05, 0x00, 0x04, 0x20}},
    {&kSecKeyAlgorithmRSASignatureDigestPKCS1v15SHA384, 48, 19,
     {0x30, 0x41, 0x30, 0x0d, 0x06, 0x09, 0x60, 0x86, 0x48, 0x01, 0x65, 0x03, 0x04, 0x02, 0x02, 0x05, 0x00, 0x04, 0x30}},
    {&kSecKeyAlgorithmRSASignatureDigestPKCS1v15SHA512, 64, 19,
     {0x30, 0x51, 0x30, 0x0d, 0x06, 0x09, 0x60, 0x86, 0x48, 0x01, 0x65, 0x03, 0x04, 0x02, 0x03, 0x05, 0x00, 0x04, 0x40}},
};

static int pkcs1(SecKeyAlgorithm a) {
  for (int i = 0; i < 4; i++)
    if (CFEqual(a, *kPkcs1[i].algoritmo)) return i;
  return -1;
}

static Boolean ecdsa(SecKeyAlgorithm a) {
  return CFEqual(a, kSecKeyAlgorithmECDSASignatureDigestX962SHA1) ||
         CFEqual(a, kSecKeyAlgorithmECDSASignatureDigestX962SHA256) ||
         CFEqual(a, kSecKeyAlgorithmECDSASignatureDigestX962SHA384) ||
         CFEqual(a, kSecKeyAlgorithmECDSASignatureDigestX962SHA512);
}

Boolean SecKeyIsAlgorithmSupported(SecKeyRef key, SecKeyOperationType operation, SecKeyAlgorithm algorithm) {
  const CSSM_KEY *k;
  if (operation != kSecKeyOperationTypeSign || !algorithm || SecKeyGetCSSMKey(key, &k)) return false;
  if (!(k->KeyHeader.KeyUsage & (CSSM_KEYUSE_ANY | CSSM_KEYUSE_SIGN))) return false;
  if (k->KeyHeader.AlgorithmId == CSSM_ALGID_RSA)
    return CFEqual(algorithm, kSecKeyAlgorithmRSASignatureRaw) || pkcs1(algorithm) >= 0;
  return k->KeyHeader.AlgorithmId == CSSM_ALGID_ECDSA && ecdsa(algorithm);
}

CFDataRef SecKeyCreateSignature(SecKeyRef key, SecKeyAlgorithm algorithm, CFDataRef data, CFErrorRef *error) {
  const CSSM_KEY *k;
  CSSM_CSP_HANDLE csp;
  const CSSM_ACCESS_CREDENTIALS *permiso;
  CSSM_CC_HANDLE contexto = 0;
  CFMutableDataRef firma = NULL;
  uint8 entrada[19 + 64];
  const CFIndex largo = CFDataGetLength(data);
  CSSM_DATA que = {largo, (uint8 *)CFDataGetBytePtr(data)};

  if (error) *error = NULL;
  if (!SecKeyIsAlgorithmSupported(key, kSecKeyOperationTypeSign, algorithm)) {
    falla(error, errSecUnimplemented);
    return NULL;
  }
  const int i = pkcs1(algorithm);
  if (i >= 0) {
    if (largo != kPkcs1[i].resumen) {
      falla(error, errSecParam);
      return NULL;
    }
    memcpy(entrada, kPkcs1[i].cabecera, kPkcs1[i].largo);
    memcpy(entrada + kPkcs1[i].largo, que.Data, largo);
    que.Data = entrada;
    que.Length = kPkcs1[i].largo + largo;
  }

  OSStatus e = SecKeyGetCSSMKey(key, &k);
  if (!e) e = SecKeyGetCSPHandle(key, &csp);
  if (!e) e = SecKeyGetCredentials(key, CSSM_ACL_AUTHORIZATION_SIGN, kSecCredentialTypeDefault, &permiso);
  if (!e) e = CSSM_CSP_CreateSignatureContext(csp, k->KeyHeader.AlgorithmId, permiso, k, &contexto);
  if (!e && k->KeyHeader.AlgorithmId == CSSM_ALGID_RSA) {
    CSSM_CONTEXT_ATTRIBUTE a[2];
    memset(a, 0, sizeof a);
    a[0].AttributeType = CSSM_ATTRIBUTE_RSA_BLINDING;  // Contra ataques por tiempo.
    a[0].AttributeLength = sizeof(uint32);
    a[0].Attribute.Uint32 = 1;
    a[1].AttributeType = CSSM_ATTRIBUTE_PADDING;
    a[1].AttributeLength = sizeof(uint32);
    a[1].Attribute.Padding = i >= 0 ? CSSM_PADDING_PKCS1 : CSSM_PADDING_NONE;
    e = CSSM_UpdateContextAttributes(contexto, 2, a);
  }
  if (!e) {
    // Una firma ECDSA son dos números del tamaño de la clave, con sus cabeceras DER.
    const CFIndex cabe = (k->KeyHeader.LogicalKeySizeInBits + 7) / 8 * 2 + 16;
    firma = CFDataCreateMutable(NULL, 0);
    CFDataSetLength(firma, cabe);
    CSSM_DATA sale = {cabe, CFDataGetMutableBytePtr(firma)};
    e = CSSM_SignData(contexto, &que, 1, CSSM_ALGID_NONE, &sale);
    if (!e && (CFIndex)sale.Length > cabe) e = errSecParam;
    if (!e) CFDataSetLength(firma, sale.Length);
  }
  if (contexto) CSSM_DeleteContext(contexto);
  if (e) {
    if (firma) CFRelease(firma);
    falla(error, e);
    return NULL;
  }
  return firma;
}
