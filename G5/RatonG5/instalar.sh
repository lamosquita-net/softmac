#!/bin/bash
# Instala RatonG5 para el usuario actual, sin sudo: copia el panel a ~/Library/PreferencePanes.
# El agente lo deja en marcha el propio panel la primera vez que se abre (LaunchAgent en Leopard,
# ítem de inicio de sesión en Tiger). Lo normal es usar el .dmg y hacer doble clic en el panel.
# Si ya había una versión, la anterior se mueve a ~/Cuarentena-RatonG5/<fecha>/ (no se borra).
set -e
cd "$(dirname "$0")"
test -d build/RatonG5.prefPane || ./compilar.sh
PANEL=~/Library/PreferencePanes/RatonG5.prefPane
mkdir -p ~/Library/PreferencePanes
if [ -e "$PANEL" ]; then
    Q=~/Cuarentena-RatonG5/$(date +%Y%m%d-%H%M%S); mkdir -p "$Q"
    mv "$PANEL" "$Q"/
    echo "Versión anterior movida a $Q"
fi
cp -R build/RatonG5.prefPane "$PANEL"
if [ -z "$SSH_CONNECTION" ]; then
    open "$PANEL"
else
    echo "Instalado. Abre Preferencias del Sistema → Ratón G5 en el Mac para (re)arrancar el agente."
fi
