#!/bin/zsh
# studio.sh "anim:forme[:humeur],..." : planche captures/s.jpg du renard dans le moteur
cd "$(dirname "$0")/.."; G="../Godot.app/Contents/MacOS/Godot"; rm -f captures/s_*.png(N)
[ -n "$IMPORT" ] && "$G" --headless --path jeu --import 2>&1 | grep -iE "error" | sort -u | head
perl -e 'alarm shift; exec @ARGV' ${LIMITE:-45} "$G" --path jeu res://scenes/studio.tscn --resolution ${TAILLE:-560x560} --fixed-fps 60 -- "essai=$1" ${=OPT} 2>&1 | grep -iE "error|at:|warning" | sort | uniq -c | head -${L:-14}
atelier/venv/bin/python atelier/blender/planche.py captures/s.jpg,4 captures/s_*.png
