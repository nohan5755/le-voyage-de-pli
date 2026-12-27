#!/bin/zsh
# compile.sh : importe, vérifie que tous les scripts se compilent, échoue sinon
cd "$(dirname "$0")/../jeu"; G="../../Godot.app/Contents/MacOS/Godot"; python3 ../atelier/scripts/pieges.py scripts
R=$("$G" --headless --path . --import 2>&1 | grep -A3 -E "Parse Error|Compile Error|SHADER ERROR" | sort -u | head -20; for f in scripts/*.gd; do "$G" --headless --path . --check-only --script res://$f 2>&1 | grep -A2 "Parse Error" & done; wait)
echo "$R"; [ -z "$R" ]
