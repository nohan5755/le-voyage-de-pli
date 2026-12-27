#!/bin/zsh
# usiner.sh "plan ile sols …" : relance ces générateurs de blender/ tous ensemble, puis importe dans le jeu
cd "$(dirname "$0")/.."; mkdir -p captures; B=../Blender.app/Contents/MacOS/Blender
for q in ${=1}; do ( $B --background --python atelier/blender/$q.py -- "$PWD/atelier/blender" > captures/usine_$q.txt 2>&1 ) & done; wait
for q in ${=1}; do grep -E "Error|Traceback|File \"" captures/usine_$q.txt | head -8; done
../Godot.app/Contents/MacOS/Godot --headless --path jeu --import 2>&1 | grep -E "ERROR|SHADER|Error" | sort | uniq -c | head
