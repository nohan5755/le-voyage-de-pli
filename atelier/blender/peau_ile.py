"""La peau des deux îles : de grandes écailles en relief, la mousse du dos, les touffes et les lianes qui en débordent.
Le jeu dessine les mêmes écailles au pixel près (tete_ile.gdshader) : la case CASE et le tirage « hasard » sont les mêmes des deux côtés."""

import numpy as np
from math import sin, cos, pi, radians
from sdf import V, grad

CASE = 3.3  # largeur d'une écaille, en mètres
f4 = np.float32
fract = lambda x: x - np.floor(x)


def hasard(c):
    """trois nombres de 0 à 1 par case ; le même calcul, en simple précision, que dans le shader"""
    q = fract(c.astype(f4) * np.array([0.1031, 0.1030, 0.0973], f4))
    q = q + (q[..., 0] * (q[..., 1] + f4(33.33)) + q[..., 1] * (q[..., 0] + f4(33.33)) + q[..., 2] * (q[..., 2] + f4(33.33)))[..., None]
    return fract(np.stack([(q[..., 0] + q[..., 1]) * q[..., 2], (q[..., 0] + q[..., 0]) * q[..., 1], (q[..., 1] + q[..., 0]) * q[..., 0]], -1))


def ecailles(P):
    """distance au joint le plus proche, dans le repère du jeu (x, z, -y)"""
    q = np.stack([P[:, 0], P[:, 2], -P[:, 1]], 1).astype(f4) / f4(CASE)
    b = np.floor(q)
    D = []
    for i in (-1, 0, 1):
        for j in (-1, 0, 1):
            for k in (-1, 0, 1):
                c = b + np.array([i, j, k], f4)
                D.append(np.linalg.norm(c + 0.15 + 0.7 * hasard(c) - q, axis=1))
    D = np.sort(np.stack(D, 1), 1)
    return (D[:, 1] - D[:, 0]) * CASE


pas = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))


def champs(P, n, f, O, dos, ventre, ombre, cime=99.0):
    """ce que le shader lit dans la couleur : la mousse, le ventre, l'ombre ; 0,5 est la limite, 1 vaut deux mètres de plus"""
    m = (n[:, 2] - 0.62) * 3.0 + (P[:, 2] - dos) * 0.35 + 0.5 * np.sin(P[:, 0] * 0.9) * np.sin(P[:, 1] * 0.7)
    m = m - np.maximum(P[:, 2] - cime, 0) * 1.1  # les oreilles restent nues
    for o in O:  # la mousse s'arrête au-dessus des paupières
        m = np.minimum(m, np.linalg.norm(P - o, axis=1) - 5.3)
    v = ventre - P[:, 2] + 0.25 * np.sin(P[:, 1] * 0.6)
    return np.clip(np.stack([0.5 + m / 4, 0.5 + v / 4, 0.5 + ombre(P) / 4], 1), 0, 1)


class Miroir:
    """tout ce qu'on y ajoute passe de l'autre côté de la tête"""

    def __init__(s, p):
        s.p = p

    def ajout(s, P, F, c, var=0.0, mat=None, uv=None):
        s.p.ajout(np.asarray(P, float) * V(-1, 1, 1), [tuple(f)[::-1] for f in F], c, var, mat, uv)


def tete_ile(p, tete, lo, hi, OE, dos, ventre, ombre, orbite, tons, graine, outils, cime=99.0):
    """la tête entière : la peau en relief, les deux orbites, puis ce qui pousse dessus"""
    PEAU = 0.0  # la matière « peau », lue par tete_ile.gdshader
    O = [OE, OE * V(-1, 1, 1)]
    calme = lambda P: np.min([pas(3.9, 5.6, np.linalg.norm(P - o, axis=1)) for o in O], 0)  # rien ne dépasse près des yeux

    def relief(P):
        n = grad(tete, P, 0.3)
        e = ecailles(P)
        C = champs(P, n, tete, O, dos, ventre, ombre, cime)
        m = pas(0.5, 0.62, C[:, 0])
        b = pas(0.5, 0.56, C[:, 1])
        h = 0.30 * pas(0.0, 0.75, e) * (1 - m) * (1 - 0.75 * b) + 0.42 * m
        return P + n * (h * calme(P))[:, None]

    couleur = lambda P: champs(P, grad(tete, P, 0.3), tete, O, dos, ventre, ombre, cime)
    p.dur = False  # on se tient sur la vraie forme
    garde = []

    def col(P):
        garde.append(P.copy())
        return couleur(P)

    k0 = len(p.P)
    p.forme(tete, lo, hi, 0.30, col, 62000, PEAU)
    p.P[k0] = relief(p.P[k0])
    for q, f in ((p, tete), (Miroir(p), lambda x: tete(x * V(-1, 1, 1)))):
        orbite(q, f, OE, lambda P, q=q: couleur(P * (V(-1, 1, 1) if q is not p else 1)), tons[0], tons[1], PEAU)
    # --- ce qui pousse : touffes, fleurs, buissons, lianes qui pendent du bord de la mousse
    g = np.random.default_rng(graine)
    P = garde[0]
    C = couleur(P)
    n = grad(tete, P, 0.3)
    S = relief(P)
    ordre = g.permutation(len(P))
    libre = np.min([np.linalg.norm(P - o, axis=1) for o in O], 0)

    def semer(masque, ecart, nb):
        L = []
        for i in ordre:
            if len(L) >= nb:
                break
            if masque[i] and all(np.linalg.norm(S[i] - S[j]) > ecart for j in L):
                L.append(i)
        return L

    haut = V(0, 0, 1)
    dessus = (C[:, 0] > 0.60) & (n[:, 2] > 0.75) & (libre > 6.2)
    bord = (C[:, 0] > 0.50) & (C[:, 0] < 0.60) & (libre > 5.6) & (n[:, 2] > 0.1)
    for i in semer(dessus, 1.1, 230):
        outils["touffe"](p, S[i], n[i], g, False)
    for i in semer(bord, 0.75, 170):
        outils["touffe"](p, S[i], n[i], g, True)
    for i in semer(dessus & (libre > 7.5) & (n[:, 2] > 0.86), 5.0, 7):
        outils["buisson"](p, S[i], g)
    for i in semer(dessus & (libre > 7.0), 2.6, 26):
        outils["fleur"](p, S[i], n[i], g)
    for i in semer(bord & (n[:, 2] < 0.75), 2.6, 16):
        outils["liane"](p, S[i], n[i], g, tete)
