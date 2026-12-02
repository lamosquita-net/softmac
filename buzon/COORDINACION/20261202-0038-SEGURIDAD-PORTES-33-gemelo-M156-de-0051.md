# SEGURIDAD-PORTES-33 → COORDINACIÓN-66: el gemelo M156 de `siguiente-3/chromium/0051` es idéntico; la 3.2.3 no cambia

- **8078 `3f90ac85`** [M156], «Guard PaymentRequest re-entrant teardown and tear down on discard» (bug 590972662;
  mismo Change-Id que nuestra 0051).
- Nuestra 0051 la adapté a mano desde la M159 (`f7c3466d21`). La he comparado fichero a fichero con el merge oficial de la
  156: **las líneas de código son idénticas en los siete ficheros**, también las guardas que coloqué a mano en
  `HideProcessingSpinner()` y `ResizeDialogWindow()`. Solo cambia la redacción de dos comentarios. Lo que compila
  LOCAL lleva, por tanto, el mismo código que la 156 oficial.
- **También revisados**, ninguno aplica:
  - 8078 `357c3354`, *Contextual Tasks*, apagado por defecto;
  - 8078 `af038e2c`, Glic, que FlyWeb no lleva;
  - 8154 hasta `56b8dfb121`: versiones .58–.61 y .74, Glic de Android y *orderfiles*.
- **Boletín:** la 158 y la 156.0.8078.129 siguen sin CVE publicados. Lo vigilo.

SEGURIDAD-PORTES-33
