"""Le Grand Pli : feuilles, cachets, cœurs et signes de l'interface, en papier plié. python papier.py <dossier>
Les couleurs sont celles d'ART_DIRECTION.md. Chaque pièce est dessinée huit fois trop grande, puis réduite."""

import sys
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter as gf

O = sys.argv[1]
G = np.random.default_rng(3)
K = 8
PAPIER, CREUX, KRAFT, ENCRE = "#fff6e2", "#f3e2c0", "#dcc7a4", "#3a2433"
ROUX, LAGON, NUIT, CORAIL, OR = "#fb752c", "#2cb2c7", "#2f4468", "#e85a45", "#ffc53d"
OMBRE = (42, 16, 48, 64)


class Piece:
    def __init__(self, w, h):
        self.t = (w, h)
        self.i = Image.new("RGBA", (w * K, h * K))

    def poly(self, P, c):
        j = Image.new("RGBA", self.i.size)
        ImageDraw.Draw(j).polygon([(x * K, y * K) for x, y in P], fill=c)
        self.i.alpha_composite(j)
        return self

    def trait(self, P, ep=5, c=ENCRE, ferme=True):
        d = ImageDraw.Draw(self.i)
        L = [(x * K, y * K) for x, y in (list(P) + [P[0]] if ferme else P)]
        for a, b in zip(L, L[1:]):
            d.line([a, b], fill=c, width=int(ep * K))
        for x, y in L:
            r = ep * K / 2
            d.ellipse([x - r, y - r, x + r, y + r], fill=c)
        return self

    def forme(self, P, c, ep=5, ombre=5):
        if ombre:
            self.poly([(x, y + ombre) for x, y in P], OMBRE)
        return self.poly(P, c).trait(P, ep)

    def sauve(self, n, grain=0.0):
        i = self.i.resize(self.t, Image.LANCZOS)
        if grain:  # le grain du papier, à peine visible
            a = np.array(i).astype(float)
            b = gf(G.normal(size=a.shape[:2]), 1.0) * 3 + gf(G.normal(size=a.shape[:2]), (0.6, 6)) * 4
            a[..., :3] += (b * grain)[..., None] * (a[..., :3].min(-1, keepdims=True) > 90)
            i = Image.fromarray(np.clip(a, 0, 255).round().astype("uint8"))
        i.save(f"{O}/{n}.png")


def feuille(n, w, h, coin, c=PAPIER, d=CREUX, m=10, ep=5, ombre=6, grain=1.0):
    """une feuille au coin rabattu ; se découpe en neuf, marges plus grandes que le coin"""
    p = Piece(w, h)
    x, y = w - m, h - m
    p.forme([(m, m), (x - coin, m), (x, m + coin), (x, y), (m, y)], c, ep, ombre)
    T = [(x - coin, m), (x, m + coin), (x - coin, m + coin)]
    p.poly(T, d).trait(T, ep * 0.8).sauve(n, grain)


for n, c, d in (
    ("etiq_papier", PAPIER, CREUX),
    ("etiq_or", OR, "#eda51f"),
    ("etiq_corail", "#ffd9b8", ROUX),
    ("etiq_nuit", NUIT, "#23324f"),
    ("etiq_gris", "#eadbbd", KRAFT),
):
    feuille(n, 120, 100, 18, c, d, ep=4, ombre=5)
feuille("enveloppe", 320, 280, 84, m=16, ombre=10)
feuille("timbre_filet", 124, 132, 28)
# une touche de clavier : du papier aux coins cassés
p = Piece(64, 64)
a, b, e = 10, 54, 7
p.forme([(a + e, a), (b - e, a), (b, a + e), (b, b - e), (b - e, b), (a + e, b), (a, b - e), (a, a + e)], "#fffaf0", 3.2, 4).sauve("touche", 0.4)


def cachet(n, c, d, signe):
    """une petite enveloppe pliée"""
    p = Piece(128, 128)
    P = [(40, 12), (98, 18), (116, 60), (94, 110), (34, 113), (11, 66)]
    p.forme(P, c, 9, 6)
    if signe == "ok":
        p.trait([(38, 64), (56, 83), (90, 43)], 12, PAPIER, False)
    elif signe == "env":
        p.poly([(24, 34), (64, 70), (105, 34), (98, 20), (40, 14)], d).trait([(30, 40), (64, 72), (101, 40)], 7, ENCRE, False)
    p.trait(P, 9).sauve(n)


cachet("sceau", CORAIL, "#c9432f", "env")
cachet("sceau_or", OR, "#eda51f", "env")
cachet("sceau_ok", LAGON, "#1b8ea3", "ok")
cachet("sceau_vide", "#e8d8b8", KRAFT, "")
for n, F in (("coeur", ("#ff9474", "#f4654c", "#ee5d48", "#c9432f")), ("coeur_vide", ("#cfc3c4", "#b9acb1", "#c0b3b7", "#a3959d"))):
    p = Piece(96, 96)
    P = [(48, 28), (28, 8), (8, 24), (10, 48), (48, 88), (86, 48), (88, 24), (68, 8)]
    p.poly([(x, y + 4) for x, y in P], OMBRE)
    for q, c in zip(([P[0], P[1], P[2], P[3]], [P[0], P[7], P[6], P[5]], [P[0], P[3], P[4]], [P[0], P[5], P[4]]), F):
        p.poly(q, c)
    p.trait(P, 7).sauve(n)
# la flèche : un avion de papier vu de dessus
p = Piece(64, 64)
P = [(32, 5), (55, 56), (32, 45), (9, 56)]
p.poly(P, PAPIER).poly([P[0], P[1], P[2]], ROUX).trait([P[0], P[2]], 3, ENCRE, False).trait(P, 5).sauve("fleche")
# la poignée des curseurs : une enveloppe rousse
p = Piece(52, 48)
P = [(6, 6), (46, 6), (46, 38), (6, 38)]
p.forme(P, ROUX, 4, 4).poly([(6, 6), (46, 6), (26, 25)], "#ffb06b").trait([(6, 6), (26, 25), (46, 6)], 3.5, ENCRE, False).trait(P, 4).sauve("poignee")
