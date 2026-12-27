"""La grande île : formes du terrain (repère Blender, y vers le nord). Rien n'est exporté ici."""

from sdf import *
from chemins import Reseau

T = np.random.default_rng(7).random((64, 64))
CX, CY = 0.0, 25.0


def bruit(x, y, e):
    x = x / e + 100
    y = y / e + 100
    i = np.floor(x).astype(int)
    j = np.floor(y).astype(int)
    u = x - i
    v = y - j
    u = u * u * (3 - 2 * u)
    v = v * v * (3 - 2 * v)
    g = lambda a, b: T[a % 64, b % 64]
    return ((g(i, j) * (1 - u) + g(i + 1, j) * u) * (1 - v) + (g(i, j + 1) * (1 - u) + g(i + 1, j + 1) * u) * v) * 2 - 1


ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
R3 = np.random.default_rng(5).random((32, 32, 32, 7))


def roche(x, y, z, e=3.0, amp=1.0):
    """blocs de roche : cellules irrégulières, chacune avancée et inclinée au hasard, arêtes un peu usées"""
    q = np.stack([x / e, y / e, z / (e * 1.35)], -1)
    b = np.floor(q - 0.5).astype(int)
    S = 0
    W = 0
    for i in (0, 1):
        for j in (0, 1):
            for k in (0, 1):
                c = b + np.array([i, j, k])
                r = R3[c[..., 0] % 32, c[..., 1] % 32, c[..., 2] % 32]
                d = q - (c + 0.5 + (r[..., :3] - 0.5) * 0.75)
                w = np.exp(-13.0 * (d * d).sum(-1))
                S = S + w * (r[..., 3] * 1.1 - 0.55 + (d * (r[..., 4:] - 0.5)).sum(-1) * 1.1)
                W = W + w
    return amp * S / (W + 1e-12)


# les tout premiers chemins : ils ne servent plus qu'aux semis d'origine, pour qu'aucun arbre ne bouge. Les vrais sont dans traces.json
CHEMINS_SEMIS = [
    [(0, -38), (0, -30), (1, -24), (-1, -14), (1, -5), (0, 2)],
    [(0, 2), (-3, 9), (0.5, 15), (2, 28), (5, 44), (5, 66)],
    [(0, 2), (-9, 0), (-15, -3), (-28, 3), (-35, 14), (-36, 24), (-38, 32)],
    [(0, 2), (7, 1), (15, -2), (24, -7.8), (34, -8.5), (56, -10)],
    [(0, 2), (8, 5), (14, 14), (20, 20), (25, 25)],
    [(0, -8), (9, -11), (17, -17)],
    [(5, 44), (24, 54), (46, 68), (64, 82)],
    [(-28, 3), (-44, 1), (-60, 0), (-76, -2), (-89, 5)],
]


def dbrise(x, y, C, u=0.35):
    """distance à des lignes brisées"""
    d = np.full(np.shape(x), 99.0)
    for c in C:
        for a, b in zip(c, c[1:]):
            a = np.array(a, float)
            b = np.array(b, float)
            ab = b - a
            h = np.clip(((x - a[0]) * ab[0] + (y - a[1]) * ab[1]) / (ab @ ab), 0, 1)
            d = np.minimum(d, np.hypot(x - a[0] - h * ab[0], y - a[1] - h * ab[1]))
    return d + u * bruit(x, y, 2.2)


_A = np.radians([-180, -150, -125, -90, -60, -35, -15, 5, 25, 45, 70, 95, 125, 155, 180])
_R = np.array([95, 88, 79, 67, 76, 96, 104, 99, 92, 93, 101, 103, 101, 99, 95.0])


def rive(x, y):
    a = np.arctan2(y - CY, x - CX)
    i = np.clip(np.searchsorted(_A, a) - 1, 0, len(_A) - 2)
    t = (a - _A[i]) / (_A[i + 1] - _A[i])
    p = lambda k: _R[k % (len(_R) - 1)] if np.isscalar(k) else _R[np.mod(k, len(_R) - 1)]
    p0, p1, p2, p3 = p(i - 1), p(i), p(i + 1), p(i + 2)
    r = 0.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t**3)
    return r + 1.8 * np.sin(a * 9) + 1.2 * np.sin(a * 17 + 1)


def bord(x, y):
    return rive(x, y) - np.hypot(x - CX, y - CY)  # distance au bord, positive à l'intérieur


lit = lambda x: 3 + 1.6 * np.sin(x * 0.17)  # le milieu de la rivière


def etang(x, y, fondu=3.2):
    """distance à l'eau : l'étang, puis la rivière qui s'évase, traverse la plage et s'ouvre en estuaire dans le lagon
    (fondu 0 : l'ancien tracé, gardé pour les semis d'origine)"""
    d = np.hypot((x - 21) * 1.0, (y - 3) * 1.15) - 6.2 + 0.5 * bruit(x, y, 3)
    if not fondu:
        return np.minimum(d, np.maximum(np.maximum(np.abs(y - lit(x)) - 1.35, 24 - x), x - 60))
    larg = 1.35 + 0.25 * np.sin(x * 0.55) * ss(28, 34, x) + 1.1 * ss(50, 58, x) + 3.4 * ss(58, 70, x)
    r = np.maximum(np.maximum(np.abs(y - lit(x)) - larg + 0.22 * bruit(x, y, 2.4), 24 - x), x - 74)
    return smin(d, r, fondu)


def niveau(x, y):
    """hauteur de l'eau : l'étang est plus haut que le lagon, la rivière descend entre les deux par deux petits ressauts"""
    return -0.42 - 0.17 * ss(47.6, 48.8, x) - 0.24 * ss(53.6, 55.0, x) - 0.20 * ss(56, 64, x) - 0.62 * ss(63, 70, x)


LAG = (77, -9, 16.0, 21.0)


def lagon(x, y):
    q = np.hypot((x - LAG[0]) / LAG[2], (y - LAG[1]) / LAG[3])
    return (q - 1) * 17 + 1.2 * bruit(x, y, 8)


def deversoir(x, y):
    return np.maximum(np.abs(y + 14) - 3.2, 70 - x)


MOULIN = (-64, 32)
CAP = (27, 26)
COL = (5, 92)


def collines(x, y):
    """le relief doux, avant les chemins et l'eau"""
    vil = np.hypot(x - 1, y - 2)
    h = 0.35 * bruit(x, y, 9) + 0.12 * bruit(x, y, 3) + 1.5 * bruit(x + 40, y, 30) * ss(24, 46, vil)
    h = h * ss(5, 12, vil)
    f = np.hypot(x + 48, y - 6)
    return h + 0.9 * bruit(x, y, 11) * (1 - ss(26, 38, f))


def longe(R, h, x, y):
    """le sol épouse le chemin : plat en travers, il monte et descend avec le relief, un peu creusé par les pas"""
    e = R.ecart(x, y, 0)
    k = ss(0.1, 3.2, e)
    return R.lire(R.H, x, y, 0.0) * (1 - k) + h * k - 0.09 * (1 - ss(-0.55, 0.25, e))


RESEAU = Reseau("edredon", (-104, -56), (108, 132), bruit).profil(lambda x, y: 0.62 * collines(x, y))


def dchemin(x, y, u=1.0):
    """écart au chemin, compté comme avant depuis son milieu : le bord est à 1,05"""
    return RESEAU.ecart(x, y, u) + 1.05


def haut(x, y):
    """le relief doux, sans les falaises"""
    h = longe(RESEAU, collines(x, y), x, y)
    h = h - 0.9 * (1 - ss(7.5, 10.5, np.hypot(x - 21, y + 21)))
    # la plage descend en pente douce vers le lagon, un cordon de sable le ferme côté large
    l = lagon(x, y)
    plage = smin(-1.45 + 0.125 * np.maximum(l + 6, 0) - 0.55 * ss(-6, -14, l), -0.06 + 0.012 * l, 0.5)
    p = ss(1.5, 17, l)
    h = plage * (1 - p) + h * p  # une seule pente, du pré jusqu'au fond : sans raccord, donc sans marche
    v = deversoir(x, y)
    est = ss(84, 92, x) * ss(26, 14, np.abs(y + 9)) * ss(0.4, 7.0, np.abs(y + 14) - 3.2)
    h = h + est * (1.0 + 0.4 * bruit(x, y, 5)) * ss(-2, 5, l)
    h = h * (1 - (ss(1.6, -0.6, v) * ss(76, 84, x))) + (-1.75) * ss(1.6, -0.6, v) * ss(76, 84, x)
    # l'étang et le lit de la rivière ; elle entaille la plage et s'efface sous le lagon
    e = etang(x, y)
    k = ss(66, 54, x)
    h = h * (1 - (1 - ss(0, 2.0, e)) * 0.8 * k) - 1.35 * (1 - ss(-2.0, 0.9, e)) * k
    fond = niveau(np.minimum(x, 64.0), y) - 0.85 + 1.02 * ss(-1.7, 0.7, e)
    q = ss(50, 56, x) * ss(75, 67, x) * (1 - ss(0.5, 2.6, e))
    return h * (1 - q) + np.minimum(h, fond) * q


def lisse(P, n=3):
    """adoucit une ligne brisée"""
    P = np.array(P, float)
    for _ in range(n):
        A, B = P[:-1], P[1:]
        P = np.concatenate([P[:1], np.stack([A * 0.75 + B * 0.25, A * 0.25 + B * 0.75], 1).reshape(-1, P.shape[1]), P[-1:]])
    return P


def sentier(x, y, M, marge=13.0):
    """(écart au milieu du sentier, hauteur du sentier) ; M : points (x, y, hauteur)"""
    d = np.full(np.shape(x), 99.0)
    h = np.zeros(np.shape(x))
    a, b = M.min(0) - marge, M.max(0) + marge
    k = (x > a[0]) & (x < b[0]) & (y > a[1]) & (y < b[1])
    X, Y = x[k], y[k]
    D = np.full(X.shape, 99.0)
    H = np.zeros(X.shape)
    for a, b in zip(M, M[1:]):
        u = b[:2] - a[:2]
        t = np.clip(((X - a[0]) * u[0] + (Y - a[1]) * u[1]) / (u @ u), 0, 1)
        e = np.hypot(X - a[0] - t * u[0], Y - a[1] - t * u[1])
        m = e < D
        D = np.where(m, e, D)
        H = np.where(m, a[2] + t * (b[2] - a[2]), H)
    d[k] = D
    h[k] = H
    return d, h


def creuse(m, x, y, z, M, r=2.5, talus=1.25):
    """le sentier M entaille la butte m d'un côté et pose un talus d'herbe de l'autre"""
    d, hp = sentier(x, y, M)
    d = d + 0.35 * bruit(x, y + 3, 3.0)
    m = smax(m, -smax((d - r - 0.75 * np.maximum(z - hp, 0)) * 0.75, (hp - z) * 0.8, 0.5), 0.6)
    return smin(m, smax((z - hp) * 0.8, (d - r - talus * np.clip(hp - z, 0, 11)) * 0.6, 0.7), 0.8)


# le sentier du moulin quitte le chemin de la forêt, contourne la butte par le sud, prend la première terrasse et débouche au sommet
SENTIER_MOULIN = lisse(
    [
        (-33.6, 10.5, 0.0),
        (-36.4, 14.8, 0.1),
        (-40.6, 17.8, 0.7),
        (-47.0, 18.6, 2.1),
        (-54.0, 17.6, 3.7),
        (-61.0, 17.8, 5.2),
        (-66.2, 19.6, 6.7),
        (-68.6, 23.0, 8.2),
        (-67.4, 26.6, 9.25),
        (-64.8, 29.0, 9.42),
    ]
)
# celui du promontoire monte en épousant la pente
SENTIER_CAP = lisse(
    [(12.6, 12.6, 0.0), (15.4, 15.0, 0.35), (18.4, 17.6, 1.7), (21.2, 20.2, 3.6), (23.4, 22.6, 4.9), (25.4, 24.6, 5.2)]
)


def rampe(x, y, c, ang, r0, r1, h):
    """couloir en pente : (écart latéral, hauteur du sol, position)"""
    a = np.radians(ang)
    u = (x - c[0]) * np.cos(a) + (y - c[1]) * np.sin(a)
    v = -(x - c[0]) * np.sin(a) + (y - c[1]) * np.cos(a)
    return v, np.clip((r0 - u) / (r0 - r1), 0, 1) * h, u


def plateau(x, y, z, c, R, h, seed=0):
    dx, dy = x - c[0], y - c[1]
    r = np.hypot(dx, dy)
    a = np.arctan2(dy, dx)
    RR = R * (1 + 0.07 * np.sin(a * 3 + seed) + 0.045 * np.sin(a * 5 + 2 * seed))
    mur = (r - RR + roche(x + seed * 7, y, z, 2.6, 0.95) + 0.10 * z - 0.25 * ss(h - 1.3, h - 0.2, z)) * 0.8
    return smax(mur, (z - h - 0.10 * bruit(x, y, 4)) * 0.8, 0.35)


def colline(x, y, z):
    dx, dy = x - COL[0], y - COL[1]
    q = np.sqrt((dx / 44) ** 2 + (dy / 41) ** 2 + ((z + 34) / 50) ** 2)
    d = (q - 1) * 45
    r = np.hypot(dx, dy * 1.07) / 5.0
    a = np.arctan2(dy, dx)
    n = np.maximum(np.floor(r), 0)
    n2 = np.maximum(np.round(6.283 * (r + 0.5) * 0.72), 5)
    t = r + 0.42 * np.abs(np.sin(a * n2 * 0.5 + n * 1.571))
    f = t - np.floor(t)
    rang = np.floor(t)
    return d - (0.95 * (1 - f) * ss(0, 0.10, f) - 0.2) * ss(0.9, 1.6, r) * (rang < 8)


def grotte(x, y, z):
    f = cone((-40, 84, 2.4), (-13, 91, 2.6), 2.5, 3.6)
    p = np.stack([x, y, z], -1)
    return smax(f(p) + 0.4 * roche(x, y, z, 1.8, 1.0), 0.9 + 0.02 * (x + 30) - z, 0.3)


def ile(p):
    x, y, z = p[..., 0], p[..., 1], p[..., 2]
    r = np.hypot(x - CX, y - CY)
    R = rive(x, y)
    q = np.clip(r / R, 0, 1.4)
    s = (z - haut(x, y)) * 0.78
    # le moulin sur ses deux terrasses, le promontoire, et leurs sentiers
    s = smin(
        s,
        creuse(
            np.minimum(plateau(x, y, z, MOULIN, 16.5, 4.4, 1), plateau(x, y, z, MOULIN, 10.2, 9.4, 2)), x, y, z, SENTIER_MOULIN
        ),
        0.7,
    )
    s = smin(s, creuse(plateau(x, y, z, CAP, 9.2, 5.2, 3), x, y, z, SENTIER_CAP, 2.2, 1.1), 0.7)
    h = colline(x, y, z) * 0.8
    cut = smax(
        np.abs(x - 5) - 8.2 + roche(x, y, z, 2.4, 0.8),
        smax(y - 70 + roche(x + 9, y, z, 2.4, 0.6) * ss(2.5, 5, np.abs(x - 5)), 0.35 - z, 0.2),
        0.5,
    )
    h = smax(h, -cut * 0.8, 0.4)
    h = smax(h, -grotte(x, y, z) * 0.8, 0.35)
    s = smin(s, h, 1.6)
    bas = -4.5 - 27 * np.clip(1 - q**1.7, 0, 1) - 3.6 * np.abs(bruit(x, y, 8)) - 1.8 * np.abs(bruit(x + 9, y, 3.2))
    c = (
        r - R + (roche(x, y, z, 4.2, 2.0) + 0.16 * np.clip(-z, 0, 14) - 0.7 * ss(-1.6, -0.3, z)) * ss(0.6, -1.2, z - haut(x, y))
    ) * 0.78
    return smax(smax(s, c, 0.9), (bas - z) * 0.55, 2.0)


def galet(cx, cy, cz, R0, H, k=1.0):
    def f(p):
        x, y, z = p[..., 0] - cx, p[..., 1] - cy, p[..., 2] - cz
        r = np.hypot(x, y)
        a = np.arctan2(y, x)
        R = R0 * (1 + 0.10 * np.sin(a * 3 + cx) + 0.06 * np.sin(a * 5))
        q = np.clip(r / R, 0, 1.4)
        am = min(1.5, R0 * 0.16)
        return smax(
            smax(
                (z - 0.12 * bruit(x + cx, y, 2.5) * k - 0.5 * (k > 1) * bruit(x + cx, y + cy, 6.0)) * 0.8,
                (r - R + roche(x + cx, y + cy, z, max(1.2, min(3.0, R0 * 0.3)), am) * ss(0.2, -0.8, z) + 0.2 * np.clip(-z, 0, 9))
                * 0.78,
                min(0.7, R0 * 0.12),
            ),
            ((-0.8 - H * np.clip(1 - q**1.6, 0, 1) - 0.7 * np.abs(bruit(x, y + cy, 1.6))) - z) * 0.55,
            1.0,
        )

    return f


# x, y, z, rayon, épaisseur
PUCE = (130, -3, 5.0, 13.0, 13)
OSCAR = (124, -50, 11.0, 11.5, 12)
PHARE = (90, 106, 13.0, 15.0, 17)
PETITS = [
    (45, 43, 8.5, 4.6, 6),
    (106, 16, 8.0, 3.2, 5),
    (143, -28, 10.0, 3.4, 5),
    (76, 97, 6.5, 3.0, 5),
    (-52, -52, 3.0, 5.0, 7),
    (-104, 72, 6.0, 5.2, 7),
    (112, 72, 17.0, 4.0, 6),
]


def surface_eau(f, lo, hi, m=0.9, pas=0.5):
    """la nappe d'eau, découpée sur le vrai contour du bassin : là où f(x,y)<m, un peu sous la berge"""
    nx, ny = [int(np.ceil((hi[i] - lo[i]) / pas)) + 1 for i in (0, 1)]
    X, Y = np.meshgrid(lo[0] + np.arange(nx) * pas, lo[1] + np.arange(ny) * pas, indexing="ij")
    X = np.minimum(X, hi[0])
    W = f(X, Y) - m
    S = []
    I = []
    K = {}

    def som(p):
        k = (round(p[0], 3), round(p[1], 3))
        if k not in K:
            K[k] = len(S)
            S.append([k[0], round(-k[1], 3)])
        return K[k]

    for i in range(nx - 1):
        for j in range(ny - 1):
            for T in (((i, j), (i + 1, j), (i + 1, j + 1)), ((i, j), (i + 1, j + 1), (i, j + 1))):
                P = [(float(X[t]), float(Y[t]), float(W[t])) for t in T]
                R = []
                for a, b in zip(P, P[1:] + P[:1]):
                    if a[2] < 0:
                        R.append(a[:2])
                    if (a[2] < 0) != (b[2] < 0):
                        t = a[2] / (a[2] - b[2])
                        R.append((a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1])))
                for q in range(1, len(R) - 1):
                    t = [som(R[0]), som(R[q]), som(R[q + 1])]
                    if len(set(t)) == 3:
                        I += t
    return {"v": S, "i": I}
