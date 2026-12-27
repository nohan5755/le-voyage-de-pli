"""Trace les chemins des deux îles : chacun suit la pente la plus douce, contourne arbres et rochers, et mène quelque part.
Relit plan.json et plan2.json, écrit traces.json (relu par chemins.py). Le relief relevé est gardé dans l'archive passée en second."""

import sys, json, heapq, os

A = sys.argv[sys.argv.index("--") + 1 :]
D = A[0]
sys.path.insert(0, D)
from ile2_forme import *

J = D + "/../../jeu/modeles/"
PAS = 0.5
ZONES = {"edredon": (ile, (-104, -56), (108, 131), 19.0, "plan.json"), "flanelle": (ile2, (-84, -84), (90, 76), 18.0, "plan2.json")}


def releve(f, lo, hi, z0):
    x = np.arange(lo[0], hi[0], PAS)
    y = np.arange(lo[1], hi[1], PAS)
    X, Y = np.meshgrid(x, y, indexing="ij")
    X, Y = X.ravel(), Y.ravel()
    z = np.full(len(X), z0)
    act = np.arange(len(X))
    for _ in range(90):
        v = par(f, np.stack([X[act], Y[act], z[act]], 1))
        z[act] -= np.clip(v, -0.5, 2.2) * 0.95
        act = act[(np.abs(v) > 0.02) & (z[act] > -9)]
        if not len(act):
            break
    return z.reshape(len(x), len(y))


def releves():
    if len(A) > 1 and os.path.exists(A[1]):
        return dict(np.load(A[1]))
    R = {n: releve(*q[:4]) for n, q in ZONES.items()}
    if len(A) > 1:
        np.savez(A[1], **R)
    return R


# ce qu'un chemin doit contourner : rayon par pièce, multiplié par l'échelle
GENE = dict(
    Arbre=1.3, Sapin=1.3, Cerisier=1.3, Erable=1.4, Palmier=1.0, Buisson=1.0, Rocher0=1.0, Rocher1=1.0, Rocher2=1.0, Champignon=1.2,
    Lampe=0.8, Lampion=0.8, Boite=0.8, Panneau=0.8, Banc=1.4, Etal=1.7, Caisse=1.1, Tonneau=0.9, Foin=1.4, Barriere=1.5, Puits=1.9,
    Potager=2.6, Linge=1.0, Colonne=1.4, ColonneC=1.4, Event=3.2, Tambour=2.4, CitrouilleG=2.8, Citrouille0=0.7, Citrouille1=0.7,
    Citrouille2=0.7, Epouvantail=1.0, Brouette=1.4, Rouet=1.4, Perchoir=1.4, Moulinet=1.5, Relais=3.4, Maison=3.0, Maison2=3.0,
    Maison3=3.2, Maison4=3.0, Maison5=3.4, Boulangerie=3.7, Mairie=3.4, Etable=4.6, Grange=4.6, Cabanon=2.4, Cabane=2.6, Terrier=3.0,
    Kiosque=2.7, Moulin=2.6, Citrouillette=2.6, Gland=2.1, Bolet=2.1, Bergerie=4.2, Orgues=14.0,
)  # fmt: skip
PORTES = dict(
    Relais=3.7, Maison=3.4, Maison2=3.4, Maison3=3.7, Maison4=3.4, Maison5=3.8, Boulangerie=4.2, Mairie=3.7, Cabanon=2.9, Cabane=3.0,
    Terrier=3.4, Moulin=2.9, Citrouillette=3.0, Gland=2.6, Bolet=2.5, Bergerie=4.6,
)  # fmt: skip


class Ile:
    def __init__(s, nom, H):
        f, s.lo, s.hi, _, p = ZONES[nom]
        s.P = json.load(open(J + p))
        s.H = H
        gx, gy = np.gradient(H, PAS)
        x = s.lo[0] + np.arange(H.shape[0]) * PAS
        y = s.lo[1] + np.arange(H.shape[1]) * PAS
        X, Y = np.meshgrid(x, y, indexing="ij")
        pente = np.hypot(gx, gy)
        c = 1 + 26 * pente**2 + 1.4 * bruit(X, Y, 14.0) ** 2
        c = np.where(pente > 0.75, 400.0, c)
        w = bord(X, Y) if nom == "edredon" else bord2(X, Y)
        c = np.where(w < 3.0, c + 60 * (3.0 - w), c)
        c = np.where(w < 0.8, 1e5, c)
        e = np.minimum(etang(X, Y), lagon(X, Y) + 2.5) if nom == "edredon" else lac(X, Y)
        c = np.where(e < 1.2, c + 30, c)
        c = np.where(e < 0.3, 4000.0, c)
        s.libre = c.copy()
        for n, r in GENE.items():
            for v in s.P.get(n, []):
                if v[1] > (19 if nom == "edredon" else 14):
                    continue
                k = np.hypot(X - v[0], Y + v[2])
                q = r * (v[4] if n not in PORTES else 1)
                c += 90 * np.clip(1 - (k - q) / 1.0, 0, 1) + 3 * np.clip(1 - (k - q) / 2.4, 0, 1)
        for v in s.P.get("Pont", []):  # le pont seul franchit l'eau
            c = np.where((np.abs(X - v[0]) < 0.8) & (np.abs(Y + v[2]) < 3.6), 0.5, c)
        s.C = c
        s.deja = np.zeros(c.shape, bool)

    def ij(s, p):
        return tuple(int(round((p[i] - s.lo[i]) / PAS)) for i in (0, 1))

    def xy(s, q):
        return (s.lo[0] + q[0] * PAS, s.lo[1] + q[1] * PAS)

    def porte(s, n, i, plus=0.0):
        v = s.P[n][i]
        a = np.radians(v[3])
        d = PORTES[n] + plus
        return (v[0] + d * np.cos(a), -v[2] + d * np.sin(a))

    def aller(s, a, b):
        """plus court chemin pondéré ; les chemins déjà tracés attirent un peu les suivants"""
        a, b = s.ij(a), s.ij(b)
        G = {a: 0.0}
        V = {}
        T = [(0.0, a)]
        fini = set()
        C = s.C
        pas = [(i, j, np.hypot(i, j)) for i in (-2, -1, 0, 1, 2) for j in (-2, -1, 0, 1, 2) if (i or j) and np.gcd(i, j) == 1]
        while T:
            _, q = heapq.heappop(T)
            if q == b:
                break
            if q in fini:
                continue
            fini.add(q)
            for i, j, l in pas:
                r = (q[0] + i, q[1] + j)
                if not (0 <= r[0] < C.shape[0] and 0 <= r[1] < C.shape[1]):
                    continue
                k = 0.5 * (C[q] + C[r]) * (0.82 if s.deja[r] else 1.0)
                dz = (s.H[r] - s.H[q]) / (l * PAS)
                g = G[q] + l * PAS * (k + 9 * dz * dz)
                if g < G.get(r, 1e18):
                    G[r] = g
                    V[r] = q
                    heapq.heappush(T, (g + 0.8 * PAS * np.hypot(r[0] - b[0], r[1] - b[1]), r))
        P = [b]
        while P[-1] != a:
            P.append(V[P[-1]])
        return P[::-1]

    def tracer(s, points, tour=2):
        """points de passage reliés un à un, puis adoucis en une seule courbe"""
        L = []
        for a, b in zip(points, points[1:]):
            q = s.aller(a, b)
            L += q if not L else q[1:]
        for i, j in L:
            s.deja[max(i - 1, 0) : i + 2, max(j - 1, 0) : j + 2] = True
        P = np.array([s.xy(q) for q in L])
        P[0], P[-1] = points[0], points[-1]
        # moyenne glissante en gardant les bouts, puis un point tous les 1,2 m
        for _ in range(tour):
            for w in (3, 5, 3):
                Q = P.copy()
                for k in range(1, w + 1):
                    i = np.arange(len(P))
                    m = np.minimum(np.minimum(i, len(P) - 1 - i), k)
                    Q += P[i - m] + P[i + m]
                P = Q / (2 * w + 1)
        t = np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))]
        n = max(2, int(t[-1] / 1.2) + 1)
        u = np.linspace(0, t[-1], n)
        return [[round(float(np.interp(v, t, P[:, i])), 2) for i in (0, 1)] for v in u]


def reseau_edredon(I):
    p = lambda n, i=0, d=0.0: I.porte(n, i, d)
    R = []

    def r(nom, larg, *pts, fin=None, **k):
        P = I.tracer(list(pts))
        R.append(dict(nom=nom, larg=larg, pts=P, **({"fin": fin} if fin else {}), **k))
        return P

    G = 1.25  # la grande route
    r("sud", G, (0, -38.6), (0, -31), (1, -24), (-0.6, -14), (0.8, -5), (0, 1.5))
    r("nord", G, (0, 1.5), (-2.2, 9), (0.6, 15.5), (2, 28), (4.6, 41), (5, 50), (5, 60))
    r("ouest", G, (0, 1.5), (-9, -0.4), (-15, -3), (-28, 3), (-44, 1), (-60, 0), (-76, -2), (-87.4, 4.4))
    r("plage", G, (0, 1.5), (8, 0.8), (15, -3.4), (24, -7.8), (34, -8.5), (45.5, -9.6), (51.6, -11.2))
    m = SENTIER_MOULIN
    R.append(dict(nom="moulin", larg=1.15, pts=I.tracer([(-28, 3), (-33.6, 10.5)]) + [[round(float(v), 2) for v in q[:2]] for q in m[2::2]]))
    r("porte du moulin", 1.05, tuple(m[-1][:2]), p("Moulin"))
    c = SENTIER_CAP
    R.append(dict(nom="promontoire", larg=1.05, pts=I.tracer([(1.5, 2.5), (8.4, 6.4), tuple(c[0][:2])]) + [[round(float(v), 2) for v in q[:2]] for q in c[1::2]]))
    r("vue du promontoire", 0.95, tuple(c[-1][:2]), (27.2, 26.4), fin=2.1)
    r("clairiere", 1.0, (0, -9.4), (9, -11.4), (16.4, -16.6), (20.4, -20.4), fin=3.4)
    r("nord-est", 1.1, (4.8, 43), (24, 54), (46, 68), (63.2, 81.4), fin=2.2)
    # sentiers d'herbe foulée
    r("pont", 0.85, (38.6, -8.9), (42.5, 2.9))
    r("prairie", 0.75, (42.5, 8.2), (47, 24), (46, 46), (43, 66))
    r("terrier", 0.8, p("Terrier"), (-52, -0.2))
    # une porte, un seuil, un bout de chemin
    S = 0.72
    r("relais", 0.95, p("Relais"), (-1.5, 2.5))
    r("maison du puits", S, p("Maison"), (7.6, 0.6))
    r("maison mauve", S, p("Maison2"), (-0.4, -11.6))
    r("maison orange", S, p("Maison", 1), (0.9, 19.2))
    r("mairie", 0.95, p("Mairie"), (0.7, 16.0))
    r("boulangerie", 0.9, p("Boulangerie"), (-6, -16.6), (-0.6, -14.6))
    r("maison bleue", S, p("Maison3"), (0.6, -21.2))
    r("cabanon est", S, p("Cabanon"), (0.3, -27.6))
    r("cabanon ouest", S, p("Cabanon", 1), (-5, -29.6), (0, -31))
    r("ferme", 0.95, (2.0, 28), (-5, 31.2), (-10, 33), (-15.5, 33.6), (-19.4, 38.6))
    r("maison rouge", S, p("Maison5"), (3.0, 34.0))
    r("maison du nord", S, p("Maison4"), (4.4, 40.4))
    r("maison de l'etang", S, p("Maison4", 1), (12.2, 12.2))
    r("kiosque", 0.8, (0.3, 11.6), (4.2, 12.0), fin=0)
    r("kiosque est", 0.8, (9.6, 11.4), (11.8, 11.6))
    r("puits", S, (2.0, 27.6), (-4.6, 28.2))
    R.append(dict(nom="place", disque=[0, 1.5, 4.7]))
    R.append(dict(nom="tour du kiosque", disque=[6.9, 12.9, 3.1]))
    R.append(dict(nom="tour du puits", disque=[-6.4, 28.5, 2.1]))
    R.append(dict(nom="cour du temple", rect=[5, 63.8, 7.2, 5.6]))
    return R


def reseau_flanelle(I):
    p = lambda n, i=0, d=0.0: I.porte(n, i, d)
    R = []

    def r(nom, larg, *pts, fin=None):
        R.append(dict(nom=nom, larg=larg, pts=I.tracer(list(pts)), **({"fin": fin} if fin else {})))

    G = 1.25
    r("nord", G, (0, 70), (-0.4, 62), (-1.5, 52), (0.6, 41), (0, 31))
    r("sud", G, (0.6, 25), (2, 14), (1.5, 0), (1.5, -13), (1, -26), (0, -36), (0, -44.6))
    m = MONTEE
    R.append(dict(nom="plateau", larg=1.15, pts=I.tracer([(-3, 28.4), (-9, 29), (-17, 26), tuple(m[0][:2])]) + [[round(float(v), 2) for v in q[:2]] for q in m[2::2]]))
    r("moulinet du plateau", 0.95, tuple(m[-1][:2]), (-46.6, 28.6), fin=2.3)
    r("est", G, (3, 27.6), (14, 27), (28, 30), (38, 28), (48, 19), (52, 10), (52, 0), (52, -8), (47, -22), (41, -29), (28, -30.6), (15, -28.6), (1, -26))
    r("ouest", 1.15, (1, -26), (-12, -28.8), (-24, -30))
    r("belvedere", 1.0, (-24, -30), (-42, -24), (-63.0, -17.0), (-64.4, -5.6), fin=2.3)
    r("moulinet du village", 0.95, (-2.6, 25.6), (-8, 20), (-12, 9.6), fin=2.6)
    r("ponton", 0.95, (1.5, 3), (9, 4.8), (13.6, 4.8))
    r("moulinet des pres", 0.8, (45.8, 21.6), (55.2, 24.8), fin=2.2)
    S = 0.7
    r("citrouillette", S, p("Citrouillette"), (-4.4, 30.8))
    r("gland du nord", S, p("Gland"), (3.6, 31.6))
    r("bolet du lac", S, p("Bolet"), (3.4, 25.2))
    r("citrouillette est", S, p("Citrouillette", 1), (18.6, 28.0))
    r("gland du sud", S, p("Gland", 1), (-8.0, 20.0))
    r("bolet de l'ouest", S, p("Bolet", 1), (-13.4, 27.0))
    r("gland de l'est", S, p("Gland", 2), (22.6, 28.6))
    r("bergerie", 0.9, p("Bergerie"), (40.4, 27.4))
    r("citrouillette des champs", S, p("Citrouillette", 2), (45.4, -25.0))
    r("cabanon", S, p("Cabanon"), (-12.4, -28.8))
    r("bolet du nord", S, p("Bolet", 2), (-0.8, 49.0))
    r("gland du bois", S, p("Gland", 3), (-1.2, 47.4))
    R.append(dict(nom="place", disque=[0, 28, 5.0]))
    R.append(dict(nom="parvis", rect=[0, -43.4, 3.2, 1.6]))
    return R


if __name__ == "__main__":
    H = releves()
    T = {"edredon": reseau_edredon(Ile("edredon", H["edredon"])), "flanelle": reseau_flanelle(Ile("flanelle", H["flanelle"]))}
    json.dump(T, open(D + "/traces.json", "w"), ensure_ascii=False, indent=0)
    print("TRACES", {k: len(v) for k, v in T.items()})
