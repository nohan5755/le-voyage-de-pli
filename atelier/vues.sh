#!/bin/zsh
# vues.sh "x/y/z/cap/tangage,..." : planche captures/v.jpg du monde
cd "$(dirname "$0")/.."; G="../Godot.app/Contents/MacOS/Godot"; rm -f captures/v_*(N)
[ -n "$IMPORT" ] && "$G" --headless --path jeu --import 2>&1 | grep -E "ERROR|SCRIPT|at:" | sort -u | head
perl -e 'alarm shift; exec @ARGV' ${LIMITE:-45} "$G" --path jeu res://scenes/vues.tscn --resolution 1280x720 -- "vue=$1" ${=OPT} ${COUT:+cout=1} 2>&1 | grep -E "ERROR|WARNING|at:|DESSINS" | sort | uniq -c | head -${L:-14}
atelier/venv/bin/python atelier/blender/planche.py captures/v.jpg,2 captures/v_*.jpg
