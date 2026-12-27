"""Décors et petits personnages de l'archipel"""

import sys

D = sys.argv[sys.argv.index("--") + 1]
sys.path.insert(0, D)
exec(open(D + "/outils_decor.py").read())  # partagé tel quel, avec ses variables

# --- Le Relais de poste
p = Piece("Relais")
murs(p, 2.7, 2.2, 2.75, 2.35)
toit(p, 2.7, 2.2, 2.75, 2.35, TUILE)
porte(p, (2.72, 0, 0.30), (1, 0), 0.52, 0.86)
fenetre(p, (2.75, 1.40, 1.5), (1, 0), 0.26, 0.36)
fenetre(p, (2.75, -1.40, 1.5), (1, 0), 0.26, 0.36)
fenetre(p, (0, -2.24, 1.55), (0, -1), 0.42)
fenetre(p, (0, 2.24, 1.55), (0, 1), 0.42)
fenetre(p, (-2.74, 0, 1.55), (-1, 0), 0.40)
# l'enseigne : un cadre, le mot, une enveloppe à chaque bout
p.bloc((2.98, 0, 2.70), (0.055, 1.12, 0.25), TEAL, 0.03, mat="bois")
for z in (-0.245, 0.245):
    p.bloc((3.02, 0, 2.70 + z), (0.050, 1.17, 0.030), ORR, 0.012, mat="bois")
for y in (-1.14, 1.14):
    p.bloc((3.02, y, 2.70), (0.050, 0.030, 0.25), ORR, 0.012, mat="bois")
ecrire(p, "POSTE", lambda x, z: V(3.040, x, 2.70 + z), 0.27, CREM)
for s in (1, -1):
    p.bloc((3.045, s * 0.90, 2.70), (0.010, 0.135, 0.090), CREM, 0.004)
    for q in (1, -1):
        p.bloc((3.057, s * 0.90 + q * 0.062, 2.735), (0.003, 0.075, 0.008), hx("b0774a"), 0, rot(q * 36, 0, 0))
    p.tour((3.055, s * 0.90, 2.705), [(0.026, 0), (0.022, 0.008)], TUILE, 10, rot(0, 90, 0))
# l'horloge : un cadran émaillé, douze repères, deux aiguilles
p.tour((2.98, 0, 3.62), [(0.45, 0), (0.47, 0.05), (0.44, 0.11), (0.37, 0.12), (0.37, 0.09)], ORR, 28, rot(0, 90, 0), mat="fer")
p.tour((3.0, 0, 3.62), [(0.375, 0.05), (0.375, 0.075)], CREM, 28, rot(0, 90, 0), mat="uni")
for k in range(12):
    a = k * pi / 6
    p.bloc((3.080, 0.31 * sin(a), 3.62 + 0.31 * cos(a)), (0.004, 0.012 if k % 3 else 0.018, 0.022 if k % 3 else 0.038), NUIT, 0, rot(-np.degrees(a), 0, 0))
p.bloc((3.088, 0, 3.72), (0.004, 0.018, 0.13), NUIT, 0.003)
p.bloc((3.092, 0.08, 3.62), (0.004, 0.11, 0.018), NUIT, 0.003)
p.tour((3.085, 0, 3.62), [(0.03, 0), (0.02, 0.018)], ORR, 10, rot(0, 90, 0), mat="fer")
cheminee(p, -1.3, 1.0, 4.2, 0.8)


store(p, 2.92, 2.46, -1.36, 1.36, 1.62, 12, (TEAL, CREM), 7)
for s in (1, -1):
    p.tour((4.42, s * 1.25, 0), [(0.13, 0), (0.13, 0.10), (0.085, 0.14), (0.065, 0.24), (0.058, 1.88), (0.09, 1.95), (0.085, 2.06)], BOISF * 1.1, 10)
    p.bloc((4.20, s * 1.25, 1.90), (0.16, 0.028, 0.028), BOISF * 1.2, 0.008, rot(0, 42, 0))
    corde(p, np.concatenate([rond((4.42, s * 1.25, 1.55 + 0.04 * k), 0.070, 10) for k in range(3)]), 0.018)
lanterne(p, (3.26, 0.98, 1.72), (-1, 0))
# un sac postal et trois colis attendent le facteur
p.forme(lambda q: smin(ellip((3.12, -0.98, 0.30), (0.20, 0.25, 0.32))(q), cone((3.12, -0.98, 0.52), (3.10, -0.95, 0.70), 0.12, 0.075)(q), 0.08), (2.85, -1.3, -0.05), (3.4, -0.65, 0.82), 0.045, hx("cdb083"), 700, "tissu")
corde(p, rond((3.105, -0.955, 0.63), 0.092, 12, tours=1.9, dz=0.03), 0.014)
for (x, y, z, a, e), c in zip(((3.16, 0.92, 0.17, 12, 0.17), (3.12, 1.24, 0.13, -8, 0.13), (3.15, 0.95, 0.44, -16, 0.10)), (hx("d9a566"), hx("c98f55"), hx("e0b27a"))):
    R = rot(0, 0, a)
    z -= 0.05
    p.bloc((x, y, z), (e * 0.9, e * 1.15, e), c, 0.018, R, mat="uni")
    p.bloc((x, y, z), (e * 0.915, 0.016, e * 1.015), TUILE, 0.004, R, mat="tissu")
    p.bloc((x, y, z), (0.016, e * 1.165, e * 1.015), TUILE, 0.004, R, mat="tissu")
p.fin()
for nom, tc, vc, L, W in (("Maison", hx("f2a33c"), hx("d9546a"), 2.1, 1.8), ("Maison2", hx("7f6bd1"), hx("f2a33c"), 2.2, 1.75)):
    p = Piece(nom)
    murs(p, L, W, 2.45, 2.05, 0.5, hx("ffe9d6") if nom == "Maison" else CREPI)
    toit(p, L, W, 2.45, 2.05, tc, 0.5, 8)
    porte(p, (L + 0.02, 0.0, 0.30), (1, 0), 0.44, 0.76, vc)
    fenetre(p, (L + 0.05, 1.12, 1.42), (1, 0), 0.22, 0.34, vc)
    fenetre(p, (0, -W - 0.04, 1.42), (0, -1), 0.36, 0.42, vc)
    fenetre(p, (0, W + 0.04, 1.42), (0, 1), 0.36, 0.42, vc)
    fenetre(p, (L * 1.06, 0, 3.05), (1, 0), 0.22, 0.24, vc, False)
    cheminee(p, -0.9, -0.8, 3.6, 0.75)
    lanterne(p, (L + 0.40, -0.98, 1.72), (-1, 0))
    n0 = len(p.P)
    if nom == "Maison":  # un arrosoir sur la première marche
        p.tour((L + 0.42, 0.98, 0.0), [(0.12, 0), (0.125, 0.02), (0.105, 0.24), (0.11, 0.26), (0.09, 0.26), (0.085, 0.10)], TEAL * 1.15, 14, mat="fer")
        tige(p, [(L + 0.42 + 0.10 + 0.17 * t, 0.98, 0.06 + 0.26 * t) for t in (0, 0.5, 1)], (0.022, 0.017, 0.013), TEAL * 1.1, 7, "fer")
        p.tour((L + 0.70, 0.98, 0.32), [(0.014, 0), (0.042, 0.035), (0.0, 0.045)], ORR, 9, rot(0, 50, 0), mat="fer")
        tige(p, [(L + 0.42 - 0.115 * cos(t) + 0.03, 0.98, 0.24 + 0.115 * sin(t)) for t in np.linspace(-0.6, 2.5, 9)], 0.011, TEAL * 1.3, 6, "fer")
    else:  # une paire de bottes sur le seuil
        for q, d in ((0.0, 4), (0.13, -7)):
            p.tour((L + 0.40, 0.92 + q, 0.02), [(0.045, 0.03), (0.048, 0.20), (0.055, 0.21), (0.042, 0.21), (0.036, 0.08)], TUILE, 9, rot(0, 0, d), mat="uni")
            p.bloc((L + 0.44, 0.92 + q, 0.045), (0.085, 0.043, 0.035), TUILE * 0.95, 0.02, rot(0, 0, d), mat="uni")
    decaler(p, n0, (0.44, -0.54, 0.225) if nom == "Maison" else (0.43, -0.56, 0.235))
    p.fin()
# --- moulin : un fût d'enduit, des pierres au pied et autour des baies, une galerie de bois
p = Piece("Moulin")
p.tour((0, 0, -0.4), [(2.16, 0), (2.08, 0.85)], PIERRE * 0.8, 24)
for j, (z, r, ht, n) in enumerate(((0.04, 2.16, 0.20, 17), (0.36, 2.06, 0.11, 21))):
    for i in range(n):
        a = (i + 0.5 * j) / n * 2 * pi
        p.bloc((r * cos(a), r * sin(a), z), (0.10 + J.uniform(-0.015, 0.02), pi * r / n - 0.012, ht), PIERRE * J.uniform(0.92, 1.06), 0.035, rot(0, 0, np.degrees(a)), var=0)
RM = lambda z: 1.92 - 0.30 * z / 2.2 if z < 2.2 else 1.62 - 0.20 * (z - 2.2) / 2.0
Z_ = np.linspace(0, 4.2, 15)
n = 40
P, U_, C_ = [], [], []
for z in Z_:
    for i in range(n):
        a = i / n * 2 * pi
        P.append((RM(z) * cos(a), RM(z) * sin(a), 0.42 + z))
        U_.append((z, min(i, n - i) / n * 2 * pi * 1.6))
        C_.append(CREPI * (1 - 0.10 * np.exp(-((z / 0.35) ** 2))))
p.ajout(P, [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(len(Z_) - 1) for i in range(n)], np.array(C_), 0, "enduit", U_)
for k in range(5):  # des pierres apparentes dans l'enduit
    a, z = 0.9 + k * 1.21, 0.95 + 0.62 * ((k * 2) % 5)
    for q in range(4):
        b = a + (q % 2) * 0.17 + 0.05 * (q // 2)
        zz = z + 0.17 * (q // 2)
        p.bloc((RM(zz - 0.42) * cos(b), RM(zz - 0.42) * sin(b), zz), (0.03, 0.115 + 0.02 * (q % 3), 0.072), PIERRE * J.uniform(1.0, 1.12), 0.018, rot(0, 0, np.degrees(b)), var=0)
for z0, r in ((2.6, 1.68), (4.65, 1.52)):  # deux ceintures de madriers chevillés
    for i in range(18):
        a = i / 18 * 2 * pi
        p.bloc((r * cos(a), r * sin(a), z0 + 0.08), (0.075, pi * r / 18 * 1.02, 0.075), BOISF * J.uniform(1.0, 1.2), 0.016, rot(0, 0, np.degrees(a)), var=0)
        if i % 2:
            clou(p, ((r + 0.078) * cos(a), (r + 0.078) * sin(a), z0 + 0.08), rot(0, 0, np.degrees(a) + 90), 0.02)
n = 22
for j in range(9):
    f0 = j / 9
    f1 = min(1, (j + 1.4) / 9)
    R = lambda q: 1.88 * (1 - q) ** 0.8 + 0.02
    Z = lambda q: 4.62 + 2.2 * q**1.15
    for i in range(n):
        a = (i + 0.5 * (j % 2)) / n * 2 * pi
        d = pi / n * 0.96
        pts = [(-1, 1), (0, 1), (1, 1), (1, 0.25), (0.6, 0.06), (0, 0), (-0.6, 0.06), (-1, 0.25)]
        t = np.clip(TEAL * (1 + G.uniform(-0.1, 0.08)), 0, 1)
        P, C = [], []
        for e, k in ((0.0, 1.0), (-0.055, 0.7)):
            for x, b in pts:
                q = f0 + (f1 - f0) * b
                r = R(q) + (0.018 * (1 - x * x) if e == 0 else 0)
                P.append((r * cos(a + x * d), r * sin(a + x * d), Z(q) + 0.075 * (1 - b) + 0.02 + e))
                C.append(t * k * (0.92 if b > 0.9 else (1.06 if b > 0.2 else 1.16)))
        F = [(5, 4, 3, 2, 1), (7, 6, 5, 1, 0)] + [((q + 1) % 8, q, 8 + q, 8 + (q + 1) % 8) for q in range(3, 7)]
        p.ajout(P, F, np.clip(C, 0, 1), 0, "uni")
p.tour((0, 0, 6.75), [(0.12, 0), (0.17, 0.12), (0.10, 0.26), (0.05, 0.32), (0.06, 0.38), (0, 0.46)], ORR, 14, mat="fer")
p.tour((0, 0, 4.6), [(1.75, 0), (0.1, 1.9)], TEAL * 0.6, 22, mat="uni")
porte(p, (1.98, 0, 0.2), (1, 0), 0.46, 0.8, TUILE)
fenetre(p, (1.60, 0, 3.25), (1, 0), 0.24, 0.3, TUILE)
fenetre(p, (0, -1.78, 1.7), (0, -1), 0.26, 0.34, TUILE)
fenetre(p, (0, 1.78, 1.7), (0, 1), 0.26, 0.34, TUILE)
p.tour((1.4, 0, 5.05), [(0.22, 0), (0.20, 0.10), (0.17, 0.75)], BOISF * 1.1, 14, rot(0, 90, 0))
for x in (0.18, 0.55):
    p.tour((1.4 + x, 0, 5.05), [(0.205 - x * 0.05, 0), (0.215 - x * 0.05, 0.02), (0.205 - x * 0.05, 0.06)], FER, 14, rot(0, 90, 0))
lanterne(p, (1.90, 0.90, 1.72), (-0.905, -0.425))
q = np.linspace(0, 1, 11)
lierre(p, [(RM(2.6 * t) * 1.012 * cos(2.2 + 0.35 * sin(3 * t)), RM(2.6 * t) * 1.012 * sin(2.2 + 0.35 * sin(3 * t)), 0.45 + 2.6 * t) for t in q], 80, 0.40, nor=(cos(2.2), sin(2.2), 0))
# deux sacs de farine contre le mur
for x, y, e in ((1.72, -1.32, 1.0), (1.42, -1.62, 0.85)):
    p.forme(lambda q, x=x, y=y, e=e: smin(ellip((x, y, 0.30 * e), (0.23 * e, 0.23 * e, 0.32 * e))(q), cone((x, y, 0.55 * e), (x, y, 0.74 * e), 0.09 * e, 0.12 * e)(q), 0.05), (x - 0.3, y - 0.3, -0.05), (x + 0.3, y + 0.3, 0.95), 0.05, hx("efe0c0"), 500, "tissu")
    corde(p, rond((x, y, 0.60 * e), 0.098 * e, 10, tours=1.6, dz=0.02), 0.012)
p.fin()
p = Piece("Ailes", False)
p.tour((0, 0, 0), [(0.0, -0.05), (0.26, 0), (0.27, 0.05), (0.24, 0.18), (0.14, 0.27), (0.08, 0.33), (0, 0.36)], ORR, 18, rot(0, 90, 0), mat="fer")
for k in range(3):
    R = rot(k * 120, 0, 0)
    p.bloc(R @ V(0.12, 0, 1.75), (0.05, 0.06, 1.65), BOISF, 0.016, R)
    p.bloc(R @ V(0.12, 0, 0.34), (0.062, 0.074, 0.10), FER, 0.012, R)
    for i in range(10):
        p.bloc(R @ V(0.12, 0.34, 0.75 + i * 0.28), (0.020, 0.36, 0.018), BOIS * J.uniform(0.95, 1.12), 0.006, R @ rot(J.uniform(-1.5, 1.5), 0, 0))
    for y in (0.36, 0.70):
        p.bloc(R @ V(0.12, y, 2.0), (0.020, 0.024, 1.32), BOIS, 0.007, R)
    for i in range(3):  # la toile, gonflée, lacée aux barreaux
        c = (CREM, TEAL, CREM)[i]
        z0, z1 = 0.62 + i * 0.86, 1.41 + i * 0.86
        Q = [[R @ V(0.085 - 0.085 * sin(pi * a) * sin(pi * b), 0.09 + 0.60 * a, z0 + (z1 - z0) * b) for a in np.linspace(0, 1, 6)] for b in np.linspace(0, 1, 6)]
        Q = np.array(Q).reshape(-1, 3)
        deux_faces(p, Q, [(a * 6 + b, a * 6 + b + 1, a * 6 + b + 7, a * 6 + b + 6) for a in range(5) for b in range(5)], c, "tissu", 0.92)
        for z in (z0, z1):
            for y in (0.09, 0.69):
                corde(p, [R @ V(0.075 + 0.05 * cos(t), y, z + 0.03 * sin(t)) for t in np.linspace(0, 2 * pi, 8)], 0.012, n=5)
p.fin()
# --- petits objets
p = Piece("Lampe")
# un réverbère de fonte : socle à moulures, fût cannelé, bagues, crosse en volute et sa lanterne
p.tour((0, 0, -0.2), [(0.205, 0), (0.205, 0.24), (0.185, 0.27), (0.185, 0.34), (0.150, 0.37), (0.120, 0.46), (0.128, 0.50), (0.110, 0.53)], NUIT, 16)
for k in range(8):
    a = k / 8 * 2 * pi
    p.bloc((0.188 * cos(a), 0.188 * sin(a), 0.105), (0.012, 0.045, 0.024), FER, 0.006, rot(0, 0, np.degrees(a)))
n, P, C = 20, [], []
Z_ = np.array([0.30, 0.42, 0.80, 1.40, 2.00, 2.28])
for z in Z_:
    for i in range(n):
        a = i / n * 2 * pi
        r = (0.074 - 0.016 * (z - 0.3) / 2.0) * (1.0 if i % 2 else 0.80)
        P.append((r * cos(a), r * sin(a), z))
        C.append(NUIT * (1.22 if i % 2 else 0.80))
p.ajout(P, [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(len(Z_) - 1) for i in range(n)], np.array(C), 0, "fer")
for z, r in ((0.32, 0.098), (1.02, 0.082), (1.90, 0.074), (2.27, 0.080)):
    p.tour((0, 0, z), [(r * 0.8, -0.030), (r, -0.018), (r * 1.08, 0), (r, 0.018), (r * 0.8, 0.030)], LAITON if z in (1.02, 1.90) else NUIT * 1.2, 16, mat="fer")
p.tour((0, 0, 2.29), [(0.05, 0), (0.040, 0.05), (0.075, 0.09), (0.090, 0.14), (0.060, 0.20), (0.022, 0.25), (0.030, 0.28), (0, 0.32)], ORR, 14, mat="fer")
tige(p, [(0.02, 0, 2.02), (0.10, 0, 2.20), (0.22, 0, 2.38), (0.34, 0, 2.47), (0.44, 0, 2.47), (0.50, 0, 2.42)], (0.028, 0.026, 0.024, 0.022, 0.020, 0.012), NUIT * 1.1, 8, "fer")
tige(p, volute((0.215, 0, 2.215), 0.115, V(1, 0, 0), V(0, 0, 1), 1.5), np.linspace(0.016, 0.008, 22), FER, 6, "fer")
tige(p, volute((0.50, 0, 2.475), 0.055, V(1, 0, 0), V(0, 0, 1), 1.1, -1), np.linspace(0.013, 0.007, 22), FER, 6, "fer")
p.bloc((0.42, 0, 2.452), (0.012, 0.012, 0.028), NUIT, 0.003)
lanterne(p, (0.42, 0, 2.05), e=1.06)
# la barre où l'allumeur pose son échelle, et une petite plaque
tige(p, [(0, -0.24, 1.72), (0, 0.24, 1.72)], 0.014, FER, 6, "fer")
for y in (-0.24, 0.24):
    p.tour((0, y, 1.695), [(0.0, 0), (0.024, 0.012), (0.024, 0.038), (0, 0.05)], LAITON, 8, mat="fer")
p.fin()
p = Piece("Barriere")
# des pieux équarris à la hache, chapeau taillé en pointe, et des perches fendues passées dans les mortaises
for i in range(4):
    R = rot(J.uniform(-3.5, 3.5), J.uniform(-3.5, 3.5), J.uniform(-6, 6))
    x, h = -1.35 + i * 0.9, 0.62 + J.uniform(-0.03, 0.05)
    c = V(x, 0, 0.42)
    b = 0.070
    ton = BOIS * J.uniform(0.94, 1.10)
    p.bloc(c, (b, b * 0.92, h), ton, 0.018, R, var=0, jeu=0.10)
    q = c + R @ V(0, 0, h)
    p.ajout([q + R @ V(sx * b * 0.95, sy * b * 0.88, 0) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] + [q + R @ V(0.006, 0, 0.085)], [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4)], ton * 1.18, 0, "bois")
    for z in (0.42, 0.78):  # une ligature de corde à chaque croisement
        if (i + int(z * 10)) % 2 == 0:
            corde(p, np.concatenate([[c + R @ V(1.18 * b * cos(t), 1.18 * b * sin(t) - 0.012, z - 0.42 + 0.018 * k + 0.006 * t) for t in np.linspace(0, 2 * pi, 11)] for k in (-1, 0, 1)]), 0.013, n=5)
        else:
            clou(p, c + R @ V(0, -0.118, z - 0.42), R, 0.016, FERC)
for z in (0.42, 0.78):
    for i in range(3):
        x0, x1 = -1.44 + i * 0.9, -0.36 + i * 0.9
        a, b = z + J.uniform(-0.025, 0.025), z + J.uniform(-0.025, 0.025)
        n = 7
        t = np.linspace(0, 1, n)
        fl = 0.018 * np.sin(pi * t) * J.choice([-1, 1])
        ton = BOIS * J.uniform(1.02, 1.22)
        Q, C = [], []
        for k in range(n):
            e = (0.72 if k in (0, n - 1) else 1.0) * (1 + 0.10 * sin(k * 2.1 + i * 3 + z * 9))
            c = V(x0 + (x1 - x0) * t[k], -0.074 + 0.012 * (i % 2), a + (b - a) * t[k] + fl[k])
            # une perche fendue : le dos rond, la face plate
            sec = ((-0.030, -0.048), (-0.040, 0.0), (-0.026, 0.050), (0.018, 0.056), (0.030, 0.0), (0.020, -0.052))
            Q += [c + V(0, y * e, q * e * 1.12) for y, q in sec]
            C += [ton * m for m in (0.86, 1.0, 1.14, 1.10, 0.95, 0.82)]
        m = 6
        F = [(k * m + q, k * m + (q + 1) % m, (k + 1) * m + (q + 1) % m, (k + 1) * m + q) for k in range(n - 1) for q in range(m)] + [tuple(range(m))[::-1], tuple((n - 1) * m + q for q in range(m))]
        Q = np.array(Q)
        C = np.array(C)
        C[:m] = ton * 1.25
        C[-m:] = ton * 1.25
        p.ajout(Q, [f[::-1] for f in F], np.clip(C, 0, 1), 0, "bois", np.stack([Q[:, 0], Q[:, 1] + Q[:, 2]], 1) + J.uniform(0, 9, 2))
p.fin()
p = Piece("Boite")
p.bloc((0, 0, 0.30), (0.062, 0.062, 0.52), BOISF * 1.15, 0.018)
for s in (-1, 1):
    p.bloc((0, s * 0.15, 0.68), (0.032, 0.022, 0.15), BOISF * 1.3, 0.008, rot(s * 40, 0, 0))
p.bloc((0, 0, 0.80), (0.20, 0.30, 0.022), BOIS * 1.1, 0.010)
# le coffre de tôle : une voûte bordée d'un jonc, la porte bombée, sa fente, son drapeau
sec = [(-0.215, 0.0), (-0.215, 0.13)] + [(-0.215 * cos(t), 0.13 + 0.205 * sin(t)) for t in np.linspace(0, pi, 13)[1:-1]] + [(0.215, 0.13), (0.215, 0.0)]
R = [[V(x * e, y, 0.825 + z * (e if z > 0 else 1)) for x, z in sec] for y, e in ((-0.30, 0.97), (-0.285, 1.0), (0.285, 1.0), (0.30, 0.97))]
bande(p, R, TEAL, True, "fer")
for y, s in ((-0.30, 1), (0.30, -1)):
    q = [V(x * 0.97, y, 0.825 + z * 0.97) for x, z in sec]
    p.ajout(q, [tuple(range(len(q)))[::-1] if s > 0 else tuple(range(len(q)))], TEAL * 0.92, 0, "fer")
    tige(p, [V(x * 1.02, y, 0.825 + z * 1.02) for x, z in sec], 0.016, TEAL * 1.35, 6, "fer")
q = [V(x * 0.84, -0.318, 0.84 + z * 0.84) for x, z in sec]
p.ajout(q + [v + V(0, 0.02, 0) for v in q], [tuple(range(len(q)))[::-1]] + [((i + 1) % len(q), len(q) + (i + 1) % len(q), len(q) + i, i) for i in range(len(q))], TEAL * 1.14, 0, "fer")
p.bloc((0, -0.326, 1.055), (0.115, 0.008, 0.016), NUIT, 0.003)
p.bloc((0, -0.332, 1.078), (0.125, 0.012, 0.010), LAITON, 0.004, rot(18, 0, 0), mat="fer")
p.bloc((0, -0.324, 0.935), (0.085, 0.005, 0.058), CREM, 0.004)
for s in (1, -1):
    p.bloc((s * 0.040, -0.3305, 0.955), (0.050, 0.002, 0.005), hx("b0774a"), 0, rot(0, s * 34, 0))
p.tour((0, -0.330, 0.940), [(0.017, 0), (0.014, 0.006)], TUILE, 9, rot(90, 0, 0))
p.tour((0, -0.322, 1.150), [(0.020, 0), (0.024, 0.012), (0.010, 0.028)], LAITON, 9, rot(90, 0, 0), mat="fer")
p.tour((0.215, 0.05, 1.02), [(0.034, 0), (0.030, 0.014), (0.012, 0.022)], LAITON, 9, rot(0, 90, 0), mat="fer")
p.bloc((0.236, 0.05, 1.18), (0.009, 0.016, 0.17), LAITON, 0.004, mat="fer")
deux_faces(p, [(0.236, 0.05, 1.35), (0.236, 0.05, 1.24), (0.250, 0.13, 1.25), (0.250, 0.13, 1.35), (0.232, 0.21, 1.235), (0.232, 0.21, 1.335)], [(0, 1, 2, 3), (3, 2, 4, 5)], TUILE, "uni")
for i in range(8):
    feuillage(p, (J.uniform(-0.10, 0.10), J.uniform(-0.10, 0.10), 0.0), J.uniform(0.09, 0.15), (LIERRE, LIERREC)[i % 2] * 1.1, (J.uniform(-0.6, 0.6), J.uniform(-0.6, 0.6), 1.0), 0.15)
for x, y, h, c in ((0.13, -0.07, 0.22, "ff7f9e"), (-0.12, -0.09, 0.17, "ffd45a"), (-0.06, 0.13, 0.20, "ffffff")):
    tige(p, [(x * 0.8, y * 0.8, 0), (x, y, h)], 0.006, LIERRE, 4)
    fleur(p, (x, y, h), 0.05, hx(c), 5, rot(J.uniform(-20, 20), J.uniform(-20, 20), 0))
p.fin()


def panneau(nom, cap, x0, y0, L, chapeau=TEAL):
    """un poteau indicateur : chaque flèche porte un vrai nom et montre vraiment le lieu (position et cap du poteau dans le plan)"""
    p = Piece(nom)
    h = 1.36 + 0.34 * len(L)
    p.bloc((0, 0, h / 2 - 0.12), (0.066, 0.066, h / 2 + 0.12), BOISF * 1.15, 0.018, rot(0, 0.8, 0))
    # un petit toit de deux bardeaux et sa boule
    for s in (-1, 1):
        p.bloc((s * 0.075, 0, h + 0.030), (0.105, 0.125, 0.016), chapeau, 0.008, rot(0, s * 34, 0), mat="bois")
    p.tour((0, 0, h + 0.07), [(0.03, 0), (0.045, 0.03), (0.02, 0.07), (0, 0.085)], ORR, 9, mat="fer")
    for k, (mot, tx, ty) in enumerate(L):
        a = np.arctan2(ty - y0, tx - x0) - radians(cap)
        R = rot(0, 0, np.degrees(a)) @ rot(0, J.uniform(-3.5, 3.5), 0)
        z = h - 0.24 - 0.335 * k
        corps = 0.150
        lt = ecrire(Piece("mesure"), mot, lambda x, q: V(0, 0, 0), corps, CREM, 0.19)
        x1 = max(0.30, lt / 2 + 0.13)
        ht = 0.135
        ton = (hx("c98a4e"), hx("b87339"), hx("d29a5c"))[k % 3]
        o = V(0, 0, z)
        w = lambda x, y, q: o + R @ V(x + x1 + 0.015, y, q)  # la flèche part du poteau, qui ne cache donc jamais son nom
        # la planche : une flèche sciée à la main, une fourche à l'autre bout, une fente dans le bois
        O = [(-x1, -ht), (x1 - 0.02, -ht * 1.04), (x1 + 0.17, 0.004), (x1 - 0.02, ht * 1.02), (-x1, ht * 0.97), (-x1 + 0.065, 0.0)]
        I = [(q * 0.965 + 0.004, t * 0.88) for q, t in O]
        n = 6
        P = [w(q, -0.128, t) for q, t in I] + [w(q, -0.116, t) for q, t in O] + [w(q, -0.082, t) for q, t in O] + [w(q, -0.070, t) for q, t in I]
        F = [tuple(range(n))] + [(r * n + (i + 1) % n, r * n + i, (r + 1) * n + i, (r + 1) * n + (i + 1) % n) for r in range(3) for i in range(n)] + [tuple(3 * n + i for i in range(n))[::-1]]
        C = np.concatenate([np.tile(ton, (n, 1)), np.tile(ton * 1.18, (n, 1)), np.tile(ton * 0.9, (n, 1)), np.tile(ton * 0.96, (n, 1))])
        p.ajout(P, F, np.clip(C, 0, 1), 0, "bois", np.array([(q, t) for _ in range(4) for q, t in O]) + J.uniform(0, 9, 2))
        ecrire(p, mot, lambda x, q: w(x + 0.05, -0.1295, q - 0.005), corps, CREM, 0.19)
        ecrire(p, mot, lambda x, q: w(-x + 0.05, -0.0685, q - 0.005), corps, CREM, 0.19)
        for x in (-x1 + 0.055, -x1 + 0.115):
            clou(p, w(x, -0.129, ht * 0.70), R, 0.013)
            clou(p, w(x, -0.129, -ht * 0.70), R, 0.013)
    # une touffe au pied, une pierre
    p.bloc((0.13, 0.09, 0.03), (0.10, 0.08, 0.07), PIERRE, 0.03, rot(0, 0, 25))
    for i in range(12):
        feuillage(p, (J.uniform(-0.12, 0.12), J.uniform(-0.12, 0.12), 0.0), J.uniform(0.09, 0.16), (LIERRE, LIERREC)[i % 2] * 1.1, (J.uniform(-0.6, 0.6), J.uniform(-0.6, 0.6), 1.0), 0.15)
    p.fin()


# le même ordre que dans plan.py (Édredon) puis plan2.py (Flanelle)
VILLAGE, MOULIN_, LAGON_, TEMPLE_, NUIT_ = (0, 2), (-64, 32), (77, -9), (5, 72), (0, 28)
for k, (cap, x, y, L) in enumerate(
    (
        (200, 2.4, -2.6, [("Relais", -9.5, 6.5), ("Lagon", *LAGON_), ("Moulin", *MOULIN_)]),
        (160, 7.4, 43, [("Temple", *TEMPLE_), ("Village", *VILLAGE), ("Phare", 90, 106)]),
        (30, -32.2, 5.2, [("Moulin", *MOULIN_), ("Belvédère", -88, 6), ("Village", *VILLAGE)]),
        (200, 31, -6, [("Lagon", *LAGON_), ("Village", *VILLAGE)]),
        (150, 3.6, 30, [("Temple", *TEMPLE_), ("Village", *VILLAGE)]),
        (200, 2.8, 22.8, [("Orgues", 0, -55), ("Cascade", 24, -2), ("Bergerie", 47, 36)]),
        (200, 3.4, -23.4, [("Orgues", 0, -55), ("Piliers", -38, -40), ("Vergers", 49, -36)]),
        (30, 33.6, 25.8, [("Bergerie", 47, 36), ("Nuit-Blanche", *NUIT_)]),
        (60, -20.6, 20.2, [("Plateau", -44, 27), ("Nuit-Blanche", *NUIT_)]),
        (180, -2.9, 60.4, [("Édredon", 0, 122), ("Nuit-Blanche", *NUIT_)]),
    )
):
    panneau("Panneau%d" % k, cap, x, y, L, TEAL if k < 5 else hx("c06ab8"))
panneau("Panneau", 0, 0, 0, [("Village", 1, 0), ("Moulin", -1, 0)])
p = Piece("Caisse")
_g = np.random.default_rng(31)  # tirage à part : les pièces suivantes gardent le leur
G.uniform(size=20)
_etat = G.bit_generator.state
CLOU = hx("e9c46a")
p.bloc((0, 0, 0.42), (0.375, 0.375, 0.375), hx("5a321e"), 0.02, var=0)
for k in range(5):  # le dessus et ses jours
    ton = (hx("c98a4e"), hx("b87339"), hx("d29a5c"))[(k * 2) % 3] * _g.uniform(0.96, 1.04)
    p.bloc((0, -0.318 + k * 0.159, 0.797), (0.395, 0.0735, 0.022), ton, 0.010, rot(0, 0, _g.uniform(-0.6, 0.6)), var=0)
for a in (0, 90, 180, 270):
    R = rot(0, 0, a)
    for k in range(4):
        ton = (hx("b87036"), hx("c48446"), hx("a9642f"))[(k + a // 90) % 3] * _g.uniform(0.95, 1.05)
        x = -0.262 + k * 0.175
        p.bloc(R @ V(x, -0.388, 0.42), (0.082, 0.020, 0.375), ton, 0.010, R @ rot(0, _g.uniform(-0.7, 0.7), 0), var=0)
        z0 = _g.uniform(0.28, 0.5)  # une veine
        p.bloc(R @ V(x + _g.uniform(-0.04, 0.04), -0.4075, z0), (0.0035, 0.002, _g.uniform(0.03, 0.07)), ton * 0.7, 0, R, var=0)
    for z in (0.085, 0.755):
        p.bloc(R @ V(0, -0.418, z), (0.438, 0.024, 0.070), hx("8a5230"), 0.012, R, var=0)
        for s in (-1, 1):
            for x in (0.13, 0.36):
                p.tour(R @ V(s * x, -0.441, z), [(0.012, 0), (0.010, 0.005), (0.003, 0.008)], CLOU, 8, R @ rot(90, 0, 0))
    p.bloc(R @ V(0, -0.413, 0.42), (0.425, 0.016, 0.045), hx("96592f"), 0.010, R @ rot(0, 39, 0), var=0)
    p.bloc(R @ V(-0.388, -0.388, 0.42), (0.036, 0.036, 0.34), hx("8a5230"), 0.012, R, var=0)  # le montant d'angle
    for z in (0.085, 0.755):  # un coin de fer plié sur l'arête
        for q, d in ((V(-0.395, -0.443, z), (0.050, 0.004, 0.076)), (V(-0.443, -0.395, z), (0.004, 0.050, 0.076))):
            p.bloc(R @ q, d, hx("3d5480"), 0.003, R, var=0)
p.fin()
p = Piece("Tonneau")
_g = np.random.default_rng(12)
FER, FERC = hx("3d5480"), hx("6f8cc0")
galbe = lambda z: 0.288 + 0.112 * (1 - ((z - 0.46) / 0.49) ** 2)
# quinze douves inégales, bombées, séparées par un joint creux ; chacune son bois, plus sombre au pied et aux bouts
_l = _g.uniform(0.8, 1.25, 15)
_a = np.concatenate([[0], np.cumsum(_l / _l.sum() * 2 * pi)])
for i in range(15):
    a0, a1, h = _a[i], _a[i + 1], 0.93 + _g.uniform(-0.007, 0.007)
    ton = (hx("c07a40"), hx("a9642f"), hx("b87036"), hx("cb8a4c"))[(i * 7 + i // 4) % 4] * _g.uniform(0.95, 1.05)
    N, P, C = 9, [], []
    for j in range(N):
        t = j / (N - 1)
        z = h * t
        r = galbe(z) - 0.012 * (j in (0, N - 1))
        for q, e in ((0.0, -0.020), (0.055, -0.003), (0.30, 0.004), (0.70, 0.004), (0.945, -0.003), (1.0, -0.020)):
            a = a0 + (a1 - a0) * q
            P.append(((r + e) * cos(a), (r + e) * sin(a), z))
            C.append(ton * (0.52 if q in (0.0, 1.0) else (0.86 if t in (0, 1) else 0.80 + 0.24 * sin(pi * min(t * 1.15 + 0.06, 1.0)))))
    # le dessus de la douve, puis son dos, à l'intérieur du rebord
    for r, z in ((0.258, h - 0.004), (0.252, 0.84)):
        for q in (0.0, 0.055, 0.30, 0.70, 0.945, 1.0):
            a = a0 + (a1 - a0) * q
            P.append((r * cos(a), r * sin(a), z))
            C.append(ton * (1.12 if z > 0.9 else 0.62))
    p.ajout(P, [(j * 6 + k, j * 6 + k + 1, j * 6 + k + 7, j * 6 + k + 6) for j in range(N + 1) for k in range(5)], np.array(C))
    # une veine du bois, un nœud de temps en temps
    for _ in range(2):
        a, z0, l = a0 + (a1 - a0) * _g.uniform(0.25, 0.75), _g.uniform(0.28, 0.5), _g.uniform(0.07, 0.16)
        V0 = [((galbe(z) + 0.0062) * cos(a + s * w), (galbe(z) + 0.0062) * sin(a + s * w), z) for z, w in ((z0, 0.002), (z0 + l * 0.5, 0.014), (z0 + l, 0.002)) for s in (-1, 1)]
        p.ajout(V0, [(0, 1, 3, 2), (2, 3, 5, 4)], ton * 0.70)
# quatre cerclages de fer : une arête claire en haut, un recouvrement riveté
for z, l, a in ((0.045, 0.030, 0.4), (0.235, 0.036, 2.3), (0.655, 0.036, 4.4), (0.845, 0.030, 1.5)):
    pr = [(-0.012, -1), (0.009, -1), (0.013, -0.80), (0.0145, 0), (0.013, 0.80), (0.009, 1), (-0.012, 1)]
    co = [FER * 0.7, FER * 0.78, FER * 0.95, FER, FERC, FERC * 1.10, FER * 0.8]
    T = np.arange(40) * 2 * pi / 40
    P = np.concatenate([np.stack([(galbe(z + l * q) + e) * np.cos(T), (galbe(z + l * q) + e) * np.sin(T), 0 * T + z + l * q], 1) for e, q in pr])
    F = [(b * 40 + k, b * 40 + (k + 1) % 40, b * 40 + 40 + (k + 1) % 40, b * 40 + 40 + k) for b in range(6) for k in range(40)]
    p.ajout(P, F, np.repeat(np.array(co), 40, 0))
    for d in (-0.10, 0.10):
        c = V(cos(a + d), sin(a + d), 0) * (galbe(z) + 0.017) + V(0, 0, z)
        p.tour(c, [(0.016, -0.006), (0.014, 0.004), (0.006, 0.010)], hx("e9c46a"), 8, rot(0, 90, np.degrees(a + d)))
    q = [V((galbe(z + s * l * 0.98) + 0.0165) * cos(a + b), (galbe(z + s * l * 0.98) + 0.0165) * sin(a + b), z + s * l * 0.98) for b in np.linspace(-0.17, 0.17, 6) for s in (-1, 1)]
    p.ajout(q, [(j * 2, j * 2 + 2, j * 2 + 3, j * 2 + 1) for j in range(5)], FERC * 0.86)
# le couvercle, en retrait : cinq planches coupées en rond, une traverse et sa bonde
for i in range(5):
    y0, y1 = -0.25 + i * 0.1 + 0.004, -0.15 + i * 0.1 - 0.004
    B = [(-((0.0641 - y * y) ** 0.5 if y * y < 0.0641 else 0), y) for y in np.linspace(y0, y1, 5)]
    B += [(-x, y) for x, y in B[::-1]]
    c = (hx("d29a5c"), hx("c18548"), hx("dba968"))[(i * 2) % 3]
    p.ajout([(x, y, 0.872) for x, y in B] + [(x, y, 0.82) for x, y in B], [tuple(range(10))[::-1]] + [(k, (k + 1) % 10, 10 + (k + 1) % 10, 10 + k) for k in range(10)], c)
p.tour((0, 0, 0.80), [(0.256, 0), (0.256, 0.045)], hx("5a321e"), 24)
p.bloc((0.0, 0, 0.886), (0.045, 0.215, 0.014), hx("a9642f"), 0.008, rot(0, 0, 14), var=0)
for s in (-1, 1):
    p.tour(rot(0, 0, 14) @ V(0, s * 0.17, 0) + V(0, 0, 0.898), [(0.014, 0), (0.012, 0.006), (0.004, 0.009)], hx("e9c46a"), 8)
# la bonde de liège, sur le ventre, cerclée de laiton
c, R = V(cos(-1.9), sin(-1.9), 0) * (galbe(0.46) - 0.004) + V(0, 0, 0.46), rot(0, 90, np.degrees(-1.9))
p.tour(c, [(0.052, 0), (0.050, 0.014), (0.036, 0.017)], hx("e9b84e"), 16, R)
p.tour(c, [(0.034, 0.0), (0.030, 0.040), (0.022, 0.046)], hx("e6c79a"), 12, R)


def marque(L, col, a0=-0.55, z0=0.46, e=0.0068):
    """un aplat peint au pochoir sur le ventre du tonneau : L, un polygone convexe (largeur, hauteur) en mètres"""
    L = np.array(L, float)
    q = np.concatenate([[L.mean(0)]] + [L[k] + (L[(k + 1) % len(L)] - L[k]) * np.linspace(0, 1, 6)[:-1, None] for k in range(len(L))])
    q = np.concatenate([q, q[1:] * 0.5 + q[:1] * 0.5])
    n = len(L) * 5
    a, r = a0 + q[:, 0] / 0.40, galbe(z0 + q[:, 1]) + e
    F = [(0, n + 1 + k, n + 1 + (k + 1) % n) for k in range(n)] + [(n + 1 + k, 1 + k, 1 + (k + 1) % n, n + 1 + (k + 1) % n) for k in range(n)]
    p.ajout(np.stack([r * np.cos(a), r * np.sin(a), z0 + q[:, 1]], 1), F, col)


def filet(a, b, w, col, e, a0=-0.55, z0=0.46):
    """un trait peint, d'un point à l'autre du pochoir"""
    a, b = np.array(a, float), np.array(b, float)
    n = np.array([a[1] - b[1], b[0] - a[0]]) / np.linalg.norm(b - a) * w
    q = np.array([a + (b - a) * k / 7 + n * s for k in range(8) for s in (-1, 1)])
    t, r = a0 + q[:, 0] / 0.40, galbe(z0 + q[:, 1]) + e
    p.ajout(np.stack([r * np.cos(t), r * np.sin(t), z0 + q[:, 1]], 1), [(2 * k, 2 * k + 2, 2 * k + 3, 2 * k + 1) for k in range(7)] + [(2 * k + 1, 2 * k + 3, 2 * k + 2, 2 * k) for k in range(7)], col)


# le pochoir de la poste : une enveloppe et son cachet
marque([(-0.105, -0.068), (0.105, -0.068), (0.105, 0.068), (-0.105, 0.068)], hx("f6ead0"), e=0.0075)
for s in (-1, 1):
    filet((s * 0.040, 0.004), (s * 0.101, -0.064), 0.0028, hx("d3b089"), 0.0098)
    filet((0.0, -0.014), (s * 0.103, 0.066), 0.0042, hx("b0774a"), 0.0108)
marque([(0.025 * cos(k * pi / 6), 0.025 * sin(k * pi / 6) - 0.012) for k in range(12)], hx("e2503f"), e=0.0135)
p.fin()
G.bit_generator.state = _etat


def roche(sd, e):
    q = np.random.default_rng(sd)
    n = [v / np.linalg.norm(v) for v in q.normal(size=(15, 3))]
    h = q.uniform(0.55, 0.82, 15)
    s = np.array(e)

    def f(p):
        a = p / s
        d = np.linalg.norm(a, axis=-1) - 0.86
        for m, k in zip(n, h):
            d = smax(d, a @ m - k, 0.05)
        return d * min(e)

    return f


for i, e in enumerate(((0.75, 0.62, 0.62), (1.0, 0.72, 0.95), (0.6, 0.6, 0.42))):
    p = Piece("Rocher%d" % i)
    f = roche(i + 4, e)
    p.forme(
        f,
        -np.array(e) * 1.1,
        np.array(e) * 1.1,
        0.055,
        lambda P: hx("a9a5bd")
        * (1.0 + 0.10 * (P[:, 2:] / e[2]))
        * np.where(P[:, 2:] > e[2] * 0.42 + 0.07 * np.sin(P[:, :1] * 9), np.array([[0.72, 1.12, 0.55]]), 1),
        700,
    )
    p.fin(60)
p = Piece("Champignon")
p.forme(cone((0, 0, -0.2), (0, 0, 0.75), 0.30, 0.17), (-0.45, -0.45, -0.6), (0.45, 0.45, 1.0), 0.05, CREM, 300)
etat = G.bit_generator.state
CH, RH = V(0, 0, 0.78), V(0.95, 0.95, 0.52)
f = lambda q: smax(ellip(CH, RH)(q), -(q[..., 2] - 0.70 + 0.12 * np.clip(1 - np.hypot(q[..., 0], q[..., 1]), 0, 1)), 0.08)
p.forme(f, (-1.05, -1.05, 0.55), (1.05, 1.05, 1.4), 0.04, hx("f0506a"), 2600)


def pastille_ronde(a, r, t, col=CREM, ep=0.016, n=36):
    """un point posé sur le chapeau : du volume plutôt que de la peinture, donc un bord net de près comme de loin"""
    c = CH + RH * V(r * cos(a), r * sin(a), (1 - r * r) ** 0.5)
    N = (c - CH) / RH**2
    N /= np.linalg.norm(N)
    X = np.cross(N, (0, 0, 1.0) if r > 0.01 else (1.0, 0, 0))
    X /= np.linalg.norm(X)
    Y = np.cross(N, X)
    P = []
    for q, h in ((1, -0.02), (1, ep * 0.55), (0.93, ep), (0.5, ep * 1.25)):
        for i in range(n):
            b = i / n * 2 * pi
            d = c + t * q * (X * cos(b) + Y * sin(b)) - CH
            d = d / np.linalg.norm(d / RH)
            m = d / RH**2
            P.append(CH + d + m / np.linalg.norm(m) * h)
    P.append(c + N * ep * 1.35)
    F = [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for k in range(3) for i in range(n)] + [
        (3 * n + i, 3 * n + (i + 1) % n, 4 * n) for i in range(n)
    ]
    p.ajout(P, F, col)


pastille_ronde(0, 0, 0.25)
for k in range(5):
    pastille_ronde(k * 1.2566 + 0.3, 0.66, 0.175)
    pastille_ronde(k * 1.2566 + 0.95, 0.90, 0.105)
    pastille_ronde(k * 1.2566 + 0.72, 0.43, 0.055)
p.tour(
    (0, 0, 0), [(0.80, 0.725), (0.915, 0.712), (0.90, 0.675), (0.60, 0.640), (0.16, 0.62)], hx("ffd9c2"), 40
)  # le dessous et ses lamelles
for k in range(28):
    a = k / 28 * 2 * pi
    p.bloc((0.55 * cos(a), 0.55 * sin(a), 0.638), (0.31, 0.008, 0.022), hx("e9b79d"), 0, rot(0, -6, np.degrees(a)))
G.bit_generator.state = etat
G.uniform(size=1)
p.fin(50)
p = Piece("Anneau")
n, m, P, C = 64, 16, [], []
for i in range(n):  # un gros tore bien rond, d'un or franc
    a = i / n * 2 * pi
    for j in range(m):
        b = j / m * 2 * pi
        P.append(((0.52 + 0.092 * cos(b)) * sin(a), 0.092 * sin(b), (0.52 + 0.092 * cos(b)) * cos(a)))
        C.append(ORR)
p.ajout(P, [(((i + 1) % n) * m + j, ((i + 1) % n) * m + (j + 1) % m, i * m + (j + 1) % m, i * m + j) for i in range(n) for j in range(m)], np.array(C), 0, "uni")
for k in range(4):  # quatre grosses bagues bleues, arrondies
    a0 = k * pi / 2 + pi / 4
    for da, r0, ton in ((0.0, 0.132, TEAL),):
        P, prof = [], [(-0.20, 0.10), (-0.19, 0.122), (-0.165, 0.132), (0.165, 0.132), (0.19, 0.122), (0.20, 0.10)]
        for x, r_ in prof:
            a = a0 + x
            for b in np.linspace(0, 2 * pi, 19)[:-1]:
                P.append(((0.52 + r_ * cos(b)) * sin(a), r_ * sin(b), (0.52 + r_ * cos(b)) * cos(a)))
        p.ajout(P, [((i + 1) * 18 + j, (i + 1) * 18 + (j + 1) % 18, i * 18 + (j + 1) % 18, i * 18 + j) for i in range(5) for j in range(18)] + [tuple(range(18)), tuple(5 * 18 + j for j in range(18))[::-1]], ton, 0, "uni")
p.fin()
p = Piece("Lettre", False)
p.bloc((0, 0, 0), (0.30, 0.026, 0.20), CREM, 0.014, var=0, mat="uni")
for y, s in ((-0.029, 1), (0.029, -1)):
    if s > 0:  # le dos : trois rabats, le cachet de cire
        for L_, c in (([(-0.29, -0.19), (0.0, 0.01), (-0.29, 0.19)], 0.95), ([(0.29, 0.19), (0.0, 0.01), (0.29, -0.19)], 0.95), ([(-0.29, -0.19), (0.29, -0.19), (0.0, 0.035)], 0.99), ([(0.29, 0.19), (-0.29, 0.19), (0.0, -0.035)], 1.03)):
            z = {0.95: 0.0, 0.99: 0.004, 1.03: 0.008}[c]
            p.ajout([(x, y - z, q) for x, q in L_], [(0, 1, 2)], CREM * c * (0.94 if c < 1 else 0.985), 0, "uni")
            for a, b in ((L_[0], L_[1]), (L_[1], L_[2])):
                tige(p, [(a[0], y - z - 0.001, a[1]), (b[0], y - z - 0.001, b[1])], 0.0035, hx("c9a877"), 4)
        b = np.linspace(0, 2 * pi, 19)[:-1]
        p.tour((0, y - 0.006, -0.015), [(0.066, 0), (0.070, 0.008), (0.060, 0.016), (0.044, 0.016), (0.042, 0.012)], TUILE, 18, rot(90, 0, 0), mat="uni")
        deux_faces(p, [(0.026 * sin(t) * (1.0 if k % 2 else 0.45), y - 0.020, -0.015 + 0.026 * cos(t) * (1.0 if k % 2 else 0.45)) for k, t in enumerate(np.linspace(0, 2 * pi, 11)[:-1])], [tuple(range(10))], TUILE * 1.12, "uni")
    else:  # la face : un timbre, une adresse, le liseré par avion
        for k in range(14):
            x = -0.27 + k * 0.0415
            for z in (-0.186, 0.186):
                p.bloc((x, y, z), (0.013, 0.002, 0.010), (TUILE, hx("4a97cf"))[k % 2], 0, rot(0, 25, 0))
        p.bloc((-0.20, y, 0.105), (0.050, 0.003, 0.055), ORR, 0.002)
        p.tour((-0.20, y + 0.003, 0.105), [(0.028, 0), (0.028, 0.002)], TUILE, 10, rot(-90, 0, 0))
        for k, l in enumerate((0.13, 0.15, 0.09)):
            p.bloc((0.02 + 0.02, y, 0.02 - k * 0.048), (l, 0.002, 0.007), hx("7d6a9c"), 0)
p.fin()
p = Piece("Timbre")
n = 9
q = []
for i in range(n):
    q.append((-1 + 2 * i / n, -1.2))
    q.append((-1 + 2 * (i + 0.5) / n, -1.08))
for i in range(11):
    q.append((1, -1.2 + 2.4 * i / 11))
    q.append((0.88, -1.2 + 2.4 * (i + 0.5) / 11))
for i in range(n):
    q.append((1 - 2 * i / n, 1.2))
    q.append((1 - 2 * (i + 0.5) / n, 1.08))
for i in range(11):
    q.append((-1, 1.2 - 2.4 * i / 11))
    q.append((-0.88, 1.2 - 2.4 * (i + 0.5) / 11))
k = len(q)
P = [(x * 0.2, y, z * 0.2) for y in (-0.025, 0.025) for x, z in q]
p.ajout(P, [tuple(range(k)), tuple(range(k, 2 * k))[::-1]] + [(i, k + i, k + (i + 1) % k, (i + 1) % k) for i in range(k)], CREM)
p.bloc((0, 0, 0), (0.145, 0.034, 0.185), ORR, 0.005, var=0)
for y in (-0.036, 0.036):
    p.tour((0, y, 0.0), [(0, -0.006), (0.085, -0.006), (0.085, 0.006), (0, 0.006)], TUILE, 14, rot(90, 0, 0))
    p.bloc((0, y, -0.12), (0.10, 0.006, 0.02), TUILE, 0)
p.fin()
p = Piece("Plume")
P = []
F = []
for i in range(9):
    t = i / 8
    w = 0.055 * sin(pi * min(1, t * 0.9 + 0.08)) ** 0.7
    y = 0.05 * t * t
    P += [(-w, y + 0.012, t * 0.3), (0, y, t * 0.3), (w, y + 0.012, t * 0.3)]
for i in range(8):
    a = i * 3
    F += [(a, a + 1, a + 4, a + 3), (a + 1, a + 2, a + 5, a + 4)]
p.ajout(P, F, CREM)
p.fin()
for i in range(4):
    q = np.random.default_rng(20 + i)
    b = [(q.uniform(-1, 1) * 1.0, q.uniform(-0.6, 0.6), q.uniform(-0.05, 0.35), q.uniform(0.34, 0.6)) for _ in range(11)]
    b = [(x, y, z * (1 - abs(x) * 0.6), r * (1.12 - abs(x) * 0.45)) for x, y, z, r in b]

    def f(P, b=b):
        d = None
        for x, y, z, r in b:
            e = np.linalg.norm(P - V(x, y, z), axis=-1) - r
            d = e if d is None else smin(d, e, 0.07)
        return smax(d, -(P[..., 2] + 0.22), 0.22)

    p = Piece("Nuage%d" % i)
    p.forme(f, (-1.9, -1.4, -0.5), (1.9, 1.4, 1.2), 0.062, np.ones(3), 3600)
    p.fin(180)


# --- Grognon, un mauvais rêve
def grog():
    b = lambda q: smin(
        smin(
            smin(ellip((0, 0, 0.40), (0.42, 0.38, 0.38))(q), cone((0.16, 0.05, 0.66), (0.34, 0.02, 0.98), 0.13, 0.03)(q), 0.10),
            cone((-0.16, 0.05, 0.66), (-0.34, 0.02, 0.98), 0.13, 0.03)(q),
            0.10,
        ),
        cone((0, 0.25, 0.40), (0, 0.52, 0.62), 0.16, 0.02)(q),
        0.12,
    )
    pie = lambda q: np.minimum(
        ellip((0.17, -0.06, 0.05), (0.11, 0.15, 0.07))(q), ellip((-0.17, -0.06, 0.05), (0.11, 0.15, 0.07))(q)
    )
    f = lambda q: smin(b(q), pie(q), 0.03)
    P, F = mailler(f, (-0.6, -0.55, -0.05), (0.6, 0.65, 1.1), 0.024)
    o = objet("Grognon", P, F, "grognon", 5200, f)
    P = sommets(o)
    x, y, z = P.T
    couleurs(
        o,
        np.stack(
            [
                champ(0.13 - ellip((0, -0.36, 0.27), (0.24, 0.16, 0.18))(P) - 0.13),
                champ(np.maximum(0.10 - z, z - 0.86)),
                np.zeros(len(P)),
                np.ones(len(P)),
            ],
            1,
        ),
    )
    O = [o]
    for s in (1, -1):
        O.append(pastille("GOeil" + cote(s), b, (s * 0.155, 0, 0.47), 0.095, 0.105, "oeil_" + cote(s), 12, 0.004))
    O.append(pastille("GBouche", b, (0, 0, 0.29), 0.10, 0.05, "bouche", 12, 0.004))
    return O


from renard_corps import pastille, cote


def parent(nom, O):
    r = bpy.data.objects.new(nom, None)
    bpy.context.collection.objects.link(r)
    for o in O:
        o.parent = r


parent("GrognonP", grog())


# --- Madame Cachet, tortue
def cachet():
    O = []
    tete = lambda q: smin(ellip((0, -0.10, 1.13), (0.25, 0.24, 0.215))(q), ellip((0, -0.27, 1.05), (0.17, 0.15, 0.12))(q), 0.10)
    cou = cone((0, 0.02, 0.70), (0, -0.05, 1.05), 0.13, 0.12)
    tr = lambda q: smin(ellip((0, 0.02, 0.52), (0.31, 0.27, 0.36))(q), cou(q), 0.08)
    j = lambda q: np.minimum(
        cone((0.15, -0.02, 0.25), (0.16, -0.03, 0.08), 0.11, 0.12)(q),
        cone((-0.15, -0.02, 0.25), (-0.16, -0.03, 0.08), 0.11, 0.12)(q),
    )
    pied = lambda q: np.minimum(
        ellip((0.16, -0.07, 0.06), (0.12, 0.16, 0.08))(q), ellip((-0.16, -0.07, 0.06), (0.12, 0.16, 0.08))(q)
    )
    qu = cone((0, 0.28, 0.22), (0, 0.46, 0.16), 0.08, 0.015)
    f = lambda q: smin(smin(smin(tr(q), j(q), 0.06), pied(q), 0.03), qu(q), 0.04)
    P, F = mailler(f, (-0.45, -0.42, -0.03), (0.45, 0.6, 1.0), 0.022)
    o = objet("CCorps", P, F, "tortue", 7000, f)
    P = sommets(o)
    x, y, z = P.T
    couleurs(
        o,
        np.stack(
            [champ(-ellip((0, -0.24, 0.50), (0.24, 0.12, 0.30))(P)), np.zeros(len(P)), np.zeros(len(P)), np.ones(len(P))], 1
        ),
    )
    O.append(o)
    f = lambda q: smax(ellip((0, 0.18, 0.56), (0.42, 0.34, 0.46))(q), (q[..., 1] * -1 + 0.02) * 1.0, 0.05)
    P, F = mailler(f, (-0.5, -0.1, 0.0), (0.5, 0.65, 1.15), 0.022)
    o = objet("CCarapace", P, F, "carapace", 6000, f)
    P = sommets(o)
    x, y, z = P.T
    c = [(0, 0.5, 0.56)] + [(0.27 * cos(a), 0.42, 0.56 + 0.30 * sin(a)) for a in np.arange(6) * pi / 3]
    dd = np.sort(np.stack([np.linalg.norm((P - V(*q)) * V(1, 0.6, 1), axis=1) for q in c], 1), 1)
    couleurs(o, np.stack([champ(0.018 - (dd[:, 1] - dd[:, 0]) * 0.6), champ(0.10 - y), np.zeros(len(P)), np.ones(len(P))], 1))
    O.append(o)
    # châle
    f = lambda q: smax(
        smin(tore((0, 0.0, 0.83), 0.20, 0.075, None, 1.1)(q), ellip((0, 0.0, 0.76), (0.33, 0.27, 0.12))(q), 0.08),
        -ellip((0, 0, 0.6), (0.2, 0.18, 0.3))(q),
        0.02,
    )
    P, F = mailler(f, (-0.45, -0.4, 0.55), (0.45, 0.4, 1.0), 0.02)
    O.append(objet("CChale", P, F, "chale", 3500, f))
    f = ellip((0, -0.27, 0.80), (0.045, 0.025, 0.045))
    P, F = mailler(f, (-0.07, -0.32, 0.73), (0.07, -0.22, 0.87), 0.009)
    O.append(objet("CBroche", P, F, "or", 400, f))
    for s in (1, -1):
        f = lambda q, s=s: smin(
            smin(
                cone((s * 0.27, -0.02, 0.70), (s * 0.39, -0.08, 0.50), 0.085, 0.075)(q),
                cone((s * 0.39, -0.08, 0.50), (s * 0.36, -0.25, 0.42), 0.075, 0.08)(q),
                0.03,
            ),
            ellip((s * 0.355, -0.29, 0.42), (0.09, 0.10, 0.085))(q),
            0.03,
        )
        P, F = mailler(f, (min(s * 0.15, s * 0.52), -0.45, 0.28), (max(s * 0.15, s * 0.52), 0.12, 0.85), 0.018)
        o = objet("CBras" + cote(s), P, F, "tortue", 1800, f)
        couleurs(o, np.zeros((len(sommets(o)), 4)))
        # le bras tourne autour de l'épaule, pas autour des pieds
        from mathutils import Matrix

        e = Vector((s * 0.27, -0.02, 0.70))
        o.data.transform(Matrix.Translation(-e))
        o.location = e
        O.append(o)
    T = []
    P, F = mailler(tete, (-0.35, -0.5, 0.85), (0.35, 0.2, 1.45), 0.018)
    o = objet("CTete", P, F, "tortue", 5000, tete)
    P = sommets(o)
    couleurs(
        o, np.stack([champ(np.minimum(1.075 - P[:, 2], -0.05 - P[:, 1])), np.zeros(len(P)), np.zeros(len(P)), np.ones(len(P))], 1)
    )
    T.append(o)
    for s in (1, -1):
        T.append(pastille("COeil" + cote(s), tete, (s * 0.105, 0, 1.17), 0.058, 0.068, "oeil_" + cote(s), 12, 0.003))
        f = tore((s * 0.108, -0.325, 1.17), 0.082, 0.011, rot(82, 0, s * 14))
        P, F = mailler(f, (s * 0.108 - 0.12, -0.40, 1.05), (s * 0.108 + 0.12, -0.24, 1.30), 0.0075)
        T.append(objet("CLunette", P, F, "or", 1200, f))
    f = cone((-0.035, -0.345, 1.18), (0.035, -0.345, 1.18), 0.01, 0.01)
    P, F = mailler(f, (-0.07, -0.38, 1.15), (0.07, -0.31, 1.21), 0.006)
    T.append(objet("CPont", P, F, "or", 300, f))
    T.append(pastille("CBouche", tete, (0, 0, 1.015), 0.075, 0.032, "bouche", 12, 0.003))
    f = lambda q: smin(
        smin(ellip((0, 0.02, 1.33), (0.17, 0.17, 0.10))(q), ellip((0, 0.06, 1.44), (0.11, 0.11, 0.10))(q), 0.04),
        smin(ellip((0.17, -0.02, 1.26), (0.08, 0.10, 0.09))(q), ellip((-0.17, -0.02, 1.26), (0.08, 0.10, 0.09))(q), 0.02),
        0.05,
    )
    P, F = mailler(f, (-0.32, -0.2, 1.1), (0.32, 0.25, 1.6), 0.018)
    T.append(objet("CChignon", P, F, "cheveux", 2600, f))
    t = bpy.data.objects.new("CTeteP", None)
    bpy.context.collection.objects.link(t)
    t.location = (0, -0.03, 0.95)
    for o in T:
        o.parent = t
        o.location = (0, 0.03, -0.95)
    O.append(t)
    return O


parent("CachetP", cachet())
bpy.ops.export_scene.gltf(
    filepath=D + "/../../jeu/modeles/decor.glb", export_format="GLB", export_vertex_color="ACTIVE", export_all_vertex_colors=False
)
for o in bpy.data.objects:
    if o.type == "MESH":
        print("OBJ", o.name, len(o.data.polygons), end=" | ")
