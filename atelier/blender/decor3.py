"""Décors de l'agrandissement du village et de l'île d'automne : decor3.glb"""

import sys

D = sys.argv[sys.argv.index("--") + 1]
sys.path.insert(0, D)
exec(open(D + "/outils_decor.py").read())  # partagé tel quel, avec ses variables
G = np.random.default_rng(33)
SOMBRE, PAILLE, ROUGE = map(hx, ("3c2a30", "f0c75a", "d6503f"))


def maison(nom, L, W, H, Ht, mur, tuile, vol, etage=False, suite=None, chem=(-0.9, -0.8)):
    p = Piece(nom)
    murs(p, L, W, H, Ht, 0.5, mur)
    toit(p, L, W, H, Ht, tuile, 0.5, 8)
    k = 1.06 if etage else 1.03
    porte(p, (L + 0.02, 0, 0.30), (1, 0), 0.46, 0.80, vol)
    z = 1.45
    for y in (-1, 1):
        fenetre(p, (L + 0.05, y * W * 0.64, z), (1, 0), 0.21, 0.34, vol)
    for s in (-1, 1):
        for x in ((-L * 0.45, L * 0.45) if L > 2.4 else (0,)):
            fenetre(p, (x, s * (W + 0.04), z), (0, s), 0.32, 0.40, vol)
    if etage:
        # l'étage déborde un peu : une ceinture de poutres, l'about des solives, un colombage en croix
        p.bloc((0, 0, 2.55), (L * 1.050, W * 1.050, 0.095), BOISF * 1.1, 0.025)
        for s in (-1, 1):
            for i in range(8):
                p.bloc((-L * 0.88 + i * L * 1.76 / 7, s * (W * 1.05 + 0.02), 2.42), (0.055, 0.085, 0.050), BOISF * 1.3, 0.012)
                i < 7 and p.bloc((s * (L * 1.05 + 0.02), -W * 0.84 + i * W * 1.68 / 6, 2.42), (0.085, 0.055, 0.050), BOISF * 1.3, 0.012)
            for x in (-0.62, 0.62):
                for q in (-1, 1):
                    p.bloc((x * L, s * (W * 1.052), 3.22), (0.045, 0.022, 0.62), BOISF * 1.2, 0.010, rot(0, q * 30, 0))
        for y in (-0.62, 0.62):
            fenetre(p, (L * 1.05, y * W * 0.8, 3.45), (1, 0), 0.24, 0.36, vol)
        for s in (-1, 1):
            fenetre(p, (0, s * W * 1.055, 3.4), (0, s), 0.34, 0.38, vol)
        for y in (-1, 1):
            p.bloc((L + 0.13, y * W * 0.36, 2.20), (0.038, 0.045, 0.30), BOISF * 1.2, 0.014, rot(0, 24, 0))
    fenetre(p, (L * 1.065, 0, H + 0.62), (1, 0), 0.20, 0.22, vol, False)
    cheminee(p, chem[0], chem[1], H + 1.15, 0.75)
    lanterne(p, (L + 0.42, 0.88, 1.74), (-1, 0))
    if suite:
        suite(p, L, W, H)
    p.fin()


maison("Maison3", 2.1, 1.9, 4.35, 2.1, hx("ffdbe0"), hx("2b9aa8"), hx("ffc53d"), True)
maison("Maison4", 2.0, 1.7, 2.4, 1.9, hx("def2dc"), hx("ee6a4c"), hx("7f6bd1"))
maison("Maison5", 2.6, 1.9, 2.6, 2.2, hx("fff0c8"), hx("d9546a"), hx("3f7fbf"))


def pain(p, L, W, H):
    """store, bretzel pendu à sa potence, four de briques, miches à l'étal"""
    store(p, L + 0.10, 2.56, -1.45, 1.45, 1.22, 16, (CREM, hx("f2a33c")), 9)
    for y in (-1.40, 1.40):
        p.bloc((L + 0.60, y, 2.24), (0.60, 0.022, 0.022), BOISF * 1.2, 0.006, rot(0, 17, 0))
    p.bloc((L + 0.10, 0, H + 0.36), (0.045, 0.86, 0.155), hx("1b8c9c"), 0.022, mat="bois")
    ecrire(p, "PAIN CHAUD", lambda x, z: V(L + 0.150, x, H + 0.355 + z), 0.165, CREM)
    # le bretzel : une seule corde de pâte, trois boucles, du gros sel
    c = V(L + 0.62, 1.05, H + 0.10)
    tige(p, [(L + 0.08, 1.05, H + 0.58), (L + 0.70, 1.05, H + 0.58)], 0.020, NUIT, 6, "fer")
    tige(p, volute((L + 0.24, 1.05, H + 0.44), 0.10, V(1, 0, 0), V(0, 0, 1), 1.4), 0.011, FER, 5, "fer")
    for q in (-0.12, 0.12):
        tige(p, [c + V(q * 0.6, 0, 0.46), c + V(q, 0, 0.20)], 0.007, NUIT, 4, "fer")
    PT = [(-0.10, -0.16), (0.06, -0.02), (0.20, 0.10), (0.27, 0.02), (0.22, -0.16), (0.0, -0.25), (-0.22, -0.16), (-0.27, 0.02), (-0.20, 0.10), (-0.06, -0.02), (0.10, -0.16)]
    PT = [(0.13, -0.17), (0.05, -0.05), (-0.08, 0.08), (-0.20, 0.15), (-0.29, 0.06), (-0.25, -0.10), (-0.12, -0.21), (0.0, -0.235), (0.12, -0.21), (0.25, -0.10), (0.29, 0.06), (0.20, 0.15), (0.08, 0.08), (-0.05, -0.05), (-0.13, -0.17)]
    T = np.linspace(0, len(PT) - 1, 60)
    X = np.array(PT)
    Q = np.stack([np.interp(T, range(len(PT)), X[:, 0]), np.interp(T, range(len(PT)), X[:, 1])], 1)
    for _ in range(3):
        Q[1:-1] = (Q[:-2] + 2 * Q[1:-1] + Q[2:]) / 4
    e = 0.052 + 0.016 * np.sin(np.linspace(0, pi, 60))
    tige(p, [c + V(x * 1.15, 0.035 * sin(k * 0.21 + 0.6), z * 1.15) for k, (x, z) in enumerate(Q)], e, hx("c97a35"), 10, "uni")
    for k in range(5, 55, 3):
        for q in (-1, 1):
            p.bloc(c + V(Q[k][0] * 1.15 + J.uniform(-0.02, 0.02), q * 0.058 + 0.035 * sin(k * 0.21 + 0.6), Q[k][1] * 1.15 + J.uniform(-0.02, 0.02)), (0.008, 0.007, 0.008), CREM, 0, rot(20, 30, k * 9), mat="uni")
    # le four : une coupole d'enduit, un arc de briques, le feu, les bûches
    p.forme(
        lambda q: smax(ellip((0, -W - 1.1, 0.34), (1.12, 1.06, 1.28))(q) + 0.015 * np.sin(q[..., 0] * 7) * np.sin(q[..., 2] * 6), -ellip((0.0, -W - 2.1, 0.74), (0.40, 0.55, 0.40))(q), 0.05),
        (-1.3, -W - 2.4, 0.18),
        (1.3, -W + 0.1, 1.8),
        0.065,
        hx("f3cfa4"),
        3400,
        "enduit",
    )
    for i in range(19):
        a = i / 19 * 2 * pi
        p.bloc((1.10 * cos(a), -W - 1.1 + 1.04 * sin(a), 0.10), (0.10, 0.165, 0.20), PIERRE * J.uniform(0.92, 1.06), 0.035, rot(0, 0, np.degrees(a)), var=0)
    for i in range(11):
        a = -0.30 + (pi + 0.60) * i / 10
        p.bloc((0.47 * cos(a), -W - 2.02, 0.72 + 0.47 * sin(a)), (0.088, 0.12, 0.062), BRIQUE * J.uniform(0.88, 1.08), 0.014, rot(0, -np.degrees(a), 0), var=0, mat="pierre")
    p.bloc((0, -W - 2.12, 0.34), (0.56, 0.17, 0.045), PIERRE * 1.05, 0.018)
    p.tour((0, -W - 1.70, 0.72), [(0.36, 0), (0.36, 0.02)], VERRE, 14, rot(90, 0, 0), mat="lampe")
    p.vitres.append((V(0, -W - 2.05, 0.72), V(0, -1, 0), 0.7))
    for i in range(5):
        p.tour((-0.20 + 0.10 * i, -W - 1.86, 0.42 + 0.05 * (i % 2)), [(0.045, -0.12), (0.045, 0.12)], BOISF * J.uniform(0.9, 1.2), 7, rot(80, 0, J.uniform(-30, 30)))
    cheminee(p, 0, -W - 0.82, 1.86, 0.42)
    for i in range(8):  # le bûcher
        p.tour((1.32 + 0.20 * (i % 4) - 0.10 * (i // 4) + 0.1, -W - 0.62, 0.10 + 0.18 * (i // 4)), [(0.085, -0.26), (0.095, -0.24), (0.095, 0.24), (0.085, 0.26)], [hx("e0b076"), BOIS, BOIS, hx("e0b076")], 9, rot(90, 0, 0))
    # l'étal aux miches : baguettes debout, pains ronds grignés, brioche
    n0 = len(p.P)
    p.bloc((L + 0.75, 1.62, 0.40), (0.30, 0.50, 0.38), BOISF * 0.9, 0.0)
    for i in range(6):
        for s in (-1, 1):
            p.bloc((L + 0.75 + s * 0.31, 1.62 - 0.425 + i * 0.17, 0.40), (0.018, 0.078, 0.38), BOIS * J.uniform(0.94, 1.14), 0.008, var=0)
        i < 4 and p.bloc((L + 0.75 - 0.24 + i * 0.16, 1.62 - 0.52, 0.40), (0.074, 0.018, 0.38), BOIS * J.uniform(0.94, 1.14), 0.008, var=0)
    p.bloc((L + 0.75, 1.62, 0.805), (0.37, 0.58, 0.026), BOIS * 1.15, 0.010)
    for i in range(6):
        c = V(L + 0.62 + 0.27 * (i % 2), 1.27 + 0.35 * (i // 2), 0.90)
        ton = hx("d98f45") * (1 + 0.08 * (i % 3 - 1))
        p.forme(ellip(c, (0.125, 0.165, 0.095)), c - 0.2, c + 0.2, 0.036, lambda P, c=c, ton=ton: ton * (0.86 + 1.6 * np.clip(P[:, 2:] - c[2] + 0.06, 0, 0.16)), 260, "uni")
        for k in range(3):
            p.bloc(c + V(0, -0.075 + 0.075 * k, 0.085 - 0.012 * abs(k - 1)), (0.070, 0.010, 0.006), hx("ffe2b0"), 0.003, rot(0, 0, 24), mat="uni")
    m = V(L + 0.72, -1.55, 0)
    for k in range(5):
        corde(p, rond(m + V(0, 0, 0.05 + 0.09 * k), 0.145 + 0.010 * k, 16), 0.045, hx("cf9a55") * (1 + 0.06 * (k % 2)), 6)
    for k in range(6):  # les baguettes dans leur panier
        a = k * 1.05
        q = m + V(0.07 * cos(a), 0.07 * sin(a), 0.25)
        d = V(0.10 * cos(a), 0.10 * sin(a), 0.62)
        tige(p, [q, q + d * 0.5, q + d * 0.94, q + d], (0.038, 0.042, 0.034, 0.012), hx("dc9a4c") * J.uniform(0.94, 1.08), 8, "uni")
    etiquette(p, (L + 1.10, 1.62, 0.92), "Miches", 0.052, rot(0, 0, 90))
    decaler(p, n0, (0, 0, -0.21))  # posé par terre, plus bas que le plancher


maison("Boulangerie", 2.5, 1.9, 2.6, 2.2, hx("fff3dc"), hx("e88a3a"), hx("1b8c9c"), False, pain, (-1.1, -0.9))


def planches(p, L, W, z0, z1, col):
    """bardage de planches verticales sur les quatre murs"""
    for ax, B, E in ((0, L, W), (1, W, L)):
        n = int(2 * E / 0.42)
        for s in (-1, 1):
            for i in range(n):
                u = -E + (i + 0.5) * 2 * E / n
                c = (
                    (s * (B * 1.035 + 0.05), u * 1.03, (z0 + z1) / 2)
                    if ax == 0
                    else (u * 1.03, s * (B * 1.035 + 0.05), (z0 + z1) / 2)
                )
                b = (0.035, E / n * 0.96, (z1 - z0) / 2)
                p.bloc(c, b if ax == 0 else (b[1], b[0], b[2]), col, 0.012, None, 0.035, var=0.11, mat="bois")
                for z in (z0 + 0.12, z1 - 0.10):
                    v = V(*c) + (V(s * 0.037, 0, z - c[2]) if ax == 0 else V(0, s * 0.037, z - c[2]))
                    clou(p, v * V(1 if ax else 1.0 + 0.0 * s, 1, 1), rot(0, 0, 90 * s) if ax == 0 else rot(0, 0, 0 if s < 0 else 180), 0.015, FERC)


def trou(p, c, axe, l, h, cadre=CREM, demi=True):
    """une baie sombre dans son cadre de bois ; demi : un portillon croisillonné, ferré, avec son loquet"""
    a = np.degrees(np.arctan2(axe[1], axe[0])) + 90
    R = rot(0, 0, a)
    w = lambda x, y, z: np.array(c) + R @ np.array([x, y, z])
    p.bloc(w(0, -0.06, h), (l, 0.06, h), SOMBRE, 0, R, var=0, mat="uni")
    for s in (-1, 1):
        p.bloc(w(s * (l + 0.06), -0.12, h), (0.078, 0.07, h + 0.08), cadre, 0.016, R, mat="bois")
        p.bloc(w(s * (l - 0.10), -0.13, 2 * h - 0.10), (0.035, 0.040, 0.16), cadre * 0.95, 0.010, R @ rot(0, s * 45, 0), mat="bois")
    p.bloc(w(0, -0.12, 2 * h + 0.05), (l + 0.20, 0.085, 0.085), cadre, 0.018, R, mat="bois")
    if demi:
        n = 5
        for i in range(n):
            p.bloc(w(-l * 0.96 + (i + 0.5) * 2 * l * 0.96 / n, -0.145, h * 0.52), (l * 0.96 / n - 0.006, 0.030, h * 0.50), ROUGE * J.uniform(0.93, 1.07), 0.009, R, var=0, mat="bois")
        for z in (h * 0.07, h * 0.97):
            p.bloc(w(0, -0.19, z), (l * 0.96, 0.022, 0.050), cadre, 0.010, R, mat="bois")
        for s in (-1, 1):
            p.bloc(w(0, -0.188, h * 0.52), (np.hypot(l, h * 0.40) * 0.90, 0.018, 0.042), cadre, 0.009, R @ rot(0, s * np.degrees(np.arctan2(h * 0.40, l)), 0), mat="bois")
        W_ = lambda x, y, z: w(x, y - 0.214, z)
        for z in (h * 0.07, h * 0.97):
            ferrure(p, W_, -l * 0.92, -l * 0.30, z, R, 0.022)
        p.bloc(W_(l * 0.84, 0, h * 0.97), (0.085, 0.010, 0.020), FERC, 0.005, R)


def fer_a_cheval(p, c, R, r=0.085):
    T = np.linspace(-0.62 * pi, 0.62 * pi, 13)
    tige(p, [V(*c) + R @ V(r * sin(t), 0, -r * cos(t) * 1.15) for t in T], 0.018 + 0.006 * np.cos(T), FERC, 6, "fer")
    for t in (-1.2, -0.6, 0.6, 1.2):
        clou(p, V(*c) + R @ V(r * sin(t), -0.018, -r * cos(t) * 1.15), R, 0.008)


def paille(p, c, r, n, ton=PAILLE):
    """des brins éparpillés, en vrac"""
    for i in range(n):
        a, q = J.uniform(0, 2 * pi), r * J.uniform(0, 1) ** 0.5
        d = J.uniform(0, 2 * pi)
        o = V(*c) + V(q * cos(a), q * sin(a), J.uniform(0.0, 0.05))
        l = J.uniform(0.10, 0.20)
        tige(p, [o, o + V(cos(d) * l, sin(d) * l, J.uniform(-0.01, 0.05)), o + V(cos(d + 0.3) * l * 2, sin(d + 0.3) * l * 2, 0)], (0.008, 0.010, 0.004), ton * J.uniform(0.85, 1.12), 3, "paille")


def gerbe(p, c, h=0.42, r=0.17, n=30, ton=PAILLE):
    """une gerbe liée : des brins qui s'évasent en haut et en bas"""
    for i in range(n):
        a, q = i * 2.4, r * (i / n) ** 0.5
        o = V(*c)
        tige(p, [o + V(q * 1.15 * cos(a), q * 1.15 * sin(a), 0), o + V(q * 0.55 * cos(a), q * 0.55 * sin(a), h * 0.52), o + V(q * 1.5 * cos(a), q * 1.5 * sin(a), h * J.uniform(0.9, 1.1))], (0.016, 0.018, 0.010), ton * J.uniform(0.86, 1.12), 4, "paille")
    corde(p, np.concatenate([rond(V(*c) + V(0, 0, h * 0.50 + 0.022 * k), r * 0.66, 12) for k in range(2)]), 0.014, hx("c98f3c"))


# --- étable : trois stalles ouvertes sur le pré, la paille déborde
p = Piece("Etable")
L, W, H, Ht = 3.6, 2.1, 2.35, 2.0
murs(p, L, W, H, Ht, 0.55, BOIS * 0.9)
planches(p, L, W, 0.4, 2.2, hx("c4804a"))
toit(p, L, W, H, Ht, hx("7f6bd1"), 0.55, 8, 0.46)
for k, x in enumerate((-2.3, 0, 2.3)):
    trou(p, (x, -W - 0.10, 0.22), (0, -1), 0.72, 0.86)
    ecrire(p, ("Flocon", "Biscotte", "Pollen")[k], lambda u, z, x=x: V(x + u, -W - 0.308, 1.985 + z), 0.105, hx("8a5230"), 0.2)
    k < 2 and fer_a_cheval(p, (x + 1.15, -W - 0.13, 1.62), np.eye(3), 0.11)
    paille(p, (x, -W - 0.55, 0.02), 0.55, 26)
trou(p, (L + 0.12, 0, 0.22), (1, 0), 0.72, 1.0, CREM, False)
paille(p, (L + 0.55, 0, 0.02), 0.6, 30)
fenetre(p, (L * 1.07, 0, 3.15), (1, 0), 0.26, 0.28, CREM, False)
# la mangeoire de bois, l'abreuvoir de pierre, les bottes de paille
for s in (-1, 1):
    p.bloc((-1.15, -W - 0.75 + s * 0.23, 0.38), (0.64, 0.022, 0.15), BOIS * 1.1, 0.010, rot(-s * 14, 0, 0))
    p.bloc((-1.15 + s * 0.62, -W - 0.75, 0.38), (0.022, 0.22, 0.15), BOIS * 1.0, 0.010)
    for q in (-1, 1):
        p.bloc((-1.15 + s * 0.52, -W - 0.75 + q * 0.17, 0.14), (0.035, 0.035, 0.17), BOISF * 1.1, 0.010)
gerbe(p, (-1.38, -W - 0.75, 0.34), 0.34, 0.16, 22)
gerbe(p, (-0.95, -W - 0.75, 0.34), 0.30, 0.17, 22, PAILLE * 1.06)
for s in (-1, 1):
    p.bloc((1.15, -W - 0.75 + s * 0.20, 0.32), (0.62, 0.055, 0.20), PIERRE * 1.02, 0.030)
    p.bloc((1.15 + s * 0.58, -W - 0.75, 0.32), (0.055, 0.24, 0.20), PIERRE * 0.96, 0.030)
p.bloc((1.15, -W - 0.75, 0.14), (0.60, 0.22, 0.06), PIERRE * 0.9, 0.02)
p.bloc((1.15, -W - 0.75, 0.44), (0.54, 0.16, 0.012), hx("7fd4e6"), 0, var=0, mat="uni")
for x, y, z, a in ((-3.05, -W - 0.72, 0.24, 6), (3.30, -W - 0.70, 0.24, -8), (3.22, -W - 0.66, 0.70, 14)):
    R = rot(0, 0, a)
    p.bloc((x, y, z), (0.38, 0.23, 0.225), PAILLE, 0.045, R, mat="paille", jeu=0.05)
    for q in (-0.17, 0.17):
        p.bloc(V(x, y, z) + R @ V(q, 0, 0), (0.014, 0.236, 0.231), hx("c98f3c"), 0.006, R, mat="paille")
    paille(p, (x, y - 0.3, 0.02), 0.35, 8)
lanterne(p, (L + 0.52, 1.18, 1.86), (-1, 0))
# la fourche, la pelle et un licou pendus au pignon
for y, d in ((-1.25, 5), (-1.48, -4)):
    R = rot(d, 7, 0)
    o = V(L + 0.36, y, 0.02)
    p.tour(o, [(0.024, 0.25), (0.022, 1.65)], BOIS * 1.25, 8, R)
    if d > 0:
        for q in (-1, 0, 1):
            tige(p, [o + R @ V(0, q * 0.02, 0.28), o + R @ V(0, q * 0.085, 0.20), o + R @ V(0, q * 0.085, 0.0)], (0.013, 0.012, 0.004), FERC, 5, "fer")
    else:
        p.bloc(o + R @ V(0, 0, 0.13), (0.012, 0.105, 0.14), FERC, 0.010, R)
corde(p, [(L + 0.22, 1.62 + 0.13 * cos(t), 1.45 + 0.22 * sin(t)) for t in np.linspace(0, 4 * pi, 34)], 0.016)
clou(p, (L + 0.24, 1.62, 1.69), rot(0, 0, 90), 0.03, FERC)
p.fin()
# --- grange rouge
p = Piece("Grange")
L, W, H, Ht = 3.3, 2.5, 3.1, 2.7
murs(p, L, W, H, Ht, 0.6, ROUGE, nu=True)
planches(p, L, W, 0.4, 2.95, ROUGE)
toit(p, L, W, H, Ht, hx("93639a"), 0.6, 9, 0.46)
trou(p, (L + 0.14, 0, 0.2), (1, 0), 1.15, 1.18, CREM, False)
p.bloc((L + 0.36, 0, 2.70), (0.030, 2.75, 0.045), FER, 0.010)  # le rail des portes
for s in (-1, 1):
    y = s * 1.95
    for i in range(6):
        p.bloc((L + 0.30, y - 0.60 + i * 0.24, 1.38), (0.036, 0.114, 1.12), ROUGE * J.uniform(0.88, 1.02), 0.010, var=0, mat="bois")
    for q in (-1, 1):
        p.bloc((L + 0.36, y, 1.38), (0.020, 1.22, 0.055), CREM, 0.010, rot(q * 57, 0, 0), mat="bois")
        p.bloc((L + 0.365, y + q * 0.67, 1.38), (0.026, 0.055, 1.12), CREM, 0.012, mat="bois")
        p.tour((L + 0.40, y + q * 0.42, 2.70), [(0.085, 0), (0.085, 0.03), (0.03, 0.045)], FERC, 14, rot(0, 90, 0), mat="fer")
        p.bloc((L + 0.41, y + q * 0.42, 2.58), (0.010, 0.028, 0.14), FER, 0.004)
    for z in (0.32, 2.44):
        p.bloc((L + 0.37, y, z), (0.028, 0.72, 0.065), CREM, 0.012, mat="bois")
    tige(p, [(L + 0.40, y - s * 0.52, 1.18), (L + 0.47, y - s * 0.52, 1.22), (L + 0.47, y - s * 0.52, 1.50), (L + 0.40, y - s * 0.52, 1.54)], 0.014, NUIT, 6, "fer")
# la porte du fenil, sa poutre et sa poulie
trou(p, (L * 1.07 + 0.04, 0, 3.35), (1, 0), 0.44, 0.44, CREM, False)
p.bloc((L * 1.07 + 0.34, 0, 4.62), (0.52, 0.055, 0.060), BOISF * 1.2, 0.014)
p.tour((L * 1.07 + 0.72, -0.03, 4.44), [(0.085, 0), (0.060, 0.02), (0.060, 0.04), (0.085, 0.06)], BOIS * 1.2, 14, rot(-90, 0, 0))
corde(p, [(L * 1.07 + 0.72 + 0.075, 0, 4.44 - 0.24 * k) for k in range(11)], 0.017)
corde(p, rond((L * 1.07 + 0.795, 0, 1.98), 0.07, 10), 0.017)
p.bloc((L * 1.07 + 0.18, 0, 3.44), (0.16, 0.38, 0.10), PAILLE, 0.045, mat="paille")
paille(p, (L * 1.07 + 0.24, 0, 3.52), 0.32, 26)
gerbe(p, (L + 0.75, 1.32, 0.0), 0.62, 0.22, 34)
gerbe(p, (L + 0.62, -1.36, 0.0), 0.56, 0.20, 30, PAILLE * 1.05)
paille(p, (L + 0.9, 0, 0.02), 1.1, 60)
for s in (-1, 1):
    fenetre(p, (0, s * (W * 1.05 + 0.08), 1.7), (0, s), 0.36, 0.36, CREM, False)
    for x in (-2.0, 2.0):
        fer_a_cheval(p, (x, s * (W * 1.05 + 0.10), 1.9), rot(0, 0, 0 if s < 0 else 180), 0.11)
lanterne(p, (L + 0.72, 2.92, 2.10), (-1, 0))
# la girouette : un coq
zt = H + Ht - 0.1
p.tour((0, 0, zt), [(0.10, 0), (0.06, 0.12), (0.040, 0.18), (0.030, 0.95)], NUIT, 9, mat="fer")
for a, l in ((0, "E"), (90, "N"), (180, "O"), (270, "S")):
    d = rot(0, 0, a) @ V(1, 0, 0)
    tige(p, [V(0, 0, zt + 0.42), d * 0.34 + V(0, 0, zt + 0.42)], 0.012, NUIT, 5, "fer")
    ecrire(p, l, lambda x, z, d=d: d * (0.42 + x) + V(0, 0, zt + 0.42 + z), 0.12, ORR, 0.2, mat="fer")
    ecrire(p, l, lambda x, z, d=d: d * (0.42 - x) + V(0, 0, zt + 0.42 + z), 0.12, ORR, 0.2, mat="fer")
COQ = [(-0.40, 0.30), (-0.46, 0.14), (-0.30, 0.02), (-0.12, -0.10), (0.08, -0.12), (0.22, 0.0), (0.27, 0.16), (0.40, 0.17), (0.29, 0.25), (0.24, 0.36), (0.15, 0.30), (0.10, 0.12), (-0.06, 0.06), (-0.20, 0.16), (-0.26, 0.34)]
c0 = V(0, 0, zt + 0.98)
deux_faces(p, [c0 + V(x, 0, z) for x, z in COQ] + [c0 + V(0.02, 0, 0.0), c0 + V(0.20, 0, 0.18), c0 + V(-0.28, 0, 0.12)], [(3, 4, 15), (4, 5, 15), (5, 6, 16, 15), (6, 8, 16), (6, 7, 8), (8, 9, 10, 16), (10, 11, 15, 16), (11, 12, 15), (12, 3, 15), (12, 13, 17, 3), (3, 17, 2), (17, 13, 14, 0), (17, 0, 1), (17, 1, 2)], ORR, "fer", 1.0)
deux_faces(p, [c0 + V(x, 0.004, z) for x, z in ((0.15, 0.31), (0.17, 0.42), (0.21, 0.37), (0.25, 0.42), (0.25, 0.35))], [(0, 1, 2), (0, 2, 4), (2, 3, 4)], TUILE, "fer", 1.0)
p.fin()
# --- cabanon de rondins
p = Piece("Cabanon")
L, W, H, Ht = 1.45, 1.3, 1.9, 1.5
murs(p, L, W, H, Ht, 0.42, BOIS * 0.8, 0.25)
for i in range(6):
    z = 0.42 + i * 0.28
    for s in (-1, 1):
        o = 0.0 if i % 2 else 0.02
        i < 5 and p.tour(
            (-(L + 0.32), s * (W * 1.02 + 0.04 + o), z),
            [(0.13, 0), (0.15, 0.05), (0.15, 2 * L + 0.59), (0.13, 2 * L + 0.64)],
            [hx("e0b076")] + [(BOIS, BOIS * 1.12)[i % 2]] * 2 + [hx("e0b076")],
            12,
            rot(0, 90, 0),
        )
        # celles des pignons raccourcissent à mesure que le toit descend sur elles
        e = W + 0.32
        while sous_toit(L, W, H, Ht, 0.42, L * 1.02, e) < z + 0.05:
            e -= 0.01
        p.tour(
            (s * (L * 1.02 + 0.04 + o), e, z + 0.02),
            [(0.13, 0), (0.15, 0.05), (0.15, 2 * e - 0.05), (0.13, 2 * e)],
            [hx("e0b076")] + [(BOIS * 1.1, BOIS)[i % 2]] * 2 + [hx("e0b076")],
            12,
            rot(90, 0, 0),
        )
toit(p, L, W, H, Ht, hx("6cae5a"), 0.42, 6, 0.40)
p.bloc((L + 0.22, 0, 0.95), (0.05, 0.62, 0.92), BOISF, 0.03)
porte(p, (L + 0.22, 0, 0.18), (1, 0), 0.38, 0.66, hx("f2a33c"))
fenetre(p, (0, -W - 0.22, 1.2), (0, -1), 0.27, 0.27, hx("f2a33c"))
fenetre(p, (0, W + 0.22, 1.2), (0, 1), 0.27, 0.27, hx("f2a33c"))
cheminee(p, -0.6, -0.5, 2.7, 0.6)
lanterne(p, (L + 0.62, 0.74, 1.46), (-1, 0))
for i in range(7):
    p.tour(
        (-L - 0.75, -0.7 + 0.26 * (i % 4) + 0.13 * (i // 4), 0.14 + 0.23 * (i // 4)),
        [(0.10, -0.28), (0.12, -0.26), (0.12, 0.26), (0.10, 0.28)],
        [hx("e0b076"), BOIS * 1.1, BOIS * 1.1, hx("e0b076")],
        10,
        rot(0, 90, 0),
        var=0.1,
    )
p.fin()
# --- kiosque à musique
p = Piece("Kiosque")
p.tour((0, 0, -0.3), [(2.32, 0), (2.28, 0.62)], PIERRE * 0.85, 24)
for j_, (z, q, ht, n) in enumerate(((-0.06, 2.34, 0.20, 18), (0.25, 2.24, 0.09, 22))):
    for i in range(n):
        a = (i + 0.5 * j_) / n * 2 * pi
        p.bloc((q * cos(a), q * sin(a), z), (0.11, pi * q / n - 0.012, ht), PIERRE * J.uniform(0.94, 1.08), 0.034, rot(0, 0, np.degrees(a)), var=0)
p.tour((0, 0, 0.33), [(2.2, 0), (2.2, 0.05)], BOISF, 24)
plancher(p, 2.22, 0.375, 0.018, 0.29, BOIS)
for i in range(8):
    a = (i + 0.5) / 8 * 2 * pi
    c = (1.98 * cos(a), 1.98 * sin(a))
    p.tour((*c, 0.38), [(0.13, 0), (0.13, 0.08), (0.085, 0.13), (0.075, 0.30), (0.062, 0.45), (0.058, 1.75), (0.075, 1.82), (0.062, 1.88), (0.10, 1.98), (0.14, 2.10), (0.14, 2.2)], [CREM] * 5 + [CREM, ORR, CREM, CREM, CREM, CREM], 14, mat="uni")
    b2 = a + pi / 8
    q = 1.98 * cos(pi / 8)
    if i not in (7, 0):
        for z in (0.56, 1.12):
            p.bloc((q * cos(b2), q * sin(b2), z), (0.042, 0.70, 0.045), TEAL, 0.018, rot(0, 0, np.degrees(b2)), mat="bois")
        for k in range(5):  # des balustres tournés
            u = -0.52 + k * 0.26
            p.tour((q * cos(b2) - u * sin(b2), q * sin(b2) + u * cos(b2), 0.59), [(0.026, 0), (0.026, 0.05), (0.045, 0.15), (0.040, 0.21), (0.020, 0.30), (0.030, 0.42), (0.026, 0.50)], CREM, 9, mat="uni")
    # la frise : un arc de bois découpé entre deux poteaux
    T = np.linspace(-0.68, 0.68, 13)
    o = lambda u, z, e: V((q + e) * cos(b2) - u * sin(b2), (q + e) * sin(b2) + u * cos(b2), z)
    haut, bas = 2.56, lambda u: 2.44 - 0.26 * (abs(u) / 0.68) ** 2.2
    for e, sg in ((0.03, 1), (-0.03, -1)):
        P = [o(u, haut, e) for u in T] + [o(u, bas(u), e) for u in T]
        F = [(k, 13 + k, 14 + k, 1 + k) for k in range(12)]
        p.ajout(P, F if sg > 0 else [f[::-1] for f in F], TEAL * 1.05, 0, "bois")
    p.ajout([o(u, bas(u), e) for e in (0.03, -0.03) for u in T], [(k + 1, k, 13 + k, 14 + k) for k in range(12)], TEAL * 0.8, 0, "bois")
n = 24
for j_ in range(8):
    f0 = j_ / 8
    f1 = min(1, (j_ + 1.35) / 8)
    R = lambda q: 2.65 * (1 - q) ** 0.9 + 0.02
    Z = lambda q: 2.55 + 1.35 * q**1.3
    for i in range(n):
        a = (i + 0.5 * (j_ % 2)) / n * 2 * pi
        d = pi / n * 0.97
        t = np.clip((hx("d9546a"), CREM)[i // 3 % 2] * (1 + G.uniform(-0.05, 0.05)), 0, 1)
        P, C = [], []
        for e, m in ((0.0, 1.0), (-0.05, 0.72)):
            for x, b in ((-1, 1), (0, 1), (1, 1), (1, 0.25), (0.6, 0.06), (0, 0), (-0.6, 0.06), (-1, 0.25)):
                g = f0 + (f1 - f0) * b
                q = R(g) + (0.016 * (1 - x * x) if e == 0 else 0)
                P.append((q * cos(a + x * d), q * sin(a + x * d), Z(g) + 0.06 * (1 - b) + 0.02 + e))
                C.append(t * m * (0.94 if b > 0.9 else (1.03 if b > 0.2 else 1.10)))
        p.ajout(P, [(5, 4, 3, 2, 1), (7, 6, 5, 1, 0)] + [((q + 1) % 8, q, 8 + q, 8 + (q + 1) % 8) for q in range(3, 7)], np.clip(C, 0, 1), 0, "uni")
p.tour((0, 0, 2.52), [(2.45, 0), (0.1, 1.3)], BOISF, 24)
p.tour((0, 0, 3.85), [(0.14, 0), (0.22, 0.10), (0.14, 0.24), (0.07, 0.30), (0.09, 0.38), (0, 0.50)], ORR, 16, mat="fer")
for i in range(16):  # des lampions ronds sous l'avant-toit
    a = i / 16 * 2 * pi
    c = V(2.38 * cos(a), 2.38 * sin(a), 2.36)
    ton = (hx("ffd45a"), hx("ff8f7a"), hx("7fd6c2"))[i % 3]
    p.tour(c, [(0.03, 0), (0.085, 0.04), (0.105, 0.10), (0.085, 0.16), (0.03, 0.20)], [ton * 0.9, ton, np.clip(ton * 1.1, 0, 1), ton, ton * 0.9], 12, mat="uni")
    p.tour(c, [(0.04, 0.195), (0.04, 0.225)], NUIT, 8)
for k in range(2):
    p.bloc((2.62 + 0.36 * k, 0, 0.18 - 0.17 * k), (0.24, 0.72 + 0.08 * k, 0.10), PIERRE * (1.05 - 0.05 * k), 0.035)
# un pupitre, une contrebasse oubliée
p.tour((0.35, 0.10, 0.39), [(0.16, 0), (0.14, 0.03), (0.022, 0.06), (0.020, 0.92)], NUIT, 10, mat="fer")
p.bloc((0.33, 0.10, 1.38), (0.018, 0.22, 0.15), BOIS * 1.2, 0.010, rot(0, 22, 0))
p.bloc((0.305, 0.10, 1.395), (0.004, 0.17, 0.11), CREM, 0.002, rot(0, 22, 0), mat="uni")
p.forme(lambda q: smin(smin(ellip((-0.75, -0.55, 0.78), (0.13, 0.30, 0.34))(q), ellip((-0.75, -0.55, 1.20), (0.12, 0.23, 0.24))(q), 0.10), cone((-0.75, -0.55, 1.35), (-0.75, -0.55, 2.0), 0.045, 0.035)(q), 0.03), (-1.0, -0.95, 0.36), (-0.5, -0.15, 2.12), 0.05, hx("b9642f"), 900, "bois")
for q in (-0.03, 0, 0.03):
    tige(p, [(-0.605, -0.55 + q, 0.72), (-0.66, -0.55 + q * 0.7, 1.95)], 0.006, CREM, 4, "uni")
p.bloc((-0.60, -0.55, 0.80), (0.012, 0.085, 0.030), hx("e0b076"), 0.006)
p.fin()
p = Piece("Puits")
p.tour((0, 0, -0.3), [(0.92, 0), (0.92, 1.05), (0.72, 1.05), (0.72, 0.6)], PIERRE * 0.75, 24)
for k in range(4):  # quatre assises de grosses pierres rondes
    for i in range(12):
        a = (i + 0.5 * (k % 2)) / 12 * 2 * pi
        p.bloc((0.93 * cos(a), 0.93 * sin(a), -0.02 + 0.20 * k), (0.095, 0.235, 0.095), PIERRE * J.uniform(0.94, 1.10), 0.045, rot(0, 0, np.degrees(a)), var=0, jeu=0.08)
for i in range(11):
    a = i / 11 * 2 * pi
    p.bloc((0.88 * cos(a), 0.88 * sin(a), 0.80), (0.19, 0.245, 0.055), PIERRE * J.uniform(1.03, 1.15), 0.028, rot(0, 0, np.degrees(a)), var=0)
p.tour((0, 0, 0.52), [(0.73, 0), (0.73, 0.02)], hx("4aa8d0"), 24, mat="uni")
for s in (-1, 1):
    p.bloc((0, s * 0.86, 1.5), (0.075, 0.075, 0.80), BOISF * 1.1, 0.022)
    for q in (-1, 1):
        p.bloc((q * 0.20, s * 0.86, 2.06), (0.16, 0.040, 0.040), BOISF * 1.3, 0.012, rot(0, -q * 42, 0))
p.tour((0, 1.02, 1.75), [(0.07, 0), (0.07, 2.04)], BOIS, 12, rot(90, 0, 0))
corde(p, [(0.105 * cos(t), 0.34 - 0.62 * t / 38, 1.75 + 0.105 * sin(t)) for t in np.linspace(0, 38, 90)], 0.028)
for a, b in (((0, 1.02, 1.75), (0.24, 1.02, 1.75)), ((0.24, 1.02, 1.75), (0.24, 1.22, 1.75))):  # la manivelle
    tige(p, [a, b], 0.026, FERC, 8, "fer")
corde(p, [(0.10, -0.02, 1.74 - 0.10 * k) for k in range(5)], 0.020)
p.tour((0.10, -0.02, 0.96), [(0.13, 0), (0.175, 0.30), (0.150, 0.30), (0.12, 0.05)], BOIS * 1.15, 14)
for z in (0.06, 0.22):
    p.tour((0.10, -0.02, 0.96 + z), [(0.135 + 0.15 * z, 0), (0.150 + 0.15 * z, 0.012), (0.135 + 0.15 * z, 0.045)], FER, 14)
tige(p, [(0.10, -0.02 + 0.16 * cos(t), 1.25 + 0.14 * sin(t)) for t in np.linspace(0, pi, 9)], 0.012, FERC, 6, "fer")
toit(p, 0.55, 0.75, 2.35, 0.75, TEAL, 0.35, 4, 0.34)
for k in range(3):
    fleur(p, (1.02 * cos(0.7 + k * 0.35), 1.02 * sin(0.7 + k * 0.35), 0.16), 0.075, (hx("ff7f9e"), hx("ffd45a"), hx("ffffff"))[k], 5, rot(0, 0, 40 + k * 20) @ rot(0, 55, 0))
p.fin()
p = Piece("Foin")
# une botte ronde : la spirale enroulée sur les deux faces, deux liens de corde, quelques mèches qui dépassent
n, P, C = 40, [], []
prof = ((-0.55, 0.585), (-0.53, 0.640), (-0.47, 0.665), (0.0, 0.672), (0.47, 0.665), (0.53, 0.640), (0.55, 0.585))
for y, q in prof:
    for i in range(n):
        a = i / n * 2 * pi
        e = q * (1 + 0.010 * sin(a * 9 + y * 5))
        P.append((e * cos(a), y, 0.62 + e * sin(a)))
        C.append(PAILLE * (1.0 + 0.05 * sin(a * 9 + y * 5)))
p.ajout(P, [(j_ * n + i, (j_ + 1) * n + i, (j_ + 1) * n + (i + 1) % n, j_ * n + (i + 1) % n) for j_ in range(6) for i in range(n)], np.clip(C, 0, 1), 0, "paille", [(q[1], np.arctan2(q[2] - 0.62, q[0]) * 0.6) for q in P])
for s in (-1, 1):
    p.tour((0, s * 0.545, 0.62), [(0.60, 0), (0.60, 0.01)], PAILLE * 0.88, n, rot(-90 * s, 0, 0), mat="paille")
    T = np.linspace(0, 1, 110)
    a = T * 2 * pi * 5.2
    tige(p, [((0.045 + 0.52 * t) * cos(b * s), s * 0.562, 0.62 + (0.045 + 0.52 * t) * sin(b * s)) for t, b in zip(T, a)], 0.036, PAILLE * 1.04, 6, "paille")
for y in (-0.25, 0.25):
    corde(p, [(0.680 * cos(a), y, 0.62 + 0.680 * sin(a)) for a in np.linspace(0, 2 * pi, 44)], 0.028, hx("c98f3c"), 6)
for i in range(16):
    a, y = J.uniform(0, 2 * pi), J.uniform(-0.5, 0.5)
    o, d = V(0.655 * cos(a), y, 0.62 + 0.655 * sin(a)), V(cos(a + 0.9), J.uniform(-0.4, 0.4), sin(a + 0.9))
    tige(p, [o, o + d * 0.09, o + d * 0.16 + V(0, 0, -0.02)], (0.020, 0.016, 0.004), PAILLE * J.uniform(0.95, 1.12), 5, "paille")
p.fin(50)
p = Piece("Linge")
for s in (-1, 1):
    p.tour((0, s * 2.2, -0.2), [(0.085, 0), (0.075, 0.25), (0.055, 2.25), (0.07, 2.30), (0.03, 2.36)], BOISF * 1.1, 10)
    p.bloc((0, s * 2.2, 2.02), (0.33, 0.045, 0.045), BOISF * 1.2, 0.014)
    for q in (-1, 1):
        p.bloc((q * 0.15, s * 2.2, 1.88), (0.135, 0.028, 0.028), BOISF * 1.3, 0.008, rot(0, q * 42, 0))
        p.tour((q * 0.27, s * 2.2, 2.065), [(0.02, 0), (0.035, 0.02), (0.02, 0.05)], LAITON, 8, mat="fer")
zc = lambda y: 1.98 - 0.22 * (1 - (y / 2.2) ** 2)
corde(p, [(0, y, zc(y)) for y in np.linspace(-2.2, 2.2, 30)], 0.013, CREM * 0.95, 5)
RAY = hx("ffffff")
for i, (y, l, h, c, motif) in enumerate(
    (
        (-1.55, 0.36, 0.55, hx("7fd6c2"), "raies"),
        (-0.72, 0.30, 0.42, hx("ff8f7a"), "pois"),
        (0.02, 0.33, 0.62, CREM, "bord"),
        (0.78, 0.26, 0.40, hx("ffd45a"), "uni"),
        (1.5, 0.35, 0.52, hx("b59cf0"), "raies"),
    )
):
    na, nb = 15, 13  # assez de points pour que le tissu tombe en plis ronds
    P, C = [], []
    for a in range(na + 1):
        for b in range(nb + 1):
            t, u = a / na, b / nb
            yy = y - l + 2 * l * u
            zz = zc(yy) - h * 1.8 * t - 0.030 * sin(u * pi * 2) ** 2 * (1 - t)
            P.append((0.05 * sin(t * 3 + i) * t + 0.045 * sin(u * 9.5 + i * 2) * (0.25 + t), yy + 0.02 * sin(t * 4 + i) * t, zz))
            k = c
            if motif == "raies" and (a // 2) % 3 == 1:
                k = RAY
            if motif == "bord" and (a in (12, 13) or b in (1, nb - 1)):
                k = hx("ee6a4c")
            if motif == "pois" and (a % 4 == 2) and (b + (a // 4) * 2) % 4 == 1:
                k = CREM
            C.append(k)
    deux_faces(p, P, [(a * (nb + 1) + b, (a + 1) * (nb + 1) + b, (a + 1) * (nb + 1) + b + 1, a * (nb + 1) + b + 1) for a in range(na) for b in range(nb)], np.array(C), "tissu", 0.92)
    for s in (-0.78, 0.78):
        p.bloc((0, y + s * l, zc(y + s * l) - 0.01), (0.026, 0.020, 0.062), BOIS * 1.4, 0.010)
m = V(0.42, -1.05, 0.0)  # le panier de linge
for k in range(5):
    corde(p, rond(m + V(0, 0, 0.05 + 0.062 * k), 0.215 + 0.014 * k, 20), 0.036, hx("d9a860") * (1 + 0.06 * (k % 2)), 6)
p.tour(m, [(0.20, 0), (0.22, 0.03)], hx("b07f44"), 16, mat="paille")
for k, c in enumerate((CREM, hx("7fd6c2"), hx("ff8f7a"))):
    p.forme(ellip(m + V(0.09 * cos(k * 2.1), 0.09 * sin(k * 2.1), 0.30), (0.13, 0.12, 0.07)), m + V(-0.3, -0.3, 0.18), m + V(0.3, 0.3, 0.42), 0.035, c, 260, "tissu")
p.fin(60)
p = Piece("Fanions")
for s in (-1, 1):
    p.tour((0, s * 3.2, -0.3), [(0.10, 0), (0.09, 0.32), (0.06, 0.40), (0.052, 3.3)], BOISF * 1.1, 10)
    p.tour((0, s * 3.2, 3.0), [(0.05, 0), (0.10, 0.05), (0.12, 0.12), (0.08, 0.20), (0, 0.26)], ORR, 12, mat="fer")
    for k in range(9):  # un ruban enroulé autour du mât
        a = np.linspace(0, 1, 6)
        z0 = 0.35 + k * 0.29
        Q = [[V(0.072 * cos(2 * pi * t + k), s * 3.2 + 0.072 * sin(2 * pi * t + k), z0 + 0.145 * t + e) for e in (0, 0.075)] for t in np.linspace(0, 1, 9)]
        bande(p, Q, (hx("ff8f7a"), CREM)[k % 2], mat="tissu")
zf = lambda y: 2.95 - 0.55 * (1 - (y / 3.2) ** 2)
corde(p, [(0, y, zf(y)) for y in np.linspace(-3.2, 3.2, 40)], 0.018, CREM * 0.95, 5)
for i in range(16):
    a, b = -3.2 + i * 0.4 + 0.035, -3.2 + (i + 1) * 0.4 - 0.035
    c = (hx("ff8f7a"), hx("ffd45a"), hx("7fd6c2"), hx("b59cf0"), CREM)[i % 5]
    n = 7
    P, C = [], []
    for k in range(n):  # le fanion se creuse au vent, un galon clair au bord
        t = k / (n - 1)
        for q in np.linspace(-1, 1, 5):
            yy = (a + b) / 2 + q * (b - a) / 2 * (1 - t) ** 0.92
            P.append((0.10 * sin(t * 2.6 + i * 1.7) * t + 0.020 * cos(q * 3) * t, yy, zf(yy) - 0.44 * t))
            C.append(c if abs(q) < 0.9 else np.clip(c * 1.12 + 0.06, 0, 1))
    deux_faces(p, P, [(k * 5 + q, (k + 1) * 5 + q, (k + 1) * 5 + q + 1, k * 5 + q + 1) for k in range(n - 1) for q in range(4)], np.array(C), "tissu", 0.92)
p.fin()
p = Piece("Potager")
# un carré bordé de planches, trois sillons : carottes, choux, betteraves, chacun son étiquette
for s in (-1, 1):
    p.bloc((0, s * 1.48, -0.03), (2.02, 0.035, 0.24), BOIS * 1.05, 0.012)
    p.bloc((s * 2.02, 0, -0.03), (0.035, 1.48, 0.24), BOIS * 1.12, 0.012)
    for q in (-1, 1):
        p.bloc((s * 2.02, q * 1.48, 0.0), (0.06, 0.06, 0.30), BOISF * 1.2, 0.016)
for k in range(3):
    p.forme(
        lambda q, k=k: smax(
            np.hypot((q[..., 1] + 0.95 - k * 0.95), (q[..., 2] + 0.10) * 1.4) - 0.40 + 0.028 * np.sin(q[..., 0] * 7 + k) * np.sin(q[..., 1] * 11), np.abs(q[..., 0]) - 1.9, 0.12
        ),
        (-2.0, -1.45 + k * 0.95, -0.4),
        (2.0, -0.45 + k * 0.95, 0.35),
        0.065,
        lambda P: hx("8f5f42") * (0.92 + 0.5 * np.clip(P[:, 2:], 0, 0.25)),
        1300,
        "uni",
    )
    for i in range(7):
        c = V(-1.5 + i * 0.5, -0.95 + k * 0.95, 0.20)
        if k == 1:  # un chou : trois couronnes de feuilles rondes autour d'une boule
            p.forme(ellip(c + V(0, 0, 0.10), (0.125, 0.125, 0.115)), c - 0.1 + V(-0.08, -0.08, 0), c + V(0.18, 0.18, 0.26), 0.045, hx("b9e57a"), 200, "uni")
            for m, (nf, e, inc, z) in enumerate(((7, 0.24, 20, 0.02), (6, 0.21, 45, 0.05), (5, 0.17, 66, 0.07))):
                for q in range(nf):
                    R0 = rot(0, 0, 360 / nf * q + 25 * m + i * 17) @ rot(0, -inc, 0)
                    O = [(0.02, 0)] + [(0.55 + 0.45 * cos(t), 0.46 * sin(t)) for t in np.linspace(-2.3, 2.3, 9)]
                    P = [c + V(0, 0, z) + R0 @ (V(x, y, 0.35 * x * x + 0.5 * y * y) * e) for x, y in O] + [c + V(0, 0, z) + R0 @ (V(0.6, 0, 0.06) * e)]
                    ton = (hx("5fae3f"), hx("7cc850"), hx("9cd964"))[m]
                    deux_faces(p, P, [(a, (a + 1) % 10, 10) for a in range(10)], np.array([ton * 0.9] + [np.clip(ton * 1.12, 0, 1)] * 9 + [ton * 0.92]), "uni")
        else:
            col = (hx("ff7a3c"), 0, hx("a8489a"))[k]
            p.tour(c + V(0, 0, -0.08), [(0.03, 0), (0.085, 0.06), (0.095, 0.13), (0.070, 0.18), (0.02, 0.20)], [col * 0.85, col, col * 1.05, col * 1.12, col], 12, mat="uni")
            for q in range(6):  # des fanes souples, rondes au bout
                a = q * 1.05 + i
                d = V(cos(a), sin(a), 0)
                h = 0.30 + 0.05 * (q % 2)
                o = c + V(0, 0, 0.10)
                P = [o - V(-d[1], d[0], 0) * 0.018, o + V(-d[1], d[0], 0) * 0.018]
                for t, l in ((0.45, 0.034), (0.80, 0.055), (0.98, 0.036)):
                    m = o + d * (0.17 * t * t) + V(0, 0, h * t - 0.05 * t**3)
                    P += [m - V(-d[1], d[0], 0) * l, m + V(-d[1], d[0], 0) * l]
                ton = hx("58ad45") if k == 0 else hx("4f9a5a")
                deux_faces(p, P, [(g, g + 1, g + 3, g + 2) for g in (0, 2, 4)], np.array([ton * 0.8] * 2 + [ton] * 2 + [ton * 1.2] * 2 + [ton * 1.3] * 2) if k == 0 else np.array([hx("c04a7a")] * 2 + [ton] * 4 + [ton * 1.2] * 2), "uni")
    etiquette(p, (1.86, -0.95 + k * 0.95, 0.30), ("Carottes", "Choux", "Betteraves")[k], 0.080, rot(0, 0, 90))
p.tour((-1.72, 1.20, 0.10), [(0.10, 0), (0.105, 0.02), (0.13, 0.20), (0.145, 0.21), (0.145, 0.25), (0.115, 0.25), (0.10, 0.12)], TUILE, 14, mat="uni")
p.fin()
# le mouton a son propre générateur, mouton.py ; ces tirages gardent les mêmes nuances aux pièces suivantes
J.uniform(size=50)
G.uniform(size=12)
exec(open(D + "/decor4.py").read()) if __import__("os").path.exists(D + "/decor4.py") else None
bpy.ops.export_scene.gltf(
    filepath=D + "/../../jeu/modeles/decor3.glb",
    export_format="GLB",
    export_vertex_color="ACTIVE",
    export_all_vertex_colors=False,
)
print("DECOR3", {o.name: len(o.data.polygons) for o in bpy.data.objects if o.type == "MESH"})
