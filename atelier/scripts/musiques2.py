"""Chapitre 2 : bruits des pouvoirs de la cape et des nouveaux monstres, musiques de l'île d'automne"""

import sys

exec(open(sys.path[0] + "/outils_sons.py").read())  # partagé tel quel, avec ses variables
exec(open(sys.path[0] + "/outils_musique.py").read())  # partagé tel quel, avec ses variables
exec(open(sys.path[0] + "/outils_musique2.py").read())  # partagé tel quel, avec ses variables
QUOI = sys.argv[2] if len(sys.argv) > 2 else "tout"


def tam(h, d, v):
    t = T(d)
    return (
        np.sin(ph(h * np.exp(-t * 18) + h * 0.45)) * np.exp(-t / (d * 0.3))
        + 0.3 * f(bl(d)[: len(t)], 200, 1800) * np.exp(-t / 0.02)
    ) * v


def clap(v=1):
    t = T(0.18)
    return f(bl(0.18)[: len(t)], 900, 5000) * (np.exp(-t / 0.035) + 0.6 * np.exp(-np.abs(t - 0.012) / 0.004)) * v


def cha(v=1, d=0.05):
    t = T(d)
    return f(g.normal(size=len(t)), 5500) * np.exp(-t / (d * 0.25)) * v


def acc(n, d):
    """accordéon : deux anches presque accordées"""
    t = T(d)
    e = np.minimum(t / 0.05, 1) * np.minimum((d - t) / 0.07, 1) * (0.88 + 0.12 * np.sin(2 * np.pi * 5.6 * t))
    h = m(n)
    return (
        sum(
            sum(
                np.sin(ph(np.full_like(t, h * k * x))) * a
                for k, a in ((1, 1), (2, 0.55), (3, 0.42), (4, 0.2), (5, 0.16), (6, 0.08))
            )
            for x in (0.9975, 1.0035)
        )
        * 0.35
        * e
    )


def org(n, d, r=0.04):
    """orgue : jeux de fond et de mutation"""
    t = T(d)
    e = np.minimum(t / r, 1) * np.minimum((d - t) / 0.12, 1)
    h = m(n)
    return (
        sum(
            np.sin(ph(np.full_like(t, h * k)) + k) * a
            for k, a in ((0.5, 0.35), (1, 1), (2, 0.6), (3, 0.28), (4, 0.34), (6, 0.12), (8, 0.14))
        )
        * 0.42
        * e
    )


def piz(n, d=0.4):
    t = T(d)
    h = m(n)
    return sum(np.sin(ph(np.full_like(t, h * k))) * np.exp(-t * (6 + 4 * k)) / k for k in (1, 2, 3, 4)) * np.minimum(t / 0.003, 1)


def mel(l, inst, p, v, dec=0, leg=0.96, **k):
    for q, n, d in l:
        pose(inst(n, d * b * leg), q + dec, p, v)


def bruits():
    t = T(0.75)
    u = t / 0.75
    ec(
        "charge",
        (
            np.sin(ph(170 + 430 * u**1.6)) * 0.5
            + 0.35 * np.sin(ph(340 + 860 * u**1.6))
            + 0.5 * souffle(1.5, 250, 2600)[: len(t)] * 3
        )
        * u**1.3,
        0.5,
    )
    d = 0.95
    t = T(d)
    x = (
        f(bl(d), 90, 900) * env(t, 0.02, 0.26) * 1.3
        + souffle(d, 2600, 320, 0.5) * 1.2
        + np.sin(ph(120 * np.exp(-t * 6) + 40)) * env(t, 0.004, 0.14)
    )
    ec("bourrasque", x, 0.95)
    t = T(0.4)
    ec(
        "bouclier",
        f(bl(0.4), 200, 1900) * env(t, 0.005, 0.05)
        + 0.35 * np.sin(ph(np.full_like(t, 1046.5))) * env(np.maximum(t - 0.03, 0), 0.01, 0.10)
        + 0.22 * np.sin(ph(np.full_like(t, 1568))) * env(np.maximum(t - 0.05, 0), 0.01, 0.12),
        0.6,
    )
    x = suite([(0, 1568, 0.25), (0.03, 2349, 0.35), (0.09, 3136, 0.4)], 1.0)
    t = T(1.0)
    ec(
        "renvoi",
        x
        + 1.6 * f(bl(1.0), 300, 3000) * env(t, 0.001, 0.03)
        + 1.2 * np.sin(ph(420 * np.exp(-t * 12) + 90)) * env(t, 0.002, 0.07),
        0.8,
    )
    t = T(0.9)
    u = t / 0.9
    ec(
        "pique",
        (np.sin(ph(1500 - 950 * u)) * 0.18 + souffle(0.9, 3000, 600, 0.4) * 1.4) * np.sin(np.pi * np.minimum(u * 1.2, 1)) ** 0.5,
        0.6,
    )
    t = T(0.7)
    u = t / 0.7
    ec("ressource", souffle(0.7, 350, 3400, 0.45) * 1.3 + 0.25 * np.sin(ph(300 + 800 * u**0.6)) * env(t, 0.03, 0.2), 0.75)
    t = T(0.3)
    ec(
        "crache",
        np.sin(ph(190 + 300 * np.exp(-t * 20))) * env(t, 0.003, 0.05) + 0.7 * f(bl(0.3), 300, 1800) * env(t, 0.002, 0.03),
        0.7,
    )
    t = T(0.8)
    ec(
        "terre",
        (f(bl(0.8), 60, 480) * (0.6 + 0.4 * np.sign(np.sin(t * 95))) + 0.5 * np.sin(ph(62 + 18 * np.sin(t * 40))))
        * np.sin(np.pi * t / 0.8) ** 0.6,
        0.75,
    )
    x = np.zeros(int(R * 0.75))
    for k in range(5):
        t = T(0.10)
        y = (np.sin(ph(780 + 240 * np.sin(np.pi * t / 0.1) - 55 * k)) + 0.4 * np.sin(ph(1700 - 80 * k + 0 * t))) * np.sin(
            np.pi * t / 0.1
        ) ** 0.7
        a = int(R * 0.125 * k)
        x[a : a + len(y)] += y * (1 - 0.12 * k)
    ec("ricane", x, 0.55)
    t = T(1.5)
    ec(
        "hulule",
        (
            np.sin(ph(330 + 90 * np.sin(np.pi * np.minimum(t / 0.5, 1)) - 60 * t))
            + 0.4 * np.sin(ph(660 + 180 * np.sin(np.pi * np.minimum(t / 0.5, 1)) - 120 * t + 9 * np.sin(t * 70)))
            + 0.18 * f(bl(1.5), 300, 1500)
        )
        * np.sin(np.pi * t / 1.5) ** 0.6
        * (0.75 + 0.25 * np.sin(t * 38)),
        0.85,
    )
    x = tam(92, 0.9, 1.0)
    x = x + 0.35 * tam(184, 0.9, 1.0)
    ec("tambour", x, 0.95)
    t = T(0.09)
    ec("tic", (np.sin(ph(np.full_like(t, 2300))) + 0.6 * np.sin(ph(np.full_like(t, 3500)))) * np.exp(-t / 0.010), 0.4)
    ec("etoile", suite([(0, 2093, 0.3), (0.06, 2637, 0.3), (0.12, 3136, 0.3), (0.18, 3951, 0.5), (0.3, 4186, 0.7)], 1.6), 0.4)
    ec("orgue", np.sum([org(n, 2.2, 0.15) for n in (50, 57, 62, 65, 69)], 0), 0.7)
    ec(
        "meuh",
        (
            lambda t: (
                np.sin(ph(210 + 60 * np.sin(np.pi * t / 0.8)))
                + 0.5 * np.sin(ph(420 + 120 * np.sin(np.pi * t / 0.8)))
                + 0.3 * np.sin(ph(640 + 150 * np.sin(np.pi * t / 0.8) + 20 * np.sin(t * 60)))
            )
            * np.sin(np.pi * t / 0.8) ** 0.7
        )(T(0.8)),
        0.45,
    )


def danse():
    neuf(124, 32)
    for q in range(32):
        pose(tam(120, 0.3, 1), q, 0.5, 0.46)
        (pose(clap(), q, 0.55, 0.34) if q % 2 else None)
        pose(cha(), q + 0.5, 0.6, 0.13)
        pose(cha(1, 0.03), q + 0.25, 0.4, 0.05)
        pose(cha(1, 0.03), q + 0.75, 0.4, 0.05)
    BA = [43, 43, 46, 48] * 2
    for i, r in enumerate(BA):
        q = i * 4
        for o, k, d in ((0, 0, 0.5), (0.75, 12, 0.25), (1.5, 0, 0.4), (2.25, 10, 0.3), (3, 12, 0.3), (3.5, 7, 0.4)):
            pose(bas(r - 12 + k + 12 * (r < 40), 0.42), q + o, 0.5, 0.34)
        for o in (0.5, 1.5, 2.5, 3.25):
            for n in (r + 15 if r != 46 else r + 16, r + 19, r + 24):
                pose(piz(n + 12, 0.28), q + o, 0.35, 0.07)
    H = [
        (0, 79, 0.5),
        (0.75, 82, 0.25),
        (1.5, 79, 0.5),
        (2.5, 77, 0.5),
        (3, 74, 1),
        (4, 79, 0.5),
        (4.75, 82, 0.25),
        (5.5, 84, 0.75),
        (6.5, 82, 0.5),
        (7, 79, 1),
        (8, 82, 0.5),
        (8.75, 84, 0.25),
        (9.5, 86, 0.75),
        (10.5, 84, 0.5),
        (11, 82, 1),
        (12, 84, 0.5),
        (12.75, 82, 0.25),
        (13.5, 79, 0.5),
        (14.5, 77, 0.5),
        (15, 79, 1),
    ]
    mel(H, flu, 0.55, 0.13)
    mel(H, acc, 0.42, 0.05, 16)
    mel(H, flu, 0.6, 0.12, 16)
    [pose(mar(n, 0.5), q + 16, 0.3, 0.12) for q, n, _ in H]
    fin("musique_danse", S, L, 0.8, 0.4)


def automne():
    # l'île d'automne : une ronde en 6/8, accordéon, cordes pincées, vent dans les feuilles
    neuf(168, 96)
    AC = [(50, 57, 62, 65), (48, 55, 60, 64), (46, 53, 58, 62), (45, 52, 57, 61)] * 2 + [
        (43, 50, 58, 62),
        (50, 57, 62, 65),
        (46, 53, 58, 65),
        (45, 52, 57, 61),
    ] * 2
    for i, c in enumerate(AC):
        q = i * 6
        [pose(nap(n + 12, 6 * b + 0.5), q, 0.3 + 0.13 * k, 0.035) for k, n in enumerate(c)]
        pose(bas(c[0] - 12, 0.8), q, 0.5, 0.34)
        pose(bas(c[1] - 12, 0.6), q + 3, 0.5, 0.24)
        for k, j in enumerate((0, 2, 3, 1, 3, 2)):
            pose(piz(c[j] + 12, 0.5), q + k, 0.34 + 0.06 * k, 0.15 if k % 3 == 0 else 0.10)
        for k in (1, 2, 4, 5):
            pose(cha(1, 0.06), q + k, 0.64, 0.035)
        if i > 7:
            pose(tam(150, 0.25, 1), q, 0.5, 0.13)
            pose(clap(0.5), q + 3, 0.56, 0.08)
    A = [
        (0, 69, 2),
        (2, 74, 1),
        (3, 77, 2),
        (5, 76, 1),
        (6, 74, 2),
        (8, 72, 1),
        (9, 76, 3),
        (12, 74, 2),
        (14, 70, 1),
        (15, 74, 2),
        (17, 77, 1),
        (18, 76, 2),
        (20, 73, 1),
        (21, 69, 3),
        (24, 69, 2),
        (26, 74, 1),
        (27, 77, 2),
        (29, 79, 1),
        (30, 81, 2),
        (32, 79, 1),
        (33, 76, 3),
        (36, 77, 2),
        (38, 74, 1),
        (39, 70, 2),
        (41, 74, 1),
        (42, 73, 2),
        (44, 76, 1),
        (45, 74, 3),
    ]
    B_ = [
        (48, 82, 3),
        (51, 79, 2),
        (53, 82, 1),
        (54, 81, 3),
        (57, 77, 3),
        (60, 79, 2),
        (62, 77, 1),
        (63, 74, 2),
        (65, 70, 1),
        (66, 76, 2),
        (68, 73, 1),
        (69, 76, 3),
        (72, 82, 2),
        (74, 84, 1),
        (75, 82, 2),
        (77, 79, 1),
        (78, 81, 2),
        (80, 77, 1),
        (81, 74, 3),
        (84, 77, 2),
        (86, 74, 1),
        (87, 70, 2),
        (89, 77, 1),
        (90, 76, 3),
        (93, 73, 3),
    ]
    mel(A, acc, 0.46, 0.085)
    mel(B_, flu, 0.58, 0.12)
    mel([(q, n - 12, d) for q, n, d in B_], acc, 0.4, 0.05)
    fin("musique_automne", S, L, 0.72, 1.0)


def orgues():
    neuf(76, 64)
    AC = [
        (50, 57, 62, 65),
        (49, 57, 61, 64),
        (48, 57, 60, 64),
        (47, 55, 59, 62),
        (46, 53, 58, 62),
        (45, 53, 57, 62),
        (43, 50, 58, 62),
        (45, 52, 57, 61),
    ] * 2
    for i, c in enumerate(AC):
        q = i * 4
        [pose(org(n, 4 * b + 0.25, 0.25), q, 0.25 + 0.16 * k, 0.045) for k, n in enumerate(c)]
        pose(org(c[0] - 12, 4 * b + 0.2, 0.1), q, 0.5, 0.09)
        for k, j in enumerate((0, 1, 2, 3, 2, 3, 1, 2)):
            pose(org(c[j] + 12, 0.5 * b * 0.9, 0.01), q + k * 0.5, 0.3 + 0.06 * k, 0.035)
        if i % 4 == 3:
            pose(clo(c[3] + 24), q + 2, 0.7, 0.05)
    mel(
        [
            (0, 74, 3),
            (3, 77, 1),
            (4, 76, 3),
            (7, 73, 1),
            (8, 72, 2),
            (10, 76, 2),
            (12, 74, 4),
            (16, 70, 2),
            (18, 74, 2),
            (20, 69, 4),
            (24, 67, 2),
            (26, 70, 2),
            (28, 69, 4),
        ],
        flu,
        0.55,
        0.09,
    )
    mel(
        [
            (32, 81, 3),
            (35, 82, 1),
            (36, 81, 2),
            (38, 76, 2),
            (40, 79, 2),
            (42, 76, 2),
            (44, 74, 4),
            (48, 77, 2),
            (50, 74, 2),
            (52, 77, 4),
            (56, 74, 2),
            (58, 70, 2),
            (60, 73, 4),
        ],
        flu,
        0.5,
        0.09,
    )
    fin("musique_orgues", S, L, 0.7, 1.9)


def insomnie():
    neuf(152, 64)
    AC = [(50, 57, 62, 65), (46, 53, 58, 62), (43, 55, 58, 62), (45, 52, 57, 61)] * 4
    for i, c in enumerate(AC):
        q = i * 4
        for k in (0, 0.75, 1.5, 3):
            [pose(org(n, 0.32 * b * 1.4, 0.01), q + k, 0.3 + 0.13 * x, 0.05) for x, n in enumerate(c[1:])]
        for k in range(8):
            pose(bas(c[0] - 12 + (12 if k % 4 == 3 else 0), 0.3), q + k * 0.5, 0.5, 0.28)
            pose(cha(1, 0.03), q + k * 0.5, 0.3 if k % 2 else 0.7, 0.09)
        for k in (0, 1.5, 2.5):
            pose(tam(140, 0.32, 1), q + k, 0.45, 0.34)
        for k in (1, 3):
            pose(clap(), q + k, 0.55, 0.22)
        if i % 4 == 3:
            [pose(tam(300 - 40 * k, 0.16, 1), q + 2 + k * 0.25, 0.3 + 0.05 * k, 0.2) for k in range(8)]
    M = [
        (0, 74, 0.75),
        (0.75, 77, 0.75),
        (1.5, 81, 1.5),
        (3, 82, 1),
        (4, 81, 1),
        (5, 77, 1),
        (6, 74, 2),
        (8, 79, 0.75),
        (8.75, 82, 0.75),
        (9.5, 86, 1.5),
        (11, 84, 1),
        (12, 82, 1),
        (13, 81, 0.5),
        (13.5, 79, 0.5),
        (14, 76, 1),
        (15, 73, 1),
        (16, 74, 0.75),
        (16.75, 77, 0.75),
        (17.5, 81, 1.5),
        (19, 86, 1),
        (20, 85, 1),
        (21, 82, 1),
        (22, 77, 2),
        (24, 79, 1),
        (25, 77, 1),
        (26, 74, 1),
        (27, 70, 1),
        (28, 69, 1),
        (29, 73, 1),
        (30, 76, 1),
        (31, 81, 1),
    ]
    mel(M, flu, 0.52, 0.13)
    mel(M, flu, 0.5, 0.12, 32)
    mel([(q, n - 12, d) for q, n, d in M], org, 0.6, 0.055, 32)
    fin("musique_insomnie", S, L, 0.8, 0.7)


def course():
    neuf(158, 64)
    AC = [(55, 59, 62, 67), (48, 55, 60, 64), (50, 57, 62, 66), (55, 59, 62, 67)] * 2 + [
        (52, 55, 59, 64),
        (48, 55, 60, 64),
        (50, 57, 62, 66),
        (50, 57, 60, 66),
    ] * 2
    for i, c in enumerate(AC):
        q = i * 4
        for k in range(4):
            pose(bas(c[0] - 12 if k % 2 == 0 else c[1] - 12, 0.35), q + k, 0.5, 0.34)
            [pose(piz(n + 12, 0.25), q + k + 0.5, 0.4 + 0.05 * x, 0.09) for x, n in enumerate(c[1:])]
            pose(cha(1, 0.04), q + k + 0.5, 0.6, 0.13)
            pose(tam(130, 0.25, 1), q + k, 0.5, 0.30 if k % 2 == 0 else 0.10)
            (pose(clap(), q + k, 0.55, 0.2) if k % 2 else None)
    M = [
        (0, 79, 0.5),
        (0.5, 81, 0.5),
        (1, 83, 1),
        (2, 79, 0.5),
        (2.5, 83, 0.5),
        (3, 86, 1),
        (4, 84, 0.5),
        (4.5, 83, 0.5),
        (5, 81, 0.5),
        (5.5, 79, 0.5),
        (6, 76, 2),
        (8, 78, 0.5),
        (8.5, 79, 0.5),
        (9, 81, 1),
        (10, 78, 0.5),
        (10.5, 81, 0.5),
        (11, 84, 1),
        (12, 83, 0.5),
        (12.5, 81, 0.5),
        (13, 79, 0.5),
        (13.5, 78, 0.5),
        (14, 79, 2),
    ]
    N = [
        (32, 83, 1),
        (33, 88, 1),
        (34, 86, 0.5),
        (34.5, 84, 0.5),
        (35, 83, 1),
        (36, 84, 1),
        (37, 79, 1),
        (38, 76, 2),
        (40, 81, 0.5),
        (40.5, 83, 0.5),
        (41, 84, 1),
        (42, 81, 1),
        (43, 78, 1),
        (44, 81, 0.5),
        (44.5, 79, 0.5),
        (45, 78, 1),
        (46, 74, 2),
    ]
    mel(M, flu, 0.55, 0.12)
    mel(M, acc, 0.45, 0.065, 16)
    [pose(mar(n, 0.5), q + 16, 0.35, 0.1) for q, n, _ in M]
    mel(N, flu, 0.55, 0.12)
    mel(N, acc, 0.45, 0.07, 16)
    fin("musique_course", S, L, 0.76, 0.5)


def berceuse():
    # la même berceuse que la nuit, à deux voix : la flûte d'Édredon, l'accordéon de Flanelle
    neuf(66, 48)
    AC = [(48, 55, 60, 64), (45, 52, 57, 60), (53, 57, 60, 65), (55, 59, 62, 67)] * 3 + [
        (53, 57, 60, 65),
        (52, 55, 60, 64),
        (50, 57, 60, 65),
        (48, 55, 60, 64),
    ]
    for i, c in enumerate(AC):
        q = i * 3
        [pose(nap(n + 12, 3 * b + 0.8), q, 0.3 + 0.13 * k, 0.06) for k, n in enumerate(c)]
        pose(bas(c[0] - 12, 1.4), q, 0.5, 0.24)
        for k, j in enumerate((0, 2, 3)):
            pose(clo(c[j] + 12), q + k, 0.35 + 0.12 * k, 0.07)
    V1 = [
        (0, 79, 1),
        (1, 76, 1),
        (2, 72, 1),
        (3, 74, 1.5),
        (4.5, 72, 0.5),
        (5, 69, 1),
        (6, 72, 1),
        (7, 77, 1),
        (8, 76, 1),
        (9, 74, 3),
        (12, 79, 1),
        (13, 84, 1),
        (14, 83, 1),
        (15, 81, 1.5),
        (16.5, 79, 0.5),
        (17, 76, 1),
        (18, 77, 1),
        (19, 76, 1),
        (20, 74, 1),
        (21, 71, 3),
    ]
    V2 = [
        (0, 72, 2),
        (2, 67, 1),
        (3, 69, 2),
        (5, 64, 1),
        (6, 69, 2),
        (8, 72, 1),
        (9, 71, 3),
        (12, 76, 2),
        (14, 79, 1),
        (15, 76, 2),
        (17, 72, 1),
        (18, 72, 2),
        (20, 69, 1),
        (21, 67, 3),
    ]
    mel(V1, flu, 0.42, 0.10)
    mel(V1, flu, 0.40, 0.10, 24)
    mel(V2, acc, 0.62, 0.075, 24)
    mel(V2[:10], acc, 0.62, 0.05, 0)
    fin("musique_berceuse", S, L, 0.7, 1.6)


F = dict(bruits=bruits, danse=danse, automne=automne, orgues=orgues, insomnie=insomnie, course=course, berceuse=berceuse)
for k, x in F.items():
    if QUOI in ("tout", k):
        x()
