"""La carte des sols, vue de dessus à 20 cm près : ce que le maillage du terrain est trop grossier pour porter.
rouge : bord des chemins ; vert : sable d'Édredon ou tapis de feuilles de Flanelle ; bleu : pavés ; alpha : bord de l'eau douce.
Une distance d'un mètre vaut un huitième ; 0,5 est le bord, au-dessus on est dedans. Écrit sols*.bin et sols.json"""

import sys, json

D = sys.argv[sys.argv.index("--") + 1]
sys.path.insert(0, D)
from ile2_forme import *

J = D + "/../../jeu/modeles/"
PAS = 0.2
FICHE = {}
rampe8 = lambda d: np.clip(0.5 - d / 8, 0, 1)


def carte(nom, lo, hi, f):
    n = [int(round((hi[i] - lo[i]) / PAS)) for i in (0, 1)]
    x = lo[0] + (np.arange(n[0]) + 0.5) * PAS
    y = hi[1] - (np.arange(n[1]) + 0.5) * PAS  # la première ligne est au nord : z croît vers le sud
    X, Y = np.meshgrid(x, y)
    C = np.stack([np.broadcast_to(c, X.shape) for c in f(X, Y)], -1)
    (C * 255 + 0.5).astype("uint8").tofile(J + nom + ".bin")
    FICHE[nom] = {"l": n[0], "h": n[1], "x": lo[0], "z": -hi[1], "dx": hi[0] - lo[0], "dz": hi[1] - lo[1]}
    print("SOLS", nom, n)


def edredon(x, y):
    e = etang(x, y)
    sable = np.minimum(e - 0.95 - 0.35 * bruit(x, y, 4), lagon(x, y) + 1.1 * bruit(x, y, 6) - 8.8 - 0.3 * bruit(x, y, 1.6))
    vil = np.hypot(x - 0.5, (y - 1) * 0.86) + 1.8 * bruit(x, y, 5)
    return rampe8(RESEAU.ecart(x, y)), rampe8(sable), ss(17, 6.5, vil), rampe8(e)


def flanelle(x, y):
    d = dchemin2(x, y)
    feu = 0.42 * bruit(x + 7, y, 9) + 0.2 * bruit(x, y + 3, 3) + 0.08 * bruit(x, y, 1.2) - 0.02
    feu = feu - 0.5 * (1 - ss(1.2, 2.6, d)) - 0.5 * (1 - ss(0.0, 1.5, lac(x, y)))
    vil = np.hypot(x, y - 28) + 1.8 * bruit(x, y, 5)
    return rampe8(d - 1.05), np.clip(0.5 + feu, 0, 1), ss(17, 6.5, vil), rampe8(lac(x, y))


def pont(x, y):
    a = tablier(np.stack([x, y, 0 * x], -1))[2] - 1.2 + 0.30 * bruit(x, y, 2.2) + 0.10 * bruit(x + 31, y, 0.8)
    a = np.where((y > 68.5) & (y < 123), a, 9)
    a = np.minimum(a, np.where(y < 76, dchemin2(x, y) - 1.05, 9))
    a = np.minimum(a, np.where(y > 116, dchemin(x, y - 160) - 1.05, 9))
    return rampe8(a), 0 * x, 0 * x, 0 * x


carte("sols1", (-104, -56), (108, 132), edredon)
carte("sols2", (-84, -84), (90, 80), flanelle)
carte("sols_pont", (-26, 50), (26, 144), pont)
json.dump(FICHE, open(J + "sols.json", "w"))
