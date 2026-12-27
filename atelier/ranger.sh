#!/bin/zsh
# ranger.sh : remet tout le code du jeu au propre (une instruction par ligne, mise en page officielle de Godot), sans changer un mot
cd "$(dirname "$0")/.."
V=atelier/venv/bin
$V/python atelier/scripts/aerer.py jeu/scripts/*.gd && $V/gdformat -l 130 jeu/scripts/*.gd && atelier/compile.sh
