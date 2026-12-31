-- FlyFUSE-ppc: desinstalar. Pide la contraseña de administrador y lleva lo instalado a la Papelera.
display dialog "¿Desinstalar FlyFUSE-ppc?" & return & return & "Todo lo instalado (FUSE, exFAT y NTFS) va a la Papelera, en una carpeta «FlyFUSE-ppc desinstalado». No se borra nada. Antes, expulsa los discos que estén montados con FlyFUSE-ppc." buttons {"Cancelar", "Desinstalar"} default button "Cancelar" cancel button "Cancelar" with icon caution
set restaurar to ""
set hayApartado to do shell script "test -d \"/Library/Application Support/FlyFUSE/apartado\" && echo si || echo no"
if hayApartado is "si" then
	set r to button returned of (display dialog "Al instalar FlyFUSE-ppc se apartó lo que había antes (por ejemplo, MacFUSE de Google). ¿Lo devuelvo a su sitio?" buttons {"No", "Devolver"} default button "Devolver")
	if r is "Devolver" then set restaurar to "restaurar"
end if
set guion to POSIX path of (path to resource "desinstalar.sh")
set papelera to POSIX path of (path to trash folder)
set yo to do shell script "id -un"
do shell script "/bin/sh " & quoted form of guion & " " & quoted form of papelera & " " & quoted form of yo & " " & restaurar with administrator privileges
display dialog "FlyFUSE-ppc está desinstalado. Lo quitado está en la Papelera, en la carpeta «FlyFUSE-ppc desinstalado». Reinicia el Mac para que el sistema lo olvide del todo." buttons {"Aceptar"} default button "Aceptar"
