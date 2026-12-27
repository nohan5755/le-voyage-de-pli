"""Les poteaux indicateurs et les deux enseignes utiles, dans les autres langues du jeu → jeu/modeles/panneaux.glb
Le dessin des poteaux est celui de decor.py, lu tel quel : seuls les mots changent. Panneau0_en, EnseignePoste_en, EnseigneMairie_en…"""

import sys

D = sys.argv[sys.argv.index("--") + 1]
sys.path.insert(0, D)
exec(open(D + "/outils_decor.py").read())
_src = open(D + "/decor.py").read()
_src = _src[_src.index("def panneau(") : _src.index('p = Piece("Caisse")')]
MOTS = {
    "en": dict(Relais="Post", Lagon="Lagoon", Moulin="Windmill", Temple="Temple", Village="Village", Phare="Lighthouse", Belvédère="Lookout", Orgues="Organ", Cascade="Waterfall", Bergerie="Sheepfold", Piliers="Pillars", Vergers="Orchards", Plateau="Plateau", POSTE="POST", MAIRIE="TOWN HALL", **{"Nuit-Blanche": "Wideawake"}),
    "es": dict(Relais="Correos", Lagon="Laguna", Moulin="Molino", Temple="Templo", Village="Pueblo", Phare="Faro", Belvédère="Mirador", Orgues="Órgano", Cascade="Cascada", Bergerie="Aprisco", Piliers="Pilares", Vergers="Huertos", Plateau="Meseta", POSTE="CORREOS", MAIRIE="ALCALDÍA", **{"Nuit-Blanche": "Nochenvela"}),
    "de": dict(Relais="Post", Lagon="Lagune", Moulin="Mühle", Temple="Tempel", Village="Dorf", Phare="Leuchtturm", Belvédère="Ausblick", Orgues="Orgel", Cascade="Wasserfall", Bergerie="Schafstall", Piliers="Säulen", Vergers="Obstgärten", Plateau="Hochebene", POSTE="POST", MAIRIE="RATHAUS", **{"Nuit-Blanche": "Schlaflosingen"}),
}  # fmt: skip
BLM = hx("3f7fbf")  # le bleu du fronton de la mairie, dans decor2.py
for LG, M in MOTS.items():
    J = np.random.default_rng(29)
    exec(_src.replace("    p = Piece(nom)", "    p = Piece(nom + '_' + LG)\n    L = [(M.get(m, m), x, y) for m, x, y in L]", 1))
    # une planchette neuve, posée juste devant l'ancien mot, dans le repère de la maison
    for nom, mot, x, z, large, haut, corps, fond, prof in (("EnseignePoste", M["POSTE"], 3.047, 2.70, 0.74, 0.185, 0.27, TEAL, 0.007), ("EnseigneMairie", M["MAIRIE"], 3.386, 2.57, 0.50, 0.125, 0.20, BLM, 0.008)):
        p = Piece(nom + "_" + LG)
        p.bloc((x, 0, z), (prof, large, haut), fond, 0.003, var=0, mat="bois")
        lt = ecrire(Piece("mesure"), mot, lambda a, q: V(0, 0, 0), corps, CREM)
        c = corps * min(1.0, 2 * (large - 0.05) / lt)
        ecrire(p, mot, lambda a, q: V(x + prof + 0.003, a, z + q), c, CREM)
        p.fin()
bpy.ops.export_scene.gltf(filepath=D + "/../../jeu/modeles/panneaux.glb", export_format="GLB", export_vertex_color="ACTIVE", export_all_vertex_colors=False)
print("PANNEAUX", sorted(o.name for o in bpy.data.objects if o.type == "MESH"))
