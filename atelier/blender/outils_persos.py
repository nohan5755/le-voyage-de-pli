"""Commun à tous les personnages : corps, visages, habits, os et export"""

from sdf import *
from math import sin, cos, pi, radians

nettoyer()
from renard_corps import pastille, cote

S = (1, -1)
SEUL = sys.argv[sys.argv.index("--") + 2 :]


def U(k, *f):
    def g(p):
        d = f[0](p)
        for h in f[1:]:
            d = smin(d, h(p), k)
        return d

    return g


def tube(pts, rs, k=0.02):
    return U(k, *[cone(a, b, ra, rb) for a, b, ra, rb in zip(pts, pts[1:], rs, rs[1:])])


def moins(f, g, k=0.02):
    return lambda p: smax(f(p), -g(p), k)


def miroir(f):
    return lambda p: np.minimum(f(p), f(p * V(-1, 1, 1)))


class Perso:
    def __init__(s, n):
        s.n = n
        s.r = bpy.data.objects.new(n, None)
        bpy.context.collection.objects.link(s.r)
        s.O = {}

    def pose(s, o, piv, parent):
        piv = V(*piv)
        o.data.transform(__import__("mathutils").Matrix.Translation(Vector(-piv)))
        par = s.O.get(parent, (s.r, V(0, 0, 0)))
        o.parent = par[0]
        o.location = Vector(piv - par[1])

    def part(s, nom, f, lo, hi, pas, cols, champs=None, tris=3000, piv=(0, 0, 0), parent=None):
        """cols : couleur de fond puis jusqu'à trois couleurs ; champs(P) : autant de distances (positives à l'intérieur)"""
        P, F = mailler(f, lo, hi, pas)
        o = objet(s.n + "_" + nom, P, F, "k:" + ",".join(cols), tris, f)
        P = sommets(o)
        C = np.zeros((len(P), 4))
        C[:, 3] = 1
        if champs:
            for i, d in enumerate(champs(P)):
                C[:, i] = champ(d, pas * 2.6)
        couleurs(o, C)
        s.pose(o, piv, parent)
        s.O[nom] = (o, V(*piv))
        return o

    def yeux(s, f, c, w, h, parent, dy=-0.7, suffixe="", **k):
        for q in S:
            o = pastille(
                s.n + "_Oeil" + cote(q) + suffixe,
                f,
                (q * c[0], 0, c[1]),
                w,
                h,
                "oeil_" + cote(q),
                14,
                0.004 if dy > -2 else 0.035,
                dy,
                q * k.get("rx", 0),
            )
            s.pose(o, s.O[parent][1], parent)

    def bouche(s, f, z, w, h, parent, mat="bouche", dy=-0.7, x=0, off=0.004):
        o = pastille(s.n + "_Bouche", f, (x, 0, z), w, h, mat, 14, off, dy)
        s.pose(o, s.O[parent][1], parent)


faire = lambda n: not SEUL or n in SEUL
E3 = lambda c, r: ellip(c, r)
