"""Placement de tout ce qui vit sur l'archipel : plan.json et herbe.bin"""

import sys, json, time

D = sys.argv[sys.argv.index("--") + 1]
sys.path.insert(0, D)
from ile_forme import *

J = D + "/../../jeu/"
G = np.random.default_rng(12)
Q = {}
SOL = ile
exec(open(D + "/outils_plan.py").read())  # partagé tel quel, avec ses variables


def mets(n, x, y, cap=0, e=1, dz=0, f=ile, z0=19.0, **k):
    v = [round(float(v), 3) for v in (x, pose(x, y, f, z0)[0] + dz, -y, cap, e)]
    Q.setdefault(n, []).append(v + list(k.values()))
    return v


def libre(x, y, d=2.0, b=3.0):
    return (
        bord(x, y) > b
        and dbrise(x, y, CHEMINS_SEMIS) > d
        and etang(x, y, 0) > 1.0
        and lagon(x, y) > 9
        and all(np.hypot(x - a, y - c) > r + 1 for a, c, r in BAT)
        and not (abs(x - 5) < 10 and 52 < y < 74)
    )


g = lambda t, k=2.0: (galet(*t, k), t[2] + 3.0)
# bâtiments : x, y, rayon à laisser libre
BAT = [
    (-9.5, 6.5, 4.6),
    (10.3, -6.6, 3.8),
    (-10, -11, 3.8),
    (8.6, 20.5, 3.8),
    (-7.6, 17.4, 4.2),
    (-66, 33.5, 3.6),
    (57, -19.5, 3.4),
    (-52, -9.5, 3.8),
]
mets("Relais", -9.5, 6.5, -34)
mets("Maison", 10.3, -6.6, 140)
mets("Maison2", -10, -11, 31, 0.95)
mets("Maison", 8.6, 20.5, 190, 0.95)
mets("Mairie", -7.6, 17.4, -20)
mets("Moulin", -66, 33.5, -50)
mets("Cabane", 57, -19.5, 40)
mets("Terrier", -52, -9.5, 62)
mets("Pli", 0.5, -34, 180)
mets("Boite", -5.2, 3.0, 40)
mets("Boite", -30.6, 11.6, 40)
mets("Boite", 53.5, -12.5, 60)
mets("Boite", 8.6, 50, 0)
PNJ = dict(
    Cachet=(-3.6, 3, 35),
    Bernique=(-2.6, 17.2, 70),
    Zephyrine=(-60.6, 31.4, 60),
    Toufik=(61.4, -15.2, 60),
    Lichen=(-48.2, -7.2, 60),
)
for n, (x, y, c) in PNJ.items():
    mets("PNJ_" + n, x, y, c)
mets("PNJ_Puce", PUCE[0] + 2, PUCE[1] + 1, -90, 1, 0, *g(PUCE))
mets("PNJ_Oscar", OSCAR[0] + 1, OSCAR[1] - 2, 20, 1, 0, *g(OSCAR))
# --- arbres
A = []


def arbre(n, x, y, e, mini=2.6):
    if all((x - a) ** 2 + (y - b) ** 2 > mini**2 for a, b in A):
        A.append((x, y))
        mets(n, x, y, G.uniform(0, 360), e)
        return True


arbre("Cerisier", 4.6, 6.2, 1.25)
arbre("Cerisier", 28.5, 29.5, 0.95)
arbre("Cerisier", -16, 24, 1.1)
arbre("Cerisier", 16, -34, 1.05)
arbre("Cerisier", 34, 60, 1.1)
arbre("Cerisier", -71, 27, 0.8)
k = 0
while k < 92:
    x, y = G.uniform(-92, -20), G.uniform(-34, 64)
    f = np.hypot((x + 50) / 36, (y - 10) / 40)
    if (
        f < 1
        and libre(x, y, 2.4, 4)
        and np.hypot(x + 64, y - 32) > 19
        and not (-60 < x < -8 and 26 < y < 38)
        and arbre("Sapin" if G.random() < 0.62 else "Arbre", x, y, G.uniform(0.95, 1.5), 3.4 if G.random() < 0.4 else 4.6)
    ):
        k += 1
k = 0
while k < 46:
    x, y = G.uniform(-95, 95), G.uniform(-42, 128)
    if (
        libre(x, y, 3.0, 4)
        and np.hypot(x - 1, y - 2) > 11
        and np.hypot(x - 21, y + 21) > 9
        and np.hypot(x - 27, y - 26) > 12
        and np.hypot(x + 64, y - 32) > 19
        and np.hypot(x - 5, y - 92) > 36
        and np.hypot((x + 50) / 36, (y - 10) / 40) > 1.05
        and arbre("Arbre", x, y, G.uniform(0.85, 1.35), 6.0)
    ):
        k += 1
for x, y, c in (
    (58, -27, 30),
    (66, 16, 200),
    (59.5, 9.4, 120),
    (90, 14, 250),
    (52, -3, 60),
    (68, -34, 10),
    (70.5, -33.2, 300),
    (96, 3, 210),
):
    A.append((x, y))
    mets("Palmier", x, y, c, G.uniform(0.9, 1.2))
for t, n in ((PUCE, 7), (OSCAR, 6), (PHARE, 4)):
    for i in range(n):
        a = i / n * 6.28 + G.uniform(0, 0.5)
        mets(
            "Cerisier" if t is OSCAR and i % 2 else "Arbre",
            t[0] + t[3] * 0.70 * np.cos(a),
            t[1] + t[3] * 0.70 * np.sin(a),
            G.uniform(0, 360),
            G.uniform(0.7, 1.05),
            0,
            *g(t)
        )
for t in PETITS:
    mets("Cerisier" if t[3] > 5.5 or t[0] == 45 else "Buisson", t[0] + 0.6, t[1] + 0.8, 0, 0.75, 0, *g(t, 1.0))
# --- buissons et rochers
n = 0
while n < 210:
    x, y = G.uniform(-96, 96), G.uniform(-42, 128)
    if (
        libre(x, y, 1.9, 2)
        and np.hypot(x - 21, y + 21) > 7
        and np.hypot(x - 1, y - 2) > 7
        and abs(np.hypot(x + 64, y - 32) - 14) > 5.5
    ):
        mets("Buisson" if n % 5 < 3 else "Rocher%d" % (n % 3), x, y, G.uniform(0, 360), G.uniform(0.55, 1.15) if n % 7 else 1.7)
        n += 1
for i in range(9):
    a = i / 9 * 2 * np.pi + 0.5
    x, y = 21 + 10.6 * np.cos(a), -21 + 10.6 * np.sin(a)
    dbrise(x, y, CHEMINS_SEMIS) > 2.2 and mets("Rocher%d" % (i % 3), x, y, G.uniform(0, 360), G.uniform(1.1, 1.7), -0.2)
for i in range(30):
    a = G.uniform(0, 6.28)
    r = G.uniform(1.25, 1.5)
    x, y = LAG[0] + LAG[2] * r * np.cos(a), LAG[1] + LAG[3] * r * np.sin(a)
    if bord(x, y) > 1.5 and dbrise(x, y, CHEMINS_SEMIS) > 2 and np.hypot(x - 57, y + 19.5) > 5 and abs(y + 14) > 5:
        mets(("Coquille", "Rocher2", "Etoile")[i % 3], x, y, G.uniform(0, 360), G.uniform(0.7, 1.3))
# --- mobilier
for x, y in (
    (2.6, -14),
    (-3, -24),
    (3.3, 5.2),
    (-5.3, 12.4),
    (17.0, 1.0),
    (-12, 1.8),
    (3.4, -33),
    (-2.6, 28),
    (8, 40),
    (-29.6, 8.4),
    (-39.2, 20.6),
    (-52.5, 20.6),
    (37, -6),
    (50, -12.5),
    (27, 52),
    (49, 66.5),
    (-60, 2.5),
    (-86, 7.5),
):
    mets("Lampe", x, y, G.uniform(0, 360))
for x, y, c in (
    (3.35, -7.1, -18),
    (5.9, -7.95, -18),
    (-5.5, -6.5, 80),
    (-5.4, -8.6, 88),
    (-13.2, -5.6, 200),
    (4.6, 17.4, 95),
    (4.8, 24, 85),
    (-87.4, 1.4, 100),
    (-89.0, 4.5, 85),
    (-88.9, 8.3, 60),
    (65.5, 85, -50),
):
    mets("Barriere", x, y, c)
mets("Panneau", 2.4, -2.6, 200)
mets("Panneau", 7.4, 43, 160)
mets("Panneau", -32.2, 5.2, 30)
mets("Panneau", 31, -6, 200)
for n, x, y, c, e in (
    ("Caisse", -13.6, 4.6, 20, 1),
    ("Caisse", -13.2, 3.4, 50, 0.85),
    ("Tonneau", 13.2, -3.2, 205, 1),
    ("Caisse", 13.9, -4.4, 15, 0.9),
    ("Tonneau", -6.6, -13.2, 20, 1),
    ("Tonneau", -62, 37.5, 100, 1),
    ("Caisse", -69.5, 29.5, 30, 1),
    ("Caisse", 54.2, -15.8, 10, 0.9),
    ("Tonneau", 60.5, -21.8, 150, 1),
    ("Banc", 2.7, 7.4, 20, 1),
    ("Banc", -6.2, -3.4, 30, 1),
    ("Banc", -85.2, 7.6, -90, 1),
    ("Etal", 6.2, -1.7, 80, 1),
):
    mets(n, x, y, c, e)


def pont_sur(x, y, cap, f, h):
    """un pont dont les deux bouts reposent sur les berges, à la hauteur du sol"""
    D = np.linspace(-1.3, 1.3, 53)
    Z = pose(np.full(106, float(x)), np.concatenate([y + D - 3.05, y + D + 3.05]), f, h).reshape(2, -1)
    i = int(np.argmin(np.abs(Z[0] - Z[1]) + 0.15 * np.abs(D)))
    y = y + D[i]
    z = Z[:, i]
    print("PONT berges", np.round(z, 2))
    Q.setdefault("Pont", []).append([x, round(float(z.max()) + 0.10, 3), -round(float(y), 3), cap, 1])


pont_sur(42.5, 3 + 1.6 * np.sin(42.5 * 0.17), 90, ile, 3.0)
Q["EauForme"] = surface_eau(etang, (12, -8), (68.0, 14), pas=0.3)
for v in Q["EauForme"]["v"]:  # [x, z, hauteur, part du lagon, effacement, pente, courant]
    x, y = v[0], -v[1]
    n = lambda a: float(niveau(np.array(a), 0))
    v += [round(float(w), 3) for w in (n(x), ss(52, 64, x), ss(67.5, 63.8, x), min(1, max(0, (n(x - 0.3) - n(x + 0.3)) / 0.6 - 0.105) * 9), ss(26, 32, x))]
for x, y, e in (
    (-26.5, 17.5, 1.2),
    (-1.5, 33.5, 1.1),
    (-78, 20, 1.5),
    (36.8, 20.5, 1.25),
    (-34, 78, 1.3),
    (-52, -22, 1.1),
    (74, 52, 1.2),
    (24, 70, 1.2),
):
    mets("Champignon", x, y, 0, e)
# --- ruines devant le temple
for x, y, n, c in (
    (-6.5, 56, "Colonne", 0),
    (16.5, 56, "Colonne", 20),
    (-6.5, 63, "Colonne", 0),
    (16.5, 63, "ColonneC", 0),
    (-9, 48, "ColonneC", 40),
    (19.5, 47, "ColonneC", 100),
    (-19, 57, "ColonneC", 10),
    (26, 62, "Colonne", 0),
    (5, 49.5, "Arche", 90),
):
    mets(n, x, y, c, 1, -0.15)
mets("Porte", 5, 69.35, -90, 1, 0, ile, 4.0)
# --- pièges à cape : anneaux [x, y, z]
for a in (
    (104, -7, 9.0),
    (112, -4.5, 11.5),
    (128.5, -22, 13.5),
    (126, -31.5, 17.5),
    (71.5, 89.5, 12.5),
    (77.5, 94.5, 19.0),
    (100.5, 13.5, 12.0),
    (36.5, 35, 11.5),
    (133, -38, 15.5),
    (-46.5, -47, 8.0),
    (-98, 66, 10.5),
):
    Q.setdefault("Anneau", []).append([a[0], a[2], -a[1], 0, 1])


# --- habitants des mauvais rêves : [x,y,z,cap,échelle,type,groupe]
def enn(t, gr, x, y, *a):
    mets("Ennemi", x, y, 0, 1, 0, *(a or (ile, 19.0)), t=t, g=gr)


for i in range(4):
    enn("grognon", "clairiere", 21 + 4 * np.cos(i * 1.6 + 0.4), -21 + 4 * np.sin(i * 1.6 + 0.4))
for t, gr, x, y in (
    ("grognon", "bois", -33, 10),
    ("grognon", "bois", -36.5, 13),
    ("grognon", "bois2", -56, 8),
    ("chauve", "bois2", -53, 11),
    ("grognon", "bois2", -59, 5),
    ("ronfleur", "bois3", -40, -16),
    ("grognon", "bois3", -43, -18),
    ("chauve", "bois4", -72, 6),
    ("grognon", "bois4", -74, 3),
    ("grognon", "pre", 38, -20),
    ("chauve", "pre", 41, -17),
    ("grognon", "plage", 84, 17),
    ("ronfleur", "plage", 80, 20),
    ("grognon", "plage2", 69, -34),
    ("grognon", "plage2", 68, -34),
    ("ronfleur", "ruines", 5, 54),
    ("grognon", "ruines", -2, 58),
    ("grognon", "ruines", 12, 58),
    ("chauve", "ruines", 5, 61),
    ("grognon", "nord", 40, 66),
    ("chauve", "nord", 43, 69),
    ("grognon", "nord", 37, 69),
    ("ronfleur", "ouest", -60, 72),
    ("grognon", "ouest", -57, 75),
    ("grognon", "ouest", -63, 76),
):
    enn(t, gr, x, y)
for x, y in ((-4, 5), (3, -5)):
    enn("chauve", "puce", PUCE[0] + x, PUCE[1] + y, *g(PUCE))
for x, y in ((-3, 4), (4, 5)):
    enn("grognon", "oscar", OSCAR[0] + x, OSCAR[1] + y, *g(OSCAR))
# --- lettres de la première tournée (sans planer ni grappin)
mets("Lettre", 21, -21, 0, 1, 1.0)
mets("Lettre", 27, 26, 0, 1, 1.0)
mets("Lettre", -18, -24, 0, 1, 1.0)
# --- objets des missions et livraisons
mets("Aile", -44, 46, 40, 1)
mets("Aile", -80, 14, 120, 1)
mets("Aile", -30, -22, 200, 1)
mets("Nid", -34, 64, 0, 1)
mets("Lunettes", -19.5, 88.6, 0, 1, 0.6, ile, 3.2)
mets("Melodie", -72, 66, 0, 1)
for i, (x, y) in enumerate(((66, 8), (66, -33), (95, 24), (60, -30), (72, 18))):
    mets("Coquillage", x, y, i * 70, 1, 0.15)
# --- timbres : [x,y,z]
for x, y, dz in (
    (-1, -20, 0.9),
    (-9.5, 6.5, 7.0),
    (10.3, -6.6, 6.5),
    (-7.6, 17.4, 7.4),
    (21, 3, 1.8),
    (-26.5, 17.5, 5.4),
    (-1.5, 33.5, 5.4),
    (4.6, 6.2, 5.2),
    (-66, 33.5, 8.3),
    (-78, 20, 6.0),
    (-82, -1, 1.0),
    (-30, -28, 1.0),
    (-52, -22, 5.0),
    (77, -9, 1.6),
    (57, -19.5, 5.6),
    (36.8, 20.5, 5.8),
    (5, 92, 1.0),
    (5, 72.5, 1.0),
    (-16, 56, 1.0),
    (74, 52, 5.5),
    (50, 86, 1.0),
    (-20, 112, 1.0),
    (95, 28, 1.0),
):
    mets("Timbre", x, y, 0, 1, dz)
Q["Timbre"][8] = [-56.5, 12.2, -28.0, 0, 1]  # en plein ciel, entre la colonne d'air et le moulin
for t in PETITS:
    mets("Timbre", t[0] - 0.9, t[1] - 0.8, 0, 1, 1.0, *g(t, 1.0))
mets("Timbre", PUCE[0] - 6, PUCE[1] - 7, 0, 1, 1.0, *g(PUCE))
mets("Timbre", OSCAR[0] - 7, OSCAR[1] - 4, 0, 1, 1.0, *g(OSCAR))
mets("Timbre", PHARE[0] + 8, PHARE[1] + 7, 0, 1, 1.0, *g(PHARE))
mets("Phare", PHARE[0] + 1, PHARE[1] + 1, -135, 1, 0, *g(PHARE))
mets("Tete", -119, 14, 0, 1, 0, lambda p: p[..., 2] + 1.5)
# --- fleurs
FL = []
x = G.uniform(-98, 98, 9000)
y = G.uniform(-42, 128, 9000)
k = (
    (bord(x, y) > 1.5)
    & (dchemin(x, y) > 1.35)
    & (etang(x, y) > 0.8)
    & (lagon(x, y) > 11)
    & (bruit(x + 30, y, 6) > 0.12)
    & (np.hypot(x + 64, y - 32) > 17.5)
)
for a, b, r in BAT:
    k &= np.hypot(x - a, y - b) > r
x, y = x[k][:2600], y[k][:2600]
z = pose(x, y)
N = grad(ile, np.stack([x, y, z], 1), 0.2)
k = N[:, 2] > 0.8
Q["Fleurs"] = [[round(float(a), 2), round(float(c), 2), round(float(-b), 2)] for a, b, c in zip(x[k], y[k], z[k])]
Q["Lagon"] = [LAG[0], -LAG[1], LAG[2], LAG[3]]
rr = np.arange(4, 34, 0.15)
aa = np.linspace(0, 2 * np.pi, 96, endpoint=False)
Q["Nappe"] = []
for a in aa:
    x, y = LAG[0] + rr * np.cos(a), LAG[1] + rr * np.sin(a)
    riviere = (x < 63.4) & (np.abs(y - lit(x)) < 8)  # là, c'est la nappe du ruisseau qui prend le relais
    k = np.nonzero((bord(x, y) < 0.35) | riviere | ((lagon(x, y) > 7) & (deversoir(x, y) > 1.5)))[0]
    r0 = rr[k[0]] if len(k) else 30.0
    # sous la plage, la nappe s'arrête bien avant la falaise : sinon l'eau ressort par les creux de la roche
    terre = ile(np.stack([x, y, np.full(len(rr), -0.45)], -1)) < 0
    k = np.nonzero(terre[:-4] & terre[1:-3] & terre[2:-2] & terre[3:-1])[0]
    if not len(k):  # la rive est plus basse là où la plage touche le bord : on s'arrête dès que la terre dépasse l'eau
        terre = ile(np.stack([x, y, np.full(len(rr), -0.94)], -1)) < 0
        k = np.nonzero(terre[:-4] & terre[1:-3])[0]
    r0 = min(r0, rr[k[0] + 2]) if len(k) else r0
    Q["Nappe"].append([round(float(LAG[0] + r0 * np.cos(a)), 2), round(float(-(LAG[1] + r0 * np.sin(a))), 2)])
xs = np.linspace(84, 112, 600)
b = bord(xs, -14.0)
Q["Chute"] = [float(xs[np.nonzero(b > 0)[0][-1]]), 14.0]
Q["Eau"] = [21, -0.42, -3]
Q["Grotte"] = [-27, pose(-27, 87.5, ile, 3.5)[0], -87.5]
# --- le village agrandi : on construit après coup, puis on débroussaille
NEUF = [
    ("Boulangerie", -12.2, -22.4, 60, 4.7),
    ("Maison3", 9.6, -20.6, 178, 4.0),
    ("Cabanon", 11.6, -29.8, 150, 3.2),
    ("Cabanon", -11.2, -30.2, 40, 3.2),
    ("Etable", -11.8, 38.6, 0, 5.2),
    ("Grange", -22.0, 43.0, -62, 5.4),
    ("Maison5", 14.8, 33.0, 184, 4.4),
    ("Maison4", 12.6, 43.8, 200, 3.9),
    ("Maison4", 18.4, 11.6, 186, 3.9),
    ("Kiosque", 6.9, 12.9, 215, 3.2),
    ("Puits", -6.4, 28.5, 20, 1.8),
    ("MaisonPli", 9.6, 28.0, 180, 4.2),
]
for n, x, y, c, r in NEUF:
    mets(n, x, y, c)
PRE = (-21.4, 34.0, 6.6)


def cloture(P, e=0.92):
    """barrières bout à bout le long d'une courbe"""
    P = np.array(P, float)
    for _ in range(3):
        A, B = P[:-1], P[1:]
        P = np.concatenate([P[:1], np.stack([A * 0.75 + B * 0.25, A * 0.25 + B * 0.75], 1).reshape(-1, 2), P[-1:]])
    s = np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))]
    n = max(1, round(s[-1] / (2.72 * e)))
    t = np.linspace(0, s[-1], n + 1)
    X = np.interp(t, s, P[:, 0])
    Y = np.interp(t, s, P[:, 1])
    for i in range(n):
        dx, dy = X[i + 1] - X[i], Y[i + 1] - Y[i]
        mets("Barriere", (X[i] + X[i + 1]) / 2, (Y[i] + Y[i + 1]) / 2, np.degrees(np.arctan2(dy, dx)), np.hypot(dx, dy) / 2.72)


# l'enclos part d'un angle de la grange et revient à l'autre : sa grande porte s'ouvre dedans ; un passage reste libre au bout du chemin
cloture([(-23.1, 38.5), (-26.2, 37.4), (-28.0, 33.6), (-26.4, 29.4), (-21.8, 27.6), (-17.2, 28.8), (-15.7, 32.2)])
cloture([(-15.9, 36.4), (-16.4, 38.4), (-17.2, 40.2), (-17.9, 41.4)])
for i in range(5):
    mets("Mouton", PRE[0] + 2.8 * np.cos(i * 1.3), PRE[1] - 0.6 + 2.6 * np.sin(i * 1.3), i * 80, [1, 0.9, 1.05, 0.7, 0.65][i])
for n, x, y, c, e in (
    ("Foin", -16.4, 44.6, 20, 1),
    ("Foin", -14.7, 43.4, 70, 1),
    ("Foin", -28.6, 38.6, 120, 1.05),
    ("Foin", -7.4, 41.6, 50, 0.9),
    ("Linge", 4.6, -23.6, 80, 1),
    ("Linge", 10.4, 37.4, 10, 1),
    ("Potager", 17.8, 38.0, 10, 1.0),
    ("Potager", -14.8, -26.6, 30, 0.9),
    ("Potager", 26.7, 9.7, 150, 0.8),  # à plat, à l'est de la maison rouge : derrière elle, le sol monte
    ("Fanions", 1.1, 20.9, 84, 1),
    ("Fanions", -0.3, -9.2, 78, 1),
    ("Fanions", 2.8, 36.2, 79, 1),  # au-delà du banc de Pli, et hors du chemin de la maison rouge
):
    mets(n, x, y, c, e)
for n, x, y, c, e in (
    ("Banc", 10.2, 14.6, 215, 1),
    ("Banc", 3.6, -29.6, 100, 1),
    ("Tonneau", -9.0, -19.4, 60, 1),
    ("Caisse", -9.4, -24.0, 30, 0.9),
    ("Caisse", 12.6, -23.2, 12, 0.95),
    ("Tonneau", 14.6, -28.0, 250, 1),
    ("Tonneau", -7.2, 35.6, 300, 1),
    ("Caisse", -25.4, 40.2, 40, 1),
    ("Lampe", -6.2, -18.4, 0, 1),
    ("Lampe", 6.6, -22.2, 0, 1),
    ("Lampe", -4.2, 32.9, 0, 1),
    ("Lampe", 8.6, 36.0, 0, 1),
    ("Lampe", 14.6, 9.0, 0, 1),
    ("Lampe", 4.2, 14.4, 0, 1),
    ("Boite", 7.4, -18.2, 200, 1),
    ("Panneau", 3.6, 30.0, 150, 1),
):
    mets(n, x, y, c, e)


def gene(x, y, m):
    d = min(np.hypot(x - a, y - b) - r * m for _, a, b, _, r in NEUF)
    d = min(d, np.hypot(x - PRE[0], (y - PRE[1]) / 0.82) - PRE[2] - 1.2)
    return min(
        d, min(np.hypot(x - v[0], y + v[2]) - (3.4 if n != "Foin" else 1.6) for n in ("Potager", "Linge", "Foin") for v in Q[n])
    )


# les premières ruelles, qui ont servi à dégager les abords des maisons
RUES = [
    [(-1, -14), (-6, -16.5), (-12, -17), (-17, -19.5)],
    [(0.4, -21), (5.5, -20.8)],
    [(0.3, -27.5), (5, -27.2), (8.2, -28.4)],
    [(0, -31), (-5, -29.4), (-8, -27.4)],
    [(2, 28), (-5, 31), (-10, 33), (-15.5, 33.6)],
    [(-15.5, 33.6), (-19, 39)],
    [(3, 34), (8, 34.4), (11.2, 33.2)],
    [(4, 40), (9, 42.6)],
    [(12.4, 12), (15, 11.2)],
    [(1, 10.5), (4.6, 11.6)],
]
RU = lambda x, y: float(dbrise(np.array([x]), np.array([y]), RUES, 0)[0])
for n, m, r in (
    ("Arbre", 1.05, 2.4),
    ("Sapin", 1.05, 2.4),
    ("Cerisier", 1.05, 2.2),
    ("Buisson", 0.95, 1.7),
    ("Rocher0", 0.95, 1.7),
    ("Rocher1", 0.95, 1.7),
    ("Rocher2", 0.95, 1.7),
):
    a = len(Q[n])
    Q[n] = [v for v in Q[n] if v[1] > 4 or (gene(v[0], -v[2], m) > 0.4 and RU(v[0], -v[2]) > r)]
    print("DEBROUSSE", n, a - len(Q[n]))
Q["Fleurs"] = [v for v in Q["Fleurs"] if v[1] > 4 or (gene(v[0], -v[2], 0.8) > -0.6 and RU(v[0], -v[2]) > 1.2)]
for x, y, r in (
    (-8.2, -24.8, 0.9),
    (13.6, -17.8, 0.8),
    (6.8, -19.0, 0.7),
    (17.8, 30.0, 0.9),
    (21.6, 10.4, 0.8),
    (-6.6, 40.6, 0.8),
    (8.8, -32.6, 0.8),
    (-8.0, -32.4, 0.8),
):
    mets("Buisson", x, y, 0, r)
# chez Pli : le sentier de pierres, sa boîte, son banc, sa lampe
for x, y, c, e in ((6.55, 27.95, 10, 1.0), (5.70, 28.20, 70, 0.9), (4.85, 27.95, 130, 0.95), (4.05, 28.15, 20, 0.8)):
    mets("PasPli", x, y, c, e)
for n, x, y, c, e in (("Boite", 6.0, 26.5, 100, 1), ("Banc", 6.7, 31.3, 180, 1), ("Lampe", 6.2, 29.75, 0, 1), ("Buisson", 8.7, 25.2, 0, 0.7), ("Buisson", 9.4, 31.0, 0, 0.75), ("Buisson", 12.6, 28.9, 0, 0.8)):
    mets(n, x, y, c, e)
arbre("Cerisier", 19.8, 34.0, 0.95)
arbre("Cerisier", -15.6, -29.6, 0.9)
arbre("Arbre", 14.8, -24.6, 1.0)
arbre("Arbre", -30.4, 45.0, 1.1)
# --- retouches : rien ne pousse sur les habitants, aucun lampadaire dans l'eau
for n, d in (("Arbre", 2.8), ("Sapin", 2.8), ("Cerisier", 2.8), ("Buisson", 1.8)):
    Q[n] = [v for v in Q[n] if all(np.hypot(v[0] - q[0], v[2] - q[2]) > d for k in Q if k.startswith("PNJ_") for q in Q[k])]
# les sentiers du moulin et du promontoire restent dégagés ; quelques sapins comblent l'ancien tracé
for n, d in (
    ("Arbre", 3.0),
    ("Sapin", 3.0),
    ("Cerisier", 2.4),
    ("Buisson", 2.4),
    ("Rocher0", 2.4),
    ("Rocher1", 2.4),
    ("Rocher2", 2.4),
):
    a = len(Q[n])
    Q[n] = [
        v
        for v in Q[n]
        if v[1] > 12 or min(sentier(np.array([v[0]]), np.array([-v[2]]), M)[0][0] for M in (SENTIER_MOULIN, SENTIER_CAP)) > d
    ]
    print("SENTIERS", n, a - len(Q[n]))
for x, y, e in (
    (-35.5, 20.5, 1.25),
    (-39.0, 25.5, 1.1),
    (-34.4, 25.6, 1.4),
    (-40.5, 31.5, 1.2),
    (-45.0, 25.0, 1.0),
    (-31.5, 18.2, 1.05),
):
    arbre("Sapin", x, y, e)
for x, y, e in ((-37.2, 22.6, 0.9), (-42.6, 28.0, 1.0), (-37.6, 29.4, 0.8), (-46.4, 23.2, 0.8)):
    mets("Buisson", x, y, 0, e)
Q["Rocher0"] = [v for v in Q["Rocher0"] if np.hypot(v[0] - 49.8, v[2] + 73.6) > 0.5]
for v in Q["Cerisier"]:
    if np.hypot(v[0] - 34, v[2] + 60) < 0.5:
        v[0], v[1], v[2] = 32.6, round(float(pose(32.6, 63.0)[0]), 3), -63.0
Q["Lampe"] = [v for v in Q["Lampe"] if etang(v[0], -v[2]) > 0.3]
# une lampe éclaire le bord du chemin, elle ne se plante pas au milieu
for v in Q["Lampe"]:
    for _ in range(40):
        x, y = v[0], -v[2]
        d = lambda a, b: float(dchemin(a, b, 0))
        if d(x, y) > 1.45:
            break
        g = np.array([d(x + 0.3, y) - d(x - 0.3, y), d(x, y + 0.3) - d(x, y - 0.3)])
        g = g / (np.hypot(*g) + 1e-6) if np.hypot(*g) > 0.02 else np.array([1.0, 0.0])
        v[0], v[2] = round(x + 0.1 * g[0], 3), round(-(y + 0.1 * g[1]), 3)
        v[1] = round(float(haut(np.array([v[0]]), np.array([-v[2]]))[0]) - 0.03, 3)
# rien ne pousse sur un chemin ni dans l'estuaire
for n, d in (("Arbre", 1.7), ("Sapin", 1.7), ("Cerisier", 1.7), ("Buisson", 1.75), ("Rocher0", 1.7), ("Rocher1", 1.7), ("Rocher2", 1.7),
             ("Coquille", 1.4), ("Etoile", 1.4), ("Lampe", 1.2)):  # fmt: skip
    a = len(Q[n])
    Q[n] = [v for v in Q[n] if v[1] > 12 or (float(dchemin(v[0], -v[2], 0)) > d and float(etang(v[0], -v[2])) > 0.7)]
    print("CHEMINS", n, a - len(Q[n]))
# le bord de l'eau : une jetée au bout d'un chemin de planches, la barque amarrée, les pierres des deux ressauts
Q["Jetee"] = [[63.6, -0.80, 13.2, 20, 1]]
Q["Barque"] = [[68.6, 0, 14.7, 197, 1]]
P = lisse([(50.3, -10.9), (53.6, -10.9), (56.6, -12.0), (59.2, -13.3), (61.2, -14.0)], 4)
P2 = lisse([(59.3, -13.9), (59.9, -15.6), (59.5, -17.3)], 4)
Q["Planche"] = []
for L, e in ((P, 1.0), (P2, 0.74)):
    t = np.r_[0, np.cumsum(np.hypot(*np.diff(L, axis=0).T))]
    for i, u in enumerate(np.arange(0.2, t[-1], 0.37)):
        x, y = (float(np.interp(u, t, L[:, k])) for k in (0, 1))
        x2, y2 = (float(np.interp(u + 0.1, t, L[:, k])) for k in (0, 1))
        c = np.degrees(np.arctan2(y2 - y, x2 - x)) + 3 * np.sin(i * 4.7)
        Q["Planche"].append([round(float(v), 3) for v in (x, pose(x, y)[0] + 0.012, -y, c, e * (1 + 0.05 * np.sin(i * 2.9)))])
print("JETEE sable", pose(np.array([61.2, 62.5, 64.0]), np.array([-14.0, -13.6, -13.1])))
for x, dy, c, e, n in ((48.1, 1.15, 40, 0.46, 0), (48.3, -0.95, 200, 0.40, 1), (54.1, 1.35, 90, 0.50, 2), (54.6, -0.35, 10, 0.34, 0), (54.2, -1.55, 300, 0.52, 1)):
    y = float(lit(x)) + dy
    Q["Rocher%d" % n].append([x, round(float(niveau(np.array(x), 0)) - 0.10, 3), round(-y, 3), c, e])
rives(
    etang, lambda x, y: float(niveau(np.array(x), 0)), (13, -7), (53, 13),
    [(42.5, 5.6, 2.2), (24.5, -3.2, 2.0), (14.6, 3.0, 1.6), (48.2, 5, 1.6)], 40, 9,
)  # fmt: skip
Q["Foyer"] = [[23.5, round(float(pose(23.5, -21.9)[0]), 3), 21.9, 0, 1]]
Q["Rondin"] = [[x, round(float(pose(x, -z)[0]) - 0.04, 3), z, c, 1] for x, z, c in ((25.4, 21.4, 80), (24.1, 23.8, -12))]
Q["Event"] = [[-30.0, assise(-30.0, 80.0, ile, 3.0, 2.35 * 2.4 / 1.7), -80.0, 30, 2.4 / 1.7]]
json.dump(Q, open(J + "modeles/plan.json", "w"))
print("PLAN", {k: len(v) for k, v in Q.items()}, round(time.time() - T0), "s", flush=True)
# --- herbe
n = 520000
x = G.uniform(-100, 104, n)
y = G.uniform(-45, 130, n)
k = bord(x, y) > 0.6
x, y = x[k], y[k]
d = dchemin(x, y)
e = etang(x, y)
k = (
    (d > 1.08 + 0.35 * G.random(len(x)))
    & (e > 0.5)
    & (lagon(x, y) > 9.2 + 1.5 * G.random(len(x)))
    & (G.random(len(x)) < 0.74 + 0.26 * bruit(x, y, 5))
    & ~((np.abs(x - 5) < 7) & (y > 60) & (y < 71))
)
for a, b, r in BAT + [(a, b, r * 0.86) for _, a, b, _, r in NEUF]:
    k &= np.hypot(x - a, y - b) > r * 0.86
x, y = x[k], y[k]
z = pose(x, y)
N = grad(ile, np.stack([x, y, z], 1), 0.12)
k = (N[:, 2] > 0.80) & (z > -1.5)
H = [np.stack([x, z, -y, 0.75 + 0.5 * G.random(len(x)) + 0.25 * bruit(x, y, 6)], 1)[k]]
for t in [PUCE, OSCAR, PHARE] + PETITS:
    m = int(t[3] ** 2 * 42)
    a = G.uniform(-t[3], t[3], (m, 2))
    a = a[np.hypot(*a.T) < t[3] * 0.88]
    X, Y = a[:, 0] + t[0], a[:, 1] + t[1]
    f = galet(*t, 2.0 if t in (PUCE, OSCAR, PHARE) else 1.0)
    z = pose(X, Y, f, t[2] + 3)
    H.append(np.stack([X, z, -Y, 0.8 + 0.4 * G.random(len(X))], 1)[z > t[2] - 1.5])
H = np.concatenate(H).astype("<f4")
H.tofile(J + "modeles/herbe.bin")
print("HERBE", len(H), round(time.time() - T0), "s")
