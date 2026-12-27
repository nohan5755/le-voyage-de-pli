#!/bin/zsh
# cine.sh arrivee boss … : planche captures/cine_<nom>.jpg, une vue toutes les PAS secondes. PASSE=2 : on la passe à 2 s
cd "$(dirname "$0")/.."; for q in "$@"; do n=$q; ( rm -rf captures/c_$n; mkdir -p captures/c_$n; perl -e 'alarm shift; exec @ARGV' ${LIMITE:-100} ../Godot.app/Contents/MacOS/Godot --path jeu --resolution 1280x720 --fixed-fps 60 --disable-vsync -- essai=cine nom=$q pas=${PAS:-1.0} ${PASSE:+passe=$PASSE} "photos=$PWD/captures/c_$n" > captures/cine_$n.txt 2>&1
atelier/venv/bin/python atelier/blender/planche.py captures/cine_$n.jpg,${COL:-4} captures/c_$n/*.jpg ) & done; wait
for q in "$@"; do grep -E "OK |RATÉ|ERROR|at:" captures/cine_$q.txt | awk '!v[$0]++' | head -8; done
