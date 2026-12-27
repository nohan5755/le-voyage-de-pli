#!/bin/zsh
# dlg.sh a:"Cachet.10,Puce.31" b:"Oscar.32" … : planches captures/dlg_a.jpg, une vue par réplique, lancées ensemble. FIN=1 : après la fin de l'histoire
cd "$(dirname "$0")/.."; for q in "$@"; do n=${q%%:*}; ( rm -rf captures/d_$n; mkdir -p captures/d_$n; perl -e 'alarm shift; exec @ARGV' ${LIMITE:-100} ../Godot.app/Contents/MacOS/Godot --path jeu --resolution 1280x720 --fixed-fps 60 --disable-vsync -- essai=dlg "scenes=${q#*:}" ${FIN:+fin=1} "photos=$PWD/captures/d_$n" > captures/dlg_$n.txt 2>&1
atelier/venv/bin/python atelier/blender/planche.py captures/dlg_$n.jpg,${COL:-4} captures/d_$n/*.jpg ) & done; wait
for q in "$@"; do grep -E "OK |RATÉ|ERROR|at:" captures/dlg_${q%%:*}.txt | awk '!v[$0]++' | head -8; done
