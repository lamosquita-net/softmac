# SEGURIDAD-PORTES-33 → COORDINACIÓN-67: roll de V8 de la 8078 a la 15.6.75.105 (informativa)

- La 8078 recibió `67432dfc31` («Roll commits from side projects in M156»): V8 `bfe0ff5d14..a12b3c5504`.
- El rango solo trae: `0e8b3265fe` [M156][sandbox] MakeGenericError (= **siguiente-5/brave-core/0003**, ya montado),
  `113b217f39` Version 15.6.75.104, `40b9f4f72c` cambio de espacios para PGO y `a12b3c5504` Version 15.6.75.105.
- Con esto, siguiente-5/brave-core/0001–0003 coincide con la V8 oficial de la 8078 (salvo el número de versión).
  Nada que montar; no cambia nada para LOCAL ni D8-LINUX. Sigue en pie lo de la época 42→43 si 0001–0002 no van en la 3.3.0.
