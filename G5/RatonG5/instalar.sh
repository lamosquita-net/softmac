#!/bin/bash
# Instala RatonG5 solo para el usuario actual (sin sudo):
#   ~/Library/PreferencePanes/RatonG5.prefPane
#   ~/Library/LaunchAgents/net.softmac.ratong5.agent.plist
# Si ya había una versión, la anterior se mueve a ~/Cuarentena-RatonG5/<fecha>/ (no se borra).
set -e
cd "$(dirname "$0")"
test -d build/RatonG5.prefPane || ./compilar.sh
PANEL=~/Library/PreferencePanes/RatonG5.prefPane
LA=~/Library/LaunchAgents/net.softmac.ratong5.agent.plist
mkdir -p ~/Library/PreferencePanes ~/Library/LaunchAgents
launchctl unload "$LA" 2>/dev/null || true
if [ -e "$PANEL" ] || [ -e "$LA" ]; then
    Q=~/Cuarentena-RatonG5/$(date +%Y%m%d-%H%M%S); mkdir -p "$Q"
    [ -e "$PANEL" ] && mv "$PANEL" "$Q"/
    [ -e "$LA" ] && mv "$LA" "$Q"/
    echo "Versión anterior movida a $Q"
fi
cp -R build/RatonG5.prefPane "$PANEL"
cat > "$LA" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Label</key><string>net.softmac.ratong5.agent</string>
	<key>ProgramArguments</key><array><string>$PANEL/Contents/Resources/RatonG5Agent</string></array>
	<key>LimitLoadToSessionType</key><string>Aqua</string>
	<key>RunAtLoad</key><true/>
	<key>KeepAlive</key><true/>
	<key>OnDemand</key><false/>
	<key>ThrottleInterval</key><integer>10</integer>
</dict>
</plist>
PLIST
# Por SSH, launchctl no llega a la sesión gráfica (bsexec pide root): entonces se arranca el agente
# a mano para probar ya, y desde el próximo inicio de sesión lo arranca launchd.
if [ -z "$SSH_CONNECTION" ]; then
    case "$(sw_vers -productVersion)" in
        10.4*) launchctl load "$LA" && echo "Agente cargado (Tiger).";;   # Tiger: sin -S; OnDemand=false lo mantiene vivo
        *)     launchctl load -S Aqua "$LA" && echo "Agente cargado.";;
    esac
else
    # Leopard no trae pgrep: se para el agente anterior (si lo hay) y se arranca el nuevo, desligado de la sesión SSH.
    for pid in $(ps -axo pid=,user=,command= | awk -v u="$USER" '$2==u && $3 ~ /RatonG5Agent$/ {print $1}'); do
        kill "$pid"
    done
    nohup "$PANEL/Contents/Resources/RatonG5Agent" </dev/null >/dev/null 2>&1 &
    echo "Instalado. Agente arrancado a mano; launchd lo arrancará desde el próximo inicio de sesión."
fi
