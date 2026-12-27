#!/bin/zsh
# publier.sh : exporte le jeu, et prépare les deux fichiers à télécharger dans telechargements ; ne met rien en ligne
set -e; cd "$(dirname "$0")/.."; V=$(sed -n 's/^config\/version="\(.*\)"/\1/p' jeu/project.godot); D="$PWD/telechargements"; T=$(mktemp -d); mkdir -p "$D"; rm -f "$D"/*.zip(N)
../Godot.app/Contents/MacOS/Godot --headless --path jeu --export-release "Mac" "$T/Le Voyage de Pli.app" 2>&1 | grep -E "ERROR" || true
codesign --verify --deep "$T/Le Voyage de Pli.app"; # le jeu part avec ses licences : celle de Godot et celle de Baloo 2 doivent suivre chaque copie
J="$T/Le Voyage de Pli $V"; mkdir -p "$J/Licences"; ditto "$T/Le Voyage de Pli.app" "$J/Le Voyage de Pli.app"; cp licences/*.txt "$J/Licences/"; cp jeu/polices/Baloo2-OFL.txt "$J/Licences/LICENCE-BALOO2.txt"
ditto -c -k --norsrc --keepParent "$J" "$D/Le-Voyage-de-Pli-$V-mac.zip"
# les sources : sans historique, sans fichiers de travail, sans rien de personnel
R="$T/Le-Voyage-de-Pli-$V-sources"; rsync -a --exclude .DS_Store --exclude __pycache__ --exclude .godot --exclude "atelier/venv" --exclude "*.blend1" jeu atelier licences site CODE.md LISEZ-MOI.md .gitignore "$R/"
for P in "$HOME" ${(f)"$(git log --format=%ae 2>/dev/null | sort -u)"}; do ! grep -rlF -- "$P" "$R" "$J" || { echo "Une donnée personnelle traîne dans les fichiers à publier"; exit 1; }; done
ditto -c -k --norsrc --keepParent "$R" "$D/Le-Voyage-de-Pli-$V-sources.zip"; [ -n "$APP" ] && { rm -rf "$APP"; ditto "$T/Le Voyage de Pli.app" "$APP"; }; rm -rf "$T"; ls -lh "$D" | awk 'NR>1{print $5, $9}'; (cd "$D"; shasum -a 256 *.zip)
