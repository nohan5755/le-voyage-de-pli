import numpy as np, bpy
from sdf import *
from mathutils import Vector

S = (1, -1)


def cote(s):
    return "L" if s > 0 else "R"


# --- formes du corps, chacune liée à un os
TR = [(0, 0.085, 0.30), (0, 0.19, 0.295), (0, 0.30, 0.35), (0, 0.385, 0.45), (0, 0.425, 0.57), (0, 0.41, 0.72)]
RR = [0.040, 0.074, 0.116, 0.136, 0.108, 0.012]


def formes():
    F = {}
    F["tronc"] = [
        ("hips", ellip((0, 0.004, 0.305), (0.118, 0.105, 0.10))),
        ("spine", ellip((0, 0.0, 0.395), (0.112, 0.10, 0.10))),
        ("chest", ellip((0, 0.0, 0.485), (0.10, 0.086, 0.085))),
    ]
    F["cou"] = [("neck", cone((0, 0, 0.53), (0, 0, 0.64), 0.062, 0.07))]
    t = [
        ("head", ellip((0, 0.005, 0.80), (0.232, 0.205, 0.185))),
        ("head", cone((0, -0.13, 0.752), (0, -0.262, 0.742), 0.098, 0.043)),
    ]
    for s in S:
        t += [
            ("head", ellip((s * 0.115, -0.045, 0.742), (0.125, 0.125, 0.092))),
            ("head", cone((s * 0.185, -0.01, 0.745), (s * 0.305, 0.045, 0.692), 0.07, 0.006, ((0, 1, 0.3), 1.5))),
        ]
    F["tete"] = t
    o = []
    for s in S:
        c = cote(s)
        n = (s * 0.35, -1, 0.12)
        o += [
            ("ear1." + c, cone((s * 0.122, 0.03, 0.905), (s * 0.180, 0.035, 1.05), 0.100, 0.052, (n, 2.2))),
            ("ear2." + c, cone((s * 0.180, 0.035, 1.05), (s * 0.236, 0.045, 1.21), 0.052, 0.009, (n, 2.2))),
        ]
    F["oreilles"] = o
    b = []
    for s in S:
        c = cote(s)
        b += [
            ("arm." + c, cone((s * 0.085, 0, 0.52), (s * 0.19, 0, 0.425), 0.042, 0.036)),
            ("forearm." + c, cone((s * 0.19, 0, 0.425), (s * 0.285, -0.005, 0.335), 0.036, 0.043)),
            ("hand." + c, ellip((s * 0.312, -0.01, 0.308), (0.052, 0.047, 0.05))),
            ("hand." + c, cone((s * 0.293, -0.03, 0.325), (s * 0.288, -0.066, 0.312), 0.02, 0.018)),
        ]
    F["bras"] = b
    j = []
    for s in S:
        c = cote(s)
        j += [
            ("thigh." + c, cone((s * 0.062, 0, 0.28), (s * 0.07, -0.006, 0.165), 0.066, 0.05)),
            ("shin." + c, cone((s * 0.07, -0.006, 0.165), (s * 0.072, 0.008, 0.06), 0.05, 0.043)),
            ("foot." + c, ellip((s * 0.077, -0.034, 0.044), (0.057, 0.096, 0.05))),
        ]
    F["jambes"] = j
    F["queue"] = [("tail%d" % (i + 1), cone(TR[i], TR[i + 1], RR[i], RR[i + 1])) for i in range(5)]
    return F


FO = formes()
TOUT = [x for v in FO.values() for x in v]


def union(l, k):
    def f(p):
        d = l[0][1](p)
        for _, g in l[1:]:
            d = smin(d, g(p), k)
        return d

    return f


g = {
    k: union(v, {"tete": 0.055, "oreilles": 0.02, "bras": 0.018, "jambes": 0.03, "queue": 0.05, "tronc": 0.05, "cou": 0.02}[k])
    for k, v in FO.items()
}


def creux(p):
    q = p * np.array([1, 1, 1])
    d = None
    for s in S:
        c = cone((s * 0.134, -0.040, 0.945), (s * 0.211, -0.004, 1.115), 0.064, 0.010, ((s * 0.35, -1, 0.12), 1.7))(q)
        d = c if d is None else np.minimum(d, c)
    return d


def corps(p):
    d = smin(g["tronc"](p), g["cou"](p), 0.05)
    d = smin(d, smax(g["jambes"](p), -(p[..., 2]), 0.012), 0.035)
    d = smin(d, g["bras"](p), 0.03)
    d = smin(d, g["queue"](p), 0.03)
    t = smin(g["tete"](p), smax(g["oreilles"](p), -creux(p), 0.012), 0.03)
    return smin(d, t, 0.022)


def teinte(P):
    x, y, z = P.T
    ax = np.abs(x)
    D = {k: f(P) for k, f in g.items()}
    tete = np.minimum(D["tete"], D["oreilles"]) < np.minimum.reduce([D["tronc"], D["cou"], D["bras"], D["queue"], D["jambes"]])
    # masque clair du visage : le dessus du museau reste roux
    lim = 0.742 + 0.052 * np.clip((ax - 0.022) / 0.10, 0, 1) ** 1.0 + 0.02 * np.clip((ax - 0.15) / 0.1, 0, 1)
    face = np.minimum((lim - z) * 0.9, (0.050 - y + 0.016 * np.abs(((z * 38) % 2) - 1)) * 0.8)
    sour = -ellip((0, 0, 0), (0.024, 0.05, 0.017))(np.stack([ax - 0.088, y + 0.175, z - 0.897], -1))
    cr = np.maximum(face, sour)
    # poitrail
    ang = np.arctan2(x, -y)
    jag = 0.012 * np.abs(((ang * 3.2) % 2) - 1)
    po = np.minimum.reduce([(0.078 - ax) + 0.0 * z, -y - 0.01, z - 0.255 - 1.9 * ax * ax * 4 + jag, 0.60 - z])
    # queue : bout clair en dents
    a = np.array(TR)
    t = np.full(len(P), -1.0)
    best = np.full(len(P), 9.0)
    for i in range(5):
        ab = a[i + 1] - a[i]
        h = np.clip(((P - a[i]) @ ab) / (ab @ ab), 0, 1)
        d = np.linalg.norm(P - a[i] - h[:, None] * ab, axis=1) - (RR[i] + (RR[i + 1] - RR[i]) * h)
        m = d < best
        best[m] = d[m]
        t[m] = (i + h)[m]
    an = np.arctan2(x, (y - 0.40) * 0.6 - (z - 0.5) * 0.5)
    q = (t - 3.35) * 0.12 + 0.026 * (np.abs(((an * 7 / np.pi) % 2) - 1) - 0.5)
    zone = np.argmin(
        np.stack(
            [np.where(tete, -1, 9), np.minimum.reduce([D["tronc"], D["cou"]]), D["queue"], np.minimum(D["bras"], D["jambes"])], 1
        ),
        1,
    )
    crb = np.where(
        D["queue"] < np.minimum(D["tronc"], D["jambes"]), q, np.where(np.minimum(D["bras"], 9) < D["tronc"] - 0.004, -0.06, po)
    )
    cream = np.where(tete, cr, crb)
    # pattes et pointes d'oreilles sombres
    pa = np.maximum(0.118 - z + 0.010 * np.abs(((np.arctan2(y, ax - 0.07) * 2.2) % 2) - 1), 0 * z - 1)
    br = (ax - 0.232) * 0.8 - (z - 0.38) * 0.55 + 0.0
    so = np.where(
        tete,
        (z - 1.105 + 0.012 * np.abs(((x * 60) % 2) - 1)) * 0.9,
        np.where(
            D["queue"] < np.minimum(D["tronc"], D["jambes"]) - 0.0,
            -0.06,
            np.where(D["bras"] < np.minimum(D["tronc"], D["jambes"]), br, np.where(z < 0.25, pa, -0.06)),
        ),
    )
    inn = np.where(tete & (z > 0.9), 0.004 - np.abs(creux(P)) + 0.004, -0.06)
    inn = np.where(tete & (z > 0.9), 0.0065 - creux(P), -0.06)
    return np.stack([champ(cream), champ(so), champ(inn), np.ones(len(P))], 1)


def pastille(nom, f, c, w, h, mat, n=14, off=0.0025, dy=-0.6, rx=0.0):
    """petite surface posée sur le visage, vue de face, avec coordonnées 0..1"""
    U = np.linspace(-1, 1, n)
    P = []
    T = []
    for v in U:
        for u in U:
            X = c[0] + u * w
            Z = c[2] + v * h + u * rx
            y = dy
            for _ in range(80):
                d = f(np.array([[X, y, Z]]))[0]
                if d < 1e-4:
                    break
                y += d * 0.8
                if y > 0.2:
                    break
            q = np.array([[X, y, Z]])
            P.append((q + grad(f, q) * off)[0])
            T.append((u * 0.5 + 0.5, v * 0.5 + 0.5))
    F = [(j * n + i, j * n + i + 1, (j + 1) * n + i + 1, (j + 1) * n + i) for j in range(n - 1) for i in range(n - 1)]
    o = objet(nom, P, F, mat)
    uv = o.data.uv_layers.new(name="UV")
    for l in o.data.loops:
        uv.data[l.index].uv = T[l.vertex_index]
    N = grad(f, np.array(P))
    o.data.normals_split_custom_set_from_vertices([Vector(q) for q in N])
    return o


def fabriquer():
    O = []
    P, F = mailler(corps, (-0.40, -0.36, -0.02), (0.40, 0.58, 1.25), 0.0085)
    o = objet("Peau", P, F, "peau", 26000, corps)
    P = sommets(o)
    couleurs(o, teinte(P))
    poids(o, poids_formes(P, TOUT))
    O.append(o)
    seul = lambda o, b: (poids(o, {b: np.ones(len(o.data.vertices))}), O.append(o))
    for s in S:
        c = cote(s)
        seul(pastille("Oeil" + c, lambda p: g["tete"](p), (s * 0.104, 0, 0.822), 0.066, 0.074, "oeil_" + c), "head")
    seul(pastille("Bouche", lambda p: g["tete"](p), (0, 0, 0.716), 0.054, 0.030, "bouche", 12), "head")
    f = lambda p: smin(
        ellip((0, -0.302, 0.768), (0.033, 0.022, 0.021))(p), ellip((0, -0.297, 0.755), (0.014, 0.018, 0.016))(p), 0.015
    )
    P, F = mailler(f, (-0.05, -0.34, 0.72), (0.05, -0.26, 0.81), 0.0045)
    seul(objet("Nez", P, F, "nez", 700, f), "head")
    # casquette de facteur, un peu de travers
    R = rot(-12, 9, 0)
    c0 = np.array([0.010, 0.0, 0.996])
    corp = cyl(c0 + R @ V(0, 0, 0.012), 0.052, 0.098, 0.122, 0.022, R)
    band = cyl(c0 + R @ V(0, 0, -0.036), 0.02, 0.104, 0.104, 0.008, R)
    vis0 = ellip((0, 0, 0), (0.092, 0.085, 0.012))

    def visi(p):
        q = (p - (c0 + R @ V(0, -0.095, -0.052))) @ R
        q = q.copy()
        q[..., 2] += 1.8 * q[..., 0] ** 2 + 1.2 * np.clip(-q[..., 1], 0, 1) ** 2
        return np.maximum(vis0(q), q[..., 1] - 0.03)

    f = lambda p: np.minimum(np.minimum(corp(p), band(p)), visi(p))
    P, F = mailler(f, (-0.16, -0.24, 0.88), (0.18, 0.17, 1.12), 0.0065)
    o = objet("Casquette", P, F, "casquette", 5200, f)
    P = sommets(o)
    couleurs(
        o,
        np.stack(
            [
                champ(np.where(band(P) < corp(P), 0.03, -0.03)),
                champ(np.where(visi(P) < np.minimum(corp(P), band(P)), 0.03, -0.03)),
                np.zeros(len(P)),
                np.ones(len(P)),
            ],
            1,
        ),
    )
    seul(o, "head")
    bc = c0 + R @ V(0, -0.115, 0.012)
    f = lambda p: boite(bc, (0.03, 0.008, 0.022), 0.005, R @ rot(8, 0, 0))(p)
    P, F = mailler(f, bc - 0.045, bc + 0.045, 0.004)
    seul(objet("Badge", P, F, "or", 700, f), "head")
    # col et bouton
    f = lambda p: smin(
        tore((0, 0.0, 0.577), 0.078, 0.027, rot(8, 0, 0), 1.2)(p),
        cone((0, 0.05, 0.575), (0, 0.088, 0.558), 0.024, 0.02, ((0, 0, 1), 0.6))(p),
        0.02,
    )
    P, F = mailler(f, (-0.14, -0.14, 0.50), (0.14, 0.15, 0.65), 0.0065)
    o = objet("Collier", P, F, "cape", 2600, f)
    poids(o, {"chest": np.full(len(sommets(o)), 0.75), "neck": np.full(len(sommets(o)), 0.25)})
    O.append(o)
    f = ellip((0, -0.104, 0.560), (0.022, 0.012, 0.022))
    P, F = mailler(f, (-0.03, -0.12, 0.52), (0.03, -0.07, 0.59), 0.004)
    seul(objet("Bouton", P, F, "or", 500, f), "chest")
    # sangle : bande qui suit le corps de l'épaule droite à la hanche gauche
    tr = lambda p: np.minimum(smin(g["tronc"](p), g["cou"](p), 0.05), 9)
    dirv = V(0.80, 0, -0.60)
    nor = V(0.60, 0, 0.80)
    cen = V(0.0, 0, 0.415)
    n = 56
    Pp = []
    for i in range(n):
        a = 2 * np.pi * i / n
        d = dirv * np.cos(a) + V(0, 1, 0) * np.sin(a)
        r = 0.32
        for _ in range(60):
            r -= tr((cen + d * r)[None])[0] * 0.8
        q = cen + d * r
        m = grad(tr, q[None])[0]
        for u, h in ((-0.017, 0.002), (-0.015, 0.011), (0.015, 0.011), (0.017, 0.002)):
            Pp.append(q + nor * u + m * h)
    F = [(i * 4 + k, ((i + 1) % n) * 4 + k, ((i + 1) % n) * 4 + k + 1, i * 4 + k + 1) for i in range(n) for k in range(3)]
    o = objet("Sangle", Pp, F, "cuir")
    poids(o, poids_formes(sommets(o), FO["tronc"]))
    O.append(o)
    # sacoche
    R = rot(0, -8, -6)
    c = V(0.168, 0.022, 0.285)
    co = boite(c, (0.034, 0.088, 0.066), 0.02, R)
    ra = boite(c + R @ V(0.012, 0, 0.024), (0.034, 0.094, 0.047), 0.016, R)
    f = lambda p: np.minimum(co(p), ra(p))
    P, F = mailler(f, (0.10, -0.10, 0.19), (0.24, 0.15, 0.38), 0.0062)
    o = objet("Sacoche", P, F, "cuir_sac", 3000, f)
    P = sommets(o)
    couleurs(o, np.stack([champ(np.where(ra(P) < co(P), 0.03, -0.03)), np.zeros(len(P)), np.zeros(len(P)), np.ones(len(P))], 1))
    seul(o, "hips")
    b = c + R @ V(0.049, 0, 0.0)
    f = boite(b, (0.007, 0.016, 0.016), 0.004, R)
    P, F = mailler(f, b - 0.03, b + 0.03, 0.0035)
    seul(objet("Boucle", P, F, "or", 500, f), "hips")
    e = c + R @ V(-0.004, 0.012, 0.085)
    f = boite(e, (0.005, 0.05, 0.04), 0.003, R @ rot(14, 0, 0))
    P, F = mailler(f, e - 0.075, e + 0.075, 0.0042)
    seul(objet("Lettre", P, F, "papier", 500, f), "hips")
    return O
