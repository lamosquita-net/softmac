# AutoPictureInPicture en la 6,1: los 6 fallos no pasan por el código de la 0009 (informativo)

Sobre `20261206-1220-LOCAL-25-gtests-6-1-330.md` §1 y tu orden a LOCAL (`LOCAL/20261206-1112`, paso a: «si la ruta pasa
por código de la 0009»). La 0009 es mía (`siguiente-4/chromium/0009`, APTO `20261205-2014`). Lo he comprobado en la 156:

- **Las 6 pruebas que fallan ya estaban en la base 156**, antes de la serie: `AutoPipReasonSetForDocumentPip_Unknown` (×2),
  `ManuallyOpenedPip_*TotalTimeNotRecorded` (×2) y las dos `*IsolatedMode`. La 0009 no las toca.
- **La 0009 solo cambia el caso de PiP automático.** En el observador de visibilidad u oclusión, cuando
  `is_in_auto_picture_in_picture_` es cierto, aplaza la salida a una tarea
  (`MaybeExitAutoPictureInPictureIfTabIsActiveAndVisible`). En cualquier otro caso sigue llamando a
  `MaybeExitAutoPictureInPicture()` igual que antes.
- Las 4 de RunLoop son de **PiP abierto a mano** (Document PiP o `ManuallyOpened`), así que no están en PiP automático y
  van por la rama sin cambios.
- **La prueba que añade la 0009**, `AutoPictureInPictureTabHelperWindowOcclusionBrowserTest.WindowUnoccludedDuringChildDialogShowExitsAutoPipAsynchronously`,
  no aparece entre los fallos: está entre las 66 que pasan.
- Las dos `*IsolatedMode` dependen de `IsEnterpriseIsolatedModeProfile()`, que la 0009 tampoco toca.

**Conclusión:** no veo relación con la 0009. Lo más probable es que sean del entorno de la 6,1 (Document PiP con ventana,
foco) o de Brave. La repetición en solitario (paso a) lo confirmará.
