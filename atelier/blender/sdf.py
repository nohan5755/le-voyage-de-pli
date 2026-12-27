"""Sculpture par champs de distance : formes, maillage (surface nets), poids et couleurs calculés."""

import numpy as np, bpy, bmesh
from mathutils import Vector

V = lambda *a: np.array(a, float)


def ellip(c, r):
    c = V(*c)
    r = V(*r)

    def f(p):
        q = p - c
        k0 = np.linalg.norm(q / r, axis=-1)
        k1 = np.linalg.norm(q / (r * r), axis=-1) + 1e-9
        return k0 * (k0 - 1) / k1

    return f


def cone(a, b, ra, rb, plat=None):
    """capsule à deux rayons ; plat=(axe,facteur) l'aplatit"""
    a = V(*a)
    b = V(*b)
    ab = b - a

    def f(p):
        h = np.clip(((p - a) @ ab) / (ab @ ab), 0, 1)
        q = p - a - h[..., None] * ab
        if plat is not None:
            n = V(*plat[0])
            n = n / np.linalg.norm(n)
            q = q + (q @ n)[..., None] * n * (plat[1] - 1)
        return (np.linalg.norm(q, axis=-1) - (ra + (rb - ra) * h)) / (1 if plat is None else 1)

    return f


def boite(c, b, r, R=None):
    c = V(*c)
    b = V(*b) - r

    def f(p):
        q = p - c
        if R is not None:
            q = q @ R
        q = np.abs(q) - b
        return np.linalg.norm(np.maximum(q, 0), axis=-1) + np.minimum(q.max(-1), 0) - r

    return f


def cyl(c, h, r1, r2, arr, R=None):
    """cylindre vertical évasé, arrondi"""
    c = V(*c)

    def f(p):
        q = p - c
        if R is not None:
            q = q @ R
        t = np.clip(q[..., 2] / h * 0.5 + 0.5, 0, 1)
        d = np.linalg.norm(q[..., :2], axis=-1) - (r1 + (r2 - r1) * t) + arr
        e = np.abs(q[..., 2]) - h + arr
        return np.minimum(np.maximum(d, e), 0) + np.sqrt(np.maximum(d, 0) ** 2 + np.maximum(e, 0) ** 2) - arr

    return f


def tore(c, R0, r, R=None, ap=1.0):
    c = V(*c)

    def f(p):
        q = p - c
        if R is not None:
            q = q @ R
        return np.sqrt((np.linalg.norm(q[..., :2], axis=-1) - R0) ** 2 + (q[..., 2] / ap) ** 2) - r

    return f


def rot(x=0, y=0, z=0):
    x, y, z = np.radians([x, y, z])
    c, s = np.cos, np.sin
    X = np.array([[1, 0, 0], [0, c(x), -s(x)], [0, s(x), c(x)]])
    Y = np.array([[c(y), 0, s(y)], [0, 1, 0], [-s(y), 0, c(y)]])
    Z = np.array([[c(z), -s(z), 0], [s(z), c(z), 0], [0, 0, 1]])
    return Z @ Y @ X


def smin(a, b, k):
    h = np.maximum(k - np.abs(a - b), 0) / k
    return np.minimum(a, b) - h * h * k * 0.25


def smax(a, b, k):
    return -smin(-a, -b, k)


from concurrent.futures import ThreadPoolExecutor


def par(f, p, k=60000):
    """évalue un champ lourd sur tous les cœurs"""
    if len(p) <= k:
        return f(p)
    with ThreadPoolExecutor(8) as x:
        return np.concatenate(list(x.map(f, [p[i : i + k] for i in range(0, len(p), k)])))


def grad(f, p, e=1e-3):
    if p.ndim == 2 and len(p) > 60000:
        return par(lambda q: grad(f, q, e), p)
    g = np.stack(
        [f(p + V(*(e * (i == j) for j in range(3)))) - f(p - V(*(e * (i == j) for j in range(3)))) for i in range(3)], -1
    )
    return g / (np.linalg.norm(g, axis=-1, keepdims=True) + 1e-12)


def _faces(S, idx, m):
    """un quad par arête traversée ; S : dedans ou dehors, idx : numéro du sommet de chaque case"""
    F = []
    for d in range(3):
        u, v = (d + 1) % 3, (d + 2) % 3
        a = S[tuple(slice(0, -1) if q == d else slice(None) for q in range(3))]
        b = S[tuple(slice(1, None) if q == d else slice(None) for q in range(3))]
        E = np.argwhere(a != b)
        E = E[(E[:, u] > 0) & (E[:, v] > 0) & (E[:, u] < m[u]) & (E[:, v] < m[v])]
        s = a[tuple(E.T)]

        def I(du, dv):
            q = E.copy()
            q[:, u] -= du
            q[:, v] -= dv
            return idx[tuple(q.T)]

        Q = np.stack([I(1, 1), I(0, 1), I(0, 0), I(1, 0)], -1)
        Q[~s] = Q[~s][:, ::-1]
        F.append(Q)
    return np.concatenate(F)


def mailler(f, lo, hi, pas):
    """surface nets : quads réguliers posés sur la surface"""
    lo = V(*lo)
    n = np.ceil((V(*hi) - lo) / pas).astype(int) + 1
    ax = [lo[i] + np.arange(n[i]) * pas for i in range(3)]
    D = np.empty(n)
    for i, x in enumerate(ax[0]):
        Y, Z = np.meshgrid(ax[1], ax[2], indexing="ij")
        D[i] = f(np.stack([np.full_like(Y, x), Y, Z], -1))
    S = D < 0
    m = n - 1
    som = np.zeros(m)
    pos = np.zeros((*m, 3))
    co = [(i, j, k) for i in (0, 1) for j in (0, 1) for k in (0, 1)]
    sl = lambda i, j, k: (slice(i, i + m[0]), slice(j, j + m[1]), slice(k, k + m[2]))
    for a in co:
        for d in range(3):
            if a[d]:
                continue
            b = list(a)
            b[d] = 1
            da = D[sl(*a)]
            db = D[sl(*b)]
            c = (da < 0) != (db < 0)
            t = np.where(c, da / np.where(c, da - db, 1), 0)
            for q in range(3):
                pos[..., q] += np.where(c, a[q] + (t if q == d else 0), 0)
            som += c
    act = som > 0
    idx = -np.ones(m, int)
    idx[act] = np.arange(act.sum())
    base = np.argwhere(act)
    P = lo + (base + pos[act] / som[act][:, None]) * pas
    F = _faces(S, idx, m)
    for _ in range(3):
        P = P - grad(f, P) * f(P)[:, None]
    return P, F


def objet(nom, P, F, mat, tris=None, f=None, lisse=True):
    me = bpy.data.meshes.new(nom)
    me.from_pydata([tuple(p) for p in P], [], [tuple(map(int, q)) for q in F])
    me.validate()
    o = bpy.data.objects.new(nom, me)
    bpy.context.collection.objects.link(o)
    if tris:
        n = sum(len(q.vertices) - 2 for q in me.polygons)
        if n > tris:
            bpy.context.view_layer.objects.active = o
            m = o.modifiers.new("d", "DECIMATE")
            m.ratio = tris / n
            bpy.ops.object.modifier_apply(modifier="d")
            me = o.data
    if f is not None:
        P = sommets(o)
        for _ in range(2):
            P = P - grad(f, P) * f(P)[:, None]
        me.vertices.foreach_set("co", P.ravel())
    me.materials.append(matiere(mat))
    me.polygons.foreach_set("use_smooth", [lisse] * len(me.polygons))
    me.update()
    if f is not None:
        me.normals_split_custom_set_from_vertices([Vector(n) for n in grad(f, sommets(o))])
    return o


def sommets(o):
    a = np.empty(len(o.data.vertices) * 3)
    o.data.vertices.foreach_get("co", a)
    return a.reshape(-1, 3)


def matiere(n):
    m = bpy.data.materials.get(n) or bpy.data.materials.new(n)
    return m


def couleurs(o, C):
    """C : n x 4, écrit tel quel (linéaire)"""
    a = o.data.color_attributes.new("Col", "FLOAT_COLOR", "POINT")
    a.data.foreach_set("color", np.clip(C, 0, 1).astype("f").ravel())
    o.data.color_attributes.active_color = a
    o.data.color_attributes.render_color_index = 0


def cartes(o, U, W):
    """deux jeux de coordonnées par sommet : U, le sens de la matière en mètres ; W, la lueur reçue des vitres et l'ombre de contact"""
    v = np.empty(len(o.data.loops), "i4")
    o.data.loops.foreach_get("vertex_index", v)
    for nom, A in (("UVMap", U), ("Lueur", W)):
        c = o.data.uv_layers.new(name=nom)
        c.data.foreach_set("uv", np.asarray(A, "f4")[v].ravel())


def champ(d, l=0.06):
    return np.clip(d / l * 0.5 + 0.5, 0, 1)


def poids(o, W):
    """W : {os: tableau}"""
    n = list(W)
    A = np.stack([W[k] for k in n], -1)
    tri = np.argsort(-A, 1)[:, :4]
    B = np.zeros_like(A)
    np.put_along_axis(B, tri, np.take_along_axis(A, tri, 1), 1)
    B[B < 0.01] = 0
    B /= B.sum(1, keepdims=True)
    for j, k in enumerate(n):
        g = o.vertex_groups.new(name=k)
        for i in np.nonzero(B[:, j])[0]:
            g.add([int(i)], float(B[i, j]), "REPLACE")


def poids_formes(P, formes, k=0.018):
    """formes : [(os, sdf)] ; mélange doux selon la forme la plus proche"""
    noms = list(dict.fromkeys(b for b, _ in formes))
    D = np.full((len(P), len(noms)), 9.0)
    for b, f in formes:
        j = noms.index(b)
        D[:, j] = np.minimum(D[:, j], f(P))
    W = np.exp(-(D - D.min(1, keepdims=True)) / k)
    W /= W.sum(1, keepdims=True)
    return {n: W[:, j] for j, n in enumerate(noms)}


def nettoyer():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def mailler_grand(f, lo, hi, pas, bloc=8, marge=4.2):
    """surface nets pour de grands volumes : le champ n'est calculé qu'au voisinage de la surface"""
    lo = V(*lo)
    n = (np.ceil((V(*hi) - lo) / pas / bloc).astype(int)) * bloc + 1
    D = np.empty(n, "f4")
    nb = (n - 1) // bloc
    c = np.stack(np.meshgrid(*[lo[i] + (np.arange(nb[i]) + 0.5) * bloc * pas for i in range(3)], indexing="ij"), -1)
    B = par(f, c.reshape(-1, 3)).reshape(nb)

    def tranche(ix):
        x0 = ix * bloc
        x1 = x0 + bloc + (ix == nb[0] - 1)
        P = []
        S = []
        for iy in range(nb[1]):
            y0 = iy * bloc
            y1 = y0 + bloc + (iy == nb[1] - 1)
            for iz in range(nb[2]):
                z0 = iz * bloc
                z1 = z0 + bloc + (iz == nb[2] - 1)
                if abs(B[ix, iy, iz]) > marge:
                    D[x0:x1, y0:y1, z0:z1] = B[ix, iy, iz]
                    continue
                g = np.stack(np.meshgrid(np.arange(x0, x1), np.arange(y0, y1), np.arange(z0, z1), indexing="ij"), -1)
                S.append((slice(x0, x1), slice(y0, y1), slice(z0, z1), g.shape[:3]))
                P.append((lo + g * pas).reshape(-1, 3))
        if P:
            v = f(np.concatenate(P))
            k = 0
            for a, b, c_, s in S:
                m = s[0] * s[1] * s[2]
                D[a, b, c_] = v[k : k + m].reshape(s)
                k += m

    with ThreadPoolExecutor(8) as x:
        list(x.map(tranche, range(nb[0])))
    S = D < 0
    for d in range(3):
        for k in (0, -1):
            if np.take(S, k, d).any():
                print("TRANCHE : la matière touche le bord de la boîte, axe", d, "côté", k, flush=True)
    m = n - 1
    co = [(i, j, k) for i in (0, 1) for j in (0, 1) for k in (0, 1)]
    sl = lambda c: tuple(slice(c[i], c[i] + m[i]) for i in range(3))
    tous = np.ones(m, bool)
    un = np.zeros(m, bool)
    for a in co:
        s = S[sl(a)]
        tous &= s
        un |= s
    act = un & ~tous
    base = np.argwhere(act)
    idx = np.full(m, -1, "i4")
    idx[act] = np.arange(len(base))
    pos = np.zeros((len(base), 3))
    som = np.zeros(len(base))
    for a in co:
        for d in range(3):
            if a[d]:
                continue
            b = list(a)
            b[d] = 1
            da = D[tuple((base + a).T)].astype(float)
            db = D[tuple((base + b).T)].astype(float)
            c = (da < 0) != (db < 0)
            t = np.where(c, da / np.where(c, da - db, 1), 0)
            for q in range(3):
                pos[:, q] += np.where(c, a[q] + (t if q == d else 0), 0)
            som += c
    P = lo + (base + pos / som[:, None]) * pas
    return P, _faces(S, idx, m)
