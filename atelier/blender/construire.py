import sys

D = sys.argv[sys.argv.index("--") + 1]
sys.path.insert(0, D)
MODE = sys.argv[sys.argv.index("--") + 2 :]
from sdf import *

nettoyer()
import renard_corps as r, squelette, apercu, animer, tenues

O = r.fabriquer() + tenues.fabriquer()
A = squelette.creer(O)
animer.cuire(A)
bpy.ops.export_scene.gltf(
    filepath=D + "/../../jeu/modeles/renard.glb",
    export_format="GLB",
    export_animations=True,
    export_animation_mode="ACTIONS",
    export_force_sampling=True,
    export_vertex_color="ACTIVE",
    export_all_vertex_colors=False,
    export_skins=True,
    export_yup=True,
    export_optimize_animation_size=False,
)
apercu.matieres()
c = apercu.scene((260, 300))
s = bpy.context.scene
k = 0
if "planche" in MODE:
    choix = MODE[1:]
    for n, f, T, b in animer.ANIMS:
        if choix and n not in choix:
            continue
        A.animation_data.action = bpy.data.actions[n]
        for j in range(8):
            s.frame_set(int(j / 8 * T * 30), subframe=(j / 8 * T * 30) % 1)
            apercu.viser(c, 48 if n not in ("marche", "course", "esquive") else 80, 8, 3.9)
            apercu.rendu(f"{D}/../../captures/an_{k:03d}.png")
            k += 1
A.animation_data.action = bpy.data.actions["repos"]
s.frame_set(0)
s.frame_end = 96
apercu.viser(c, 30, 8, 3.6)
bpy.ops.wm.save_as_mainfile(filepath=D + "/renard.blend")
