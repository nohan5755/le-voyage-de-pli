#!/bin/zsh
# icones.sh : icônes, portraits et carte de l'interface, tirés des modèles du jeu
cd "$(dirname "$0")/.."; G="../Godot.app/Contents/MacOS/Godot"
"$G" --headless --path jeu --import 2>&1 | grep -A2 -E "Parse Error|SCRIPT ERROR" | sort -u | head -20
F='ERROR|at:'
for q in t c e; do ( perl -e 'alarm shift; exec @ARGV' 50 "$G" --path jeu res://scenes/icones.tscn --resolution 400x400 -- que=$q 2>&1 | grep -E $F | sort | uniq -c | head -6 ) & done
[ -n "$GARDE" ] && { wait; exit }
( perl -e 'alarm shift; exec @ARGV' 90 "$G" --path jeu res://scenes/icones.tscn --resolution 400x400 2>&1 | grep -E $F | sort | uniq -c | head -12 ) &
P=atelier/venv/bin/python; mkdir -p captures/objets
( perl -e 'alarm shift; exec @ARGV' 60 "$G" --path jeu --disable-vsync res://scenes/icones.tscn --resolution 400x400 -- que=objets cote=300 "liste=$($P atelier/scripts/timbres.py liste)" "dossier=$PWD/captures/objets" 2>&1 | grep -E $F | sort | uniq -c | head -6 ) &
for k in ciel1 ciel2; do ( perl -e 'alarm shift; exec @ARGV' 60 "$G" --path jeu --disable-vsync res://scenes/icones.tscn --resolution 1800x1350 -- carte=$k 2>&1 | grep -E $F | sort | uniq -c | head -6 ) & done; wait
$P atelier/scripts/papier.py jeu/interface; $P atelier/scripts/cire.py jeu/interface; $P atelier/scripts/timbres.py captures/objets jeu/interface
for k in ciel1 ciel2; do $P atelier/scripts/ciel.py captures/$k.png jeu/interface/$k.png; done
