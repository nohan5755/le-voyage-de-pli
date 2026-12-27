"""Les cachets de cire des annonces et de l'écran de chargement. python cire.py <dossier>"""

import sys, numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter as gf

O = sys.argv[1]
G = np.random.default_rng(3)
hx = lambda s: np.array([int(s[i : i + 2], 16) for i in (0, 2, 4)], float)


def fibres(h, w, f=1.0):
    n = gf(G.normal(size=(h, w)), 1.2) * 3 + gf(G.normal(size=(h, w)), 14) * 30 + gf(G.normal(size=(h, w)), (0.6, 7)) * 4
    return n[..., None] * 1.7 * f


def compo(coul, d, ombre=(0, 5, 7, 0.30), bord=None, ep=0.0):
    """couleur + masque lissé d'après la distance, bord encré et ombre portée"""
    h, w = d.shape
    c = np.broadcast_to(coul, (h, w, 3)).astype(float).copy()
    if bord is not None:
        k = np.clip(ep - d + 0.5, 0, 1)[..., None]
        c = c * (1 - k) + bord * k
    a = np.clip(d + 0.5, 0, 1)
    dx, dy, f, o = ombre
    s = gf(np.roll(np.roll(a, dy, 0), dx, 1), f) * o
    A = a + s * (1 - a)
    C = (c * a[..., None] + hx("2a1030") * (s * (1 - a))[..., None]) / np.maximum(A, 1e-6)[..., None]
    return Image.fromarray(np.dstack([np.clip(C, 0, 255), A * 255]).round().astype("uint8"))


def sauve(n, im):
    im.save(f"{O}/{n}.png")


def cire(n, coul, motif, S=256):
    y, x = np.mgrid[:S, :S] + 0.5
    X = (x - S / 2) / S * 2
    Y = (y - S / 2) / S * 2
    a = np.arctan2(Y, X)
    r = np.hypot(X, Y)
    R = 0.80 + 0.035 * np.sin(a * 5 + 1) + 0.03 * np.sin(a * 8 + 2) + 0.02 * np.sin(a * 13)
    d = (R - r) * S / 2
    h = np.clip(d / 16, 0, 1) ** 0.6 * 1.0 - 0.55 * np.clip((0.60 - r) * S / 2 / 7, 0, 1)
    m = np.array(motif(S)) / 255.0
    h = h + 0.5 * gf(m, 2.2)
    h = gf(h, 1.6) * 13
    gy, gx = np.gradient(h)
    l = (-gx * 0.55 - gy * 0.75) * 0.9
    c = coul * (1 + np.clip(l, -0.45, 0.35))[..., None] + 255 * np.clip(l - 0.42, 0, 1)[..., None] * 0.55
    sauve(n, compo(c + fibres(S, S, 0.25), d, (0, 6, 7, 0.35), coul * 0.45, 3.5).resize((128, 128), Image.LANCZOS))


def dessin(f):
    def g(S):
        i = Image.new("L", (S * 3, S * 3))
        f(ImageDraw.Draw(i), S * 3)
        return i.resize((S, S), Image.LANCZOS)

    return g


def m_env(d, s):
    a = lambda *p: [(s * x, s * y) for x, y in p]
    d.rounded_rectangle([s * 0.32, s * 0.38, s * 0.68, s * 0.63], s * 0.02, outline=255, width=int(s * 0.026))
    d.line(a((0.33, 0.40), (0.5, 0.53), (0.67, 0.40)), fill=255, width=int(s * 0.026), joint="curve")


def m_ok(d, s):
    d.line([(s * 0.35, s * 0.51), (s * 0.46, s * 0.62), (s * 0.67, s * 0.38)], fill=255, width=int(s * 0.06), joint="curve")


cire("cire", hx("d8453c"), dessin(m_env))
cire("cire_ok", hx("2f9a7a"), dessin(m_ok))
cire("cire_or", hx("f0b02c"), dessin(m_env))
