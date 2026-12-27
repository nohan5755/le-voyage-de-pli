"""Compare deux dossiers de scripts mot à mot, sans tenir compte de la mise en page"""

import pathlib
import re
import sys

MOT = re.compile(r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'|#[^\n]*|\w+|\S')


def mots(chemin):
    trouves = [m for m in MOT.findall(chemin.read_text(encoding="utf8")) if m[0] != "#" and m not in ";(),\\"]
    return [m.replace("'", '"') if m[0] in "'\"" else m for m in trouves]


avant, apres = map(pathlib.Path, sys.argv[1:3])
ecarts = 0
for f in sorted(avant.glob("*.gd")):
    a, b = mots(f), mots(apres / f.name)
    if a != b:
        ecarts += 1
        k = next((i for i, (x, y) in enumerate(zip(a, b)) if x != y), min(len(a), len(b)))
        print(f.name, "|", " ".join(a[k - 6 : k + 8]), "|", " ".join(b[k - 6 : k + 8]))
print(ecarts, "fichier(s) différent(s)")
