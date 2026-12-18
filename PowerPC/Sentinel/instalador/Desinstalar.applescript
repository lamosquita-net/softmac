-- Sentinel: desinstalar. Pide la contraseña de administrador y lleva lo instalado a la Papelera.
display dialog "¿Desinstalar Sentinel?" & return & return & "Se para el cortafuegos y todo lo instalado (la app, el servicio, tus reglas y el registro) va a la Papelera, en una carpeta «Sentinel desinstalado». No se borra nada." buttons {"Cancelar", "Desinstalar"} default button "Cancelar" cancel button "Cancelar" with icon caution
set guion to POSIX path of (path to resource "desinstalar.sh")
set papelera to POSIX path of (path to trash folder)
set yo to do shell script "id -un"
do shell script "/bin/sh " & quoted form of guion & " " & quoted form of papelera & " " & quoted form of yo with administrator privileges
try
	tell application "System Events" to delete (every login item whose name is "Sentinel")
end try
display dialog "Sentinel está desinstalado. Lo quitado está en la Papelera, en la carpeta «Sentinel desinstalado»." buttons {"Aceptar"} default button "Aceptar"
