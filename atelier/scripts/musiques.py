"""Musiques de nuit, du temple et du boss, et nouveaux bruitages ; mêmes instruments que la musique du village"""

import sys

exec(open(sys.path[0] + "/outils_sons.py").read())  # partagé tel quel, avec ses variables
exec(open(sys.path[0] + "/outils_musique.py").read())  # partagé tel quel, avec ses variables
exec(open(sys.path[0] + "/outils_musique2.py").read())  # partagé tel quel, avec ses variables

# nuit : berceuse à trois temps, boîte à musique et nappes
neuf(72, 48)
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
        pose(clo(c[j] + 12), q + k, 0.35 + 0.12 * k, 0.05)
for q, n, d in [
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
    (36, 81, 1),
    (37, 79, 1),
    (38, 77, 1),
    (39, 79, 2),
    (41, 76, 1),
    (42, 77, 1),
    (43, 74, 1),
    (44, 71, 1),
    (45, 72, 3),
]:
    pose(clo(n), q, 0.55, 0.13)
for q, n, d in [(24, 76, 2), (26, 79, 1), (27, 81, 2), (29, 79, 1), (30, 77, 2), (32, 76, 1), (33, 74, 3)]:
    pose(flu(n, d * b * 0.96), q, 0.45, 0.07)
fin("musique_nuit", S, L, 0.62, 1.6)
# temple : pulsation lente comme un souffle, marimba en ré, voix de flûte lointaine
neuf(84, 64)
AC = [(50, 57, 62, 65), (46, 53, 58, 62), (53, 57, 60, 65), (48, 55, 60, 64)] * 2 + [
    (43, 50, 58, 62),
    (50, 57, 62, 65),
    (46, 53, 58, 65),
    (45, 52, 57, 61),
] * 2
for i, c in enumerate(AC):
    q = i * 4
    [pose(nap(n, 4 * b + 1.0), q, 0.25 + 0.16 * k, 0.075) for k, n in enumerate(c)]
    pose(bas(c[0] - 12, 1.2), q, 0.5, 0.30)
    pose(bas(c[0] - 12, 0.8), q + 3, 0.5, 0.16)
    for k, j in enumerate((0, 1, 2, 3, 2, 1, 3, 2)):
        pose(mar(c[j] + 12), q + k * 0.5, 0.3 + 0.06 * k, 0.10 * (1.2 if k in (0, 3, 6) else 0.7))
    if i % 2:
        pose(clo(c[3] + 24), q + 2, 0.7, 0.05)
for q, n, d in [
    (0, 74, 3),
    (3, 72, 1),
    (4, 70, 3),
    (7, 69, 1),
    (8, 72, 2),
    (10, 69, 2),
    (12, 67, 4),
    (16, 74, 3),
    (19, 77, 1),
    (20, 77, 3),
    (23, 74, 1),
    (24, 72, 2),
    (26, 76, 2),
    (28, 79, 4),
    (32, 79, 2),
    (34, 77, 2),
    (36, 77, 2),
    (38, 74, 2),
    (40, 74, 2),
    (42, 72, 2),
    (44, 73, 4),
    (48, 70, 2),
    (50, 74, 2),
    (52, 77, 4),
    (56, 74, 2),
    (58, 70, 2),
    (60, 69, 4),
]:
    pose(flu(n, d * b * 0.96), q, 0.55, 0.085)
fin("musique_temple", S, L, 0.72, 1.8)
# boss : même thème, plus vif, tambours et basse obstinée
neuf(146, 64)
AC = [(50, 57, 62, 65), (50, 57, 62, 65), (46, 53, 58, 62), (45, 52, 57, 61)] * 4


def tam(h, d, v):
    t = T(d)
    return (
        np.sin(ph(h * np.exp(-t * 18) + h * 0.45)) * np.exp(-t / (d * 0.3))
        + 0.3 * f(bl(d)[: len(t)], 200, 1800) * np.exp(-t / 0.02)
    ) * v


for i, c in enumerate(AC):
    q = i * 4
    [pose(nap(n + 12, 4 * b + 0.3), q, 0.3 + 0.13 * k, 0.05) for k, n in enumerate(c)]
    for k in range(8):
        pose(bas(c[0] - 12 + (12 if k % 4 == 3 else 0), 0.34), q + k * 0.5, 0.5, 0.27)
    for k in (0, 1.5, 2, 3):
        pose(tam(150, 0.32, 1), q + k, 0.45, 0.30)
    for k in (1, 3, 3.5):
        pose(tam(300, 0.16, 1), q + k, 0.6, 0.15)
    for k in range(16):
        if k % 4 or i % 2:
            pose(mar(c[(k * 3) % 4] + 12 + (12 if k % 5 == 0 else 0), 0.4), q + k * 0.25, 0.3 + 0.03 * k, 0.085)
for r in (0, 32):
    for q, n, d in [
        (0, 74, 1.5),
        (1.5, 77, 0.5),
        (2, 81, 2),
        (4, 79, 1),
        (5, 77, 1),
        (6, 74, 2),
        (8, 82, 1.5),
        (9.5, 81, 0.5),
        (10, 77, 2),
        (12, 76, 1),
        (13, 77, 1),
        (14, 73, 2),
        (16, 74, 1.5),
        (17.5, 77, 0.5),
        (18, 86, 2),
        (20, 84, 1),
        (21, 81, 1),
        (22, 77, 2),
        (24, 82, 1),
        (25, 81, 1),
        (26, 79, 1),
        (27, 77, 1),
        (28, 81, 4),
    ]:
        pose(flu(n, d * b * 0.94), q + r, 0.52, 0.13)
        (pose(clo(n, 1.2), q + r, 0.62, 0.05) if r else None)
fin("musique_boss", S, L, 0.8, 0.8)
t = T(1.1)
ec("cristal", suite([(0, 1174.7, 0.5), (0.05, 1760, 0.5), (0.10, 2349, 0.5)], 1.4), 0.5)
ec(
    "enigme",
    suite(
        [
            (0, 587.3, 0.3),
            (0.13, 698.5, 0.3),
            (0.26, 880, 0.3),
            (0.39, 1174.7, 0.4),
            (0.55, 1396.9, 0.4),
            (0.72, 1760, 1.0),
            (0.72, 880, 1.0),
        ],
        2.6,
    ),
    0.6,
)
t = T(1.7)
ec(
    "pierre",
    f(bl(1.7), 60, 900) * np.sin(np.pi * t / 1.7) ** 0.5 * (0.7 + 0.3 * np.sign(np.sin(t * 60)))
    + 1.2 * np.sin(ph(70 * np.exp(-np.abs(t - 1.55) * 30) + 38)) * np.exp(-np.maximum(np.abs(t - 1.56), 0) / 0.06),
    0.7,
)
t = T(1.3)
ro = np.sin(np.pi * np.minimum(t / 1.3, 1)) ** 0.5 * np.exp(-t / 1.1)
ec(
    "rugit",
    (
        np.sign(np.sin(ph(74 + 34 * np.sin(np.pi * t / 1.3) + 9 * np.sin(t * 150)))) * 0.35
        + np.sin(ph(110 + 60 * np.sin(np.pi * t / 1.3) + 16 * np.sin(t * 97)))
        + 0.5 * f(bl(1.3), 150, 1400)
    )
    * ro,
    0.9,
)
t = T(0.25)
ec("matelas", f(bl(0.25), 90, 700) * env(t, 0.004, 0.05) + np.sin(ph(130 * np.exp(-t * 8) + 50)) * env(t, 0.004, 0.05), 0.75)
t = T(0.3)
ec(
    "carnet",
    f(bl(0.3), 900, 6000) * np.sin(np.pi * t / 0.3) ** 2 * (1 + 0.5 * np.sin(t * 90))
    + 0.6 * f(bl(0.3), 100, 500) * env(np.maximum(t - 0.2, 0), 0.002, 0.02) * (t > 0.2),
    0.5,
)
t = T(3.2)
ec(
    "eveil",
    (
        np.sin(ph(58 + 22 * np.sin(np.pi * t / 3.2)))
        + 0.6 * np.sin(ph(87 + 33 * np.sin(np.pi * t / 3.2)))
        + 0.35 * np.sin(ph(174 + 60 * np.sin(np.pi * t / 3.2) + 3 * np.sin(t * 30)))
        + 0.15 * f(bl(3.2), 80, 500)
    )
    * np.sin(np.pi * t / 3.2) ** 0.8,
    0.9,
)
