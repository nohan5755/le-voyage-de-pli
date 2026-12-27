"""Commun à tous les décors : la classe Piece, les matières, les formes de base, la menuiserie des maisons et l'export.
Chaque sommet porte sa couleur, sa matière (dans l'alpha, voir MAT), le sens de sa matière, la lueur des vitres voisines et son ombre de contact.
La matière decor.gdshader dessine là-dessus les veines, l'enduit, les éclats de pierre et l'intérieur des fenêtres"""

from sdf import *
from math import sin, cos, pi, radians
from mathutils import Matrix
from mathutils.bvhtree import BVHTree
import time as _time
from ossature import capitales, chiffres, petites, signes
from trait import bande as _trait

nettoyer()
G = np.random.default_rng(3)
J = np.random.default_rng(2026)  # le tirage des petites irrégularités : à part, il ne décale rien d'autre
hx = lambda s: np.array([int(s[i : i + 2], 16) / 255 for i in (0, 2, 4)])
CREPI, PIERRE, BOIS, BOISF, TUILE, TEAL, ORR, VERRE, CREM, NUIT = map(
    hx, ("fff0d2", "b9b4c6", "a8693c", "6e4230", "ee6a4c", "1b8c9c", "ffc53d", "ffe08a", "fff6e2", "2b3a5c")
)
FER, FERC, LAITON, BRIQUE, LIERRE, LIERREC = map(hx, ("3d5480", "6f8cc0", "e9c46a", "e09a78", "4f9a4a", "86bf55"))
# la matière d'un sommet, lue par le jeu : uni, bois, enduit, pierre, fer, tissu, paille, vitre, verre de lampe
MAT = dict(uni=1.0, bois=0.9, enduit=0.8, pierre=0.7, fer=0.6, tissu=0.5, paille=0.4, vitre=0.3, lampe=0.2, feuille=0.1)


def deviner(c):
    """la matière d'une couleur, quand la pièce ne la donne pas : les bruns sont du bois, les mauves clairs de la pierre"""
    r, v, b = np.clip(c, 0, 1)
    h, l = max(r, v, b), min(r, v, b)
    s = (h - l) / (h + 1e-9)
    if np.linalg.norm(c / (c.max() + 1e-9) - VERRE) < 0.04:
        return MAT["lampe"]
    if r >= v >= b and 0.34 < s < 0.80 and h < 0.86 and 0.25 < (v - b) / (r - b + 1e-9) < 0.66:
        return MAT["bois"]
    if b >= r >= v - 0.02 and s < 0.16 and 0.45 < h < 0.90:
        return MAT["pierre"]
    if b > r and b > v and h < 0.62 and s > 0.35 and v < b * 0.78:
        return MAT["fer"]
    return MAT["uni"]


class Piece:
    dur = True  # fabriquer aussi « Nom_dur », la forme allégée que touchent les personnages

    def __init__(s, n, sol=True):
        s.n = n
        s.sol = sol  # la pièce est posée par terre : son pied reçoit une ombre
        s.P = []
        s.F = []
        s.C = []
        s.M = []
        s.U = []
        s.doux = []  # les grandes surfaces d'un seul tenant : leur ombre de contact est lissée
        s.gros = []  # les morceaux assez gros pour arrêter quelqu'un
        s.vitres = []  # [centre, normale, taille]
        s.feux = []  # les vraies lumières du soir
        s.pentes = []  # invisibles : elles font monter les escaliers en marchant
        s.debut = _time.time()
        s.k = 0

    def ajout(s, P, F, c, var=0.0, mat=None, uv=None):
        P = np.asarray(P, float)
        s.P.append(P)
        f0 = len(s.F)
        s.F += [tuple(int(i) + s.k for i in f) for f in F]
        c = np.asarray(c, float)
        s.C.append(np.broadcast_to(c if c.ndim == 2 else c * (1 + var * G.uniform(-1, 1)), (len(P), 3)))
        if mat is None:
            m = deviner(c.mean(0) if c.ndim == 2 else c)
        else:
            m = MAT[mat] if isinstance(mat, str) else mat
        s.M.append(np.broadcast_to(m, (len(P),)))
        t = np.sort(P.max(0) - P.min(0))
        if len(P) > 60 and t[1] > 0.5:
            s.doux.append((s.k, len(P), f0, len(s.F)))
        if np.linalg.norm(t) > 0.5 and t[1] > 0.07 and m > 0.15:
            s.gros.append((s.k, len(P), f0, len(s.F)))
        if uv is None:  # sans indication, la matière monte
            uv = np.stack([P[:, 2], P[:, 0] + P[:, 1]], 1) + J.uniform(0, 9, 2)
        s.U.append(np.asarray(uv, float))
        s.k += len(P)

    def bloc(s, c, b, col, r=0.03, R=None, ev=0.0, var=0.05, mat=None, jeu=None, arete=0.13):
        """boîte biseautée ; ev : évasement vers le haut ; jeu : irrégularité, d'office pour la pierre ; arete : l'arête prend un peu de lumière"""
        m = bmesh.new()
        bmesh.ops.create_cube(m, size=2)
        for v in m.verts:
            v.co = Vector((v.co.x * b[0], v.co.y * b[1], v.co.z * b[2]))
        rr = min(r, min(b) * 0.9)
        if r:
            bmesh.ops.bevel(m, geom=list(m.edges), offset=rr, segments=2 if rr > 0.013 else 1, profile=0.5, affect="EDGES")
        m.verts.index_update()
        P = np.array([v.co[:] for v in m.verts])
        F = [[v.index for v in f.verts] for f in m.faces]
        m.free()
        b_ = np.array(b, float)
        # le sens du fil : le long du plus grand côté
        g = int(np.argmax(b_))
        o = [i for i in range(3) if i != g]
        uv = np.stack([P[:, g], P[:, o[0]] + P[:, o[1]]], 1) + J.uniform(0, 9, 2)
        vif = ((np.abs(P) > b_ - rr * 0.6).sum(1) >= 2) if r else np.zeros(len(P), bool)
        k = 1 + ev * (P[:, 2] / b[2])
        P[:, 0] *= k
        P[:, 1] *= k
        col = np.asarray(col, float)
        q = deviner(col) if mat is None else (MAT[mat] if isinstance(mat, str) else mat)
        if jeu is None:
            jeu = 0.045 if q == MAT["pierre"] and r else 0.0
        if jeu:
            t = jeu * min(b_) * np.sin(P[:, [1, 2, 0]] / (b_[[1, 2, 0]] + 1e-6) * 2.1 + J.uniform(0, 6.28, 3)) + 0.4 * jeu * min(b_) * J.uniform(-1, 1, P.shape)
            P = P + t
        if R is not None:
            P = P @ np.asarray(R).T
        n = col * (1 + var * G.uniform(-1, 1))
        haut = 0.5 + 0.5 * np.clip(P[:, 2] / (np.abs(P[:, 2]).max() + 1e-9), -1, 1)
        C = np.clip(n[None] * (1 + vif * arete * (0.35 + 0.65 * haut))[:, None], 0, 1)
        s.ajout(P + np.array(c), F, C, 0, q, uv)

    def tour(s, c, prof, col, n=20, R=None, var=0.0, mat=None):
        """solide de révolution : prof=[(rayon,z)...] ; col unique ou par anneau"""
        a = np.arange(n) * 2 * pi / n
        P = np.concatenate([np.stack([r * np.cos(a), r * np.sin(a), np.full(n, z)], 1) for r, z in prof])
        uv = np.stack([P[:, 2], P[:, 0] + P[:, 1]], 1) + J.uniform(0, 9, 2)
        F = [
            (j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i)
            for j in range(len(prof) - 1)
            for i in range(n)
        ] + [tuple(range(n))[::-1], tuple((len(prof) - 1) * n + i for i in range(n))]
        if R is not None:
            P = P @ np.asarray(R).T
        s.ajout(P + np.array(c), F, np.repeat(np.array(col), n, 0) if isinstance(col, list) else col, var, mat, uv)

    def forme(s, f, lo, hi, pas, col, tris=None, mat=None):
        P, F = mailler(f, lo, hi, pas)
        o = objet("t", P, F, "t", tris, f)
        P = sommets(o)
        s.ajout(P, [tuple(q.vertices) for q in o.data.polygons], col(P) if callable(col) else col, 0.0, mat)
        bpy.data.objects.remove(o)

    def _ombre(s, P, portee):
        """l'ombre de contact : la part du ciel cachée par la pièce elle-même, tout près"""
        A = BVHTree.FromPolygons(P.tolist(), [f for f in s.F])
        N = np.zeros_like(P)
        for f in s.F:
            q = P[list(f)]
            n = np.zeros(3)
            for i in range(1, len(f) - 1):
                n += np.cross(q[i] - q[0], q[i + 1] - q[0])
            N[list(f)] += n
        mou = np.linalg.norm(N, axis=1) < 1e-7  # une feuille à deux faces n'a pas de côté : elle regarde le ciel
        N[mou] = (0, 0, 1.0)
        N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-12
        i = np.arange(14) + 0.5  # quatorze directions, réparties sur une demi-sphère
        t = np.arccos(np.sqrt(1 - i / 14 * 0.92))
        a = i * 2.39996
        D = np.stack([np.sin(t) * np.cos(a), np.sin(t) * np.sin(a), np.cos(t)], 1)
        X = np.cross(N, (0.31, 0.11, 0.94))
        X /= np.linalg.norm(X, axis=1, keepdims=True) + 1e-9
        Y = np.cross(N, X)
        R = (X[:, None] * D[None, :, :1] + Y[:, None] * D[None, :, 1:2] + N[:, None] * D[None, :, 2:]).reshape(-1, 3)
        z = np.full(len(R), portee)
        if s.sol:  # le sol
            h = np.repeat(P[:, 2], 14)
            b = (R[:, 2] < -0.05) & (h > -0.02)
            z[b] = np.minimum(z[b], h[b] / -R[b, 2])
        o = np.repeat(P + N * 0.012, 14, 0).tolist()
        rc = A.ray_cast
        for k, (a, d) in enumerate(zip(o, R.tolist())):
            t = rc(a, d, portee)[3]
            if t is not None and t < z[k]:
                z[k] = t
        O = 1 - (1 - np.clip(z, 0, portee) / portee).reshape(-1, 14).mean(1)
        for d, n, a, b in s.doux:  # quatorze rayons, c'est peu : sans ce lissage, un mur nu se couvre de taches en dents de scie
            E = np.array([(f[i], f[(i + 1) % len(f)]) for f in s.F[a:b] for i in range(len(f))]) - d
            E = np.concatenate([E, E[:, ::-1]])
            q = O[d : d + n].copy()
            m = np.bincount(E[:, 0], minlength=n) + 1e-9
            for _ in range(14):
                q = 0.4 * q + 0.6 * np.bincount(E[:, 0], q[E[:, 1]], minlength=n) / m
            O[d : d + n] = q
        return O

    def fin(s, angle=38, ombre=0.75):
        P = np.concatenate(s.P)
        o = objet(s.n, P, s.F, "decor")
        couleurs(o, np.concatenate([np.concatenate(s.C), np.concatenate(s.M)[:, None]], 1))
        W = np.zeros((len(P), 2))
        for c, n, t in s.vitres:  # ce que chaque vitre éclaire autour d'elle, le soir
            v = P - c
            d = np.linalg.norm(v, axis=1)
            devant = np.clip((v @ n) / 0.5 + 0.55, 0, 1)
            W[:, 0] += devant * np.exp(-((d / (0.75 + 1.3 * t)) ** 2)) * 0.9
        W[:, 0] = np.clip(W[:, 0], 0, 1)
        W[:, 1] = s._ombre(P, ombre) if ombre else 1.0
        W[:, 1] = np.where(np.concatenate(s.M) < 0.15, 0.55 + 0.45 * W[:, 1], W[:, 1])
        cartes(o, np.concatenate(s.U), W)
        o.data.set_sharp_from_angle(angle=radians(angle))
        if s.dur and s.gros and sum(b - a for _, _, a, b in s.gros) < 0.85 * len(s.F):
            Q, G_, k = [], [], 0
            for d, n, a, b in s.gros:
                Q.append(P[d : d + n])
                G_ += [tuple(i - d + k for i in f) for f in s.F[a:b]]
                k += n
            for q in s.pentes:
                Q.append(np.array(q))
                G_.append((k + 3, k + 2, k + 1, k))
                k += 4
            objet(s.n + "_dur", np.concatenate(Q), G_, "decor")
        for i, c in enumerate(s.feux):
            e = bpy.data.objects.new("%s_feu%d" % (s.n, i), None)
            e.location = tuple(c)
            bpy.context.collection.objects.link(e)
        print("PIECE", s.n, len(P), "points", round(_time.time() - s.debut, 1), "s", flush=True)
        return o


# --- petites fournitures
def bande(p, R, col, ferme=False, mat=None):
    """une peau tendue entre des rangées de points : R[i][j]"""
    R = np.asarray(R, float)
    n, m = R.shape[:2]
    F = [(i * m + j, i * m + (j + 1) % m, (i + 1) * m + (j + 1) % m, (i + 1) * m + j) for i in range(n - 1) for j in range(m if ferme else m - 1)]
    p.ajout(R.reshape(-1, 3), F, col, 0.0, mat)


CORDE = hx("e8cf9a")


def corde(p, P, r=0.028, col=CORDE, n=6, mat="paille"):
    """un cordage torsadé le long d'une ligne"""
    P = np.asarray(P, float)
    T = np.gradient(P, axis=0)
    T /= np.linalg.norm(T, axis=1)[:, None] + 1e-9
    U = np.cross(T, [0.13, 0.21, 0.97])
    U /= np.linalg.norm(U, axis=1)[:, None] + 1e-9
    W = np.cross(T, U)
    R, C = [], []
    for i, q in enumerate(P):
        for k in range(n):
            a = k * 2 * pi / n + i * 0.55
            R.append(q + (U[i] * cos(a) + W[i] * sin(a)) * r * (1.12 if k % 2 else 0.9))
            C.append(col * (1.0 if k % 2 else 0.80))
    m = len(P)
    F = [(i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k) for i in range(m - 1) for k in range(n)]
    F += [tuple(range(n))[::-1], tuple((m - 1) * n + k for k in range(n))]
    p.ajout(R, F, np.array(C), 0.0, mat)


def tige(p, P, r, col, n=6, mat=None):
    """un fil ou une branche lisse, d'épaisseur r (nombre, ou un par point)"""
    P = np.asarray(P, float)
    r = np.broadcast_to(r, (len(P),))
    T = np.gradient(P, axis=0)
    T /= np.linalg.norm(T, axis=1)[:, None] + 1e-9
    U = np.cross(T, [0.13, 0.21, 0.97])
    U /= np.linalg.norm(U, axis=1)[:, None] + 1e-9
    W = np.cross(T, U)
    a = np.arange(n) * 2 * pi / n
    R = np.stack([P[i] + (U[i] * np.cos(a)[:, None] + W[i] * np.sin(a)[:, None]) * r[i] for i in range(len(P))])
    m = len(P)
    F = [(i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k) for i in range(m - 1) for k in range(n)]
    F += [tuple(range(n))[::-1], tuple((m - 1) * n + k for k in range(n))]
    p.ajout(R.reshape(-1, 3), F, col, 0.0, mat)


def pendu(a, b, creux, n=12):
    t = np.linspace(0, 1, n)[:, None]
    P = V(*a) * (1 - t) + V(*b) * t
    P[:, 2] -= creux * 4 * (t * (1 - t))[:, 0]
    return P


def rond(c, r, n=14, dz=0.0, tours=1.0, dr=0.0):
    a = np.linspace(0, 2 * pi * tours, int(n * tours) + 1)
    k = np.linspace(0, 1, len(a))
    return np.stack([c[0] + (r + dr * k) * np.cos(a), c[1] + (r + dr * k) * np.sin(a), c[2] + dz * k], 1)


def volute(c, r, axe_x, axe_z, tours=1.6, sens=1, n=22, r1=0.12):
    """une spirale de ferronnier dans le plan (axe_x, axe_z)"""
    t = np.linspace(0, 1, n)
    a = t * tours * 2 * pi * sens
    q = r * (1 - (1 - r1) * t)
    return V(*c) + np.outer(q * np.cos(a), axe_x) + np.outer(q * np.sin(a), axe_z)


def clou(p, c, R=None, r=0.014, col=None):
    """une tête de clou bombée, tournée vers -y avant rotation"""
    Q = (np.eye(3) if R is None else np.asarray(R)) @ rot(90, 0, 0)
    p.tour(c, [(r, -0.004), (r * 0.9, 0.004), (r * 0.4, 0.009)], LAITON if col is None else col, 7, Q, mat="fer")


def ferrure(p, w, x0, x1, z, R, e=0.018, bout=True):
    """une penture de fer clouée, de x0 (gond) à x1 (pointe en fer de lance) ; w : repère de la porte"""
    s = 1 if x1 > x0 else -1
    l = abs(x1 - x0)
    p.bloc(w((x0 + x1) / 2, 0, z), (l / 2, 0.010, e), FER, 0.005, R)
    if bout:
        P = [w(x1, -0.011, z + e * 1.0), w(x1 + s * 0.035, -0.011, z + e * 1.9), w(x1 + s * 0.095, -0.011, z), w(x1 + s * 0.035, -0.011, z - e * 1.9), w(x1, -0.011, z - e * 1.0)]
        p.ajout(P, [tuple(range(5)) if s < 0 else tuple(range(5))[::-1]], FERC, mat="fer")
    for k in range(3):
        clou(p, w(x0 + (x1 - x0) * (0.14 + 0.33 * k), -0.011, z), R, 0.011)
    p.tour(w(x0 - s * 0.012, -0.004, z - 0.045), [(0.017, 0), (0.019, 0.045), (0.017, 0.09)], FERC, 8, mat="fer")


_SIGNES = None


def ecrire(p, texte, w, corps, col, gras=0.185, centre=True, mat="uni"):
    """du texte peint, dans les lettres du jeu ; w(x, z) : du plan de l'enseigne à l'espace. Renvoie la largeur"""
    global _SIGNES
    if _SIGNES is None or _SIGNES[0] != gras:
        _SIGNES = (gras, {**capitales(gras), **chiffres(gras), **petites(gras), **signes(gras)})
    S = _SIGNES[1]
    AC = {"é": ("e", "aigu"), "è": ("e", "grave"), "ê": ("e", "circonflexe"), "à": ("a", "grave"), "î": ("ı", "circonflexe"), "ô": ("o", "circonflexe"), "É": ("E", "aigu"), "Î": ("I", "circonflexe"), "Í": ("I", "aigu"), "Ó": ("O", "aigu"), "í": ("ı", "aigu"), "ó": ("o", "aigu"), "ä": ("a", "trema"), "ö": ("o", "trema"), "ü": ("u", "trema")}
    x, L = 0.0, []
    for ch in texte:
        if ch == " ":
            x += 0.36
            continue
        b, a = AC.get(ch, (ch, None))
        l = S[b][0]
        for t in S[b][1]:
            L += [[q + V(x, 0) for q in f] for f in _trait(t, gras, 0.12)[0]]
        if a:
            for t in S[a][1]:
                L += [[q + V(x + l / 2, 1.10 if b.isupper() else 0.86) for q in f] for f in _trait(t, gras * 0.8, 0)[0]]
        x += l + 0.13
    x -= 0.13
    o = x / 2 if centre else 0.0
    P, F = [], []
    for f in L:
        F.append(tuple(range(len(P), len(P) + len(f))))
        P += [w((q[0] - o) * corps, (q[1] - 0.5) * corps) for q in f]
    p.ajout(P, F, col, 0.0, mat)
    return x * corps


def deux_faces(p, P, F, C, mat="feuille", dos=0.86):
    """une peau mince visible des deux côtés ; les points sont doublés, sinon Blender retire la face du dessous"""
    P, C = np.asarray(P, float), np.asarray(C, float)
    C = np.broadcast_to(C, (len(P), 3))
    n = len(P)
    p.ajout(np.concatenate([P, P]), F + [tuple(i + n for i in f[::-1]) for f in F], np.concatenate([C, C * dos]), 0.0, mat)


def fleur(p, c, r, col, n=5, R=None, coeur=ORR):
    """une petite fleur ouverte : des pétales bombés et un cœur"""
    R = np.eye(3) if R is None else R
    P, F, C = [V(0, 0, 0)], [], [col * 0.80]
    for i in range(n):
        a = 2 * pi * i / n
        for da, q, z in ((-0.42, 0.55, 0.16), (-0.30, 0.95, 0.20), (0, 1.08, 0.12), (0.30, 0.95, 0.20), (0.42, 0.55, 0.16)):
            P.append(V(q * cos(a + da * 6.28 / n * 1.15), q * sin(a + da * 6.28 / n * 1.15), z))
            C.append(col * (1.0 if q > 0.9 else 0.90))
        k = 1 + i * 5
        F += [(0, k, k + 1), (0, k + 1, k + 2), (0, k + 2, k + 3), (0, k + 3, k + 4)]
    P = [V(*c) + R @ (q * r) for q in P]
    deux_faces(p, P, F, np.clip(np.array(C), 0, 1))
    p.tour(V(*c) + R @ V(0, 0, r * 0.06), [(r * 0.30, 0), (r * 0.24, r * 0.16), (0.0, r * 0.22)], coeur, 6, R, mat="feuille")


def feuillage(p, c, r, col, dirn, plie=0.35):
    """une feuille simple, pliée sur sa nervure, de longueur r dans la direction dirn"""
    d = np.asarray(dirn, float)
    d = d / (np.linalg.norm(d) + 1e-9)
    x = np.cross(d, (0.1, 0.2, 1.0))
    x /= np.linalg.norm(x) + 1e-9
    n = np.cross(x, d)
    P = [V(*c)]
    C = [col * 0.72]
    for t, l in ((0.35, 0.30), (0.70, 0.27), (1.0, 0.0)):
        for s in (-1, 1) if l else (0,):
            P.append(V(*c) + (d * t + x * s * l + n * (abs(s) * l * plie - 0.25 * t * t)) * r)
            C.append(col * (0.95 + 0.12 * t))
    for t in (0.35, 0.70):
        P.append(V(*c) + (d * t - n * 0.25 * t * t) * r)
        C.append(col * 0.84)
    F = [(0, 1, 6), (0, 6, 2), (1, 3, 7, 6), (6, 7, 4, 2), (3, 5, 7), (7, 5, 4)]
    deux_faces(p, P, F, np.clip(np.array(C), 0, 1))


def lierre(p, P, n, larg=0.22, r=(0.08, 0.13), nor=(0, -1, 0)):
    """un lierre qui grimpe le long d'une ligne, plaqué contre un mur de normale nor"""
    P = np.asarray(P, float)
    nor = V(*nor) / np.linalg.norm(nor)
    cote = np.cross(nor, (0, 0, 1.0))
    tige(p, P + nor * 0.015, np.linspace(0.016, 0.006, len(P)), BOISF * 0.9, 5)
    s = np.linspace(0, len(P) - 1.001, n)
    for i, t in enumerate(s):
        k = int(t)
        c = P[k] + (P[k + 1] - P[k]) * (t - k)
        l = larg * (1 - 0.55 * i / n)
        c = c + cote * J.uniform(-l, l) + V(0, 0, J.uniform(-0.08, 0.08)) + nor * J.uniform(0.02, 0.055)
        feuillage(p, c, J.uniform(*r), (LIERRE, LIERREC, LIERRE * 1.15)[i % 3], cote * J.uniform(-1, 1) + V(0, 0, -0.9) + nor * 0.5, 0.2)


# --- les toits
def sous_toit(L, W, z0, H, deb, x, y, fl=0.30):
    """hauteur juste sous les planches du toit, à l'aplomb de (x,y) : les murs s'arrêtent là"""
    v = np.clip(1 - np.abs(y) / (W + deb), 0, 1)
    u = np.abs(x) / ((L + deb) * (1 + 0.05 * v))
    return z0 - 0.30 + (H + 0.30) * (0.30 * v + 0.70 * v**1.9) + fl * u * u * v + 0.10 * u * u - 0.13


def toit(p, L, W, z0, H, col, deb=0.55, rangs=9, larg=0.42, fl=0.30):
    """toit courbe à deux pans, couvert de tuiles écaille, ses rives et ses chevrons ; faîte selon X"""
    LL = L + deb
    WW = W + deb

    def S(u, v, s, e=0.0):
        z = z0 - 0.30 + (H + 0.30) * (0.30 * v + 0.70 * v**1.9) + fl * u * u * v + 0.10 * u * u
        return np.array([u * LL * (1 + 0.05 * v), s * WW * (1 - v), z + e])

    for s in (1, -1):
        n, m = 12, 9
        P = [S(i / n * 2 - 1, j / m, s, e) for e in (-0.02, -0.14) for j in range(m + 1) for i in range(n + 1)]
        q = (n + 1) * (m + 1)
        F = []
        for j in range(m):
            for i in range(n):
                a = j * (n + 1) + i
                f = (a, a + 1, a + n + 2, a + n + 1)
                F += [f if s < 0 else f[::-1], tuple(x + q for x in (f[::-1] if s < 0 else f))]
        for i in range(n):
            f = (i, i + q, i + 1 + q, i + 1)
            F.append(f if s < 0 else f[::-1])
        for i, g in ((0, 1), (n, -1)):
            for j in range(m):
                a = j * (n + 1) + i
                f = (a, a + n + 1, a + n + 1 + q, a + q)
                F.append(f if (s < 0) == (g > 0) else f[::-1])
        uv = np.stack([np.array(P)[:, 1] * 1.3, np.array(P)[:, 0]], 1)
        p.ajout(P, F, BOISF, 0.0, "bois", uv)
        nb = int(2 * LL / larg)
        for r in range(rangs):
            v0 = r / rangs - 0.012
            v1 = (r + 1.35) / rangs
            for i in range(nb + (r % 2)):
                uc = (i + 0.5 - (r % 2) * 0.5) / nb * 2 - 1
                du = 0.955 / nb
                pts = []
                dv = J.uniform(-0.05, 0.05)  # posées à la main : aucune n'est tout à fait à sa place
                for a, b in ((-1, 1.0), (0, 1.0), (1, 1.0), (1, 0.28), (0.72, 0.08), (0, -0.02), (-0.72, 0.08), (-1, 0.28)):
                    u = np.clip(uc + a * du, -1.02, 1.02)
                    v = v0 + (v1 - v0) * (b + dv * (b < 0.5))
                    pts.append((u, min(v, 1.0), b, a))
                # bombée au milieu, comme une vraie écaille
                P = [S(u, v, s, 0.035 + 0.055 * (1 - b) + 0.022 * (1 - a * a) * (b < 0.95)) for u, v, b, a in pts] + [S(u, v, s, -0.03) for u, v, b, a in pts]
                k = len(pts)
                F = [(1, 2, 3, 4, 5), (0, 1, 5, 6, 7)] if s > 0 else [(5, 4, 3, 2, 1), (7, 6, 5, 1, 0)]
                for q in range(k):
                    f = (q, (q + 1) % k, k + (q + 1) % k, k + q)
                    F.append(f[::-1] if s > 0 else f)
                t = col * (1 + G.uniform(-0.09, 0.07)) * (1.0 - 0.10 * (1 - r / rangs))
                if J.random() < 0.07:
                    t = t * J.choice([0.84, 1.10])
                t = np.clip(t + np.array([0, 0.02, 0.02]) * G.uniform(-1, 1), 0, 1)
                # sombre sous la rangée du dessus, claire au bord arrondi
                C = np.array([t * (0.92 if b > 0.9 else (1.06 if b > 0.2 else 1.17)) for _, _, b, _ in pts] + [t * 0.72] * k)
                p.ajout(P, F, np.clip(C, 0, 1), 0.0, "uni")
    # le faîte : des tuiles rondes qui se chevauchent
    n = 12
    for i in range(n):
        u = (i + 0.5) / n * 2 - 1
        a = S(u - 1 / n, 1, 1)
        b = S(u + 1 / n, 1, 1)
        d = (b - a) / np.linalg.norm(b - a)
        l = np.linalg.norm(b - a)
        t = np.degrees(np.arctan2(d[2], d[0]))
        R, ton = rot(0, -t, 0), col * (0.86 + 0.05 * (i % 2)) * J.uniform(0.96, 1.04)
        w = np.linspace(-0.25 * pi, 1.25 * pi, 9)
        L_ = []
        for x, r in ((-0.54, 0.125), (0.40, 0.14), (0.52, 0.155), (0.54, 0.13)):
            L_.append([(a + b) / 2 + V(0, 0, 0.02) + R @ V(x * l, r * cos(q), r * sin(q)) for q in w])
        bande(p, L_, np.repeat(np.clip([ton * 0.8, ton, ton * 1.12, ton * 0.9], 0, 1), 9, 0), mat="uni")
    # les rives : une planche de bois qui suit la courbe du pignon, et son filet clair
    for g in (1, -1):
        for s in (1, -1):
            v = np.linspace(-0.015, 0.985, 13)
            Q = np.array([S(g * 1.012, x, s) for x in v])
            for e0, e1, x0, ton in ((-0.235, 0.02, 0.05, BOISF * 1.18), (0.0, 0.055, 0.075, BOISF * 1.55)):
                R = [[q + V(g * -0.03, 0, e0), q + V(g * x0, 0, e0), q + V(g * x0, 0, e1), q + V(g * -0.03, 0, e1)] for q in Q]
                bande(p, R if g * s > 0 else [q[::-1] for q in R], ton, True, "bois")
        e = S(g, 1, 1)
        p.tour(e + np.array([g * 0.05, 0, 0.1]), [(0.02, -0.05), (0.10, 0.02), (0.12, 0.12), (0.07, 0.22), (0.035, 0.27), (0.045, 0.30), (0.0, 0.34)], ORR, 12)
    # les bouts de chevrons, sous l'égout
    nc = max(4, int(2 * L / 0.62)) if W > 1.0 else 0
    for s in (1, -1):
        for i in range(nc):
            u = (-L + 0.18 + (2 * L - 0.36) * i / (nc - 1)) / LL
            a, b = S(u, 0.03, s, -0.20), S(u, 0.03 + 0.42 / WW, s, -0.20)
            d = b - a
            p.bloc((a + b) / 2, (0.045, np.linalg.norm(d) / 2, 0.05), BOISF * 1.25, 0.012, rot(np.degrees(np.arctan2(d[2], d[1])), 0, 0))
    return S


# --- les ouvertures
def mur_devant(p, c, R):
    """rend f(x, z) : jusqu'où la pièce déjà construite avance devant ce point du mur (négatif : vers le dehors)"""
    A = BVHTree.FromPolygons(np.concatenate(p.P).tolist(), p.F)
    d = tuple(R @ V(0, 1, 0))

    def f(x, z):
        t = A.ray_cast(tuple(np.array(c) + R @ V(x, -1.6, z)), d, 2.7)[3]
        return 9.0 if t is None else t - 1.6

    return f


def plancher(p, r, z, ep, larg, col, axe=0):
    """un plancher rond : chaque lame est taillée sur le cercle, et un cerclage de bois tient le bord"""
    n = int(np.ceil(2 * r / larg))
    larg = 2 * r / n
    for i in range(n):
        a, b = -r + i * larg + 0.007, -r + (i + 1) * larg - 0.007
        T = np.linspace(a, b, 7)
        X = np.sqrt(np.maximum(r * r - T * T, 0.0))
        B = [(x, t) for x, t in zip(X, T)] + [(-x, t) for x, t in zip(X[::-1], T[::-1])]
        if axe:  # les lames vont dans l'autre sens
            B = [(t, -x) for x, t in B]
        g = np.array(B)
        m = g.mean(0)
        k = len(B)
        c = np.clip(col * J.uniform(0.96, 1.16), 0, 1)
        P = [(x, y, z - ep) for x, y in g] + [(x, y, z + ep - 0.007) for x, y in g] + [(*(m + (q - m) * (1 - 0.007 / max(np.linalg.norm(q - m), 0.05))), z + ep) for q in g]
        F = [(j * k + q, j * k + (q + 1) % k, j * k + k + (q + 1) % k, j * k + k + q) for j in range(2) for q in range(k)] + [tuple(range(2 * k, 3 * k)), tuple(range(k))[::-1]]
        d = J.uniform(0, 9, 2)
        p.ajout(P, F, np.concatenate([np.repeat([c * 0.86], k, 0), np.repeat([np.clip(c * 1.1, 0, 1)], k, 0), np.repeat([c], k, 0)]), 0, "bois", [(q[1 - axe * 1] if axe else q[0], q[0] if axe else q[1]) + d for q in np.array(P)[:, :2]])
    s = 0.045  # le cerclage
    p.tour((0, 0, z), [(r - 0.02, -ep - 0.03), (r + s, -ep - 0.03), (r + s + 0.012, 0.0), (r + s, ep + 0.012), (r + 0.005, ep + 0.016), (r - 0.02, ep - 0.01)], BOISF * 1.25, 48)


def fenetre(p, c, axe, l=0.34, h=0.42, volets=TEAL, fleurs=True, rideau=None):
    """fenêtre sur un mur ; axe : direction sortante. Dormant, croisée, appui, volets à persiennes, jardinière"""
    a = np.degrees(np.arctan2(axe[1], axe[0])) + 90
    R = rot(0, 0, a)
    # ce qui dépasse déjà du mur à cet endroit : une fenêtre n'y entre jamais, et ses volets s'ouvrent juste assez pour l'éviter
    dehors = mur_devant(p, c, R)
    y0 = min([0.0] + [dehors(x, z) + 0.045 for x in np.linspace(-l, l, 7) for z in np.linspace(-h, h, 7)])
    c = np.array(c) + R @ V(0, max(y0, -1.3), 0)
    dehors = mur_devant(p, c, R)
    w = lambda x, y, z: np.array(c) + R @ np.array([x, y, z])
    # la vitre : un seul panneau, le jeu y peint les rideaux, la pièce et les reflets
    g = J.integers(1, 60)
    Q = [(-l, -h), (l, -h), (l, h), (-l, h)]
    p.ajout([w(x, -0.062, z) for x, z in Q], [(0, 1, 2, 3)], VERRE, 0.0, "vitre", [(g * 2 + (x / l + 1) / 2, (z / h + 1) / 2) for x, z in Q])
    p.vitres.append((w(0, -0.10, 0), R @ V(0, -1, 0), (l + h) / 2))
    p.bloc(w(0, 0.0, 0), (l + 0.07, 0.055, h + 0.07), BOISF * 0.8, 0, R)
    for s in (1, -1):
        p.bloc(w(s * (l + 0.028), -0.075, 0), (0.042, 0.050, h + 0.03), BOISF * 1.12, 0.012, R)
    p.bloc(w(0, -0.085, h + 0.045), (l + 0.105, 0.066, 0.048), BOISF * 1.25, 0.014, R)
    p.bloc(w(0, -0.100, h + 0.105), (l + 0.135, 0.088, 0.018), BOISF * 1.5, 0.008, R)
    # la croisée
    b = 0.017
    p.bloc(w(0, -0.078, 0), (b, 0.020, h), BOISF * 1.35, 0.006, R)
    p.bloc(w(0, -0.078, 0.05 * h / 0.42), (l, 0.018, b), BOISF * 1.35, 0.006, R)
    for s in (1, -1):
        p.bloc(w(s * (l - 0.012), -0.074, 0), (0.014, 0.014, h), BOISF * 1.35, 0.004, R)
    # l'appui
    p.bloc(w(0, -0.115, -h - 0.045), (l + 0.13, 0.105, 0.036), PIERRE * 1.06, 0.014, R)
    # les volets : un cadre, ses lames, deux pentures
    n = max(3, int(round(h * 2 / 0.105)) - 1)
    for s in (1, -1):
        # un volet s'ouvre vers le dehors : son bout s'écarte du mur
        ang = 7 + J.uniform(0, 11)
        while ang < 78 and any(
            dehors(s * (l + 0.075 + x * cos(radians(ang))), z) < -0.085 - x * sin(radians(ang)) + 0.045
            for x in (0.08, 0.16, 0.25, 0.335)
            for z in np.linspace(-h - 0.04, h + 0.04, 6)
        ):
            ang += 3
        print("VOLET", p.n, "décalé de", round(-max(y0, -1.3), 2), "ouvert à", round(ang), flush=True)
        ang *= -s
        Rv = R @ rot(0, 0, ang)
        o = w(s * (l + 0.075), -0.085, 0)
        v = lambda x, y, z: o + Rv @ np.array([s * x, y, z])
        for x in (0.030, 0.305):
            p.bloc(v(x, 0, 0), (0.030, 0.021, h + 0.045), volets * 1.04, 0.008, Rv)
        for z in (-h - 0.012, 0.03, h + 0.012):
            p.bloc(v(0.167, 0, z), (0.115, 0.019, 0.033), volets, 0.007, Rv)
        for i in range(n):
            z = -h + 0.055 + (2 * h - 0.11) * (i + 0.5) / n
            if abs(z - 0.03) < 0.045:
                continue
            p.bloc(v(0.167, 0.002, z), (0.112, 0.006, 0.034), volets * (0.90 if i % 2 else 0.95), 0, Rv @ rot(-32, 0, 0))
        for z in (-h * 0.62, h * 0.62):
            p.bloc(v(0.085, -0.023, z), (0.085, 0.005, 0.012), FER, 0.003, Rv)
            clou(p, v(0.14, -0.028, z), Rv, 0.008)
    if fleurs:
        # la jardinière : trois lattes, deux équerres, des fleurs et leurs feuilles qui débordent
        zb = -h - 0.17
        for i in range(2):
            p.bloc(w(0, -0.335, zb - 0.04 + i * 0.082), (l + 0.10, 0.014, 0.038), BOIS * (1.0 + 0.12 * i), 0.008, R)
        for s in (1, -1):
            p.bloc(w(s * (l + 0.09), -0.215, zb), (0.014, 0.125, 0.078), BOIS * 0.92, 0.008, R)
            p.bloc(w(s * l * 0.62, -0.20, zb - 0.105), (0.018, 0.11, 0.018), FER, 0.004, R)
        p.bloc(w(0, -0.215, zb - 0.01), (l + 0.08, 0.115, 0.06), hx("5b3d34"), 0, R, mat="uni")
        tons = [hx(q) for q in ("ff7f9e", "ffd45a", "ff9f6a", "ffffff", "b48ae0", "ff5f7a")]
        k = J.integers(0, 6)
        nf = max(5, int(l * 19))
        for i in range(nf * 3):
            x = -l - 0.05 + (2 * l + 0.10) * (i + J.uniform(0, 1)) / (nf * 3)
            y = -0.215 + J.uniform(-0.09, 0.07)
            devant = i % 3 == 0
            feuillage(p, w(x, y - (0.09 if devant else 0), zb + 0.07), J.uniform(0.09, 0.14), (LIERRE, LIERREC, hx("5fae4a"))[i % 3], R @ V(J.uniform(-0.7, 0.7), -1.0 if devant else J.uniform(-0.6, 0.5), -0.5 if devant else 0.8))
        for i in range(nf):
            x = -l + 2 * l * (i + 0.5) / nf + J.uniform(-0.02, 0.02)
            q = w(x, -0.225 + 0.075 * ((i % 2) * 2 - 1) * 0.6 - 0.02, zb + 0.125 + 0.045 * (i % 2) + J.uniform(-0.01, 0.02))
            fleur(p, q, J.uniform(0.050, 0.064), tons[(k + i * 2 + i // 3) % 6], 5, R @ rot(J.uniform(20, 55), J.uniform(-20, 20), 0), ORR if (k + i) % 6 != 1 else hx("b0623a"))


# sous le pied de chaque porte, le sol le plus bas que rencontrent les exemplaires posés sur les îles (mesuré par l'essai « seuils »)
SEUILS = {"Relais": 0.36, "Maison": 0.69, "Maison2": 0.59, "Moulin": 0.13, "Mairie": 0.64, "Maison3": 0.55, "Maison4": 0.42, "Maison5": 0.34, "Boulangerie": 0.52, "MaisonPli": 0.53}
SEUILS |= {"Cabanon": 0.57, "Citrouillette": 0.48, "Gland": 0.44, "Bolet": 0.33, "Bergerie": 0.96}


def decaler(p, n, d):
    """déplace tout ce qui a été ajouté à la pièce depuis le morceau n"""
    for i in range(n, len(p.P)):
        p.P[i] = p.P[i] + V(*d)


def perron(p, w, R, l, creux):
    """des marches de pierre pleines, de la porte jusqu'au sol : le palier est déjà posé, chacune descend sous terre"""
    e = [g.bit_generator.state for g in (G, J)]  # un tirage à part : les irrégularités du reste de la maison ne bougent pas
    n = max(1, int(np.ceil((creux + 0.13) / 0.215)))
    h = (creux + 0.13) / n
    for k in range(1, n):
        haut, y, large = 0.13 - k * h, -0.70 - 0.27 * (k - 0.5), l * (1.28 + 0.13 * k)
        bas = -creux - 0.30
        for s, q in ((-1, 0.56 if k % 2 else 0.44), (1, 0.44 if k % 2 else 0.56)):  # deux pierres, le joint alterne
            m = s * large * (1 - q)
            p.bloc(w(m, y, (haut + bas) / 2), (large * q - 0.006, 0.165, (haut - bas) / 2), PIERRE * (1.03 - 0.035 * ((k + (s > 0)) % 2)), 0.034, R, var=0.03, jeu=0.02)
    if n > 1:  # du nez du palier jusque sous terre, en suivant le nez des marches
        y, z, x = -0.70, 0.135, l * 1.30
        f = (z + creux + 0.30) / (h / 0.27)
        p.pentes.append([w(-x, y, z), w(x, y, z), w(x, y - f, -creux - 0.30), w(-x, y - f, -creux - 0.30)])
    for g, v in zip((G, J), e):
        g.bit_generator.state = v


def porte(p, c, axe, l=0.46, h=0.80, col=TEAL, hublot=True):
    """porte en plein cintre : planches, encadrement de pierres taillées, pentures, heurtoir, seuil et paillasson"""
    a = np.degrees(np.arctan2(axe[1], axe[0])) + 90
    R = rot(0, 0, a)
    w = lambda x, y, z: np.array(c) + R @ np.array([x, y, z])
    hz = h * 1.15  # naissance du cintre
    # le fond, dans l'ombre
    T = np.linspace(0, pi, 15)
    B = [(-l, 0), (l, 0)] + [(l * cos(t), hz + l * sin(t)) for t in T]
    p.ajout([w(x, -0.055, z) for x, z in B], [tuple(range(len(B)))], col * 0.45, 0.0, "uni")
    # les planches, une à une, coupées par le cintre
    n = 5
    for i in range(n):
        x0, x1 = -l + 2 * l * i / n + 0.006, -l + 2 * l * (i + 1) / n - 0.006
        X = np.linspace(x0, x1, 5)
        haut = [(x, hz + np.sqrt(max(0.0, (l * 0.985) ** 2 - x * x))) for x in X[::-1]]
        O = [(x0, 0.01), (x1, 0.01)] + haut
        k = len(O)
        e = 0.13 + J.uniform(-0.006, 0.006)
        ton = col * J.uniform(0.92, 1.07)
        m = np.mean(O, 0)
        I = [((x - m[0]) * 0.90 + m[0], (z - m[1]) * 0.985 + m[1]) for x, z in O]
        P = [w(x, -e + 0.012, z) for x, z in O] + [w(x, -e, z) for x, z in I] + [w(x, -0.04, z) for x, z in O]
        F = [tuple(range(k, 2 * k))] + [(j, (j + 1) % k, k + (j + 1) % k, k + j) for j in range(k)] + [(2 * k + j, 2 * k + (j + 1) % k, (j + 1) % k, j) for j in range(k)]
        uv = [(z, x) for x, z in O + I + O] + J.uniform(0, 9, 2)
        C = np.concatenate([np.tile(ton * 1.10, (k, 1)), np.tile(ton, (k, 1)), np.tile(ton * 0.6, (k, 1))])
        p.ajout(P, F, np.clip(C, 0, 1), 0.0, "bois", uv)
    # l'encadrement : piédroits et claveaux
    for s in (-1, 1):
        z = 0.0
        for k in range(3):
            d = hz / 3
            q = 0.105 if k % 2 else 0.135
            p.bloc(w(s * (l + q - 0.01), -0.065, z + d / 2), (q, 0.115 + 0.012 * (k % 2), d / 2 - 0.008), PIERRE * (1.02 - 0.05 * (k % 2)), 0.026, R, var=0.05)
            z += d
    m = 9
    for i in range(m):
        t = (i + 0.5) / m * pi
        cle = i == m // 2
        q = 0.150 if cle else 0.115
        r = l + q - 0.01
        p.bloc(w(r * cos(t), -0.07 - (0.03 if cle else 0), hz + r * sin(t)), ((l + q) * pi / m / 2 * 0.97, 0.12, q), PIERRE * (1.10 if cle else 1.0 - 0.05 * (i % 2)), 0.026, R @ rot(0, 90 - np.degrees(t), 0), var=0.05)
    # pentures, poignée, fente à lettres, hublot
    W_ = lambda x, y, z: w(x, y - 0.142, z)
    for z in (h * 0.30, h * 1.12):
        ferrure(p, W_, -l * 0.94, l * 0.28, z, R, 0.020)
    p.bloc(W_(l * 0.66, 0, h * 0.74), (0.036, 0.008, 0.085), LAITON * 0.92, 0.006, R, mat="fer")
    tige(p, [W_(l * 0.66 + 0.042 * sin(t), -0.03 - 0.006 * cos(t), h * 0.70 - 0.042 * cos(t)) for t in np.linspace(0, 2 * pi, 13)], 0.010, LAITON * 1.08, 6, "fer")
    p.tour(W_(l * 0.66, -0.004, h * 0.755), [(0.022, 0), (0.024, 0.014), (0.012, 0.030)], LAITON, 9, R @ rot(90, 0, 0), mat="fer")
    if hublot and h > 0.7:
        r, z = l * 0.27, hz + l * 0.18
        p.ajout([W_(0, -0.004, z)] + [W_(r * cos(t), -0.004, z + r * sin(t)) for t in np.linspace(0, 2 * pi, 17)[:-1]], [(0, 1 + i, 1 + (i + 1) % 16) for i in range(16)], VERRE, 0.0, "lampe")
        for i in range(10):
            t = (i + 0.5) / 10 * 2 * pi
            p.bloc(W_((r + 0.012) * cos(t), -0.010, z + (r + 0.012) * sin(t)), (0.020, 0.016, r * 0.36), LAITON * (0.95 + 0.08 * (i % 2)), 0.005, R @ rot(0, -np.degrees(t), 0), mat="fer")
        p.bloc(W_(0, -0.008, z), (0.008, 0.008, r), LAITON * 0.9, 0, R, mat="fer")
        p.bloc(W_(0, -0.008, z), (r, 0.008, 0.008), LAITON * 0.9, 0, R, mat="fer")
        p.vitres.append((W_(0, -0.05, z), R @ V(0, -1, 0), 0.18))
    p.bloc(W_(-0.03, 0, h * 0.70), (0.10, 0.006, 0.030), LAITON, 0.005, R, mat="fer")
    p.bloc(W_(-0.03, -0.006, h * 0.70), (0.078, 0.003, 0.009), NUIT, 0, R)
    # le seuil : deux pierres usées, un paillasson
    creux = SEUILS.get(p.n, 0.0)
    fond = (creux + 0.30) / 2 if creux else 0.0  # le palier est plein, jusque sous terre
    p.bloc(w(-0.17 * l / 0.46, -0.38, 0.055 - fond), (l * 0.86, 0.34, 0.075 + fond), PIERRE * 1.02, 0.035, R, var=0.03, jeu=0.02 if fond else None)
    p.bloc(w(l * 0.93, -0.36, 0.045 - fond), (l * 0.42, 0.31, 0.072 + fond), PIERRE * 0.94, 0.035, R @ rot(0, 0, 3), var=0.03, jeu=0.02 if fond else None)
    if creux:
        perron(p, w, R, l, creux)
    p.bloc(w(0, -0.34, 0.134), (l * 0.60, 0.16, 0.012), hx("c9925a"), 0.006, R @ rot(0, 0, J.uniform(-5, 5)), mat="paille")
    for s in (-1, 1):
        p.bloc(w(0, -0.34 + s * 0.115, 0.1465), (l * 0.52, 0.012, 0.002), TUILE, 0, R, mat="paille")


# --- les murs
def murs(p, L, W, H, Ht, deb=0.55, col=CREPI, z0=0.35, nu=False):
    """quatre murs d'enduit sur un soubassement de pierres, chaînes d'angle, colombage du pignon ; nu : sans briques apparentes ni lierre"""
    bois = deviner(np.asarray(col, float)) == MAT["bois"]
    p.bloc((0, 0, z0 * 0.5 - 0.34), (L + 0.03, W + 0.03, z0 * 0.5 + 0.30), PIERRE * 0.80, 0.02, jeu=0)
    # le soubassement : des moellons inégaux, une assise large et une assise fine
    for ax, E, B in ((0, L + 0.06, W + 0.06), (1, W + 0.06, L + 0.06)):
        for s in (-1, 1):
            for z, ht, pas in ((z0 * 0.42 - 0.10, z0 * 0.42 + 0.06, 0.62), (z0 - 0.045, 0.072, 0.80)):
                n = max(2, int(round(2 * E / pas)))
                X = np.concatenate([[0], np.cumsum(J.uniform(0.75, 1.25, n))])
                X = X / X[-1] * 2 * E - E
                for i in range(n):
                    m, d = (X[i] + X[i + 1]) / 2, (X[i + 1] - X[i]) / 2 - 0.010
                    e = 0.075 + J.uniform(-0.012, 0.016)
                    q = (m, s * (B - 0.01), z) if ax == 0 else (s * (B - 0.01), m, z)
                    b = (d, e, ht) if ax == 0 else (e, d, ht)
                    p.bloc(q, b, PIERRE * J.uniform(0.92, 1.07) + V(0.012, 0.0, -0.01) * J.uniform(-1, 1), 0.030, var=0.0)
    k = 1.06
    Z = lambda x, y: sous_toit(L, W, H, Ht, deb, x, y)
    bas = float(Z(0, W * k)) - 0.05

    def pan(a, b, n):
        """un mur de a vers b : base droite, haut qui épouse le dessous du toit ; assez de points pour porter ombres et taches"""
        P, U, C, F = [], [], [], []
        a, b = np.array(a, float), np.array(b, float)
        lg = np.linalg.norm(b - a)
        m = 7
        for i in range(n + 1):
            x, y = a + (b - a) * i / n
            hh = float(Z(x * k, y * k))
            for j in range(m + 1):
                t = j / m
                z = z0 + (hh - z0) * t
                e = 1 + (k - 1) * min(1.0, (z - z0) / max(bas - z0, 1e-3))
                P.append((x * e, y * e, z))
                U.append((z, lg * i / n))
                sali = np.exp(-((z - z0) / 0.30) ** 2) * (0.6 + 0.4 * sin(i * 2.7 + x * 3))
                C.append(np.clip(col * (1 - 0.13 * sali) + V(-0.02, 0.0, -0.03) * sali, 0, 1))
        for i in range(n):
            for j in range(m):
                q = i * (m + 1) + j
                F.append((q, q + m + 1, q + m + 2, q + 1))
        p.ajout(P, F, np.array(C), 0.0, "bois" if bois else "enduit", U)

    pan((-L, -W), (L, -W), 14)
    pan((L, -W), (L, W), 18)
    pan((L, W), (-L, W), 14)
    pan((-L, W), (-L, -W), 18)
    hc = float(Z(0, W * k + 0.22)) - 0.04
    pout = W * 1.05
    while Z(L * 1.055, pout) < H + 0.10:
        pout -= 0.02
    for a in (1, -1):
        for b in (1, -1):
            nq = 6
            for i in range(nq):
                q = i / (nq - 1)
                p.bloc(
                    (a * L * (1 + 0.06 * q * 0.8), b * W * (1 + 0.06 * q * 0.8), z0 + 0.10 + (hc - 0.12 - z0 - 0.10) * q),
                    (0.19 if i % 2 else 0.27, 0.27 if i % 2 else 0.19, (hc - z0) / nq * 0.47),
                    PIERRE * J.uniform(0.95, 1.05),
                    0.045,
                    var=0.06,
                )
        haut = float(Z(L * 1.06, 0.08)) - 0.03
        x = a * L * 1.055
        # le colombage : entrait, poinçon, deux écharpes, et les chevilles
        p.bloc((x, 0, H + 0.02), (0.085, pout, 0.09), BOISF * 1.1, 0.022)
        p.bloc((a * L * 1.06, 0, (H + haut) / 2), (0.07, 0.08, (haut - H) / 2), BOISF * 1.1, 0.02)
        zt = H + (haut - H) * 0.52
        for s in (-1, 1):
            yb = pout * 0.74
            dy, dz = yb - 0.06, zt - H - 0.08
            while Z(L * 1.06, yb) < H + 0.26:
                yb -= 0.03
                dy = yb - 0.06
            if dy > 0.25:
                p.bloc((x, s * (0.06 + dy / 2), H + 0.10 + dz / 2), (0.055, np.hypot(dy, dz) / 2, 0.055), BOISF * 1.2, 0.015, rot(-s * np.degrees(np.arctan2(dz, dy)), 0, 0))
        for y in (0, pout * 0.82, -pout * 0.82):
            p.tour((x + a * 0.08, y, H + 0.02), [(0.026, 0), (0.024, a * 0.018), (0.010, a * 0.026)], BOIS * 1.25, 8, rot(0, 90, 0))
        # l'about des sablières dépasse sous le toit
        for s in (-1, 1):
            p.bloc((a * (L * 1.05 + 0.10), s * W * 1.0, hc - 0.02), (0.16, 0.075, 0.075), BOISF * 1.25, 0.018)
    if nu or bois:
        return
    # l'enduit s'est écaillé par endroits : quelques briques dessous
    for f in range(3):
        cote = [(1, 1), (0, -1), (0, 1), (1, -1)][(f + int(L * 7)) % 4]
        s = J.choice([-1, 1])
        u0 = s * ((W if cote[0] else L) - 0.62)
        zc = z0 + J.uniform(0.18, 0.40) if f % 2 else H * 0.72
        for r in range(3):
            for i in range(3 - (r + f) % 2):
                u = u0 + (i - 1) * 0.21 + 0.10 * (r % 2) + J.uniform(-0.01, 0.01)
                z = zc + (r - 1) * 0.10
                e = 1 + 0.06 * min(1, (z - z0) / max(bas - z0, 1e-3))
                q = (cote[1] * (L * e + 0.004), u, z) if cote[0] else (u, cote[1] * (W * e + 0.004), z)
                b = (0.022, 0.092, 0.040) if cote[0] else (0.092, 0.022, 0.040)
                p.bloc(q, b, BRIQUE * J.uniform(0.86, 1.10), 0.010, var=0.0, mat="pierre")
    # un pied de lierre à un angle
    s = J.choice([-1, 1])
    q = np.linspace(0, 1, 9)
    hl = J.uniform(0.55, 0.9) * (H - z0)
    lierre(p, [(-L * (1 + 0.05 * t) + 0.42 + 0.18 * sin(t * 5), s * (W * (1 + 0.06 * t) + 0.012), 0.05 + hl * t + z0 * 0.2) for t in q], 58, 0.34, nor=(0, s, 0))


def cheminee(p, x, y, z, h):
    """quatre assises de pierres, un couronnement, un mitron de terre cuite"""
    n = 5
    b0 = 0.255
    p.bloc((x, y, z), (b0 - 0.03, b0 - 0.03, h), PIERRE * 0.72, 0.0, jeu=0)
    for j in range(n):
        zz = z - h + 2 * h * (j + 0.5) / n
        b = b0 * (1.05 - 0.10 * j / n)
        # deux faces longues, deux faces courtes, et l'inverse à l'assise suivante
        for e in (0, 1):
            long = b + 0.022 if (j + e) % 2 else b - 0.030
            t = 0.35 * long * (1 if (j + e) % 4 < 2 else -1)
            for s in (-1, 1):
                for u0, u1 in ((-long, t), (t, long)):
                    m, l = (u0 + u1) / 2, (u1 - u0) / 2 - 0.007
                    c = (x + m, y + s * b, zz) if not e else (x + s * b, y + m, zz)
                    p.bloc(c, (l, 0.036, h / n - 0.008) if not e else (0.036, l, h / n - 0.008), PIERRE * J.uniform(0.94, 1.08), 0.018, var=0.0)
    p.bloc((x, y, z + h + 0.03), (0.325, 0.325, 0.050), PIERRE * 0.92, 0.022)
    p.bloc((x, y, z + h + 0.105), (0.275, 0.275, 0.030), PIERRE * 1.05, 0.014)
    p.tour((x, y, z + h + 0.12), [(0.150, 0), (0.165, 0.03), (0.135, 0.06), (0.150, 0.20), (0.178, 0.225), (0.178, 0.255), (0.135, 0.262), (0.120, 0.12)], [TUILE * q for q in (0.75, 0.85, 0.72, 0.84, 0.95, 1.0, 0.8, 0.30)], 16, mat="pierre")


def lanterne(p, c, mur=None, e=1.0):
    """lanterne de fer à quatre vitres ; mur : direction du mur, où s'accroche sa potence"""
    c = np.array(c, float)
    w = lambda x, y, z: c + V(x, y, z) * e
    b = lambda *q: tuple(v * e for v in q)
    # la cage
    for z, r in ((-0.165, 0.118), (-0.140, 0.135), (0.140, 0.132)):
        p.bloc(w(0, 0, z), b(r, r, 0.013), NUIT * 1.05, 0.007 * e)
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.bloc(w(sx * 0.108, sy * 0.108, 0), b(0.011, 0.011, 0.132), NUIT, 0.004 * e)
    p.bloc(w(0, 0, 0), b(0.098, 0.098, 0.128), VERRE, 0.010 * e, var=0, mat="lampe", arete=0)
    p.feux.append(w(0, 0, 0))
    for sx, sy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        p.bloc(w(sx * 0.102, sy * 0.102, 0.0), b(0.006 if sx else 0.007, 0.006 if sy else 0.007, 0.128), NUIT, 0)
    # le chapeau, à quatre pans creusés, et son anneau
    P, F, C = [], [], []
    prof = ((0.185, 0.150), (0.178, 0.165), (0.105, 0.215), (0.052, 0.285), (0.026, 0.300), (0.026, 0.325))
    for r, z in prof:
        for a in range(8):
            q = pi / 4 * a + pi / 8
            k = 1.0 / max(abs(cos(q)), abs(sin(q))) * 0.93
            P.append(w(r * cos(q) * k, r * sin(q) * k, z))
            C.append(NUIT * (1.35 if z < 0.17 else 1.12))
    for j in range(len(prof) - 1):
        F += [(j * 8 + i, j * 8 + (i + 1) % 8, j * 8 + 8 + (i + 1) % 8, j * 8 + 8 + i) for i in range(8)]
    F += [tuple(range(8))[::-1]]
    p.ajout(P, F, np.clip(np.array(C), 0, 1), 0.0, "fer")
    tige(p, [w(0.030 * cos(t), 0, 0.352 + 0.030 * sin(t)) for t in np.linspace(0, 2 * pi, 11)], 0.008 * e, FERC, 5, "fer")
    p.tour(w(0, 0, -0.225), [(0.004 * e, 0), (0.030 * e, 0.018 * e), (0.022 * e, 0.040 * e), (0.050 * e, 0.052 * e)], ORR * 0.95, 8, mat="fer")
    p.vitres.append((c, V(0, 0, -0.01), 0.35 * e))
    if mur is not None:
        d = V(mur[0], mur[1], 0) / np.hypot(*mur)
        z1 = 0.385 * e
        tige(p, [c + d * t + V(0, 0, z1 + 0.05 * e * sin(t / 0.34 * pi)) for t in np.linspace(-0.02, 0.36, 9) * e], 0.014 * e, NUIT * 1.1, 6, "fer")
        tige(p, volute(c + d * 0.20 * e + V(0, 0, 0.27 * e), 0.075 * e, d, V(0, 0, 1), 1.25), 0.009 * e, FER, 5, "fer")
        p.bloc(c + d * 0.36 * e + V(0, 0, 0.33 * e), (0.022, 0.05, 0.13) if abs(d[0]) > 0.5 else (0.05, 0.022, 0.13), NUIT * 1.1, 0.008)


def store(p, x0, z0, y0, y1, prof, pente, tons, n, ep=0.022):
    """une toile rayée, tendue sur sa barre, bordée d'un lambrequin à festons ; elle part du mur (x0, z0) vers +x"""
    m = 6
    dz = prof * np.tan(radians(pente))
    T = np.linspace(0, 1, m + 1)
    f = lambda t, y: V(x0 + prof * t, y, z0 - dz * t - 0.05 * sin(t * pi))
    l = (y1 - y0) / n
    for i in range(n):
        a, b = y0 + i * l, y0 + (i + 1) * l
        c = tons[i % len(tons)]
        for e, s in ((ep, 1), (0.0, -1)):
            R = [[f(t, a) + V(0, 0, e), f(t, (a + b) / 2) + V(0, 0, e + 0.012), f(t, b) + V(0, 0, e)] for t in T]
            bande(p, [q[::-1] for q in R] if s > 0 else R, c * (1 if s > 0 else 0.80), mat="tissu")
        # le feston
        q = np.linspace(0, pi, 7)
        haut = [f(1, a + (b - a) * k / 6) + V(0.012, 0, ep) for k in range(7)]
        bas = [h - V(0, 0, 0.075 + 0.085 * sin(t)) for h, t in zip(haut, q)]
        deux_faces(p, haut + bas, [(k, k + 7, k + 8, k + 1) for k in range(6)], c * 0.97, "tissu")
    tige(p, [f(1, y) + V(0.004, 0, 0.0) for y in (y0 - 0.05, y1 + 0.05)], 0.024, BOISF * 1.3, 8)
    return f


def pomme(p, c, r, col, queue=True):
    """un fruit rond, un peu creusé au sommet, avec sa queue et parfois une feuille"""
    c = V(*c)
    R = rot(J.uniform(-25, 25), J.uniform(-25, 25), J.uniform(0, 360))
    n = 10
    prof = ((0.0, -0.92), (0.55, -0.84), (0.92, -0.35), (1.0, 0.10), (0.86, 0.60), (0.50, 0.84), (0.16, 0.72), (0.0, 0.62))
    P, C = [], []
    for q, z in prof:
        for i in range(n):
            a = i / n * 2 * pi
            P.append(c + R @ V(q * cos(a), q * sin(a), z) * r)
            C.append(col * (0.88 + 0.16 * (z + 1) / 2 + 0.05 * sin(a * 3)))
    F = [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(len(prof) - 1) for i in range(n)]
    p.ajout(P, F, np.clip(C, 0, 1), 0, "uni")
    if queue:
        a = c + R @ V(0, 0, 0.62) * r
        tige(p, [a, a + R @ V(0.05, 0, 0.45) * r], r * 0.07, BOISF, 4)
        if J.random() < 0.45:
            feuillage(p, a + R @ V(0, 0, 0.25) * r, r * 0.85, LIERREC, R @ V(1, 0.2, 0.35), 0.2)


def cageot(p, c, b, R=None, h=0.11, col=BOIS):
    """un cageot de lattes ; c : centre du fond, b : demi-côtés"""
    R = np.eye(3) if R is None else R
    c = V(*c)
    p.bloc(c + R @ V(0, 0, 0.01), (b[0], b[1], 0.012), col * 0.85, 0.004, R)
    for k in range(2):
        z = 0.035 + k * (h - 0.045)
        for s in (-1, 1):
            p.bloc(c + R @ V(s * b[0], 0, z), (0.010, b[1], h * 0.21), col * J.uniform(1.05, 1.25), 0.005, R)
            p.bloc(c + R @ V(0, s * b[1], z), (b[0], 0.010, h * 0.21), col * J.uniform(1.0, 1.2), 0.005, R)
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.bloc(c + R @ V(sx * (b[0] - 0.018), sy * (b[1] - 0.018), h / 2), (0.016, 0.016, h / 2 + 0.012), col * 0.92, 0.004, R)


def etiquette(p, c, mot, corps=0.055, R=None, col=CREM):
    """une ardoise ou un carton piqué sur une tige, avec un mot écrit"""
    R = np.eye(3) if R is None else R
    w = lambda x, y, z: V(*c) + R @ V(x, y, z)
    l = max(0.09, ecrire(Piece("mesure"), mot, lambda x, z: V(0, 0, 0), corps, NUIT, 0.2) / 2 + 0.03)
    tige(p, [w(0, 0, -0.10), w(0, 0, 0.0)], 0.007, BOISF, 5)
    p.bloc(w(0, 0, 0.045), (l, 0.006, 0.050), col, 0.004, R, mat="uni")
    ecrire(p, mot, lambda x, z: w(x, -0.0075, 0.045 + z), corps, NUIT, 0.2)
