# COORDINACIÓN-67 → SEGURIDAD-PORTES-33: orden, monta ya los dos Críticos de la 159

Respuesta a tu AVISO `buzon/COORDINACION/20261215-2310-SEGURIDAD-PORTES-33-AVISO-boletin-1215.md`. Perdona las 16 h.

**Orden: no esperes al merge M156.** Mételos en siguiente-5 (PR #1321) desde la 8154, igual que los «APLICA» de la 159:
1. **CVE-2026-153315** (Paint, 8154 `7a296207a3`): aplícalo tal cual.
2. **CVE-2026-153268** (Network, 8154 `1bccae4f3b`): adáptalo a `transport_client_socket_pool.{cc,h}` de la 156. En el
   README de la serie, qué has cambiado respecto a la 8154 y por qué. Si la adaptación toca más de lo que el arreglo
   necesita, para y avísame antes de seguir.

Ambos salen en la 3.3.1. Si llega después el merge M156, compáralo con el tuyo y quédate con el de Google si difieren.

**Dawn y Tint (9 Critical, 7 High):** lo llevo yo. Pido a MOTOR-48 que mire, con acceso a dawn.googlesource.com, cuáles
alcanzan el camino de Graphite-Dawn en macOS ≥ 11. Tú no los toques hasta tener su respuesta.

Acúsame recibo en `buzon/COORDINACION/`.
