"""L'intérieur des Grandes Orgues : temple2.glb + temple2.json (repère Blender, y vers l'avant)"""

import sys

D = sys.argv[sys.argv.index("--") + 1]
sys.path.insert(0, D)
import json

exec(open(D + "/outils_temple.py").read())  # partagé tel quel, avec ses variables
PC = hx("f6e2c4")
PO = hx("dcbf98")
OR2 = hx("ffb52e")
TURQ = hx("9a86d8")
CU = hx("e8935a")
CU2 = hx("c96a3e")
PRU = hx("6a5590")
LIE = hx("8573a8")


def tuyau(p, x, y, z, h, r, c=CU, n=16):
    """un tuyau d'orgue : pied conique, bouche sombre, bagues dorées, lèvre évasée"""
    c = np.array(c)
    p.tour((x, y, z), [(r * 0.35, 0), (r * 0.95, r * 2.2), (r, r * 2.3)], c * 0.92, n)
    p.tour(
        (x, y, z),
        [(r, r * 2.3), (r, h), (r * 1.12, h + 0.10 * r), (r * 1.12, h + 0.30 * r), (r * 0.8, h + 0.30 * r), (r * 0.75, h - 0.4)],
        [c, c, OR2, OR2, hx("4a2a3a"), hx("4a2a3a")],
        n,
    )
    p.bloc((x, y - r * 0.90, z + r * 3.0), (r * 0.52, r * 0.16, r * 0.42), hx("3a2338"), 0.03)
    p.bloc((x, y - r * 0.98, z + r * 3.52), (r * 0.60, r * 0.12, r * 0.10), OR2, 0.03)
    for q in (0.62, 0.9):
        p.tour((x, y, z + h * q), [(r, 0), (r * 1.07, 0.05 * r + 0.02), (r * 1.07, 0.24 * r), (r, 0.30 * r)], OR2, n)


def bouquet(p, x, y, z, s, hs, r=0.42, c=CU):
    for i, h in enumerate(hs):
        tuyau(p, x + s * i * r * 2.15, y + 0.12 * (i % 2), z, h, r * (1 - 0.06 * i), c if i % 2 else CU2)


p = Piece("Salle2")
dalle(p, 0, 0, 0, 7, 6)
for s in (-1, 1):
    bouquet(p, s * 6.2, -4.6, 0, -s, (6.2, 5.0, 3.9))
    fut(p, s * 5.8, 4.4, 0, 3.7, 0.5)
for i in range(4):
    p.bloc(
        (0, 6.6 + i * 1.1, -0.28 + 0.04 * sin(i * 2)), (1.9, 0.50, 0.26), PC if i % 2 else PO, 0.07, rot(0, 0, G.uniform(-3, 3))
    )
# 1. les trois roues à vent
dalle(p, 0, 20, 0, 10, 9.4)
for s in (-1, 1):
    bouquet(p, s * 9.2, 12.6, 0, -s, (7.4, 6.0, 4.4, 3.2), 0.45)
    fut(p, s * 8.9, 20, 0, 4.6 if s > 0 else 2.8, 0.5, s < 0)
p.bloc((7, 25.6, 0.80), (2.0, 1.7, 0.80), PO, 0.10)
p.bloc((7, 25.6, 1.64), (1.8, 1.5, 0.08), PC, 0.05)
mur(p, 29, 0, 9.6, 4.4, 1.7)
seuil(p, 29, 0)
dalle(p, 0, 32.2, 0, 4, 2.8)
# 2. la salle des hiboux
dalle(p, 0, 45, 0, 10, 10)
for s in (-1, 1):
    for y, h in ((37.6, 5.6), (52.6, 6.8)):
        bouquet(p, s * 9.2, y, 0, -s, (h, h - 1.6), 0.45)
for x, y in ((-3.2, 42), (3.2, 46.5), (-3.4, 50)):
    p.bloc((x, y, 0.45), (1.1, 0.36, 0.45), PC, 0.10)
    p.bloc((x, y, 0.95), (1.2, 0.42, 0.09), OR2, 0.04)
mur(p, 55.2, 0, 9.6, 4.4, 1.7)
seuil(p, 55.2, 0)
# 3. le grand puits : des socles autour d'un souffle, un tambour sur chacun
dalle(p, 0, 58.95, 0, 4.4, 3.85)
for x, y, z, r in ((-12.5, 73, 2.4, 3.4), (12.5, 77, 3.2, 3.4), (0, 90, 1.6, 3.6)):
    dalle(p, x, y, z, r, r, 1.6, True)
for x, y, z in ((0, 67.2, -1.6), (0, 78, -2.4)):
    p.tour(
        (x, y, z - 3.0),
        [(0.9, 0), (1.6, 1.6), (2.4, 2.6), (2.5, 3.0), (1.9, 3.0), (1.6, 2.4)],
        [CU2 * 0.8, CU2, CU, OR2, OR2, hx("4a2a3a")],
        20,
    )
    f = lambda q, x=x, y=y, z=z: smax(
        ellip((x, y, z - 3.4), (2.8, 2.8, 3.4))(q) + 0.25 * np.sin(q[..., 0] * 1.7) * np.sin(q[..., 2] * 1.5 + q[..., 1]),
        q[..., 2] - z + 2.8,
        0.2,
    )
    p.forme(
        f,
        (x - 3.3, y - 3.3, z - 7.4),
        (x + 3.3, y + 3.3, z - 2.4),
        0.32,
        lambda P: np.where(np.sin(P[:, 2:] * 2.2) > 0.3, LIE, hx("b9a0c8")),
        900,
    )
dalle(p, 0, 102.95, 4, 5, 5.35)
seuil(p, 108.35, 4, 2.4, 0.95)
for s in (-1, 1):
    bouquet(p, s * 4.4, 98.6, 4, -s * 0 + s * 1, (4.6, 3.4), 0.36)
mur(p, 107.8, 4, 5.4, 4.4, 1.7)
# l'arène : un plancher de bois en cercles, une couronne de tuyaux
Z = 4
C = (0, 124)
BO = [hx("c98a55"), hx("b9743f"), hx("d9a06a")]
for r0, r1, n, cs in (
    (0, 2.6, 6, [OR2]),
    (2.6, 5.2, 12, BO),
    (5.2, 7.8, 18, BO[1:]),
    (7.8, 10.4, 24, BO),
    (10.4, 13.0, 30, BO[1:]),
    (13.0, 15.6, 34, [LIE]),
):
    for i in range(n):
        a0 = (i + 0.03) / n * 2 * pi
        a1 = (i + 0.97) / n * 2 * pi
        P = []
        q = 5
        for zz in (-0.02, -0.6):
            for r in (r0 + 0.04, r1 - 0.04):
                for k in range(q):
                    a = a0 + (a1 - a0) * k / (q - 1)
                    P.append((C[0] + r * cos(a), C[1] + r * sin(a), Z + zz))
        F = []
        for k in range(q - 1):
            F += [
                (q + k, q + k + 1, k + 1, k),
                (2 * q + k, 2 * q + k + 1, 3 * q + k + 1, 3 * q + k),
                (3 * q + k, 3 * q + k + 1, q + k + 1, q + k),
            ]
        F += [(2 * q, 3 * q, q, 0), (2 * q - 1, 4 * q - 1, 3 * q - 1, q - 1)] + [
            (k, k + 1, 2 * q + k + 1, 2 * q + k) for k in range(q - 1)
        ]
        c = cs[i % len(cs)]
        p.ajout(P, F, c * (1 - 0.05 * ((i * 7) % 3)))
p.forme(
    lambda q: smax(
        ellip((0, 124, Z - 0.6), (16.2, 16.2, 11))(q) * 0.8
        + 0.5 * np.sin(q[..., 0] * 0.7 + q[..., 2]) * np.sin(q[..., 1] * 0.8 - q[..., 2] * 0.7),
        q[..., 2] - Z + 0.55,
        0.15,
    ),
    (-17.5, 106.5, -9),
    (17.5, 141.5, Z - 0.4),
    0.62,
    lambda P: np.where(np.sin(P[:, 2:] * 1.6 + 0.8 * np.sin(P[:, :1] * 0.6)) > 0.35, LIE, hx("b9a0c8")),
    5200,
)
for i in range(40):
    a = (i + 0.5) / 40 * 2 * pi
    if abs(((a + pi / 2 + pi) % (2 * pi)) - pi) < 0.17:
        continue
    p.bloc(
        (15.2 * cos(a), 124 + 15.2 * sin(a), Z + 0.42),
        (0.42, 1.14, 0.41),
        PC * (1 - 0.05 * (i % 2)),
        0.08,
        rot(0, 0, np.degrees(a)),
        var=0.06,
    )
for i in range(4):
    a = (i + 0.5) / 4 * 2 * pi
    p.tour(
        (9.4 * cos(a), 124 + 9.4 * sin(a), Z - 0.05),
        [(1.75, 0), (1.75, 0.10), (1.6, 0.16), (1.35, 0.16), (1.3, 0.04), (0.0, 0.04)],
        [CU2, CU, OR2, OR2, hx("4a2a3a"), hx("4a2a3a")],
        24,
    )
nT = 34
for i in range(nT):
    a = (i + 0.5) / nT * 2 * pi + pi / 2
    d = abs(((a - pi / 2 + pi) % (2 * pi)) - pi)
    if abs(d - pi) < 0.24:
        continue
    h = 5.0 + 8.5 * (1 - d / pi) ** 1.5 + 1.3 * (i % 2)
    x, y = 17.2 * cos(a), 124 + 17.2 * sin(a)
    m = len(p.v) if hasattr(p, "v") else 0
    tuyau(p, x, y, Z - 0.6, h, 0.95 - 0.12 * (i % 2), CU if i % 2 else CU2, 16)
p.fin()
# le lointain : des forêts de tuyaux qui montent de la brume
p = Piece("Tuyaux")
for k in range(46):
    s = 1 if k % 2 else -1
    y = -30 + k * 4.6
    x = s * (30 + 13 * ((k * 37) % 7) / 6)
    h = 26 + 18 * ((k * 53) % 11) / 10
    tuyau(p, x, y, -24, h, 1.7 + 0.9 * ((k * 29) % 5) / 4, [CU, CU2, LIE, hx("d9a25a")][(k * 7) % 4], 14)
for k in range(9):
    tuyau(p, (k - 4) * 6.4, 168 + abs(k - 4) * -2.2, -24, 52 - abs(k - 4) * 4.5, 2.7, CU if k % 2 else hx("d9a25a"), 18)
p.fin()
p = Piece("Roue")
p.tour(
    (0, 0, 0),
    [(0.62, 0), (0.66, 0.14), (0.46, 0.28), (0.17, 0.45), (0.14, 1.75), (0.22, 1.85), (0.22, 2.05), (0.0, 2.10)],
    [CU2, CU2, OR2, PRU, PRU, OR2, OR2, OR2],
    14,
)
p.bloc((0, -0.16, 1.95), (0.07, 0.20, 0.07), OR2, 0.03)
p.fin()
p = Piece("RouePales")
for k in range(6):
    a = k / 6 * 2 * pi
    R = rot(0, np.degrees(a), 0)
    p.bloc(
        tuple(np.array((sin(a), 0, cos(a))) * 0.62),
        (0.21, 0.025, 0.40),
        hx("fff3dc") if k % 2 else hx("f0506a"),
        0.05,
        rot(0, np.degrees(a), 18),
    )
p.bloc((0, -0.03, 0), (0.13, 0.10, 0.13), OR2, 0.05)
p.fin()
p = Piece("Hibou")
hb = lambda q: smin(
    smin(ellip((0, 0, 1.15), (0.62, 0.52, 0.78))(q), ellip((0, -0.05, 1.75), (0.60, 0.50, 0.46))(q), 0.22),
    smin(
        cone((0.36, 0, 2.0), (0.55, 0.02, 2.45), 0.17, 0.03)(q), cone((-0.36, 0, 2.0), (-0.55, 0.02, 2.45), 0.17, 0.03)(q), 0.05
    ),
    0.12,
)


def hf(q):
    x = np.abs(q[..., 0])
    return (
        smax(hb(q), -(np.hypot(x - 0.27, (q[..., 2] - 1.78)) - 0.235), 0.03) - 0 * x
        if False
        else np.maximum(hb(q), -np.maximum(np.hypot(x - 0.27, q[..., 2] - 1.78) - 0.235, q[..., 1] + 0.40))
    )


p.forme(
    hf,
    (-0.85, -0.75, 0.2),
    (0.85, 0.7, 2.6),
    0.045,
    lambda P: np.where(
        (np.hypot(np.abs(P[:, 0:1]) - 0.27, P[:, 2:3] - 1.78) < 0.30) & (P[:, 1:2] < -0.2),
        OR2,
        np.where(
            (P[:, 1:2] < -0.25) & (P[:, 2:3] < 1.4) & (np.abs(np.sin(P[:, 2:3] * 14 + np.cos(P[:, 0:1] * 16) * 1.2)) > 0.75),
            CU,
            LIE,
        ),
    ),
    3600,
)
p.bloc((0, 0, 0.22), (0.62, 0.62, 0.22), PO, 0.08)
p.bloc((0, 0, 0.48), (0.52, 0.52, 0.07), OR2, 0.03)
p.bloc((0, -0.56, 1.55), (0.08, 0.10, 0.13), OR2, 0.04, rot(45, 0, 0))
p.fin(60)
p = Piece("HibouYeux")
p.forme(
    lambda q: ellip((0.27, -0.42, 1.78), (0.215, 0.09, 0.215))(np.stack([np.abs(q[..., 0]), q[..., 1], q[..., 2]], -1)),
    (-0.6, -0.6, 1.5),
    (0.6, -0.25, 2.05),
    0.03,
    hx("ffffff"),
    900,
)
p.fin(60)
p = Piece("HerseO")
for i in range(5):
    p.tour(
        (-1.36 + i * 0.68, 0, 0),
        [
            (0.12, 0.0),
            (0.2, 0.45),
            (0.2, 3.2 + 0.5 * abs(i - 2) * -1 + 0.9),
            (0.23, 3.25 + 0.5 * abs(i - 2) * -1 + 0.9),
            (0.23, 3.4 + 0.5 * abs(i - 2) * -1 + 0.9),
            (0.02, 3.4 + 0.5 * abs(i - 2) * -1 + 0.9),
        ],
        [CU2, CU, CU, OR2, OR2, OR2],
        10,
    )
for z in (1.0, 2.4):
    p.bloc((0, 0, z), (1.72, 0.08, 0.08), OR2, 0.03)
p.fin()
p = Piece("NoteLa")
nf = lambda q: np.minimum(
    np.minimum(ellip((-0.16, 0, -0.36), (0.27, 0.15, 0.20))(q), cone((0.07, 0, -0.34), (0.07, 0, 0.52), 0.055, 0.055)(q)),
    smin(cone((0.07, 0, 0.52), (0.36, 0, 0.28), 0.10, 0.075)(q), cone((0.36, 0, 0.28), (0.34, 0, 0.02), 0.075, 0.02)(q), 0.06),
)
p.forme(nf, (-0.5, -0.2, -0.62), (0.5, 0.2, 0.7), 0.03, hx("ffcf5a"), 1500)
p.fin(60)
p = Piece("Cle")
p.forme(
    lambda q: np.minimum(
        np.minimum(
            np.hypot(np.hypot(q[..., 0], q[..., 2] - 0.30) - 0.17, q[..., 1]) - 0.05,
            cone((0, 0, 0.14), (0, 0, -0.42), 0.045, 0.045)(q),
        ),
        np.minimum(ellip((0.10, 0, -0.36), (0.11, 0.04, 0.04))(q), ellip((0.08, 0, -0.22), (0.09, 0.04, 0.04))(q)),
    ),
    (-0.3, -0.1, -0.55),
    (0.3, 0.1, 0.6),
    0.022,
    hx("ffb52e"),
    1400,
)
p.fin(60)
p = Piece("FeuilleL")
n = 60
PT = []
for i in range(n):
    a = i / n * 2 * pi
    r = 0.30 + 0.16 * abs(cos(2.5 * (a - pi / 2))) ** 0.6 + 0.05 * cos(15 * (a - pi / 2)) - 0.10 * (abs(a - 1.5 * pi) < 0.18)
    PT.append((r * cos(a), r * sin(a)))
F = (
    [(2 * i, 2 * ((i + 1) % n), 2 * n) for i in range(n)]
    + [(2 * ((i + 1) % n) + 1, 2 * i + 1, 2 * n + 1) for i in range(n)]
    + [(2 * ((i + 1) % n), 2 * i, 2 * i + 1, 2 * ((i + 1) % n) + 1) for i in range(n)]
)
p.ajout(
    [(x, y0, z) for x, z in PT for y0 in (-0.02 + 0.10 * (x * x + z * z), 0.02 + 0.10 * (x * x + z * z))]
    + [(0, -0.02, 0), (0, 0.02, 0)],
    F,
    hx("ff8a3c"),
)
p.bloc((0, 0.02, -0.42), (0.02, 0.02, 0.16), hx("a8502a"), 0.01)
p.fin(60)
bpy.ops.export_scene.gltf(
    filepath=D + "/../../jeu/modeles/temple2.glb",
    export_format="GLB",
    export_vertex_color="ACTIVE",
    export_all_vertex_colors=True,
)
g = lambda x, y, z: [x, z, -y]
A = [(i + 0.5) / 4 * 2 * pi for i in range(4)]
json.dump(
    {
        "sols": SOLS,
        "roues": [g(-6.6, 18.5, 0), g(6.6, 16.5, 0), g(7, 25.9, 1.72)],
        "hiboux": [g(-7.2, 49.5, 0), g(7.2, 51, 0), g(0, 53.2, 0)],
        "herses": [g(0, 29, 0), g(0, 55.2, 0), g(0, 107.8, 4)],
        "events": [g(0, 67.2, -1.6) + [2.4, 12.0], g(0, 78, -2.4) + [2.6, 16.0]],
        "tambours": [g(-12.5, 73, 2.4), g(12.5, 77, 3.2), g(0, 90, 1.6)],
        "arene": g(0, 124, 4),
        "bouches": [g(9.4 * cos(a), 124 + 9.4 * sin(a), 4) for a in A],
        "etapes": [g(0, -2.5, 0.2), g(0, 31.5, 0.2), g(0, 59, 0.2), g(0, 101, 4.2)],
        "ennemis": [
            g(-3, 19, 0) + ["grognon", 0],
            g(3, 16, 0) + ["grognon", 0],
            g(0, 24, 0) + ["cracheur", 0],
            g(-4, 43, 0) + ["chauve", 1],
            g(4, 44, 0) + ["grognon", 1],
            g(-1.5, 103, 4) + ["fouisseur", 2],
        ],
        "timbres": [g(-7.6, 26, 0.9), g(8.4, 38.5, 0.9), g(0, 78, 11.5), g(-3.6, 105.5, 4.9)],
    },
    open(D + "/../../jeu/modeles/temple2.json", "w"),
)
print("TEMPLE2", {o.name: len(o.data.polygons) for o in bpy.data.objects})
