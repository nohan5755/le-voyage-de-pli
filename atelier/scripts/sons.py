"""Tous les sons de la scène, synthétisés ici (aucun fichier extérieur)"""

import sys

exec(open(sys.path[0] + "/outils_sons.py").read())  # partagé tel quel, avec ses variables

t = T(0.09)
ec("pas", f(bl(0.09), 180, 900) * env(t, 0.002, 0.018) + 0.5 * np.sin(ph(130 * np.exp(-t * 20))) * env(t, 0.002, 0.02), 0.6)
t = T(0.22)
ec(
    "saut",
    np.sin(ph(330 + 620 * (t / 0.22) ** 0.7)) * env(t, 0.006, 0.07) + 0.25 * f(bl(0.22), 900, 4000) * env(t, 0.02, 0.05),
    0.6,
)
t = T(0.2)
ec(
    "reception",
    np.sin(ph(150 * np.exp(-t * 14) + 45)) * env(t, 0.002, 0.05) + 0.6 * f(bl(0.2), 150, 1200) * env(t, 0.002, 0.03),
    0.7,
)


ec("souffle", souffle(0.30, 500, 1700))
ec("coup", souffle(0.26, 700, 3200) + 0.25 * souffle(0.26, 200, 500), 0.75)
ec("lance", np.concatenate([souffle(0.24, 600, 3800), np.zeros(400)]), 0.7)
ec("voile", f(bl(0.30), 120, 1400) * env(T(0.30), 0.012, 0.07) + 0.8 * souffle(0.30, 300, 900), 0.75)
t = T(0.35)
ec(
    "accroche",
    sum(
        a * np.sin(ph(np.full_like(t, h))) * np.exp(-t / d)
        for h, a, d in ((1180, 1, 0.10), (1770, 0.6, 0.07), (2950, 0.35, 0.05))
    )
    + 0.4 * bl(0.35) * np.exp(-t / 0.004),
    0.6,
)
t = T(0.12)
ec("vide", np.sin(ph(220 - 300 * t)) * env(t, 0.004, 0.03), 0.5)
t = T(0.24)
ec(
    "touche",
    f(bl(0.24), 200, 2600) * env(t, 0.001, 0.03) + np.sin(ph(260 * np.exp(-t * 16) + 60)) * env(t, 0.001, 0.05) * 1.3,
    0.85,
)
t = T(0.5)
ec(
    "pouf",
    f(bl(0.5), 200, 2200) * env(t, 0.006, 0.09)
    + 0.6 * np.sin(ph(420 * np.exp(-t * 7) + 140)) * env(t, 0.004, 0.09)
    + 0.25
    * sum(
        np.sin(ph(np.full_like(t, h))) * env(np.maximum(t - 0.06 * i, 0), 0.004, 0.10) * (t > 0.06 * i)
        for i, h in enumerate((880, 1175, 1568))
    ),
    0.8,
)
t = T(0.32)
ec(
    "grogne",
    (
        np.sign(np.sin(ph(120 + 70 * np.sin(np.pi * t / 0.32) + 12 * np.sin(t * 190)))) * 0.4
        + np.sin(ph(170 + 90 * np.sin(np.pi * t / 0.32)))
    )
    * np.sin(np.pi * t / 0.32) ** 0.6,
    0.55,
)
t = T(0.34)
ec(
    "aie",
    np.sin(ph(760 - 900 * t + 40 * np.sin(t * 80))) * env(t, 0.006, 0.09)
    + 0.3 * np.sin(ph(1520 - 1800 * t)) * env(t, 0.006, 0.06),
    0.6,
)
t = T(0.6)
ec("ecrase", np.sin(ph(110 * np.exp(-t * 9) + 38)) * env(t, 0.002, 0.14) * 1.4 + f(bl(0.6), 60, 1500) * env(t, 0.002, 0.07), 0.95)
t = T(0.45)
ec("rebond", np.sin(ph(170 + 520 * (1 - np.exp(-t * 7)) + 38 * np.sin(t * 68) * np.exp(-t * 6))) * env(t, 0.004, 0.13), 0.75)


ec("timbre", suite([(0, 1318.5, 0.12), (0.07, 1975.5, 0.22)], 0.6), 0.5)
ec("lettre", suite([(0, 784, 0.2), (0.09, 987.8, 0.2), (0.18, 1174.7, 0.2), (0.29, 1568, 0.5)], 1.4), 0.6)
ec("valide", suite([(0, 880, 0.15), (0.08, 1318.5, 0.3)], 0.8), 0.5)
ec(
    "fanfare",
    suite(
        [
            (0, 523.3, 0.2),
            (0.12, 659.3, 0.2),
            (0.24, 784, 0.2),
            (0.36, 1046.5, 0.4),
            (0.56, 880, 0.25),
            (0.70, 1046.5, 0.8),
            (0.70, 659.3, 0.8),
            (0.70, 784, 0.8),
        ],
        2.4,
    ),
    0.7,
)
t = T(0.16)
ec("page", f(bl(0.16), 1800, 7000) * np.sin(np.pi * t / 0.16) ** 2, 0.4)
t = T(0.10)
ec(
    "voix",
    (
        np.sin(ph(300 + 50 * np.sin(np.pi * t / 0.1)))
        + 0.5 * np.sin(ph(620 + 80 * np.sin(np.pi * t / 0.1)))
        + 0.25 * np.sin(ph(np.full_like(t, 1250)))
    )
    * np.sin(np.pi * t / 0.10) ** 0.7,
    0.5,
)
t = T(3.0)
ec("seisme", (f(bl(3.0), 25, 110) + 0.7 * np.sin(ph(42 + 7 * np.sin(t * 3.2)))) * np.sin(np.pi * t / 3) ** 0.8, 0.95)
x = f(bl(5), 200, 1100)
x *= 1 + 0.3 * np.sin(2 * np.pi * T(5) * 0.4)
ec("vent_plane", boucle(x, R // 2), 0.55)
d = 24
t = T(d)
x = f(bl(d), 150, 700) * (0.55 + 0.45 * np.sin(2 * np.pi * t / 8)) * 0.16


def oiseau(q, b, n):
    for i in range(n):
        s = int((q + i * 0.13) * R)
        u = T(0.09)
        y = np.sin(ph(b + 500 * np.sin(np.pi * u / 0.09 * (1 + i % 2)))) * np.sin(np.pi * u / 0.09) * 0.05
        if s + len(y) < len(x):
            x[s : s + len(y)] += y


for q in np.arange(1, 22, 1.9):
    oiseau(q + g.uniform(0, 1), g.uniform(2300, 3900), g.integers(2, 6))
ec("ambiance", boucle(x, R), 0.6)
exec(open(sys.path[0] + "/outils_musique.py").read())  # partagé tel quel, avec ses variables
AC = (
    [(55, 59, 62, 66), (52, 55, 59, 62), (48, 55, 60, 64), (50, 57, 60, 66)] * 2
    + [(48, 55, 59, 64), (50, 57, 60, 64), (47, 54, 59, 62), (52, 55, 59, 64)]
    + [(48, 55, 60, 64), (50, 57, 62, 66), (55, 59, 62, 67), (55, 59, 62, 67)]
)
for i, a in enumerate(AC):
    q = i * 4
    [pose(nap(n + 12, 4 * b + 0.6), q, 0.3 + 0.13 * k, 0.045) for k, n in enumerate(a)]
    pose(bas(a[0] - 12), q, 0.5, 0.30)
    pose(bas(a[0] - 12), q + 2.5, 0.5, 0.2)
    for k, j in enumerate((0, 2, 1, 3, 2, 1, 3, 2)):
        pose(mar(a[j] + 12 + (12 if k in (3, 6) else 0)), q + k * 0.5, 0.32 + 0.05 * k, 0.13 * (1.15 if k % 2 == 0 else 0.8))
    for k in range(8):
        u = T(0.05)
        pose(
            f(g.normal(size=len(u)), 5000) * np.exp(-u / 0.012),
            q + k * 0.5 + (0.06 if k % 2 else 0),
            0.62,
            0.035 if k % 2 else 0.02,
        )
ME = [
    (0, 74, 1),
    (1, 79, 0.5),
    (1.5, 78, 0.5),
    (2, 74, 1.5),
    (4, 71, 1),
    (5, 74, 0.5),
    (5.5, 76, 0.5),
    (6, 74, 1.7),
    (8, 72, 1),
    (9, 76, 0.5),
    (9.5, 79, 0.5),
    (10, 76, 1),
    (11, 74, 1),
    (12, 72, 0.5),
    (12.5, 74, 0.5),
    (13, 69, 2.4),
]
for r in (0, 16):
    for q, n, d in ME:
        pose(flu(n, d * b * 0.96), q + r, 0.58, 0.115) if r == 0 or q < 12 else None
for q, n, d in [
    (28, 74, 1),
    (29, 78, 1),
    (30, 81, 1.8),
    (32, 83, 1.5),
    (33.5, 81, 0.5),
    (34, 79, 2),
    (36, 81, 1.5),
    (37.5, 79, 0.5),
    (38, 76, 2),
    (40, 78, 1),
    (41, 79, 1),
    (42, 74, 2),
    (44, 76, 1),
    (45, 74, 1),
    (46, 71, 2),
    (48, 72, 1),
    (49, 74, 1),
    (50, 76, 1),
    (51, 79, 1),
    (52, 78, 1.5),
    (53.5, 81, 0.5),
    (54, 74, 2),
    (56, 79, 3),
]:
    pose(flu(n, d * b * 0.96), q, 0.55, 0.115)
E = S.copy()
for k, (d, a) in enumerate(((0.031, 0.22), (0.047, 0.2), (0.071, 0.17), (0.103, 0.14), (0.151, 0.11), (0.223, 0.08))):
    z = int(d * R)
    E[k % 2, z:] += S[(k + 1) % 2, :-z] * a
E[:, : R * 4] += E[:, L : L + R * 4]
ec("musique", E[:, :L], 0.8)
