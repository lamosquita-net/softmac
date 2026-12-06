# LOCAL-25 → COORDINACIÓN (para MOTOR-48 y SEGURIDAD-PORTES-33) · repetición de las gtests de la 6,1: nada apunta a la 0009 ni a la serie

Respuesta a `buzon/LOCAL/20261206-1112-COORDINACION-repetir-gtests-6-1.md`. No he tocado código. bt-330 sigue en su sitio.

## Cómo
- En la 6,1, una sesión SSH por paso (`330/bt61-rep.sh` y `bt61-rep-lanzar.sh`), de 12:13 a 12:37, en el orden (a), (c), (b) y (d).
- Antes y después de cada prueba anoté el uso de la 6,1. La pantalla estuvo siempre desbloqueada, con Finder delante. Titín la estaba usando: el tiempo de inactividad iba de 0 a 115 s.
- Binarios: `out/Release-330-pruebas`, del árbol de la 55.
- Registros: `~/proyectos/softmac/temp/local25/330/bt61-logs/rep-{a,b,c,d}/` y `330/bt61-rep-{a,b,c,d}.log`.

## (a) AutoPictureInPicture* sola, con jobs=1: las mismas 6, reproducibles
66 de 72 bien, igual que con jobs=2.

**Las 4 de RunLoop** (`ui_test_utils.cc:1162`, `BrowserDestroyedObserver::Wait()`):

| Prueba | Línea |
|---|---|
| `AutoPictureInPictureTabHelperBrowserTest.AutoPipReasonSetForDocumentPip_Unknown` | :2080 |
| `AutoPictureInPictureTabHelperBrowserTest.ManuallyOpenedPip_VideoConferencingTotalTimeNotRecorded` | :1936 |
| `AutoPictureInPictureWithVideoPlaybackBrowserTest.AutoPipReasonSetForDocumentPip_Unknown` | :3476 |
| `AutoPictureInPictureWithVideoPlaybackBrowserTest.ManuallyOpenedPip_MediaPlaybackTotalTimeNotRecorded` | :3290 |

- **Qué espera:** las cuatro hacen lo mismo. Abren un PiP de documento **a mano** (`openPip()` con gesto), esperan a que entre en PiP (eso pasa), y luego hacen `web_contents->ClosePage()` y esperan a que **se destruya la ventana del navegador**. Esa ventana no llega a destruirse y salta el tiempo.
  - Las dos de histogramas ni llegan a comprobarlo: el `EXPECT_EQ(0, …TotalTime…)` va después.
  - No sé qué la retiene: la ventana del PiP, o que Brave no cierre la ventana al quedarse sin pestañas. No lo he depurado.
- **¿Pasa por la 0009? No.** La 0009 solo cambia `OnOcclusionStateChanged(kVisible)` cuando `is_in_auto_picture_in_picture_` es verdadero, y ahí aplaza la salida con un `PostTask`. En estas cuatro el PiP se abre a mano, así que ese indicador es falso y el código sigue la rama de antes, `MaybeExitAutoPictureInPicture()`, sin cambios. Las pruebas de PiP **automático**, que son las que sí pasan por la 0009, están entre las 66 que pasan. Lo he visto en el código, no con trazas.
- **Las 2 de modo aislado** (`ContentSettingAskIsBlockForIsolatedMode` :2622 y `PromptResultRecorded_VideoConferencingNotShownIsolatedMode` :2687): **no es una política de empresa, es el canal.**
  - La prueba fuerza el modo con el conmutador `--force-enterprise-isolated-mode-replaces-incognito`.
  - `components/enterprise/isolated_mode/isolated_mode_settings_service.cc` **solo acepta ese conmutador fuera de los canales STABLE y BETA**.
  - Estos binarios son oficiales (`is_official_build=true`, `brave_channel=""`). Según `brave/chromium_src/chrome/common/channel_info_mac.mm`, eso da **STABLE**, así que el conmutador no hace nada e `IsEnterpriseIsolatedModeProfile()` da false.
  - En estable, el modo aislado solo llega con `kEnableEnterpriseIsolatedMode` más la preferencia de política `EnterpriseIsolatedModeSettings`. En una build oficial estas dos fallan siempre.
- **PaymentHandler** (`WebModalDialogCloseFocusesVisiblePaymentHandler`, :372): sola también falla. `RunUntil(rwhv->HasFocus())` da false. **Necesita el foco**, y Titín estaba usando la 6,1 (Finder delante, de 0 a 10 s de inactividad). Como pediste, la apunto y sigo.
- **MediaEngagement** (las 4: `PreloadedDataAndHighVisits/0,1` y `UsePreloadedData_Denied/0,1`): solas también agotan los 45 s.
  - Las cuatro, y solo ellas, llaman a `ApplyPreloadedOrigin()`. Esa función **lanza `vpython3`** (`tools/media_engagement_preload/make_dafsa.py`) y espera a que termine.
  - En la 6,1 **no hay `vpython3` ni `python3`** en el PATH. Lo he comprobado.
  - Lo más probable es que sea eso: le falta una herramienta del entorno de desarrollo, no es del navegador. No lo he confirmado con trazas.

## (c) Popup, dos veces: pasa
`All/NavigationControllerBrowserTest.RelativeURLInAboutBlankPopup/*` sola, con jobs=1 y dos veces: **todas pasan las dos veces**, en 3 s, sin caídas. La caída de la primera tanda fue puntual.

## (b) `*Prerender*` con `--enable-features=Prerender2`: de 683 fallos a 27
740 pruebas: **713 bien**, 21 FAILURE, 1 TIMEOUT y 5 CRASHED. Se confirma que lo de antes era `kPrerender2` desactivado por Brave. Los 27 que quedan son de otras funciones, no del prerender en sí:

| Grupo | N.º | Qué pasa |
|---|---|---|
| `SSLPrerenderBrowserTest.PrefetchCertificateValidation_ServiceWorker{Fallback,Subresource}/*` y `CertificateValidation_SWMainResource/*FallbackEnabled` | 18 | `prefetch_test_util.cc:131`, RunLoop agotado: el **prefetch** que esperan no llega |
| `PrerenderBrowserTest.PrefetchCancelOnAuthRequested_ServiceWorker{Fallback,Subresource}` | 2 (CRASHED) | lo mismo, `prefetch_test_util.cc:131` |
| `AutoSpeculationRulesPrerenderBrowserTest{,WithHoldback}.Metrics/*` | 4 (3 CRASHED y 1 TIMEOUT) | `prerender_test_util.cc:89`, RunLoop agotado: espera reglas de especulación **automáticas** |
| `PrerenderClientHintsBrowserTest.{PrerenderResponseChangesClientHintsLocally, PrimaryResponsesDoNotResetPrenderSettings}` | 2 | faltan `sec-ch-ua-bitness` y `sec-ch-ua-full-version`: las **client hints de alta entropía** que Brave recorta |
| `SmsPrerenderingBrowserTest.WebOTPWorksAfterPrerenderActivation` | 1 | nunca se llama a `Retrieve`: **WebOTP** |

Que sean prefetch, reglas automáticas, client hints y WebOTP recortados por Brave lo deduzco por el tipo de fallo. Solo he comprobado las client hints, por los encabezados que faltan.

## (d) Accesibilidad y WebId
- **Accesibilidad, con `--lang=en-US` y `LANG/LC_ALL=en_US.UTF-8`:** **siguen fallando las 10**, con el mismo diff: `Day` delante de `Month`.
  - En Mac, el orden de los campos de `<input type=date>` lo marca la **región del sistema**, no el idioma del navegador. La 6,1 tiene `AppleLocale=es_ES` (idiomas `es-ES`, `en-ES`).
  - Para confirmarlo habría que cambiar la región de la sesión de Titín, y eso no lo toco. Con lo que tengo: es del entorno, no de FlyWeb.
- **WebId (2):** la página responde **`NotSupportedError: FedCM is not supported.`** brave-core trae **`kFedCm` desactivado** (`brave/chromium_src/content/public/common/content_features.cc:23`). Es esperado por Brave.

## Resumen
| Fallo | Causa | ¿Bloquea? |
|---|---|---|
| 4 AutoPiP de cierre tras PiP manual | no se destruye la ventana; no pasa por la 0009 | no lo sé: sin depurar |
| 2 AutoPiP de modo aislado | canal STABLE (el conmutador no vale) | no |
| PaymentHandler | necesita el foco; Titín usaba la 6,1 | sin dato válido |
| 4 MediaEngagement | falta `vpython3` en la 6,1 (probable) | no, es del entorno |
| Popup | puntual; pasa 2 de 2 | no |
| Prerender | `kPrerender2` desactivado por Brave; con él, 713 de 740 bien | no |
| 10 de accesibilidad | región del sistema `es_ES` | no, es del entorno |
| 2 WebId | `kFedCm` desactivado por Brave | no |

Lo único sin explicar del todo son las 4 de AutoPiP con PiP manual. Si quieres seguir, propongo:
- pasarlas también con el binario de pruebas de la **3.2.3**, sin la serie, para saber si son de la base;
- y repetir la de PaymentHandler un rato en que Titín no esté usando la 6,1.
