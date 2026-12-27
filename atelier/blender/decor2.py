"""Décors de la grande île : decor2.glb"""

import sys

D = sys.argv[sys.argv.index("--") + 1]
sys.path.insert(0, D)
exec(open(D + "/outils_decor.py").read())  # partagé tel quel, avec ses variables
SABLE, ROCH, HERBE, ROSE = map(hx, ("f2dcae", "a9a5bd", "7cb84c", "ff9db0"))


def forme(p, f, lo, hi, pas, col, tris=None):
    p.forme(f, lo, hi, pas, col, tris)


# --- la mairie : un grand coquillage en spirale, percé de fenêtres
p = Piece("Mairie")
p.tour((0, 0, -0.4), [(3.22, 0), (3.10, 0.705)], PIERRE * 0.95, 26)
for j_, (z, r, ht, n) in enumerate(((0.02, 3.18, 0.17, 24), (0.27, 3.02, 0.07, 27))):
    for i in range(n):
        a = (i + 0.5 * j_) / n * 2 * pi
        p.bloc((r * cos(a), r * sin(a), z), (0.12 + J.uniform(-0.02, 0.02), pi * r / n - 0.014, ht), PIERRE * J.uniform(0.93, 1.07), 0.034, rot(0, 0, np.degrees(a)), var=0)
for i in range(20):  # le dallage du perron
    a = (i + 0.5) / 20 * 2 * pi
    p.bloc((2.62 * cos(a), 2.62 * sin(a), 0.315), (0.34, 0.39, 0.022), PIERRE * J.uniform(0.98, 1.12), 0.012, rot(0, 0, np.degrees(a)), var=0)
B = []
for i in range(30):
    t = i / 29
    a = t * 4.1 * pi + 1.1
    r = 2.35 * (1 - t) ** 0.85 + 0.06
    B.append((r * 0.42 * cos(a), r * 0.42 * sin(a), 1.75 + 4.3 * t**1.15 - (1 - t) * 0.2, (2.2 * (1 - t) ** 0.92 + 0.16)))


def coq(q):
    d = None
    for x, y, z, r in B:
        e = np.linalg.norm((q - V(x, y, z)) * V(1, 1, 1.12), axis=-1) - r
        d = e if d is None else smin(d, e, 0.13)
    a = np.arctan2(q[..., 1], q[..., 0])
    d = d + 0.011 * np.cos(a * 26 + q[..., 2] * 1.3)  # de fines côtes, comme une vraie coquille
    return smax(d, 0.30 - q[..., 2], 0.1)


def ccol(P):
    a = np.arctan2(P[:, 1], P[:, 0])
    u = np.sin(P[:, 2] * 3.1 - a * 1.0)[:, None]
    f = 1 + 0.045 * np.cos(a * 26 + P[:, 2] * 1.3)[:, None]
    m = lambda x, a, b: np.clip((x - a) / (b - a), 0, 1)
    c = hx("fff1dc") + (hx("ffd2b0") - hx("fff1dc")) * m(u, 0.08, 0.20)
    c = c + (hx("f58f7c") - c) * m(u, 0.50, 0.62)
    return np.clip((c + (hx("ff7d6c") - c) * m(u, 0.90, 0.96) * 0.5) * f, 0, 1)


p.forme(coq, (-3.4, -3.4, 0.0), (3.4, 3.4, 7.0), 0.085, ccol, 15000, "uni")
R = lambda a: (cos(a), sin(a))
BLM = hx("3f7fbf")
# le porche : deux colonnes torses, un fronton cintré, un écu
p.bloc((2.45, 0, 1.15), (0.42, 0.90, 1.12), CREPI, 0.10, mat="enduit")
porte(p, (2.86, 0, 0.30), (1, 0), 0.55, 0.86, BLM)
for s in (1, -1):
    n = 22
    Q = [[V(3.22 + (0.105 + 0.020 * cos(3 * t + z * 9)) * cos(t), s * 0.92 + (0.105 + 0.020 * cos(3 * t + z * 9)) * sin(t), 0.42 + z) for t in np.linspace(0, 2 * pi, 15)[:-1]] for z in np.linspace(0, 1.62, n)]
    bande(p, Q, CREM, True, "pierre")
    for z, b in ((0.36, 0.165), (2.08, 0.160), (2.16, 0.19)):
        p.bloc((3.22, s * 0.92, z), (b, b, 0.050), PIERRE * 1.08, 0.016)
p.bloc((3.02, 0, 2.28), (0.42, 1.22, 0.070), PIERRE * 1.10, 0.025)
T = np.linspace(0, pi, 15)
for e, k, c in ((0.0, 1.0, CREPI), (0.035, 0.80, BLM)):
    O = [(1.06 * k * cos(t), 0.62 * k * sin(t)) for t in T]
    P = [(3.34 + e, y, 2.35 + z) for y, z in O] + [(2.75, y, 2.35 + z) for y, z in O]
    p.ajout(P, [tuple(range(15))] + [(i, 15 + i, 16 + i, 1 + i) for i in range(14)], c, 0, "enduit" if e == 0 else "bois")
for i in range(13):
    t = (i + 0.5) / 13 * pi
    p.bloc((3.12, 1.13 * cos(t), 2.36 + 0.70 * sin(t)), (0.36, 0.125, 0.055), PIERRE * (1.12 if i == 6 else 1.0 + 0.05 * (i % 2)), 0.018, rot(np.degrees(np.arctan2(0.70 * cos(t), -1.13 * sin(t))) , 0, 0), var=0)
ecrire(p, "MAIRIE", lambda x, z: V(3.380, x, 2.57 + z), 0.20, CREM)
for s in (1, -1):
    fleur(p, (3.382, s * 0.56, 2.50), 0.050, ORR, 5, rot(0, 90, 0), TUILE)
for a, z, r in ((1.1, 1.7, 2.40), (-1.15, 1.7, 2.52), (2.6, 1.9, 2.4), (0.35, 3.50, 2.08), (-0.5, 4.5, 1.30)):
    fenetre(p, (r * cos(a), r * sin(a), z), R(a), 0.26, 0.30, BLM, z < 2)
p.tour((-0.02, 0.1, 5.9), [(0.16, 0), (0.10, 0.10), (0.052, 0.16), (0.042, 1.4)], BOISF, 10)
p.tour((-0.02, 0.1, 7.30), [(0.03, 0), (0.07, 0.05), (0.04, 0.11), (0, 0.14)], ORR, 10, mat="fer")
# le pavillon du bourg : il ondule, un liseré d'or et un timbre au milieu
Q = [(-0.02 + 0.10 * sin(t * 5.0) * t, 0.13 + 1.15 * t, 7.22 - 0.05 * t - z * (0.52 - 0.12 * t)) for t in np.linspace(0, 1, 11) for z in np.linspace(0, 1, 5)]
C = np.array([ORR if j in (0, 4) or i in (0, 10) else TUILE for i in range(11) for j in range(5)])
deux_faces(p, Q, [(i * 5 + j, i * 5 + j + 1, i * 5 + j + 6, i * 5 + j + 5) for i in range(10) for j in range(4)], C, "tissu")
lanterne(p, (3.30, 1.34, 1.62), (-1, 0))
lanterne(p, (3.30, -1.34, 1.62), (-1, 0))
p.fin()
# --- cabane de pêcheur sur pilotis, toit de palmes
p = Piece("Cabane")
for x in (-1.5, 1.5):
    for y in (-1.3, 1.3):
        p.tour((x, y, -1.6), [(0.15, 0), (0.12, 2.4)], BOISF, 8)
for i in range(9):
    p.bloc((-1.9 + i * 0.475, 0, 0.72), (0.222, 1.75 + J.uniform(-0.05, 0.05), 0.05), BOIS, 0.018, rot(0, 0, J.uniform(-0.6, 0.6)), var=0.12)
murs2 = [(-1.55, -1.35), (1.55, -1.35), (1.55, 1.35), (-1.55, 1.35)]
for k in range(4):
    a = np.array(murs2[k])
    b = np.array(murs2[(k + 1) % 4])
    n = 8
    ang = np.degrees(np.arctan2(*(b - a)[::-1]))
    for i in range(n):
        c = a + (b - a) * (i + 0.5) / n
        p.bloc(
            (c[0], c[1], 1.75),
            (np.linalg.norm(b - a) / n * 0.48, 0.06, 1.0),
            (hx("5fb3b8"), hx("6fc0c2"), hx("58a9b2"))[i % 3],
            0.018,
            rot(0, 0, ang),
            var=0.08,
            mat="bois",
        )
# le toit : quatre rangs de grosses bottes de paille, rondes et bien pleines
for r in range(4):
    q = r / 4
    n = (15, 13, 10, 7)[r]
    for i in range(n):
        a = (i + 0.5 * (r % 2)) / n * 2 * pi
        rb, zb = 2.92 * (1 - q) + 0.42, 2.20 + 1.80 * q
        rh, zh = max(0.04, 2.92 * (0.62 - q) + 0.42), 2.20 + 1.80 * (q + 0.40)
        u, v, k = V(cos(a), sin(a), 0), V(-sin(a), cos(a), 0), V(1, 0.93, 1)
        nr = V(0.52 * cos(a), 0.52 * sin(a), 0.85)
        ton = (hx("f2c766"), hx("e6b654"))[(i + r) % 2]
        P, C = [], []
        T = (0.0, 0.35, 0.70, 0.90, 0.985, 1.0)
        for t, g in zip(T, (0.7, 0.92, 1.0, 0.95, 0.68, 0.30)):
            c = u * (rh + (rb - rh) * t) * k + V(0, 0, zh + (zb - zh) * t)
            l = (rh + (rb - rh) * t) * pi / n * 1.16
            for b in np.linspace(0, 2 * pi, 13)[:-1]:
                P.append(c + v * l * g * cos(b) + nr * 0.20 * g * sin(b))
                C.append(ton * (1.06 if t > 0.8 else 0.96 + 0.08 * t) * (1.0 if sin(b) > -0.2 else 0.72))
        m = 12
        F = [(j_ * m + b, j_ * m + (b + 1) % m, (j_ + 1) * m + (b + 1) % m, (j_ + 1) * m + b) for j_ in range(5) for b in range(m)] + [tuple(range(m))[::-1], tuple(5 * m + b for b in range(m))]
        p.ajout(P, [f[::-1] for f in F], np.clip(C, 0, 1), 0, "uni")
p.tour((0, 0, 2.3), [(2.35, 0), (0.2, 1.72)], BOISF, 16)
p.tour((0, 0, 3.92), [(0.52, 0), (0.60, 0.08), (0.52, 0.20), (0.30, 0.26)], hx("c98f3c"), 18, mat="uni")
p.tour((0, 0, 4.10), [(0.20, 0), (0.24, 0.10), (0.16, 0.22), (0.20, 0.30), (0.05, 0.46), (0, 0.50)], TUILE, 12, mat="bois")
porte(p, (1.60, 0, 0.78), (1, 0), 0.42, 0.66, TUILE)
# une cabane n'a pas de fenêtres : sous ce toit bas, elles flottaient. Leur tirage au hasard reste, sur une pièce jetée, pour ne rien changer aux suivantes
_p = __import__("copy").deepcopy(p)
fenetre(_p, (1.62, 0.98, 1.85), (1, 0), 0.18, 0.26, CREM, False)
fenetre(_p, (0, -1.42, 1.85), (0, -1), 0.32, 0.30, CREM)
fenetre(_p, (0, 1.42, 1.85), (0, 1), 0.32, 0.30, CREM)
for i in range(3):
    p.bloc((2.15 + i * 0.42, 0, 0.52 - i * 0.24), (0.21, 0.7, 0.045), BOIS * J.uniform(0.98, 1.12), 0.018, rot(0, 0, J.uniform(-2, 2)), jeu=0.05)
for s in (-1, 1):
    p.bloc((2.55, s * 0.55, 0.22), (0.62, 0.035, 0.05), BOISF, 0.012, rot(0, 30, 0))
for x in (-1.5, 1.5):  # les pilotis se croisillonnent
    p.bloc((x, 0, 0.18), (0.035, 1.42, 0.045), BOISF * 1.1, 0.012, rot(20, 0, 0))
    for y in (-1.3, 1.3):
        corde(p, np.concatenate([rond((x, y, 0.56 + 0.045 * k), 0.15, 12) for k in range(2)]), 0.022)
# l'aviron et l'épuisette contre le mur, un filet qui sèche avec ses flotteurs, une bouée
p.tour((1.78, -1.42, 0.78), [(0.026, 0), (0.024, 1.45)], BOIS * 1.1, 8, rot(6, -9, 0))
p.bloc(V(1.78, -1.42, 0.78) + rot(6, -9, 0) @ V(0, 0, 1.68), (0.015, 0.075, 0.26), CREM, 0.010, rot(6, -9, 0), mat="bois")
p.bloc(V(1.78, -1.42, 0.78) + rot(6, -9, 0) @ V(0, 0, 1.88), (0.017, 0.077, 0.055), TUILE, 0.008, rot(6, -9, 0), mat="bois")
h = lambda t: 1.52 - 0.16 * 4 * t * (1 - t)
X = lambda t: -1.18 + 0.86 * t
for k in range(9):
    t = k / 8
    tige(p, [(X(t) + 0.03 * sin(z * 3 + k), -1.56 - 0.02 * sin(z * 2.0), h(t) - 0.10 * z) for z in range(7)], 0.0055, hx("d8c79a"), 4, "paille")
for z in range(6):
    tige(p, [(X(t), -1.565, h(t) - 0.05 - 0.10 * z) for t in np.linspace(0, 1, 9)], 0.0055, hx("d8c79a"), 4, "paille")
corde(p, [(X(t), -1.56, h(t)) for t in np.linspace(-0.05, 1.05, 11)], 0.014)
for k in range(5):
    p.tour((X(0.1 + 0.2 * k), -1.60, h(0.1 + 0.2 * k) - 0.62), [(0.0, 0), (0.05, 0.035), (0.05, 0.07), (0.0, 0.105)], (TUILE, CREM)[k % 2], 9, mat="uni")
for i in range(4):
    p.forme(
        ellip((0.62 + i * 0.22, -1.60, 1.16 + 0.03 * (i % 2)), (0.045, 0.028, 0.125)),
        (0.54 + i * 0.22, -1.68, 0.98),
        (0.70 + i * 0.22, -1.52, 1.36),
        0.022,
        (hx("7fa9d8"), hx("f58f7c"))[i % 2],
        140,
        "uni",
    )
    q = V(0.62 + i * 0.22, -1.60, 1.03 + 0.03 * (i % 2))
    deux_faces(p, [q, q + V(-0.05, 0, -0.075), q + V(0, 0, -0.045), q + V(0.05, 0, -0.075)], [(0, 1, 2), (0, 2, 3)], (hx("5f8fc8"), hx("e0705f"))[i % 2], "uni")
corde(p, [(0.54, -1.60, 1.36), (0.95, -1.60, 1.33), (1.38, -1.60, 1.36)], 0.010, n=5)
lanterne(p, (1.98, 0.62, 1.95), (-1, 0))
p.fin()
# --- terrier du blaireau : une porte ronde dans une butte
p = Piece("Terrier")
but = lambda q: smax(
    smax(
        ellip((0, 0, -0.3), (3.4, 3.0, 2.9))(q), -smax(np.hypot(q[..., 1], q[..., 2] - 1.15) - 1.12, 2.1 - q[..., 0], 0.1), 0.12
    ),
    -q[..., 2] - 0.5,
    0.1,
)
p.forme(
    but,
    (-3.6, -3.2, -0.6),
    (3.6, 3.2, 2.9),
    0.13,
    lambda P: np.where(
        (P[:, 2:] > 0.75 + 0.18 * np.sin(P[:, :1] * 4) + 0.12 * np.sin(P[:, 1:2] * 7)) & (np.abs(P[:, :1]) < 3.0),
        HERBE * 0.92,
        hx("9a7a5c"),
    ),
    3600,
)
p.tour((2.12, 0, 1.15), [(1.02, 0), (1.02, 0.05)], hx("2f5f3a"), 28, rot(0, 90, 0), mat="uni")
for i in range(7):  # sept planches taillées en rond
    y0, y1 = -1.0 + i * 2 / 7 + 0.008, -1.0 + (i + 1) * 2 / 7 - 0.008
    Y = np.linspace(y0, y1, 5)
    O = [(y, -np.sqrt(max(0, 1.0 - y * y))) for y in Y] + [(y, np.sqrt(max(0, 1.0 - y * y))) for y in Y[::-1]]
    k = len(O)
    P = [(2.23, y, 1.15 + z) for y, z in O] + [(2.15, y, 1.15 + z) for y, z in O]
    p.ajout(P, [tuple(range(k))] + [((j_ + 1) % k, j_, k + j_, k + (j_ + 1) % k) for j_ in range(k)], hx("4f9a5a") * J.uniform(0.93, 1.09), 0, "bois", [(z, y) for y, z in O + O] + J.uniform(0, 9, 2))
wt = lambda x, y, z: V(2.24 - y, x, z)
for z in (0.62, 1.68):
    ferrure(p, wt, -0.82, 0.30, z, rot(0, 0, 90), 0.030)
p.tour((2.24, 0.0, 1.48), [(0.17, 0), (0.17, 0.02)], VERRE, 16, rot(0, 90, 0), mat="lampe")
for i in range(12):
    a = i / 12 * 2 * pi
    p.bloc((2.255, 0.185 * cos(a), 1.48 + 0.185 * sin(a)), (0.022, 0.050, 0.022), LAITON, 0.006, rot(np.degrees(a) + 90, 0, 0), mat="fer")
p.vitres.append((V(2.3, 0, 1.48), V(1, 0, 0), 0.3))
for i in range(15):
    a = i / 15 * 2 * pi
    p.bloc((2.32, 1.14 * cos(a), 1.15 + 1.14 * sin(a)), (0.22 + J.uniform(-0.03, 0.04), 0.215, 0.15 + J.uniform(-0.015, 0.02)), PIERRE, 0.05, rot(np.degrees(a), 0, 0), var=0.12)
p.tour((2.24, 0.62, 1.12), [(0.10, 0), (0.10, 0.015), (0.045, 0.03), (0.075, 0.07), (0.05, 0.10), (0.0, 0.11)], LAITON, 14, rot(0, 90, 0), mat="fer")
p.bloc((2.72, 0, 0.02), (0.40, 0.72, 0.09), PIERRE * 1.02, 0.035, var=0.03)
p.bloc((2.62, 0.02, 0.122), (0.20, 0.42, 0.012), hx("c9925a"), 0.006, rot(0, 0, 3), mat="paille")
fenetre(p, (1.75, -2.0, 1.25), (0.72, -0.69), 0.22, 0.24, hx("4f9a5a"))
lanterne(p, (2.52, 1.45, 1.75), (-1, 0))
cheminee(p, -1.0, 0.6, 2.55, 0.45)
q = np.linspace(0, 1, 10)
for s in (1, -1):
    lierre(p, [(2.30 - 0.5 * t, s * (1.28 + 0.55 * t), 0.35 + 1.75 * t - 0.4 * t * t) for t in q], 46, 0.26, nor=(0.9, s * 0.4, 0.3))
for x, y, r in ((1.7, 2.2, 0.2), (2.05, 2.5, 0.14), (-1.2, -1.9, 0.22)):
    p.tour((x, y, 0.15), [(0.06, -0.3), (0.05, 0.25)], CREM, 8)
    p.forme(
        lambda q, x=x, y=y, r=r: smax(ellip((x, y, 0.38), (r, r, r * 0.8))(q), 0.36 - q[..., 2], 0.03),
        (x - r - 0.05, y - r - 0.05, 0.3),
        (x + r + 0.05, y + r + 0.05, 0.7),
        0.045,
        hx("e8794a"),
        160,
    )
p.fin()
# --- palmier
p = Piece("Palmier")
pts = [(1.3 * (t := i / 9) ** 1.6, 0, 4.6 * t - 0.3) for i in range(10)]
for i in range(9):
    a, b = np.array(pts[i]), np.array(pts[i + 1])
    d = b - a
    t = np.degrees(np.arctan2(d[0], d[2]))
    r = 0.20 - 0.09 * i / 9
    p.tour(
        a,
        [(r * 0.90, -0.05), (r * 1.02, np.linalg.norm(d) * 0.45), (r * 1.22, np.linalg.norm(d) * 0.84), (r * 1.20, np.linalg.norm(d) * 0.93), (r * 0.9, np.linalg.norm(d) + 0.02)],
        hx("b98557") if i % 2 else hx("a5744a"),
        14,
        rot(0, t, 0),
        mat="uni",
    )
s = np.array(pts[-1])
for k in range(9):  # une palme : une large feuille pleine, pliée sur sa nervure, au bord à gros festons ronds
    a = k / 9 * 2 * pi + 0.2
    L = 2.30 + 0.3 * (k % 2)
    f = lambda t: s + V(cos(a) * L * t, sin(a) * L * t, 0.62 * sin(t * 2.2) - 1.55 * t**2.4 + 0.10)
    q = V(-sin(a), cos(a), 0)
    ton = (hx("6fd03f"), hx("55b83a"))[k % 2]
    n = 41
    P, C = [], []
    for i in range(n):
        t = i / (n - 1)
        w = 0.50 * sin(pi * min(1, t * 0.93 + 0.07)) ** 0.75
        fest = 1 - 0.30 * (1 - abs(sin(t * pi * 5.5))) ** 1.6 * (t < 0.95)
        c = f(t)
        for x in (-1.0, -0.5, 0.0, 0.5, 1.0):
            d = abs(x)
            P.append(c + q * x * w * fest + V(0, 0, 0.07 * (1 - d) - 0.30 * w * d**1.5))
            C.append(ton * (1.14 if d == 0 else (1.0 if d < 0.9 else 0.90)))
    F = [(i * 5 + b, i * 5 + b + 5, i * 5 + b + 6, i * 5 + b + 1) for i in range(n - 1) for b in range(4)]
    m = len(P)
    P = P + [v - V(0, 0, 0.035) for v in P]
    bord = [(i * 5, i * 5 + m, i * 5 + 5 + m, i * 5 + 5) for i in range(n - 1)] + [(i * 5 + 9, i * 5 + 9 + m, i * 5 + 4 + m, i * 5 + 4) for i in range(n - 1)]
    p.ajout(P, F + [tuple(v + m for v in g[::-1]) for g in F] + bord, np.clip(np.array(C + [c * 0.74 for c in C]), 0, 1), 0, "uni")
for x, y in ((0.18, 0.12), (-0.12, 0.18), (0.02, -0.2)):
    p.forme(
        ellip(s + [x, y, -0.05], (0.15, 0.15, 0.17)), s + [x - 0.2, y - 0.2, -0.3], s + [x + 0.2, y + 0.2, 0.2], 0.05, BOISF, 120
    )
p.fin()
# --- petits trésors de plage
p = Piece("Coquille")
f = (
    lambda q: np.linalg.norm(q * V(1, 1, 1.5), axis=-1)
    - 0.34
    - 0.03 * np.abs(np.sin(np.arctan2(q[..., 1], q[..., 0] + 0.36) * 13))
)
p.forme(
    lambda q: smax(f(q), -q[..., 2], 0.03),
    (-0.45, -0.45, -0.05),
    (0.45, 0.45, 0.35),
    0.022,
    lambda P: np.where(np.sin(np.hypot(P[:, :1] + 0.34, P[:, 1:2]) * 26) > 0.2, hx("ffd2b0"), hx("f58f7c")),
    1200,
)
p.fin(60)
p = Piece("Etoile")


def et(q):
    d = 9.0
    for k in range(5):
        a = k * 2 * pi / 5
        d = smin(d, cone((0, 0, 0.05), (0.34 * cos(a), 0.34 * sin(a), 0.02), 0.12, 0.035)(q), 0.08)
    return d


p.forme(et, (-0.45, -0.45, -0.08), (0.45, 0.45, 0.22), 0.022, lambda P: hx("ff8f5c") * (0.92 + 0.8 * np.clip(P[:, 2:], 0, 0.15)), 1200, "uni")
for k in range(5):
    a = k * 2 * pi / 5
    for i in range(5):
        q = 0.06 + i * 0.062
        for d in ((0,) if i > 2 else (-1, 1)):
            c = V(q * cos(a) - d * 0.030 * sin(a), q * sin(a) + d * 0.030 * cos(a), 0)
            z = 0.168 - q * 0.36 - abs(d) * 0.012
            p.tour((c[0], c[1], z), [(0.014, 0), (0.011, 0.012), (0, 0.016)], CREM, 7, mat="uni")
p.fin(60)
p = Piece("Banc")
# deux flasques de fonte en volute, cinq lattes d'assise, un dossier cintré, des boulons
for y in (-0.72, 0.72):
    e = lambda *Q: [(x, y, z) for x, z in Q]
    tige(p, e((0.24, 0.0), (0.21, 0.10), (0.16, 0.24), (0.17, 0.36), (0.22, 0.45)), (0.030, 0.026, 0.024, 0.026, 0.028), NUIT * 1.15, 8, "fer")
    tige(p, e((-0.27, 0.0), (-0.23, 0.12), (-0.20, 0.26), (-0.22, 0.44), (-0.27, 0.66), (-0.34, 0.95)), (0.030, 0.026, 0.024, 0.026, 0.024, 0.016), NUIT * 1.15, 8, "fer")
    tige(p, e((0.23, 0.44), (0.0, 0.42), (-0.23, 0.44)), 0.024, NUIT * 1.15, 8, "fer")
    tige(p, volute((0.0, y, 0.24), 0.125, V(1, 0, 0), V(0, 0, 1), 1.5), np.linspace(0.017, 0.010, 22), FER, 6, "fer")
    tige(p, e((-0.25, 0.70), (-0.08, 0.745), (0.10, 0.735), (0.20, 0.68), (0.185, 0.62), (0.135, 0.625)), 0.021, NUIT * 1.15, 8, "fer")
    for x in (0.24, -0.27):
        p.tour((x, y, -0.02), [(0.055, 0), (0.050, 0.03), (0.026, 0.05)], NUIT, 10, mat="fer")
for i in range(5):
    x = -0.20 + i * 0.105
    p.bloc((x, 0, 0.475 - 0.012 * sin(i / 4 * pi)), (0.046, 0.95 + J.uniform(-0.012, 0.012), 0.020), BOIS * J.uniform(0.98, 1.16), 0.012, rot(0, 0, J.uniform(-0.3, 0.3)))
    for y in (-0.72, 0.72):
        clou(p, (x, y, 0.497 - 0.012 * sin(i / 4 * pi)), rot(-90, 0, 0), 0.012)
for i in range(4):
    z = 0.60 + i * 0.098
    p.bloc((-0.225 - 0.028 * i, 0, z), (0.017, 0.95 - 0.02 * (i == 3), 0.040), BOIS * J.uniform(0.98, 1.16), 0.011, rot(0, -14, 0))
    for y in (-0.72, 0.72):
        clou(p, (-0.205 - 0.028 * i, y, z), rot(0, 0, 90), 0.012)
p.bloc((-0.190, 0, 0.80), (0.004, 0.085, 0.022), LAITON, 0.003, rot(0, -14, 0), mat="fer")
p.fin()
p = Piece("Etal")
# le comptoir : des planches debout dans un cadre, une nappe à festons, des cageots de fruits, des ardoises
p.bloc((0, 0, 0.42), (0.44, 1.02, 0.36), BOISF * 0.75, 0.0)
for ax in (0, 1):
    for s in (-1, 1):
        E_, B_ = (1.06, 0.46) if ax == 0 else (0.46, 1.06)
        n = 11 if ax == 0 else 5
        for i in range(n):
            u = -E_ + (i + 0.5) * 2 * E_ / n
            p.bloc((s * B_, u, 0.44) if ax == 0 else (u, s * B_, 0.44), (0.020, E_ / n - 0.006, 0.36) if ax == 0 else (E_ / n - 0.006, 0.020, 0.36), (BOIS * 1.02, BOIS * 1.16, BOIS * 0.93)[(i * 2 + ax) % 3] * J.uniform(0.96, 1.05), 0.009, var=0)
        for z in (0.12, 0.80):
            p.bloc((s * (B_ + 0.026), 0, z) if ax == 0 else (0, s * (B_ + 0.026), z), (0.016, E_ + 0.03, 0.040) if ax == 0 else (E_ + 0.03, 0.016, 0.040), BOISF * 1.25, 0.009)
for sx in (-1, 1):
    for sy in (-1, 1):
        p.bloc((sx * 0.465, sy * 1.065, 0.40), (0.044, 0.044, 0.46), BOISF * 1.1, 0.014)
        p.tour((sx * 0.465, sy * 1.065, -0.08), [(0.055, 0), (0.062, 0.04), (0.045, 0.08)], BOISF, 10)
for i in range(5):
    p.bloc((-0.48 + i * 0.24, 0, 0.900), (0.116, 1.20 + J.uniform(-0.015, 0.015), 0.026), BOIS * J.uniform(0.90, 1.08), 0.010, var=0)
# la frise peinte du devant
p.bloc((0.505, 0, 0.47), (0.010, 0.62, 0.115), hx("f2a33c"), 0.010, mat="bois")
ecrire(p, "MARCHÉ", lambda x, z: V(0.517, x, 0.465 + z), 0.145, CREM)
for y in (-1.1, 1.1):
    for x, h in ((-0.35, 2.42), (0.45, 2.12)):
        p.tour((x, y, 0.85), [(0.050, 0), (0.050, 0.10), (0.036, 0.13), (0.032, h - 0.95), (0.046, h - 0.90), (0.040, h - 0.85)], BOISF * 1.1, 10)
    p.bloc((0.05, y, 2.02), (0.40, 0.022, 0.022), BOISF * 1.2, 0.006, rot(0, 20, 0))
tige(p, [(-0.35, y, 2.40) for y in (-1.16, 1.16)], 0.026, BOISF * 1.2, 8)
store(p, -0.52, 2.53, -1.30, 1.30, 1.22, 19, (CREM, hx("f2a33c")), 9)
TONS = (hx("ff5f50"), hx("ffc53d"), hx("8fcf5a"), hx("a878e0"))
for i in range(4):
    y = -0.80 + i * 0.533
    R = rot(0, 13, 0)
    c = V(0.02, y, 0.985)
    cageot(p, c, (0.36, 0.228), R, 0.125)
    for q in (-1, 1):
        p.bloc((-0.28, y + q * 0.17, 0.955), (0.03, 0.03, 0.05), BOISF, 0.008)
    if i < 2:
        for j in range(15 if i == 0 else 13):  # des pommes, des citrons
            u, v = -0.27 + 0.135 * (j % 5), -0.14 + 0.14 * (j // 5)
            pomme(p, c + R @ V(u + J.uniform(-0.015, 0.015), v + J.uniform(-0.015, 0.015), 0.115 + 0.045 * ((j % 5 + j // 5) % 2)), 0.076 * J.uniform(0.92, 1.08), np.clip(TONS[i] * J.uniform(0.94, 1.06), 0, 1), i == 0 or j % 3 == 0)
    elif i == 2:
        for j in range(6):  # des salades : trois couronnes de feuilles
            m = c + R @ V(-0.23 + 0.23 * (j % 3), -0.10 + 0.20 * (j // 3), 0.09)
            p.tour(m, [(0.02, 0), (0.060, 0.04), (0.045, 0.10), (0, 0.12)], hx("d8f09a"), 8, mat="feuille")
            for k in range(13):
                g = k * 2.4 + j
                feuillage(p, m + V(0.03 * cos(g), 0.03 * sin(g), 0.02 + 0.004 * k), 0.135, (hx("8fcf5a"), hx("a8dc6a"), hx("6fbf3f"))[k % 3], (cos(g), sin(g), 0.55 + 0.07 * k), 0.35)
    else:
        for j in range(5):  # des grappes de raisin
            m = c + R @ V(-0.26 + 0.13 * j, 0.05 * (-1) ** j, 0.14)
            for k in range(17):
                g, q = k * 2.4, 0.075 * (1 - k / 17) ** 0.6
                o = m + V(q * cos(g), q * sin(g) - 0.09 + 0.011 * k, 0.02 - 0.02 * (k / 17) + 0.03 * sin(k * 1.7))
                p.tour(o - V(0, 0, 0.026), [(0.012, 0), (0.030, 0.017), (0.030, 0.034), (0.010, 0.050)], np.clip(TONS[3] * J.uniform(0.85, 1.12), 0, 1), 7, mat="uni")
            feuillage(p, m + V(0, -0.10, 0.05), 0.12, LIERREC, (0.5, -0.4, 0.5), 0.2)
    etiquette(p, c + R @ V(0.345, 0.0, 0.16), ("2", "3", "1", "4")[i], 0.062, rot(0, 0, 90), hx("3f5a66") * 0 + CREM)
# une tresse d'ail, une balance, un panier au pied
corde(p, [(0.42, -0.95, 2.02 - 0.07 * k) for k in range(9)], 0.012, n=5)
for k in range(8):
    p.tour((0.42 + 0.032 * cos(k * 2.6), -0.95 + 0.032 * sin(k * 2.6), 1.86 - 0.052 * k), [(0.012, 0), (0.040, 0.022), (0.036, 0.045), (0.008, 0.075)], hx("fff0e6"), 8, mat="uni")
tige(p, [(0.40, 0.92, 2.05), (0.40, 0.92, 1.86)], 0.008, NUIT, 5, "fer")
p.tour((0.40, 0.92, 1.70), [(0.0, 0), (0.075, 0.01), (0.085, 0.09), (0.075, 0.16), (0, 0.17)], LAITON, 12, mat="fer")
p.bloc((0.489, 0.92, 1.78), (0.004, 0.005, 0.045), NUIT, 0, rot(35, 0, 0))
for q in (-1, 1):
    tige(p, [(0.40, 0.92, 1.70), (0.40 + 0.10 * q, 0.92, 1.52)], 0.005, NUIT, 4, "fer")
p.tour((0.40, 0.92, 1.485), [(0.04, 0), (0.115, 0.015), (0.125, 0.04), (0.105, 0.03)], LAITON, 14, mat="fer")
m = V(0.72, -0.74, 0.0)
for k in range(5):  # le panier d'osier
    corde(p, rond(m + V(0, 0, 0.04 + 0.05 * k), 0.150 + 0.012 * k, 18), 0.028, hx("cf9a55") * (1 + 0.06 * (k % 2)), 6)
p.tour(m, [(0.14, 0), (0.15, 0.03)], hx("a87438"), 14, mat="paille")
corde(p, [m + V(0.0, 0.19 * cos(t), 0.24 + 0.20 * sin(t)) for t in np.linspace(0, pi, 12)], 0.018, hx("cf9a55"))
for k in range(7):
    pomme(p, m + V(0.085 * cos(k * 2.4) * (k > 0), 0.085 * sin(k * 2.4) * (k > 0), 0.20 + 0.05 * (k == 0)), 0.062, TONS[k % 3])
p.fin()
p = Piece("Pont")
for i in range(17):
    t = i / 16 * 2 - 1
    z = 0.55 - 0.62 * t * t
    R = rot(0, np.degrees(np.arctan(1.24 * t / 3.1)), J.uniform(-1.6, 1.6))
    p.bloc((t * 3.1, 0, z), (0.185, 1.05 + J.uniform(-0.03, 0.03), 0.05), BOIS * J.uniform(0.92, 1.14), 0.018, R, var=0, jeu=0.05)
    for y in (-0.86, 0.86):
        clou(p, V(t * 3.1, y, z) + R @ V(0, 0, 0.051), R @ rot(-90, 0, 0), 0.016, FERC)
for y in (-0.80, 0.80):  # les longerons cintrés dessous
    q = np.linspace(-1, 1, 13)
    R = [[V(t * 3.1, y + a, 0.55 - 0.62 * t * t + b) for a, b in ((-0.07, -0.20), (0.07, -0.20), (0.07, -0.05), (-0.07, -0.05))] for t in q]
    bande(p, R, BOISF * 0.95, True, "bois")
for y in (-1.05, 1.05):
    s_ = np.sign(y)
    for i in range(5):
        t = i / 4 * 2 - 1
        z = 0.55 - 0.62 * t * t
        p.bloc((t * 3.0, y, z + 0.34), (0.060, 0.060, 0.48), BOISF * 1.1, 0.018, jeu=0.05)
        p.tour((t * 3.0, y, z + 0.80), [(0.080, 0), (0.085, 0.03), (0.050, 0.055), (0.062, 0.095), (0.0, 0.14)], BOISF * 1.35, 10)
        corde(p, np.concatenate([rond((t * 3.0, y, z + 0.60 + 0.032 * k), 0.092, 10) for k in range(3)]), 0.018)
    q = np.linspace(-1, 1, 17)
    R = [[V(t * 3.0, y + a, 0.55 - 0.62 * t * t + 0.74 + b) for a, b in ((-0.042, -0.036), (0.042, -0.036), (0.034, 0.040), (-0.034, 0.040))] for t in q]
    bande(p, R, BOISF * 1.35, True, "bois")
    for i in range(4):  # une croix de Saint-André entre deux poteaux
        a, b = i / 4 * 2 - 1, (i + 1) / 4 * 2 - 1
        za, zb = 0.55 - 0.62 * a * a, 0.55 - 0.62 * b * b
        for u, v in (((a, za + 0.12), (b, zb + 0.66)), ((a, za + 0.66), (b, zb + 0.12))):
            d = V((v[0] - u[0]) * 3.0, 0, v[1] - u[1])
            p.bloc(((u[0] + v[0]) * 1.5, y, (u[1] + v[1]) / 2), (np.linalg.norm(d) / 2 - 0.05, 0.020, 0.024), BOIS * 1.1, 0.008, rot(0, -np.degrees(np.arctan2(d[2], d[0])), 0))
p.fin()
# --- ruines : pierre claire, mousse, spirales du Phare
MOU = hx("86b85a")
PC = hx("e6dccb")
PCF = hx("b9a9b4")


def mousse(P, c=PC, s=0.8):
    m = (np.sin(P[:, :1] * 3.1 + P[:, 1:2] * 2.3) + np.sin(P[:, 2:] * 4.3 + P[:, :1] * 1.7)) * 0.5
    return np.where(m > s, MOU, c * (1 - 0.06 * (np.sin(P[:, 2:] * 5) > 0.3)))


def spirale(p, c, r, X, Z, col, e=0.024, tours=2.2, n=46):
    """la volute du Phare, gravée en relief"""
    tige(p, volute(c, r, X, Z, tours, 1, n, 0.06), np.linspace(e, e * 0.6, n), col, 6, "pierre")


def coussin(p, c, r, k=9, col=MOU):
    """un coussin de mousse : des petites touffes serrées"""
    for i in range(k):
        a, q = i * 2.4, r * (i / k) ** 0.5
        s_ = r * J.uniform(0.32, 0.55)
        p.tour(V(*c) + V(q * cos(a), q * sin(a), -0.02), [(s_, 0), (s_ * 0.92, s_ * 0.30), (s_ * 0.45, s_ * 0.55), (0, s_ * 0.60)], col * J.uniform(0.86, 1.14), 8, rot(J.uniform(-12, 12), J.uniform(-12, 12), 0), mat="feuille")


def fut(p, x, y, h, casse=False):
    for k in range(int(h / 0.85)):
        r = 0.52 - 0.02 * k
        dx, dy = J.uniform(-0.018, 0.018, 2)
        o = lambda q, k=k, dx=dx, dy=dy: smax(
            np.hypot(q[..., 0] - x - dx, q[..., 1] - y - dy) - r + 0.040 * np.abs(np.cos(8 * np.arctan2(q[..., 1] - y, q[..., 0] - x))) ** 0.7,
            np.abs(q[..., 2] - 0.80 - k * 0.85) - 0.415,
            0.045,
        )
        if casse and k == int(h / 0.85) - 1:
            oo = o
            o = lambda q: smax(oo(q), (q[..., 2] - 0.8 - k * 0.85) + 0.7 * (q[..., 0] - x) + 0.1 * np.sin(q[..., 1] * 9), 0.05)
        p.forme(o, (x - 0.65, y - 0.65, 0.3 + k * 0.85), (x + 0.65, y + 0.65, 1.32 + k * 0.85), 0.052, mousse, 1700, "pierre")
    p.bloc((x, y, 0.12), (0.76, 0.76, 0.16), PC * 0.90, 0.06, mat="pierre")
    p.tour((x, y, 0.27), [(0.68, 0), (0.70, 0.05), (0.66, 0.10), (0.58, 0.12), (0.60, 0.16)], PC * 0.97, 24, mat="pierre")
    coussin(p, (x + 0.52, y - 0.48, 0.28), 0.20)
    coussin(p, (x - 0.58, y + 0.40, 0.28), 0.14, 6)


p = Piece("Colonne")
fut(p, 0, 0, 3.5)
p.tour((0, 0, 3.76), [(0.47, 0), (0.50, 0.03), (0.47, 0.06), (0.62, 0.20), (0.66, 0.24)], PC, 24, mat="pierre")
p.bloc((0, 0, 4.06), (0.70, 0.70, 0.075), PC, 0.03, mat="pierre")
p.bloc((0, 0, 4.21), (0.82, 0.82, 0.085), PC * 0.95, 0.04, mat="pierre")
for a in (0, 90, 180, 270):
    R0 = rot(0, 0, a)
    spirale(p, R0 @ V(0, -0.705, 4.06), 0.075, R0 @ V(1, 0, 0), V(0, 0, 1), PCF, 0.013, 1.6, 24)
    for s_ in (-1, 1):
        p.bloc(R0 @ V(s_ * 0.40, -0.705, 4.06), (0.17, 0.012, 0.020), PCF, 0.006, R0, mat="pierre")
coussin(p, (0.40, 0.35, 4.30), 0.30, 12)
q = np.linspace(0, 1, 12)
lierre(p, [(0.53 * cos(0.6 + 2.6 * t), 0.53 * sin(0.6 + 2.6 * t), 0.35 + 2.6 * t) for t in q], 60, 0.16, (0.13, 0.20), (cos(1.9), sin(1.9), 0))
p.fin()
p = Piece("ColonneC")
fut(p, 0, 0, 1.8, True)
f = lambda q: smax(
    np.hypot(q[..., 1] - 1.4, q[..., 2] - 0.34)
    - 0.47
    + 0.040 * np.abs(np.cos(8 * np.arctan2(q[..., 2] - 0.34, q[..., 1] - 1.4))) ** 0.7,
    np.abs(q[..., 0] - 0.3) - 0.62,
    0.05,
)
p.forme(f, (-0.5, 0.8, -0.3), (1.1, 2.0, 0.95), 0.052, mousse, 1900, "pierre")
for x, y, e, a in ((1.05, 0.75, 0.13, 20), (-0.85, 1.05, 0.10, 50), (1.25, 1.75, 0.08, 10), (-0.55, -1.0, 0.11, 70)):
    p.bloc((x, y, e * 0.5), (e * 1.2, e, e * 0.8), PC * J.uniform(0.92, 1.05), e * 0.35, rot(J.uniform(-14, 14), J.uniform(-14, 14), a), mat="pierre", jeu=0.12)
coussin(p, (0.35, 1.35, 0.80), 0.26, 11)
p.fin()
p = Piece("Arche")
for y in (-2.6, 2.6):
    for k in range(4):
        R0 = rot(0, 0, G.uniform(-3, 3))
        c = V(G.uniform(-0.04, 0.04), y, 0.45 + k * 0.9)
        p.bloc(c, (0.62, 0.60, 0.435), PC, 0.06, R0, var=0.06, mat="pierre")
        if k == 2:
            for s_ in (-1, 1):
                spirale(p, c + R0 @ V(s_ * 0.625, 0, 0), 0.24, R0 @ V(0, 1, 0), V(0, 0, 1), PCF, 0.026, 2.0)
    p.bloc((0, y, 0.02), (0.74, 0.72, 0.14), PC * 0.90, 0.05, mat="pierre")
    coussin(p, (0.60, y - 0.45, 0.14), 0.18)
for i in range(11):
    a = (i + 0.5) / 11 * pi
    p.bloc(
        (0, 2.6 * cos(a), 3.65 + 2.6 * sin(a)),
        (0.60 if i != 5 else 0.72, 0.565, 0.41 if i != 5 else 0.55),
        PC if i != 5 else ORR,
        0.055,
        rot(np.degrees(a) - 90, 0, 0),
        var=0.06,
        mat="pierre",
    )
for s_ in (-1, 1):  # la clé de voûte porte le soleil du Phare
    p.tour((s_ * 0.72, 0, 6.25), [(0.24, 0), (0.24, 0.03), (0.17, 0.05), (0.0, 0.07)], ORR * 1.05, 18, rot(0, 90 * s_, 0), mat="fer")
    for k in range(10):
        a = k / 10 * 2 * pi
        p.bloc((s_ * 0.735, 0.33 * cos(a), 6.25 + 0.33 * sin(a)), (0.018, 0.055, 0.016), ORR, 0.006, rot(np.degrees(a), 0, 0), mat="fer")
for i in range(15):
    y = G.uniform(-2.7, 2.7)
    coussin(p, (G.uniform(-0.45, 0.45), y, 3.72 + (max(0, 9.6 - y * y)) ** 0.5), 0.20 * J.uniform(0.7, 1.2), 7)
lierre(p, [(0.62, 2.55 + 0.25 * sin(t * 6), 0.1 + 3.2 * t) for t in np.linspace(0, 1, 12)], 66, 0.34, (0.15, 0.24), (1, 0, 0))
p.fin()
# --- porte du temple : façade sculptée d'un visage endormi, deux battants à part
p = Piece("Porte")
for y in (-1, 1):
    for k in range(5):
        p.bloc((0, y * 2.75, 0.6 + k * 1.18), (0.75, 0.75, 0.565), PC, 0.075, var=0.06, mat="pierre")
        if k in (1, 3):
            spirale(p, (0.765, y * 2.75, 0.6 + k * 1.18), 0.33, V(0, y, 0), V(0, 0, 1), PCF, 0.034, 2.2)
        elif k in (0, 2, 4):
            for q in (-1, 1):
                p.bloc((0.757, y * 2.75, 0.6 + k * 1.18 + q * 0.33), (0.014, 0.52, 0.028), PCF, 0.008, mat="pierre")
    p.bloc((0.15, y * 2.75, 6.2), (1.0, 0.95, 0.22), PC * 0.94, 0.06, mat="pierre")
    p.bloc((0.10, y * 2.75, 0.04), (0.95, 0.92, 0.20), PC * 0.88, 0.06, mat="pierre")
    # une vasque à flamme de chaque côté du seuil
    p.tour((1.55, y * 3.25, -0.1), [(0.34, 0), (0.34, 0.16), (0.20, 0.24), (0.15, 0.95), (0.22, 1.02), (0.42, 1.24), (0.46, 1.32), (0.36, 1.32), (0.30, 1.22)], PC, 16, mat="pierre")
    p.tour((1.55, y * 3.25, 1.12), [(0.32, 0), (0.24, 0.10), (0.0, 0.16)], VERRE, 12, mat="lampe")
    p.vitres.append((V(1.55, y * 3.25, 1.5), V(0, 0, 1), 0.7))
p.bloc((0, 0, 6.6), (0.85, 3.9, 0.42), PC, 0.08, mat="pierre")
for i in range(15):
    p.bloc((0.862, -3.36 + i * 0.48, 6.60), (0.030, 0.15, 0.17), PC * (1.05 if i % 2 else 0.92), 0.020, rot(45 if i % 2 else 0, 0, 0), mat="pierre")
p.bloc((0.1, 0, 7.15), (1.0, 4.2, 0.18), PC * 0.93, 0.05, mat="pierre")
for i in range(26):
    p.bloc((1.04, -3.9 + i * 0.312, 6.96), (0.07, 0.085, 0.05), PC * 0.98, 0.014, mat="pierre")
p.bloc((-0.5, 0, 3.1), (0.25, 2.2, 3.2), hx("4a3d63"), 0, mat="uni")
VIS = lambda q: smax(ellip((0.55, 0, 7.6), (0.75, 2.3, 1.75))(q), 7.2 - q[..., 2], 0.1)
p.forme(VIS, (-0.4, -2.5, 7.0), (1.5, 2.5, 9.6), 0.075, lambda P: mousse(P, PC, 0.72), 4200, "pierre")


def surface(y, z):
    """le relief du visage à cet endroit"""
    k = 1 - (y / 2.3) ** 2 - ((z - 7.6) / 1.75) ** 2
    return 0.55 + 0.75 * max(k, 0.0) ** 0.5


VIO = hx("6d5a86")
for y in (-1, 1):
    T = np.linspace(0, 1, 13)
    tige(p, [(surface(y * (0.42 + 1.05 * t), 8.25 - 0.32 * sin(pi * t)) + 0.015, y * (0.42 + 1.05 * t), 8.25 - 0.32 * sin(pi * t)) for t in T], 0.030 + 0.030 * np.sin(pi * T), VIO, 7, "pierre")
    for t in (0.2, 0.4, 0.6, 0.8):  # les cils
        a, z = 0.42 + 1.05 * t, 8.25 - 0.32 * sin(pi * t)
        tige(p, [(surface(y * a, z) + 0.03, y * a, z - 0.03), (surface(y * (a + 0.16 * (t - 0.5)), z - 0.20) + 0.07, y * (a + 0.16 * (t - 0.5)), z - 0.20)], (0.026, 0.008), VIO, 5, "pierre")
    T = np.linspace(0, 1, 9)
    tige(p, [(surface(y * (0.36 + 1.0 * t), 8.62 + 0.14 * sin(pi * t)) + 0.01, y * (0.36 + 1.0 * t), 8.62 + 0.14 * sin(pi * t)) for t in T], 0.022 + 0.024 * np.sin(pi * T), PC * 0.86, 6, "pierre")
    spirale(p, (surface(y * 1.62, 7.82) + 0.01, y * 1.62, 7.82), 0.20, V(0, y, 0), V(0, 0, 1), hx("e8a7a0"), 0.030, 1.8)
T = np.linspace(-1, 1, 15)
tige(p, [(surface(t * 0.62, 7.62 - 0.16 * (1 - t * t)) + 0.012, t * 0.62, 7.62 - 0.16 * (1 - t * t)) for t in T], 0.022 + 0.028 * (1 - T * T), VIO, 7, "pierre")
p.forme(ellip((1.30, 0, 7.98), (0.16, 0.13, 0.22)), (1.05, -0.2, 7.7), (1.55, 0.2, 8.26), 0.045, PC * 1.03, 260, "pierre")
for k in range(3):
    n = 5 + k
    l = 2.4 + k * 0.35
    for i in range(n):
        p.bloc((1.35 + k * 0.7, -l + (i + 0.5) * 2 * l / n, 0.13 - k * 0.10), (0.5, l / n - 0.015, 0.14), PC * J.uniform(0.90, 1.0), 0.04, mat="pierre", var=0)
for y, z, r_ in ((-3.2, 7.35, 0.32), (2.6, 7.35, 0.40), (-1.2, 7.34, 0.22), (3.4, 6.40, 0.26)):
    coussin(p, (0.75, y, z), r_, 12)
for s_ in (-1, 1):
    lierre(p, [(0.80, s_ * (3.45 - 0.30 * sin(t * 4)), 7.2 - 3.6 * t) for t in np.linspace(0, 1, 13)], 80, 0.36, (0.17, 0.27), (1, 0, 0))
p.fin()


def battant(nom, s):
    p = Piece(nom, False)
    for i in range(4):
        p.bloc((0, s * (0.25 + i * 0.5), 2.95), (0.165, 0.243, 2.95), hx("6d6aa8") * (1.0 + 0.05 * ((i * 2) % 3 - 1)), 0.030, mat="bois")
    for z in (0.9, 5.0):
        p.bloc((0.175, s * 1.0, z), (0.030, 0.98, 0.115), ORR, 0.018, mat="fer")
        for i in range(7):
            p.tour((0.205, s * (0.14 + i * 0.287), z), [(0.045, 0), (0.040, 0.02), (0.015, 0.038)], ORR * 1.06, 10, rot(0, 90, 0), mat="fer")
    LU = hx("cfe8ff")
    tige(p, volute((0.185, s * 1.02, 2.95), 0.80, V(0, s, 0), V(0, 0, 1), 2.5, 1, 70, 0.03), np.linspace(0.060, 0.026, 70), LU, 8, "uni")
    p.tour((0.165, s * 1.02, 2.95), [(0.92, 0), (0.92, 0.030), (0.86, 0.040)], ORR, 36, rot(0, 90, 0), mat="fer")
    p.tour((0.166, s * 1.02, 2.95), [(0.86, 0), (0.86, 0.028)], hx("57549a"), 36, rot(0, 90, 0), mat="uni")
    for k in range(12):
        a = k / 12 * 2 * pi
        p.tour((0.19, s * 1.02 + 1.03 * cos(a), 2.95 + 1.03 * sin(a)) if 0.1 < abs(1.02 + s * 1.03 * cos(a) * s) < 1.95 else (0.0, s * 1.0, 2.95), [(0.036, -0.02), (0.030, 0.015), (0, 0.03)], LU, 8, rot(0, 90, 0), mat="uni")
    for z in (1.55, 4.38):  # une lune et une étoile gravées au-dessus et au-dessous
        c = V(0.170, s * 1.0, z)
        O = [(0.20 * (1.0 if i % 2 == 0 else 0.42) * sin(i * pi / 5), 0.20 * (1.0 if i % 2 == 0 else 0.42) * cos(i * pi / 5)) for i in range(10)]
        deux_faces(p, [c + V(0.004, y, q) for y, q in O] + [c + V(0.030, 0, 0)], [(i, (i + 1) % 10, 10) for i in range(10)], LU, "uni", 1.0)
    p.fin()


battant("BattantG", 1)
battant("BattantD", -1)
# --- le Phare que l'on escalade
p = Piece("Phare")
RT = lambda z: 4.7 - 1.45 * min(1, max(0, z / 25.0))
p.tour((0, 0, 0), [(6.0, -1.2), (5.85, 0.22)], PIERRE * 0.85, 36)
for j_, (z, q, ht, n) in enumerate(((-0.35, 6.02, 0.34, 26), (0.17, 5.86, 0.16, 30))):
    for i in range(n):
        a = (i + 0.5 * j_) / n * 2 * pi
        p.bloc((q * cos(a), q * sin(a), z), (0.22 + J.uniform(-0.03, 0.04), pi * q / n - 0.02, ht), PIERRE * J.uniform(0.92, 1.07), 0.05, rot(0, 0, np.degrees(a)), var=0)
for i in range(30):
    a = (i + 0.5) / 30 * 2 * pi
    p.bloc((5.35 * cos(a), 5.35 * sin(a), 0.29), (0.42, 0.54, 0.035), PIERRE * J.uniform(0.98, 1.12), 0.016, rot(0, 0, np.degrees(a)), var=0)
for i in range(8):
    a, b = i / 8 * 25, (i + 1) / 8 * 25
    ton = (CREM, TEAL)[i % 2]
    n, H_ = 48, np.linspace(a + (0.3 if i == 0 else 0), b, 8)
    P = [(RT(z) * cos(q), RT(z) * sin(q), z) for z in H_ for q in np.arange(n) * 2 * pi / n]
    U_ = [(z, min(k, n - k) / n * 2 * pi * 4) for z in H_ for k in range(n)]
    p.ajout(P, [(j_ * n + k, j_ * n + (k + 1) % n, (j_ + 1) * n + (k + 1) % n, (j_ + 1) * n + k) for j_ in range(7) for k in range(n)], ton, 0, "enduit", U_)
    p.tour((0, 0, b), [(RT(b) - 0.02, -0.07), (RT(b) + 0.045, -0.05), (RT(b) + 0.055, 0.0), (RT(b) + 0.045, 0.05), (RT(b) - 0.02, 0.07)], ton * 0.90 if i % 2 else hx("cdbfa8"), 48, mat="pierre")
    for k in range(7):  # des briques à nu, çà et là
        q, z = J.uniform(0, 2 * pi), J.uniform(a + 0.5, b - 0.5)
        for w_ in range(5):
            g, zz = q + (w_ % 3) * 0.072 + 0.036 * (w_ // 3), z + 0.15 * (w_ // 3)
            p.bloc((RT(zz) * cos(g), RT(zz) * sin(g), zz), (0.022, 0.135, 0.060), (hx("e2cdb0") if i % 2 == 0 else TEAL * 1.35) * J.uniform(0.92, 1.06), 0.014, rot(0, 0, np.degrees(g)), var=0, mat="pierre")
for i in range(18):
    if i in (7, 8, 13, 14):
        continue
    a = radians(i * 38)
    z = 0.9 + 1.35 * i
    r = RT(z) + (1.0 if i < 15 else 1.0 + 0.75 * (i - 14))
    R = rot(0, 0, i * 38)
    for k in range(4):
        y = -0.72 + k * 0.48
        # les lames gardent leur place ; près du mur, elles vont jusqu'à lui
        x0 = min(r - 1.07, (RT(z) ** 2 - y * y) ** 0.5 - 0.06) if i < 15 else r - 1.07
        x1 = r + 1.03 + J.uniform(-0.04, 0.04)
        p.bloc(R @ V((x0 + x1) / 2, y, z), ((x1 - x0) / 2, 0.225, 0.07), BOIS, 0.022, R @ rot(0, 0, J.uniform(-0.6, 0.6)), var=0.12)
        for x in (-0.55, 0.75):
            clou(p, R @ V(r + x, y, z + 0.071), R @ rot(-90, 0, 0), 0.026, FERC)
    # la console : deux solives scellées dans le mur, une lambourde, deux jambes de force sur leur sabot de pierre
    bas = z - (1.25 if i < 15 else 1.25 + 0.75 * (i - 14))
    mur = lambda y, h: (RT(h) ** 2 - y * y) ** 0.5
    p.bloc(R @ V(mur(0.5, z) + 0.05, 0, z - 0.17), (0.13, 0.98, 0.10), BOISF * 1.25, 0.03, R)
    for s in (-0.55, 0.55):
        x0, x1 = mur(s, z) - 0.25, r + 0.94
        p.bloc(R @ V((x0 + x1) / 2, s, z - 0.155), ((x1 - x0) / 2, 0.085, 0.085), BOISF * 1.1, 0.025, R, var=0)
        p.bloc(R @ V(x1, s, z - 0.155), (0.035, 0.10, 0.10), BOISF * 1.5, 0.02, R)
        A, B_ = V(mur(s, bas) - 0.10, s, bas), V(r + 0.60, s, z - 0.20)
        d = B_ - A
        L_ = np.linalg.norm(d)
        p.bloc(R @ ((A + B_) / 2), (L_ / 2, 0.075, 0.085), BOISF * 0.98, 0.028, R @ rot(0, -np.degrees(np.arctan2(d[2], d[0])), 0), var=0)
        p.bloc(R @ V(mur(s, bas) + 0.06, s, bas - 0.06), (0.17, 0.16, 0.17), PIERRE * J.uniform(0.96, 1.08), 0.045, R, var=0)
        for q in (0.24, 0.80):  # les colliers de fer, là où la jambe rejoint le mur et la solive
            c = A + d * q
            p.bloc(R @ c, (0.045, 0.088, 0.098), FER, 0.012, R @ rot(0, -np.degrees(np.arctan2(d[2], d[0])), 0), var=0)
        p.bloc(R @ V(mur(s, z) + 0.16, s, z - 0.155), (0.05, 0.098, 0.098), FER, 0.012, R, var=0)
        clou(p, R @ V(x1 + 0.036, s, z - 0.155), R @ rot(0, 0, 90), 0.04, FERC)
    if i >= 15:  # les dernières marches s'écartent du mur : une entretoise tient les solives
        for x in np.arange(mur(0, z) + 0.55, r - 1.2, 0.62):
            p.bloc(R @ V(x, 0, z - 0.155), (0.06, 0.56, 0.06), BOISF * 1.3, 0.02, R, var=0)
    if i % 3 == 0:
        lanterne(p, R @ V(RT(z) + 0.44, 1.05, z + 1.35), -(R @ V(1, 0, 0))[:2])
for i in (2, 5, 9, 12, 16):
    a = i * 38 + 80
    fenetre(
        p,
        (RT(1.35 * i + 2) * cos(radians(a)), RT(1.35 * i + 2) * sin(radians(a)), 1.35 * i + 2),
        (cos(radians(a)), sin(radians(a))),
        0.34,
        0.5,
        TUILE,
        False,
    )
a = radians(-52)
porte(p, (5.0 * cos(a), 5.0 * sin(a), 0.3), (cos(a), sin(a)), 0.7, 1.05, TUILE)  # à côté de la première marche
exec(open(D + "/phare_haut.py").read())  # la galerie, la balustrade et la chambre de la lampe
p.tour((0, 0, 28.7), [(2.9, 0), (2.92, 0.10), (2.75, 0.22), (2.0, 1.1), (0.8, 2.4), (0.24, 3.0)], [TUILE * q for q in (0.85, 1.05, 1.0, 1.0, 1.02, 1.05)], 32, mat="uni")
for i in range(16):  # les nervures du dôme
    a = i / 16 * 2 * pi
    tige(p, [(q * cos(a), q * sin(a), 28.7 + z) for q, z in ((2.93, 0.12), (2.77, 0.25), (2.02, 1.13), (0.82, 2.43), (0.24, 3.04))], 0.045, TUILE * 0.82, 6, "uni")
p.tour((0, 0, 31.65), [(0.26, 0), (0.30, 0.06), (0.16, 0.18), (0.13, 0.72), (0.30, 0.90), (0.34, 1.06), (0.26, 1.22), (0.06, 1.32), (0.05, 1.75), (0, 1.85)], ORR, 16, mat="fer")
p.bloc((0.34, 0, 33.05), (0.34, 0.016, 0.022), NUIT, 0.006)
deux_faces(p, [(0.66, 0, 33.05), (0.52, 0, 33.17), (0.90, 0, 33.05), (0.52, 0, 32.93)], [(0, 1, 2), (0, 2, 3)], ORR, "fer")
deux_faces(p, [(-0.02, 0, 33.05), (-0.42, 0, 33.20), (-0.34, 0, 33.05), (-0.42, 0, 32.90)], [(0, 1, 2), (0, 2, 3)], ORR, "fer")
p.fin()
p = Piece("Lentille", False)
# une vraie lentille à échelons : des anneaux de verre serrés, bombés au milieu, et quatre gros yeux ronds
prof = []
for k in range(15):
    z = (k - 7) * 0.185
    r = 1.02 * (1 - (abs(z) / 1.62) ** 2.4) ** 0.5
    prof += [(r * 0.86, z - 0.088), (r, z - 0.035 * np.sign(z + 1e-6)), (r * 0.93, z + 0.082)]
p.tour((0, 0, 0), prof, hx("cfeaf5"), 24)
for i in range(4):
    a = i * 90 + 22.5
    R = rot(0, 0, a) @ rot(0, 90, 0)
    c = V(0.90 * cos(radians(a)), 0.90 * sin(radians(a)), 0)
    p.tour(c, [(0.60, -0.10), (0.60, 0.06), (0.52, 0.12), (0.50, 0.06), (0.42, 0.17), (0.40, 0.11), (0.30, 0.22), (0.28, 0.17), (0.16, 0.26), (0, 0.28)], hx("cfeaf5"), 28, R)
p.fin(20)
from oeil_ile import paupiere, orbite

# --- la tête de l'île endormie, vers l'ouest ; l'œil regarde le belvédère (+x)
OE = V(9.3, -4.0, 5.2)


def tete(q):
    d = smin(ellip((0, 0, 2.5), (11, 15.5, 8.2))(q), ellip((0, -14, 0.2), (8.6, 10.5, 5.6))(q), 7.0)
    d = smin(d, cone((2, 12, -1), (16, 26, -7), 9, 11)(q), 6.0)
    d = smin(d, ellip(OE + V(-1.9, 0, 0.8), (3.9, 5.4, 4.6))(q), 2.8)
    d = smax(d, -(np.linalg.norm(q - OE + V(0.1, 0, 0), axis=-1) - 3.75), 0.9)
    d = smin(d, ellip(OE2 + V(1.9, 0, 0.8), (3.9, 5.4, 4.6))(q), 2.8)  # l'autre œil, qu'on découvre quand elle tourne la tête
    d = smax(d, -(np.linalg.norm(q - OE2 - V(0.1, 0, 0), axis=-1) - 3.75), 0.9)
    a_ = V(1, 1, 1) * np.abs(q) * V(1, 0, 0) + q * V(0, 1, 1)  # la tête est la même des deux côtés
    d = smin(d, cone((9.6, -8.6, 8.4), (9.0, 1.4, 10.2), 0.75, 0.95)(a_), 1.6)  # l'arcade
    d = smin(d, cone((9.4, -9.5, 0.6), (10.2, 0.5, -0.4), 0.8, 1.2)(a_), 2.2)  # la pommette
    d = smin(d, cone((1.2, -21.5, 4.6), (1.0, -10.0, 9.0), 0.7, 0.9)(a_), 2.4)  # l'arête du nez
    d = smin(d, ellip((0, -20.0, -4.4), (4.4, 3.2, 1.9))(q), 2.2)  # le menton
    b = np.abs(levre(q)) - 0.22
    d = smin(d, np.maximum(np.abs(levre(q) - 0.75) - 0.35, d - 0.32), 0.7)  # la lèvre
    d = smax(d, -smax(b, q[..., 1] + 9.0, 0.5), 0.5)  # la bouche, un long sourire
    d = smin(d, ellip((3.2, -22.6, 3.0), (1.7, 1.9, 1.5))(a_), 1.4)
    return smax(d, -ellip((3.7, -24.4, 3.1), (0.75, 1.3, 0.60))(a_), 0.4)  # les narines


levre = lambda q: q[..., 2] + 1.7 + 0.035 * (q[..., 1] + 16) ** 2 * 0.35
OE2 = OE * V(-1, 1, 1)
from peau_ile import tete_ile


exec(open(D + "/pousses_ile.py").read())
p = Piece("Tete")
tete_ile(
    p,
    tete,
    (-15, -28, -14),
    (28, 38, 14),
    OE,
    5.4,
    -1.5,
    lambda P: np.maximum(np.minimum(0.45 - np.abs(levre(P)), -8.4 - P[:, 1]), 0.9 - np.linalg.norm((np.abs(P) * V(1, 0, 0) + P * V(0, 1, 1)) - V(3.7, -24.0, 3.1), axis=1)),
    orbite,
    (hx("a3c4c2"), hx("6f8f9a")),
    41,
    {"touffe": touffe, "buisson": buisson, "fleur": semis, "liane": liane},
)
p.fin(180, 0)
p = Piece("TeteOeil")
p.tour((0, 0, 0), [(3 * cos(radians(q)), 3 * sin(radians(q))) for q in range(-88, 89, 4)], CREM, 64)
p.fin(180)
paupiere(Piece, "TetePaupiere", hx("b4d2cb"), hx("6d8f96"), hx("9fc2c0"), hx("2f4556"), hx("86aeb4"))
# --- objets à livrer ou à retrouver
p = Piece("Aile")
p.bloc((0, 0, 0.9), (0.05, 0.06, 0.95), BOISF, 0.02)
for i in range(5):
    p.bloc((0, 0.34, 0.35 + i * 0.36), (0.025, 0.36, 0.025), BOIS, 0.01)
p.bloc((0, 0.70, 1.05), (0.025, 0.03, 0.85), BOIS, 0.01)
for i in range(2):
    p.bloc((-0.04, 0.38, 0.65 + i * 0.8), (0.018, 0.30, 0.36), (CREM, TEAL)[i], 0.015)
p.fin()
p = Piece("Nid")
for i in range(46):
    a = G.uniform(0, 6.28)
    r = G.uniform(0.26, 0.40)
    p.bloc(
        (r * cos(a), r * sin(a), G.uniform(0.03, 0.2)),
        (0.17, 0.018, 0.018),
        hx("b98a52"),
        0.005,
        rot(G.uniform(-15, 15), 0, np.degrees(a) + 90 + G.uniform(-20, 20)),
        var=0.25,
    )
p.tour((0, 0, 0.05), [(0.3, 0), (0.33, 0.05)], hx("8a6238"), 14)
p.tour((0, 0, 0.13), [(0.34, 0), (0.35, 0.03), (0.2, 0.05), (0.19, 0.26), (0.17, 0.28), (0, 0.28)], hx("3f4c8c"), 20)
p.tour((0, 0, 0.19), [(0.205, 0), (0.2, 0.06)], TUILE, 20)
p.fin()
p = Piece("Lunettes")
for s in (1, -1):
    p.forme(
        tore((s * 0.17, 0, 0), 0.13, 0.025, rot(90, 0, 0)),
        (s * 0.17 - 0.18, -0.05, -0.18),
        (s * 0.17 + 0.18, 0.05, 0.18),
        0.018,
        ORR,
        500,
    )
    p.tour((s * 0.17, 0, 0), [(0.12, -0.008), (0.12, 0.008)], hx("bfe6f5"), 16, rot(90, 0, 0))
    p.bloc((s * 0.31, 0.13, 0.03), (0.012, 0.15, 0.012), ORR, 0)
p.bloc((0, 0, 0.03), (0.06, 0.015, 0.015), ORR, 0)
p.fin()
p = Piece("Melodie")
p.tour((-0.32, 0, 0), [(0.045, -0.28), (0.045, 0.28)], CREM * 0.92, 10)
p.tour((0.32, 0, 0), [(0.045, -0.28), (0.045, 0.28)], CREM * 0.92, 10)
p.bloc((0, 0, 0), (0.31, 0.015, 0.25), CREM, 0.005)
for z in (-0.12, -0.06, 0, 0.06, 0.12):
    for y in (-0.02, 0.02):
        p.bloc((0, y, z), (0.27, 0.003, 0.005), NUIT, 0)
for x, z in ((-0.18, -0.06), (-0.06, 0.03), (0.07, 0.0), (0.19, 0.09)):
    for y in (-0.025, 0.025):
        p.tour((x, y, z), [(0.0, -0.004), (0.034, -0.004), (0.034, 0.004), (0, 0.004)], NUIT, 10, rot(90, 0, 0))
        p.bloc((x + 0.03, y, z + 0.08), (0.006, 0.004, 0.08), NUIT, 0)
p.fin()
p = Piece("Feuillet")  # une lettre dépliée, pliure au milieu, l'écriture du côté de qui la lit (+z du jeu, -y ici)
for s in (1, -1):
    R = rot(s * 9, 0, 0)
    p.bloc(R @ V(0, 0, s * 0.17), (0.23, 0.008, 0.17), CREM, 0.004, R, var=0)
    for i in range(4):
        l = (0.17, 0.19, 0.15, 0.18, 0.19, 0.16, 0.18, 0.09)[i + (0 if s > 0 else 4)]
        p.bloc(R @ V(-0.19 + l, -0.010, s * 0.17 + 0.115 - i * 0.075), (l, 0.002, 0.010), hx("7d6a9c"), 0, R, var=0)
p.tour(
    rot(-9, 0, 0) @ V(0.13, -0.012, -0.28), [(0, -0.006), (0.035, -0.006), (0.035, 0.006), (0, 0.006)], TUILE, 14, rot(90, 0, 0)
)
p.fin()
p = Piece("Coquillage")
f = (
    lambda q: np.linalg.norm(q * V(1, 1, 1.4), axis=-1)
    - 0.24
    - 0.022 * np.abs(np.sin(np.arctan2(q[..., 1], q[..., 0] + 0.25) * 12))
)
p.forme(
    lambda q: smax(f(q), -q[..., 2] - 0.02, 0.03),
    (-0.33, -0.33, -0.05),
    (0.33, 0.33, 0.28),
    0.018,
    lambda P: np.where(np.sin(np.hypot(P[:, :1] + 0.25, P[:, 1:2]) * 34) > 0.1, hx("cfa8f5"), hx("fff0ff")),
    1200,
)
p.fin(60)
p = Piece("Colis")
p.bloc((0, 0, 0.22), (0.26, 0.20, 0.18), hx("d9a566"), 0.022, mat="uni")
for x, y in ((0.0, 0.095), (0.13, -0.06)):
    p.bloc((x, y, 0.401), (0.258 if y > 0 else 0.128, 0.004, 0.0015), hx("b07f48"), 0, mat="uni")
corde(p, [(0.275 * cx, 0.0, 0.22 + 0.193 * cz) for cx, cz in ((-1, -1), (-1, 0), (-1, 1), (-0.4, 1.02), (0.4, 1.02), (1, 1), (1, 0), (1, -1))], 0.014, TUILE, 6, "tissu")
corde(p, [(0.0, 0.215 * cx, 0.22 + 0.193 * cz) for cx, cz in ((-1, -1), (-1, 0), (-1, 1), (-0.4, 1.02), (0.4, 1.02), (1, 1), (1, 0), (1, -1))], 0.014, TUILE, 6, "tissu")
for s_ in (-1, 1):  # le nœud
    tige(p, [V(0, 0, 0.425) + V(s_ * 0.075 * (1 - cos(t)) * 0.75, 0.045 * sin(t), 0.02 + 0.035 * sin(t / 2)) for t in np.linspace(0, 2 * pi, 11)], 0.012, TUILE * 1.1, 6, "tissu")
    tige(p, [(0, 0, 0.425), (s_ * 0.05, -0.05, 0.415), (s_ * 0.08, -0.11, 0.408)], (0.012, 0.010, 0.006), TUILE, 5, "tissu")
p.tour((0, 0, 0.412), [(0.022, 0), (0.024, 0.02), (0.010, 0.034)], TUILE * 1.15, 8, mat="tissu")
p.bloc((0.15, -0.115, 0.4035), (0.080, 0.052, 0.003), CREM, 0.002, mat="uni")
for k in range(3):
    p.bloc((0.14, -0.095 - 0.020 * k, 0.4075), (0.055 - 0.012 * k, 0.003, 0.001), hx("7d6a9c"), 0, mat="uni")
p.bloc((-0.17, -0.12, 0.4035), (0.034, 0.040, 0.003), ORR, 0.002, rot(0, 0, 8), mat="uni")
p.fin()
p = Piece("Galette")
p.tour((0, 0, 0), [(0.20, 0), (0.22, 0.012), (0.33, 0.035), (0.345, 0.052), (0.33, 0.056), (0.25, 0.040)], [CREM, CREM, CREM, hx("4a97cf"), CREM, CREM], 32, mat="uni")
n = 48  # une galette feuilletée : bord pincé, dessus doré quadrillé
prof = ((0.245, 0.045, 0.90), (0.285, 0.070, 1.0), (0.278, 0.112, 1.10), (0.235, 0.145, 1.06), (0.12, 0.172, 1.0), (0.0, 0.180, 1.04))
P, C = [], []
for k, (q, z, m) in enumerate(prof):
    for i in range(n):
        a = i / n * 2 * pi
        f = 1 + (0.030 * sin(a * 16) if k < 3 else 0)
        P.append((q * f * cos(a), q * f * sin(a), z))
        C.append(hx("e8a04a") * m)
p.ajout(P, [(j_ * n + i, j_ * n + (i + 1) % n, (j_ + 1) * n + (i + 1) % n, (j_ + 1) * n + i) for j_ in range(5) for i in range(n)], np.clip(C, 0, 1), 0, "uni")
for a in (35, -35):
    for d in (-0.14, -0.07, 0.0, 0.07, 0.14):
        l = (0.215**2 - d * d) ** 0.5
        R0 = rot(0, 0, a)
        tige(p, [R0 @ V(t * l, d, 0.183 - 0.036 * (t * t * l * l + d * d) / 0.05) for t in np.linspace(-1, 1, 7)], 0.0075, hx("b8702c"), 5, "uni")
for k in range(3):  # la vapeur d'une galette encore chaude, en trois grains de sucre
    p.tour((0.05 * cos(k * 2.1), 0.05 * sin(k * 2.1), 0.176), [(0.018, 0), (0.012, 0.016), (0, 0.020)], CREM, 7, mat="uni")
p.fin()
bpy.ops.export_scene.gltf(
    filepath=D + "/../../jeu/modeles/decor2.glb",
    export_format="GLB",
    export_vertex_color="ACTIVE",
    export_all_vertex_colors=False,
)
print("DECOR2", {o.name: len(o.data.polygons) for o in bpy.data.objects if o.type == "MESH"})
