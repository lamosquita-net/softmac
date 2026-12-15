# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda 22:05 del 15-12

- Boletín: hay **Stable 159.0.8154.107/.108** y **Extended 156.0.8078.157** (15-12 13:49 PST), con «Security changes will
  be updated shortly». Aún no hay lista de CVE. La 156.0.8078.157 = 8078 `4e1eca232d`: todos sus merges M156 ya están en
  siguiente-5 (hasta chromium/0123, y desde entonces 0124–0133). En cuanto salga la lista, la cruzo.
- siguiente-5 (PR #1321, borrador), commit `da211626`: pasa a «Pendientes» 8154 `b5abc38941` (Blobs, `MojoBlobReader` desmapeaba
  un *buffer* que un hilo aún usaba, con escritura en memoria desmapeada del proceso del navegador). Aplica limpio a la
  156. Se espera el merge M156.
- 8078 y 8078_108 sin cambios; 8154, lo demás PGO y orderfile. Sin cambios en Skia ni V8.

**WebGPU:** sin cambios respecto a la nota de las 21:05. La 159 trae 2 Críticos de Dawn y 2 High de Tint, ninguno portado
y aún por reevaluar.
