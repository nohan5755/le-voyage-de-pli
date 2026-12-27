#!/bin/zsh
# film.sh "village course …" : tourne ces plans avec le jeu, image et son ; captures/film/<plan>.avi et <plan>.txt (où couper)
cd "$(dirname "$0")/.."; G="$PWD/../Godot.app/Contents/MacOS/Godot"; J=${JEU:-$PWD/jeu}; D=${SORTIE:-$PWD/captures/film}; mkdir -p $D
print -l ${=1} | xargs -P ${P:-2} -I{} zsh -c 'n="{}"; perl -e "alarm shift; exec @ARGV" '${LIMITE:-170}' "$0" --path "$1" --resolution '${TAILLE:-1920x1080}' --write-movie "$2/$n.avi" --fixed-fps '${IPS:-60}' -- '${NET:-net=1.4}' essai=film_${n%%-*} nom=${n#*-} > "$2/$n.txt" 2>&1; true' "$G" "$J" "$D"
for n in ${=1}; do echo "$n : $(grep -E '^(COUPE|FIN)' $D/$n.txt | tr '\n' ' ') $(grep -cE 'SCRIPT ERROR' $D/$n.txt) erreur(s)"; done
