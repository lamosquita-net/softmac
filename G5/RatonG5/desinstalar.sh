#!/bin/bash
# Desinstala RatonG5: para el agente y MUEVE el panel y el LaunchAgent a ~/Cuarentena-RatonG5/<fecha>/.
# Nada se borra; vaciar la cuarentena lo decide el usuario.
LA=~/Library/LaunchAgents/net.softmac.ratong5.agent.plist
PANEL=~/Library/PreferencePanes/RatonG5.prefPane
launchctl unload "$LA" 2>/dev/null
Q=~/Cuarentena-RatonG5/$(date +%Y%m%d-%H%M%S); mkdir -p "$Q"
[ -e "$PANEL" ] && mv "$PANEL" "$Q"/
[ -e "$LA" ] && mv "$LA" "$Q"/
echo "RatonG5 movido a $Q. Las preferencias (~/Library/Preferences/net.softmac.ratong5.plist) se quedan."
