"""La maison de Pli, dehors et dedans, ses souvenirs, la pêche et l'escale de la montgolfière : decor7.glb
Dedans, chaque mur est une pièce à part, vue seulement de l'intérieur : le jeu efface celui qui passe devant la caméra (chez_pli.gd).
Repère de la chambre : x vers l'est, y vers le nord, la porte au sud ; LX et LY sont ses demi-côtés"""

import sys

D = sys.argv[sys.argv.index("--") + 1]
sys.path.insert(0, D)
exec(open(D + "/outils_decor.py").read())  # partagé tel quel, avec ses variables
ROUX, ROUXF, LAGON, LAGONF, CORAIL, MOUT, ROSE, CIEL, LILAS = map(hx, ("f58a3a", "d9631b", "2cb2c7", "1b8ea3", "e85a45", "ffc53d", "ff9fbe", "8fd3f5", "a98be0"))
BRAISE = hx("ff9a3c")


# --- dehors : une chaumière à deux oreilles, une cheminée en queue de renard
def oreille(p, c, s, h=1.05):
    """une grosse oreille plantée dans le toit, le creux clair tourné vers le chemin (+x)"""
    c = V(*c)
    b, t = c + V(0, 0, -0.35), c + V(0.02, s * 0.26, h)
    f = cone(b, t, 0.50, 0.07, ((1, 0, 0), 1.6))

    def ton(P):
        k = np.clip((P[:, 2] - c[2]) / h, 0, 1)
        axe = b + (t - b) * np.clip((P[:, 2:3] - b[2]) / (t[2] - b[2]), 0, 1)
        creux = (P[:, 0] - axe[:, 0] > 0.10 + 0.10 * (1 - k)) & (np.abs(P[:, 1] - axe[:, 1]) < 0.27 * (1 - k) + 0.02) & (k < 0.86)
        C = np.where((k > 0.80)[:, None], hx("5a3340"), ROUX * (0.94 + 0.10 * k[:, None]))
        return np.clip(np.where(creux[:, None], hx("ffe0c4"), C), 0, 1)

    p.forme(f, c - V(0.7, 0.9, 0.6), c + V(0.7, 0.9, h + 0.25), 0.055, ton, 2600, "uni")


p = Piece("MaisonPli")
L, W, H, Ht = 2.1, 1.8, 2.25, 2.0
murs(p, L, W, H, Ht, 0.5, hx("fff0d2"))
S = toit(p, L, W, H, Ht, ROUX, 0.5, 8)
porte(p, (L + 0.02, 0, 0.30), (1, 0), 0.50, 0.84, LAGON)
for y in (-1, 1):
    fenetre(p, (L + 0.05, y * W * 0.66, 1.42), (1, 0), 0.21, 0.32, LAGON)
for s in (-1, 1):
    fenetre(p, (-0.1, s * (W + 0.04), 1.42), (0, s), 0.36, 0.40, LAGON)
# l'enveloppe au pignon : c'est ici qu'habite le facteur
c0 = V(L * 1.065 + 0.03, 0, H + 0.62)
p.bloc(c0, (0.035, 0.42, 0.28), CREM, 0.02, rot(3, 0, 0), mat="bois")
for s in (-1, 1):
    p.bloc(c0 + V(0.040, s * 0.20, 0.09), (0.010, 0.225, 0.016), hx("c9925a"), 0.005, rot(3 + s * 38, 0, 0), mat="uni")
for i in range(12):  # le liseré par avion
    y = -0.385 + i * 0.07
    for z in (-0.262, 0.262):
        p.bloc(c0 + V(0.030, y, z), (0.012, 0.024, 0.016), CORAIL if i % 2 else LAGONF, 0.003, rot(3, 0, 0), mat="uni")
p.tour(c0 + V(0.035, 0, -0.03), [(0.095, 0), (0.105, 0.018), (0.085, 0.038), (0, 0.040)], CORAIL, 16, rot(0, 90, 0), mat="uni")
for s in (-1, 1):
    oreille(p, S(0.56, 0.60, s) + V(0, 0, 0.12), s)
# la cheminée : une queue de renard qui ondule, le bout tout blanc, et la fumée au bout
base = S(-0.62, 0.62, 1) + V(0, 0, -0.35)
A = [base, base + V(-0.10, 0.02, 0.55), base + V(-0.02, 0.05, 1.05), base + V(0.16, 0.05, 1.50), base + V(0.24, 0.04, 1.86)]
RA = [0.20, 0.27, 0.33, 0.27, 0.13]
F = [cone(A[i], A[i + 1], RA[i], RA[i + 1]) for i in range(4)]


def queue_(q):
    d = F[0](q)
    for f in F[1:]:
        d = smin(d, f(q), 0.10)
    return smax(d, -cone(A[4] + V(0, 0, -0.05), A[4] + V(0.02, 0, 0.4), 0.085, 0.10)(q), 0.02)


def ton_queue(P):
    z = P[:, 2] - base[2] + 0.07 * np.sin(np.arctan2(P[:, 1] - A[2][1], P[:, 0] - A[2][0]) * 5)
    return np.where((z > 1.38)[:, None], CREM, ROUX * 0.96)


p.forme(queue_, base - V(0.6, 0.6, 0.3), base + V(0.8, 0.7, 2.2), 0.05, ton_queue, 3200, "uni")
p.tour(base + V(0, 0, 0.30), [(0.30, 0), (0.33, 0.04), (0.33, 0.12), (0.28, 0.16)], PIERRE, 14, mat="pierre")
lanterne(p, (L + 0.42, 0.98, 1.72), (-1, 0))
print("CHEMINEE", np.round(A[4], 2))
p.fin()
p = Piece("PasPli")  # une grande pierre plate, pour le petit sentier
p.forme(lambda q: smax(ellip((0, 0, -0.10), (0.44, 0.36, 0.22))(q) + 0.012 * np.sin(q[..., 0] * 9) * np.sin(q[..., 1] * 8), q[..., 2] - 0.055, 0.05), (-0.6, -0.5, -0.35), (0.6, 0.5, 0.2), 0.05, PIERRE * 1.06, 420, "pierre")
p.fin()

# --- dedans
LX, LY, HM, HF = 3.7, 3.0, 2.35, 4.05  # demi-côtés, hauteur des murs, hauteur du faîte (faîte selon y)
MUR, LAMB, POUTRE = hx("ffedcb"), hx("d99a5b"), BOISF * 1.25
pente = lambda x: HM + (HF - HM) * (1 - abs(x) / LX)

p = Piece("ChezSol", False)
n = 15
for i in range(n):  # de larges lames, coupées en deux longueurs
    y = -LY + (i + 0.5) * 2 * LY / n
    m = (-0.9, 0.7, 0.1, 1.3)[i % 4]
    for a, b in ((-LX, m), (m, LX)):
        p.bloc(((a + b) / 2, y, -0.05), ((b - a) / 2 - 0.006, LY / n - 0.007, 0.05), hx("c98a4e") * J.uniform(0.92, 1.10), 0.010, var=0, mat="bois")
p.fin(40, 0.5)

# le tapis rond : des boudins de laine en spirale, une tête de renard au milieu
p = Piece("ChezTapis", False)
R_ = np.linspace(0, 1.42, 15)
for i in range(14):
    r0, r1 = R_[i], R_[i + 1]
    c = (CREM, ROUX, ROUX, CREM, LAGON, LAGON, CREM, ROUX, ROUX, CREM, MOUT, CREM, LAGONF, LAGONF)[i]
    A_ = np.arange(56) / 56 * 2 * pi
    rangs = [[(0.1 + q * cos(a), -0.35 + q * sin(a), z) for a in A_] for q, z in ((r0, 0.006), (r0 + 0.012, 0.030), ((r0 + r1) / 2, 0.046), (r1 - 0.012, 0.030), (r1, 0.006))]
    bande(p, rangs[::-1], c * (1.0 if i % 2 else 0.96), True, "tissu")
for i in range(40):
    a = i / 40 * 2 * pi
    tige(p, [(0.1 + 1.42 * cos(a), -0.35 + 1.42 * sin(a), 0.02), (0.1 + 1.52 * cos(a + 0.02), -0.35 + 1.52 * sin(a + 0.02), 0.008)], (0.020, 0.012), CREM, 5, "tissu")
p.fin(50, 0)


def mur(p, a, b, haut, trous=(), n=24):
    """un pan d'enduit de a vers b, tourné vers l'intérieur (à gauche de a→b), lambris en bas ; trous : [milieu, z, demi-largeur, demi-hauteur]"""
    a, b = np.array(a, float), np.array(b, float)
    lg = np.linalg.norm(b - a)
    u = (b - a) / lg
    nor = V(-u[1], u[0], 0)
    q = lambda s, z, e=0.0: V(*(a + u * s), z) + nor * e
    X = sorted({round(v, 4) for v in [lg * i / n for i in range(n + 1)] + [t[0] + d * t[2] for t in trous for d in (-1, 1)]})
    X = [x for i, x in enumerate(X) if i == 0 or x - X[i - 1] > 0.02]
    P, F, C, U, idx = [], [], [], [], {}
    for x0, x1 in zip(X, X[1:]):
        h0, h1 = haut(x0), haut(x1)
        Z = sorted({round(0.3 * k, 2) for k in range(14)} | {t[1] + d * t[3] for t in trous if t[0] - t[2] < (x0 + x1) / 2 < t[0] + t[2] for d in (-1, 1)})
        Z = [z for z in Z if z < min(h0, h1) - 0.05] + [None]
        for z0, z1 in zip(Z, Z[1:]):
            zm = z0 + 0.02
            if any(t[0] - t[2] < (x0 + x1) / 2 < t[0] + t[2] and t[1] - t[3] < zm < t[1] + t[3] for t in trous):
                continue
            f = []
            for x, z in ((x0, z0), (x1, z0), (x1, h1 if z1 is None else z1), (x0, h0 if z1 is None else z1)):
                c = (round(x, 3), round(z, 3))
                if c not in idx:
                    idx[c] = len(P)
                    P.append(q(x, z))
                    U.append((z, x))
                    C.append(MUR * (0.95 + 0.05 * min(1, z / 1.5)))
                f.append(idx[c])
            F.append(tuple(f[::-1]))
    p.ajout(P, F, np.clip(np.array(C), 0, 1), 0.0, "enduit", U)
    # lambris : des planches arrondies, une plinthe, une cimaise
    R = rot(0, 0, np.degrees(np.arctan2(u[1], u[0])))
    m = int(lg / 0.26)
    for i in range(m):
        s = (i + 0.5) * lg / m
        if any(abs(s - t[0]) < t[2] + 0.10 and t[1] - t[3] < 0.5 for t in trous):
            continue
        p.bloc(q(s, 0.44, 0.022), (lg / m / 2 - 0.006, 0.022, 0.40), LAMB * J.uniform(0.95, 1.08), 0.010, R, var=0, mat="bois")
    for s0, s1 in _bouts(trous, lg, 0.5):
        p.bloc(q((s0 + s1) / 2, 0.075, 0.045), ((s1 - s0) / 2, 0.030, 0.075), POUTRE, 0.012, R)
        p.bloc(q((s0 + s1) / 2, 0.865, 0.050), ((s1 - s0) / 2, 0.050, 0.030), POUTRE * 1.12, 0.012, R)
    return q, R


def _bouts(trous, lg, z):
    B, d = [], 0.0
    for t in sorted(trous):
        if t[1] - t[3] < z:
            B.append((d, t[0] - t[2] - 0.10))
            d = t[0] + t[2] + 0.10
    return [b for b in B + [(d, lg)] if b[1] - b[0] > 0.05]


def etagere(p, q, R, s, z, l, prof=0.24):
    """une planche épaisse sur deux consoles en volute"""
    p.bloc(q(s, z, prof / 2 + 0.02), (l, prof / 2 + 0.02, 0.028), hx("b87642"), 0.014, R, mat="bois")
    for d in (-0.72, 0.72):
        c = q(s + d * l, z - 0.03, 0.02)
        n_ = R @ V(0, 1, 0)
        tige(p, [c + V(0, 0, -0.24), c + n_ * 0.07 + V(0, 0, -0.20), c + n_ * 0.15 + V(0, 0, -0.07), c + n_ * 0.21], (0.026, 0.030, 0.026, 0.020), POUTRE, 8, "bois")


def cadre_fenetre(p, q, R, s, z, l, h):
    """une fenêtre vue de l'intérieur : dormant, croisée, appui, deux rideaux ; la vitre est dans ChezVitres"""
    for d in (-1, 1):
        p.bloc(q(s + d * (l + 0.03), z, 0.02), (0.050, 0.065, h + 0.07), POUTRE, 0.016, R)
    p.bloc(q(s, z + h + 0.03, 0.02), (l + 0.10, 0.070, 0.050), POUTRE * 1.1, 0.016, R)
    p.bloc(q(s, z - h - 0.03, 0.09), (l + 0.15, 0.130, 0.036), hx("b87642"), 0.014, R, mat="bois")
    p.bloc(q(s, z, 0.0), (0.020, 0.022, h), POUTRE * 1.15, 0.006, R)
    p.bloc(q(s, z + 0.04, 0.0), (l, 0.020, 0.020), POUTRE * 1.15, 0.006, R)
    tige(p, [q(s - l - 0.24, z + h + 0.16, 0.12), q(s + l + 0.24, z + h + 0.16, 0.12)], 0.020, LAITON, 8, "fer")
    for d in (-1, 1):
        p.tour(q(s + d * (l + 0.26), z + h + 0.16, 0.12), [(0, -0.035), (0.036, 0), (0, 0.035)], LAITON, 9, mat="fer")
        P, C = [], []
        for j in range(11):  # un rideau retenu par une embrasse
            t = j / 10
            pince = 1 - 0.42 * np.exp(-(((t - 0.62) / 0.16) ** 2)) - 0.10 * t
            for k in range(13):
                w = k / 12
                x = s + d * (l + 0.20 - 0.36 * pince * w)
                P.append(q(x, z + h + 0.15 - (2 * h + 0.22) * t, 0.12 + 0.028 * sin(w * 19)))
                C.append(LAGON * (1.02 + 0.09 * sin(w * 19)) if t < 0.92 else CREM)
        deux_faces(p, P, [(j * 13 + k, j * 13 + k + 1, j * 13 + k + 14, j * 13 + k + 13) for j in range(10) for k in range(12)], np.clip(np.array(C), 0, 1), "tissu", 0.88)
        corde(p, rond(q(s + d * (l + 0.11), z + h + 0.15 - (2 * h + 0.22) * 0.62, 0.12), 0.10, 12), 0.018, MOUT, 5)


VITRES = []  # [q, s, z, l, h] : peintes à part, le jeu leur donne la couleur du ciel
# le mur du nord : deux étagères à souvenirs à gauche, le lit à droite, une lucarne ronde au pignon
p = Piece("ChezMurN")
q, R = mur(p, (LX, LY), (-LX, LY), lambda s: pente(LX - s), ((LX, 2.95, 0.40, 0.40),))
qN = q
VITRES.append((q, LX, 2.95, 0.40, 0.40))
for e, rr, c in ((0.45, 0.080, POUTRE * 1.05), (0.385, 0.036, POUTRE * 1.35)):
    tige(p, [q(LX + e * cos(a), 2.95 + e * sin(a), 0.02) for a in np.linspace(0, 2 * pi, 41)], rr, c, 10, "bois")
# les coins du carré, derrière l'anneau de bois
p.bloc(q(LX, 2.95, 0.0), (0.018, 0.020, 0.40), POUTRE * 1.15, 0.006, R)
p.bloc(q(LX, 2.95, 0.0), (0.40, 0.020, 0.018), POUTRE * 1.15, 0.006, R)
for sx in (-1, 1):
    for sz in (-1, 1):
        P = [q(LX + sx * 0.42, 2.95 + sz * 0.42, 0.012)] + [q(LX + sx * 0.40 * cos(t), 2.95 + sz * 0.40 * sin(t), 0.012) for t in np.linspace(0, pi / 2, 8)]
        F_ = [(0, k, k + 1) for k in range(1, 8)]
        p.ajout(P, F_ if sx * sz < 0 else [f[::-1] for f in F_], MUR, 0, "enduit")
for z in (1.28, 1.86):
    etagere(p, q, R, 5.10, z, 1.55)
p.bloc(q(LX, HM + 0.02, 0.06), (LX, 0.075, 0.075), POUTRE, 0.022, R)
for s in (0.07, 2 * LX - 0.07):
    p.bloc(q(s, HM / 2, 0.06), (0.085, 0.075, HM / 2), POUTRE, 0.020, R)
p.bloc(q(LX, 3.70, 0.06), (0.075, 0.07, 0.30), POUTRE, 0.02, R)
p.fin()

# le lit-enveloppe : la couverture est une lettre, son rabat se replie, un cachet la ferme
p = Piece("ChezLit")
bx, by = 2.62, 1.72  # centre ; tête au nord
for s in (-1, 1):
    p.bloc((bx + s * 0.74, by, 0.30), (0.055, 1.16, 0.11), hx("b87642"), 0.025, mat="bois")
    for y, h in ((1.18, 0.62), (-1.16, 0.40)):
        p.tour((bx + s * 0.74, by + y, 0), [(0.075, 0), (0.085, 0.05), (0.070, 0.10), (0.075, h), (0.050, h + 0.04), (0.095, h + 0.12), (0.080, h + 0.20), (0, h + 0.24)], hx("b87642"), 14, mat="bois")
p.bloc((bx, by, 0.24), (0.72, 1.14, 0.05), BOIS, 0.01)
for y, h, r in ((1.18, 0.52, 0.34), (-1.16, 0.32, 0.16)):  # chevets bombés
    m = 9
    for i in range(m):
        x = -0.66 + (i + 0.5) * 1.32 / m
        hh = h + r * (1 - (x / 0.72) ** 2)
        p.bloc((bx + x, by + y, 0.22 + hh / 2), (0.66 / m - 0.004, 0.032, hh / 2), hx("c98a4e") * J.uniform(0.95, 1.08), 0.014, var=0, mat="bois")
p.forme(boite((bx, by, 0.42), (0.68, 1.12, 0.15), 0.10), (bx - 0.8, by - 1.3, 0.2), (bx + 0.8, by + 1.3, 0.65), 0.06, CREM, 900, "tissu")


def drap(q_):
    b = boite((bx, by - 0.23, 0.50), (0.79, 0.85, 0.165), 0.13)(q_)
    x, y = (q_[..., 0] - bx) / 0.79, (q_[..., 1] - by + 0.28) / 0.92
    return b - 0.035 * np.cos(x * 2.4) * np.cos(y * 1.6) + 0.010 * np.sin(q_[..., 0] * 7 + q_[..., 1] * 3)


def ton_drap(P):
    x, y = (P[:, 0] - bx) / 0.79, (P[:, 1] - by + 0.28) / 0.92
    bord_ = np.maximum(np.abs(x), np.abs(y)) > 0.80
    raie = (np.floor((np.where(np.abs(x) > np.abs(y), P[:, 1], P[:, 0]) + 20) / 0.17) % 3).astype(int)
    C = np.where((raie == 0)[:, None], CORAIL, np.where((raie == 1)[:, None], CREM, LAGONF))
    pli = np.abs(y - (0.80 - 0.95 * (1 - np.abs(x)))) < 0.035  # le V du rabat
    fond = np.where((y > 0.80 - 0.95 * (1 - np.abs(x)))[:, None], CREM * 0.985, CREM * 0.94)
    return np.clip(CREM * (0.985 - 0.03 * bord_[:, None]), 0, 1)


p.forme(drap, (bx - 1.0, by - 1.45, 0.25), (bx + 1.0, by + 0.85, 0.85), 0.028, ton_drap, 15000, "tissu")
haut_ = lambda x, y: 0.665 + 0.035 * cos((x - bx) / 0.79 * 2.4) * cos((y - by + 0.28) / 0.92 * 1.6)
for s in (-1, 1):  # le liseré par avion : le long des deux flancs et au pied
    for i in range(14):
        y = by - 1.00 + i * 0.118
        p.bloc((bx + s * 0.800, y, 0.50), (0.016, 0.052, 0.085), (CORAIL, CREM, LAGONF, CREM)[i % 4], 0.012, rot(0, 0, 0), var=0, mat="tissu")
    for j in range(1):
        P_ = [(bx + s * x, y, haut_(bx + s * x, y) + 0.004) for x, y in zip(np.linspace(0.68, 0.02, 14), np.linspace(by + 0.50, by - 0.38, 14))]
        tige(p, P_, 0.014, hx("d9a566"), 6, "tissu")
p.tour((bx, by - 0.42, 0.690), [(0.15, 0), (0.165, 0.02), (0.13, 0.045), (0.11, 0.035), (0, 0.035)], CORAIL, 20, mat="uni")
p.forme(lambda z_: smin(ellip((bx, by + 0.80, 0.64), (0.52, 0.26, 0.15))(z_), boite((bx, by + 0.80, 0.62), (0.50, 0.22, 0.09), 0.08)(z_), 0.08), (bx - 0.7, by + 0.45, 0.4), (bx + 0.7, by + 1.15, 0.9), 0.04, hx("fffaf0"), 1100, "tissu")
p.fin()

# le mur de l'est : la fenêtre au-dessus du bureau, le tableau aux petits mots
p = Piece("ChezMurE")
q, R = mur(p, (LX, -LY), (LX, LY), lambda s: HM, ((2.05, 1.58, 0.52, 0.46),))
VITRES.append((q, 2.05, 1.58, 0.52, 0.46))
cadre_fenetre(p, q, R, 2.05, 1.58, 0.52, 0.46)
p.bloc(q(LY, HM + 0.02, 0.05), (LY, 0.075, 0.075), POUTRE, 0.022, R)
p.bloc(q(4.55, 1.62, 0.03), (0.92, 0.022, 0.50), hx("d9a566"), 0.010, R, mat="paille")  # le liège
for z in (-1, 1):
    p.bloc(q(4.55, 1.62 + z * 0.53, 0.045), (0.99, 0.040, 0.042), LAGONF, 0.014, R, mat="bois")
for s in (-1, 1):
    p.bloc(q(4.55 + s * 0.95, 1.62, 0.045), (0.042, 0.040, 0.55), LAGONF, 0.014, R, mat="bois")
p.fin()

p = Piece("ChezBureau")  # plateau épais, deux tréteaux tournés, un casier à lettres, une lampe, l'encrier
ex, ey = LX - 0.44, -0.95
p.bloc((ex, ey, 0.80), (0.42, 0.98, 0.036), hx("c98a4e"), 0.016, mat="bois")
p.bloc((ex, ey, 0.72), (0.34, 0.88, 0.055), hx("b87642"), 0.012, mat="bois")
p.bloc((ex - 0.35, ey, 0.72), (0.012, 0.30, 0.040), hx("d99a5b"), 0.008, mat="bois")
p.tour((ex - 0.365, ey, 0.72), [(0.022, 0), (0.030, 0.012), (0, 0.03)], LAITON, 9, rot(0, -90, 0), mat="fer")
for sx in (-1, 1):
    for sy in (-1, 1):
        p.tour((ex + sx * 0.30, ey + sy * 0.82, 0), [(0.035, 0), (0.050, 0.04), (0.036, 0.10), (0.052, 0.34), (0.040, 0.56), (0.055, 0.70)], hx("b87642"), 12, mat="bois")
for i in range(4):  # quatre cases, chacune son courrier
    y = ey + 0.42 + i * 0.145
    p.bloc((ex + 0.22, y, 0.975), (0.15, 0.007, 0.140), hx("b87642"), 0.004, mat="bois")
    if i < 3:
        for k in range(3):
            p.bloc((ex + 0.20, y + 0.035 + k * 0.034, 0.955 + 0.012 * ((i + k) % 3)), (0.12, 0.007, 0.100), (CREM, ROSE, CIEL, hx("fff3c4"))[(i + k) % 4], 0.003, rot(J.uniform(-5, 5), 0, 0), mat="uni")
for z in (0.838, 1.118):
    p.bloc((ex + 0.22, ey + 0.637, z), (0.165, 0.235, 0.009), hx("c98a4e"), 0.004, mat="bois")
p.tour((ex + 0.05, ey - 0.62, 0.836), [(0.085, 0), (0.095, 0.02), (0.030, 0.045), (0.024, 0.20), (0.05, 0.23)], LAITON, 14, mat="fer")
p.tour((ex + 0.05, ey - 0.62, 1.03), [(0.15, 0), (0.155, 0.02), (0.075, 0.18), (0.055, 0.19)], LAGON, 18, mat="uni")
p.tour((ex + 0.05, ey - 0.62, 1.035), [(0.05, -0.02), (0.06, 0.03), (0.03, 0.09)], VERRE, 10, mat="lampe")
p.feux.append(V(ex - 0.05, ey - 0.62, 1.10))
p.tour((ex - 0.12, ey - 0.28, 0.836), [(0.045, 0), (0.055, 0.02), (0.050, 0.065), (0.026, 0.075), (0.030, 0.095)], NUIT, 12, mat="fer")
tige(p, [(ex - 0.12, ey - 0.28, 0.90), (ex - 0.08, ey - 0.30, 1.05), (ex - 0.02, ey - 0.33, 1.17)], (0.006, 0.016, 0.004), ROUX, 6, "tissu")
p.bloc((ex - 0.10, ey + 0.06, 0.840), (0.13, 0.17, 0.004), CREM, 0.002, rot(0, 0, 12), mat="uni")
for k in range(4):
    p.bloc((ex - 0.18 + k * 0.045, ey + 0.05, 0.8455), (0.006, 0.105, 0.001), hx("8d7a9a"), 0, rot(0, 0, 12), mat="uni")
# le tabouret rond
sx_, sy_ = ex - 0.86, ey + 0.1
p.tour((sx_, sy_, 0.44), [(0.20, 0), (0.235, 0.02), (0.235, 0.06), (0.20, 0.10), (0, 0.115)], [BOIS, BOIS, CORAIL, CORAIL, CORAIL * 1.08], 20, mat="uni")
for i in range(3):
    a = i * 2.094 + 0.5
    tige(p, [(sx_ + 0.12 * cos(a), sy_ + 0.12 * sin(a), 0.45), (sx_ + 0.21 * cos(a), sy_ + 0.21 * sin(a), 0.0)], (0.030, 0.024), hx("b87642"), 8, "bois")
p.fin()

# le mur de l'ouest : la cheminée de pierre, son manteau, le bois en réserve
p = Piece("ChezMurO")
q, R = mur(p, (-LX, LY), (-LX, -LY), lambda s: HM, ((LY, 0.5, 0.78, 0.62),))
p.bloc(q(LY, HM + 0.02, 0.05), (LY, 0.075, 0.075), POUTRE, 0.022, R)
fx = -LX
p.bloc((fx - 0.28, 0, 0.75), (0.04, 0.80, 0.80), hx("6a4a50"), 0, mat="uni")  # le fond noirci
for s in (-1, 1):
    p.bloc((fx - 0.05, s * 0.66, 0.60), (0.26, 0.04, 0.62), hx("7a5a5e"), 0, mat="uni")
    for k in range(4):
        d = 0.235 if k % 2 else 0.20
        p.bloc((fx + 0.17, s * 0.74, 0.14 + 0.27 * k), (0.24, d, 0.128), PIERRE * J.uniform(0.96, 1.08), 0.040, var=0)
for i in range(9):  # l'arc
    a = (i + 0.5) / 9 * pi
    c_ = i == 4
    p.bloc((fx + 0.17 + 0.03 * c_, 0.67 * cos(a), 0.86 + 0.40 * sin(a)), (0.24, 0.115, 0.135 + 0.03 * c_), PIERRE * (1.10 if c_ else 1.0 - 0.05 * (i % 2)), 0.035, rot(90 - np.degrees(a) * 0.9 - 9, 0, 0), var=0)
p.bloc((fx + 0.06, 0, 1.36), (0.10, 0.92, 0.12), PIERRE * 0.94, 0.02, var=0)
p.bloc((fx + 0.20, 0, 1.52), (0.29, 1.12, 0.050), hx("b87642"), 0.022, mat="bois")
for i in range(5):  # la hotte, en pierres qui se resserrent
    w = 0.80 - 0.10 * i
    p.bloc((fx + 0.09, 0, 1.66 + 0.19 * i), (0.10 + 0.0 * i, w, 0.092), PIERRE * J.uniform(0.95, 1.07), 0.030, var=0)
p.bloc((fx + 0.36, 0, 0.035), (0.46, 0.96, 0.050), PIERRE * 1.04, 0.030, var=0)
for y, a in ((-0.16, 12), (0.16, -10), (0.0, 80)):  # les bûches
    p.tour((fx + 0.12, y, 0.15 + (0.10 if a == 80 else 0)), [(0.060, -0.26), (0.072, -0.24), (0.072, 0.24), (0.060, 0.26)], [hx("e0b076"), BOISF, BOISF, hx("e0b076")], 9, rot(90, 0, a))
for i in range(9):  # la réserve
    p.tour((fx + 0.30, 1.42 + 0.17 * (i % 3) + 0.085 * (i // 3 % 2), 0.10 + 0.145 * (i // 3)), [(0.070, -0.22), (0.080, -0.20), (0.080, 0.20), (0.070, 0.22)], [hx("e8bd86"), BOIS, BOIS, hx("e8bd86")], 9, rot(0, 90, 0))
p.fin()

p = Piece("ChezFauteuil")  # un gros fauteuil rond, une couverture sur le bras, devant le feu
f_ = lambda q_: smin(smin(smin(boite((0, 0, 0.27), (0.42, 0.40, 0.15), 0.10)(q_), boite((0, -0.36, 0.60), (0.42, 0.13, 0.42), 0.13)(q_), 0.07), boite((-0.42, 0.0, 0.42), (0.12, 0.40, 0.24), 0.12)(q_), 0.05), boite((0.42, 0.0, 0.42), (0.12, 0.40, 0.24), 0.12)(q_), 0.05)
p.forme(f_, (-0.7, -0.65, 0.0), (0.7, 0.55, 1.2), 0.045, lambda P: np.clip(LAGON * (0.90 + 0.12 * np.clip(P[:, 2:], 0, 1)), 0, 1), 4200, "tissu")
p.forme(boite((0, 0.06, 0.44), (0.31, 0.33, 0.085), 0.08), (-0.5, -0.4, 0.25), (0.5, 0.5, 0.65), 0.04, MOUT, 900, "tissu")
for sx in (-1, 1):
    for sy in (-1, 1):
        p.tour((sx * 0.36, sy * 0.32, 0), [(0.035, 0), (0.055, 0.05), (0.045, 0.14)], hx("b87642"), 10, mat="bois")
P, C = [], []
plaid = lambda t, k: (-0.42 - 0.158 * cos(pi * t) * 1.05, -0.14 + 0.05 * k, 0.45 + 0.258 * sin(pi * t) - 0.14 * max(0, abs(t - 0.5) * 2 - 0.7))
F = []
for j in range(12):
    for k in range(8):
        n = len(P)
        P += [plaid(j / 12, k), plaid((j + 1) / 12, k), plaid((j + 1) / 12, k + 1), plaid(j / 12, k + 1)]
        C += [((CORAIL, CREM), (MOUT, CORAIL))[j // 2 % 2][k // 2 % 2]] * 4
        F.append((n, n + 1, n + 2, n + 3))
deux_faces(p, P, F, np.array(C), "tissu", 0.9)
p.fin()

# le mur du sud : la porte, sa patère, l'armoire
p = Piece("ChezMurS")
q, R = mur(p, (-LX, -LY), (LX, -LY), lambda s: pente(s - LX), ((LX, 0.70, 0.52, 0.72),))
l, hz = 0.50, 0.96
T = np.linspace(0, pi, 15)
for i in range(5):  # le dos de la porte, en planches cintrées
    x0, x1 = -l + 0.2 * i + 0.005, -l + 0.2 * (i + 1) - 0.005
    hh = hz + np.sqrt(max(0.0, (l * 0.97) ** 2 - ((x0 + x1) / 2) ** 2)) * 0.96
    p.bloc(q(LX + (x0 + x1) / 2, hh / 2, -0.02), (0.095, 0.030, hh / 2), LAGON * J.uniform(0.93, 1.06), 0.012, R, var=0, mat="bois")
for z in (0.32, 0.98):
    p.bloc(q(LX, z, 0.025), (0.44, 0.018, 0.055), LAGONF, 0.010, R, mat="bois")
p.tour(q(LX + 0.36, 0.68, 0.03), [(0.018, 0), (0.022, 0.03), (0.042, 0.05), (0.036, 0.085), (0, 0.095)], LAITON, 12, R @ rot(-90, 0, 0), mat="fer")
for s in (-1, 1):
    p.bloc(q(LX + s * (l + 0.055), hz / 2, 0.03), (0.075, 0.060, hz / 2), POUTRE, 0.018, R)
for i in range(9):
    a = (i + 0.5) / 9 * pi
    p.bloc(q(LX + (l + 0.055) * cos(a), hz + (l + 0.055) * sin(a), 0.03), (0.105, 0.060, 0.075), POUTRE * (1.0 + 0.06 * (i % 2)), 0.018, R @ rot(0, 90 - np.degrees(a), 0))
P = [q(LX + sx * 0.54, 1.425, -0.05) for sx in (-1, 1)]
p.ajout([q(LX - 0.54, hz - 0.02, -0.06), q(LX + 0.54, hz - 0.02, -0.06), q(LX + 0.54, 1.50, -0.06), q(LX - 0.54, 1.50, -0.06)], [(3, 2, 1, 0)], MUR * 0.97, 0, "enduit")
p.bloc(q(LX, HM + 0.02, 0.06), (LX, 0.075, 0.075), POUTRE, 0.022, R)
for s in (0.07, 2 * LX - 0.07):
    p.bloc(q(s, HM / 2, 0.06), (0.085, 0.075, HM / 2), POUTRE, 0.020, R)
p.bloc(q(LX, 3.2, 0.06), (0.075, 0.07, 0.80), POUTRE, 0.02, R)
# la patère, la sacoche de rechange et l'écharpe
p.bloc(q(1.95, 1.50, 0.03), (0.52, 0.030, 0.065), hx("b87642"), 0.014, R, mat="bois")
for k in range(4):
    p.tour(q(1.55 + 0.27 * k, 1.50, 0.05), [(0.016, 0), (0.018, 0.07), (0.034, 0.085), (0, 0.11)], LAITON, 9, R @ rot(-78, 0, 0), mat="fer")
b = q(1.82, 1.02, 0.12)
p.forme(boite(b, (0.19, 0.075, 0.15), 0.06), b - 0.35, b + 0.35, 0.036, hx("b5633a"), 700, "tissu")
p.forme(boite(b + V(0, 0.045, 0.05), (0.20, 0.055, 0.10), 0.05), b - 0.35, b + 0.35, 0.036, hx("d07a45"), 600, "tissu")
p.tour(b + V(0, 0.095, -0.03), [(0.030, 0), (0.034, 0.01), (0, 0.022)], MOUT, 10, rot(-90, 0, 0), mat="fer")
for s in (-1, 1):
    tige(p, [b + V(s * 0.17, 0.0, 0.12), b + V(s * 0.07, -0.01, 0.34), q(1.82, 1.53, 0.12)], 0.016, hx("8a4a2e"), 6, "tissu")
P, C = [], []
for j in range(15):
    for k in range(5):
        P.append(q(2.34 + 0.055 * (k - 2), 1.52 - 0.062 * j, 0.10 + 0.02 * sin(k * 2 + j * 0.4)))
        C.append((CORAIL, CREM)[j // 2 % 2])
deux_faces(p, P, [(j * 5 + k, j * 5 + k + 1, j * 5 + k + 6, j * 5 + k + 5) for j in range(14) for k in range(4)], np.array(C), "tissu", 0.9)
p.fin()

p = Piece("ChezArmoire")  # une armoire ventrue, deux cœurs découpés, un carton à chapeau dessus
ax, ay = 2.55, -LY + 0.36
p.forme(boite((ax, ay, 1.02), (0.70, 0.32, 0.90), 0.09), (ax - 0.9, ay - 0.5, 0), (ax + 0.9, ay + 0.5, 2.1), 0.07, hx("c98a4e"), 1600, "bois")
for s in (-1, 1):
    p.bloc((ax + s * 0.335, ay + 0.325, 1.03), (0.305, 0.028, 0.77), ROUX * 1.02, 0.030, mat="bois")
    p.bloc((ax + s * 0.335, ay + 0.350, 0.70), (0.225, 0.014, 0.34), hx("ffd9a8"), 0.020, mat="bois")
    p.bloc((ax + s * 0.335, ay + 0.350, 1.42), (0.225, 0.014, 0.26), hx("ffd9a8"), 0.020, mat="bois")
    for d in (-1, 1):  # le cœur
        p.tour((ax + s * 0.335 + d * 0.052, ay + 0.360, 1.46), [(0.066, 0), (0.060, 0.014), (0, 0.018)], CORAIL, 12, rot(-90, 0, 0), mat="uni")
    p.bloc((ax + s * 0.335, ay + 0.366, 1.418), (0.068, 0.008, 0.068), CORAIL, 0.012, rot(0, 45, 0), mat="uni")
    p.tour((ax + s * 0.065, ay + 0.355, 1.02), [(0.014, 0), (0.018, 0.02), (0.034, 0.035), (0, 0.065)], LAITON, 10, rot(-90, 0, 0), mat="fer")
    for y in (-1, 1):
        p.tour((ax + s * 0.58, ay + y * 0.22, 0), [(0.06, 0), (0.085, 0.05), (0.06, 0.13)], hx("b87642"), 12, mat="bois")
p.bloc((ax, ay, 1.95), (0.78, 0.38, 0.045), hx("b87642"), 0.030, mat="bois")
p.tour((ax - 0.25, ay, 1.99), [(0.24, 0), (0.245, 0.22), (0.265, 0.225), (0.265, 0.29), (0.24, 0.30), (0, 0.305)], [ROSE, ROSE, CREM, CREM, CREM, CREM], 22, mat="uni")
corde(p, rond((ax - 0.25, ay, 2.10), 0.250, 24), 0.018, CORAIL, 5)
p.fin()

# le dessous du toit, vu seulement d'en bas, et ses chevrons
p = Piece("ChezToit", False)
for s in (-1, 1):
    n = 9
    for i in range(n):
        t0, t1 = i / n, (i + 1) / n
        x0, x1 = s * LX * (1 - t0), s * LX * (1 - t1)
        z0, z1 = pente(x0), pente(x1)
        P = [(x0, -LY, z0), (x0, LY, z0), (x1, LY, z1 - 0.012), (x1, -LY, z1 - 0.012)]
        p.ajout(P, [(0, 1, 2, 3) if s < 0 else (3, 2, 1, 0)], hx("e0a86a") * J.uniform(0.94, 1.06), 0, "bois", [(v[1], v[0]) for v in P])
    for y in np.linspace(-LY + 0.5, LY - 0.5, 5):
        a = np.degrees(np.arctan2(HF - HM, LX))
        p.bloc((s * LX / 2, y, (HM + HF) / 2 - 0.09), (np.hypot(LX, HF - HM) / 2, 0.055, 0.075), POUTRE, 0.018, rot(0, s * a, 0))
p.bloc((0, 0, HF - 0.12), (0.10, LY, 0.10), POUTRE * 1.1, 0.024)
HL = HF - 0.42  # la lanterne pend au faîte, au-dessus des têtes et de la caméra
corde(p, [(0, 0.2, HF - 0.18), (0, 0.2, HL - 0.30)], 0.018)
p.tour((0, 0.2, HL - 0.62), [(0.03, 0), (0.14, 0.03), (0.17, 0.14), (0.14, 0.26), (0.05, 0.30)], hx("ffb347"), 18, mat="lampe")
for z in (HL - 0.61, HL - 0.34):
    p.tour((0, 0.2, z), [(0.085, 0), (0.100, 0.012), (0.085, 0.028)], BOISF, 16, mat="uni")
p.feux.append(V(0, 0.2, HL - 0.5))
p.fin(40, 0)

# les vitres, côté dehors : un peu de ciel, des collines, un nuage ; le jeu leur donne l'heure
p = Piece("ChezVitres", False)
for q, s, z, l, h in VITRES:
    P, C, F = [], [], []
    n, m = 24, 24
    for i in range(n + 1):
        for j in range(m + 1):
            u, v = i / n, j / m
            P.append(q(s + (u * 2 - 1) * l, z + (v * 2 - 1) * h, -0.05))
            c = hx("9fdcf7") + (hx("dff4ff") - hx("9fdcf7")) * (1 - v)
            if (u * 1.7 % 1.0 - 0.5) ** 2 * 9 + ((v - 0.72) * 9) ** 2 < 0.8:
                c = hx("ffffff")
            if v < 0.34 + 0.10 * sin(u * 7 + z):
                c = hx("8fd05a")
            if v < 0.18 + 0.08 * sin(u * 9 + 2):
                c = hx("5fae4a")
            C.append(c)
    for i in range(n):
        for j in range(m):
            k = i * (m + 1) + j
            F.append((k, k + 1, k + m + 2, k + m + 1))
    p.ajout(P, F, np.array(C), 0, "uni")
p.fin(40, 0)

# le coussin du mouton, tout près du feu
p = Piece("ChezPanier")
for k in range(3):
    tige(p, rond((0, 0, 0.07 + 0.075 * k), 0.50 + 0.03 * k, 28), 0.055, hx("cf9550") * (1 + 0.07 * (k % 2)), 7, "paille")
p.forme(ellip((0, 0, 0.09), (0.49, 0.49, 0.12)), (-0.7, -0.7, -0.1), (0.7, 0.7, 0.3), 0.05, hx("fff3f6"), 700, "tissu")
p.fin()

# --- les petits objets
for k, (fond, trait_) in enumerate(((CREM, CORAIL), (hx("ffe3ec"), LAGONF), (hx("dff3fb"), ROUXF), (hx("fff0bd"), hx("6f9a3f")))):
    p = Piece("CarteMot%d" % k, False)  # un petit mot épinglé ; plaqué contre y=0, tourné vers -y
    p.bloc((0, -0.006, 0), (0.105, 0.004, 0.135), fond, 0.003, mat="uni")
    for i in range(4):
        p.bloc((-0.012 * (i == 3) * 2, -0.0115, 0.055 - 0.036 * i), (0.072 - 0.026 * (i == 3), 0.001, 0.0065), hx("8d7a9a"), 0, mat="uni")
    p.tour((0, -0.012, 0.112), [(0.020, 0), (0.022, 0.010), (0.010, 0.026), (0, 0.028)], trait_, 10, rot(90, 0, 0), mat="uni")
    p.tour((0.062, -0.0115, -0.095), [(0.022, 0), (0.018, 0.004), (0, 0.005)], trait_, 9, rot(90, 0, 0), mat="uni")
    p.fin(40, 0)
p = Piece("DessinPuce", False)  # un dessin d'enfant : un renard, une souris, un soleil
p.bloc((0, -0.008, 0), (0.30, 0.006, 0.22), hx("fffaf0"), 0.004, rot(0, 2, 0), mat="uni")
y_ = -0.0165
trace = lambda P, c, r=0.007: tige(p, [(x, y_, z) for x, z in P], r, c, 5, "uni")
trace([(-0.16 + 0.075 * cos(a), -0.02 + 0.065 * sin(a)) for a in np.linspace(0, 2 * pi, 17)], ROUXF, 0.010)
trace([(-0.23, 0.01), (-0.225, 0.10), (-0.18, 0.05)], ROUXF, 0.010)
trace([(-0.09, 0.01), (-0.095, 0.10), (-0.14, 0.05)], ROUXF, 0.010)
trace([(-0.16, -0.085), (-0.16, -0.16)], LAGONF, 0.014)
trace([(-0.15, -0.12), (-0.07, -0.15), (-0.04, -0.09)], ROUXF, 0.012)
for x in (-0.185, -0.135):
    p.tour((x, y_, -0.01), [(0.010, 0), (0, 0.006)], NUIT, 7, rot(90, 0, 0), mat="uni")
trace([(0.09 + 0.045 * cos(a), -0.06 + 0.040 * sin(a)) for a in np.linspace(0, 2 * pi, 15)], hx("8a7fa8"))
for s in (-1, 1):
    trace([(0.09 + s * 0.045 + 0.026 * cos(a), -0.01 + 0.026 * sin(a)) for a in np.linspace(0, 2 * pi, 11)], hx("8a7fa8"))
trace([(0.09, -0.10), (0.09, -0.16)], ROSE, 0.012)
trace([(0.22 + 0.035 * cos(a), 0.14 + 0.035 * sin(a)) for a in np.linspace(0, 2 * pi, 13)], MOUT, 0.010)
for i in range(7):
    a = i * 0.9
    trace([(0.22 + 0.050 * cos(a), 0.14 + 0.050 * sin(a)), (0.22 + 0.075 * cos(a), 0.14 + 0.075 * sin(a))], MOUT)
trace([(-0.27, -0.17), (-0.1, -0.175), (0.1, -0.168), (0.27, -0.175)], hx("7fc24a"), 0.010)
for s in (-1, 1):
    p.bloc((s * 0.26, -0.018, 0.19), (0.045, 0.003, 0.016), MOUT, 0.002, rot(0, s * 40, 0), mat="uni")
p.fin(40, 0)
p = Piece("CadreLettre", False)  # la première lettre rattrapée, sous verre
p.bloc((0, -0.012, 0), (0.20, 0.012, 0.15), hx("fff6e2"), 0.004, mat="uni")
for s in (-1, 1):
    p.bloc((0, -0.022, s * 0.155), (0.225, 0.022, 0.024), MOUT, 0.010, mat="bois")
    p.bloc((s * 0.205, -0.022, 0), (0.024, 0.022, 0.175), MOUT, 0.010, mat="bois")
    p.bloc((s * 0.062, -0.026, 0.035), (0.080, 0.003, 0.006), hx("c9925a"), 0, rot(0, s * 34, 0), mat="uni")
p.bloc((0, -0.0255, -0.005), (0.130, 0.0025, 0.085), CREM * 0.96, 0.002, mat="uni")
p.tour((0, -0.028, 0.0), [(0.026, 0), (0.020, 0.008), (0, 0.009)], CORAIL, 12, rot(90, 0, 0), mat="uni")
p.fin(40, 0)
p = Piece("Reveil", False)
p.tour((0, 0.05, 0.13), [(0.10, 0), (0.115, 0.02), (0.115, 0.08), (0.10, 0.10)], CORAIL, 20, rot(90, 0, 0), mat="uni")
p.tour((0, -0.052, 0.13), [(0.088, 0), (0, 0.004)], CREM, 20, rot(90, 0, 0), mat="uni")
p.bloc((0.0, -0.060, 0.160), (0.006, 0.003, 0.034), NUIT, 0, mat="uni")
p.bloc((0.022, -0.060, 0.130), (0.026, 0.003, 0.006), NUIT, 0, mat="uni")
for s in (-1, 1):
    p.tour((s * 0.065, 0, 0.225), [(0.052, 0), (0.045, 0.025), (0, 0.042)], LAITON, 12, rot(0, s * 28, 0), mat="fer")
    tige(p, [(s * 0.06, 0, 0.05), (s * 0.10, 0, 0.0)], 0.014, LAITON, 7, "fer")
p.fin(40, 0)


# --- la pêche : ce qui mord à Édredon. Chaque prise est tenue par le haut, le museau vers le ciel
def poisson(nom, corps, ton, yeux, nag, larg=1.0):
    p = Piece(nom, False)
    p.forme(corps, (-0.4, -0.4, -0.75), (0.4, 0.4, 0.12), 0.030, ton, 1500, "uni")
    for s in (-1, 1):
        a = V(s * yeux[0], yeux[1], yeux[2])
        p.tour(a, [(0.0, -0.03), (0.036, 0), (0.030, 0.016), (0, 0.024)], hx("ffffff"), 12, rot(0, 90 * s, 0), mat="uni")
        p.tour(a + V(s * 0.018, -0.006, 0), [(0.020, 0), (0.016, 0.008), (0, 0.012)], NUIT, 10, rot(0, 90 * s, 0), mat="uni")
    for P in nag:
        c = P[0]
        deux_faces(p, P[1:], [(0, i, i + 1) for i in range(1, len(P) - 2)], c, "uni", 0.9)
    p.fin(50, 0)


poisson(
    "PoissonEcharpe",
    lambda q_: smin(ellip((0, 0, -0.25), (0.10, 0.135, 0.25))(q_), ellip((0, 0, -0.46), (0.05, 0.06, 0.13))(q_), 0.06),
    lambda P: np.clip(np.where((np.abs(P[:, 2] + 0.17) < 0.045)[:, None], np.where((np.floor(P[:, 1] / 0.05) % 2 > 0)[:, None], CORAIL, CREM), np.where((P[:, 1] < -0.05)[:, None], CREM, hx("5cb8e6"))), 0, 1),
    (0.066, -0.055, -0.105),
    [[hx("3f93c9"), (0, 0, -0.53), (0, 0.17, -0.68), (0, 0.05, -0.62), (0, -0.05, -0.62), (0, -0.17, -0.68)], [hx("3f93c9"), (0, 0.11, -0.18), (0, 0.24, -0.28), (0, 0.21, -0.36), (0, 0.10, -0.34)]],
)
poisson(
    "PoissonLune",
    lambda q_: smax(ellip((0, 0, -0.27), (0.085, 0.27, 0.27))(q_), -ellip((0, 0.17, -0.21), (0.3, 0.20, 0.20))(q_), 0.04),
    lambda P: np.clip(hx("ffe38a") * (0.92 + 0.35 * np.clip(-P[:, 1:2], 0, 0.3)), 0, 1),
    (0.070, -0.13, -0.20),
    [[hx("ffb84a"), (0, 0.02, -0.53), (0, 0.12, -0.70), (0, 0.0, -0.64), (0, -0.12, -0.70)]],
)
poisson(
    "PoissonOreiller",
    lambda q_: boite((0, 0, -0.26), (0.095, 0.20, 0.20), 0.09)(q_) - 0.030 * np.cos(q_[..., 1] * 6) * np.cos((q_[..., 2] + 0.26) * 6),
    lambda P: np.clip(np.where((np.floor((P[:, 1] + 5) / 0.075) % 2 > 0)[:, None], hx("fff6fa"), hx("ffc2d6")), 0, 1),
    (0.105, -0.06, -0.17),
    [[LILAS, (0, 0, -0.44), (0, 0.15, -0.62), (0, 0.04, -0.56), (0, -0.04, -0.56), (0, -0.15, -0.62)]],
)
p = Piece("Botte", False)
p.forme(lambda q_: smax(smin(cone((0, 0.05, -0.05), (0, 0.05, -0.40), 0.125, 0.105)(q_), cone((0, 0.05, -0.45), (0, -0.16, -0.47), 0.105, 0.095)(q_), 0.06), -cone((0, 0.05, 0.10), (0, 0.05, -0.30), 0.095, 0.075)(q_), 0.02), (-0.3, -0.4, -0.65), (0.3, 0.3, 0.15), 0.030, hx("7f9f3a"), 1500, "uni")
p.bloc((0, -0.05, -0.565), (0.105, 0.20, 0.020), hx("5a4630"), 0.014, mat="uni")
corde(p, rond((0, 0.05, -0.02), 0.128, 18), 0.018, CREM, 5)
p.tour((0.07, -0.17, -0.375), [(0.026, 0), (0.030, 0.012), (0, 0.030)], MOUT, 8, mat="uni")
p.fin(50, 0)
p = Piece("BouteilleMot", False)
p.tour((0, 0, -0.52), [(0.085, 0), (0.105, 0.03), (0.105, 0.27), (0.050, 0.37), (0.042, 0.46), (0.055, 0.465), (0.055, 0.49)], hx("9fe0c8"), 16, mat="uni")
p.tour((0, 0, -0.05), [(0.036, 0), (0.042, 0.05), (0, 0.055)], hx("c9925a"), 10, mat="uni")
p.bloc((0, -0.103, -0.36), (0.045, 0.006, 0.085), CREM, 0.004, mat="uni")
corde(p, rond((0, 0, -0.36), 0.107, 18), 0.012, CORAIL, 5)
p.fin(50, 0)
p = Piece("Bocal", False)  # sur l'appui de la fenêtre : un petit poisson-lune qui tourne en rond
p.tour((0, 0, 0), [(0.10, 0), (0.17, 0.05), (0.19, 0.14), (0.16, 0.23), (0.12, 0.27), (0.13, 0.285)], [hx("8fd8ee"), hx("8fd8ee"), hx("a8e4f5"), hx("d8f4fc"), hx("e8fafe"), hx("ffffff")], 20, mat="uni")
p.tour((0, -0.185, 0.13), [(0.055, 0), (0.045, 0.012), (0, 0.016)], MOUT, 12, rot(90, 0, 0), mat="uni")
deux_faces(p, [(0.045, -0.198, 0.13), (0.105, -0.180, 0.175), (0.105, -0.180, 0.085)], [(0, 1, 2)], hx("ffb84a"), "uni")
p.tour((-0.022, -0.203, 0.145), [(0.010, 0), (0, 0.005)], NUIT, 7, rot(90, 0, 0), mat="uni")
p.fin(50, 0)

# --- l'escale des montgolfières : une estrade ronde, trois marches, des sacs, un écriteau
p = Piece("Escale")
plancher(p, 1.75, 0.42, 0.045, 0.24, BOIS)
for i in range(9):
    a = i / 9 * 2 * pi + 0.35
    p.bloc((1.52 * cos(a), 1.52 * sin(a), 0.12), (0.075, 0.075, 0.30), BOISF * 1.2, 0.02, rot(0, 0, np.degrees(a)))
for k in range(3):
    p.bloc((0, -1.98 - 0.27 * k, 0.34 - 0.13 * k), (0.62, 0.155, 0.040), BOIS * J.uniform(0.98, 1.12), 0.014, var=0)
    for s in (-1, 1):
        p.bloc((s * 0.50, -1.98 - 0.27 * k, 0.12 - 0.09 * k), (0.045, 0.11, 0.20), BOISF * 1.2, 0.012)
for s in (-1, 1):
    p.bloc((s * 0.92, -1.72, 1.28), (0.055, 0.055, 0.96), BOISF * 1.25, 0.018, rot(0, s * 2, 0))
    p.tour((s * 0.95, -1.72, 2.22), [(0.07, 0), (0.10, 0.05), (0.08, 0.13), (0, 0.18)], ORR, 12, mat="fer")
p.bloc((0, -1.74, 2.04), (0.88, 0.035, 0.17), LAGON, 0.030, rot(0, -2, 0), mat="bois")
ecrire(p, "ENVOL", lambda x, z: V(x, -1.782, 2.04 + z + 0.03 * x), 0.20, CREM)
for i, (a, r) in enumerate(((0.7, 1.40), (1.2, 1.45), (2.5, 1.40), (3.6, 1.42))):
    c = V(r * cos(a), r * sin(a), 0.60)
    p.forme(lambda q_, c=c: smin(ellip(c, (0.17, 0.17, 0.19))(q_), cone(c + V(0, 0, 0.16), c + V(0, 0, 0.27), 0.055, 0.080)(q_), 0.05), c - 0.3, c + 0.42, 0.045, hx("f0d9a4"), 300, "tissu")
    corde(p, rond(c + V(0, 0, 0.18), 0.066, 10), 0.018, CORAIL, 5)
p.fin()
bpy.ops.export_scene.gltf(filepath=D + "/../../jeu/modeles/decor7.glb", export_format="GLB", export_vertex_color="ACTIVE", export_all_vertex_colors=False)
print("DECOR7", {o.name: len(o.data.polygons) for o in bpy.data.objects if o.type == "MESH"})
