"""Le bord de l'eau et le souffle des îles : barque, jetée, planches, évents, roseaux, nénuphars, canards, mouettes : decor5.glb"""

import sys

D = sys.argv[sys.argv.index("--") + 1]
sys.path.insert(0, D)
exec(open(D + "/outils_decor.py").read())  # partagé tel quel, avec ses variables

BLEU, BLEUC, METAL = map(hx, ("2f6fae", "4a97cf", "56607c"))


# --- la barque : bordée à clins, membrures, plancher plein au-dessus de la flottaison (z = 0), bancs, rames et lanterne
p = Piece("Barque")
U = np.linspace(-1, 1, 25)
demi = lambda u: np.where(u > 0, 0.82 * np.clip(1 - np.abs(u) ** 2.5, 0, 1) ** 0.72, 0.82 * (1 - 0.42 * np.abs(u) ** 2.2))
plat = lambda u: 0.47 + 0.30 * np.maximum(u, 0) ** 2.2 + 0.12 * np.maximum(-u, 0) ** 2
quille = lambda u: -0.26 + 0.36 * np.maximum(u, 0) ** 4 + 0.10 * np.maximum(-u, 0) ** 3
longu = lambda u, s: 1.95 * u + 0.16 * np.maximum(u, 0) ** 3 * s - 0.10 * np.maximum(-u, 0) ** 3 * s


def coque(u, s, e=0.0):
    """point de la coque : u le long, s du fond (0) au plat-bord (1), e vers l'intérieur"""
    B, zh, zb = max(float(demi(u)) - e, 0.0), float(plat(u)), float(quille(u)) + e
    a = s * pi / 2
    return V(float(longu(u, s)) - (e if u > 0.9 else 0) + (e if u < -0.98 else 0), B * sin(a) ** 0.72, zb + (zh - zb) * (1 - cos(a)) ** 0.92)


VIRURES = [BLEU, BLEU * 1.06, BLEUC, CREM, TUILE]
for c in (1, -1):
    m = V(1, c, 1)
    for i, col in enumerate(VIRURES):
        a, b = i / 5, min((i + 1) / 5 + 0.03, 1)
        R = [[coque(u, a, 0.02) * m, coque(u, a, -0.030) * m, coque(u, (a + b) / 2, -0.020) * m, coque(u, b, -0.006) * m] for u in U]
        bande(p, R if c > 0 else [q[::-1] for q in R], col)
    R = [[coque(u, s, 0.045) * m for s in np.linspace(0, 1, 9)] for u in U]
    bande(p, [q[::-1] for q in R] if c > 0 else R, BOIS * 1.06)
    # le plat-bord
    R = [
        [coque(u, 1, e) * m + V(0, 0, z) for e, z in ((-0.05, -0.05), (-0.055, 0.03), (0.0, 0.05), (0.085, 0.03), (0.08, -0.05))] for u in U
    ]
    bande(p, R if c > 0 else [q[::-1] for q in R], BOISF * 1.15, True)
# le tableau arrière, en deux peaux
for e, s, col in ((-0.03, 1, TUILE), (0.05, -1, BOIS)):
    L = [coque(-1, s_, max(e, 0)) for s_ in np.linspace(0, 1, 9)]
    P = [q * V(1, k, 1) + V(e, 0, 0) for k in (1, -1) for q in L]
    F = [(j, j + 1, 9 + j + 1, 9 + j) for j in range(8)]
    p.ajout(P, F if s > 0 else [f[::-1] for f in F], col)
p.bloc((-2.06, 0, 0.60), (0.045, 0.52, 0.045), BOISF * 1.15, 0.02)
# les membrures
for u in (-0.72, -0.42, -0.12, 0.18, 0.46, 0.70):
    for c in (1, -1):
        for a, b in zip(np.linspace(0.42, 0.90, 7), np.linspace(0.42, 0.90, 7)[1:]):
            A, B = coque(u, a, 0.065) * V(1, c, 1), coque(u, b, 0.065) * V(1, c, 1)
            t = np.degrees(np.arctan2(B[2] - A[2], (B[1] - A[1])))
            p.bloc((A + B) / 2, (0.035, np.linalg.norm(B - A) / 2 + 0.01, 0.026), BOISF, 0.01, rot(t, 0, 0), var=0.03)
# le plancher : des lames jointives qui touchent la coque de partout, sur un fond plein
ZP = 0.085


def large(u, z):
    S = np.linspace(0, 1, 60)
    Q = np.array([coque(u, s, 0.02) for s in S])
    return float(np.interp(z, Q[:, 2], Q[:, 1]))


for j in range(7):
    a, b = -0.70 + j * 0.2, -0.70 + (j + 1) * 0.2
    R = []
    for u in np.linspace(-0.995, 0.93, 26):
        l = large(u, ZP)
        y0, y1 = np.clip(a + 0.008, -l, l), np.clip(b - 0.008, -l, l)
        x = float(longu(u, 0.4))
        R.append([V(x, y0, ZP - 0.02), V(x, y0 + 0.006, ZP), V(x, y1 - 0.006, ZP), V(x, y1, ZP - 0.02)])
    bande(p, [q[::-1] for q in R], BOIS * (0.92, 1.05, 0.98, 1.1, 0.95, 1.06, 0.9)[j])
R = [[V(float(longu(u, 0.4)), k * large(u, ZP - 0.015), ZP - 0.015) for k in (1, -1)] for u in np.linspace(-1, 0.97, 26)]
bande(p, R, BOISF * 0.8)
# les bancs, la caisse à lettres, les rames
for x, e in ((-1.25, 0.20), (-0.15, 0.17), (0.95, 0.15)):
    u = x / 1.95
    p.bloc((x, 0, 0.34), (e, large(u, 0.34) - 0.03, 0.032), BOIS * 1.12, 0.015, var=0.04)
    for c in (1, -1):
        p.bloc((x, c * (large(u, 0.28) - 0.09), 0.25), (e * 0.6, 0.03, 0.07), BOISF, 0.01)
for c, r0 in ((1, 4), (-1, -5)):
    R0 = rot(0, 88.5, r0)
    p.tour((-1.45, c * 0.33, 0.415), [(0.034, 0), (0.028, 0.16), (0.026, 2.1), (0.03, 2.2)], BOIS * 1.15, 8, R0)
    d = R0 @ V(0, 0, 1)
    q = V(-1.45, c * 0.33, 0.415) + d * 2.45
    p.bloc(q, (0.30, 0.085, 0.016), CREM, 0.012, rot(0, -1.5, r0))
    p.bloc(q + d * 0.24, (0.07, 0.087, 0.018), TUILE, 0.012, rot(0, -1.5, r0))
    p.bloc((0.42, c * 0.80, 0.55), (0.05, 0.035, 0.05), METAL, 0.01)
corde(p, np.concatenate([rond((1.36, 0.0, 0.40 + 0.045 * k), 0.17 - 0.02 * k, 14) for k in range(3)]), 0.026)
corde(p, pendu((1.36, 0.17, 0.46), (2.02, 0.0, 0.80), 0.08), 0.022)
p.tour((-1.78, 0.0, 0.30), [(0.035, 0), (0.028, 1.05)], BOISF, 8)
corde(p, [(-1.78, 0, 1.33), (-1.70, 0, 1.42), (-1.56, 0, 1.44), (-1.48, 0, 1.38)], 0.02, METAL)
lanterne(p, (-1.47, 0, 1.12))
p.bloc((-0.72, 0.0, 0.22), (0.19, 0.24, 0.13), CREM, 0.02)
for k in range(5):
    p.bloc((-0.72, -0.20 + k * 0.10, 0.225), (0.196, 0.018, 0.10), (TUILE, BLEUC)[k % 2], 0.004, rot(24, 0, 0), var=0)
p.fin(32)


# --- une jetée : planches, longerons, pieux coiffés de cordage
def planche(p, x, l, y=0.0, z=0.18, e=0.19, k=0):
    p.bloc((x, y, z + 0.012 * sin(k * 2.3)), (e, l, 0.045), BOIS * (0.94 + 0.12 * ((k * 7) % 5) / 4), 0.02, rot(0, 0, 2.2 * sin(k * 5.1)), var=0.05)


def pieu(p, x, y, h, bas=-2.2, noeud=True):
    p.tour((x, y, bas), [(0.125, 0), (0.115, h - bas - 0.14), (0.14, h - bas - 0.07), (0.13, h - bas), (0.05, h - bas + 0.03)], BOISF, 9, var=0.06)
    if noeud:
        corde(p, np.concatenate([rond((x, y, h - 0.42 + 0.05 * k), 0.145, 12) for k in range(3)]), 0.028)


def bouee(p, c, R):
    a = np.arange(24) * 2 * pi / 24
    M = []
    for i in range(24):
        n = V(0, cos(a[i]), sin(a[i]))
        M.append([(V(*c) + R @ (n * (0.24 + 0.075 * cos(b)) + V(0.075 * sin(b), 0, 0))) for b in np.arange(8) * 2 * pi / 8])
    M.append(M[0])
    M = np.array(M)
    F = [(i * 8 + j, i * 8 + (j + 1) % 8, (i + 1) * 8 + (j + 1) % 8, (i + 1) * 8 + j) for i in range(24) for j in range(8)]
    col = np.repeat(np.array([CREM if (i // 3) % 2 else TUILE for i in range(25)]), 8, 0)
    p.ajout(M.reshape(-1, 3), F, col)


p = Piece("Ponton")
for i in range(13):
    planche(p, -2.52 + i * 0.42, 0.85 + 0.05 * sin(i * 3.7), k=i)
for y in (-0.6, 0.6):
    p.bloc((0, y, 0.06), (2.65, 0.07, 0.07), BOISF, 0.02)
for x, h in ((-2.3, 0.62), (0, 0.70), (2.4, 0.98)):
    for y in (-0.92, 0.92):
        pieu(p, x, y, h if y > 0 or x < 2 else 1.75, -1.6, x > 1)
corde(p, pendu((2.4, 0.92, 0.72), (0, 0.92, 0.52), 0.16), 0.024)
corde(p, pendu((0, 0.92, 0.52), (-2.3, 0.92, 0.44), 0.14), 0.024)
lanterne(p, (2.4, -0.92, 1.98))
p.fin()

p = Piece("Jetee")
for i in range(22):
    planche(p, -2.52 + i * 0.42, 0.88 + 0.06 * sin(i * 3.7), k=i)
for i in range(6):
    planche(p, 6.72 + i * 0.36 - 0.10, 1.75 + 0.06 * sin(i * 2.9), e=0.165, k=i + 3)
for y in (-0.62, 0.62):
    p.bloc((2.0, y, 0.06), (4.6, 0.07, 0.07), BOISF, 0.02)
for y in (-1.4, 1.4):
    p.bloc((7.5, y, 0.06), (1.08, 0.07, 0.07), BOISF, 0.02)
N = [(-2.3, 0.60), (0.2, 0.92), (2.7, 0.92), (5.2, 0.92)]
for x, h in N:
    for y in (-0.96, 0.96):
        pieu(p, x, y, h, -2.4, x > -1)
for a, b in zip(N, N[1:]):
    corde(p, pendu((a[0], -0.96, a[1] - 0.30), (b[0], -0.96, b[1] - 0.30), 0.20, 14), 0.026)
for x, y, h in ((6.62, -1.72, 1.0), (6.62, 1.72, 1.0), (8.5, -1.72, 2.15), (8.5, 1.72, 1.0)):
    pieu(p, x, y, h, -2.6)
corde(p, pendu((5.2, -0.96, 0.62), (6.62, -1.72, 0.70), 0.12), 0.026)
corde(p, pendu((6.62, -1.72, 0.70), (8.5, -1.72, 0.80), 0.18), 0.026)
lanterne(p, (8.5, -1.72, 2.40))
bouee(p, (6.62 - 0.19, 1.72, 0.66), np.eye(3))
corde(p, np.concatenate([rond((7.9, 1.05, 0.27 + 0.05 * k), 0.24 - 0.03 * k, 16) for k in range(4)]), 0.032)
# un seau, une canne à pêche qui trempe
p.tour((7.15, -1.15, 0.23), [(0.13, 0), (0.18, 0.30), (0.195, 0.32), (0.17, 0.32), (0.13, 0.10)], BLEUC, 14)
corde(p, [(7.15 + 0.18 * cos(a), -1.15, 0.55 + 0.17 * sin(a)) for a in np.linspace(0, pi, 9)], 0.012, METAL)
p.tour((8.30, 0.45, 0.24), [(0.028, 0), (0.022, 0.4), (0.008, 2.3)], BOIS * 0.8, 6, rot(0, 56, -6))
q = V(8.30, 0.45, 0.24) + rot(0, 56, -6) @ V(0, 0, 2.3)
corde(p, [q, q - V(0, 0, 0.8), q - V(0, 0, 1.55)], 0.006, CREM, 3)
p.tour(q - V(0, 0, 1.66), [(0.01, 0), (0.06, 0.05), (0.06, 0.07), (0.01, 0.13)], TUILE, 8)
# l'échelle du bout
for y in (-0.28, 0.28):
    p.bloc((8.78, y - 0.6, -0.45), (0.03, 0.03, 0.85), BOISF, 0.01)
for k in range(4):
    p.bloc((8.78, -0.6, -0.95 + k * 0.32), (0.025, 0.30, 0.03), BOIS, 0.01)
p.fin()

# --- les planches du chemin de plage, à moitié ensablées
for k in range(3):
    p = Piece("Planche%d" % k)
    p.bloc((0, 0.03 * (k - 1), 0.0), (0.165, 0.82 + 0.05 * (k - 1), 0.055), (hx("b98153"), hx("a8713f"), hx("c79064"))[k], 0.022, rot(0, 0, 1.5 * (k - 1)), var=0)
    for s in (-1, 1):
        p.tour((0, s * 0.62, 0.052), [(0.022, 0), (0.018, 0.008)], METAL, 6)
    p.fin()

# --- l'évent : des pierres levées en corolle, gravées d'une volute, d'où l'île souffle (rayon 1,7)
p = Piece("Event")
MAU, MAUC, MOUS = hx("8f7fa8"), hx("b3a5cb"), hx("8fae4e")
p.tour((0, 0, -2.2), [(2.44, 0), (2.36, 2.10), (2.32, 2.22), (2.12, 2.30), (1.96, 2.28)], MAU * 0.80, 36, var=0.02, mat="pierre")
for j in range(4):  # deux à quatre rangs de moellons : sur une pente, la margelle garde un vrai pied
    for i in range(15):
        a = (i + 0.5 * (j % 2)) / 15 * 2 * pi
        r_ = 2.37 + 0.035 * j
        p.bloc((r_ * cos(a), r_ * sin(a), -0.13 - 0.42 * j), (0.13, r_ * pi / 15 - 0.02, 0.195), (MAU, MAUC * 0.94, MAU * 1.05)[(i * 2 + j) % 3], 0.06, rot(0, 0, np.degrees(a)), 0, 0.05, mat="pierre")
p.tour((0, 0, -0.42), [(1.98, 0.5), (1.90, 0.36), (1.2, 0.30), (0.0, 0.26)], hx("5a4a78"), 36)
for i in range(11):
    a = i / 11 * 2 * pi
    h = 0.24 + 0.11 * ((i * 5) % 4) / 3
    R0 = rot(0, 0, np.degrees(a) + 14) @ rot(0, 20, 0)
    c = V(2.08 * cos(a), 2.08 * sin(a), 0.10 + h * 0.5)
    p.bloc(c, (0.17, 0.47, h), (MAU * 1.08, MAUC, MAU)[i % 3], 0.075, R0, -0.16, 0.05)
    if i % 2 == 0:
        for q, (dy, r_) in enumerate(((0.10, 0.20), (-0.12, 0.15), (0.27, 0.11))):  # trois coussins de mousse, bien ronds
            m = c + R0 @ V(0.01, dy, h * 0.95)
            p.forme(ellip(m, (r_ * 0.80, r_, r_ * 0.42)), m - r_ * 1.3, m + r_ * 1.3, r_ * 0.30, MOUS * (0.80, 0.90, 0.74)[q], 160, "uni")
    # la volute gravée, claire, sur la face tournée vers le souffle
    v = [R0 @ V(-0.185, 0.17 * (1 - k / 13) * cos(k * 0.62), 0.02 + 0.17 * (1 - k / 13) * sin(k * 0.62)) + c for k in range(12)]
    corde(p, v, 0.017, hx("d9fff6"), 4)
for i in range(3):
    a0 = i * 2 * pi / 3
    v = [V((1.75 - 1.5 * k / 20) * cos(a0 + k * 0.17), (1.75 - 1.5 * k / 20) * sin(a0 + k * 0.17), -0.075 - 0.035 * k / 20) for k in range(21)]
    corde(p, v, 0.045, hx("a9f0e6"), 5)
p.fin()

# --- roseaux et massettes : la matière « vivant » les fait plier au vent
for k in range(2):
    p = Piece("Roseau%d" % k)
    g = np.random.default_rng(40 + k)
    for i in range(15):
        a, r = g.uniform(0, 2 * pi), 0.36 * g.uniform() ** 0.5
        h, w, pl, c = g.uniform(0.8, 1.55), g.uniform(0.022, 0.036), g.uniform(0.10, 0.42), g.uniform(0, 2 * pi)
        b = V(r * cos(a), r * sin(a), -0.35)
        d, t = V(cos(c), sin(c), 0), V(-sin(c), cos(c), 0)
        L = [(b + t * s * w * (1 - q**2.2) + d * pl * q * q + V(0, 0, (h + 0.35) * q * (1 - 0.10 * q))) for q in np.linspace(0, 1, 6) for s in (-1, 1)]
        col = np.repeat(np.array([hx("3f8f4a") * (1 - q) + hx("9ccf55") * q for q in np.linspace(0, 1, 6)]), 2, 0)
        F = [(j * 2, j * 2 + 1, j * 2 + 3, j * 2 + 2) for j in range(5)]
        p.ajout(L, F + [f[::-1] for f in F], col)
    for i in range(4):
        a, r = g.uniform(0, 2 * pi), 0.30 * g.uniform() ** 0.5
        h = g.uniform(1.25, 1.75)
        R0 = rot(g.uniform(-6, 6), g.uniform(-6, 6), 0)
        p.tour((r * cos(a), r * sin(a), -0.35), [(0.014, 0), (0.012, h + 0.35)], hx("6faa4c"), 5, R0)
        c = V(r * cos(a), r * sin(a), -0.35) + R0 @ V(0, 0, h + 0.02)
        p.tour(c, [(0.014, 0), (0.034, 0.04), (0.037, 0.25), (0.015, 0.30), (0.007, 0.32), (0.004, 0.46)], hx("8a5230"), 8, R0)
    p.fin(60)


def feuille_eau(p, c, r, cap, col):
    a = np.linspace(0.22, 2 * pi - 0.22, 19) + radians(cap)
    P = [V(*c)]
    for k, z in ((0.55, 0.012), (0.93, 0.018), (1.0, 0.045)):
        P += [V(c[0] + r * k * cos(b), c[1] + r * k * sin(b), c[2] + z) for b in a]
    n = len(a)
    F = [(0, 1 + i, 2 + i) for i in range(n - 1)] + [
        (1 + j * n + i, 1 + (j + 1) * n + i, 2 + (j + 1) * n + i, 2 + j * n + i) for j in range(2) for i in range(n - 1)
    ]
    k = np.concatenate([[1.12], np.where(np.arange(n) % 3 == 0, 1.10, 1.0), np.where(np.arange(n) % 3 == 0, 1.06, 0.96), np.full(n, 0.80)])
    p.ajout(P, F + [f[::-1] for f in F], col * k[:, None])


def lotus(p, c, r, col):
    for e, n, inc, k in ((0, 8, 18, 1.0), (1, 7, 44, 0.86), (2, 5, 68, 0.66)):
        for i in range(n):
            a = 360 / n * (i + 0.5 * e)
            R0 = rot(0, 0, a) @ rot(0, -inc, 0)
            Q = [V(0, 0, 0), V(0.45, 0.24, 0.05), V(0.75, 0.20, 0.09), V(1.0, 0, 0.18), V(0.75, -0.20, 0.09), V(0.45, -0.24, 0.05), V(0.6, 0, -0.03)]
            P = [V(*c) + R0 @ (q * r * k) for q in Q]
            F = [(0, 1, 6), (1, 2, 6), (2, 3, 6), (3, 4, 6), (4, 5, 6), (5, 0, 6)]
            C = np.array([col * 0.82 + 0.10, col, col * 1.02, CREM, col * 1.02, col, col * 0.95])
            p.ajout(P, F + [f[::-1] for f in F], np.clip(C, 0, 1))
    p.tour(V(*c) + V(0, 0, r * 0.10), [(r * 0.16, 0), (r * 0.18, r * 0.16), (r * 0.05, r * 0.24)], ORR, 8)


VERTS = [hx("4fae5e"), hx("6bbf55"), hx("3f9d6a")]
p = Piece("Nenuphar0")
feuille_eau(p, (0, 0, 0), 0.44, 20, VERTS[0])
feuille_eau(p, (0.66, 0.24, 0), 0.32, 200, VERTS[1])
feuille_eau(p, (-0.18, 0.68, 0), 0.27, 110, VERTS[2])
lotus(p, (0.12, 0.02, 0.05), 0.25, hx("ff9fc0"))
p.fin(60)
p = Piece("Nenuphar1")
feuille_eau(p, (0, 0, 0), 0.38, 250, VERTS[1])
feuille_eau(p, (-0.56, 0.30, 0), 0.30, 60, VERTS[0])
feuille_eau(p, (0.34, -0.55, 0), 0.24, 330, VERTS[2])
lotus(p, (-0.50, 0.30, 0.05), 0.17, hx("fff0d8"))
p.fin(60)


# --- la cane et ses petits, tournés vers +x, z = 0 à la flottaison
def canard(nom, e, corps, tete, bec, col=None):

    def f(q):
        q = q / e
        d = ellip((0, 0, 0.06), (0.30, 0.19, 0.17))(q)
        d = smin(d, cone((-0.20, 0, 0.09), (-0.36, 0, 0.17), 0.09, 0.03)(q), 0.08)
        d = smin(d, cone((0.18, 0, 0.12), (0.25, 0, 0.32), 0.085, 0.07)(q), 0.09)
        d = smin(d, ellip((0.27, 0, 0.37), (0.115, 0.10, 0.10))(q), 0.03)
        for s in (-1, 1):
            d = smin(d, ellip((-0.04, s * 0.165, 0.11), (0.20, 0.05, 0.10))(q), 0.02)
        return d * e

    def c(P):
        Q = P / e
        r = np.where((np.linalg.norm(Q - V(0.27, 0, 0.36), axis=1) < 0.155)[:, None], tete, corps)
        if col is not None:
            r = np.where((np.abs(Q[:, 2] - 0.245 + (Q[:, 0] - 0.24) * 0.3) < 0.018)[:, None] & (Q[:, :1] > 0.1), col, r)
        aile = (np.abs(Q[:, 1:2]) > 0.155) & (Q[:, 2:] > 0.06) & (Q[:, :1] < 0.12)
        return np.where(aile, r * 0.86, r)

    p = Piece(nom)
    p.forme(f, V(-0.48, -0.26, -0.16) * e, V(0.45, 0.26, 0.52) * e, 0.028 * e, c, 1500)
    p.forme(lambda q: ellip((0.40, 0, 0.345), (0.075, 0.055, 0.022))(q / e) * e, V(0.28, -0.1, 0.28) * e, V(0.52, 0.1, 0.42) * e, 0.012 * e, bec, 120)
    for s in (-1, 1):
        p.forme(lambda q: ellip((0.325, s * 0.078, 0.395), (0.017, 0.014, 0.021))(q / e) * e, V(0.29, s * 0.078 - 0.03, 0.36) * e, V(0.36, s * 0.078 + 0.03, 0.43) * e, 0.006 * e, hx("2b2230"), 60)
    p.fin(180)


canard("Cane", 1.0, hx("fffaf0"), hx("fffaf0"), hx("ffb02e"))
canard("Colvert", 1.0, hx("cdbfae"), hx("1f8f74"), hx("ffc53d"), CREM)
canard("Caneton", 0.55, hx("ffd84a"), hx("ffe06a"), hx("ff9a3c"))

# --- la mouette : ailes ouvertes, la matière « vivant » les fait battre
p = Piece("Mouette")
p.forme(
    lambda q: smin(ellip((0, 0, 0), (0.30, 0.095, 0.09))(q), cone((0.24, 0, 0.03), (0.34, 0, 0.05), 0.075, 0.06)(q), 0.05),
    (-0.4, -0.2, -0.2),
    (0.5, 0.2, 0.2),
    0.03,
    lambda P: np.where(P[:, :1] < -0.24, hx("b9c4d8"), hx("ffffff")),
    500,
)
p.tour((0.40, 0, 0.045), [(0.028, 0), (0.004, 0.10)], hx("ffb02e"), 6, rot(0, 96, 0))
for s in (-1, 1):
    R = []
    for y, x0, x1, z in ((0.05, 0.13, -0.13, 0.03), (0.34, 0.20, -0.09, 0.10), (0.66, 0.12, -0.10, 0.12), (0.98, -0.10, -0.17, 0.08)):
        R.append([V(x0, s * y, z), V((x0 + x1) / 2, s * y, z + 0.02), V(x1, s * y, z - 0.005)])
    P = np.array(R).reshape(-1, 3)
    F = [(i * 3 + j, i * 3 + j + 1, i * 3 + j + 4, i * 3 + j + 3) for i in range(3) for j in range(2)]
    C = np.array([hx("ffffff")] * 3 + [hx("e3eaf5")] * 3 + [hx("c3cfe2")] * 3 + [hx("5b6684")] * 3)
    p.ajout(P, F + [f[::-1] for f in F], C)
p.fin(60)

# --- la clairière : un foyer, des rondins où s'asseoir
p = Piece("Foyer")
for i in range(9):
    a = i / 9 * 2 * pi
    p.bloc((0.62 * cos(a), 0.62 * sin(a), 0.06), (0.15, 0.20, 0.13 + 0.03 * (i % 3)), PIERRE * (0.86 + 0.1 * (i % 2)), 0.06, rot(0, 0, np.degrees(a) + 9 * sin(i * 3)))
p.tour((0, 0, -0.02), [(0.52, 0), (0.44, 0.05), (0, 0.07)], hx("5a4a52"), 14)
for i in range(5):
    a = i / 5 * 2 * pi
    p.tour((0.34 * cos(a), 0.34 * sin(a), 0.03), [(0.055, 0), (0.05, 0.55)], BOISF * (0.8 + 0.1 * (i % 3)), 7, rot(0, 0, np.degrees(a)) @ rot(0, -48, 0))
p.fin()
p = Piece("Rondin")
p.tour((-0.85, 0, 0.22), [(0.24, 0), (0.27, 0.06), (0.255, 1.64), (0.235, 1.7)], [BOISF * 0.9, BOISF, BOISF * 1.1, BOISF * 0.9], 11, rot(0, 90, 0))
for s, x in ((1, 0.86), (-1, -0.86)):
    p.tour((x, 0, 0.22), [(0.21, 0), (0.0, 0.004)] if s > 0 else [(0.0, -0.004), (0.21, 0)], hx("e0b076"), 11, rot(0, 90, 0))
p.fin()
bpy.ops.export_scene.gltf(filepath=D + "/../../jeu/modeles/decor5.glb", export_format="GLB", export_vertex_color="ACTIVE", export_all_vertex_colors=False)
print("DECOR5", {o.name: len(o.data.polygons) for o in bpy.data.objects if o.type == "MESH"})
