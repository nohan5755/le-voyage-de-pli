#!/bin/zsh
# galerie.sh "Nom,Nom" : planche captures/g.jpg des personnages dans le moteur ; OPT="titre=1.0,2.5" TAILLE=1280x900 COL=3 galerie.sh : l'animation du titre
cd "$(dirname "$0")/.."; G="../Godot.app/Contents/MacOS/Godot"; rm -f captures/g_*.png(N)
[ -n "$IMPORT" ] && "$G" --headless --path jeu --import 2>&1 | grep -E "Parse Error|SCRIPT|at: GDS" | sort -u | head
perl -e 'alarm shift; exec @ARGV' 45 "$G" --path jeu res://scenes/galerie.tscn --resolution ${TAILLE:-520x520} -- "galerie=$1" fichier=${F:-persos} ${=OPT} 2>&1 | grep -iE "error|at:" | sort | uniq -c | head
atelier/venv/bin/python atelier/blender/planche.py captures/g.jpg,${COL:-6} captures/g_*.png
