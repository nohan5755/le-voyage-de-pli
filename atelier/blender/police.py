"""Pliure, la police du jeu, tirée de l'ossature des lettres. blender --background --python police.py -- <dossier de sortie>
Pliure-Titre : bande large, coins pliés d'un coup, tout en capitales ; Pliure-Rabats : les mêmes, réduites aux petits triangles des plis, à poser par-dessus
Pliure-Gras et Pliure-Texte : bandes plus fines, coins adoucis, pour tout ce qui se lit. Les fichiers .ttf sont écrits ici, sans autre outil."""

import sys, os, struct
import numpy as np
from mathutils import Vector
from mathutils.geometry import delaunay_2d_cdt

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ossature import *
from trait import norme, bande

SORTIE = sys.argv[sys.argv.index("--") + 1]
ACCENTS = {"é": "e aigu", "è": "e grave", "ê": "e circonflexe", "ë": "e trema", "à": "a grave", "â": "a circonflexe", "ä": "a trema", "î": "ı circonflexe", "ï": "ı trema", "ô": "o circonflexe", "ö": "o trema", "ù": "u grave", "û": "u circonflexe", "ü": "u trema", "ç": "c cedille", "á": "a aigu", "í": "ı aigu", "ó": "o aigu", "ú": "u aigu", "ñ": "n tilde"}  # fmt: skip
def union(polys):
    """contour exact de la réunion de polygones convexes"""
    V, F, K = [], [], []
    for q in polys:
        q = [np.round(p, 3) for p in q]
        a = sum(q[i][0] * q[(i + 1) % len(q)][1] - q[(i + 1) % len(q)][0] * q[i][1] for i in range(len(q)))
        if abs(a) < 1e-7:
            continue
        q = q if a > 0 else q[::-1]
        K.append(np.array(q))
        F.append(list(range(len(V), len(V) + len(q))))
        V += [Vector((float(x), float(y))) for x, y in q]
    vs, _, fs = delaunay_2d_cdt(V, [], F, 0, 4e-4, False)[:3]

    def dedans(p):
        """le centre d'un triangle est-il sur un morceau de la bande ?"""
        for q in K:
            e = np.roll(q, -1, 0) - q
            if (e[:, 0] * (p[1] - q[:, 1]) - e[:, 1] * (p[0] - q[:, 0]) > -1e-6).all():
                return True

    B = {}
    for f in fs:
        if dedans(np.mean([vs[i] for i in f], 0)):
            for i in range(len(f)):
                B[(f[i], f[(i + 1) % len(f)])] = 1
    suite = {}
    for a, b in B:
        if (b, a) not in B:
            suite.setdefault(a, []).append(b)
    C = []
    while suite:
        a = next(iter(suite))
        L, avant = [a], None
        while True:
            K = suite[L[-1]]
            if len(K) > 1 and avant is not None:  # à un croisement, tourner au plus serré
                d = np.array(vs[L[-1]]) - np.array(vs[avant])
                K.sort(key=lambda k: -np.arctan2(*(lambda e: (d[0] * e[1] - d[1] * e[0], d @ e))(np.array(vs[k]) - np.array(vs[L[-1]]))))
            b = K.pop(0)
            if not K:
                del suite[L[-1]]
            if b == a:
                break
            avant = L[-1]
            L.append(b)
        P = [np.array(vs[i]) for i in L]
        # points alignés ou confondus : on les retire
        ok = True
        while ok and len(P) > 2:
            ok = False
            for i in range(len(P)):
                a_, p, b_ = P[i - 1], P[i], P[(i + 1) % len(P)]
                u, v = p - a_, b_ - p
                if np.hypot(*u) < 2e-3 or np.hypot(*v) < 2e-3 or abs(u[0] * v[1] - u[1] * v[0]) < 0.004 * np.hypot(*u) * np.hypot(*v) and u @ v > 0:
                    P.pop(i)
                    ok = True
                    break
        if len(P) > 2:
            C.append(P)
    return C


def glyphe(sg, w, c, rabats=False):
    Q, R = [], []
    for t in sg[1]:
        q, r = bande(t, w, c)
        Q += q
        R += r
    if rabats:
        return [q if sum(q[i][0] * q[i - 1][1] - q[i - 1][0] * q[i][1] for i in range(3)) < 0 else q[::-1] for q in R]
    return union(Q)


def adoucir(P, r, u):
    """[(x, y, sur la courbe ?)] en unités de police ; chaque coin arrondi d'un rien, contour tourné à droite"""
    P = P[::-1]
    L = []
    for i, p in enumerate(P):
        a, b = P[i - 1] - p, P[(i + 1) % len(P)] - p
        la, lb = np.hypot(*a), np.hypot(*b)
        t = min(r, la * 0.42, lb * 0.42)
        if a @ b < -0.985 * la * lb or t < 1e-3:
            L.append((p, 1))
        else:
            L += [(p + a / la * t, 1), (p, 0), (p + b / lb * t, 1)]
    return [(round(float(q[0]) * u), round(float(q[1]) * u), o) for q, o in L]


# --- le fichier de police
def ecrire(fichier, nom, gl, car, crenage, monte, descend, corps):
    """gl : [(avance, [contours])] ; car : {code: glyphe} ; crenage : {(g, d): valeur}"""
    p = struct.pack
    glyf, loca, hmtx, B = b"", [0], b"", []
    mp = mc = 0
    for av, C in gl:
        pts = [q for c in C for q in c]
        if pts:
            bx = (min(q[0] for q in pts), min(q[1] for q in pts), max(q[0] for q in pts), max(q[1] for q in pts))
            B.append(bx)
            d = p(">hhhhh", len(C), *bx)
            n = -1
            for c in C:
                n += len(c)
                d += p(">H", n)
            d += p(">H", 0) + bytes(q[2] for q in pts)
            for k in (0, 1):
                v = 0
                for q in pts:
                    d += p(">h", q[k] - v)
                    v = q[k]
            d += b"\0" * (-len(d) % 4)
            glyf += d
            mp, mc = max(mp, len(pts)), max(mc, len(C))
        hmtx += p(">Hh", av, min((q[0] for q in pts), default=0))
        loca.append(len(glyf))
    x0, y0, x1, y1 = min(b[0] for b in B), min(b[1] for b in B), max(b[2] for b in B), max(b[3] for b in B)
    # cmap : format 4, un segment par suite de codes
    K = sorted(car)
    S = []
    for c in K:
        if S and c == S[-1][1] + 1 and car[c] - c == S[-1][2]:
            S[-1][1] = c
        else:
            S.append([c, c, car[c] - c])
    S.append([0xFFFF, 0xFFFF, 1])
    n = len(S)
    e = int(np.log2(n))
    t4 = p(">HHHH", n * 2, 2 ** (e + 1), e, 2 * n - 2 ** (e + 1)) + b"".join(p(">H", s[1]) for s in S) + p(">H", 0)
    t4 += b"".join(p(">H", s[0]) for s in S) + b"".join(p(">H", s[2] & 0xFFFF) for s in S) + p(">H", 0) * n
    cmap = p(">HH", 0, 1) + p(">HHI", 3, 1, 12) + p(">HHH", 4, len(t4) + 6, 0) + t4
    noms = {1: nom, 2: "Regular", 4: nom, 6: nom.replace(" ", "-"), 0: "Le Voyage de Pli"}
    N, brut = b"", b""
    for i in sorted(noms):
        q = noms[i].encode("utf-16-be")
        N += p(">HHHHHH", 3, 1, 0x409, i, len(q), len(brut))
        brut += q
    name = p(">HHH", 0, len(noms), 6 + 12 * len(noms)) + N + brut
    kern = b""
    if crenage:
        L = sorted((g, d, v) for (g, d), v in crenage.items())
        n = len(L)
        e = int(np.log2(n))
        kern = p(">HHHHH", 0, 1, 0, 14 + 6 * n, 1) + p(">HHHH", n, 6 * 2**e, e, 6 * (n - 2**e)) + b"".join(p(">HHh", *q) for q in L)
    moy = int(np.mean([g[0] for g in gl]))
    T = {
        "OS/2": p(">HhHHHhhhhhhhhhhh10B4I4sHHHhhhHHIIhhHHH", 4, moy, 400, 5, 0, 650, 600, 0, 75, 650, 600, 0, 350, 50, 260, 0, *([0] * 10), 3, 0, 0, 0, b"PLI ", 64, K[0], min(K[-1], 0xFFFF), monte, -descend, 0, monte, descend, 1, 0, round(X * corps), corps, 0, 32, 2),
        "cmap": cmap,
        "glyf": glyf,
        "head": p(">IIIIHHqqhhhhHHhhh", 0x10000, 0x10000, 0, 0x5F0F3CF5, 3, 1000, 0, 0, x0, y0, x1, y1, 0, 8, 2, 1, 0),
        "hhea": p(">IhhhHhhhhhhhhhhhH", 0x10000, monte, -descend, 0, max(g[0] for g in gl), x0, 0, x1, 1, 0, 0, 0, 0, 0, 0, 0, len(gl)),
        "hmtx": hmtx,
        "kern": kern,
        "loca": b"".join(p(">I", v) for v in loca),
        "maxp": p(">IHHHHHHHHHHHHHH", 0x10000, len(gl), mp, mc, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0),
        "name": name,
        "post": p(">IIhhIIIII", 0x30000, 0, -100, 50, 0, 0, 0, 0, 0),
    }  # fmt: skip
    T = {k: v for k, v in T.items() if v}
    somme = lambda d: sum(struct.unpack(">%dI" % ((len(d) + 3) // 4), d + b"\0" * (-len(d) % 4))) & 0xFFFFFFFF
    n = len(T)
    e = int(np.log2(n))
    tete = p(">IHHHH", 0x10000, n, 16 * 2**e, e, 16 * (n - 2**e))
    o, dir_, corps_ = 12 + 16 * n, b"", b""
    for k in sorted(T):
        dir_ += p(">4sIII", k.encode(), somme(T[k]), o + len(corps_), len(T[k]))
        corps_ += T[k] + b"\0" * (-len(T[k]) % 4)
    f = tete + dir_ + corps_
    i = f.index(p(">I", 0x5F0F3CF5)) - 4
    f = f[:i] + p(">I", (0xB1B0AFBA - somme(f)) & 0xFFFFFFFF) + f[i + 4 :]
    open(os.path.join(SORTIE, fichier), "wb").write(f)


def profil(C, cote, H):
    """place du bord de l'encre, hauteur par hauteur"""
    R = np.full(len(H), np.nan)
    for P in C:
        for a, b in zip(P, P[1:] + P[:1]):
            y0, y1 = sorted((a[1], b[1]))
            k = (H >= y0 - 1e-6) & (H <= y1 + 1e-6)
            x = np.full(k.sum(), max(a[0], b[0]) if cote else min(a[0], b[0])) if y1 - y0 < 1e-6 else a[0] + (H[k] - a[1]) / (b[1] - a[1]) * (b[0] - a[0])
            R[k] = np.fmax(R[k], x) if cote else np.fmin(R[k], x)
    return R


def police(fichier, nom, w, c, r, flanc, u, titre=False, rabats=False, cren=None):
    """w : largeur de la bande ; c : taille des coins cassés ; r : arrondi ; flanc : blanc de chaque côté ; u : hauteur d'une capitale sur mille"""
    G = {**capitales(w), **chiffres(w), **signes(w)}
    if not titre:
        G.update(petites(w))
    for a, b_ in (("¿", "?"), ("¡", "!")):
        G[a] = retourner(G[b_], 1.0 if titre else X)
    F, noms, car = [(int(0.5 * u), [])], [], {}
    formes = {}

    def ajouter(ch, C, l, f=flanc):
        car[ord(ch)] = len(F)
        formes[len(F)] = (C, l, f)
        F.append((round((l + 2 * f) * u), [adoucir([p + np.array([f, 0]) for p in P], r, u) for P in C]))

    forme = lambda n: glyphe(G[n], w, 0 if n in "«»→×" else c, rabats)
    for n in G:
        if len(n) == 1:
            ajouter(n, forme(n), G[n][0])
    ac = lambda n, x, y: [[p + np.array([x, y]) for p in P] for P in glyphe(signes(min(w, 0.20) if titre else w)[n], (min(w, 0.20) if titre else w) * 0.80, 0, rabats)]
    for a, q in ACCENTS.items():
        b, s = q.split()
        if not titre:
            l = G[b][0]
            ajouter(a, forme(b) + ac(s, l / 2, 0 if s == "cedille" else X + 0.12), l)
        B = {"ı": "I"}.get(b, b.upper())
        l = G[B][0]
        ajouter(a.upper(), forme(B) + ac(s, l / 2, 0 if s == "cedille" else 1.10), l)
    for a, b, k in (("œ", "oe", 1), ("Œ", "OE", 0), ("æ", "ae", 1), ("Æ", "AE", 0)):  # deux lettres qui partagent un montant
        if titre and k:
            continue
        x = G[b[0]][0] - w
        ajouter(a, forme(b[0]) + [[p + np.array([x, 0]) for p in P] for P in forme(b[1])], x + G[b[1]][0])
    if titre:
        for ch in list(car):
            q = chr(ch).lower()
            if q != chr(ch) and len(q) == 1 and ord(q) not in car:
                car[ord(q)] = car[ch]
    F.append((round((0.30 if not titre else 0.36) * u), []))
    for ch in (0x20, 0xA0):
        car[ch] = len(F) - 1
    F.append((round(0.16 * u), []))
    for ch in (0x202F, 0x2009):
        car[ch] = len(F) - 1
    for a, b in ((0x2019, "'"), (0x2018, "'"), (0x201C, '"'), (0x201D, '"'), (0x2212, "–")):
        car[a] = car[ord(b)]
    # l'approche se règle toute seule : deux lettres voisines gardent le même blanc moyen, quel que soit leur profil
    if cren:
        ecrire(fichier, nom, F, car, cren, 1040, 330, u)
        return
    H = np.linspace(0.04, 0.98, 32)
    lettres = [g for ch, g in car.items() if chr(ch).isalpha() or chr(ch) in "'.,"]
    lettres = sorted(set(lettres))
    cren = {}
    D_, G_ = {}, {}
    for g in lettres:
        C, l, f = formes[g]
        d, a = profil(C, True, H), profil(C, False, H)
        D_[g] = np.where(np.isnan(d), 0.30, np.minimum(l - d, 0.30)) + f
        G_[g] = np.where(np.isnan(a), 0.30, np.minimum(a, 0.30)) + f
    base = 2 * flanc
    for g in lettres:
        for d in lettres:
            e = D_[g] + G_[d]
            haut = H <= (X if not titre else 1.0)
            v = np.sort(e[haut])[: int(haut.sum() * 0.62)].mean() - base * 1.06
            k = -round(float(np.clip(v * 0.62, 0, min(0.16, float(np.nanmin(e)) - base * 0.45))) * u)
            if k < -7:
                cren[(g, d)] = k
    ecrire(fichier, nom, F, car, cren, 1040, 330, u)
    print("POLICE", fichier, len(F), "glyphes", len(cren), "paires")
    return cren


os.makedirs(SORTIE, exist_ok=True)
k = police("Pliure-Titre.ttf", "Pliure Titre", 0.235, 0.0, 0.016, 0.055, 700, True)
police("Pliure-Rabats.ttf", "Pliure Rabats", 0.235, 0.0, 0.004, 0.055, 700, True, True, k)
police("Pliure-Gras.ttf", "Pliure Gras", 0.195, 0.13, 0.030, 0.060, 700)
police("Pliure-Texte.ttf", "Pliure Texte", 0.152, 0.15, 0.030, 0.070, 700)
