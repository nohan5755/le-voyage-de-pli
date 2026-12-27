"""Décors de l'île d'automne, à la suite de decor3.py"""


def U_(k, *f):
    def g(q):
        d = f[0](q)
        for h in f[1:]:
            d = smin(d, h(q), k)
        return d

    return g


def boule_(n):
    i = np.arange(n) + 0.5
    z = 1 - 2 * i / n
    a = i * 2.39996
    r = np.sqrt(1 - z * z)
    return np.stack([r * np.cos(a), r * np.sin(a), z], 1)


# --- projectiles et buttes
p = Piece("Bogue")
p.forme(
    U_(0.02, *([ellip((0, 0, 0), (0.21, 0.21, 0.20))] + [cone(d * 0.16, d * 0.33, 0.045, 0.004) for d in boule_(46)])),
    (-0.4, -0.4, -0.4),
    (0.4, 0.4, 0.4),
    0.026,
    lambda P: np.where(np.linalg.norm(P, axis=1)[:, None] > 0.24, hx("ffe08a"), hx("b0623a")),
    900,
)
p.fin(60)
p = Piece("Butte")
p.forme(
    lambda q: smax(
        ellip((0, 0, -0.10), (0.72, 0.72, 0.46))(q) + 0.05 * np.sin(q[..., 0] * 13) * np.sin(q[..., 1] * 11),
        -q[..., 2] - 0.05,
        0.05,
    ),
    (-0.9, -0.9, -0.15),
    (0.9, 0.9, 0.5),
    0.06,
    lambda P: hx("8a5a3c") * (1 + 0.12 * np.sin(P[:, :1] * 17 + P[:, 1:2] * 13)),
    900,
)
for i in range(9):
    a = i * 0.7
    p.bloc((0.62 * cos(a), 0.62 * sin(a), 0.06), (0.10, 0.08, 0.07), hx("6e4630"), 0.03, rot(20 * i, 30, 40 * i), var=0.15)
p.fin(60)
ORA, ORF, PRU, LIE, MOUT, CRE2, VERTF = map(hx, ("f58a2e", "d9601f", "7a3f7f", "b03a4a", "f2c14e", "ffeed2", "7f9f3a"))


def cotes(P, n=11, c=ORA, f=ORF):
    a = np.arctan2(P[:, 1], P[:, 0])
    k = np.abs(np.cos(a * n / 2)) ** 0.5
    return f + (c - f) * np.clip(k * 1.25 - 0.05, 0, 1)[:, None]


def peau_citrouille(P, n, c, f, zc, h, o=(0, 0)):
    """des côtes claires, des creux profonds, un dessous plus mûr, quelques taches de soleil"""
    a = np.arctan2(P[:, 1] - o[1], P[:, 0] - o[0])
    k = np.abs(np.cos(a * n / 2)) ** 0.8
    q = f + (c - f) * np.clip(k * 1.35 - 0.10, 0, 1)[:, None]
    u = (P[:, 2:] - zc) / h
    q = q * (1.0 + 0.10 * np.clip(u, -0.8, 0.8)) + V(0.03, 0.03, 0.0) * np.clip(k * 1.6 - 0.8, 0, 1)[:, None]
    return np.clip(q, 0, 1)


def citr(c, r, h, n=11, cr=0.09):
    c = V(*c)

    def f(q):
        x = q - c
        a = np.arctan2(x[..., 1], x[..., 0])
        d = np.hypot(x[..., 0], x[..., 1])
        k = 1 + cr * (np.abs(np.cos(a * n / 2)) ** 0.6 - 1)
        u = x[..., 2] / h
        return (
            (np.sqrt((d / (r * k)) ** 2 + (u + 0.30 * np.exp(-((d / (r * 0.42)) ** 2)) * np.sign(u)) ** 2) - 1) * min(r, h) * 0.62
        )

    return f


def queue(p, x, y, z, h, r=0.16):
    """le pédoncule : cinq côtes torses, évasé sur la citrouille, coupé net au bout"""
    T = np.linspace(0, 1, 11)
    n = 20
    P, C = [], []
    for k, t in enumerate(T):
        c = V(x + h * 0.36 * t**2.2, y, z - 0.10 * h + h * (0.98 * t - 0.10 * t * t))
        e = r * (1.75 - 1.55 * min(1, t / 0.28) ** 0.6 * 0.62) if t < 0.28 else r * (0.79 - 0.16 * t + 0.20 * max(0, t - 0.85) / 0.15)
        d = V(0.36 * 2.2 * t**1.2, 0, 1.0)
        d /= np.linalg.norm(d)
        u = V(d[2], 0, -d[0])
        for i in range(n):
            a = i / n * 2 * pi
            g = 1 + 0.16 * cos(5 * a + t * 2.4)
            P.append(c + (u * cos(a) + V(0, 1, 0) * sin(a)) * e * g)
            C.append(VERTF * (0.84 + 0.30 * (g > 1) + 0.12 * t))
    m = len(T)
    P.append(V(*P[-n:][0]) * 0 + np.mean(P[-n:], 0) + V(0.01, 0, 0.02) * h * 0.3)
    C.append(hx("cfd98a"))
    F = [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for k in range(m - 1) for i in range(n)] + [((m - 1) * n + i, (m - 1) * n + (i + 1) % n, m * n) for i in range(n)]
    p.ajout(P, F, np.clip(C, 0, 1), 0, "uni")


def vrille(p, c, r, h, sens=1, col=None):
    """une vrille en tire-bouchon"""
    T = np.linspace(0, 1, 34)
    tige(p, [V(*c) + V(h * t, r * (0.35 + 0.65 * sin(pi * t)) * cos(sens * t * 17), r * (0.35 + 0.65 * sin(pi * t)) * sin(t * 17)) for t in T], np.linspace(0.016, 0.006, 34) * (r / 0.06), VERTF * 1.15 if col is None else col, 5, "uni")


def feuille(p, c, l, ang, inc, col):
    """grande feuille à cinq lobes ronds, bombée, retombante, avec sa nervure claire"""
    R = rot(0, -inc, ang)
    B = []
    for t in np.linspace(0, 1, 27 if l > 0.45 else 15):  # le contour : cinq lobes
        a = (t * 2 - 1) * 2.62
        q = 0.60 + 0.40 * cos(a / 2.62 * pi / 2) ** 0.6
        q *= 1 - 0.20 * (0.5 - 0.5 * cos(a * 4.8)) ** 1.3
        B.append((0.42 + 0.60 * q * cos(a), 0.62 * q * sin(a)))
    B = [(0.0, 0.0)] + B
    h = lambda x, y: -0.36 * x * x + 0.16 * abs(y) ** 1.2 * 0.6 + 0.05 * sin(x * 5) * (abs(y) < 0.05)
    f = lambda x, y, e: V(*c) + R @ V(x * l, y * l * 0.92, h(x, y) * l + e)
    k = len(B)
    ep = 0.012 * l + 0.006
    P, C = [], []
    for e, m in ((ep, 1.0), (-ep, 0.80)):
        P += [f(x, y, e) for x, y in B] + [f(0.42 + (x - 0.42) * 0.55, y * 0.55, e + 0.02 * l) for x, y in B] + [f(0.45, 0, e + 0.030 * l)]
        C += [np.clip(col * m * 1.10, 0, 1)] * k + [col * m] * k + [col * m * 0.88]
    n0 = 2 * k + 1
    F = []
    for i in range(k):
        j = (i + 1) % k
        F += [(i, j, k + j, k + i), (k + i, k + j, 2 * k), (n0 + j, n0 + i, n0 + k + i, n0 + k + j), (n0 + k + j, n0 + k + i, n0 + 2 * k), (n0 + i, n0 + j, j, i)]
    p.ajout(P, F, np.array(C), 0, "uni")
    if l > 0.45:
        for y in (0, 0.34, -0.34):
            tige(p, [f(0.02, 0, ep), f(0.42, y * 0.55, ep + 0.028 * l), f(0.86 - abs(y) * 0.35, y * 1.15, ep + 0.008 * l)], (0.022 * l, 0.016 * l, 0.006 * l), np.clip(col * 1.32, 0, 1), 5, "uni")


# --- maison-citrouille
p = Piece("Citrouillette")
f = citr((0, 0, 1.72), 2.35, 1.85)
p.forme(f, (-2.6, -2.6, -0.3), (2.6, 2.6, 3.8), 0.085, lambda P: peau_citrouille(P, 11, ORA, ORF, 1.72, 1.85), 12000, "uni")
p.bloc((0, 0, -0.1), (1.75, 1.75, 0.32), PIERRE, 0.10)
p.bloc((0, 0, -0.1), (1.75, 1.75, 0.32), PIERRE, 0.10, rot(0, 0, 45))
queue(p, 0, 0, 3.1, 1.5, 0.30)
porte(p, (2.22, 0, 0.22), (1, 0), 0.48, 0.78, PRU)
fenetre(p, (1.72, 1.40, 1.75), (0.78, 0.63), 0.26, 0.32, VERTF)
fenetre(p, (1.72, -1.40, 1.75), (0.78, -0.63), 0.26, 0.32, VERTF)
for a in (110, 180, 250):
    fenetre(p, (2.24 * cos(radians(a)), 2.24 * sin(radians(a)), 1.85), (cos(radians(a)), sin(radians(a))), 0.28, 0.32, VERTF)
for a, l in ((20, 1.5), (-32, 1.6), (75, 1.3), (150, 1.7), (230, 1.5), (300, 1.2)):
    feuille(p, (0.35 * cos(radians(a)), 0.35 * sin(radians(a)), 3.42), l, a, 12, VERTF)
for k in range(6):
    p.bloc((2.55, -0.70 + k * 0.28, 1.98), (0.44, 0.132, 0.034), PRU * J.uniform(0.94, 1.12), 0.016, rot(0, 16, 0), mat="bois")
for s_ in (-1, 1):
    p.bloc((2.44, s_ * 0.70, 1.80), (0.20, 0.035, 0.035), BOISF * 1.2, 0.010, rot(0, -48, 0))
cheminee(p, -1.15, 0.55, 3.05, 0.65)
lanterne(p, (2.52, -0.90, 1.72), (-1, 0))
vrille(p, (0.5, 0.4, 3.75), 0.13, 1.3)
vrille(p, (-0.4, -0.5, 3.7), 0.12, -1.2, -1)
p.fin()
# --- maison-gland : fût lisse, chapeau d'écailles
p = Piece("Gland")
RG = lambda z: 1.72 * (1 - 0.10 * ((z - 1.5) / 1.6) ** 2)
p.tour((0, 0, -0.2), [(1.75, 0), (1.72, 0.45)], PIERRE, 22)
p.tour(
    (0, 0, 0.2),
    [(RG(z) * (0.96 if z < 0.2 else 1), z) for z in np.linspace(0, 2.9, 9)],
    [hx("e8b878") * (1 - 0.05 * (i % 2)) for i in range(9)],
    24,
)
for a in np.linspace(0, 2 * pi, 9)[:-1] + 0.2:
    p.bloc((RG(1.6) * cos(a) * 0.995, RG(1.6) * sin(a) * 0.995, 1.7), (0.05, 0.09, 1.38), BOIS, 0.03, rot(0, 0, np.degrees(a)))
for j in range(9):
    f0 = j / 9
    f1 = min(1, (j + 1.4) / 9)
    R = lambda q: 2.35 * np.sqrt(max(0, 1 - q**2.1)) + 0.05
    Z = lambda q: 2.75 + 2.0 * q
    for i in range(24):
        a = (i + 0.5 * (j % 2)) / 24 * 2 * pi
        d = pi / 24 * 0.98
        P = [
            (
                R(f0 + (f1 - f0) * b) * cos(a + x * d),
                R(f0 + (f1 - f0) * b) * sin(a + x * d),
                Z(f0 + (f1 - f0) * b) + 0.10 * (1 - b) + 0.02,
            )
            for x, b in ((-1, 1), (1, 1), (1, 0.35), (0, 0), (-1, 0.35))
        ]
        p.ajout(P, [(4, 3, 2, 1, 0)], np.clip(LIE * (1 + G.uniform(-0.12, 0.12)), 0, 1))
p.tour(
    (0, 0, 2.62), [(2.1, 0), (2.2, 0.1)] + [(R(q) * 0.965, 0.13 + 2.0 * q - 0.03) for q in np.linspace(0, 0.98, 8)], LIE * 0.7, 24
)
p.tour((0, 0, 4.7), [(0.2, 0), (0.13, 0.3), (0.16, 0.75), (0.05, 0.8)], BOISF, 10)
porte(p, (1.70, 0, 0.22), (1, 0), 0.46, 0.80, hx("2b9aa8"))
for a, z in ((52, 1.8), (-52, 1.8), (130, 1.7), (215, 1.9)):
    fenetre(p, (1.70 * cos(radians(a)), 1.70 * sin(radians(a)), z), (cos(radians(a)), sin(radians(a))), 0.24, 0.32, hx("2b9aa8"))
for k in range(6):
    p.bloc((1.98, -0.65 + k * 0.26, 2.08), (0.44, 0.122, 0.034), hx("2b9aa8") * J.uniform(0.94, 1.10), 0.016, rot(0, 15, 0), mat="bois")
for s_ in (-1, 1):
    p.bloc((1.88, s_ * 0.66, 1.90), (0.20, 0.035, 0.035), BOISF * 1.2, 0.010, rot(0, -48, 0))
lanterne(p, (2.10, 0.92, 1.72), (-1, -0.25))
p.fin()
# --- maison-bolet
p = Piece("Bolet")
p.forme(
    cone((0, 0, -0.2), (0, 0, 3.0), 1.75, 1.25),
    (-2, -2, -0.4),
    (2, 2, 4.4),
    0.13,
    lambda P: np.where((np.sin(P[:, 2:] * 9) > 0.93), hx("f0d9b4"), CRE2),
    1800,
)
ch = lambda q: smax(
    ellip((0, 0, 2.85), (3.0, 3.0, 2.1))(q), -(q[..., 2] - 2.75 - 0.10 * np.hypot(q[..., 0], q[..., 1]) * 0.6), 0.35
)
p.forme(ch, (-3.3, -3.3, 2.0), (3.3, 3.3, 5.2), 0.11, hx("d9476a"), 7500)


def tache(a, e, t, C=V(0, 0, 2.85), E=V(3.0, 3.0, 2.1), n=40, ep=0.05):
    """une tache en relief, au bord net, qui épouse le chapeau"""
    a = radians(a)
    N0 = V(sin(e) * cos(a), sin(e) * sin(a), cos(e))
    c = C + N0 / np.linalg.norm(N0 / E)
    N = (c - C) / E**2
    N /= np.linalg.norm(N)
    X = np.cross(N, (0, 1.0, 0) if e < 0.02 else (0, 0, 1.0))
    X /= np.linalg.norm(X)
    Y = np.cross(N, X)
    P = []
    for q, h in ((1, -0.05), (1, ep * 0.55), (0.95, ep), (0.75, ep * 1.15), (0.5, ep * 1.25), (0.25, ep * 1.3)):
        for i in range(n):
            b = i / n * 2 * pi
            k = 1 + 0.05 * sin(3 * b + a * 5)
            d = c + t * q * k * (X * cos(b) + Y * sin(b)) - C
            d = d / np.linalg.norm(d / E)
            m = d / E**2
            P.append(C + d + m / np.linalg.norm(m) * h)
    P.append(c + N * ep * 1.3)
    p.ajout(
        P,
        [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for k in range(5) for i in range(n)]
        + [(5 * n + i, 5 * n + (i + 1) % n, 6 * n) for i in range(n)],
        CREM,
    )


for a, e, t in (
    (0, 1.12, 0.50),
    (50, 0.80, 0.62),
    (108, 1.05, 0.56),
    (165, 0.72, 0.50),
    (212, 1.13, 0.54),
    (262, 0.80, 0.60),
    (318, 0.98, 0.52),
    (20, 0.30, 0.40),
    (140, 0.33, 0.30),
    (262, 0.30, 0.34),
    (80, 1.24, 0.22),
    (30, 1.28, 0.24),
    (185, 1.22, 0.24),
    (290, 1.27, 0.22),
    (345, 0.66, 0.24),
    (118, 0.62, 0.20),
    (222, 0.60, 0.22),
):
    tache(a, e, t)
p.tour((0, 0, 0), [(2.48, 2.95), (2.50, 2.875), (1.1, 2.79), (1.1, 2.9)], hx("ffdfa8"), 48)  # le dessous et ses lamelles
for k in range(40):
    a = k / 40 * 2 * pi
    p.bloc((1.84 * cos(a), 1.84 * sin(a), 2.815), (0.62, 0.016, 0.035), hx("eec07e"), 0, rot(0, -3.5, np.degrees(a)), var=0)
porte(p, (1.62, 0, 0.12), (1, 0), 0.46, 0.78, hx("ee9a3c"))
for a in (48, -48, 125, 235):
    fenetre(
        p, (1.54 * cos(radians(a)), 1.54 * sin(radians(a)), 1.6), (cos(radians(a)), sin(radians(a))), 0.23, 0.30, hx("ee9a3c")
    )
p.bloc((0, 0, -0.1), (1.5, 1.5, 0.3), PIERRE, 0.1)
p.bloc((0, 0, -0.1), (1.5, 1.5, 0.3), PIERRE, 0.1, rot(0, 0, 45))
cheminee(p, -1.25, -0.95, 4.55, 0.95)
lanterne(p, (1.92, 0.90, 1.66), (-1, -0.3))
p.fin()
maison("Bergerie", 3.0, 2.1, 2.5, 2.4, hx("fff0dc"), hx("c06ab8"), hx("ffc53d"))
# --- moulinet à vent géant : mât et pales
p = Piece("Moulinet")
p.tour((0, 0, -0.4), [(0.95, 0), (0.92, 0.55)], PIERRE * 0.85, 20)
for i in range(11):
    a = i / 11 * 2 * pi
    p.bloc((0.86 * cos(a), 0.86 * sin(a), 0.06), (0.16, 0.235, 0.13), PIERRE * J.uniform(0.95, 1.10), 0.05, rot(0, 0, np.degrees(a)), var=0)
p.tour((0, 0, 0.10), [(0.36, 0), (0.36, 0.12), (0.28, 0.18), (0.30, 0.26), (0.24, 0.32)], CREM, 18, mat="uni")
n, m = 24, 60  # le mât : une seule spirale rouge et crème, comme un sucre d'orge
P, C = [], []
for k in range(m + 1):
    z = 0.35 + 6.42 * k / m
    e = 0.235 - 0.085 * k / m
    for i in range(n):
        a = i / n * 2 * pi
        P.append((e * cos(a), e * sin(a), z))
F0, F1 = [], []
for k in range(m):
    for i in range(n):
        f = (k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i)
        ((F0, F1)[int((i / n * 2 + k / m * 12) % 2)]).append(f)
p.ajout(P, F0, CREM, 0, "uni")
p.ajout(P, F1, LIE, 0, "uni")
p.tour((0, 0, 6.75), [(0.16, 0), (0.24, 0.05), (0.28, 0.14), (0.22, 0.26), (0.10, 0.34), (0.12, 0.42), (0, 0.52)], ORR, 18, mat="fer")
p.tour((-0.1, 0, 6.45), [(0.12, 0), (0.13, 0.05), (0.10, 0.12), (0.10, 0.6)], BOISF * 1.2, 14, rot(0, 90, 0))
for k in range(6):  # des tournesols au pied
    a = k * 1.05 + 0.4
    c = V(0.72 * cos(a), 0.72 * sin(a), 0.17)
    tige(p, [c, c + V(0.02, 0, 0.28 + 0.06 * (k % 3))], 0.014, VERTF, 6, "uni")
    fleur(p, c + V(0.02, 0, 0.28 + 0.06 * (k % 3)), 0.115, (ORR, hx("ff9a4a"), CREM)[k % 3], 7, rot(0, 0, np.degrees(a)) @ rot(0, 48, 0), hx("8a4a2a"))
p.fin()
p = Piece("MoulinetPales", False)
for i in range(6):  # des ailes de papier plié : une joue gonflée, rabattue vers le moyeu
    R = rot(i * 60, 0, 0)
    c = (hx("ff8a3c"), hx("ffd45a"), hx("d9476a"))[i % 3]
    na, nb = 12, 6
    P, C = [], []
    for a in range(na + 1):
        for b in range(nb + 1):
            t, u = a / na, b / nb
            q = V(0, 0.10 + 0.25 * t, 2.80 * t) * (1 - u) + V(0.10 + 0.50 * sin(pi * min(1, t * 1.05)) ** 0.8, 0.30 + 1.45 * t ** 1.1, 0.30 + 1.95 * t) * u
            q = q + V(0.24 * sin(pi * u) * sin(pi * (0.15 + 0.85 * t)), 0, 0)
            P.append(R @ q)
            C.append(np.clip(c * (0.94 + 0.16 * u), 0, 1))
    deux_faces(p, P, [(a * (nb + 1) + b, a * (nb + 1) + b + 1, (a + 1) * (nb + 1) + b + 1, (a + 1) * (nb + 1) + b) for a in range(na) for b in range(nb)], np.array(C), "uni", 0.80)
    tige(p, [R @ V(-0.02, 0.10 + 0.25 * t, 2.80 * t) for t in np.linspace(0, 1, 6)], np.linspace(0.055, 0.030, 6), BOISF * 1.2, 7, "bois")
    p.tour(R @ V(0.02, 0.36, 2.84), [(0.0, 0), (0.07, 0.04), (0.07, 0.09), (0, 0.13)], ORR, 10, R, mat="fer")
p.tour((-0.05, 0, 0), [(0.30, 0), (0.40, 0.10), (0.42, 0.30), (0.34, 0.52), (0.18, 0.66), (0, 0.72)], ORR, 24, rot(0, 90, 0), mat="fer")
fleur(p, (0.60, 0, 0), 0.30, CREM, 6, rot(0, 90, 0), LIE)
p.fin(30, 0)
# --- laine, citrouilles, lampions
p = Piece("Pelote")


p.forme(ellip((0, 0, 0.55), (0.50, 0.50, 0.50)), (-0.65, -0.65, -0.05), (0.65, 0.65, 1.2), 0.07, hx("e0608f"), 500, "uni")
for k in range(3):  # trois écheveaux de gros brins ronds, croisés
    R0 = rot(20 + k * 62, 35 * k, k * 50)
    for i in range(-4, 5):
        u = i * 0.105
        q = (0.545**2 - u * u) ** 0.5 + 0.012 * (k == 2)
        tige(p, [V(0, 0, 0.55) + R0 @ V(q * cos(a), q * sin(a), u + 0.02 * sin(a * 2 + i)) for a in np.linspace(0, 2 * pi, 41)], 0.056, (hx("ff7fa8"), hx("f0689a"), hx("ff94b8"))[k] * (1 + 0.03 * (i % 2)), 9, "uni")
tige(p, [(0.45 * cos(t) + 0.04 * t, -0.42 - 0.13 * t + 0.10 * sin(t * 2.1), 0.045) for t in np.linspace(0.2, 5.4, 34)], 0.045, hx("ff7fa8"), 9, "uni")
p.fin(60)
for i, (r, h, n) in enumerate(((0.55, 0.42, 9), (0.72, 0.60, 10), (0.42, 0.52, 8))):
    p = Piece("Citrouille%d" % i)
    p.forme(
        citr((0, 0, h * 0.9), r, h, n, 0.13),
        (-r * 1.1, -r * 1.1, -0.1),
        (r * 1.1, r * 1.1, h * 2 + 0.1),
        0.042,
        lambda P, i=i: peau_citrouille(P, (9, 10, 8)[i], (ORA, hx("ff9f43"), hx("f7c94f"))[i], (ORF, hx("dd6c20"), hx("d69630"))[i], h * 0.9, h),
        2600,
        "uni",
    )
    queue(p, 0, 0, h * 1.62, 0.42, 0.085)
    for a, l in ((60 * i + 20, 0.50), (60 * i + 165, 0.38)):
        feuille(p, (0.05 * cos(radians(a)), 0.05 * sin(radians(a)), h * 1.72), l, a, 8, VERTF)
    vrille(p, (0.05, 0.05, h * 1.80), 0.055, 0.42)
    p.fin(60)
p = Piece("CitrouilleG")
p.forme(citr((0, 0, 1.9), 2.6, 2.05, 12, 0.12), (-2.9, -2.9, -0.3), (2.9, 2.9, 4.2), 0.10, lambda P: peau_citrouille(P, 12, ORA, ORF, 1.9, 2.05), 12000, "uni")
queue(p, 0, 0, 3.45, 1.3, 0.27)
for a, l in ((40, 1.7), (140, 1.4), (255, 1.6), (330, 1.1)):
    feuille(p, (0.25 * cos(radians(a)), 0.25 * sin(radians(a)), 3.66), l, a, 8, VERTF)
vrille(p, (0.3, -0.2, 3.95), 0.15, 1.3)
vrille(p, (-0.3, 0.3, 3.90), 0.13, -1.1, -1)
p.fin(60)
def lampion(p, c, r, h, tons, col=None):
    """un lampion de papier : une boule plissée à côtes, deux bagues, un gland"""
    n, m = 32, 13
    P, C = [], []
    for k in range(m):
        t = k / (m - 1)
        q = r * (0.36 + 0.64 * sin(pi * (0.08 + 0.84 * t)) ** 0.8) * (1 + 0.045 * (k % 2))
        for i in range(n):
            a = i / n * 2 * pi
            P.append(V(*c) + V(q * cos(a), q * sin(a), h * t))
            C.append(tons[0] + (tons[1] - tons[0]) * sin(pi * t))
    p.ajout(P, [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for k in range(m - 1) for i in range(n)], np.array(C), 0, "lampe")
    col = LIE if col is None else col
    p.tour(V(*c) + V(0, 0, h - 0.02 * h), [(r * 0.48, 0), (r * 0.52, r * 0.10), (r * 0.40, r * 0.20), (r * 0.10, r * 0.34)], col, 14, mat="uni")
    p.tour(V(*c) + V(0, 0, -r * 0.16), [(r * 0.30, 0), (r * 0.50, r * 0.08), (r * 0.46, r * 0.20)], col, 14, mat="uni")
    tige(p, [V(*c) + V(0, 0, -r * 0.16), V(*c) + V(0, 0, -r * 0.55)], r * 0.05, ORR, 5, "uni")
    p.tour(V(*c) + V(0, 0, -r * 1.10), [(r * 0.17, 0), (r * 0.13, r * 0.35), (r * 0.08, r * 0.46), (r * 0.12, r * 0.56), (0, r * 0.64)], [col * 0.9, col, ORR, ORR, ORR], 10, mat="uni")
    p.vitres.append((V(*c) + V(0, 0, h / 2), V(0, 0, -0.01), 1.1 * r))
    r > 0.25 and p.feux.append(V(*c) + V(0, 0, h / 2))


BRUN = hx("6a4454")
JAUNE1, JAUNE2 = hx("ffb03c"), hx("ffe9a0")
p = Piece("Lampion")
# un poteau tourné, une crosse en volute, une feuille d'érable au sommet
p.tour((0, 0, -0.2), [(0.19, 0), (0.19, 0.24), (0.15, 0.29), (0.10, 0.36), (0.125, 0.44), (0.09, 0.52), (0.066, 0.62), (0.058, 1.55), (0.085, 1.62), (0.085, 1.70), (0.056, 1.78), (0.052, 2.50), (0.08, 2.56), (0.05, 2.62), (0, 2.66)], [BRUN * 0.9, BRUN * 0.9, BRUN, BRUN, BRUN * 1.2, BRUN, BRUN, BRUN, ORR, ORR, BRUN, BRUN, BRUN * 1.2, BRUN, BRUN], 14, mat="bois")
tige(p, [(0.02, 0, 2.10), (0.12, 0, 2.30), (0.28, 0, 2.44), (0.46, 0, 2.46), (0.60, 0, 2.40)], (0.034, 0.032, 0.029, 0.025, 0.018), BRUN * 1.1, 9, "bois")
tige(p, volute((0.225, 0, 2.225), 0.10, V(1, 0, 0), V(0, 0, 1), 1.4), np.linspace(0.018, 0.010, 22), BRUN * 1.25, 7, "bois")
tige(p, [(0.60, 0, 2.40), (0.60, 0, 2.30)], 0.010, BRUN, 5, "bois")
lampion(p, (0.60, 0, 1.72), 0.29, 0.56, (JAUNE1, JAUNE2))
feuille(p, (0, 0, 2.42), 0.44, 200, 30, ORA)
feuille(p, (0, 0, 2.42), 0.34, 100, 20, LIE)
p.fin()
p = Piece("Guirlande")
p.feux = [V(0, s_ * 1.35, 2.2) for s_ in (-1, 1)]
for s in (-1, 1):
    p.tour((0, s * 3.2, -0.3), [(0.11, 0), (0.10, 0.34), (0.065, 0.44), (0.055, 3.40)], BRUN, 12, mat="bois")
    p.tour((0, s * 3.2, 3.1), [(0.055, 0), (0.12, 0.06), (0.14, 0.14), (0.09, 0.22), (0, 0.27)], ORA, 12, mat="uni")
corde(p, [(0, y, zf(y) + 0.05) for y in np.linspace(-3.2, 3.2, 40)], 0.020, BRUN * 1.3, 5)
for i in range(7):
    y = -2.7 + i * 0.9
    z = zf(y) + 0.04
    if i % 2:
        lampion(p, (0, y, z - 0.47), 0.20, 0.38, (JAUNE1, JAUNE2), (LIE, PRU, ORF)[i // 2 % 3])
    else:
        feuille(p, (0, y, z), 0.46, 90, -80, (ORA, LIE, MOUT)[i // 2 % 3])
p.fin()
p = Piece("TasFeuilles")
p.forme(
    lambda q: smax(
        ellip((0, 0, -0.12), (0.98, 0.93, 0.66))(q) + 0.07 * np.sin(q[..., 0] * 9) * np.sin(q[..., 1] * 8), -q[..., 2] - 0.06, 0.05
    ),
    (-1.2, -1.2, -0.15),
    (1.2, 1.2, 0.75),
    0.09,
    ORF * 0.9,
    600,
    "uni",
)
for i in range(78):  # de grandes feuilles pleines, posées en écailles
    a = i * 2.4
    r_ = 1.06 * (i / 78) ** 0.5
    z = 0.60 * np.sqrt(max(0, 1 - (r_ / 1.12) ** 2)) + 0.02
    feuille(p, (r_ * cos(a), r_ * sin(a), z), J.uniform(0.27, 0.40), np.degrees(a) + J.uniform(-70, 70), J.uniform(-22, 12), (ORA, LIE, MOUT, ORF, hx("ffb84a"))[i % 5])
p.fin(24)
# --- épouvantail, brouette, rouet, perchoir
p = Piece("Epouvantail")
CHE, CHEC, PANT = hx("3f7f8f"), hx("6fb0b8"), hx("4a5f9a")
p.tour((0, 0, -0.35), [(0.065, 0), (0.060, 2.25)], BOISF * 1.1, 10)
p.bloc((0, 0, 1.48), (0.045, 1.02, 0.045), BOISF * 1.2, 0.014)
corde(p, np.concatenate([rond((0, 0, 0.42 + 0.03 * k), 0.075, 9) for k in range(3)]), 0.018)


def carreaux(P):
    """une chemise à grands carreaux"""
    a, b = np.floor(P[:, 1:2] * 5.2 + 0.5), np.floor(P[:, 2:] * 5.2)
    q = (a % 2) + (b % 2)
    return np.where(q == 0, CHE, np.where(q == 1, CHE + (CHEC - CHE) * 0.5, CHEC))


p.forme(
    U_(0.10, cone((0, 0, 0.92), (0, 0, 1.50), 0.33, 0.235), cone((0, -0.76, 1.46), (0, 0.76, 1.46), 0.125, 0.135)),
    (-0.5, -1.0, 0.45),
    (0.5, 1.0, 1.8),
    0.042,
    carreaux,
    3200,
    "tissu",
)
# le pantalon rapiécé, retenu par une corde, la paille qui dépasse de partout
p.forme(U_(0.05, cone((0, 0, 0.80), (0, 0, 0.70), 0.30, 0.26), cone((0, -0.16, 0.66), (0.02, -0.21, 0.36), 0.155, 0.135), cone((0, 0.16, 0.66), (0.02, 0.21, 0.36), 0.155, 0.135)), (-0.4, -0.45, 0.15), (0.4, 0.45, 1.15), 0.042, PANT, 1500, "tissu")
corde(p, rond((0, 0, 0.80), 0.318, 24, tours=1.5, dz=0.03), 0.026)
for s in (-1, 1):
    tige(p, [(0.30, 0.05 * s, 0.80), (0.36, 0.09 * s, 0.70), (0.35, 0.10 * s, 0.60)], (0.024, 0.022, 0.012), CORDE, 6, "paille")
mche = lambda c, d, n, l, e=0.022: [tige(p, [V(*c), V(*c) + (V(*d) + V(*J.uniform(-0.42, 0.42, 3))) * l * 0.6, V(*c) + (V(*d) + V(*J.uniform(-0.6, 0.6, 3))) * l], (e, e * 0.9, e * 0.3), PAILLE * J.uniform(0.92, 1.12), 5, "paille") for _ in range(n)]
for s in (-1, 1):
    mche((0.0, s * 0.86, 1.46), (0, s, -0.15), 11, 0.26)
    mche((0.02, s * 0.21, 0.30), (0, 0.15 * s, -1), 9, 0.22)
    corde(p, [(0.128 * cos(t), s * 0.84, 1.46 + 0.128 * sin(t)) for t in np.linspace(0, 2 * pi, 15)], 0.020)
mche((0, 0, 1.66), (0.2, 0, 0.35), 12, 0.20)
for (x, y, z, a), c in (((0.315, -0.08, 1.14, 12), hx("ee6a4c")), ((0.265, 0.21, 0.55, -10), hx("ffd45a"))):  # deux pièces cousues à gros points
    R0 = rot(0, 0, 0) @ rot(a, 0, 0)
    p.bloc((x, y, z), (0.020, 0.085, 0.080), c, 0.012, R0, mat="tissu")
    for k in range(4):
        for q, w in (((k - 1.5) * 0.045, 0.080), ((k - 1.5) * 0.045, -0.080)):
            p.bloc(V(x + 0.018, y, z) + R0 @ V(0, q, w), (0.006, 0.006, 0.020), CREM, 0, R0, mat="uni")
            p.bloc(V(x + 0.018, y, z) + R0 @ V(0, w * 1.05, q), (0.006, 0.020, 0.006), CREM, 0, R0, mat="uni")
for z in (1.02, 1.18, 1.34):
    p.tour((0.335 - 0.30 * (z - 1.02) * 0.6, 0.0, z), [(0.028, 0), (0.026, 0.012), (0.010, 0.016)], ORR, 10, rot(0, 90, 0), mat="uni")
p.forme(citr((0, 0, 2.05), 0.40, 0.34, 9, 0.12), (-0.45, -0.45, 1.65), (0.45, 0.45, 2.45), 0.034, lambda P: peau_citrouille(P, 9, ORA, ORF, 2.05, 0.34), 2600, "uni")


def creux(L, dx=0.0):
    """un trait du visage, taillé dans l'écorce : le bord clair, le fond de braise"""
    sol = lambda y, z: 0.40 * (max(0.0, 1 - (y / 0.42) ** 2 - ((z - 2.05) / 0.36) ** 2)) ** 0.5
    m = np.mean(L, 0)
    for k, e, c, mt in ((1.0, 0.012, hx("8a3a1c"), "uni"), (0.72, 0.018, hx("ffd86a"), "uni")):
        q = [m + (V(a, b) - m) * k for a, b in L]
        P = [(sol(a, b) + e + dx, a, b) for a, b in q] + [(sol(*m) + e + dx, m[0], m[1])]
        p.ajout(P, [(i, (i + 1) % len(q), len(q)) for i in range(len(q))], c, 0, mt)


for s in (-1, 1):
    O = [(s * 0.075, 2.06), (s * 0.215, 2.05), (s * 0.155, 2.20)]
    creux(O if s > 0 else O[::-1])
creux([(-0.030, 1.985), (0.030, 1.985), (0.0, 2.035)])
B1 = [(y, 1.925 - 0.050 * (1 - (y / 0.20) ** 2)) for y in np.linspace(-0.20, 0.20, 9)]
B2 = [(y, 1.945 + 0.020 * (y / 0.20) ** 2 + (0.022 if k % 2 else -0.012)) for k, y in enumerate(np.linspace(0.20, -0.20, 9))]
for k in range(8):
    q = [B1[k], B1[k + 1], B2[8 - k - 1], B2[8 - k]]
    creux(q)
# le chapeau : large bord ondulé, calotte cabossée, ruban, et un corbeau apprivoisé
n, P, C = 28, [], []
for r_, z in ((0.0, 2.985), (0.06, 2.975), (0.13, 2.86), (0.20, 2.62), (0.255, 2.40), (0.275, 2.33), (0.42, 2.315), (0.58, 2.33), (0.60, 2.31), (0.40, 2.28), (0.20, 2.28)):
    for i in range(n):
        a = i / n * 2 * pi
        w = 0.045 * sin(3 * a + 0.8) * max(0, (r_ - 0.3) / 0.3)
        P.append(((r_ + 0.012 * sin(5 * a)) * cos(a) + 0.10 * max(0, z - 2.6) ** 1.4, (r_ + 0.012 * sin(5 * a)) * sin(a), z + w))
        C.append(PAILLE * (1.04 if r_ > 0.3 else 0.98))
p.ajout(P, [(k * n + (i + 1) % n, k * n + i, (k + 1) * n + i, (k + 1) * n + (i + 1) % n) for k in range(10) for i in range(n)], np.clip(C, 0, 1), 0, "paille", [(q[2], np.arctan2(q[1], q[0]) * 0.3) for q in P])
p.tour((0.0, 0, 2.345), [(0.284, 0), (0.279, 0.05), (0.262, 0.10)], LIE, 28, mat="tissu")
fleur(p, (0.262, 0.12, 2.40), 0.085, CREM, 6, rot(0, 78, 0) @ rot(0, 0, 0), ORR)
q0 = V(0.0, -0.80, 1.60)
p.forme(lambda q: smin(smin(ellip(q0 + V(0, 0, 0.09), (0.13, 0.085, 0.09))(q), ellip(q0 + V(0.10, 0, 0.20), (0.070, 0.062, 0.065))(q), 0.05), cone(q0 + V(-0.10, 0, 0.09), q0 + V(-0.24, 0, 0.06), 0.045, 0.022)(q), 0.04), q0 + V(-0.3, -0.14, -0.04), q0 + V(0.22, 0.14, 0.32), 0.026, hx("4a3f78"), 700, "uni")
p.tour(q0 + V(0.155, 0, 0.195), [(0.026, 0), (0.0, 0.085)], ORR, 7, rot(0, 96, 0), mat="uni")
for s in (-1, 1):
    p.tour(q0 + V(0.135, s * 0.045, 0.222), [(0.016, 0), (0.0, 0.012)], CREM, 8, rot(0, 0, s * 50) @ rot(0, 90, 0), mat="uni")
    feuillage(p, q0 + V(0.03, s * 0.075, 0.14), 0.21, hx("5b4f90"), (-1, s * 0.10, -0.35), 0.1)
p.fin()
p = Piece("Brouette")
# une caisse de planches évasée, bordée de fer, deux longs brancards, une roue à rayons, un chargement
TE2 = TEAL * 1.08
for s in (-1, 1):
    for k in range(2):  # les ridelles
        z, y = 0.47 + 0.155 * k, 0.335 + 0.055 * k
        p.bloc((-0.02, s * y, z), (0.60 + 0.035 * k, 0.020, 0.074), TE2 * J.uniform(0.94, 1.08), 0.012, rot(s * -20, 0, 0), mat="bois")
    p.bloc((-0.02, s * 0.425, 0.715), (0.67, 0.022, 0.014), FERC, 0.006, rot(s * -20, 0, 0))
    for x in (-0.42, 0.38):
        p.bloc((x, s * 0.385, 0.55), (0.030, 0.016, 0.16), BOISF * 1.2, 0.007, rot(s * -20, 0, 0))
        clou(p, (x, s * 0.425, 0.62), rot(0, 0, 0 if s < 0 else 180), 0.016)
for x, d in ((-0.61, 16), (0.60, -24)):
    for k in range(2):
        p.bloc((x + (0.045 if x > 0 else -0.030) * (k + 0.3) * 1.2, 0, 0.47 + 0.155 * k), (0.020, 0.335 + 0.055 * k, 0.074), TE2 * J.uniform(0.94, 1.08), 0.012, rot(0, -d, 0), mat="bois")
for k in range(5):
    p.bloc((0, -0.272 + 0.136 * k, 0.385), (0.60, 0.064, 0.020), BOIS * J.uniform(0.98, 1.12), 0.008)
for s in (-1, 1):
    tige(p, [(0.92, s * 0.13, 0.315), (0.35, s * 0.25, 0.350), (-0.60, s * 0.34, 0.42), (-1.05, s * 0.365, 0.53), (-1.24, s * 0.37, 0.545)], (0.034, 0.038, 0.038, 0.034, 0.030), BOIS * 1.12, 9, "bois")
    p.tour((-1.27, s * 0.37, 0.545), [(0.025, 0), (0.042, 0.02), (0.042, 0.22), (0.030, 0.24)], TUILE, 10, rot(0, 88, 0), mat="uni")
    p.bloc((-0.50, s * 0.32, 0.17), (0.034, 0.034, 0.21), BOISF * 1.2, 0.012, rot(s * 6, 6, 0))
    p.bloc((-0.52, s * 0.335, -0.045), (0.062, 0.045, 0.020), FER, 0.008)
p.bloc((-0.50, 0, 0.14), (0.026, 0.30, 0.026), BOISF * 1.2, 0.008)
rc, rr = V(0.86, 0, 0.285), 0.285
n, P, C = 28, [], []  # la roue : jante cerclée, huit rayons, un moyeu
for r_, y in ((rr - 0.055, -0.045), (rr, -0.050), (rr + 0.012, -0.030), (rr + 0.012, 0.030), (rr, 0.050), (rr - 0.055, 0.045)):
    for i in range(n):
        a = i / n * 2 * pi
        P.append(rc + V(r_ * cos(a), y, r_ * sin(a)))
        C.append(FERC if r_ > rr else BOISF * 1.25)
p.ajout(P, [(k * n + i, ((k + 1) % 6) * n + i, ((k + 1) % 6) * n + (i + 1) % n, k * n + (i + 1) % n) for k in range(6) for i in range(n)], np.array(C), 0, "bois")
for k in range(8):
    a = k * pi / 4
    tige(p, [rc + V(0.05 * cos(a), 0, 0.05 * sin(a)), rc + V((rr - 0.04) * cos(a), 0, (rr - 0.04) * sin(a))], (0.024, 0.018), BOIS * 1.2, 7, "bois")
p.tour(rc + V(0, 0.085, 0), [(0.035, 0), (0.065, 0.03), (0.075, 0.085), (0.065, 0.14), (0.035, 0.17)], BOISF * 1.1, 12, rot(90, 0, 0))
p.tour(rc + V(0, 0.16, 0), [(0.018, 0), (0.018, 0.32)], FERC, 8, rot(90, 0, 0), mat="fer")
for x, y, r_, z in ((-0.30, -0.13, 0.25, 0.74), (0.20, 0.13, 0.27, 0.76), (-0.12, 0.20, 0.20, 0.72), (0.12, -0.20, 0.19, 0.72), (-0.05, 0.0, 0.20, 0.98)):
    p.forme(citr((x, y, z), r_, r_ * 0.8, 9, 0.12), (x - r_ * 1.1, y - r_ * 1.1, z - r_), (x + r_ * 1.1, y + r_ * 1.1, z + r_), 0.032, lambda P, x=x, y=y, z=z, r_=r_: peau_citrouille(P, 9, ORA, ORF, z, r_ * 0.8, (x, y)), 800, "uni")
    queue(p, x, y, z + r_ * 0.62, r_ * 0.75, r_ * 0.15)
feuille(p, (-0.30, -0.10, 0.92), 0.34, 215, 0, VERTF)
feuille(p, (0.30, 0.16, 0.95), 0.32, 20, 5, VERTF)
gerbe(p, (-0.44, 0.10, 0.45), 0.55, 0.10, 20)
p.fin()
p = Piece("Rouet")
# le rouet de Tricotin : un banc à trois pieds plantés dans l'herbe, la grande roue, la pédale, la quenouille et sa laine
for (x, y), (dx, dy) in zip(((-0.78, 0.0), (0.98, -0.17), (0.98, 0.17)), ((-10, 0), (8, 16), (8, -16))):
    R0 = rot(dy, -dx, 0)
    p.tour(V(x, y, 0.34) + R0 @ V(0, 0, -0.95), [(0.050, 0), (0.050, 0.55), (0.062, 0.62), (0.040, 0.70), (0.058, 0.80), (0.046, 0.97)], BOISF * 1.2, 12, R0)
p.bloc((0.10, 0, 0.36), (1.18, 0.20, 0.050), BOIS * 1.05, 0.024, rot(0, 4, 0))
p.bloc((0.10, 0, 0.415), (1.10, 0.155, 0.010), BOIS * 1.22, 0.006, rot(0, 4, 0))
O = V(-0.10, 0, 1.28)
R1 = 0.80
n, P, C = 56, [], []  # la jante, creusée d'une gorge pour le fil
for r_, y, t in ((R1 - 0.075, -0.040, 1.0), (R1 - 0.012, -0.058, 1.12), (R1 + 0.022, -0.052, 1.20), (R1 + 0.005, -0.018, 0.8), (R1 + 0.005, 0.018, 0.8), (R1 + 0.022, 0.052, 1.20), (R1 - 0.012, 0.058, 1.12), (R1 - 0.075, 0.040, 1.0)):
    for i in range(n):
        a = i / n * 2 * pi
        P.append(O + V(r_ * cos(a), y, r_ * sin(a)))
        C.append(BOIS * t)
p.ajout(P, [(k * n + i, ((k + 1) % 8) * n + i, ((k + 1) % 8) * n + (i + 1) % n, k * n + (i + 1) % n) for k in range(8) for i in range(n)], np.clip(C, 0, 1), 0, "bois", [(np.arctan2(q[2] - O[2], q[0] - O[0]) * R1, q[1]) for q in P])
for k in range(10):  # dix rayons tournés, renflés au milieu
    a = k / 10 * 2 * pi
    R0 = rot(0, 90 - np.degrees(a), 0)
    p.tour(O, [(0.026, 0.06), (0.022, 0.20), (0.038, 0.30), (0.030, 0.38), (0.044, 0.46), (0.026, 0.56), (0.022, R1 - 0.05)], [BOIS * 1.2] * 4 + [ORR] + [BOIS * 1.2] * 2, 9, R0, mat="bois")
p.tour(O + V(0, 0.13, 0), [(0.06, 0), (0.115, 0.03), (0.125, 0.13), (0.115, 0.23), (0.06, 0.26)], BOISF * 1.25, 16, rot(90, 0, 0))
for s in (-1, 1):
    p.tour(O + V(0, s * 0.13, 0), [(0.055, 0), (0.060, 0.02), (0.030, 0.05)], ORR, 14, rot(-90 * s, 0, 0), mat="fer")
    p.tour((-0.10, s * 0.165, 0.37), [(0.050, 0), (0.056, 0.10), (0.036, 0.18), (0.052, 0.40), (0.036, 0.62), (0.058, 0.80), (0.060, 0.93), (0.045, 1.02), (0.0, 1.06)], BOISF * 1.15, 12)
# la pédale et sa bielle
p.bloc((0.02, 0.0, 0.135), (0.34, 0.15, 0.020), BOIS * 1.15, 0.010, rot(0, -9, 0))
tige(p, [(0.30, 0.10, 0.19), (0.06, 0.15, 0.80), O + V(0.09, 0.15, -0.05)], 0.014, BOISF * 1.3, 7, "bois")
# la quenouille : une grosse boule de laine peignée, et le fil qui rejoint la gorge
p.tour((0.98, 0, 0.36), [(0.050, 0), (0.046, 0.08), (0.030, 0.14), (0.028, 0.60), (0.05, 0.64), (0.02, 0.70), (0.016, 1.32), (0.032, 1.36), (0, 1.42)], BOISF * 1.2, 12)
LA1, LA2 = hx("ffd45a"), hx("ffc23c")
cl = V(0.98, 0, 1.32)
p.forme(ellip(cl, (0.215, 0.215, 0.30)), cl - V(0.3, 0.3, 0.36), cl + V(0.3, 0.3, 0.36), 0.045, LA2, 600, "uni")
for k in range(13):
    u = -0.88 + k * 0.147
    q = (1 - u * u) ** 0.5
    tige(p, [cl + V(0.222 * q * cos(a), 0.222 * q * sin(a), 0.30 * u + 0.030 * sin(a * 1 + k)) for a in np.linspace(0, 2 * pi, 25)], 0.026, (LA1, LA2 * 1.03)[k % 2], 6, "uni")
tige(p, [cl + V(-0.10, 0, 0.22), (0.55, 0, 1.86), O + V(R1 * cos(1.1), 0, R1 * sin(1.1) + 0.02)], 0.011, LA1, 5, "uni")
for x, y, r_, c in ((0.62, -0.42, 0.135, hx("ff7fa8")), (0.36, -0.52, 0.11, hx("7fd6c2")), (0.80, -0.62, 0.10, LA1)):  # trois pelotes dans l'herbe
    c0 = V(x, y, r_ * 0.86)
    p.forme(ellip(c0, (r_, r_, r_)), c0 - r_ * 1.4, c0 + r_ * 1.4, r_ * 0.28, c * 0.94, 260, "uni")
    for k in range(9):
        u = (k - 4) * 0.21
        R0 = rot(25 + 60 * (k % 3), 40 * (k % 2), 30)
        q = (1 - u * u) ** 0.5
        tige(p, [c0 + R0 @ V(r_ * 1.03 * q * cos(a), r_ * 1.03 * q * sin(a), r_ * 1.03 * u) for a in np.linspace(0, 2 * pi, 17)], r_ * 0.13, c * (1.0 + 0.05 * (k % 2)), 5, "uni")
p.fin(50)
p = Piece("Perchoir")
# l'estrade de départ : pilotis, planches, drapeau à damier, un banc de piste
for i in range(9):
    a = i / 9 * 2 * pi
    p.tour((1.28 * cos(a), 1.28 * sin(a), -0.5), [(0.085, 0), (0.080, 0.64)], BOISF, 9)
p.tour((0, 0, 0.06), [(1.50, 0), (1.52, 0.04), (1.50, 0.11)], BOISF * 1.1, 28)
plancher(p, 1.54, 0.20, 0.030, 0.256, BOIS, 1)
for s in (-1, 1):
    p.tour((1.15, s * 0.8, 0.1), [(0.10, 0), (0.10, 0.14), (0.065, 0.20), (0.055, 2.6)], CREM, 14, mat="uni")
    for k in range(6):
        Q = [[V(1.15 + 0.066 * cos(2 * pi * t), s * 0.8 + 0.066 * sin(2 * pi * t), 0.42 + 0.38 * k + 0.19 * t + e) for e in (0, 0.095)] for t in np.linspace(0, 1, 11)]
        bande(p, Q, TUILE, mat="uni")
    p.tour((1.15, s * 0.8, 2.7), [(0.055, 0), (0.11, 0.05), (0.13, 0.12), (0.09, 0.20), (0, 0.26)], ORR, 14, mat="fer")
na, nb = 8, 24
f = lambda a, b: V(1.15 + 0.045 * sin(b * 0.62) * (0.3 + 0.7 * a / na) - 0.03, -0.76 + 1.52 * b / nb, 2.62 - 0.52 * a / na - 0.08 * sin(pi * b / nb))
P, F, C = [], [], []
for a in range(na):
    for b in range(nb):
        k = len(P)
        P += [f(a, b), f(a + 1, b), f(a + 1, b + 1), f(a, b + 1)]
        C += [(CREM, NUIT)[(a // 2 + b // 2) % 2]] * 4
        F.append((k, k + 1, k + 2, k + 3))
deux_faces(p, P, F, np.array(C), "tissu", 0.95)
corde(p, [f(0, b) + V(0.0, 0, 0.012) for b in range(nb + 1)], 0.018, CREM, 5)
p.bloc((-0.95, 0, 0.45), (0.13, 0.55, 0.025), BOIS * 1.2, 0.012)
for s in (-1, 1):
    p.bloc((-0.95, s * 0.40, 0.33), (0.11, 0.030, 0.11), BOISF * 1.2, 0.010)
p.fin()
# --- montgolfière et cerf-volant
p = Piece("Ballon", False)
prof = [(0.50, 0), (0.75, 0.35), (1.55, 1.3), (2.35, 2.6), (2.7, 3.9), (2.5, 5.0), (1.7, 5.9), (0.6, 6.35), (0, 6.4)]
Zp = np.array([z for _, z in prof])
Rp = np.array([q for q, _ in prof])
T = np.linspace(0, 1, 27)
U = np.interp(T, np.linspace(0, 1, 9), Zp), np.interp(T, np.linspace(0, 1, 9), Rp)
for _ in range(2):  # le galbe, lissé
    U = tuple(np.concatenate([[v[0]], (v[:-2] + 2 * v[1:-1] + v[2:]) / 4, [v[-1]]]) for v in U)
co = [hx("ff8a3c"), CREM, hx("d9476a"), hx("ffd45a")]
n = 16
for i in range(n):  # seize fuseaux bien gonflés, une couture entre chacun
    a0, a1 = i / n * 2 * pi, (i + 1) / n * 2 * pi
    P, C = [], []
    for z, q in zip(*U):
        for k in range(7):
            u = k / 6
            e = q * (1 + 0.055 * sin(pi * u) ** 0.8)
            a = a0 + (a1 - a0) * u
            P.append((e * cos(a), e * sin(a), 2.1 + z))
            c = co[i % 4]
            if 4.55 < z < 4.95 or 3.05 < z < 3.25:  # deux galons
                c = co[(i + 2) % 4] if i % 2 else ORR
            C.append(np.clip(c * (0.95 + 0.08 * sin(pi * u)), 0, 1))
    p.ajout(P, [(j_ * 7 + k, j_ * 7 + k + 1, j_ * 7 + k + 8, j_ * 7 + k + 7) for j_ in range(26) for k in range(6)], np.array(C), 0, "tissu")
    p.tour((2.60 * cos(a0), 2.60 * sin(a0), 2.1 + 3.10), [(0.03, 0), (0.05, 0.04), (0.03, 0.10), (0.10, 0.16), (0.02, 0.30)], (ORR, LIE)[i % 2], 7, rot(180, 0, 0), mat="uni")
p.tour((0, 0, 2.02), [(0.46, 0), (0.55, 0.03), (0.55, 0.14), (0.48, 0.17)], BOISF * 1.2, 20)
p.tour((0, 0, 2.03), [(0.20, 0), (0.24, 0.10), (0.10, 0.30), (0.0, 0.46)], [hx("ffb03c"), hx("ffd86a"), hx("fff0b0"), hx("fff0b0")], 12, mat="lampe")
for a in range(8):
    t = a * pi / 4 + pi / 8
    corde(p, [(0.68 * cos(t), 0.68 * sin(t), 0.88), (0.60 * cos(t), 0.60 * sin(t), 1.45), (0.50 * cos(t), 0.50 * sin(t), 2.06)], 0.018, n=5)
for k in range(10):  # la nacelle d'osier : de gros boudins tressés
    z = 0.05 + 0.085 * k
    q = 0.565 + 0.14 * (k / 9) ** 0.7
    tige(p, [(q * (1 + 0.022 * (-1) ** (i + k)) * cos(i / 32 * 2 * pi), q * (1 + 0.022 * (-1) ** (i + k)) * sin(i / 32 * 2 * pi), z) for i in range(33)], 0.050, hx("cf9550") * (1.0 + 0.07 * (k % 2)), 7, "uni")
p.tour((0, 0, 0), [(0.54, 0), (0.58, 0.03), (0.60, 0.85), (0.55, 0.85), (0.52, 0.10)], hx("8a5a3a"), 20, mat="uni")
tige(p, [(0.735 * cos(a), 0.735 * sin(a), 0.90) for a in np.linspace(0, 2 * pi, 33)], 0.062, TUILE, 9, "uni")
for a in range(6):
    t = a * pi / 3
    c = V(0.88 * cos(t), 0.88 * sin(t), 0.44)
    p.forme(lambda q, c=c: smin(ellip(c, (0.135, 0.135, 0.17))(q), cone(c + V(0, 0, 0.14), c + V(0, 0, 0.24), 0.055, 0.075)(q), 0.05), c - V(0.2, 0.2, 0.22), c + V(0.2, 0.2, 0.36), 0.04, hx("f0d9a4"), 260, "uni")
    corde(p, [c + V(0.062 * cos(g), 0.062 * sin(g), 0.165) for g in np.linspace(0, 2 * pi, 10)], 0.018, LIE, 5)
p.fin(60, 0.4)
p = Piece("CerfVolant", False)
A = [V(0, 0, 1.0), V(0, 0.62, 0.25), V(0, 0, -1.1), V(0, -0.62, 0.25)]
O = V(0.12, 0, 0.25)
for i in range(4):  # quatre pans bombés, un liseré clair
    a, b = A[i], A[(i + 1) % 4]
    c = (hx("ff8a3c"), hx("ffd45a"), hx("d9476a"), hx("8f6fd0"))[i]
    n = 7
    P, C, F, idx = [], [], [], {}
    for u in range(n + 1):
        for v in range(n + 1 - u):
            s_, t = u / n, v / n
            q = O * (1 - s_ - t) + a * s_ + b * t
            idx[u, v] = len(P)
            P.append(q + V(0.07 * sin(pi * s_) * sin(pi * t) + 0.03 * sin(pi * (s_ + t)), 0, 0))
            C.append(np.clip(c * 1.15 + 0.08, 0, 1) if s_ + t > 0.93 else c)
    for u in range(n):
        for v in range(n - u):
            F.append((idx[u, v], idx[u + 1, v], idx[u, v + 1]))
            if v < n - u - 1:
                F.append((idx[u + 1, v], idx[u + 1, v + 1], idx[u, v + 1]))
    deux_faces(p, P, F, np.array(C), "tissu", 0.88)
tige(p, [A[0] - V(0.02, 0, -0.04), A[2] - V(0.02, 0, 0.04)], 0.022, BOIS * 1.2, 7, "bois")
tige(p, [A[3] - V(0.02, 0.03, 0), O - V(0.16, 0, 0), A[1] - V(0.02, -0.03, 0)], 0.020, BOIS * 1.2, 7, "bois")
fleur(p, O + V(0.05, 0, 0.0), 0.17, CREM, 6, rot(0, 90, 0))
T = np.linspace(0, 1, 40)
corde(p, [(0, 0.16 * sin(t * 7.3), -1.10 - 2.50 * t) for t in T], 0.014, CREM, 5)
for i in range(7):  # la queue à nœuds papillon
    z = -1.38 - i * 0.34
    y = 0.16 * sin((-1.10 - z) / 2.50 * 7.3)
    c = (ORA, LIE, MOUT)[i % 3]
    for s_ in (-1, 1):
        deux_faces(p, [(0, y, z), (0.02, y + s_ * 0.17, z + 0.085), (0.05, y + s_ * 0.13, z), (0.02, y + s_ * 0.17, z - 0.085)], [(0, 1, 2), (0, 2, 3)], np.array([c * 0.8, c, c * 1.08, c]), "tissu")
    p.tour((0, y, z - 0.025), [(0.02, 0), (0.035, 0.025), (0.02, 0.05)], c * 1.1, 8, mat="uni")
p.fin(20)
# --- les Grandes Orgues : tuyaux de basalte, du plus grave au plus aigu, autour d'une arche
BAS = [hx("8573a8"), hx("9684b8"), hx("76659a")]


def tuyau(p, x, y, h, r, k, z=-0.6, bout=True):
    b = BAS[k % 3] * (1 + 0.05 * sin(k))
    p.tour(
        (x, y, z),
        [(r, 0), (r, h - 0.10 - z), (r * 0.88, h - z)] + ([(r * 0.62, h - z), (r * 0.55, h - z - 0.5)] if bout else []),
        b,
        6,
        rot(0, 0, 15 * (k % 2)),
        var=0.05,
    )
    if bout and k % 4 == 0:
        p.tour(
            (x, y, h - 1.1),
            [(r * 1.03, 0), (r * 1.07, 0.08), (r * 1.07, 0.30), (r * 1.03, 0.38)],
            ORR,
            6,
            rot(0, 0, 15 * (k % 2)),
        )


p = Piece("Orgues")
k = 0


def voute(q):
    """le rocher qui porte les tuyaux du devant : deux épaules, une voûte, et le couloir creusé dedans"""
    x, y, z = q[..., 0], q[..., 1], q[..., 2]
    ro = 0.30 * np.sin(x * 1.3 + z * 0.7) * np.sin(y * 1.1 - z * 1.2) + 0.16 * np.sin(x * 2.9 + y * 2.1) * np.sin(z * 2.7 + x)
    m = (
        smax(
            smax(np.abs(x) - 4.5 - 0.35 * np.sin(z * 1.7), z - 6.5 - 0.25 * np.sin(x * 1.4), 0.8),
            smax(y - 10.35, 3.0 - y, 0.4),
            0.6,
        )
        + ro * 0.7
    )
    for s in (-1, 1):
        m = smin(m, ellip((s * 6.1, 8.6, 0.4), (2.9, 2.6, 3.6))(q) + ro, 0.7)
        m = smin(m, ellip((s * 8.6, 6.8, -0.2), (2.6, 2.6, 2.3))(q) + ro, 0.6)
    t = smax(np.hypot(x, np.maximum(z - 2.6, 0)) - 2.98, 4.4 - y, 0.15)
    return smax(m, -t, 0.12)


def tv(P):
    s = np.sin(P[:, 2:] * 2.3 + 0.9 * np.sin(P[:, :1] * 0.8) + 0.7 * np.sin(P[:, 1:2] * 1.1))
    return np.where(s > 0.45, hx("9684b8"), np.where(s < -0.6, hx("6a5a92"), hx("8071a6")))


p.forme(voute, (-12, 2.4, -1.6), (12, 12.2, 7.6), 0.24, tv, 9000)
for i in range(-9, 10):
    for j in range(-6, 8):
        x = i * 1.56
        y = j * 1.80 + (0.9 if i % 2 else 0)
        r = np.hypot(x, y * 1.02)
        dev = y > 3.2 and abs(x) < 4.4
        if r > 13.4 or y > (9.2 if dev else 8.4) or (abs(x) > 8.7 and y > 5.5):
            continue
        h = (
            19 * np.exp(-((r / 8.2) ** 2))
            + 2.2
            + 1.3 * sin(i * 2.3 + j * 1.7)
            + 5.5 * np.exp(-(((abs(x) - 7.2) / 2.2) ** 2) - ((y - 1) / 4.5) ** 2)
        )
        if dev:
            h = max(h, 8.4 + 0.9 * sin(i * 2.1 + j) - 0.18 * max(y - 6, 0))
            tuyau(p, x, y, h, 0.93, k, z=5.6)
        else:
            tuyau(p, x, y, max(h, 3.2) if y > 5 else h, 0.93, k, bout=h > 4)
        k += 1
# le parvis : de grandes dalles usées, prises dans l'herbe
for i, (x, y, a, b) in enumerate(
    (
        (-1.5, 12.6, 1.35, 0.95),
        (1.4, 12.4, 1.4, 0.9),
        (-0.2, 14.5, 1.6, 0.85),
        (2.6, 14.3, 1.0, 0.8),
        (-2.7, 14.6, 0.8, 0.75),
        (0.6, 16.3, 1.3, 0.75),
        (-1.7, 16.4, 0.85, 0.7),
        (0, 9.6, 2.7, 1.1),
        (0, 7.2, 2.7, 1.2),
    )
):
    p.bloc(
        (x, y, 0.02),
        (a, b, 0.12),
        hx("cdbbd6") * (1 - 0.05 * (i % 3)),
        0.05,
        rot(0, 0, 0 if i > 6 else G.uniform(-5, 5)),
        var=0.05,
    )
p.fin(30)
p = Piece("PorteO")
p.feux = [V(1.3, s_ * 3.9, 3.85) for s_ in (-1, 1)]
PCO = hx("e8d2b8")
AR = [(3.05, 0), (3.05, 2.6)] + [(3.05 * cos(t), 2.6 + 3.05 * sin(t)) for t in np.linspace(0, pi, 13)[1:]] + [(-3.05, 0)]
q_ = 0
for (a, b), (c, d) in zip(AR, AR[1:]):
    l = np.hypot(c - a, d - b)
    m = max(1, int(l / 0.8))
    for i in range(m):
        t = (i + 0.5) / m
        R0 = rot(-np.degrees(np.arctan2(c - a, d - b)), 0, 0)
        o = V(0.0, a + (c - a) * t, b + (d - b) * t)
        p.bloc(o, (0.55, 0.42, l / m * 0.5 - 0.02), PCO * (1 - 0.06 * (q_ % 2)), 0.07, R0, var=0.05, mat="pierre")
        for s_ in (-1, 1):
            if q_ % 2:  # une note gravée une pierre sur deux
                e = o + V(s_ * 0.558, 0, 0)
                p.tour(e + V(0, -0.07, -0.10), [(0.075, 0), (0.060, 0.022), (0, 0.028)], hx("8d6a8a"), 12, rot(0, 90 * s_, 0), mat="pierre")
                p.bloc(e + V(s_ * 0.008, 0.0, 0.05), (0.012, 0.018, 0.17), hx("8d6a8a"), 0.006, mat="pierre")
                p.bloc(e + V(s_ * 0.008, 0.065, 0.19), (0.012, 0.075, 0.030), hx("8d6a8a"), 0.008, rot(-24, 0, 0), mat="pierre")
        q_ += 1
for i in range(7):  # un petit jeu d'orgue au-dessus de la clé
    h = 0.9 + 0.55 * sin(i * pi / 6)
    c = V(0.25, -1.35 + i * 0.45, 4.55 + 0.35 * sin(i * pi / 6))
    p.tour(c, [(0.05, 0), (0.17, 0.16), (0.165, h - 0.04), (0.185, h), (0.185, h + 0.07), (0.13, h + 0.10), (0.10, h - 0.05)], [ORR * 0.9, ORR, ORR, ORR * 1.05, ORR * 1.08, ORR, ORR * 0.45], 18, mat="fer")
    p.bloc(c + V(0.165, 0, 0.33), (0.020, 0.085, 0.030), hx("6a3a4a"), 0.010, rot(0, -14, 0), mat="uni")
p.bloc((0.22, 0, 4.50), (0.26, 1.72, 0.075), LIE, 0.030, mat="bois")
for y in (-3.9, 3.9):
    p.tour((0.2, y, -0.3), [(0.64, 0), (0.62, 0.50), (0.55, 0.58), (0.50, 0.66), (0.42, 0.75), (0.40, 3.05), (0.46, 3.12), (0.42, 3.20), (0.60, 3.38), (0.66, 3.46), (0.66, 3.70)], hx("d9c0a6"), 22, mat="pierre")
    for k in range(8):
        a = k * pi / 4
        p.bloc((0.2 + 0.405 * cos(a), y + 0.405 * sin(a), 1.60), (0.030, 0.050, 1.05), hx("cbb097"), 0.014, rot(0, 0, np.degrees(a)), mat="pierre")
    p.forme(citr((0.2, y, 3.86), 0.55, 0.44, 9, 0.12), (-0.4, y - 0.6, 3.35), (0.8, y + 0.6, 4.5), 0.045, lambda P, y=y: peau_citrouille(P, 9, ORA, ORF, 3.86, 0.44, (0.2, y)), 2200, "uni")
    queue(p, 0.2, y, 4.18, 0.36, 0.075)
    feuille(p, (0.2, y, 4.24), 0.42, 30 if y > 0 else 200, 6, VERTF)
    for s_ in (-1, 1):  # un visage souriant et lumineux
        c = V(0.2 + 0.505, y + s_ * 0.17, 3.95)
        p.ajout([c + V(0.015 - 0.02 * (k == 2), a, b) for k, (a, b) in enumerate(((-0.075, -0.05), (0.075, -0.05), (0, 0.10)))], [(0, 1, 2)], VERRE, 0, "lampe")
    B1 = [V(0.2 + 0.545 - 0.35 * (a * a), y + a, 3.76 - 0.075 * (1 - (a / 0.26) ** 2)) for a in np.linspace(-0.26, 0.26, 9)]
    B2 = [v + V(0.004, 0, 0.055 + (0.030 if k % 2 else 0.0)) for k, v in enumerate(B1)]
    p.ajout(B1 + B2, [(k, k + 1, 10 + k, 9 + k) for k in range(8)], VERRE, 0, "lampe")
    p.vitres.append((V(0.95, y, 3.85), V(1, 0, 0), 0.6))
p.fin()
p = Piece("BattantO", False)
for i in range(6):
    p.bloc((0, 0.235 + i * 0.474, 2.1), (0.115, 0.230, 2.1), hx("8a4a5a") * (1.0 + 0.06 * ((i * 2) % 3 - 1)), 0.026, mat="bois")
for z in (0.6, 3.6):
    p.bloc((0.135, 1.42, z), (0.026, 1.36, 0.105), hx("5a2f42"), 0.014, mat="bois")
    for i in range(6):
        p.tour((0.158, 0.25 + i * 0.468, z), [(0.050, 0), (0.044, 0.024), (0.016, 0.042)], ORR, 12, rot(0, 90, 0), mat="fer")
# une portée d'or et ses cinq notes
for k in range(5):
    T = np.linspace(0.18, 2.66, 13)
    tige(p, [(0.128, y, 1.72 + k * 0.19 + 0.10 * sin(y * 2.4)) for y in T], 0.020, ORR, 6, "fer")
for y, k, hq in ((0.50, 1, 1), (0.98, 3, -1), (1.46, 0, 1), (1.94, 2, 1)):
    c = V(0.150, y, 1.72 + k * 0.19 + 0.10 * sin(y * 2.4))
    p.tour(c, [(0.115, 0), (0.105, 0.025), (0, 0.038)], CREM, 16, rot(0, 90, 0), mat="uni")
    tige(p, [c + V(0.014, hq * 0.10, 0), c + V(0.014, hq * 0.10, hq * 0.55)], 0.020, CREM, 6, "uni")
p.tour((0.125, 2.55, 1.30), [(0.18, 0), (0.18, 0.04), (0.09, 0.07), (0.13, 0.13), (0.09, 0.18), (0, 0.20)], ORR, 16, rot(0, 90, 0), mat="fer")
p.fin()
from oeil_ile import paupiere, orbite

# --- la tête de Flanelle : tournée vers l'ouest, l'œil grand ouvert regarde le belvédère (+x)
OF = V(9.6, -3.0, 6.2)


def tete2(q):
    d = smin(ellip((0, 1, 2.8), (11.5, 14.5, 9.0))(q), ellip((1, -13, -0.4), (7.0, 8.5, 5.0))(q), 6.0)
    d = smin(d, cone((4, 11, -1), (18, 22, -7), 9, 11)(q), 6.0)
    for s in (-1, 1):
        e = lambda a, b: (s * a, 6 + b, 0)
        d = smin(d, cone((s * 6.5, 5, 9.5), (s * 9.5, 10, 17.5), 3.6, 1.0, ((s * 0.3, 1, 0), 1.7))(q), 2.2)
    d = smin(d, ellip(OF + V(-1.9, 0, 0.6), (3.9, 5.6, 5.0))(q), 2.6)
    d = smax(d, -(np.linalg.norm(q - OF + V(0.1, 0, 0), axis=-1) - 3.75), 0.9)
    d = smin(d, ellip(OF2 + V(1.9, 0, 0.6), (3.9, 5.6, 5.0))(q), 2.6)  # l'autre œil, qu'on découvre quand elle tourne la tête
    d = smax(d, -(np.linalg.norm(q - OF2 - V(0.1, 0, 0), axis=-1) - 3.75), 0.9)
    a_ = np.abs(q) * V(1, 0, 0) + q * V(0, 1, 1)
    d = smin(d, cone((9.8, -7.6, 9.6), (9.2, 1.8, 11.4), 0.70, 0.90)(a_), 1.6)  # l'arcade
    d = smin(d, cone((8.6, -8.4, 1.2), (10.4, 1.0, 0.4), 0.8, 1.2)(a_), 2.2)  # la pommette
    d = smin(d, ellip((1, -18.6, -4.2), (3.4, 2.6, 1.6))(q), 2.0)  # le menton
    d = smin(d, ellip((1, -20.2, 2.9), (2.3, 1.7, 1.3))(q), 1.6)  # la truffe
    b = np.abs(levre2(q)) - 0.20
    d = smin(d, np.maximum(np.abs(levre2(q) - 0.70) - 0.32, d - 0.30), 0.7)
    d = smax(d, -smax(b, q[..., 1] + 10.0, 0.5), 0.5)
    for s in (-1, 1):  # le creux des oreilles, tourné vers l'avant, et les narines
        d = smax(d, -cone((s * 7.2, 4.2, 11.6), (s * 9.3, 8.6, 16.2), 1.35, 0.35, ((s * 0.3, 1, 0), 1.3))(q), 0.5)
        d = smax(d, -ellip((1 + s * 1.05, -21.7, 2.8), (0.50, 0.9, 0.38))(q), 0.3)
    return d


levre2 = lambda q: q[..., 2] + 2.4 - 0.02 * (q[..., 1] + 15) ** 2
OF2 = OF * V(-1, 1, 1)
from peau_ile import tete_ile

exec(open(D + "/pousses_ile.py").read())
OCRE = ("d9742a", "f0a03a", "ffd05a")


def ombre2(P):
    """la bouche, les narines, le creux des oreilles, et le cerne de qui ne dort pas"""
    o = np.minimum(0.42 - np.abs(levre2(P)), -9.4 - P[:, 1])
    for s in (-1, 1):
        o = np.maximum(o, 0.7 - np.linalg.norm(P - V(1 + s * 1.05, -21.4, 2.8), axis=1))
        o = np.maximum(o, 0.35 - cone((s * 7.2, 4.2, 11.6), (s * 9.3, 8.6, 16.2), 1.35, 0.35, ((s * 0.3, 1, 0), 1.3))(P))
        c = P - V(s * 9.6, -3.0, 6.2)
        o = np.maximum(o, np.minimum(5.1 - np.linalg.norm(c, axis=1), -1.0 - c[:, 2]))
    return o


p = Piece("Tete2")
tete_ile(
    p,
    tete2,
    (-15, -25, -14),
    (30, 34, 20),
    OF,
    6.2,
    -1.7,
    ombre2,
    orbite,
    (hx("c096b8"), hx("8a5f86")),
    43,
    {
        "touffe": lambda *a: touffe(*a, tons=OCRE),
        "buisson": lambda *a: buisson(*a, tons=("c8452a", "e88a2e", "ffc24a")),
        "fleur": lambda *a: semis(*a, tons=("f3c8ff", "ffffff", "ff8a6a")),
        "liane": lambda *a: liane(*a, tons=("c8452a", "f0a03a")),
    },
    11.0,
)
p.fin(180, 0)
paupiere(Piece, "TetePaupiere2", hx("c79cc0"), hx("83597f"), hx("b388ac"), hx("4a2a4c"), hx("9c6c9c"))
p = Piece("Tambour")
n, P, C = 40, [], []
for z, q in ((-0.3, 1.25), (0.02, 1.42), (0.35, 1.475), (0.65, 1.46), (0.92, 1.38)):
    for i in range(n):
        a = i / n * 2 * pi
        P.append((q * cos(a), q * sin(a), z))
F0, F1 = [], []
for k in range(4):
    for i in range(n):
        (F0 if (i // 4) % 2 else F1).append((k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i))
p.ajout(P, F0, LIE, 0, "uni")
p.ajout(P, F1, np.clip(LIE * 1.14, 0, 1), 0, "uni")
for z, q in ((0.03, 1.44), (0.92, 1.42)):  # deux cercles de bois doré
    p.tour((0, 0, z), [(q - 0.06, -0.075), (q + 0.035, -0.065), (q + 0.065, 0.0), (q + 0.035, 0.065), (q - 0.06, 0.075)], ORR, n, mat="uni")
p.tour((0, 0, 0.96), [(1.38, 0), (1.35, 0.055), (1.22, 0.085), (0.60, 0.115), (0.0, 0.125)], CREM, n, mat="tissu")
for i in range(10):  # le cordage en zigzag et ses tendeurs
    a, b = i / 10 * 2 * pi, (i + 0.5) / 10 * 2 * pi
    c = (i + 1) / 10 * 2 * pi
    f = lambda t, z: V((1.50 + 0.02) * cos(t), 1.52 * sin(t), z)
    corde(p, [f(a, 0.86), f((a + b) / 2, 0.475) * V(1.008, 1.008, 1), f(b, 0.09)], 0.030, CREM, 6)
    corde(p, [f(b, 0.09), f((c + b) / 2, 0.475) * V(1.008, 1.008, 1), f(c, 0.86)], 0.030, CREM, 6)
    p.tour(f(b, 0.20) * V(1.01, 1.01, 1), [(0.05, 0), (0.065, 0.02), (0.065, 0.14), (0.05, 0.16)], BOISF * 1.2, 9)
    p.tour((1.49 * cos(a), 1.49 * sin(a), 0.92), [(0.055, 0), (0.048, 0.025), (0.018, 0.045)], ORR * 1.05, 10, rot(0, 0, np.degrees(a)) @ rot(0, 90, 0), mat="fer")
for i in range(5):  # une feuille d'érable peinte sur la peau
    a = i / 5 * 2 * pi
    feuille(p, (0.12 * cos(a), 0.12 * sin(a), 1.088), 0.62, np.degrees(a), 2, ORA)
p.tour((0, 0, 1.09), [(0.15, 0), (0.12, 0.03), (0, 0.045)], ORR, 14, mat="uni")
p.fin()
