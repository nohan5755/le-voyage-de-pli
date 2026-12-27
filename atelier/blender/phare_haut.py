"""Le sommet du Phare, là où l'on trouve Aurore : inclus par decor2.py, avec ses variables (p, PIERRE, J…).
Le plancher reste à la même hauteur (25,21) et l'ouverture de la balustrade au même endroit : l'escalade ne change pas."""

HP = 25.21  # le dessus du plancher
af = radians(17 * 38)
loin = lambda a: abs((a - af + pi) % (2 * pi) - pi)  # l'écart avec l'ouverture
arc = lambda r, z, a: (r * cos(a), r * sin(a), z)


def anneau(r0, r1, z0, z1, n, col, mat, jeu=0.012, tons=None, a0=0.0):
    """des dalles en éventail, une par une, bord biseauté"""
    for i in range(n):
        a, b = a0 + i / n * 2 * pi + jeu / r1, a0 + (i + 1) / n * 2 * pi - jeu / r1
        T = np.linspace(a, b, 4)
        g = np.array([(r1 * cos(t), r1 * sin(t)) for t in T] + [(r0 * cos(t), r0 * sin(t)) for t in T[::-1]])
        m = g.mean(0)
        k = len(g)
        c = np.clip((col if tons is None else tons[i % len(tons)]) * J.uniform(0.94, 1.08), 0, 1)
        h = z1 + J.uniform(-0.006, 0.006)
        P = [(x, y, z0) for x, y in g] + [(x, y, h - 0.014) for x, y in g] + [(*(m + (q - m) * (1 - 0.022 / np.linalg.norm(q - m))), h) for q in g]
        F = [(j * k + q, j * k + (q + 1) % k, j * k + k + (q + 1) % k, j * k + k + q) for j in range(2) for q in range(k)] + [tuple(range(2 * k, 3 * k))]
        d = J.uniform(0, 9, 2)
        am = (a + b) / 2
        uv = [(q[0] * cos(am) + q[1] * sin(am), -q[0] * sin(am) + q[1] * cos(am)) + d for q in np.array(P)[:, :2]]
        p.ajout(P, F, np.concatenate([np.repeat([c * 0.72], k, 0), np.repeat([np.clip(c * 1.10, 0, 1)], k, 0), np.repeat([c], k, 0)]), 0, mat, uv)


def lisse(r, z, e, h, col, mat, seuil, n=96):
    """une main courante cintrée, ouverte devant la dernière marche"""
    T = [t for t in np.linspace(af + seuil, af + 2 * pi - seuil, n)]
    Q = [(-e, -h), (-e * 0.55, -h * 1.15), (e * 0.55, -h * 1.15), (e, -h), (e, h * 0.4), (e * 0.55, h), (-e * 0.55, h), (-e, h * 0.4)]
    R_ = [[((r + x) * cos(t), (r + x) * sin(t), z + y) for x, y in Q] for t in T]
    bande(p, R_, col, True, mat)
    for t, s in ((T[0], 1), (T[-1], -1)):  # les bouts, tournés en boule
        p.tour(arc(r, z - 0.10, t), [(0.03, 0), (0.12, 0.05), (0.13, 0.12), (0.08, 0.20), (0, 0.23)], ORR, 12, mat="fer")


# --- la corniche : elle s'évase, portée par des consoles de pierre
p.tour((0, 0, 23.9), [(3.28, 0), (3.44, 0.10), (3.44, 0.22), (3.60, 0.30), (5.05, 0.78), (5.32, 0.84), (5.50, 0.93), (5.56, 1.05), (5.56, 1.18), (5.50, 1.29), (2.4, 1.295)], CREM * 0.97, 64, mat="enduit")
p.tour((0, 0, 24.86), [(5.50, -0.02), (5.60, 0.0), (5.62, 0.06), (5.60, 0.12), (5.50, 0.14)], ORR * 0.98, 64, mat="fer")
for i in range(20):
    a = (i + 0.5) / 20 * 2 * pi
    R = rot(0, 0, np.degrees(a))
    for x, z, l, h in ((4.55, 24.44, 0.42, 0.10), (4.18, 24.26, 0.42, 0.12), (3.72, 24.02, 0.34, 0.17)):
        p.bloc(R @ V(x, 0, z), (l, 0.13, h), PIERRE * J.uniform(1.0, 1.12), 0.045, R, var=0)
    p.tour(R @ V(4.98, 0, 24.40), [(0.0, -0.12), (0.07, -0.07), (0.09, 0.0), (0.05, 0.07)], ORR, 10, mat="fer")
# --- le sol : une margelle de pierre, un filet de laiton, un pont de bois, un filet, des dalles bleues et crème au pied de la lampe
anneau(4.86, 5.50, 25.10, HP, 36, PIERRE * 1.10, "pierre", tons=(PIERRE * 1.14, PIERRE * 1.04, PIERRE * 1.09))
p.tour((0, 0, HP - 0.05), [(4.80, 0), (4.80, 0.056), (4.86, 0.056), (4.86, 0)], ORR, 72, mat="fer")
anneau(3.24, 4.80, 25.10, HP, 60, BOIS * 1.12, "bois", 0.010, tons=(BOIS * 1.16, BOIS * 1.02, BOIS * 1.22, BOIS * 1.08, BOIS * 0.98))
for i in range(60):
    a = (i + 0.5) / 60 * 2 * pi
    for r in (3.36, 4.68):
        clou(p, arc(r, HP + 0.001, a), rot(-90, 0, 0), 0.020, LAITON)
p.tour((0, 0, HP - 0.05), [(3.18, 0), (3.18, 0.056), (3.24, 0.056), (3.24, 0)], ORR, 60, mat="fer")
anneau(2.20, 3.18, 25.10, HP, 24, CREM, "pierre", tons=(TEAL * 1.12, CREM * 0.98))
# la rose des vents, incrustée dans le bois : huit pointes, quatre lettres
for i in range(8):
    a = i / 8 * 2 * pi
    R = rot(0, 0, np.degrees(a))
    l, e = (0.62, 0.20) if i % 2 == 0 else (0.40, 0.13)
    for s, ton in ((1, ORR), (-1, ORR * 0.80)):
        P = [R @ V(3.30, 0, HP + 0.006), R @ V(3.30, s * e, HP + 0.006), R @ V(3.30 + l, 0, HP + 0.006)]
        p.ajout(P, [(0, 2, 1) if s > 0 else (0, 1, 2)], ton, mat="fer")
    if i % 2 == 0:
        ecrire(p, "ENOS"[i // 2], lambda x, z, R=R: R @ V(4.28 + z, -x, HP + 0.007), 0.34, NUIT * 1.1)
# --- la balustrade : des poteaux tournés, une main courante de bois, des barreaux de fer et leur boucle
n = 22
A_ = [af + 0.36 + (2 * pi - 0.72) * i / n for i in range(n + 1)]
for i, a in enumerate(A_):
    p.tour(arc(5.2, HP - 0.01, a), [(0.125, 0), (0.125, 0.10), (0.085, 0.14), (0.062, 0.24), (0.085, 0.40), (0.092, 0.50), (0.062, 0.64), (0.080, 0.76), (0.095, 0.84)], TEAL * (1.08 if i % 2 else 1.0), 12, mat="bois")
    p.tour(arc(5.2, HP + 0.94, a), [(0.05, 0), (0.095, 0.05), (0.105, 0.11), (0.075, 0.18), (0.0, 0.215)], ORR, 12, mat="fer")
lisse(5.2, HP + 0.875, 0.105, 0.055, BOIS * 1.18, "bois", 0.345)
lisse(5.2, HP + 0.16, 0.040, 0.030, NUIT * 1.25, "fer", 0.355)
lisse(5.2, HP + 0.64, 0.034, 0.024, NUIT * 1.25, "fer", 0.355)
for a, b in zip(A_[:-1], A_[1:]):
    for t in (0.25, 0.5, 0.75):
        q = a + (b - a) * t
        tige(p, [arc(5.2, HP + z, q) for z in (0.14, 0.64)], 0.022, NUIT * 1.3, 6, "fer")
    m = (a + b) / 2
    X, Z = V(-sin(m), cos(m), 0), V(0, 0, 1)
    for s in (-1, 1):  # deux volutes dos à dos, sous la main courante
        tige(p, volute(V(*arc(5.2, HP + 0.745, m)) + X * s * 0.20, 0.080, X * -s, Z, 1.3, 1, 16), 0.013, ORR, 5, "fer")
    p.tour(V(*arc(5.2, HP + 0.40, m)) + V(cos(m), sin(m), 0) * 0.0, [(0.0, -0.06), (0.055, -0.03), (0.055, 0.03), (0.0, 0.06)], ORR, 8, mat="fer")
# les fanions de signalisation, accrochés dehors
FL = (hx("e85a45"), hx("ffc53d"), hx("2cb2c7"), CREM, hx("8a6cd0"))
for i in list(range(3, 9)) + list(range(13, 19)):
    a, b = A_[i], A_[i + 1]
    for q in range(3):
        t0, t1 = (q + 0.14) / 3, (q + 0.86) / 3
        g = lambda t, h, o=0.0: arc(5.32 + o, HP + 0.80 - 0.34 * t * (1 - t) - h, a + (b - a) * t)
        deux_faces(p, [g(t0, 0), g((t0 + t1) / 2, 0), g(t1, 0), g(t1 - 0.05, 0.17, 0.03), g((t0 + t1) / 2, 0.33, 0.06), g(t0 + 0.05, 0.17, 0.03)], [(0, 1, 4, 5), (1, 2, 3, 4)], FL[(i * 3 + q) % 5], "tissu", 0.9)
    corde(p, [arc(5.31, HP + 0.81 - 0.34 * t * (1 - t), a + (b - a) * t) for t in np.linspace(0, 1, 9)], 0.014, CREM, 5)
# --- le socle de la lampe : deux assises de pierre, un bandeau bleu semé d'étoiles, une tablette de laiton
p.tour((0, 0, 25.2), [(2.24, 0), (2.24, 0.60), (2.0, 0.66)], PIERRE * 0.9, 40)
for j_, (z, q, ht, m) in enumerate(((25.29, 2.30, 0.085, 18), (25.74, 2.27, 0.055, 22))):
    for i in range(m):
        a = (i + 0.5 * j_) / m * 2 * pi
        p.bloc(arc(q, z, a), (0.10, pi * q / m - 0.012, ht), PIERRE * J.uniform(1.02, 1.16), 0.030, rot(0, 0, np.degrees(a)), var=0)
p.tour((0, 0, 25.38), [(2.29, 0), (2.29, 0.30)], TEAL * 0.98, 48, mat="enduit")
for i in range(12):
    a = (i + 0.5) / 12 * 2 * pi
    R = rot(0, 0, np.degrees(a))
    E = [R @ V(2.305, r * sin(t), 25.53 + r * cos(t)) for t, r in [(k * pi / 5, 0.105 if k % 2 == 0 else 0.046) for k in range(10)]]
    p.ajout([R @ V(2.325, 0, 25.53)] + E, [(0, 1 + (k + 1) % 10, 1 + k) for k in range(10)], ORR, mat="fer")
p.tour((0, 0, 25.80), [(2.05, -0.02), (2.36, 0.0), (2.40, 0.035), (2.36, 0.07), (2.18, 0.078), (2.17, 0.079), (0.9, 0.085)], [ORR, ORR, ORR, ORR, ORR, TEAL * 0.92, TEAL * 0.92], 48, mat="uni")
# --- la cage : huit montants moulurés, des croisillons, des arcs, une ceinture
for i in range(8):
    a = i / 8 * 2 * pi
    R = rot(0, 0, np.degrees(a))
    p.bloc(R @ V(1.95, 0, 27.3), (0.075, 0.075, 1.46), NUIT, 0.022, R)
    p.bloc(R @ V(2.03, 0, 27.3), (0.018, 0.030, 1.40), ORR * 0.95, 0.008, R, mat="fer")
    for z, e in ((25.95, 0.13), (28.58, 0.13)):
        p.bloc(R @ V(1.95, 0, z), (e, e, 0.075), ORR, 0.025, R, mat="fer")
    b = (i + 1) / 8 * 2 * pi
    A, B_ = V(*arc(1.95, 0, a)), V(*arc(1.95, 0, b))
    c = lambda t, z: A * (1 - t) + B_ * t + V(0, 0, z)
    tige(p, [c(0, 26.42), c(1, 26.42)], 0.030, NUIT * 1.2, 6, "fer")
    for t in (1 / 3, 2 / 3):  # les petits fers du bas, en losange
        tige(p, [c(t, 25.88), c(t, 26.42)], 0.020, NUIT * 1.3, 6, "fer")
    # un arc doré ferme le haut de chaque baie
    tige(p, [c(0.5 - 0.5 * cos(t), 28.02 + 0.44 * sin(t)) for t in np.linspace(0, pi, 15)], 0.030, ORR, 6, "fer")
    for s in (-1, 1):
        tige(p, volute(c(0.5 + s * 0.40, 28.36), 0.11, (B_ - A) / np.linalg.norm(B_ - A) * -s, (0, 0, 1), 1.3, 1, 14), 0.014, ORR, 5, "fer")
p.tour((0, 0, 28.60), [(1.80, 0), (2.12, 0.0), (2.18, 0.05), (2.10, 0.14), (1.80, 0.14)], NUIT * 1.15, 40, mat="fer")
p.tour((0, 0, 28.56), [(1.86, 0), (0.0, 0.02)], CREM * 0.9, 32, mat="uni")
# --- la monture de la lentille : un pied tourné, huit côtes de laiton, deux couronnes, un brûleur
p.tour((0, 0, 25.86), [(0.95, 0), (0.95, 0.05), (0.62, 0.10), (0.40, 0.14), (0.34, 0.20), (0.52, 0.27), (0.88, 0.30), (0.92, 0.36), (0.80, 0.40)], ORR, 28, mat="fer")
p.tour((0, 0, 28.62), [(0.80, 0), (0.90, -0.04), (0.88, 0.05), (0.30, 0.09)], ORR, 28, mat="fer")
for i in range(8):
    a = i / 8 * 2 * pi
    tige(p, [arc(1.07 * (1 - (abs(z) / 1.62) ** 2.4) ** 0.5 + 0.03, 27.4 + z, a) for z in np.linspace(-1.22, 1.24, 15)], 0.030, ORR, 6, "fer")
# --- la vie d'Aurore, du côté opposé à la dernière marche et à sa place
g = lambda deg, r: V(*arc(r, HP + 0.005, af + radians(deg)))
c = g(190, 4.25)  # la longue-vue sur son trépied, pointée vers le large
for k in range(3):
    b = af + radians(190 + 60 + 120 * k)
    tige(p, [c + V(0.34 * cos(b), 0.34 * sin(b), 0), c + V(0.03 * cos(b), 0.03 * sin(b), 0.98)], (0.030, 0.024), BOISF * 1.3, 7, "bois")
b = af + radians(190)
u = V(cos(b) * 0.95, sin(b) * 0.95, 0.24)
u /= np.linalg.norm(u)
Rl = np.stack([np.cross(u, (0, 0, 1.0)) / np.linalg.norm(np.cross(u, (0, 0, 1.0))), np.cross(u, np.cross(u, (0, 0, 1.0))) * -1, u], 1)
p.tour(c + V(0, 0, 1.05), [(0.0, -0.50), (0.05, -0.50), (0.055, -0.42), (0.042, -0.40), (0.045, -0.10), (0.062, -0.09), (0.062, -0.04), (0.055, -0.03), (0.062, 0.30), (0.082, 0.31), (0.086, 0.40), (0.07, 0.40), (0.0, 0.37)], [ORR, ORR, ORR, BOIS, BOIS, ORR, ORR, TEAL, TEAL, ORR, ORR, VERRE, VERRE], 16, Rl, mat="fer")
c = g(152, 4.35)  # un rouleau de cordage
for k in range(4):
    corde(p, rond(c + V(0, 0, 0.05 + 0.075 * k), 0.30 - 0.012 * k, 22), 0.042, CORDE, 7)
corde(p, [c + V(0.29, 0, 0.30), c + V(0.42, 0.12, 0.12), c + V(0.50, 0.30, 0.045), c + V(0.42, 0.48, 0.045)], 0.040, CORDE, 7)
c = g(224, 4.40)  # une caisse d'huile de lampe, deux bidons, un arrosoir à goulot
R = rot(0, 0, np.degrees(af) + 224 + 8)
for z in (0.09, 0.27, 0.45):
    for s in (-1, 1):
        p.bloc(c + R @ V(0, s * 0.27, z), (0.36, 0.022, 0.075), BOIS * J.uniform(0.95, 1.2), 0.010, R)
        p.bloc(c + R @ V(s * 0.36, 0, z), (0.022, 0.27, 0.075), BOIS * J.uniform(0.95, 1.2), 0.010, R)
p.bloc(c + V(0, 0, 0.42), (0.34, 0.25, 0.02), BOISF, 0, R)
for x, ton in ((-0.17, TEAL), (0.15, TUILE)):
    p.tour(c + R @ V(x, 0, 0.42), [(0.115, 0), (0.125, 0.03), (0.125, 0.22), (0.06, 0.30), (0.035, 0.32), (0.035, 0.38), (0.0, 0.39)], ton, 14, mat="fer")
for deg, r, ton in ((246, 4.72, hx("ff86ab")), (253, 4.66, hx("ffcf4a")), (172, 4.74, hx("8fd4ff"))):  # des pots fleuris
    c = g(deg, r)
    p.tour(c, [(0.10, 0), (0.115, 0.02), (0.15, 0.20), (0.165, 0.21), (0.165, 0.26), (0.13, 0.26), (0.0, 0.22)], TUILE, 14, mat="uni")
    for k in range(9):
        q = k * 2.4
        o = c + V(0.09 * cos(q) * (k / 9) ** 0.5, 0.09 * sin(q) * (k / 9) ** 0.5, 0.25)
        h = c + V(0.17 * cos(q) * (k / 9) ** 0.5, 0.17 * sin(q) * (k / 9) ** 0.5, 0.44 + 0.05 * (k % 3))
        tige(p, [o, (o + h) / 2 + V(0, 0, 0.02), h], 0.008, LIERRE, 4, "uni")
        fleur(p, h, 0.062, ton, 5, rot(18 * sin(q), 18 * cos(q), 0))
        feuillage(p, o + V(0, 0, 0.04), 0.13, LIERREC, (cos(q + 1), sin(q + 1), 0.7))
c = g(272, 4.40)  # un tabouret, un livre ouvert, une tasse
for k in range(3):
    q = k * 2.094
    tige(p, [c + V(0.20 * cos(q), 0.20 * sin(q), 0), c + V(0.12 * cos(q), 0.12 * sin(q), 0.42)], (0.030, 0.026), BOISF * 1.3, 7, "bois")
p.tour(c + V(0, 0, 0.42), [(0.20, 0), (0.225, 0.02), (0.225, 0.05), (0.20, 0.065), (0, 0.068)], BOIS * 1.15, 18, mat="bois")
p.tour(c + V(0.09, 0.05, 0.488), [(0.030, 0), (0.045, 0.01), (0.052, 0.075), (0.046, 0.075), (0, 0.062)], [CREM, CREM, TUILE, CREM, hx("8a5236")], 12, mat="uni")
for s in (-1, 1):
    p.bloc(c + V(-0.06, s * 0.055, 0.503), (0.075, 0.055, 0.010), CREM, 0.004, rot(s * -10, 0, 0), mat="uni")
for deg in (66, 206, 300):  # trois lanternes sur la balustrade
    a = min(A_, key=lambda q: abs((q - af - radians(deg) + pi) % (2 * pi) - pi))
    lanterne(p, V(*arc(5.2, HP + 1.36, a)))
