"""Terrain de l'archipel : ile.glb"""

import sys, time

D = sys.argv[sys.argv.index("--") + 1]
sys.path.insert(0, D)
exec(open(D + "/outils_ile.py").read())  # partagé tel quel, avec ses variables

terre("Ile", ile, (-101, -54, -38), (108, 131, 18.5), 0.46, 330000, marge=4.6)
for i, g in enumerate([PUCE, OSCAR, PHARE]):
    r = g[3] * 1.35
    terre(
        "Grand%d" % i,
        galet(*g, 2.0),
        (g[0] - r, g[1] - r, g[2] - g[4] - 4),
        (g[0] + r, g[1] + r, g[2] + 2),
        0.42,
        15000,
        True,
        t=500.0,
    )
for i, g in enumerate(PETITS):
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
    filepath=J + "modeles/ile.glb",
    export_format="GLB",
    export_vertex_color="ACTIVE",
    export_all_vertex_colors=False,
    export_materials="PLACEHOLDER",
)
print("FINI", round(time.time() - t0))
