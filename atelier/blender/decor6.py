"""La glissade, la pluie, les journées des habitants, les correspondances et la fête : decor6.glb
Les objets tenus ont leur origine là où la patte les prend."""

import sys

D = sys.argv[sys.argv.index("--") + 1]
sys.path.insert(0, D)
exec(open(D + "/outils_decor.py").read())  # partagé tel quel, avec ses variables
_s = open(D + "/decor4.py").read()  # le lampion et la feuille d'érable viennent de Flanelle
exec(_s[_s.index("def feuille(") : _s.index("# --- maison-citrouille")])
exec(_s[_s.index("def lampion(") : _s.index("BRUN = hx")])
ORA, ORF, PRU, LIE, MOUT, VERTF, BRUN = map(hx, ("f58a2e", "d9601f", "7a3f7f", "b03a4a", "f2c14e", "7f9f3a", "6a4454"))
ROSE, LAGON, CIEL, CORAIL = map(hx, ("ff9fbe", "1f97a8", "8fd3f5", "ee5f45"))


def fanion(p, a, b, c, col, n=5, mat="tissu"):
    """un triangle de toile un peu gonflé, deux faces"""
    a, b, c = V(*a), V(*b), V(*c)
    P, F, C, idx = [], [], [], {}
    nor = np.cross(b - a, c - a)
    nor /= np.linalg.norm(nor) + 1e-9
    for u in range(n + 1):
        for v in range(n + 1 - u):
            s_, t = u / n, v / n
            idx[u, v] = len(P)
            P.append(a * (1 - s_ - t) + b * s_ + c * t + nor * 0.05 * sin(pi * min(1, s_ + t)) * sin(3 * (s_ + t)))
            C.append(np.clip(col * (1.0 + 0.08 * sin(6 * (s_ + t))), 0, 1))
    for u in range(n):
        for v in range(n - u):
            F.append((idx[u, v], idx[u + 1, v], idx[u, v + 1]))
            if v < n - u - 1:
                F.append((idx[u + 1, v], idx[u + 1, v + 1], idx[u, v + 1]))
    deux_faces(p, P, F, np.array(C), mat, 0.9)


def mat_raye(p, x, y, h, c1, c2, r=0.055, z0=-0.3):
    """un mât en sucre d'orge"""
    n, m = 14, 34
    P = [(x + r * cos(i / n * 2 * pi), y + r * sin(i / n * 2 * pi), z0 + (h - z0) * k / m) for k in range(m + 1) for i in range(n)]
    L = [[], []]
    for k in range(m):
        for i in range(n):
            L[int((i / n * 2 + k / m * 9) % 2)].append((k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i))
    p.ajout(P, L[0], c1, 0, "uni")
    p.ajout(P, L[1], c2, 0, "uni")


# --- la glissade : une porte de slalom, une arche de départ, une arche d'arrivée
p = Piece("PorteLuge")
for s in (-1, 1):
    mat_raye(p, s * 1.75, 0, 1.75, CREM, CORAIL if s < 0 else LAGON)
    p.tour((s * 1.75, 0, 1.74), [(0.055, 0), (0.10, 0.04), (0.115, 0.11), (0.07, 0.18), (0, 0.21)], ORR, 14, mat="fer")
    fanion(p, (s * 1.75, 0, 1.66), (s * 1.75, 0, 1.12), (s * 0.95, 0, 1.38), CORAIL if s < 0 else LAGON)
    for i in range(5):
        a = i * 1.26
        p.bloc((s * 1.75 + 0.15 * cos(a), 0.15 * sin(a), 0.02), (0.075, 0.065, 0.06), PIERRE * J.uniform(0.92, 1.08), 0.03, rot(0, 0, np.degrees(a)))
p.fin()
for nom, mot, ton in (("DepartLuge", "Glissade", LAGON), ("ArriveeLuge", "Arrivée", CORAIL)):
    p = Piece(nom)
    for s in (-1, 1):
        p.bloc((s * 2.3, 0, 1.25), (0.115, 0.115, 1.6), BOISF * 1.2, 0.035, rot(0, s * 2.5, 0))
        p.bloc((s * 1.98, 0, 2.38), (0.055, 0.055, 0.42), BOISF * 1.3, 0.018, rot(0, -s * 42, 0))
        corde(p, np.concatenate([rond((s * 2.25, 0, 2.30 + 0.035 * k), 0.165, 11) for k in range(3)]), 0.022)
        p.tour((s * 2.20, 0, 2.84), [(0.10, 0), (0.15, 0.05), (0.13, 0.15), (0.05, 0.22), (0, 0.24)], ORR, 14, mat="fer")
    p.bloc((0, 0, 2.62), (2.45, 0.10, 0.10), BOISF * 1.25, 0.03)
    p.bloc((0, 0, 2.10), (1.42, 0.055, 0.30), ton, 0.04, rot(0, 1.2, 0), mat="bois")
    p.bloc((0, 0, 2.10), (1.36, 0.066, 0.245), ton * 1.14, 0.03, rot(0, 1.2, 0), mat="bois")
    ecrire(p, mot, lambda x, z: V(x, -0.0685, 2.10 + z - 0.02 * x), 0.30, CREM, 0.19)
    ecrire(p, mot, lambda x, z: V(-x, 0.0685, 2.10 + z + 0.02 * x), 0.30, CREM, 0.19)
    for x in (-0.95, 0.95):
        corde(p, [(x, 0, 2.54), (x, 0, 2.38)], 0.02)
    for i in range(9):  # une guirlande de fanions sous la traverse, et au-dessus des feuilles
        x = -1.92 + i * 0.48
        if abs(x) > 1.4 or nom == "ArriveeLuge" and 0:
            continue
        fanion(p, (x - 0.13, -0.11, 2.74), (x + 0.13, -0.11, 2.74), (x, -0.13, 2.96), (CORAIL, MOUT, LAGON, ROSE)[i % 4], 3)
    if nom == "DepartLuge":  # une cape-luge pendue en enseigne
        Q = [[V(2.62 + 0.30 * u * (1 - 0.1 * v), -0.05 + 0.05 * cos(u * 3), 1.95 - 0.95 * v + 0.06 * abs(u)) for u in np.linspace(-1, 1, 9)] for v in np.linspace(0, 1, 7)]
        P = np.array(Q).reshape(-1, 3)
        F = [(i * 9 + k, i * 9 + k + 1, i * 9 + k + 10, i * 9 + k + 9) for i in range(6) for k in range(8)]
        deux_faces(p, P, F, np.array([CREM if 3 < i // 9 < 5 else hx("16869a") for i in range(63)]), "tissu", 0.9)
        p.bloc((2.62, -0.05, 1.97), (0.36, 0.03, 0.03), BOISF * 1.3, 0.01)
        corde(p, [(2.35, 0, 2.2), (2.62, -0.05, 2.0)], 0.016)
    p.feux = [V(s * 2.2, -0.2, 2.6) for s in (-1, 1)]
    p.fin()
# un tremplin de planches : la glissade y décolle
p = Piece("Tremplin")
for i in range(9):
    t = i / 8
    p.bloc((0, 1.3 - 2.6 * t, 0.03 + 0.62 * t**1.7), (1.15, 0.155, 0.035), BOIS * J.uniform(0.98, 1.14), 0.012, rot(-np.degrees(np.arctan(0.62 * 1.7 * t**0.7 / 2.6)), 0, 0), var=0)
for s in (-1, 1):
    tige(p, [(s * 1.0, 1.35 - 2.7 * t, -0.05 + 0.60 * t**1.7) for t in np.linspace(0, 1, 8)], 0.07, BOISF * 1.2, 8, "bois")
    p.bloc((s * 1.0, -1.15, 0.18), (0.07, 0.07, 0.46), BOISF, 0.02)
    mat_raye(p, s * 1.28, -1.25, 1.35, CREM, CORAIL, 0.035)
    fanion(p, (s * 1.28, -1.25, 1.33), (s * 1.28, -1.25, 0.98), (s * 1.80, -1.25, 1.16), MOUT, 4)
p.fin()


# --- les parapluies : huit pans bombés, une canne, un pommeau ; la patte tient la canne
def parapluie(nom, tons, r=0.62, ht=1.02, feuille_=False):
    p = Piece(nom, False)
    n, m = 8, 5
    for i in range(n):
        a0, a1 = i / n * 2 * pi, (i + 1) / n * 2 * pi
        P, C = [], []
        for j in range(m + 1):
            q = j / m
            for k in range(5):
                u = k / 4
                a = a0 + (a1 - a0) * u
                fest = 1 - 0.09 * sin(pi * u) * q**2
                e = r * q * fest
                z = ht + 0.27 * (1 - q**2.1) - 0.05 * sin(pi * u) * q
                P.append((e * cos(a), e * sin(a), z))
                C.append(np.clip(tons[i % len(tons)] * (1.05 - 0.10 * q), 0, 1))
        deux_faces(p, P, [(j * 5 + k, j * 5 + 5 + k, j * 5 + 6 + k, j * 5 + 1 + k) for j in range(m) for k in range(4)], np.array(C), "tissu", 0.78)
        tige(p, [(0, 0, ht + 0.02), (r * 0.55 * cos(a0), r * 0.55 * sin(a0), ht + 0.14)], 0.008, BOISF * 1.3, 4, "uni")
        p.tour((r * cos(a0), r * sin(a0), ht - 0.02), [(0.014, 0), (0.018, 0.02), (0, 0.035)], ORR, 7, mat="fer")
    tige(p, [(0, 0, -0.30), (0, 0, ht + 0.26)], 0.018, BOISF * 1.25, 8, "bois")
    p.tour((0, 0, ht + 0.25), [(0.03, 0), (0.035, 0.03), (0, 0.10)], ORR, 9, mat="fer")
    tige(p, [(0, 0, -0.28), (0.0, 0, -0.36), (0.035, 0, -0.42), (0.085, 0, -0.41), (0.10, 0, -0.35)], 0.024, tons[0] * 0.8, 8, "uni")
    p.fin(40, 0)


parapluie("Parapluie0", (CORAIL, CREM))
parapluie("Parapluie1", (LAGON, hx("bfe9ec")))
parapluie("Parapluie2", (MOUT, hx("ff9a4a")))
parapluie("Parapluie3", (hx("9a7ad8"), hx("e7d9ff")))
p = Piece("ParapluieF", False)  # une grande feuille, pour qui n'a pas de parapluie
R0 = rot(0, 0, 0)
P, C = [], []
for j in range(9):
    t = j / 8
    l = 0.60 * sin(pi * min(1, 0.10 + 0.93 * t) ** 0.8) ** 0.8
    for k in range(7):
        u = k / 3 - 1
        P.append((-0.62 + 1.30 * t, l * u, 1.12 - 0.20 * (2 * t - 0.9) ** 2 - 0.13 * u * u + 0.03 * cos(u * pi * 3)))
        C.append(LIERREC * (1.12 if k == 3 else (1.0 if k % 2 else 0.90)))
deux_faces(p, P, [(j * 7 + k, j * 7 + 7 + k, j * 7 + 8 + k, j * 7 + 1 + k) for j in range(8) for k in range(6)], np.clip(C, 0, 1), "uni", 0.72)
tige(p, [(0.02, 0, -0.32), (0.0, 0, 0.4), (-0.10, 0, 0.85), (-0.30, 0, 1.07)], (0.026, 0.024, 0.020, 0.014), LIERRE, 8, "uni")
p.fin(40, 0)
# --- ce qu'on tient dans la patte
p = Piece("CannePeche", False)
tige(p, [(0, 0.42, -0.22), (0, 0, 0), (0, -0.9, 0.72), (0, -1.55, 1.05), (0, -1.95, 1.12)], (0.026, 0.026, 0.017, 0.010, 0.006), BOIS * 1.1, 8, "bois")
corde(p, np.concatenate([rond((0, 0, 0), 0.034, 9)]), 0.012, CORAIL)
p.tour((0.05, -0.13, 0.06), [(0.055, 0), (0.06, 0.02), (0.06, 0.05), (0.055, 0.07)], FERC, 12, rot(0, 90, 0), mat="fer")
tige(p, [(0, -1.95, 1.12), (0, -2.02, 0.4), (0, -2.05, -0.72)], 0.005, CREM, 4, "uni")
p.tour((0, -2.05, -0.80), [(0.0, 0), (0.045, 0.03), (0.055, 0.07), (0.035, 0.115), (0.01, 0.15)], [CREM, CREM, CORAIL, CORAIL, CORAIL], 12, mat="uni")
p.fin(40, 0)
p = Piece("Arrosoir", False)
p.tour((0, 0, -0.42), [(0.13, 0), (0.145, 0.02), (0.13, 0.24), (0.10, 0.27), (0.085, 0.26), (0.08, 0.12)], LAGON, 18, mat="uni")
for z in (-0.38, -0.20):
    p.tour((0, 0, z), [(0.142, 0), (0.150, 0.012), (0.142, 0.024)], LAGON * 1.25, 18, mat="uni")
tige(p, [(0, -0.12, -0.34), (0, -0.26, -0.26), (0, -0.38, -0.10)], (0.034, 0.026, 0.020), LAGON * 1.1, 9, "uni")
p.tour((0, -0.38, -0.10), [(0.018, 0), (0.065, 0.055), (0.065, 0.07), (0, 0.075)], ORR, 12, rot(38, 0, 0), mat="fer")
tige(p, [(0, 0.12, -0.24), (0, 0.17, -0.08), (0, 0.08, 0.0), (0, -0.04, -0.02), (0, -0.09, -0.16)], 0.016, LAGON * 0.8, 8, "uni")
p.fin(40, 0)
p = Piece("Balai", False)
tige(p, [(0, 0, 0.62), (0, 0, -0.62)], 0.022, BOIS * 1.15, 8, "bois")
corde(p, np.concatenate([rond((0, 0, -0.62 - 0.025 * k), 0.06, 10) for k in range(3)]), 0.014, CORAIL)
for i in range(26):
    a, q = i * 2.4, 0.045 * (i / 26) ** 0.5
    tige(p, [(q * cos(a), q * sin(a), -0.60), (2.2 * q * cos(a), 1.4 * q * sin(a), -0.82), (3.4 * q * cos(a) + 0.01, 1.8 * q * sin(a), -1.02)], (0.014, 0.015, 0.006), hx("f0c75a") * J.uniform(0.92, 1.08), 5, "paille")
p.fin(40, 0)
p = Piece("Livre", False)
for s in (-1, 1):
    p.bloc((s * 0.125, 0, 0.045), (0.128, 0.165, 0.012), LIE, 0.006, rot(0, -s * 16, 0), mat="uni")
    p.bloc((s * 0.118, 0, 0.068), (0.112, 0.150, 0.014), CREM, 0.006, rot(0, -s * 16, 0), mat="uni")
    for k in range(5):
        p.bloc((s * 0.120, 0.09 - 0.045 * k, 0.0835 + s * 0.0), (0.075, 0.005, 0.0015), hx("8d7a9a"), 0, rot(0, -s * 16, 0), mat="uni")
p.fin(40, 0)
p = Piece("Tasse", False)
p.tour((0, 0, -0.03), [(0.035, 0), (0.055, 0.015), (0.066, 0.09), (0.066, 0.105), (0.056, 0.10), (0.05, 0.085), (0, 0.082)], [CREM, CREM, CORAIL, CREM, CREM, hx("8a5236"), hx("8a5236")], 16, mat="uni")
tige(p, [(0.06, 0, 0.055), (0.105, 0, 0.05), (0.10, 0, 0.0), (0.055, 0, -0.002)], 0.010, CREM, 7, "uni")
p.fin(40, 0)
p = Piece("Tricot", False)
for s in (-1, 1):
    tige(p, [(s * 0.02, 0.05, 0.02), (s * 0.20, -0.16, 0.16)], (0.009, 0.006), ORR, 6, "bois")
    p.tour((s * 0.205, -0.165, 0.163), [(0.0, -0.02), (0.02, 0.0), (0, 0.02)], CORAIL, 8, mat="uni")
P, C = [], []
for j in range(15):
    for k in range(7):
        P.append((0.13 * (k / 3 - 1), -0.02 - 0.015 * sin(j * 0.6), 0.03 - 0.042 * j))
        C.append((hx("9a7ad8"), MOUT)[j // 2 % 2] * (1.0 + 0.08 * (k % 2)))
deux_faces(p, P, [(j * 7 + k, j * 7 + k + 1, j * 7 + k + 8, j * 7 + k + 7) for j in range(14) for k in range(6)], np.clip(C, 0, 1), "tissu", 0.85)
p.fin(40, 0)
p = Piece("LongueVue", False)
for z, r_, c in ((-0.10, 0.045, BOISF * 1.2), (0.08, 0.038, ORR), (0.22, 0.031, BOISF * 1.2)):
    p.tour((0, 0.0, 0), [(r_, z), (r_ + 0.006, z + 0.01), (r_, z + 0.03), (r_ - 0.003, z + 0.17), (r_ + 0.004, z + 0.18), (r_ - 0.01, z + 0.185)], c, 14, rot(90, 0, 0), mat="uni")
p.fin(40, 0)
p = Piece("LampionVol", False)  # un lampion qui s'envole
n, m = 24, 10
P, C = [], []
for k in range(m):
    t = k / (m - 1)
    q = 0.22 * (0.80 + 0.32 * sin(pi * t * 0.85)) * (1.0 if t < 0.93 else 0.80)
    for i in range(n):
        a = i / n * 2 * pi
        P.append((q * cos(a) * (1 + 0.03 * cos(8 * a)), q * sin(a) * (1 + 0.03 * cos(8 * a)), 0.44 * t))
        C.append(hx("ffb347") + (hx("ffe9a0") - hx("ffb347")) * (1 - t) ** 0.7)
F = [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for k in range(m - 1) for i in range(n)] + [tuple((m - 1) * n + i for i in range(n))]
p.ajout(P, F, np.array(C), 0, "lampe")
p.tour((0, 0, -0.015), [(0.170, 0), (0.182, 0.012), (0.172, 0.028)], BRUN, n, mat="uni")
p.fin(40, 0)
# --- la fête : la grande table, le gâteau, la banderole
p = Piece("TableFete")
for i in range(5):
    p.bloc((0, -0.42 + 0.21 * i, 0.74), (2.1, 0.10, 0.030), BOIS * J.uniform(0.98, 1.12), 0.010, var=0)
for s in (-1, 1):
    for t in (-1, 1):
        p.bloc((s * 1.7, t * 0.30, 0.34), (0.055, 0.055, 0.42), BOISF * 1.2, 0.015, rot(-t * 12, 0, 0))
    p.bloc((s * 1.7, 0, 0.30), (0.035, 0.34, 0.035), BOISF * 1.2, 0.01)
P, C = [], []  # la nappe, un chemin de toile qui pend aux deux bouts
for j in range(33):
    x = -2.32 + 4.64 * j / 32
    b = max(0, abs(x) - 2.08)
    for k in range(9):
        y = 0.34 * (k / 4 - 1)
        P.append((x if b == 0 else np.sign(x) * (2.13 + 0.02 * sin(k * 2)), y, 0.785 - b * 1.9 + 0.004 * sin(j * 1.7 + k)))
        C.append(CORAIL if k in (0, 8) else (CREM if (j // 2 + k // 2) % 2 else hx("ffd9c8")))
deux_faces(p, P, [(j * 9 + k, j * 9 + 9 + k, j * 9 + 10 + k, j * 9 + 1 + k) for j in range(32) for k in range(8)], np.array(C), "tissu", 0.9)
z0 = 0.79
for i, (x, y) in enumerate(((-1.75, 0.14), (-1.35, -0.2), (-0.95, 0.18), (0.95, -0.18), (1.35, 0.2), (1.75, -0.12))):
    p.tour((x, y, z0), [(0.02, 0), (0.12, 0.006), (0.15, 0.022), (0.14, 0.024), (0.06, 0.014), (0, 0.012)], (CREM, CIEL, ROSE)[i % 3], 18, mat="uni")
    for k in range(4):
        a = k * 1.7 + i
        q = V(x + 0.055 * cos(a), y + 0.055 * sin(a), z0 + 0.045)
        if i % 3 == 0:
            pomme(p, q, 0.042, (CORAIL, MOUT, LIERREC)[k % 3])
        elif i % 3 == 1:
            p.tour(q - V(0, 0, 0.03), [(0.028, 0), (0.040, 0.03), (0.046, 0.045), (0.035, 0.075), (0, 0.09)], [hx("c98a4e"), hx("e0a05c"), ROSE, ROSE, CORAIL], 10, mat="uni")
        else:
            p.tour(q - V(0, 0, 0.032), [(0.040, 0), (0.044, 0.012), (0.036, 0.024), (0, 0.026)], hx("d99a4e"), 11, mat="paille")
for x, y in ((-1.55, -0.02), (1.55, 0.05), (-0.62, -0.24), (0.62, 0.24)):
    p.tour((x, y, z0), [(0.035, 0), (0.05, 0.01), (0.052, 0.10), (0.046, 0.10), (0.04, 0.085), (0, 0.08)], (LAGON, MOUT)[x > 0], 13, mat="uni")
p.fin()
p = Piece("Gateau")
z = 0.0
for r_, h_, c in ((0.42, 0.20, hx("ffd9e4")), (0.30, 0.17, CREM), (0.19, 0.15, hx("bfe9ec"))):
    p.tour((0, 0, z), [(r_ * 0.97, 0), (r_, 0.015), (r_, h_ - 0.03), (r_ * 0.96, h_), (0, h_)], c, 32, mat="uni")
    n = int(r_ * 42)
    for i in range(n):  # la crème : une rangée de perles en bas, des coulures en haut
        a = i / n * 2 * pi
        p.tour((r_ * 1.0 * cos(a), r_ * 1.0 * sin(a), z), [(0.030, 0), (0.034, 0.018), (0.018, 0.042), (0, 0.048)], CREM * 1.02, 8, mat="uni")
        l = 0.045 + 0.035 * ((i * 5) % 3)
        tige(p, [(r_ * 1.005 * cos(a), r_ * 1.005 * sin(a), z + h_ - 0.005), (r_ * 1.02 * cos(a), r_ * 1.02 * sin(a), z + h_ - l)], (0.020, 0.016), CORAIL if c is not CREM else ROSE, 7, "uni")
    z += h_
for i in range(9):
    a = i / 9 * 2 * pi
    pomme(p, (0.36 * cos(a), 0.36 * sin(a), 0.225), 0.030, CORAIL, False)
for i in range(5):  # cinq bougies et leur flamme
    a = i / 5 * 2 * pi
    c = V(0.11 * cos(a), 0.11 * sin(a), z)
    tige(p, [c, c + V(0, 0, 0.12)], 0.011, (CORAIL, MOUT, LAGON)[i % 3], 8, "uni")
fleur(p, (0, 0, z + 0.03), 0.075, ROSE, 6)
p.fin()
p = Piece("Flammes", False)
for i in range(5):
    a = i / 5 * 2 * pi
    p.tour((0.11 * cos(a), 0.11 * sin(a), z + 0.125), [(0.004, 0), (0.017, 0.022), (0.011, 0.045), (0, 0.066)], hx("ffd86a"), 9, mat="lampe")
p.fin(40, 0)
# --- les correspondances : ce qui change dans les villages
p = Piece("OrgueKiosque")  # un petit orgue de chambre, pour Séraphin
p.bloc((0, 0, 0.44), (0.62, 0.30, 0.44), hx("7a3f5a"), 0.035, mat="bois")
p.bloc((0, 0, 0.90), (0.70, 0.36, 0.035), ORR, 0.014, mat="bois")
p.bloc((0, -0.36, 0.70), (0.52, 0.14, 0.028), BOISF * 1.3, 0.012)
for i in range(15):
    p.bloc((-0.455 + i * 0.065, -0.37, 0.735), (0.028, 0.115, 0.012), CREM, 0.005, var=0, mat="uni")
    if i % 7 not in (2, 6) and i < 14:
        p.bloc((-0.42 + i * 0.065, -0.33, 0.755), (0.015, 0.070, 0.014), NUIT, 0.004, var=0, mat="uni")
for i in range(9):
    u = i - 4
    h_ = 1.02 - 0.085 * abs(u) ** 1.25
    c = V(u * 0.142, 0.06, 0.92)
    p.tour(c, [(0.020, 0), (0.056, 0.09), (0.056, h_), (0.064, h_ + 0.015), (0.05, h_ + 0.02), (0.045, h_ - 0.04)], [ORR * 0.9, ORR, ORR * 1.06, ORR * 1.1, ORR, ORR * 0.4], 16, mat="fer")
    p.bloc(c + V(0, -0.055, 0.17), (0.026, 0.008, 0.012), hx("6a3a4a"), 0.003, rot(-14, 0, 0), mat="uni")
for s in (-1, 1):
    tige(p, volute((s * 0.40, -0.312, 0.44), 0.15, V(s, 0, 0), V(0, 0, 1), 1.5), np.linspace(0.020, 0.010, 22), ORR, 7, "fer")
    p.bloc((s * 0.66, -0.05, 0.98), (0.02, 0.26, 0.055), hx("7a3f5a") * 1.15, 0.01, mat="bois")
fleur(p, (0, -0.315, 0.46), 0.085, MOUT, 7, rot(90, 0, 0), CORAIL)
p.bloc((0, -0.95, 0.42), (0.34, 0.15, 0.035), LIE, 0.02, mat="tissu")
for s in (-1, 1):
    p.bloc((s * 0.26, -0.95, 0.19), (0.03, 0.11, 0.21), BOISF * 1.2, 0.01)
p.fin()
p = Piece("CoinPeche")  # un parasol, une caisse, un seau et ses poissons, un écriteau
tige(p, [(0, 0.25, -0.3), (0, 0.25, 2.15)], 0.032, CREM, 10, "bois")
n = 10
for i in range(n):
    a0, a1 = i / n * 2 * pi, (i + 1) / n * 2 * pi
    P = []
    for j in range(5):
        q = j / 4
        for k in range(4):
            a = a0 + (a1 - a0) * k / 3
            P.append((1.25 * q * cos(a), 0.25 + 1.25 * q * sin(a), 2.14 - 0.42 * q**1.7 - 0.05 * sin(pi * k / 3) * q))
    deux_faces(p, P, [(j * 4 + k, j * 4 + 4 + k, j * 4 + 5 + k, j * 4 + 1 + k) for j in range(4) for k in range(3)], (CORAIL, CREM)[i % 2], "tissu", 0.8)
p.tour((0, 0.25, 2.13), [(0.04, 0), (0.06, 0.04), (0, 0.11)], ORR, 10, mat="fer")
p.bloc((0.62, 0.32, 0.16), (0.26, 0.20, 0.17), BOIS * 1.05, 0.02)
for k in range(3):
    p.bloc((0.62, 0.115, 0.06 + 0.10 * k), (0.265, 0.012, 0.040), BOIS * (1.1 + 0.05 * k), 0.006)
p.tour((-0.62, 0.05, -0.02), [(0.13, 0), (0.17, 0.30), (0.18, 0.31), (0.165, 0.30), (0.15, 0.20), (0, 0.20)], [FERC, FERC, FERC * 1.1, FERC, CIEL, CIEL], 18, mat="fer")
for i, c in enumerate((hx("8fb4e8"), hx("ffb35a"))):  # deux queues de poisson qui dépassent
    q = V(-0.62 + 0.07 * (2 * i - 1), 0.05, 0.27)
    tige(p, [q - V(0, 0, 0.1), q + V(0.02, 0, 0.10)], (0.05, 0.018), c, 8, "uni")
    deux_faces(p, [q + V(0.02, 0, 0.09), q + V(-0.06, 0.02, 0.22), q + V(0.02, 0, 0.17), q + V(0.10, -0.02, 0.22)], [(0, 1, 2), (0, 2, 3)], c * 1.05, "uni")
p.bloc((-1.05, 0.30, 0.42), (0.04, 0.04, 0.60), BOISF * 1.2, 0.012)
p.bloc((-1.05, 0.245, 0.86), (0.34, 0.025, 0.15), BOIS * 1.1, 0.02, rot(0, -4, 0))
ecrire(p, "Pêche", lambda x, z: V(-1.05 + x, 0.2175, 0.86 + z + 0.07 * x), 0.15, CREM, 0.2)
p.fin()
p = Piece("Echiquier")  # une souche, un damier, vingt pièces, deux tabourets
p.tour((0, 0, -0.1), [(0.34, 0), (0.24, 0.14), (0.21, 0.40), (0.26, 0.62)], BOISF * 1.1, 16)
p.bloc((0, 0, 0.565), (0.44, 0.44, 0.035), BOISF * 1.35, 0.02)
for i in range(8):
    for j in range(8):
        p.bloc((-0.336 + 0.096 * i, -0.336 + 0.096 * j, 0.602), (0.048, 0.048, 0.004), CREM if (i + j) % 2 else hx("7a4a5e"), 0, var=0, mat="uni")
for i, j, h_, c in ((0, 1, 1, 0), (1, 1, 1, 0), (2, 3, 1, 0), (4, 1, 1, 0), (5, 1, 1, 0), (0, 0, 1.6, 0), (3, 0, 2.0, 0), (4, 0, 2.3, 0), (2, 2, 1.7, 0), (7, 0, 1.6, 0), (1, 6, 1, 1), (3, 4, 1, 1), (5, 6, 1, 1), (6, 6, 1, 1), (7, 6, 1, 1), (0, 7, 1.6, 1), (3, 7, 2.3, 1), (4, 5, 2.0, 1), (5, 5, 1.7, 1), (7, 7, 1.6, 1)):
    t = CREM if c else hx("c4476b")
    p.tour((-0.336 + 0.096 * i, -0.336 + 0.096 * j, 0.606), [(0.032, 0), (0.030, 0.012), (0.014, 0.030 * h_), (0.022, 0.044 * h_), (0.022, 0.056 * h_), (0, 0.072 * h_)], t, 11, mat="uni")
for s in (-1, 1):
    p.tour((0, s * 0.92, -0.1), [(0.23, 0), (0.21, 0.40), (0.24, 0.44), (0.24, 0.49), (0, 0.50)], [BOISF, BOISF * 1.1, (LAGON, CORAIL)[s > 0], (LAGON, CORAIL)[s > 0], (LAGON, CORAIL)[s > 0] * 1.08], 18, mat="uni")
p.fin()
for k in range(3):  # de grands tournesols, pour Aurore
    p = Piece("Tournesol%d" % k)
    h_ = (1.75, 1.45, 2.0)[k]
    tige(p, [(0, 0, -0.1), (0.03, 0.02, h_ * 0.5), (0.0, 0, h_ - 0.05), (0.07, 0, h_ + 0.02)], (0.034, 0.028, 0.024, 0.020), LIERRE, 9, "uni")
    for i in range(4):
        a = i * 2.2 + k
        feuille(p, (0.02, 0, h_ * (0.22 + 0.17 * i)), 0.34 - 0.03 * i, np.degrees(a), 14, LIERREC)
    c, R = V(0.09, 0, h_ + 0.02), rot(0, 68, 0)
    for ring, r_, n, col in ((0, 0.30, 15, MOUT), (1, 0.25, 15, hx("ffb02e"))):
        for i in range(n):
            a = (i + 0.5 * ring) / n * 2 * pi
            d, t = V(cos(a), sin(a), 0), V(-sin(a), cos(a), 0)
            P = [d * 0.10 + t * -0.035, d * 0.10 + t * 0.035, d * r_ * 0.65 + t * 0.050, d * r_ + V(0, 0, 0.03), d * r_ * 0.65 - t * 0.050]
            deux_faces(p, [c + R @ (q + V(0, 0, 0.012 * ring)) for q in P], [(0, 1, 2, 4), (2, 3, 4)], np.array([col * 0.86, col * 0.86, col, np.clip(col * 1.1, 0, 1), col]), "uni")
    p.tour(c, [(0.135, -0.01), (0.140, 0.02), (0.11, 0.045), (0, 0.055)], [hx("8a4a2a"), hx("6a3a24"), hx("8a4a2a"), hx("a86a3a")], 20, R, mat="uni")
    p.fin()
p = Piece("TricotLampe", False)  # le tricot de Tricotin autour d'un lampadaire
n = 18
P, C = [], []
for j in range(29):
    z = 0.62 + 0.032 * j
    for i in range(n):
        a = i / n * 2 * pi
        r_ = 0.088 + 0.010 * (i % 2) + 0.004 * (j % 2)
        P.append((r_ * cos(a), r_ * sin(a), z))
        C.append((CORAIL, MOUT, hx("9a7ad8"), CREM, LAGON)[j // 6 % 5] * (1.0 + 0.10 * (i % 2)))
p.ajout(P, [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(28) for i in range(n)], np.clip(C, 0, 1), 0, "tissu")
for a in (0.4, 0.9):  # les deux bouts de l'écharpe pendent
    Q = [V((0.10 + 0.05 * t) * cos(a), (0.10 + 0.05 * t) * sin(a), 1.44 - 0.44 * t) for t in np.linspace(0, 1, 7)]
    tg = V(-sin(a), cos(a), 0) * 0.055
    P = [q + s * tg for q in Q for s in (-1, 1)]
    deux_faces(p, P, [(2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2) for i in range(6)], np.array([(CORAIL, CREM)[i // 4 % 2] for i in range(14)]), "tissu", 0.85)
p.tour((0, 0, 1.40), [(0.09, 0), (0.125, 0.03), (0.125, 0.09), (0.09, 0.12)], CORAIL, 16, mat="tissu")
p.fin(60, 0)
p = Piece("ArchePont")  # l'entrée du pont, inaugurée par les deux maires
for s in (-1, 1):
    p.bloc((s * 2.5, 0, 0.35), (0.34, 0.34, 0.55), PIERRE, 0.06, mat="pierre")
    p.bloc((s * 2.5, 0, 0.94), (0.40, 0.40, 0.07), PIERRE * 1.08, 0.03, mat="pierre")
    p.bloc((s * 2.5, 0, 2.0), (0.10, 0.10, 1.05), BOISF * 1.2, 0.03)
    lanterne(p, (s * 2.5, -0.02, 3.30))
T = np.linspace(0, pi, 25)
for e, r_, c in ((0, 0.075, BOISF * 1.25), (0.30, 0.055, BOISF * 1.4)):
    tige(p, [(2.5 * cos(t), 0, 2.55 + (1.15 + e) * sin(t)) for t in T], r_, c, 9, "bois")
for i in range(1, 12):
    t = i / 12 * pi
    tige(p, [(2.5 * cos(t), 0, 2.55 + 1.15 * sin(t)), (2.5 * cos(t), 0, 2.55 + 1.45 * sin(t))], 0.028, BOISF * 1.3, 6, "bois")
    if i % 2:
        fleur(p, (2.5 * cos(t), -0.09, 2.55 + 1.30 * sin(t)), 0.13, (ROSE, ORA)[i > 6], 6, rot(90, 0, 0), ORR)
        fleur(p, (2.5 * cos(t), 0.09, 2.55 + 1.30 * sin(t)), 0.13, (ROSE, ORA)[i > 6], 6, rot(-90, 0, 0), ORR)
p.bloc((0, 0, 3.02), (1.50, 0.055, 0.27), LAGON, 0.04, mat="bois")
p.bloc((0, 0, 3.02), (1.44, 0.066, 0.215), LAGON * 1.14, 0.03, mat="bois")
for s in (-1, 1):
    ecrire(p, "Pont des deux îles", lambda x, z: V(s * x, -s * 0.0685, 3.02 + z), 0.19, CREM, 0.19)
    corde(p, [(s * 1.1, 0, 3.60), (s * 1.1, 0, 3.27)], 0.02)
    lierre(p, [(s * 2.42, -0.12, 0.9 + 2.0 * t) for t in np.linspace(0, 1, 9)], 34, 0.16, (0.08, 0.13), (0, -1, 0))
p.fin()
p = Piece("ClubFonceurs")  # le quartier général de Puce et Ficelle : une tour de caisses, un drapeau, une hélice
for x, y, z, b, a in ((-0.5, 0, 0.36, 0.36, 4), (0.42, 0.1, 0.34, 0.34, -8), (-0.05, 0.05, 1.02, 0.32, 12)):
    p.bloc((x, y, z), (b, b, b), BOIS * J.uniform(0.98, 1.1), 0.03, rot(0, 0, a))
    for s in (-1, 1):
        R = rot(0, 0, a)
        p.bloc(V(x, y, z) + R @ V(0, -b - 0.006, s * (b - 0.06)), (b, 0.016, 0.055), BOISF * 1.35, 0.008, R)
        p.bloc(V(x, y, z) + R @ V(s * (b - 0.06), -b - 0.008, 0), (0.055, 0.016, b), BOISF * 1.35, 0.008, R)
p.bloc((0.42, -0.27, 0.36), (0.30, 0.014, 0.14), CREM, 0.02, rot(0, 0, -8) @ rot(0, 5, 0), mat="uni")
ecrire(p, "Club", lambda x, z: V(0.42 + x * 0.99, -0.2895 - 0.14 * x, 0.36 + z - 0.08 * x), 0.17, CORAIL, 0.2)
mat_raye(p, 0.1, 0.12, 3.1, CREM, LAGON, 0.040, 1.2)
fanion(p, (0.1, 0.12, 3.05), (0.1, 0.12, 2.40), (1.15, 0.12, 2.74), CORAIL, 7)
fleur(p, (0.42, 0.10, 2.74), 0.15, MOUT, 5, rot(90, 0, 0), CREM)
fleur(p, (0.42, 0.14, 2.74), 0.15, MOUT, 5, rot(-90, 0, 0), CREM)
for i in range(3):
    R = rot(0, i * 120 + 20, 0)
    deux_faces(p, [V(-0.05, -0.32, 1.36) + R @ V(*q) for q in ((0, 0, 0.03), (-0.09, 0, 0.30), (0.02, 0.02, 0.38), (0.09, 0, 0.26))], [(0, 1, 2, 3)], (CORAIL, MOUT, LAGON)[i], "bois")
p.tour((-0.05, -0.32, 1.36), [(0.045, -0.02), (0.05, 0.03), (0, 0.06)], ORR, 11, rot(90, 0, 0), mat="fer")
p.fin()
p = Piece("Nappe")  # un pique-nique : une nappe, un panier, deux tasses, une tarte
P, C = [], []
for i in range(15):
    for j in range(15):
        x, y = 1.0 * (i / 7 - 1), 0.85 * (j / 7 - 1)
        P.append((x, y, 0.035 + 0.012 * sin(i * 1.3) * sin(j * 1.1)))
        C.append(CREM if (i // 2 + j // 2) % 2 else CORAIL)
deux_faces(p, P, [(i * 15 + j, i * 15 + 15 + j, i * 15 + 16 + j, i * 15 + 1 + j) for i in range(14) for j in range(14)], np.array(C), "tissu", 0.9)
for k in range(6):
    z = 0.06 + 0.055 * k
    tige(p, [(0.45 + 0.20 * (1 + 0.03 * (-1) ** (i + k)) * cos(i / 20 * 2 * pi), 0.30 + 0.15 * sin(i / 20 * 2 * pi), z) for i in range(21)], 0.032, hx("cf9550") * (1 + 0.07 * (k % 2)), 7, "uni")
tige(p, [(0.45 + 0.20 * cos(t), 0.30, 0.34 + 0.24 * sin(t)) for t in np.linspace(0, pi, 13)], 0.022, hx("b87f42"), 7, "uni")
for i in range(5):
    pomme(p, (0.45 + 0.09 * cos(i * 1.3), 0.30 + 0.07 * sin(i * 1.3), 0.40), 0.055, (CORAIL, MOUT, LIERREC)[i % 3])
p.tour((-0.35, -0.15, 0.045), [(0.15, 0), (0.19, 0.02), (0.18, 0.055), (0.15, 0.06), (0, 0.055)], [hx("d99a4e"), hx("e8ae5e"), hx("e8ae5e"), LIE, LIE], 22, mat="uni")
for x, y in ((0.0, 0.45), (-0.62, 0.30)):
    p.tour((x, y, 0.04), [(0.04, 0), (0.06, 0.09), (0.052, 0.09), (0.045, 0.075), (0, 0.07)], LAGON, 13, mat="uni")
p.fin()
p = Piece("Flocon", False)  # un seul flocon, en papier découpé
for i in range(6):
    R = rot(0, i * 60, 0)
    p.bloc(R @ V(0, 0, 0.055), (0.0075, 0.006, 0.055), hx("f2fbff"), 0.003, R, var=0, mat="lampe")
    for h_, l_ in ((0.045, 0.024), (0.078, 0.017)):
        for s in (-1, 1):
            Q = R @ rot(0, s * 52, 0)
            p.bloc(R @ V(0, 0, h_) + Q @ V(0, 0, l_), (0.006, 0.005, l_), hx("d4f0ff"), 0.002, Q, var=0, mat="lampe")
p.fin(40, 0)
bpy.ops.export_scene.gltf(filepath=D + "/../../jeu/modeles/decor6.glb", export_format="GLB", export_vertex_color="ACTIVE", export_all_vertex_colors=False)
print("DECOR6", {o.name: len(o.data.polygons) for o in bpy.data.objects if o.type == "MESH"})
