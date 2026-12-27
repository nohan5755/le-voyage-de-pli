"""Flanelle, l'île d'automne : formes du terrain, dans son propre repère (centre en 0, y vers Édredon). Rien n'est exporté ici."""

from ile_forme import *

_A2 = np.radians([-180, -155, -130, -105, -80, -55, -30, -5, 20, 45, 68, 90, 112, 135, 160, 180])
_R2 = np.array([72, 70, 66, 71, 74, 69, 71, 79, 77, 71, 65, 73, 66, 69, 73, 72.0])


def rive2(x, y):
    a = np.arctan2(y, x)
    i = np.clip(np.searchsorted(_A2, a) - 1, 0, len(_A2) - 2)
    t = (a - _A2[i]) / (_A2[i + 1] - _A2[i])
    p = lambda k: _R2[np.mod(k, len(_R2) - 1)]
    p0, p1, p2, p3 = p(i - 1), p(i), p(i + 1), p(i + 2)
    r = 0.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t**3)
    return r + 1.6 * np.sin(a * 8 + 2) + 1.1 * np.sin(a * 15)


def bord2(x, y):
    return rive2(x, y) - np.hypot(x, y)


# la montée du plateau : elle quitte le chemin, prend la première terrasse, la longe par le sud et débouche au sommet (x, y, hauteur)
MONTEE = lisse(
    [
        (-21.5, 23.6, 0.1),
        (-25.5, 21.6, 0.9),
        (-30.0, 17.6, 3.0),
        (-35.5, 14.6, 4.75),
        (-41.0, 14.2, 5.2),
        (-47.0, 16.0, 6.2),
        (-51.6, 20.4, 7.7),
        (-52.4, 25.4, 9.0),
        (-50.4, 28.4, 9.42),
        (-47.6, 28.4, 9.42),
    ]
)
montee = lambda x, y: sentier(x, y, MONTEE)


def collines2(x, y):
    """le relief doux, avant les chemins et l'eau : les prés de Tricotin, la butte aux citrouilles"""
    vil = np.hypot(x, y - 29)
    h = 0.35 * bruit(x + 3, y, 9) + 0.12 * bruit(x, y + 7, 3) + 1.7 * bruit(x + 40, y + 11, 26) * ss(17, 34, vil)
    h = h * ss(6, 15, vil)
    return h + 2.8 * ss(17, 8, np.hypot(x - 42, (y - 31) * 1.1)) + 1.9 * ss(15, 7, np.hypot(x - 49, (y + 36) * 1.1))


RESEAU2 = Reseau("flanelle", (-84, -84), (90, 84), bruit).profil(lambda x, y: 0.8 * collines2(x, y))


def dchemin2(x, y, u=1.0):
    return RESEAU2.ecart(x, y, u) + 1.05


def _ovale(x, y, cx, cy, a, b, t):
    """distance approchée à une ellipse tournée de t degrés"""
    c, s_ = np.cos(np.radians(t)), np.sin(np.radians(t))
    u = ((x - cx) * c + (y - cy) * s_) / a
    v = (-(x - cx) * s_ + (y - cy) * c) / b
    q = np.hypot(u, v)
    return q * (q - 1) / (np.hypot(u / a, v / b) + 1e-9)


def lac(x, y):
    """un grand bassin, une anse au nord, une autre au pied de la cascade, une petite pointe d'herbe ; la rivière s'évase en sortant"""
    d = smin(_ovale(x, y, 23.0, 3.8, 8.3, 6.0, -14.0), _ovale(x, y, 19.4, 8.6, 4.2, 3.6, 30.0), 4.5)
    d = smin(d, _ovale(x, y, 26.0, -1.6, 5.4, 4.1, -12.0), 4.0)
    d = smax(d, -_ovale(x, y, 26.4, 12.2, 3.4, 2.6, 20.0), 3.2)
    d = d + 0.30 * np.sin(x * 0.62 + 1.1 * np.sin(y * 0.37) + 0.6) * np.sin(y * 0.55 + 0.8)
    larg = 1.25 + 0.22 * np.sin(x * 0.42 + 1.0) + 2.1 * ss(41, 31, x)
    r = np.maximum(np.maximum(np.abs(y - 5 - 1.5 * np.sin(x * 0.15)) - larg, 27 - x), x - 92)
    return smin(d, r, 3.4)


MOU2 = (-42, 25)
ORG = (0, -55)
yc = lambda x: -13 + 4 * np.sin(x * 0.05 + 0.5) + 2 * np.sin(x * 0.13)
hc = lambda x: 6.4 + 1.6 * np.sin(x * 0.08 + 1)
PIL = [
    (-30, -36, 3.6, 4.6),
    (-39, -43, 3.3, 7.6),
    (-49, -37, 3.4, 10.6),
    (-55, -27, 3.0, 8.2),
    (-45, -53, 3.2, 13.4),
    (-32, -55, 3.0, 9.4),
    (-23, -47, 2.8, 6.4),
]


def haut2(x, y):
    b = bord2(x, y)
    h = longe(RESEAU2, collines2(x, y), x, y)
    h = h * ss(2, 12, b) + 0.15 * (1 - ss(2, 12, b))
    h = h * (1 - ss(66, 72, y))
    e = lac(x, y)
    h = h * (0.3 + 0.7 * ss(1, 9, e))
    return h * (1 - (1 - ss(0, 2.0, e)) * 0.9) - 1.5 * (1 - ss(-2.2, 0.9, e))


def butte(x, y, z, C, R1, h1, R2, h2):
    """deux terrasses ; le chemin y creuse son passage et pose ses talus, tout en pentes douces"""
    return creuse(np.minimum(plateau(x, y, z, C, R1, h1, 1), plateau(x, y, z, (C[0] - 3, C[1] + 4), R2, h2, 2)), x, y, z, MONTEE)


def ile2(p):
    x, y, z = p[..., 0], p[..., 1], p[..., 2]
    r = np.hypot(x, y)
    R = rive2(x, y)
    q = np.clip(r / R, 0, 1.4)
    h = haut2(x, y)
    s = (z - h) * 0.78
    s = smin(s, butte(x, y, z, MOU2, 13.6, 4.6, 8.0, 9.4), 0.7)
    # la crête, percée par le col du vent
    ro = roche(x + 3, y, z, 2.8, 1.05)
    c = smax((np.abs(y - yc(x)) - 5.2 - 1.3 * np.sin(x * 0.2) + 0.10 * z + ro) * 0.8, (np.abs(x + 7) - 49 + ro) * 0.8, 2.0)
    c = smax(c, (z - hc(x) - 0.18 * bruit(x, y, 4)) * 0.8, 0.5)
    c = smax(c, -(np.abs(x - 1.5 - 0.8 * np.sin(y * 0.4)) - 3.5 - 0.16 * z + ro * 0.6) * 0.8, 0.5)
    s = smin(s, c, 0.8)
    for a, b, rr, hh in PIL:
        d = np.hypot(x - a, y - b)
        aa = np.arctan2(y - b, x - a)
        s = smin(
            s,
            smax(
                (
                    d
                    - rr * (1 + 0.07 * np.sin(aa * 3 + a))
                    + ro * 0.7
                    + 0.07 * z
                    - 0.35 * ss(hh - 1.4, hh - 0.2, z)
                    - 1.1 * ss(1.6, -0.4, z)
                )
                * 0.8,
                (z - hh - 0.1 * bruit(x, y, 3)) * 0.8,
                0.35,
            ),
            0.8,
        )
    # le socle des orgues et sa montée
    o = plateau(x, y, z, ORG, 16.5, 2.6, 4)
    v, hp, u = rampe(x, y, ORG, 90, 28.5, 17.6, 2.6)
    o = smin(
        o,
        smax((z - hp) * 0.8, smax((np.abs(v) - 3.8 - 0.5 * np.maximum(hp - z, 0)) * 0.8, smax(12.5 - u, u - 29, 0.1), 0.4), 0.4),
        0.6,
    )
    s = smin(s, o, 0.7)
    bas = -4.5 - 25 * np.clip(1 - q**1.7, 0, 1) - 3.6 * np.abs(bruit(x + 4, y, 8)) - 1.8 * np.abs(bruit(x + 9, y, 3.2))
    c = (
        r - R + (roche(x + 11, y, z, 4.2, 2.0) + 0.16 * np.clip(-z, 0, 14) - 0.7 * ss(-1.6, -0.3, z)) * ss(0.6, -1.2, z - h)
    ) * 0.78
    return smax(smax(s, c, 0.9), (bas - z) * 0.55, 2.0)


# le pont serpente d'une rive à l'autre ; ses deux bouts se fondent dans le terrain des îles
def axe(y):
    """(décalage du chemin, pente du tracé) à cette latitude"""
    f = lambda y: (lambda t: -6.4 * np.sin(2 * np.pi * t) * np.sin(np.pi * t))(np.clip((y - 69.5) / 53.0, 0, 1))
    return f(y), (f(y + 0.05) - f(y - 0.05)) / 0.1


def rives(x, y):
    return np.where(y < 96, haut2(x, y), haut(x, y - 160))


def tablier(p):
    """(terre du pont, hauteur du dessus, écart au chemin, demi-largeur)"""
    x, y, z = p[..., 0], p[..., 1], p[..., 2]
    xc, k = axe(y)
    v = (x - xc) / np.sqrt(1 + k * k)
    a = np.abs(v)
    cote = np.where(v > 0, 0.0, 40.0)
    T = np.maximum(ss(80, 71, y), ss(114, 123, y))
    w = 3.5 + 0.9 * bruit(y, cote + 3, 7.0) + 0.35 * bruit(y, cote + 9, 2.6) + 3.4 * T * T
    arc = 0.15 + 1.25 * np.cos(np.clip((y - 97) / 27, -1, 1) * np.pi / 2) ** 2 + 0.30 * bruit(y, y * 0 + 5, 9.0)
    top = arc * (1 - T) + (rives(x, y) + 0.10) * T - 1.8 * ss(70.5, 62, y) - 1.8 * ss(123.5, 132, y)
    top = top + 0.07 * bruit(x, y, 2.5) - 0.55 * np.clip(a / w, 0, 1.4) ** 3 * (1 - 0.7 * T)
    b = smax((z - top) * 0.85, (a - w - 0.55 * np.clip(top - z, 0, 4) + 0.35 * bruit(y + cote, z, 2.4)) * 0.72, 1.5)
    return smax(b, (-3.6 - z + 0.7 * bruit(x + 3, y, 4.0)) * 0.8, 1.0), top, a, w


def doigts(s):
    """la main tendue ; s=1 : Flanelle, s=-1 : Édredon. Elles se tiennent au milieu, en y=95"""

    def f(p):
        x, y, z = p[..., 0] - axe(p[..., 1])[0], 95 + s * (p[..., 1] - 95), p[..., 2]
        if s < 0:
            x = -x
        q = np.stack([x, y, z], -1)
        y0 = 62 if s > 0 else 56
        d = smin(cone((0, y0, -10), (0, 80, -4.9), 6.6, 4.4)(q), ellip((0, 87, -3.7), (5.4, 5.6, 2.7))(q), 3.0)
        for i in range(4):
            a = -4.4 + i * 2.5
            k = 0.35 * np.sin(i * 2.1)
            d = smin(
                d,
                np.minimum(
                    cone((a, 88, -3.0), (a + 0.3, 95.2 + k, -1.9), 1.5, 1.35)(q),
                    cone((a + 0.3, 95.2 + k, -1.9), (a + 0.4, 98.6 + k, -3.7), 1.35, 1.05)(q),
                ),
                0.5,
            )
        d = smin(
            d,
            np.minimum(
                cone((5.2, 85.5, -3.2), (6.4, 90.5, -0.6), 1.7, 1.45)(q),
                cone((6.4, 90.5, -0.6), (4.9, 96.2, 1.35), 1.45, 1.15)(q),
            ),
            0.6,
        )
        return d + 0.28 * np.sin(y * 0.9 + np.sin(x * 0.7)) * np.sin(z * 0.8 + x * 0.5) * ss(-1, -4, z)

    return f


_DF, _DE = doigts(1), doigts(-1)


def _degage(d, z, top, a, w):
    return smax(d, (z - top - 0.05 - 2.0 * ss(w + 0.3, w + 2.4, a)) * 0.8, 0.35)  # rien ne dépasse au-dessus du chemin


def patte(s):
    m = _DF if s > 0 else _DE

    def f(p):
        t, top, a, w = tablier(p)
        return _degage(smin(m(p), smax(t, s * (p[..., 1] - 95) - 0.03, 0.05), 1.2), p[..., 2], top, a, w)

    return f


def poignee(p):
    """les deux mains jointes : un seul pont, raccordé aux deux rives par des congés"""
    t, top, a, w = tablier(p)
    d = _degage(smin(smin(_DF(p), _DE(p), 1.1), t, 1.5), p[..., 2], top, a, w)
    y = p[..., 1]
    n = y > 96
    I = np.empty(y.shape)
    if (~n).any():
        I[~n] = ile2(p[~n])
    if n.any():
        I[n] = ile(p[n] - np.array([0, 160.0, 0]))
    return smin(d, I + 0.12 + 1.2 * ss(1.5, 5.0, d), 1.6)


# x, y, z, rayon, épaisseur
PETITS2 = [
    (-34, 84, 7.0, 4.2, 6),
    (36, 88, 10.0, 3.8, 6),
    (84, 38, 6.0, 5.0, 7),
    (92, -14, 11.0, 4.2, 6),
    (66, -66, 8.0, 5.2, 7),
    (-22, -88, 12.0, 4.4, 6),
    (-70, -62, 16.0, 4.6, 6),
    (-88, 36, 9.0, 4.0, 6),
]
