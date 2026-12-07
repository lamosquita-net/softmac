#!/bin/bash
# LOCAL-25 · lanza un FlyWeb sin ventana con perfil y puerto propios, pasa delay.py y lo cierra. Uso: lanzar.sh <app> <puerto> <etiqueta>
APP=$1; P=$2; E=$3; D=$(cd "$(dirname "$0")" && pwd); PERF=$(mktemp -d /tmp/l25-delay-$E.XXXXXX)
"$APP/Contents/MacOS/FlyWeb" --headless=new --user-data-dir=$PERF --remote-debugging-port=$P --no-first-run --no-default-browser-check \
  --autoplay-policy=no-user-gesture-required --disable-field-trial-config about:blank > $D/navegador-$E.log 2>&1 &
PID=$!; echo "PID $PID perfil $PERF"
for i in $(seq 30); do curl -s http://127.0.0.1:$P/json/version >/dev/null && break; sleep 1; done
[ -n "$ARATE" ] && { P2=$P; timeout 120 /usr/bin/python3 $D/arate.py $P $D; echo "salida arate.py $?"; }
timeout 180 /usr/bin/python3 $D/delay.py $P $D; echo "salida delay.py $?"
sleep 3; kill -0 $PID 2>/dev/null && { echo "sigue vivo tras Browser.close: kill $PID"; kill $PID; sleep 3; kill -9 $PID 2>/dev/null; }
pgrep -fl "$PERF" | head -3; echo FIN
