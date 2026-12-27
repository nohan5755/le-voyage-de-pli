"""Commun aux deux temples : réglages et formes de pierre"""

import json

exec(open(D + "/outils_decor.py").read())  # partagé tel quel, avec ses variables
Piece.dur = False  # au temple, on marche sur tout
PC = hx("f3e4c8")
PO = hx("d9c0a6")
OR2 = hx("ffc53d")
OS = hx("ffeedd")
CORAL = hx("f0968a")
VIO = hx("8f7fc0")
MOU = hx("8fc45e")
TURQ = hx("3fb8b4")
SOLS = []


def dalle(p, x, y, z, lx, ly, t=2.0, rond=False, motif=True):
    """plateau de grandes dalles posé sur un rocher qui flotte"""
    SOLS.append([x, z, -y, lx, ly, int(rond)])
    nx = max(1, round(2 * lx / t))
    ny = max(1, round(2 * ly / t))
    for i in range(nx):
        for j in range(ny):
            a = x - lx + (i + 0.5) * 2 * lx / nx
            b = y - ly + (j + 0.5) * 2 * ly / ny
            if rond and np.hypot((a - x) / lx, (b - y) / ly) > 0.97:
                continue
            c = PC if (i + j) % 2 else PO
            p.bloc((a, b, z - 0.30 + G.uniform(-0.012, 0.012)), (lx / nx - 0.03, ly / ny - 0.03, 0.30), c, 0.06, var=0.035)
    p.bloc((x, y, z - 0.75), (lx * (0.72 if rond else 1.03), ly * (0.72 if rond else 1.03), 0.34), PO * 0.86, 0.12)
    f = lambda q: smax(
        ellip((x, y, z - 1.0), (lx * 1.02, ly * 1.02, min(lx, ly) * 0.95))(q) * 0.8
        + 0.35 * np.sin(q[..., 0] * 1.1 + q[..., 2]) * np.sin(q[..., 1] * 1.3 - q[..., 2] * 0.7)
        + 0.22 * np.sin(q[..., 0] * 2.7) * np.sin(q[..., 2] * 2.3 + q[..., 1] * 1.9),
        q[..., 2] - z + 1.0,
        0.15,
    )
    h = min(lx, ly)
    p.forme(
        f,
        (x - lx * 1.15, y - ly * 1.15, z - h * 1.35 - 1.3),
        (x + lx * 1.15, y + ly * 1.15, z - 0.8),
        max(0.16, h * 0.055),
        lambda P: np.where(np.sin(P[:, 2:] * 2.2 + 0.8 * np.sin(P[:, :1] * 0.9)) > 0.35, hx("b9a0c8"), hx("d8b7c6")),
        2600,
    )


def fut(p, x, y, z, h, r=0.55, casse=False):
    p.bloc((x, y, z + 0.2), (r * 1.4, r * 1.4, 0.2), PO, 0.07)
    n = int(h / 0.9)
    for k in range(n):
        R = r * (1 - 0.03 * k)
        p.tour(
            (x, y, z + 0.42 + k * 0.9),
            [(R * 0.95, 0), (R, 0.05), (R, 0.80), (R * 0.95, 0.86)],
            PC if k % 2 else PC * 0.96,
            14,
            var=0.03,
        )
    if not casse:
        p.bloc((x, y, z + 0.5 + n * 0.9), (r * 1.35, r * 1.35, 0.14), PO, 0.05)
        p.bloc((x, y, z + 0.76 + n * 0.9), (r * 1.6, r * 1.6, 0.13), OR2, 0.05)


def mur(p, y, z, L, H, o):
    """mur percé d'une porte de demi-largeur o"""
    for s in (-1, 1):
        n = int((L - o) / 1.5)
        w = (L - o) / n
        for r in range(int(H / 0.85)):
            for i in range(n):
                xx = s * (o + (i + 0.5) * w)
                if r > H / 0.85 - 2 and G.random() < 0.25:
                    continue
                p.bloc((xx, y, z + 0.42 + r * 0.85), (w / 2 - 0.015, 0.45, 0.41), PC * (1 - 0.05 * (r % 2)), 0.07, var=0.06)
        fut(p, s * (o + 0.35), y - 0.15, z, H + 0.9, 0.5)
    p.bloc((0, y, z + H + 1.0), (o + 1.3, 0.62, 0.42), PO, 0.10)
    p.bloc((0, y - 0.6, z + H + 1.0), (0.62, 0.10, 0.62), OR2, 0.08)
    for s in (-1, 1):
        p.bloc((s * 0.24, y - 0.72, z + H + 1.02), (0.17, 0.03, 0.045), hx("6e4230"), 0.02, rot(0, s * 18, 0))


def seuil(p, y, z, l=1.68, e=0.62):
    """la pierre de seuil : sous la herse, le sol continue"""
    p.bloc((0, y, z - 0.29), (l, e, 0.31), PO, 0.05, var=0.03)
    SOLS.append([0, z, -y, l, e, 0])
