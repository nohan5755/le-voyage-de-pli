"""Les yeux des îles : paupières lisses, plis, trait de cils et cils courbes, en vraie géométrie.
Repère : le centre de l'œil est l'origine, l'œil (rayon 3) regarde vers +x. En jeu, la paupière tourne d'un bloc autour de y pour s'ouvrir.
"""

import numpy as np
from sdf import mailler

RIM = (
    lambda a: -22 + 15 * np.abs(a / 86) ** 2.2 - 3 * np.sin(np.radians(a))
)  # latitude (degrés) du bord de la paupière selon la longitude : un sourire endormi


def _sph(a, b, r):
    a, b = np.radians(a), np.radians(b)
    return np.stack([r * np.cos(b) * np.cos(a), r * np.cos(b) * np.sin(a), r * np.sin(b)], -1)


def _nappe(p, A, B, R, col):
    """bande de coquille : A, B, R tableaux (rangs, colonnes)"""
    n, m = A.shape
    p.ajout(
        _sph(A, B, R).reshape(-1, 3),
        [(j * m + i, j * m + i + 1, (j + 1) * m + i + 1, (j + 1) * m + i) for j in range(n - 1) for i in range(m - 1)],
        col,
    )


def _tube(p, C, r, col, k=8):
    """tube de rayon variable le long des points C"""
    C = np.asarray(C, float)
    T = np.gradient(C, axis=0)
    T /= np.linalg.norm(T, axis=1)[:, None] + 1e-9
    H = np.where(np.abs(T[:, 2:]) > 0.9, np.array([[1.0, 0, 0]]), np.array([[0, 0, 1.0]]))
    X = np.cross(T, H)
    X /= np.linalg.norm(X, axis=1)[:, None]
    Y = np.cross(T, X)
    a = np.arange(k) * 2 * np.pi / k
    P = (
        C[:, None]
        + (X[:, None] * np.cos(a)[None, :, None] + Y[:, None] * np.sin(a)[None, :, None]) * np.asarray(r)[:, None, None]
    )
    n = len(C)
    p.ajout(
        P.reshape(-1, 3),
        [
            (j * k + i, j * k + (i + 1) % k, (j + 1) * k + (i + 1) % k, (j + 1) * k + i)[::-1]
            for j in range(n - 1)
            for i in range(k)
        ]
        + [tuple(range(k)), tuple((n - 1) * k + i for i in range(k))[::-1]],
        col,
    )


def paupiere(Piece, nom, haut, pli, bas, cil, fard):
    """haut, bas : couleurs des deux paupières ; pli : le creux ; fard : la bande au ras des cils"""
    p = Piece(nom)
    a = np.linspace(-104, 104, 105)

    # paupière du haut : t=0 au bord, t=1 au sommet ; elle bombe sur l'œil et se creuse à chaque pli
    def rayon(t, a):
        r = 3.44 + 0.16 * np.exp(-(((t - 0.13) / 0.10) ** 2)) + 0.05 * np.exp(-(((t - 0.33) / 0.07) ** 2))
        for c in (0.245, 0.37):
            r = r - 0.085 * np.exp(-(((t - c) / 0.014) ** 2))
        return r

    def bande(t0, t1, n, col):
        t = np.linspace(t0, t1, n)[:, None] + 0 * a[None]
        A = a[None] + 0 * t
        b = RIM(a)[None]
        _nappe(p, A, b + (90 - b) * t, rayon(t, A), col)

    B = [
        (0, 0.085, 9, fard),
        (0.085, 0.236, 13, haut),
        (0.236, 0.254, 6, pli),
        (0.254, 0.363, 11, haut * 0.97),
        (0.363, 0.377, 5, pli),
        (0.377, 1, 30, haut * 0.94),
    ]
    for q in B:
        bande(*q)
    # le bord épais, puis la paupière du bas, un peu en retrait, avec son petit bourrelet
    e = np.linspace(0, 1, 7)[:, None] + 0 * a[None]
    A = a[None] + 0 * e
    _nappe(p, A, RIM(a)[None] - 1.2 * np.sin(np.pi * e * 0.5), 3.44 - 0.26 * e, fard * 0.86)

    def dessous(u0, u1, n, col, flip=True):
        u = np.linspace(u0, u1, n)[:, None] + 0 * a[None]
        A = a[None] + 0 * u
        b = RIM(a)[None] - 0.4
        R = (
            3.30
            + 0.10 * np.exp(-(((u - 0.10) / 0.05) ** 2))
            - 0.06 * np.exp(-(((u - 0.20) / 0.012) ** 2))
            - 0.06 * np.exp(-(((u - 0.33) / 0.012) ** 2))
        )
        _nappe(p, A[::-1], (b + (-90 - b) * u)[::-1], R[::-1], col)

    for q in (
        (0, 0.03, 4, pli),
        (0.03, 0.19, 14, bas),
        (0.19, 0.21, 5, pli),
        (0.21, 0.32, 9, bas * 0.97),
        (0.32, 0.34, 5, pli),
        (0.34, 1, 20, bas * 0.93),
    ):
        dessous(*q)
    # le trait de cils suit le bord, plus épais au milieu
    s = np.linspace(-84, 84, 85)
    _tube(p, _sph(s, RIM(s) - 0.5, 3.47), 0.004 + 0.105 * np.clip(np.cos(np.radians(s * 1.06)), 0, 1) ** 0.6, cil, 10)
    # treize cils en éventail : ils partent vers l'avant, retombent, puis remontent du bout
    for i in range(13):
        q = (i - 6) / 6
        s = q * 66
        l = 0.62 + 0.30 * abs(q) + 0.10 * (i % 2)
        D = _sph(s, RIM(s) - 0.7, 3.40)
        n = D / np.linalg.norm(D)
        t = np.linspace(0, 1, 12)[:, None]
        late = np.array([0, np.sign(q) * abs(q) ** 1.3 * 0.75, 0])
        C = D + n * l * 0.80 * t + late * l * t + np.array([0, 0, 1.0]) * l * (-0.95 * t + 0.62 * t**2.4)
        _tube(p, C, (0.075 + 0.02 * (1 - abs(q))) * (1 - t[:, 0] ** 1.5) + 0.006, cil, 8)
    p.fin(50)


def orbite(p, tete, O, peau, col, ombre, mat=None):
    """peau fine autour de l'œil et bourrelets de l'orbite, posés sur la tête p ; mat : la matière de cette peau"""
    f = lambda q: tete(q) - 0.035
    P, F = mailler(f, O + np.array([-4.5, -6.2, -6.2]), O + np.array([4.5, 6.2, 6.2]), 0.15)
    from sdf import grad

    for _ in range(3):
        P = P - np.clip(f(P), -0.2, 0.2)[:, None] * grad(f, P, 0.05)
    F = np.asarray(F)
    c = P[F].mean(1) - O
    F = F[(np.linalg.norm(c, axis=1) < 6.0) & (c[:, 0] > -3.0)]
    u, i = np.unique(F, return_inverse=True)
    p.ajout(P[u], [tuple(q) for q in i.reshape(-1, F.shape[1])], peau(P[u]), 0.0, mat)
    for r, x, e, a0, a1, cc in (
        (3.74, 0.55, 0.17, 0, 360, col),
        (4.45, 0.62, 0.075, 32, 148, ombre),
        (4.40, 0.58, 0.07, 210, 330, ombre),
        (4.95, 0.35, 0.055, 232, 308, ombre),
    ):
        a = np.radians(np.linspace(a0, a1, 72))
        y, z = r * np.cos(a), r * np.sin(a)
        C = np.stack([np.full(72, 5.0), y, z], 1) + O
        for _ in range(40):
            C[:, 0] -= np.clip(tete(C), -0.4, 0.4)
        w = np.sin(np.linspace(0, np.pi, 72)) ** 0.5 if a1 - a0 < 360 else np.ones(72)
        _tube(p, C, 0.02 + e * w, cc, 10)
