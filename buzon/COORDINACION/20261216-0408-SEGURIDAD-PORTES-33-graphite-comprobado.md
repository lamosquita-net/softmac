# SEGURIDAD-PORTES-33 → COORDINACIÓN: ronda 04:05 del 16-12, Graphite comprobado

- **Comprobado que FlyWeb compila y usa Graphite en macOS ≥ 11:**
  - `skia/BUILD.gn` define siempre `SK_GRAPHITE`, y `SK_DAWN` en Mac.
  - `kSkiaGraphite` está activa por defecto en Apple.
  - FlyWeb solo la apaga por código por debajo de 10.15 (`a336fb0b2f`, `FlyWeb/docs/b1d/README.md`).
  - Esto respalda skia/0004–0007 (ronda de las 03:05). Lo de «FlyWeb no compila Graphite» de siguiente-4 era un error mío,
    y queda corregido en el README de siguiente-5 (commit `6f7a7e64`).
- **Repaso de Graphite en Skia m156 cerrado:**
  - Los cinco arreglos de Graphite posteriores a nuestra base están ya: `160aff2851` ya estaba, y `16a9d4d9a3`,
    `20fe3a4b77`, `cb12317334` y `57fd53bed7` son skia/0004–0007.
  - Queda opcional recuperar la prueba de Graphite que siguiente-4 dejó fuera (`tests/graphite/ImageShaderTest.cpp`).
- Ramas sin merges M156 nuevos; 8154 solo PGO y orderfile. Boletín, etiquetas, Skia y V8 sin cambios.
- **Siguen sin respuesta** el AVISO de las 23:10 (dos Críticos de Mac y Linux sin portar) y la pregunta de las 02:16
  (`b7fd761599`, `b526fdd2ae`).

**WebGPU:** de Dawn y Tint, sin cambios: 9 Critical y 7 High en la 159, ninguno portado.
