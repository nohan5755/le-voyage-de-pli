"""Le temple sous la colline : à l'intérieur du rêve de l'île. temple.glb + temple.json (repère Blender, y vers l'avant)"""

import sys

D = sys.argv[sys.argv.index("--") + 1]
sys.path.insert(0, D)
exec(open(D + "/outils_temple.py").read())  # partagé tel quel, avec ses variables

p = Piece("Salle")
dalle(p, 0, 0, 0, 7, 6)
[fut(p, s * 5.6, y, 0, h, 0.5, c) for s, y, h, c in ((-1, -4, 4.6, 0), (1, -4, 4.6, 0), (-1, 4, 2.8, 1), (1, 4, 4.6, 0))]
for i in range(4):
    p.bloc(
        (0, 6.6 + i * 1.1, -0.28 + 0.04 * sin(i * 2)), (1.9, 0.50, 0.26), PC if i % 2 else PO, 0.07, rot(0, 0, G.uniform(-3, 3))
    )
dalle(p, 0, 20, 0, 10, 9.4)
[fut(p, s * 8.8, y, 0, h, 0.55, c) for s, y, h, c in ((-1, 12.5, 5.5, 0), (1, 12.5, 3.6, 1), (-1, 20, 3.6, 1), (1, 20, 5.5, 0))]
p.bloc((-7, 26.4, 0.62), (2.0, 1.8, 0.62), PO, 0.10)
p.bloc((-7, 26.4, 1.28), (1.8, 1.6, 0.08), PC, 0.05)
mur(p, 29, 0, 9.6, 4.4, 1.7)
dalle(p, 0, 32.2, 0, 5, 2.6)
for x, y, z, r in ((0, 47, 4.5, 3.2), (-9, 64, 6, 3.2), (9, 70.5, 8.5, 3.0)):
    dalle(p, x, y, z, r, r, 1.6, True)
# évents : le souffle de l'île passe par ces anneaux de pierre
for x, y, z in ((0, 41, -2), (0, 66, 0)):
    p.tour(
        (x, y, z - 3.0),
        [(0.9, 0), (1.5, 1.6), (2.1, 2.6), (2.15, 3.0), (1.6, 3.0), (1.4, 2.4)],
        [PO * 0.9, PO, PC, OR2, OR2, hx("5a3a4c")],
        18,
    )
dalle(p, 0, 88, 4, 10, 10)
[
    fut(p, s * 8.8, y, 4, h, 0.55, c)
    for s, y, h, c in ((-1, 80, 5.5, 0), (1, 80, 5.5, 0), (-1, 88, 2.7, 1), (1, 88, 5.5, 0), (-1, 95.5, 5.5, 0))
]
mur(p, 98, 4, 9.6, 4.4, 1.7)
dalle(p, 0, 102.6, 4, 3.6, 4.8)
seuil(p, 107.95, 4, 3.6, 1.05)  # le passage continue jusqu'aux dalles rondes de l'arène
# arène : sol rond en cercles, muret et colonnes
Z = 4
C = (0, 124)
for r0, r1, n, c in (
    (0, 2.6, 6, OR2),
    (2.6, 5.2, 12, PC),
    (5.2, 7.8, 18, PO),
    (7.8, 10.4, 24, PC),
    (10.4, 13.0, 30, PO),
    (13.0, 15.6, 34, TURQ * 0.55 + PC * 0.45),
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
    lambda P: np.where(np.sin(P[:, 2:] * 1.6 + 0.8 * np.sin(P[:, :1] * 0.6)) > 0.35, hx("b9a0c8"), hx("d8b7c6")),
    5200,
)
for i in range(40):
    a = (i + 0.5) / 40 * 2 * pi
    if abs(((a + pi / 2 + pi) % (2 * pi)) - pi) < 0.17:
        continue
    for r in range(2 if i % 5 else 3):
        p.bloc(
            (15.2 * cos(a), 124 + 15.2 * sin(a), Z + 0.42 + r * 0.85),
            (0.42, 1.14, 0.41),
            PC * (1 - 0.05 * (r % 2)),
            0.08,
            rot(0, 0, np.degrees(a)),
            var=0.06,
        )
for i in range(10):
    a = (i + 0.5) / 10 * 2 * pi + pi / 2
    fut(p, 16.4 * cos(a), 124 + 16.4 * sin(a), Z - 0.4, 6.4 if i % 3 else 3.6, 0.7, not i % 3)
p.fin()
# les côtes de l'île : on est bien à l'intérieur de quelqu'un
p = Piece("Cotes")
for k in range(9):
    y = -8 + k * 19.0
    for s in (-1, 1):
        w = 26 + 5 * sin(k * 1.3)
        pts = [
            (s * w * 0.72, y, -26),
            (s * w * 1.02, y + 1, -10),
            (s * w * 1.05, y + 2, 6),
            (s * w * 0.86, y + 3, 20),
            (s * w * 0.45, y + 4, 29),
            (s * w * 0.10, y + 5, 31.5),
        ]
        rs = [1.2, 1.9, 2.2, 2.0, 1.6, 0.8]

        def f(q, pts=pts, rs=rs):
            d = None
            for a, b, ra, rb in zip(pts, pts[1:], rs, rs[1:]):
                e = cone(a, b, ra, rb)(q)
                d = e if d is None else smin(d, e, 0.9)
            return d

        A = np.array(pts)
        p.forme(f, A.min(0) - 2.6, A.max(0) + 2.6, 0.62, lambda P: OS * (0.90 + 0.10 * np.sin(P[:, 2:] * 0.8)), 1100)
p.fin(60)
p = Piece("Cristal")
p.tour(
    (0, 0, 0), [(0.55, 0), (0.6, 0.12), (0.42, 0.25), (0.34, 0.55), (0.46, 0.62), (0.40, 0.70)], [PO, PC, PC, PC, OR2, OR2], 10
)
p.fin()
p = Piece("CristalV")
p.tour((0, 0, 0), [(0.0, -0.62), (0.34, -0.1), (0.30, 0.30), (0.0, 0.78)], hx("dff6ff"), 6)
p.fin(10)
p = Piece("Dalle")
p.tour(
    (0, 0, 0),
    [(1.25, -0.3), (1.25, 0.10), (1.12, 0.22), (0.9, 0.22), (0.86, 0.17), (0.3, 0.17)],
    [PO, PO, PC, OR2, TURQ, TURQ],
    20,
)
for k in range(5):
    a = k / 5 * 2 * pi + pi / 2
    p.bloc((0.55 * cos(a), 0.55 * sin(a), 0.19), (0.22, 0.07, 0.03), OR2, 0.02, rot(0, 0, np.degrees(a)))
p.fin()
p = Piece("Herse")
for i in range(5):
    p.tour((-1.36 + i * 0.68, 0, 0), [(0.13, 0.0), (0.16, 0.1), (0.13, 0.2), (0.13, 4.2), (0.02, 4.6)], hx("7a6bb0"), 8)
for z in (1.1, 2.5, 3.8):
    p.bloc((0, 0, z), (1.72, 0.10, 0.10), hx("5d4f96"), 0.03)
p.bloc((0, -0.12, 2.5), (0.42, 0.10, 0.42), OR2, 0.08, rot(0, 45, 0))
p.fin()
p = Piece("Braise")


def br(q):
    a = np.arctan2(q[..., 0], q[..., 2])
    r = np.hypot(q[..., 0], q[..., 2])
    return (np.hypot(r - 0, q[..., 1] * 1.9) - (0.42 + 0.20 * np.cos(5 * a) * np.clip(r / 0.3, 0, 1))) * 0.55


p.forme(
    br,
    (-0.75, -0.45, -0.75),
    (0.75, 0.45, 0.75),
    0.05,
    lambda P: np.where(np.linalg.norm(P, axis=1)[:, None] < 0.36, hx("fff3b0"), hx("ff9a3d")),
    1200,
)
p.fin(60)
p = Piece("Coeur")


def coe(q):
    x = q[..., 0] * 2.6
    z = q[..., 2] * 2.6
    y = q[..., 1] * 3.2
    a = x * x + 2.0 * y * y + z * z - 1
    v = a**3 - x * x * z**3 - 0.1 * y * y * z**3
    g = np.maximum(np.abs(a) * 3 + 0.4, 0.4)
    return v / g / 2.6 * 0.5


p.forme(coe, (-0.55, -0.35, -0.5), (0.55, 0.35, 0.55), 0.035, hx("f2604d"), 1200)
p.fin(60)
bpy.ops.export_scene.gltf(
    filepath=D + "/../../jeu/modeles/temple.glb", export_format="GLB", export_vertex_color="ACTIVE", export_all_vertex_colors=True
)
g = lambda x, y, z: [x, z, -y]
json.dump(
    {
        "sols": SOLS,
        "entree": g(0, -2.5, 0.2),
        "cristaux": [g(-7, 18, 0), g(7, 23, 0), g(-7, 26.4, 1.36)],
        "herses": [g(0, 29, 0), g(0, 98, 4), g(0, 108.3, 4)],
        "events": [g(0, 41, -2), g(0, 66, 0)],
        "anneaux": [g(-5, 56.5, 11.5)],
        "ilots": [g(0, 47, 4.5), g(-9, 64, 6), g(9, 70.5, 8.5)],
        "dalles": [g(-6, 83.5, 4), g(6, 87, 4), g(0, 94, 4)],
        "arene": g(0, 124, 4),
        "etapes": [g(0, -2.5, 0.2), g(0, 31.5, 0.2), g(0, 80.5, 4.2), g(0, 102, 4.2)],
        "ennemis": [
            g(-3, 19, 0) + ["grognon"],
            g(3, 16, 0) + ["grognon"],
            g(4, 24, 0) + ["chauve"],
            g(0, 89, 4) + ["ronfleur"],
            g(-4, 92, 4) + ["chauve"],
            g(5, 93, 4) + ["grognon"],
        ],
        "timbres": [g(7, 13, 0.9), g(0, 47, 5.6), g(9, 70.5, 9.6), g(-8, 96, 4.9)],
    },
    open(D + "/../../jeu/modeles/temple.json", "w"),
)
print("TEMPLE", {o.name: len(o.data.polygons) for o in bpy.data.objects})
