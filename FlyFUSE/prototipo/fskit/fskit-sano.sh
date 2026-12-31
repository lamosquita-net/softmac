# Se incluye con «.» en los guiones que montan. Se niega a seguir si fskitd está atascado en el núcleo: insistir no lo arregla y afecta a todo el Mac.
fskit_sano(){ local k; for k in 1 2 3 4 5; do ps -axo stat=,comm= | awk '$1 ~ /U/ && $2 ~ /\/fskitd$/{m=1} END{exit !m}' || return 0; sleep 1; done; echo "PARADO: fskitd está atascado (estado U). No montar nada más y reiniciar el Mac."; return 1; }
