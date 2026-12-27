"""Les petits drapeaux du choix de la langue : du papier plié en trois volets, contour encre, un coin rabattu.
drapeaux.py <dossier interface> [dossier images du site]"""

import sys, os
from PIL import Image, ImageDraw, ImageChops

E = 12  # points de dessin par point d'écran
S = 3  # points d'image par point d'écran
L, H, M, COIN = 84, 56, 10, 17
ENCRE, CREUX, BLANC = "#3a2433", "#f3e2c0", "#fffaf0"


def toile():
    im = Image.new("RGB", (L * E, H * E), BLANC)
    return im, ImageDraw.Draw(im), L * E, H * E


def bandes(coul, debout, parts=(1, 1, 1)):
    im, d, w, h = toile()
    a = 0
    for c, p in zip(coul, parts):
        b = a + p / sum(parts)
        d.rectangle([a * w, 0, b * w, h] if debout else [0, a * h, w, b * h], fill=c)
        a = b
    return im


def royaume():
    im, d, w, h = toile()
    bleu, rouge = "#2f4a9c", "#e0483a"
    d.rectangle([0, 0, w, h], fill=bleu)

    def trait(a, b, e, c):
        x, y = b[0] - a[0], b[1] - a[1]
        n = (x * x + y * y) ** 0.5
        u, v = -y / n * e / 2, x / n * e / 2
        d.polygon([(a[0] + u, a[1] + v), (b[0] + u, b[1] + v), (b[0] - u, b[1] - v), (a[0] - u, a[1] - v)], fill=c)

    for a, b in (((0, 0), (w, h)), ((0, h), (w, 0))):
        trait(a, b, h * 0.22, BLANC)
        trait(a, b, h * 0.09, rouge)
    for e, c in ((0.36, BLANC), (0.21, rouge)):
        d.rectangle([w / 2 - h * e / 2, 0, w / 2 + h * e / 2, h], fill=c)
        d.rectangle([0, h / 2 - h * e / 2, w, h / 2 + h * e / 2], fill=c)
    return im


def espagne():
    im = bandes(("#d9402f", "#ffc53d", "#d9402f"), False, (1, 2, 1))
    d = ImageDraw.Draw(im)
    x, y, u = L * E * 0.32, H * E * 0.5, H * E * 0.13  # un écu tout simple, sa couronne et ses deux colonnes
    d.polygon([(x - u, y - u), (x + u, y - u), (x + u, y + u * 0.6), (x, y + u * 1.5), (x - u, y + u * 0.6)], fill="#c9342a")
    d.polygon([(x - u, y - u * 1.3), (x - u, y - u * 1.9), (x - u / 2, y - u * 1.55), (x, y - u * 2.1), (x + u / 2, y - u * 1.55), (x + u, y - u * 1.9), (x + u, y - u * 1.3)], fill="#c9342a")
    for s in (-1, 1):
        d.rectangle([x + s * u * 1.65 - u * 0.2, y - u, x + s * u * 1.65 + u * 0.2, y + u * 1.2], fill=BLANC)
    return im


D = {"fr": bandes(("#33509f", BLANC, "#e85a45"), True), "en": royaume(), "es": espagne(), "de": bandes((ENCRE, "#e0483a", "#ffc53d"), False)}


def plier(im):
    """trois volets, chacun prend la lumière à sa façon ; le contour, l'ombre plate et le coin rabattu de l'interface"""
    w, h, m, k = L * E, H * E, M * E, COIN * E
    lum = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(lum)
    p = h * 0.10  # les plis penchent un peu, comme les lettres
    for a, b, v in ((0.0, 0.335, 0), (0.335, 0.665, 46), (0.665, 1.0, 8)):
        d.polygon([(a * w + (p if a else 0), 0), (b * w + (p if b < 1 else 0), 0), (b * w - (p if b < 1 else 0), h), (a * w - (p if a else 0), h)], fill=v)
    im = Image.composite(Image.new("RGB", im.size, "#5a2f4a"), im, lum)
    g = Image.new("RGBA", (w + 2 * m, h + 2 * m), (0, 0, 0, 0))
    P = [(m, m), (m + w - k, m), (m + w, m + k), (m + w, m + h), (m, m + h)]
    o = Image.new("RGBA", g.size, (0, 0, 0, 0))
    ImageDraw.Draw(o).polygon([(x, y + 5 * E) for x, y in P], fill=(0x29, 0x10, 0x30, 80))
    g.alpha_composite(o)
    masque = Image.new("L", g.size, 0)
    ImageDraw.Draw(masque).polygon(P, fill=255)
    f = Image.new("RGBA", g.size, (0, 0, 0, 0))
    f.paste(im, (m, m))
    f.putalpha(ImageChops.multiply(f.getchannel("A"), masque))
    g.alpha_composite(f)
    d = ImageDraw.Draw(g)
    T = [(m + w - k, m), (m + w, m + k), (m + w - k, m + k)]
    d.polygon(T, fill=CREUX)
    for C, e in ((T, 4), (P, 5)):
        d.line(C + C[:2], fill=ENCRE, width=e * E, joint="curve")
        for x, y in C:
            d.ellipse([x - e * E / 2, y - e * E / 2, x + e * E / 2, y + e * E / 2], fill=ENCRE)
    return g.resize(((L + 2 * M) * S, (H + 2 * M) * S), Image.LANCZOS)


for c, im in D.items():
    q = plier(im)
    q.save(os.path.join(sys.argv[1], f"drapeau_{c}.png"), optimize=True)
    if len(sys.argv) > 2:
        q.resize((q.width * 2 // 3, q.height * 2 // 3), Image.LANCZOS).save(os.path.join(sys.argv[2], f"drapeau-{c}.webp"), quality=90)
