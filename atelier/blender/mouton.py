"""Le mouton-nuage, pièce par pièce : mouton.glb. Il regarde +x, le sol est à z = 0.
Chaque pièce qui bouge a son origine sur son articulation ; mouton.gd les remonte et les anime.
La laine est une grappe de boucles : UV donne, pour chaque face, sa place dans sa boucle (laine.gdshader y dessine la spirale),
et l'alpha dit combien ce point est loin du corps, donc combien il ballotte"""

import sys

D = sys.argv[sys.argv.index("--") + 1]
sys.path.insert(0, D)
exec(open(D + "/outils_decor.py").read())  # partagé tel quel, avec ses variables
G = np.random.default_rng(8)
Piece.dur = False
LAINE, CREUX, VENTRE = hx("fffaf2"), hx("cfc6ea"), hx("dcd8f4")
PEAU, MUSEAU, PEAUF, ROSE, JOUE = map(hx, ("6b5570", "8f7596", "54415c", "f29ab0", "b56f8d"))
SABOT = hx("3a2b42")
# la silhouette : ces boules sont aussi dans mouton.gd (LAINE), où la patte de Pli s'appuie. Changer l'une, c'est changer l'autre
B = [
    (0, 0, 0.62, 0.42),
    (0.30, 0.16, 0.66, 0.27),
    (0.30, -0.17, 0.64, 0.27),
    (-0.28, 0.18, 0.66, 0.29),
    (-0.30, -0.15, 0.62, 0.30),
    (0, 0.24, 0.80, 0.27),
    (0.02, -0.24, 0.78, 0.28),
    (0.10, 0, 0.95, 0.27),
    (-0.22, 0, 0.90, 0.26),
]


def boules(L, k=0.10):
    def f(q):
        d = None
        for x, y, z, r in L:
            e = np.linalg.norm(q - V(x, y, z), axis=-1) - r
            d = e if d is None else smin(d, e, k)
        return d

    return f


def toison(nom, L, O, n, r, pas, tris, graine, spirales=0.75):
    """une toison : n boucles réparties sur la surface des boules L ; O : l'articulation"""
    g = np.random.default_rng(graine)
    f0 = boules(L)
    c = np.average([b[:3] for b in L], 0, [b[3] ** 3 for b in L])
    i = np.arange(n) + 0.5
    t = np.arccos(1 - 2 * i / n)
    a = i * 2.39996
    d = np.stack([np.sin(t) * np.cos(a), np.sin(t) * np.sin(a), np.cos(t)], 1) + g.uniform(-0.10, 0.10, (n, 3))
    d /= np.linalg.norm(d, axis=1)[:, None]
    P = c + d * 1.6
    for _ in range(90):
        P = P - d * f0(P)[:, None] * 0.8
    N = grad(f0, P)
    # les boucles se repoussent un peu : ni trou, ni paquet
    for _ in range(14):
        v = P[:, None] - P[None]
        l = np.linalg.norm(v, axis=-1) + np.eye(n) * 9
        P = P + (v / l[..., None] * np.clip(r * 1.75 - l, 0, 1)[..., None]).sum(1) * 0.25
        P = P - grad(f0, P) * f0(P)[:, None]
    N = grad(f0, P)
    R = r * g.uniform(0.86, 1.16, n)
    Q = P - N * (R * 0.52)[:, None]

    def f(q):
        s = q.shape[:-1]
        q = q.reshape(-1, 3)
        d = f0(q) + 0.012
        for k in range(n):
            e = np.linalg.norm(q - Q[k], axis=-1) - R[k]
            d = smin(d, e, 0.022)
        return d.reshape(s)

    p = Piece(nom, False)
    lo = np.min([V(*b[:3]) - b[3] for b in L], 0) - 0.12
    hi = np.max([V(*b[:3]) + b[3] for b in L], 0) + 0.12

    def ton(q):
        h = np.clip(f0(q) / (r * 0.50), 0, 1)[:, None]
        b = np.clip((0.52 - q[:, 2:]) / 0.16, 0, 1) if len(L) > 4 else 0.0
        c = CREUX + (LAINE - CREUX) * np.clip(h * 1.5, 0, 1) ** 0.7
        return np.clip(c + (VENTRE - LAINE) * b, 0, 1)

    p.forme(f, lo, hi, pas, ton, tris, "uni")
    A = np.clip(f0(p.P[0]) / (r * 0.50), 0, 1)
    p.M[0] = 0.25 + 0.75 * A
    p.P[0] = p.P[0] - O
    o = p.fin(180, 0.5)
    # chaque face appartient à une boucle, et porte le repère de cette boucle
    X = np.cross(N, g.normal(size=(n, 3)))
    X /= np.linalg.norm(X, axis=1)[:, None]
    Y = np.cross(N, X) * np.where(g.random(n) < 0.5, -1, 1)[:, None]
    # des ombres moelleuses : la lumière suit à moitié la boucle, à moitié le corps entier
    m = grad(f, p.P[0] + O) * 0.55 + grad(boules(L, 0.3), p.P[0] + O) * 0.45
    o.data.normals_split_custom_set_from_vertices([Vector(q) for q in m / np.linalg.norm(m, axis=1)[:, None]])
    nue = g.random(n) > spirales
    W = p.P[0] + O
    uv = o.data.uv_layers[0]
    for q in o.data.polygons:
        s = list(q.vertices)
        m = W[s].mean(0)
        k = int(np.argmin(np.linalg.norm(Q - m, axis=1) - R))
        for l, w in zip(q.loop_indices, s):
            e = (W[w] - Q[k]) / R[k]
            uv.data[l].uv = (9.0, 9.0) if nue[k] else (float(e @ X[k]), float(e @ Y[k]))
    return o


toison("Mouton", B, V(0, 0, 0), 92, 0.118, 0.0235, 11000, 8)
QUEUE = V(-0.56, 0, 0.74)
toison("MoutonQueue", [(-0.64, 0, 0.72, 0.085), (-0.71, 0, 0.68, 0.055)], QUEUE, 11, 0.055, 0.016, 800, 3, 0.0)
# --- la tête : elle pivote au cou
COU = V(0.44, 0, 0.80)
toison("MoutonToupet", [(0.55, 0, 0.965, 0.085), (0.52, 0.075, 0.945, 0.075), (0.52, -0.075, 0.945, 0.075), (0.46, 0, 0.93, 0.10)], COU, 17, 0.066, 0.017, 1300, 5, 0.8)


def crane(q):
    d = ellip((0.60, 0, 0.805), (0.185, 0.180, 0.180))(q)
    d = smin(d, ellip((0.745, 0, 0.735), (0.105, 0.128, 0.078))(q), 0.07)
    for s in (-1, 1):
        d = smin(d, ellip((0.67, s * 0.115, 0.745), (0.075, 0.062, 0.062))(q), 0.05)  # les joues
        d = smax(d, -ellip((0.842, s * 0.042, 0.772), (0.020, 0.012, 0.010))(q), 0.012)  # les narines
    return d


def teint(q):
    x, y, z = q.T
    m = np.clip((0.10 - ellip((0.80, 0, 0.72), (0.13, 0.15, 0.085))(q)) / 0.10, 0, 1)[:, None]
    m = np.clip((m - 0.72) / 0.28, 0, 1)
    c = PEAU + (MUSEAU - PEAU) * m
    j = np.exp(-(((x - 0.735) / 0.055) ** 2 + ((np.abs(y) - 0.130) / 0.040) ** 2 + ((z - 0.760) / 0.032) ** 2))[:, None]
    c = c + (JOUE - c) * np.clip(j * 1.25, 0, 1)
    n = np.min([ellip((0.842, s * 0.042, 0.772), (0.022, 0.014, 0.012))(q) for s in (-1, 1)], 0)[:, None]
    return np.clip(c + (PEAUF * 0.7 - c) * np.clip(1 - n / 0.006, 0, 1), 0, 1)


p = Piece("MoutonTete", False)
p.forme(lambda q: crane(q + COU), V(0.38, -0.22, 0.60) - COU, V(0.90, 0.22, 1.02) - COU, 0.0145, lambda q: teint(q + COU), 3600, "uni")
# le bout du nez : un petit cœur rose
nx = 1.0
for _ in range(80):
    nx -= crane(V(nx, 0, 0.785)[None])[0] * 0.8
p.forme(
    lambda q: smin(
        smin(ellip((nx - 0.004, 0.015, 0.791), (0.013, 0.021, 0.013))(q + COU), ellip((nx - 0.004, -0.015, 0.791), (0.013, 0.021, 0.013))(q + COU), 0.01),
        ellip((nx, 0, 0.779), (0.012, 0.014, 0.014))(q + COU),
        0.012,
    ),
    V(nx - 0.05, -0.06, 0.75) - COU,
    V(nx + 0.04, 0.06, 0.83) - COU,
    0.006,
    ROSE,
    260,
    "uni",
)
p.fin(180, 0)
# la mâchoire : elle mâche, et s'ouvre quand il bêle
MACH = V(0.66, 0, 0.690)
p = Piece("MoutonMachoire", False)
jm = lambda q: smax(ellip((0.735, 0, 0.688), (0.092, 0.092, 0.052))(q + MACH), (q[..., 2] + MACH[2]) - 0.694, 0.008)
p.forme(
    jm,
    V(0.62, -0.12, 0.61) - MACH,
    V(0.85, 0.12, 0.73) - MACH,
    0.011,
    lambda q: np.where((q[:, 2:] + MACH[2] > 0.687) & (np.linalg.norm((q[:, :2] + MACH[:2] - V(0.735, 0)) / V(0.092, 0.092), axis=1)[:, None] < 0.80), ROSE * 0.92, MUSEAU * 0.95),
    700,
    "uni",
)
p.fin(180, 0)


# les yeux : deux feuilles posées sur le visage, dessinées par oeil.gdshader
def oeil(nom, s, y0, z0, w, h, n=12):
    U = np.linspace(-1, 1, n)
    P, T = [], []
    for v in U:
        for u in U:
            q = V(1.0, y0 * s + u * w, z0 + v * h)
            for _ in range(60):
                q[0] -= crane(q[None])[0] * 0.8
            assert abs(crane(q[None])[0]) < 1e-3, "l'œil déborde du visage"
            P.append(q + grad(crane, q[None])[0] * 0.009 - COU)
            T.append((u * 0.5 + 0.5, v * 0.5 + 0.5))
    o = objet(nom, np.array(P), [(j * n + i, j * n + i + 1, (j + 1) * n + i + 1, (j + 1) * n + i) for j in range(n - 1) for i in range(n - 1)], "oeil")
    uv = o.data.uv_layers.new(name="UV")
    for l in o.data.loops:
        uv.data[l.index].uv = T[l.vertex_index]


for s, c in ((1, "L"), (-1, "R")):
    oeil("MoutonOeil" + c, s, 0.080, 0.846, 0.058, 0.068)
# les oreilles : une feuille épaisse, rose au creux, articulée contre la tête
for s, c in ((1, "L"), (-1, "R")):
    O = V(0.590, s * 0.158, 0.885)
    p = Piece("MoutonOreille" + c, False)
    a, b, m = O - V(0, s * 0.02, 0), O + V(0.015, s * 0.285, -0.030), O + V(0.0, s * 0.150, 0.014)

    def f(q, a=a, b=b, m=m, O=O, s=s):
        q = q + O
        d = smin(cone(a, m, 0.032, 0.070, ((1, 0, 0.25), 2.1))(q), cone(m, b, 0.070, 0.024, ((1, 0, 0.25), 2.1))(q), 0.03)
        return smax(d, -ellip(m + V(0.050, s * 0.012, 0.012), (0.034, 0.105, 0.040))(q), 0.02)

    def ton(q, m=m, O=O, s=s):
        q = q + O
        k = (q[:, 0] - m[0] > 0.004) & (np.linalg.norm((q[:, 1:] - m[1:] - V(s * 0.012, 0.006)) / V(0.105, 0.042), axis=1) < 1)
        return np.where(k[:, None], ROSE * 0.88, PEAU)

    p.forme(f, np.minimum(a, b) - O - 0.09, np.maximum(a, b) - O + 0.09, 0.0095, ton, 800, "uni")
    p.fin(180, 0)
# --- la patte en deux morceaux : hanche, genou, et un sabot fendu
p = Piece("MoutonPatte", False)
p.forme(lambda q: smin(cone((0, 0, 0.02), (0.004, 0, -0.20), 0.066, 0.050)(q), ellip((0.012, 0, -0.205), (0.054, 0.052, 0.050))(q), 0.02), (-0.1, -0.1, -0.29), (0.1, 0.1, 0.10), 0.018, PEAU, 380, "uni")
p.fin(180, 0)
p = Piece("MoutonSabot", False)  # sous le genou
p.forme(cone((0, 0, 0), (0, 0, -0.155), 0.046, 0.043), (-0.09, -0.09, -0.21), (0.09, 0.09, 0.06), 0.016, PEAU * 0.96, 320, "uni")
for s in (-1, 1):
    fs = lambda q, s=s: smax(smax(ellip((0.014, s * 0.027, -0.182), (0.074, 0.036, 0.056))(q), -0.216 - q[..., 2], 0.008), q[..., 2] + 0.150, 0.012)
    p.forme(fs, (-0.09, -0.09, -0.25), (0.12, 0.09, -0.12), 0.0125, SABOT, 260, "uni")
p.fin(180, 0)
# --- son équipement de vol : des lunettes d'aviateur, et l'agrafe de sa cape
p = Piece("MoutonLunettes", False)
CUIR, VERREB = hx("a8612f"), hx("bfeaf5")
n = 44
R_ = []
for i in range(n):  # la sangle fait le tour du crâne
    a = i / n * 2 * pi
    d = V(cos(a), sin(a), 0)
    q = V(0.60, 0, 0.846) + d * 0.4
    for _ in range(60):
        q = q - d * crane(q[None])[0] * 0.8
    q = q + d * 0.012 - COU
    R_.append([q + V(0, 0, e) - d * t for e, t in ((-0.020, 0.010), (-0.016, 0), (0.016, 0), (0.020, 0.010))])
bande(p, np.array(R_ + [R_[0]]), CUIR * 0.9, mat="uni")
for s in (-1, 1):
    q = V(1.0, s * 0.084, 0.846)
    for _ in range(60):
        q[0] -= crane(q[None])[0] * 0.8
    m_ = grad(crane, q[None])[0]
    m_ = m_ * 0.55 + V(1, 0, 0) * 0.45
    m_ /= np.linalg.norm(m_)
    x_ = np.cross((0, 0, 1.0), m_)
    x_ /= np.linalg.norm(x_)
    y_ = np.cross(m_, x_)
    M_ = np.stack([x_, y_, m_], 1)
    c = q + m_ * 0.004 - COU
    p.tour(c, [(0.074, -0.020), (0.080, 0.000), (0.080, 0.024), (0.074, 0.032), (0.062, 0.030), (0.060, 0.018)], [CUIR, CUIR, ORR, ORR * 1.05, ORR * 0.9, ORR * 0.7], 26, M_, 0.0, "uni")
p.bloc(V(0.785, 0, 0.850) - COU, (0.014, 0.022, 0.011), ORR * 0.9, 0.006, mat="uni")
p.fin(40, 0)
p = Piece("MoutonVerres", False)
for s in (-1, 1):
    q = V(1.0, s * 0.084, 0.846)
    for _ in range(60):
        q[0] -= crane(q[None])[0] * 0.8
    m_ = grad(crane, q[None])[0]
    m_ = m_ * 0.55 + V(1, 0, 0) * 0.45
    m_ /= np.linalg.norm(m_)
    x_ = np.cross((0, 0, 1.0), m_)
    x_ /= np.linalg.norm(x_)
    M_ = np.stack([x_, np.cross(m_, x_), m_], 1)
    a = np.arange(24) * 2 * pi / 24
    P = [q + m_ * 0.026 - COU + M_ @ V(0.066 * cos(t), 0.066 * sin(t), 0) for t in a] + [q + m_ * 0.034 - COU]
    p.ajout(P, [(i, (i + 1) % 24, 24) for i in range(24)], VERREB, 0, "uni", np.array([(0.5 + 0.5 * cos(t), 0.5 + 0.5 * sin(t)) for t in a] + [(0.5, 0.5)]))
p.fin(60, 0)
bpy.ops.export_scene.gltf(filepath=D + "/../../jeu/modeles/mouton.glb", export_format="GLB", export_vertex_color="ACTIVE", export_all_vertex_colors=False)
print("MOUTON", {o.name: len(o.data.polygons) for o in bpy.data.objects if o.type == "MESH"})
