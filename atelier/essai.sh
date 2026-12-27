#!/bin/zsh
# essai.sh : parcours automatique en deux moitiés lancées ensemble ; planches captures/a.jpg et captures/b.jpg
cd "$(dirname "$0")/.."; G="../Godot.app/Contents/MacOS/Godot"; [ -n "$IMPORT" ] && "$G" --headless --path jeu --import 2>&1 | grep -A1 "Parse Error" | sort -u > captures/import.txt; [ -s captures/import.txt ] && { cat captures/import.txt; exit 1; }; true
B=("$G" --path jeu); [ -n "$APP" ] && B=("$APP"); for k in ${=PARTIES:-a b}; do ( rm -f captures/${k}_*(N); perl -e 'alarm shift; exec @ARGV' ${LIMITE:-75} "${B[@]}" --resolution 1280x720 --fixed-fps 60 --disable-vsync -- essai=$k "photos=$PWD/captures" > captures/$k.txt 2>&1; atelier/venv/bin/python atelier/blender/planche.py captures/$k.jpg,3 captures/${k}_*.jpg 2>/dev/null ) & done; wait
for k in ${=PARTIES:-a b}; do echo "-- $k"; grep -E "OK |RATÉ|BILAN|IMAGES|ERROR|at:" captures/$k.txt | awk '!v[$0]++' | head -${L:-40}; done
