"""Assemble l'enseigne du jeu à partir des lettres pliées (blender/lettres.py).
enseigne.py <dossier des lettres> <dossier interface> [apercu.png]
écrit titre.png et titres/titre_<langue>.png (toutes les pièces du titre, contour compris), rubans.png (les bandes du menu) et enseigne.json (découpes et places)"""

import glob, json, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from scipy.ndimage import distance_transform_edt as edt

SRC, DST = sys.argv[1:3]
APERCU = sys.argv[3] if len(sys.argv) > 3 else None
REP = {}
for f in glob.glob(SRC + "/reperes_*.json"):
    REP.update(json.load(open(f)))
PRUNE = (0x3A, 0x24, 0x33)


def ouvrir(n):
    return Image.open(f"{SRC}/{n}.png").convert("RGBA"), REP[n]


def vif(im, sat=1.10, g=0.94):
    a = np.asarray(im).astype(float) / 255
    c = a[..., :3]
    l = c.mean(-1, keepdims=True)
    c = np.clip(l + (c - l) * sat, 0, 1) ** g
    return Image.fromarray((np.dstack([c, a[..., 3:]]) * 255).astype("uint8"))


def contour(im, r, bas):
    """le contour prune : la silhouette grossie de r, étirée de bas points vers le bas (l'épaisseur du carton)"""
    a = np.asarray(im)[..., 3] > 110
    m = a.copy()
    for k in range(1, bas + 1):
        m[k:] |= a[:-k]
    d = edt(~m)
    return np.clip(r + 0.5 - d, 0, 1)


def piece(im, r, bas):
    """image de la pièce posée sur son contour, avec la marge qu'il demande"""
    M = r + 3
    g = Image.new("RGBA", (im.width + 2 * M, im.height + 2 * M + bas), (0, 0, 0, 0))
    g.paste(im, (M, M))
    c = contour(g, r, bas)
    f = Image.new("RGBA", g.size, PRUNE + (0,))
    f.putalpha(Image.fromarray((c * 255).astype("uint8")))
    return f, g, M


def tourner(im, a):
    return im.rotate(a, Image.BICUBIC, expand=True) if a else im


# --- la composition du titre, en points ; le cadre se règle à la fin sur ce qu'il contient
E = 660.0  # une unité de lettre de « PLI »
X0, Y0 = 60, 1000  # origine : pied du P
pieces = []  # nom, image, x, y (coin), pivot


def poser(nom, src, ech, x, y, rot=0.0, r=15, bas=11, pivot=None):
    """x, y : où tombe l'origine de la lettre (pied gauche)"""
    im, (cx, cy, l, h, ppu) = ouvrir(src)
    im = vif(im)
    k = ech / ppu
    im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
    o = np.array([-cx * ech, im.height + cy * ech])  # origine dans l'image
    c = np.array(im.size) / 2
    if rot:
        t = np.radians(rot)
        im2 = tourner(im, rot)
        d = o - c
        o = np.array([d[0] * np.cos(t) + d[1] * np.sin(t), -d[0] * np.sin(t) + d[1] * np.cos(t)]) + np.array(im2.size) / 2
        im = im2
    f, g, M = piece(im, r, bas)
    pieces.append([nom, f, g, x - o[0] - M, y - o[1] - M])


XL, XI = X0 + 0.80 * E, X0 + 1.85 * E  # pied du L, pied du I
# « LE VOYAGE DE » : des petites lettres sur un arc, le mot du milieu en grand
CRENAGE = {"VO": -0.05, "OY": -0.05, "YA": -0.17, "AG": -0.03, "RN": 0.0, "AJ": -0.04, "VI": -0.02}
R = 2500.0


def arc(mots, xm, ym, jeu=0.115):
    """mots : [(texte, corps, remontée)] ; centrés en xm, la ligne au plus haut en ym"""
    Q, s = [], 0.0
    for t, e, h in mots:
        for i, c in enumerate(t):
            w = REP["t_" + c][2] - 0.24
            Q.append((c, e, h, s + w * e / 2, w))
            s += (w + jeu + CRENAGE.get(t[i : i + 2], 0)) * e
        s += 34
    for i, (c, e, h, x, w) in enumerate(Q):
        a = (x - (s - 34) / 2) / R
        r = R + h
        bx, by = xm + r * np.sin(a), ym + R - r * np.cos(a)
        poser("t%d" % i, "t_" + c, e, bx - w * e / 2 * np.cos(a), by - w * e / 2 * np.sin(a), -np.degrees(a), 12, 9)


def atlas(ims, larg, pas=6):
    """range des images dans une planche ; rend l'image et les découpes"""
    ordre = sorted(range(len(ims)), key=lambda i: -ims[i].height)
    x = y = h = pas
    R_ = [None] * len(ims)
    x, y, h = pas, pas, 0
    for i in ordre:
        im = ims[i]
        if x + im.width + pas > larg:
            x, y, h = pas, y + h + pas, 0
        R_[i] = [x, y, im.width, im.height]
        x += im.width + pas
        h = max(h, im.height)
    P = Image.new("RGBA", (larg, (y + h + pas + 3) // 4 * 4), PRUNE + (0,))
    for i, im in enumerate(ims):
        P.paste(im, (R_[i][0], R_[i][1]))
    return P, R_


def saigner(im):
    """couleur étendue sous les bords transparents : pas de liseré sombre quand la carte graphique réduit"""
    a = np.asarray(im).copy()
    v = a[..., 3] > 8
    i = edt(~v, return_distances=False, return_indices=True)
    c = a[..., :3][i[0], i[1]]
    a[..., :3] = c
    return Image.fromarray(a)


# un titre par langue : « PLI » et le numéro du renard ne changent pas, seuls les petits mots et le ruban sont traduits
# les mots : (texte, corps, remontée) ; la même forme partout, deux petits mots autour d'un grand
TITRES = {
    "fr": ([("LE", 128, 62), ("VOYAGE", 218, 0), ("DE", 128, 62)], "L'ARCHIPEL ENDORMI"),
    "en": ([("THE", 118, 66), ("JOURNEY", 196, 0), ("OF", 118, 66)], "THE SLEEPING ISLES"),
    "es": ([("EL", 128, 62), ("VIAJE", 232, 0), ("DE", 128, 62)], "EL ARCHIPIÉLAGO DORMIDO"),
    "de": ([("DIE", 118, 62), ("REISE", 224, 0), ("VON", 118, 62)], "DER SCHLAFENDE ARCHIPEL"),
}
POL = os.path.join(DST, "../polices/Pliure-")


def imprimer(texte):
    """le sous-titre imprimé sur le ruban, déjà réuni à lui"""
    im, rep = ouvrir("p_ruban")
    im = vif(im)
    corps = 66 / 0.7 * 4
    place = 1.27 * 640 * 4
    lg = ImageFont.truetype(POL + "Titre.ttf", corps).getlength(texte)
    corps *= min(1.0, place / lg)
    ecrit = Image.new("RGBA", (im.width * 4, im.height * 4), (0, 0, 0, 0))  # la police du jeu, et ses plis d'un ton plus chaud
    for f, c in (("Titre", (0xFF, 0xF6, 0xE6, 255)), ("Rabats", (0xFF, 0xD5, 0x92, 255))):
        ImageDraw.Draw(ecrit).text((0.95 * 640 * 4, (im.height - 0.20 * 640) * 4), texte, c, ImageFont.truetype(POL + f + ".ttf", corps), "mm")
    ecrit = ecrit.resize(im.size, Image.LANCZOS)
    o = Image.new("RGBA", im.size, (0x24, 0x10, 0x20, 0))
    o.putalpha(ecrit.getchannel("A").filter(ImageFilter.GaussianBlur(2)).point(lambda v: v * 6 // 10))
    im.alpha_composite(o, (2, 4))
    im.alpha_composite(ecrit)
    im.save(SRC + "/ruban_ecrit.png")
    REP["ruban_ecrit"] = rep


J = {}
os.makedirs(DST + "/titres", exist_ok=True)
for LANGUE, (MOTS, SOUS) in TITRES.items():
    pieces.clear()
    poser("P", "p_P", E, X0, Y0)
    poser("L", "p_L", E, XL, Y0)
    poser("I", "p_I", E, XI, Y0)
    arc(MOTS, 790, 176)
    imprimer(SOUS)
    poser("ruban", "ruban_ecrit", E, X0 + 0.03 * E, Y0 + 0.155 * E, 1.6, 12, 9)
    # le cadre : au plus juste, le P tout à gauche
    x0, y0 = min(q[3] for q in pieces), min(q[4] for q in pieces)
    for q in pieces:
        q[3], q[4] = q[3] - x0, q[4] - y0
    L = int(np.ceil(max(q[3] + q[1].width for q in pieces)))
    H = int(np.ceil(max(q[4] + q[1].height for q in pieces)))

    # planche du titre
    ims = [saigner(q[k]) for q in pieces for k in (1, 2)]
    P, D = atlas(ims, 2048)
    P.save(DST + ("/titre.png" if LANGUE == "fr" else f"/titres/titre_{LANGUE}.png"), optimize=True)
    # les repères du renard : le haut du I, la barre du L, le pied de l'enseigne
    rep_ = lambda x, y: [round(x - x0, 1), round(y - y0, 1)]
    T = {"taille": [L, H], "pieces": [], "i": rep_(XI + 0.1175 * E, Y0 - E), "barre": rep_(XL + 0.62 * E, Y0 - 0.235 * E), "pied": rep_(X0, Y0), "e": E}
    for i, (n, f, g, x, y) in enumerate(pieces):
        T["pieces"].append({"nom": n, "x": round(x, 1), "y": round(y, 1), "fond": D[2 * i], "face": D[2 * i + 1]})
    J["titre" if LANGUE == "fr" else "titre_" + LANGUE] = T
    if APERCU:
        ciel = np.zeros((H, L, 4), "uint8")
        t = np.linspace(0, 1, H)[:, None, None]
        ciel[..., :3] = (np.array([80, 165, 235]) * (1 - t) + np.array([190, 232, 250]) * t).astype("uint8")
        ciel[..., 3] = 255
        A = Image.fromarray(ciel)
        for q in pieces:
            for k in (1, 2):
                A.alpha_composite(q[k], (int(q[3]), int(q[4])))
        A.convert("RGB").save(APERCU if LANGUE == "fr" else APERCU.replace(".jpg", f"_{LANGUE}.jpg"), quality=93)
        print(LANGUE, L, H, P.size)

# planche des menus : les bandes de papier, contour compris, et l'avion
bandes = []
for n in ("papier", "roux", "lagon"):
    im = vif(ouvrir("b_" + n)[0])
    a = np.asarray(im).copy()
    # le bout du ruban, coupé en queue d'aronde
    Y_, X_ = np.mgrid[0 : a.shape[0], 0 : a.shape[1]]
    ax, ay, dem = a.shape[1] - 25, a.shape[0] / 2, 62
    b = a.copy()
    b[..., 3] = np.where((X_ > ax - 118 + np.abs(Y_ - ay) * 1.25) | (X_ > ax - 40), 0, a[..., 3])
    for suf, q in (("", a), ("_fin", b)):
        f, g, M = piece(Image.fromarray(q), 9, 7)
        f.alpha_composite(g)
        if suf:  # on ne garde que le bout
            f = f.crop((f.width - 330, 0, f.width, f.height))
        bandes.append((n + suf, f))
f, g, M = piece(vif(ouvrir("b_avion")[0]), 6, 4)
f.alpha_composite(g)
bandes.append(("avion", f))
P, D = atlas([saigner(q[1]) for q in bandes], 1440)
P.save(DST + "/rubans.png", optimize=True)
J["rubans"] = {q[0]: d for q, d in zip(bandes, D)}
if APERCU:
    f = Image.new("RGBA", P.size, (95, 175, 235, 255))
    f.alpha_composite(P)
    f.convert("RGB").save(APERCU.replace(".jpg", "_rubans.jpg"))

json.dump(J, open(DST + "/enseigne.json", "w"), separators=(",", ":"))


# --- l'icône de l'app : le renard-enveloppe devant un ciel plissé, au gabarit de macOS (824 points sur 1024)
if "i_renard" in REP:
    K = 2
    fond = vif(ouvrir("i_fond")[0], 1.12, 0.96).resize((824 * K, 824 * K), Image.LANCZOS)
    im, _ = ouvrir("i_renard")
    im = tourner(vif(im), 5)
    im = im.resize((im.width * K * 85 // 100, im.height * K * 85 // 100), Image.LANCZOS)
    f, g, M = piece(im, 17 * K, 12 * K)
    x, y = (824 * K - f.width) // 2 + 2 * K, (824 * K - f.height) // 2 - 6 * K
    o = Image.new("RGBA", fond.size, (0x12, 0x3A, 0x5C, 0))
    o.paste(Image.new("RGBA", f.size, (0x12, 0x3A, 0x5C, 255)), (x + 14 * K, y + 26 * K), f.getchannel("A").point(lambda v: v * 45 // 100))
    fond.alpha_composite(o.filter(ImageFilter.GaussianBlur(13 * K)))
    fond.alpha_composite(f, (x, y))
    fond.alpha_composite(g, (x, y))
    # un filet clair au bord, comme la tranche d'un papier
    n = 824 * K
    Y_, X_ = np.mgrid[0:n, 0:n] + 0.5
    r = 0.2247 * n * 1.02
    qx, qy = np.abs(X_ - n / 2) - n / 2 + r, np.abs(Y_ - n / 2) - n / 2 + r
    p = 2.35  # un coin un peu plus tendu qu'un quart de cercle
    d = (np.maximum(qx, 0) ** p + np.maximum(qy, 0) ** p) ** (1 / p) + np.minimum(np.maximum(qx, qy), 0) - r
    a = np.asarray(fond).astype(float)
    b = np.clip(1 - np.abs(d + 5 * K) / (4 * K), 0, 1)[..., None] * 0.55 * np.clip(1.2 - Y_ / n, 0, 1)[..., None]
    a[..., :3] = a[..., :3] * (1 - b) + 255 * b
    a[..., 3] = np.clip(0.5 - d, 0, 1) * 255
    fond = Image.fromarray(a.astype("uint8")).resize((824, 824), Image.LANCZOS)
    o = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    o.paste(Image.new("RGBA", (824, 824), (0, 0, 0, 255)), (100, 112), fond.getchannel("A").point(lambda v: v * 30 // 100))
    o = o.filter(ImageFilter.GaussianBlur(11))
    o.alpha_composite(fond, (100, 100))
    o.save(DST + "/icone.png", optimize=True)
