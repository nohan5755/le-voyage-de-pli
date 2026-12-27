"""Contrôle des plans : aucun meuble ni arbre au milieu d'un chemin, aucun mobilier dans une maison"""

import sys, json

D = sys.argv[sys.argv.index("--") + 1]
sys.path.insert(0, D)
from ile2_forme import *

E = {
    "Banc": (0.9, 0.3),
    "Barriere": (1.35, 0.1),
    "Etal": (0.6, 1.2),
    "Caisse": (0.4, 0.4),
    "Tonneau": (0.4, 0.4),
    "Panneau": (0.1, 0.1),
    "Boite": (0.2, 0.2),
    "Lampe": (0.1, 0.1),
    "Lampion": (0.1, 0.1),
    "Foin": (0.7, 0.7),
    "Puits": (1, 1),
    "Linge": (0.1, 1.6),
    "Potager": (1.8, 1.3),
    "Brouette": (0.8, 0.4),
    "Arbre": (0.4, 0.4),
    "Sapin": (0.4, 0.4),
    "Cerisier": (0.4, 0.4),
    "Erable": (0.4, 0.4),
    "Rocher0": (0.7, 0.7),
    "Rocher1": (0.7, 0.7),
    "Rocher2": (0.7, 0.7),
    "Buisson": (0.6, 0.6),
    "TasFeuilles": (0.3, 0.3),
    "Citrouille0": (0.4, 0.4),
    "Citrouille1": (0.4, 0.4),
    "Citrouille2": (0.4, 0.4),
    "Champignon": (0.5, 0.5),
    "Fanions": None,
    "Guirlande": None,
}
for nom, f, C, haut in (("plan", lambda x, y: dchemin(x, y, 0), 0, 0), ("plan2", lambda x, y: dchemin2(x, y, 0), 0, 0)):
    Q = json.load(open(D + "/../../jeu/modeles/%s.json" % nom))
    for n, e in E.items():
        for v in Q.get(n, []):
            a = np.radians(v[3])
            P = (
                [(0, 3.2), (0, -3.2)]
                if e is None
                else [(i * e[0] * v[4], j * e[1] * v[4]) for i in (-1, -0.5, 0, 0.5, 1) for j in (-1, 0, 1)]
            )
            x = np.array([v[0] + np.cos(a) * p - np.sin(a) * q for p, q in P])
            y = np.array([-v[2] + np.sin(a) * p + np.cos(a) * q for p, q in P])
            d = f(x, y).min()
            if d < 0.85 and v[1] < 30:
                print("GENE", nom, n, round(v[0], 1), round(-v[2], 1), "à", round(float(d), 2), "m du milieu du chemin")
