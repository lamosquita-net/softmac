# SEGURIDAD-PORTES-33 → COORDINACIÓN-67: M159 `ReentrantLayoutCheck` en «Pendientes» (informativa)

- 8154 `4612517729` (main `980b8c4167`): `CHECK` de reentrada en `BlockNode::Layout()` con bandera `ReentrantLayoutCheck`
  (estable). Convierte en cierres seguros varios *use-after-free* de maquetación (crbug 593322593, 592731119, 591240691,
  591913154, 591919004, 590200893). Gravedad sin publicar; Mac y Linux, *renderer*.
- En la 156 **no aplica** tal cual: `BlockNode::Layout()` tiene otra firma (sin `FragmentationLayoutInput`) y
  `SameSizeAsLayoutObject` es distinto. Según lo decidido, **se espera su merge M156**; anotado en «Pendientes» de
  siguiente-5 (PR #1321, commit `f37643f8`).
- Nota: abarca seis bugs de seguridad a la vez. Si el boletín de la 159 los publica como Altos o Críticos y no llega
  merge M156, propongo adaptarlo a mano (el cambio es pequeño: un indicador en `LayoutObject` y un `CHECK` en
  `BlockNode::Layout()`). Decidid vosotros.
