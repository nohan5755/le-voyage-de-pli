"""Tout ce qui vit sur Flanelle, dans son propre repère : plan2.json et herbe2.bin"""

import sys

D = sys.argv[sys.argv.index("--") + 1]
sys.path.insert(0, D)
import json
from ile2_forme import *

J = D + "/../../jeu/"
G = np.random.default_rng(41)
Q = {}
SOL = ile2
exec(open(D + "/outils_plan.py").read())  # partagé tel quel, avec ses variables


def norm(x, y, z, f=ile2):
    return grad(f, np.stack(np.atleast_1d(x, y, z), 1).astype(float), 0.2)[:, 2]


def mets(n, x, y, cap=0, e=1, dz=0, f=ile2, z0=18.0, **k):
    v = [round(float(v), 3) for v in (x, pose(x, y, f, z0)[0] + dz, -y, cap, e)]
    Q.setdefault(n, []).append(v + list(k.values()))
    return v


g = lambda t: (galet(*t), t[2] + 3.0)
BAT = [
    ("Citrouillette", -10.5, 37.2, -38, 3.2),
    ("Gland", 9.4, 38.4, 236, 2.9),
    ("Bolet", 12.4, 18.4, 138, 3.4),
    ("Citrouillette", 20.0, 35.8, 250, 3.2),
    ("Gland", -17.2, 17.2, 38, 2.9),
    ("Bolet", -20.6, 34.2, -48, 3.4),
    ("Gland", 26.5, 20.6, 120, 2.9),
    ("Bergerie", 47.5, 36.5, 214, 4.4),
    ("Citrouillette", 55.5, -30.0, 176, 3.2),
    ("Cabanon", -14.5, -24.0, -70, 2.6),
    ("Bolet", 4.2, 49.0, 190, 3.4),
    ("Gland", -9.6, 48.0, -15, 2.9),
]
for n, x, y, c, r in BAT:
    mets(n, x, y, c)
for x, y, c, e in ((0, 28, 20, 0.95), (51.5, -41.5, 80, 1.15), (38, -43, 200, 0.85), (-59.5, -19.6, 120, 0.7)):
    mets("CitrouilleG", x, y, c, e, -0.55 * e)  # le fond rond s'enfonce dans l'herbe
mets("Orgues", ORG[0], ORG[1] - 1.5, 0)
mets("PorteO", 0, ORG[1] + 9.2, 90)
EAU = -0.42
Q["Ponton"] = [[15.4, EAU + 0.22, -4.8, 0, 1]]
Q["Barque"] = [[21, EAU, -1.5, 70, 1]]
mets("Tete2", -90, 6, 0, 1, 0, lambda p: p[..., 2] + 1.5)


def pont_sur(x, y, cap, f, h):
    """un pont dont les deux bouts reposent sur les berges, à la hauteur du sol"""
    D = np.linspace(-1.3, 1.3, 53)
    Z = pose(np.full(106, float(x)), np.concatenate([y + D - 3.05, y + D + 3.05]), f, h).reshape(2, -1)
    i = int(np.argmin(np.abs(Z[0] - Z[1]) + 0.15 * np.abs(D)))
    y = y + D[i]
    z = Z[:, i]
    print("PONT berges", np.round(z, 2))
    Q.setdefault("Pont", []).append([x, round(float(z.max()) + 0.10, 3), -round(float(y), 3), cap, 1])


pont_sur(52.0, 5 + 1.5 * np.sin(52 * 0.15), 90, ile2, 3.0)
Q["EauForme"] = surface_eau(lac, (11, -8), (80.5, 17), pas=0.3)
PNJ = dict(
    Girolle=(-3.6, 30.6, 30),
    Tricotin=(37.4, 31.4, 200),
    Ficelle=(-21.4, -32.4, 60),
    Seraphin=(3.8, -37.6, 100),
    Marron=(38.4, -31.6, 60),
)
for n, (x, y, c) in PNJ.items():
    mets("PNJ_" + n, x, y, c)
MO = [(-12.5, 6.0, 60), (-46.0, 30.0, -30), (57.0, 26.0, 160)]
for x, y, c in MO:
    mets("Moulinet", x, y, c)
# les évents : l'ordre compte, flanelle.gd dit lesquels soufflent toujours et lesquels attendent une course
EV = [(-16, -37.0), (-37, -32), (59, -13), (14, -42), (-26, 6)]
for (x, y), c in zip(EV, G.uniform(0, 360, 6)[[0, 1, 2, 4, 5]]):
    mets("Event", x, y, c)
    Q["Event"][-1][1] = assise(x, y, ile2, 18.0)
mets("Perchoir", -19.0, -35.4, -160)
mets("Rouet", 40.4, 34.6, 20)
mets("Epouvantail", 49.5, -38, 120)
mets("Epouvantail", 41, -37.5, 60)
mets("Brouette", 36.4, -28.2, 30)
mets("Brouette", 5.2, 24.6, 140)
TA = [(-27, -41.5), (-41.5, -33.5), (-12.5, -45)]
for x, y in TA:
    mets("Tambour", x, y, 0)
VID = (
    [(0, 28, 6.0)]
    + [(x, y, r) for _, x, y, _, r in BAT]
    + [(x, y, 2.6) for x, y, _ in MO]
    + [(x, y, 3.4) for x, y in EV]
    + [(x, y, 2.6) for x, y in TA]
    + [
        (51.5, -41.5, 3.4),
        (38, -43, 2.8),
        (-59.5, -19.6, 2.4),
        (ORG[0], ORG[1] - 1, 15.6),
        (0, -44, 5),
        (52, 5, 4.5),
        (15.6, 4.8, 3),
        (-19, -35.4, 3.4),
        (40.4, 34.6, 2.2),
        (49.5, -38, 1.2),
        (36.4, -28.2, 1.6),
    ]
    + [(x, y, 2.6) for x, y, _ in PNJ.values()]
)


def libre(x, y, d=2.4, b=3.5):
    return bord2(x, y) > b and dchemin2(x, y) > d and lac(x, y) > 1.4 and all(np.hypot(x - a, y - c) > r + 1.0 for a, c, r in VID)


# arbres, buissons et rochers : semis figé, seulement reposé sur le terrain et écarté de la montée
def semis():
    for n, l in json.load(open(D + "/semis2.json")).items():
        l = np.array(l)
        x, y = l[:, 0], -l[:, 2]
        k = bord2(x, y) > 1.0
        d, _ = montee(x, y)
        z = l[:, 1].copy()
        z[k] = pose(x[k], y[k]) - (0.09 * l[k][:, 4] if n.startswith("Citrouille") else 0)
        ok = (k | (z > 3.0)) & ((np.hypot(x - 51.5, y + 41.5) > 3.6) | (not n.startswith("Citrouille"))) & (lac(x, y) > 0.9) & (d > (3.6 if n in ("Erable", "Sapin") else 3.0)) & (dchemin2(x, y, 0) > 1.6)
        print("SEMIS", n, int((~ok).sum()), "ecartes")
        Q[n] = [[round(float(v), 3) for v in (a, h, c, e, f)] for (a, _, c, e, f), h, o in zip(l, z, ok) if o]


semis()
for x, y, e in ((22.2, -6.3, 1.15), (25.9, -6.5, 1.0), (21.9, -3.6, 0.9), (26.4, -4.6, 0.8)):
    mets("Rocher%d" % (int(x) % 3), x, y, x * 40, e, -0.15)  # les rochers de la source
for x, y, c in (
    (-3, 52, 0),
    (2.6, 58, 180),
    (-3.4, 64, 0),
    (-5.4, 24.6, 40),
    (5.6, 31.6, 200),
    (-0.8, 35.4, 250),
    (11.6, 30.4, 0),
    (20.8, 25.4, 90),
    (-14.6, 31, 300),
    (-22.6, 19.4, 70),
    (4.2, 16, 180),
    (-0.8, 7, 0),
    (4.4, -6, 180),
    (-1.4, -20, 0),
    (3.6, -31, 180),
    (-3.6, -37.4, 0),
    (17, -26.8, 270),
    (31, -33, 90),
    (46.9, -26.2, 150),
    (49.4, -6, 0),
    (54.4, 13, 180),
    (33.6, 31, 270),
    (-17, -26.4, 270),
    (-33, -28.4, 60),
    (-49, -20.6, 60),
    (-27.4, 16.2, 60),
    (-38.6, 11.2, 90),
    (-54.4, 18.8, 20),
    (-61, -3, 0),
    (12.6, 7, 300),
):
    mets("Lampion", x, y, c)
for x, y, c in ((0, 45.4, 5), (-7.4, 29.8, 95), (7.2, 28.8, 88), (0.8, 20.4, 4), (27.5, 31.6, 86), (1.4, -29.6, 0)):
    mets("Guirlande", x, y, c + 90 if c < 50 else c - 90)
for x, y, c in ((2.8, 22.8, 200), (3.4, -23.4, 200), (33.6, 25.8, 30), (-20.6, 20.2, 60), (-2.9, 60.4, 180)):
    mets("Panneau", x, y, c)
for x, y, c in ((-4.4, 34.2, -60), (4.6, 33.6, 230), (-61.9, -11.8, 126), (12.8, 9.4, 250), (27.6, -28.0, 90)):
    mets("Banc", x, y, c)
for x, y, c in ((-2.6, 41.2, 0), (56.6, 7.6, 0), (6.6, -38.8, 0)):
    mets("Boite", x, y, c)
for x, y, c, e in ((-13.4, 40.4, 20, 1), (12.6, 41.0, 50, 0.9), (23.4, 33.4, 0, 1), (44.6, 32.6, 30, 1), (52.6, -26.6, 10, 0.9)):
    mets("Caisse", x, y, c, e)
for x, y in ((-7.4, 40.4), (15.4, 21.6), (50.0, 40.4), (58.6, -27)):
    mets("Tonneau", x, y, 70 * x)
for x, y, c in ((42.6, 41, 20), (43.8, 41.8, 80), (-42.6, 19.4, 30), (-38.4, 18.9, 100), (34, -37.4, 60)):
    mets("Foin", x, y, c)
PRE = (33.4, 38.0, 5.4)
for i in range(14):
    a = i / 14 * 2 * np.pi
    x, y = PRE[0] + PRE[2] * np.cos(a), PRE[1] + PRE[2] * np.sin(a)
    if i not in (10,):
        mets("Barriere", x, y, np.degrees(a) + 90, 0.86)
for i in range(6):
    mets(
        "Mouton",
        (PRE[0] if i < 4 else 52) + 2.3 * np.cos(i * 1.7),
        (PRE[1] if i < 4 else 31) + 2.3 * np.sin(i * 1.7),
        i * 70,
        [1, 0.85, 1.05, 0.6, 1.1, 0.7][i],
    )
for x, y, e in ((-8.8, 22.6, 1.1), (30, -22, 1.3), (-46.5, -45.5, 1.5), (-37, 7.6, 1.2), (18, -60, 1.3), (64, 12, 1.2), (53.4, 38.2, 1.4), (-43.0, 32.4, 1.25)):
    mets("Champignon", x, y, 0, e)
for x, y, dz, c in ((-30, 62, 17, 30), (40, 60, 21, 200), (72, -46, 24, 100), (-74, -36, 22, 300)):
    Q.setdefault("Ballon", []).append([x, dz, -y, c, 1])
for x, y, dz in ((-14, 30, 13), (22, 44, 15), (44, -24, 14), (-56, 30, 18), (6, -22, 16)):
    Q.setdefault("CerfVolant", []).append([x, pose(x, y)[0] + dz, -y, 0, 1.5])


def enn(gr, mi, *l):
    for t, x, y in l:
        mets("Ennemi", x, y, 0, 1, 0, t=t, g=gr, m=mi)


enn("f_sud", 7, ("grognon", -15.5, 3.5), ("grognon", -10, 1.5), ("chauve", -14, -1))
enn("f_plateau", 7, ("grognon", -43, 28), ("ronfleur", -46.5, 26.5), ("cracheur", -49, 31))
enn("f_est", 7, ("grognon", 60, 22), ("fouisseur", 57.5, 19.5), ("grognon", 62.5, 28))
enn("f_bois", 7, ("grognon", 18, -46), ("cracheur", 22, -49), ("grognon", 25, -45))
enn("f_lac", 7, ("chauve", 34, -2), ("grognon", 36, 0))
enn("f_fil1", 8, ("cracheur", 62, -4), ("grognon", 64, -1), ("grognon", 60, -6))
enn("f_fil2", 8, ("cracheur", 26, -60), ("cracheur", 31, -57), ("fouisseur", 28, -54))
enn("f_ouest", 7, ("fouisseur", -34, -14), ("grognon", -37, -16), ("grognon", -31, -17))
enn("f_sudest", 7, ("fouisseur", 40, -50), ("ronfleur", 43, -52))
enn("f_sudo", 9, ("grognon", -22, -62), ("chauve", -20, -66), ("cracheur", -25, -61))
enn("f_chip", 8, ("chipeur", 22, -34))
enn("f_nord", 7, ("chauve", -28, 50), ("grognon", -26, 53), ("grognon", -31, 52))
for x, y in ((64, -3), (28.5, -57.5)):
    mets("PeloteV", x, y, 0, 1, 0.0)
mets("Voleur", 26, -38)
for x, y, dz in ((0, 28, 3.9), (9.4, 38.4, 6.6), (-20.6, 34.2, 5.6), (12.4, 18.4, 5.6), (20.4, 5, 1.7), (4.2, 49.0, 5.6)):
    Q.setdefault("Timbre", []).append([x, round(float(pose(x, y)[0] if (x, y) not in ((0, 28),) else 0) + dz, 2), -y, 0, 1])
for x, y, dz in ((47.5, 36.5, 7.0), (51.5, -41.5, 5.0), (-46.5, -45.5, 6.0), (70, 14, 1.0), (23, -65, 1.0), (-61.2, -25.5, 1.0)):
    mets("Timbre", x, y, 0, 1, dz)
for x, y, dz in (
    (-46, 30, 7.4),
    (PIL[2][0] - 1, PIL[2][1] - 1, 1.0),
    (PIL[5][0] - 0.6, PIL[5][1] - 0.6, 1.0),
    (-30, float(yc(-30.0)), 1.2),
):
    mets("Timbre", x, y, 0, 1, dz)
mets("Timbre", 26.5, -11.0, 0, 1, 1.0)  # sur la crête, au-dessus de la cascade
mets("Timbre", PIL[3][0] - 0.5, PIL[3][1], 0, 1, 1.0)
FL = []
x = G.uniform(-78, 82, 8000)
y = G.uniform(-78, 72, 8000)
k = (bord2(x, y) > 1.5) & (dchemin2(x, y) > 1.35) & (lac(x, y) > 0.8) & (bruit(x + 30, y, 6) > 0.05)
for a, b, r in VID:
    k &= np.hypot(x - a, y - b) > r
x, y = x[k][:2300], y[k][:2300]
z = pose(x, y)
k = norm(x, y, z) > 0.8
Q["Fleurs"] = [[round(float(a), 2), round(float(c), 2), round(float(-b), 2)] for a, b, c in zip(x[k], y[k], z[k])]
xs = np.linspace(60, 95, 700)
b = bord2(xs, 5.0)
Q["Chute"] = [float(xs[np.nonzero(b > 0)[0][-1]]), -5.0]
Q["Orgue"] = [ORG[0], pose(0, ORG[1] + 12)[0], -ORG[1]]
Q["Col"] = [1.5, 0, 13.0]
Q["Piliers"] = [[a, h, -b, r] for a, b, r, h in PIL]
zc = np.linspace(-9, -2, 200)
h = pose(np.full(200, 24.0), zc)
i = int(np.nonzero(h > h.max() - 0.45)[0][-1])
Q["Saut"] = [24.0, float(h[i]), -float(zc[i])]  # la source jaillit de l'arête de la falaise
rives(lac, lambda x, y: EAU, (11, -8), (50, 17), [(24, Q["Saut"][2] * -1 + 1.5, 4.2), (15.6, 4.8, 3.4), (21, 1.5, 3.0), (52, 5, 3)], 52, 12)
json.dump(Q, open(J + "modeles/plan2.json", "w"))
print(
    "PLAN2",
    {k: len(v) for k, v in Q.items()},
    Q["Chute"],
    Q["Saut"],
    round(time.time() - T0) if "T0" in globals() else "",
    flush=True,
)
n = 370000
x = G.uniform(-78, 82, n)
y = G.uniform(-78, 72, n)
k = bord2(x, y) > 0.6
x, y = x[k], y[k]
k = (dchemin2(x, y) > 1.08 + 0.35 * G.random(len(x))) & (lac(x, y) > 0.5) & (G.random(len(x)) < 0.74 + 0.26 * bruit(x, y, 5))
for a, b, r in VID:
    k &= np.hypot(x - a, y - b) > min(r * 0.8, 14.0)
x, y = x[k], y[k]
z = pose(x, y)
k = (norm(x, y, z) > 0.80) & (z > -1.5)
H = [np.stack([x, z, -y, 0.75 + 0.5 * G.random(len(x)) + 0.25 * bruit(x, y, 6)], 1)[k]]
for t in PETITS2:
    m = int(t[3] ** 2 * 42)
    a = G.uniform(-t[3], t[3], (m, 2))
    a = a[np.hypot(*a.T) < t[3] * 0.88]
    X, Y = a[:, 0] + t[0], a[:, 1] + t[1]
    z = pose(X, Y, galet(*t), t[2] + 3)
    H.append(np.stack([X, z, -Y, 0.8 + 0.4 * G.random(len(X))], 1)[z > t[2] - 1.5])
# le pont : son tracé pour le jeu, son herbe et ses fleurs, semées à part car il n'apparaît qu'une fois les mains jointes
yy = np.arange(62, 133, 1.0)
xx = axe(yy)[0]
Q["PontAxe"] = [
    [round(float(a), 3), round(float(c), 3), round(float(-b), 3)] for a, b, c in zip(xx, yy, pose(xx, yy, poignee, 3.0))
]
n = 26000
x = G.uniform(-15, 15, n)
y = G.uniform(66, 127, n)
P0 = np.stack([x, y, x * 0], 1)
_, _, a, w = tablier(P0)
k = (a > 1.3 + 0.4 * G.random(n)) & (a < w + 0.9) & (G.random(n) < 0.72 + 0.28 * bruit(x, y, 4))
x, y, a, w = x[k], y[k], a[k], w[k]
z = pose(x, y, poignee, 3.0)
sol = np.where(y < 96, 1.0, 2.0)


def sur(x, y, z):
    r = np.full(len(x), -99.0)
    k = (y < 96) & (bord2(x, y) > 0.3)
    r[k] = pose(x[k], y[k])
    k = (y > 96) & (bord(x, y - 160) > 0.3)
    r[k] = pose(x[k], y[k] - 160, ile)
    return z > r - 0.02  # seulement où le pont recouvre l'île


k = (norm(x, y, z, poignee) > 0.76) & (z > -2.0) & sur(x, y, z)
np.stack([x, z, -y, 0.62 + 0.45 * G.random(len(x)) + 0.2 * bruit(x, y, 5)], 1)[k].astype("<f4").tofile(
    J + "modeles/herbe_pont.bin"
)
print("HERBE PONT", int(k.sum()))
i = np.nonzero(k & (a > 1.7))[0][::150]
Q["FleursPont"] = [[round(float(x[j]), 2), round(float(z[j]), 2), round(float(-y[j]), 2)] for j in i]
json.dump(Q, open(J + "modeles/plan2.json", "w"))
H = np.concatenate(H).astype("<f4")
H.tofile(J + "modeles/herbe2.bin")
print("HERBE2", len(H))
