"""L'icône de l'application : une enveloppe par avion, fermée d'un cachet de cire frappé d'une tête de renard.
python icone.py <icone.png> : 1024 de côté, au format des icônes de macOS (carré arrondi de 824, ombre dessous)"""

import sys
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter as gf

S = 1648  # dessinée deux fois trop grande
PAPIER, CLAIR, KRAFT, ENCRE, CORAIL, BLEU = "#fff6e2", "#fffdf4", "#d8c39a", "#3a2433", "#e85a45", "#1f7fa8"


def enveloppe():
    i = Image.new("RGB", (S, S), PAPIER)
    d = ImageDraw.Draw(i)
    m = S // 2
    d.polygon([(0, 0), (S, 0), (m, int(S * 0.52))], fill=CLAIR)
    for a in ([(0, S), (m, int(S * 0.45))], [(S, S), (m, int(S * 0.45))], [(0, 0), (m, int(S * 0.52))], [(S, 0), (m, int(S * 0.52))]):
        d.line(a, fill=KRAFT, width=int(S * 0.017))
    b, pas = int(S * 0.062), S / 11
    for k in range(-1, 13):
        for y in (0, S - b):
            x = k * pas
            d.polygon([(x + b * 0.9, y), (x + b * 0.9 + pas * 0.5, y), (x + pas * 0.5, y + b), (x, y + b)], fill=CORAIL if k % 2 else BLEU)
    return i


def masque(n, traits, creux=False):
    m = Image.new("L", (n, n))
    d = ImageDraw.Draw(m)
    for t in traits:
        t(d)
    return np.array(m) / 255.0


def cire(n):
    """relief calculé, éclairé d'en haut à gauche ; le renard ressort, ses traits sont creusés"""
    k = n / 256
    y, x = np.mgrid[:n, :n] + 0.5
    X, Y = (x - n / 2) / n * 2, (y - n / 2) / n * 2
    a, r = np.arctan2(Y, X), np.hypot(X, Y)
    bord = 0.88 + 0.032 * np.sin(a * 5 + 1) + 0.028 * np.sin(a * 8 + 2) + 0.018 * np.sin(a * 13)
    d = (bord - r) * n / 2 / k
    fond = np.clip((0.74 - r) * n / 2 / k / 6, 0, 1)
    P = lambda L: [(n / 2 + u * n / 2, n / 2 + v * n / 2) for u, v in L]
    mir = lambda L: [(-u, v) for u, v in L]
    contour = [(-0.50, -0.56), (-0.20, -0.27), (0.20, -0.27), (0.50, -0.56), (0.57, 0.12), (0, 0.60), (-0.57, 0.12)]
    tete = masque(n, [lambda q: q.polygon(P(contour), fill=255)])
    oreille, joue, oeil = [(-0.42, -0.38), (-0.27, -0.22), (-0.43, -0.10)], [(-0.56, 0.13), (-0.34, 0.12), (-0.17, 0.21), (-0.07, 0.36)], (0.25, 0.02)

    def traits(q):
        for L in (oreille, mir(oreille)):
            q.polygon(P(L), fill=255)
        for L in (joue, mir(joue)):
            q.line(P(L), fill=255, width=int(n * 0.026), joint="curve")
        for s in (-1, 1):
            (cx, cy), t = P([(s * oeil[0], oeil[1])])[0], n * 0.041
            # les yeux rieurs de Pli
            q.arc([cx - t * 1.5, cy - t * 1.6, cx + t * 1.5, cy + t * 1.6], 195, 345, fill=255, width=int(n * 0.030))
        (cx, cy), t = P([(0, 0.40)])[0], n * 0.052
        q.ellipse([cx - t, cy - t * 0.74, cx + t, cy + t * 0.74], fill=255)

    creux = masque(n, [traits])
    h = np.clip(d / 15, 0, 1) ** 0.6 - 0.55 * fond + 0.62 * gf(tete, 1.6 * k) - 0.42 * gf(creux, 1.1 * k)
    h = gf(h, 1.3 * k) * 13 * k
    gy, gx = np.gradient(h)
    l = (-gx * 0.42 - gy * 0.85) * 0.9
    c = np.broadcast_to(np.array([214, 62, 54.0]), (n, n, 3)).copy()
    te, cr = gf(tete, 0.5 * k)[..., None], gf(creux, 0.5 * k)[..., None]
    c *= 1 - 0.26 * fond[..., None] * (1 - te)  # le fond du cachet, plus sombre, détache la tête
    c = c * (1 - te * 0.55) + np.array([250, 128, 104.0]) * te * 0.55
    c = c * (1 - cr) + np.array([120, 26, 32.0]) * cr
    c = c * (1 + np.clip(l, -0.42, 0.32))[..., None] + 255 * np.clip(l - 0.40, 0, 1)[..., None] * 0.55
    b = np.clip(3.6 - d, 0, 1)[..., None]
    c = c * (1 - b) + np.array([92, 24, 28.0]) * b
    return Image.fromarray(np.dstack([np.clip(c, 0, 255), np.clip(d * k + 0.5, 0, 1) * 255]).astype("uint8"))


e = enveloppe().convert("RGBA")
n = int(S * 0.86)
c = cire(n)
o = (S - n) // 2, int((S - n) * 0.56)
ombre = Image.new("L", (S, S))
ombre.paste(c.getchannel("A"), (o[0], o[1] + int(S * 0.028)))
ombre = Image.fromarray((gf(np.array(ombre).astype(float), S * 0.012) * 0.34).astype("uint8"))
e.paste(Image.new("RGBA", (S, S), ENCRE), (0, 0), ombre)
e.alpha_composite(c, o)
m = Image.new("L", (S, S))
ImageDraw.Draw(m).rounded_rectangle([0, 0, S - 1, S - 1], int(S * 0.2237), fill=255)
e.putalpha(m)
e = e.resize((824, 824), Image.LANCZOS)
f = Image.new("RGBA", (1024, 1024))
s = np.zeros((1024, 1024))
s[112:936, 100:924] = np.array(e.getchannel("A")) / 255.0
s = gf(s, 11) * 0.30
f = Image.fromarray(np.dstack([np.full((1024, 1024, 3), (42, 16, 48)), s * 255]).astype("uint8"))
f.alpha_composite(e, (100, 100))
f.save(sys.argv[1])
