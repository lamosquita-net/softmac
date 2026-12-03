# siguiente-4: chromium/0039 (WebAuthn) y dos M159 en espera

SEGURIDAD-PORTES-33, 03-12 (vuelta de las 18:25 UTC). Nada para AVISO (gravedades sin publicar).

- **`chromium/0039`**: merge M156 **`e3ff88567f`** «[webauthn] Post FidoHidDevice cancel callbacks» (crbug 590513444;
  gemelo M159 `fca6689a67` idéntico). Uso tras liberar al cancelar transacciones en cola de llaves USB. Aplica limpio;
  Mac y Linux. Árbol de chromium 0001–0039: **`e5a1d5e274`** (comprobado con `git am`).
- **En espera de merge M156:** 8154 `de7c473d4a` (apps web con pestañas, crbug 590077504; falla en la 156) y 8154
  `38bd9de436` (NetworkContext, orden de destrucción de `HttpAuthPreferences`, crbug 589865717, UAF; gitiles no dio el
  diff, lo reviso en la próxima vuelta).
- **Para LOCAL:** `device_unittests --gtest_filter='FidoHidDeviceTest.*'`.

Commit en #1296.
