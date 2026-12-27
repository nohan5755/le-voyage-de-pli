"""Contrôle : aucun arbre, rocher ou meuble trop près de l'anneau de départ d'une course."""

import ast
import json
import math
import re

source = open("jeu/scripts/courses.gd", encoding="utf8").read()
bloc = re.search(r"const TRACES := (\{.*?\n\})", source, re.S).group(1)
TRACES = ast.literal_eval(re.sub(r"#.*", "", bloc))
IGNORES = {"Ennemi", "Timbre", "Anneau", "Pli", "Fleur"}

for cle, (nom, ile, _duree, points, depart, *_) in TRACES.items():
    plan = json.load(open("jeu/modeles/plan%s.json" % ("2" if ile == 2 else "")))
    dx, dz = points[0][0] - depart[0], points[0][2] - depart[2]
    d = math.hypot(dx, dz)
    ax, az = depart[0] + dx / d * 2.4, depart[2] + dz / d * 2.4
    pres = []
    for sorte, l in plan.items():
        if sorte in IGNORES or not isinstance(l, list):
            continue
        for q in l:
            if isinstance(q, list) and len(q) > 2 and all(isinstance(v, (int, float)) for v in q[:3]):
                r = math.hypot(q[0] - ax, q[2] - az)
                if r < 3.2 and abs(q[1] - depart[1]) < 4:
                    pres.append((round(r, 1), sorte, [round(v, 1) for v in q[:3]]))
    print(nom, "anneau", [round(ax, 1), round(az, 1)], sorted(pres)[:4] or "dégagé")
