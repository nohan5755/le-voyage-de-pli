"""Terrain de Flanelle : ile2.glb"""

import sys

D = sys.argv[sys.argv.index("--") + 1]
sys.path.insert(0, D)
exec(open(D + "/outils_ile.py").read())  # partagé tel quel, avec ses variables
from ile2_forme import *


def attributs(P, f, loin=False):
    x, y, z = P.T
    n = np.clip(grad(f, P, 0.22)[:, 2], 0, 1)
    lit_la_carte = 0 * x if loin is True else 0 * x + 1 if loin == "patte" else (bord2(x, y) > -1).astype(float)
    return np.stack([0 * x, lit_la_carte, n, np.ones(len(P))], 1)


terre("Flanelle", ile2, (-82, -82, -36), (86, 80, 18), 0.46, 250000, marge=4.6)
for n, s in (("PatteF", 1), ("PatteE", -1)):
    terre(
        n,
        patte(s),
        (-15, 56, -17) if s > 0 else (-15, 87, -17),
        (15, 103, 5) if s > 0 else (15, 137, 5),
        0.30,
        18000,
        "patte",
        4.2,
        500.0,
    )
terre("Poignee", poignee, (-24, 52, -24), (24, 142, 5), 0.30, 50000, "patte", 4.2, 500.0)
for i, g in enumerate(PETITS2):
    r = g[3] * 1.4
    terre(
        "Galet%d" % i,
        galet(*g),
        (g[0] - r, g[1] - r, g[2] - g[4] - 3),
        (g[0] + r, g[1] + r, g[2] + 1.5),
        0.3,
        4500,
        True,
        2.8,
        500.0,
    )
bpy.ops.export_scene.gltf(
    filepath=J + "modeles/ile2.glb",
    export_format="GLB",
    export_vertex_color="ACTIVE",
    export_all_vertex_colors=False,
    export_materials="PLACEHOLDER",
)
print("FINI", round(time.time() - t0))
