#!/bin/zsh
# enseigne.sh : refait la police du jeu, le titre, les bandes du menu et l'icône de l'app. Aperçus : captures/lettres/apercu.jpg et icone.png
cd "$(dirname "$0")/.."; D=$PWD/captures/lettres; mkdir -p $D; B=../Blender.app/Contents/MacOS/Blender
( $B --background --python atelier/blender/police.py -- $PWD/jeu/polices > $D/police.txt 2>&1 ) &
for t in ${=1:-titre pli ruban icone}; do ( $B --background --python atelier/blender/lettres.py -- $D $t > $D/$t.txt 2>&1 ) & done; wait
grep -hE "Error|Traceback" $D/*.txt
atelier/venv/bin/python atelier/scripts/enseigne.py $D jeu/interface $D/apercu.jpg && mv jeu/interface/icone.png $D/renard-enveloppe.png
atelier/venv/bin/python atelier/scripts/icone.py jeu/icone.png && cp jeu/icone.png $D/icone.png
../Godot.app/Contents/MacOS/Godot --headless --path jeu --import 2>&1 | grep -E "ERROR|Error" | sort | uniq -c | head
