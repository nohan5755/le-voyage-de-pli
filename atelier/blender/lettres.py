"""Le titre, les bandes du menu et l'icône, en vrai papier plié. L'ossature des lettres vient d'ossature.py, comme celle de la police du jeu.
blender --background --python lettres.py -- <dossier> <travail>[,travail] ; une image par lettre, au fond transparent, plus reperes.json
travaux : titre, pli, ruban, icone ; l'assemblage se fait ensuite dans scripts/enseigne.py"""

import bpy, sys, json, os
import numpy as np
from math import sin, cos, pi, radians, hypot

SORTIE, TRAVAUX = sys.argv[sys.argv.index("--") + 1 :][:2]
os.makedirs(SORTIE, exist_ok=True)
hx = lambda s: [(int(s[i : i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4)] + [1]
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ossature import capitales

W = 0.235  # largeur de la bande ; une capitale fait 1 de haut
B = W / 2
G = capitales(W)
PAPIER, ENVERS = "fff6e6", "fbecd2"  # le papier de l'enseigne : une seule couleur, l'envers à peine plus chaud


# --- la feuille : chaque tronçon va d'un pli à l'autre, et chaque pli la fait monter d'un cran
def _coupe(d, c, bout):
    n = np.array([-d[1], d[0]])
    if c == "h":
        return np.array([1.0, 0.0])
    if c == "v":
        return np.array([0.0, 1.0])
    a = radians(c)
    return n * cos(a) + d * sin(a)


def tronc(pts, c0, c1, w=W, z0=0.0, dz=0.055, bombe=0.02, u0=0.0, n=(14, 5)):
    """[(sommets, faces, uv, recto ?)] ; uv : longueur parcourue et place en travers (-1 à 1)"""
    P = np.array(pts, float)
    D = np.diff(P, axis=0)
    L = np.hypot(*D.T)
    D = D / L[:, None]
    R = []
    for k in range(len(D)):
        d = D[k]
        nn = np.array([-d[1], d[0]])
        f0 = _coupe(d, c0, 0) if k == 0 else D[k - 1] + d
        f1 = _coupe(d, c1, 1) if k == len(D) - 1 else d + D[k + 1]
        s0 = w / 2 * (f0 @ d) / (f0 @ nn)
        s1 = L[k] + w / 2 * (f1 @ d) / (f1 @ nn)
        s1b = L[k] - w / 2 * (f1 @ d) / (f1 @ nn)
        V, U = [], []
        for i in range(n[0] + 1):
            t = i / n[0]
            for j in range(n[1] + 1):
                v = j / n[1] * 2 - 1
                a = s0 * v
                b = L[k] + (s1 - L[k]) * v
                s = a + (b - a) * t
                q = P[k] + d * s + nn * v * w / 2
                V.append((q[0], q[1], z0 + dz * (k + t) + bombe * sin(pi * t) * (0.35 + 0.65 * (1 - v * v))))
                U.append((u0 + s, v))
        F = [
            (i * (n[1] + 1) + j, (i + 1) * (n[1] + 1) + j, (i + 1) * (n[1] + 1) + j + 1, i * (n[1] + 1) + j + 1)
            for i in range(n[0])
            for j in range(n[1])
        ]
        R.append((V, F, U, k % 2 == 0))
        u0 += L[k]
    return R


# --- matières
def papier(nom, c, filet=None, avion=False, grain=0.045):
    """un papier mat ; filet : une ligne imprimée près des bords ; avion : le liseré oblique du courrier aérien"""
    m = bpy.data.materials.new(nom)
    m.use_nodes = True
    N, L = m.node_tree.nodes, m.node_tree.links
    b = N["Principled BSDF"]
    b.inputs["Roughness"].default_value = 0.85
    b.inputs["Specular IOR Level"].default_value = 0.18
    uv = N.new("ShaderNodeUVMap")
    sep = N.new("ShaderNodeSeparateXYZ")
    L.new(uv.outputs[0], sep.inputs[0])

    def math(op, a, b_=None, c_=None):
        q = N.new("ShaderNodeMath")
        q.operation = op
        for i, v in enumerate((a, b_, c_)):
            if v is None:
                continue
            if isinstance(v, (int, float)):
                q.inputs[i].default_value = v
            else:
                L.new(v, q.inputs[i])
        return q.outputs[0]

    def melange(f, a, b_):
        q = N.new("ShaderNodeMix")
        q.data_type = "RGBA"
        L.new(f, q.inputs[0])
        for i, v in ((6, a), (7, b_)):
            if isinstance(v, list):
                q.inputs[i].default_value = v
            else:
                L.new(v, q.inputs[i])
        return q.outputs[2]

    bruit = N.new("ShaderNodeTexNoise")
    bruit.inputs["Scale"].default_value = 38
    bruit.inputs["Detail"].default_value = 6
    geo = N.new("ShaderNodeNewGeometry")
    L.new(geo.outputs["Position"], bruit.inputs["Vector"])
    k = math("MULTIPLY_ADD", bruit.outputs[0], grain * 2, 1 - grain)
    col = N.new("ShaderNodeRGB")
    col.outputs[0].default_value = c
    s = col.outputs[0]
    av = math("ABSOLUTE", sep.outputs[1])
    if avion:
        o = math("FRACT", math("MULTIPLY", math("ADD", sep.outputs[0], math("MULTIPLY", sep.outputs[1], W * 0.5)), 4.2))
        bande = math("GREATER_THAN", av, 0.70)
        r1 = math("MULTIPLY", bande, math("LESS_THAN", o, 0.30))
        r2 = math("MULTIPLY", bande, math("MULTIPLY", math("GREATER_THAN", o, 0.50), math("LESS_THAN", o, 0.80)))
        s = melange(r1, s, hx("ef5a45"))
        s = melange(r2, s, hx("2a8fc0"))
    if filet:
        q = math("MULTIPLY", math("GREATER_THAN", av, 0.66), math("LESS_THAN", av, 0.76))
        s = melange(q, s, filet)
    mul = N.new("ShaderNodeMix")
    mul.data_type = "RGBA"
    mul.blend_type = "MULTIPLY"
    mul.inputs[0].default_value = 1
    L.new(s, mul.inputs[6])
    comb = N.new("ShaderNodeCombineColor")
    for i in range(3):
        L.new(k, comb.inputs[i])
    L.new(comb.outputs[0], mul.inputs[7])
    L.new(mul.outputs[2], b.inputs["Base Color"])
    bosse = N.new("ShaderNodeBump")
    bosse.inputs["Strength"].default_value = 0.10
    bosse.inputs["Distance"].default_value = 0.004
    L.new(bruit.outputs[0], bosse.inputs["Height"])
    L.new(bosse.outputs[0], b.inputs["Normal"])
    return m


def feuille(nom, V, F, U, mat, ep=0.012, lisse=True):
    me = bpy.data.meshes.new(nom)
    me.from_pydata(V, [], F)
    c = me.uv_layers.new(name="UVMap")
    for l in me.loops:
        c.data[l.index].uv = U[l.vertex_index]
    me.materials.append(mat)
    me.polygons.foreach_set("use_smooth", [lisse] * len(me.polygons))
    o = bpy.data.objects.new(nom, me)
    bpy.context.collection.objects.link(o)
    m = o.modifiers.new("e", "SOLIDIFY")
    m.thickness = ep
    m.offset = -1
    m = o.modifiers.new("a", "EDGE_SPLIT")  # le papier garde une arête vive
    m.split_angle = radians(35)
    return o


def lettre(nom, recto, verso, ech=1.0, pos=(0, 0), envers=False, **k):
    L = []
    for q in G[nom][1]:
        pts, c0, c1 = q[:3]
        if c0 == "o":  # un anneau se referme sur son premier pli
            pts, c0, c1 = pts + pts[:1], 45, 135
        ordre = q[3] if len(q) > 3 else 0
        sens = -1 if len(pts) > 3 and nom in ("O", "Q", "P", "R", "D", "B") else 1
        dz = 0.055 * sens
        z0 = ordre * 0.16 + (0.055 * (len(pts) - 1) if sens < 0 else 0)
        for V, F, U, r in tronc(pts, c0, c1, z0=z0, dz=dz, **k):
            V = [(x * ech + pos[0], y * ech + pos[1], z * ech) for x, y, z in V]
            L.append(feuille(nom, V, F, U, recto if r != envers else verso, 0.012 * ech))
    return L


# --- le studio : lumière du jour en haut à gauche, fond transparent
def studio(ech=48):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.render.engine = "CYCLES"
    try:
        p = bpy.context.preferences.addons["cycles"].preferences
        p.compute_device_type = "METAL"
        p.get_devices()
        for d in p.devices:
            d.use = True
        s.cycles.device = "GPU"
    except Exception as e:
        print("GPU", e)
    s.cycles.samples = ech
    s.cycles.use_denoising = True
    s.cycles.max_bounces = 4
    s.render.film_transparent = True
    s.view_settings.view_transform = "Standard"
    s.render.image_settings.color_mode = "RGBA"
    w = bpy.data.worlds.new("w")
    s.world = w
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.80, 0.88, 1.0, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 0.62
    l = bpy.data.lights.new("s", "SUN")
    l.energy = 2.3
    l.angle = radians(9)
    l.color = (1.0, 0.95, 0.86)
    o = bpy.data.objects.new("s", l)
    o.rotation_euler = (radians(-34), radians(-40), 0)
    s.collection.objects.link(o)
    c = bpy.data.cameras.new("c")
    c.type = "ORTHO"
    c.clip_end = 50
    k = bpy.data.objects.new("c", c)
    k.location = (0, 0, 20)
    s.collection.objects.link(k)
    s.camera = k
    return s


def photo(s, fichier, x0, y0, l, h, ppu):
    """cadre [x0, x0+l] x [y0, y0+h], ppu points par unité"""
    s.render.resolution_x = int(round(l * ppu))
    s.render.resolution_y = int(round(h * ppu))
    s.camera.location = (x0 + l / 2, y0 + h / 2, 20)
    s.camera.data.ortho_scale = max(l, h)
    s.render.filepath = os.path.join(SORTIE, fichier)
    bpy.ops.render.render(write_still=True)


def vider():
    for o in list(bpy.data.objects):
        if o.type == "MESH":
            bpy.data.objects.remove(o)


# --- le renard : une enveloppe dont le rabat fait le museau. Deux de large, un quart de plus que haute
def poly(nom, P, mat, z=0.0, ep=0.03, plis=None, uvw=0.5):
    """un pan de papier à arêtes vives ; P : (x, y[, z])"""
    V = [(q[0], q[1], (q[2] if len(q) > 2 else 0) + z) for q in P]
    F = plis or [tuple(range(len(P)))]
    return feuille(nom, V, F, [(q[0], q[1] * uvw) for q in P], mat, ep, False)


def disque(nom, c, r, mat, z, n=28, ry=None, ep=0.02, a0=0.0, a1=2 * pi):
    a = np.linspace(a0, a1, n, endpoint=False)
    return poly(nom, [(c[0] + r * cos(b), c[1] + (ry or r) * sin(b)) for b in a], mat, z, ep)


def arc(nom, c, r, w, mat, z, a0, a1, n=16):
    a = np.linspace(a0, a1, n)
    V = [(c[0] + (r + s * w * (1 - abs(2 * i / (n - 1) - 1) ** 3 * 0.6)) * cos(b), c[1] + (r + s * w * (1 - abs(2 * i / (n - 1) - 1) ** 3 * 0.6)) * sin(b), z) for i, b in enumerate(a) for s in (-1, 1)]
    F = [(2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2) for i in range(n - 1)]
    return feuille(nom, V, F, [(0, 0)] * len(V), mat, 0.02)


def matieres_renard():
    return dict(
        o=papier("o", hx("f4702c")), oc=papier("oc", hx("ff8d42")), of=papier("of", hx("d9531f")), c=papier("c", hx("fff4de")), cf=papier("cf", hx("ecd9bb")),
        cb=papier("cb", hx("fffaf0")), p=papier("p", hx("3a2433")), ro=papier("ro", hx("ff9f8a")), n=papier("n", hx("2c1a28")),
        av=papier("av", hx("fff4de"), None, True), r=papier("rr", hx("ef5a45")), b=papier("bb", hx("2a8fc0")),
    )  # fmt: skip


def renard(m, yeux=True, tete=True, clos=False, avion=True):
    if tete:
        # les oreilles, pliées en deux dans leur hauteur ; la pointe de droite retombe
        for s in (-1, 1):
            e = lambda x, y, z=0.0: (s * x, y, z)
            pt = e(0.93, 1.50) if s < 0 else e(0.86, 1.24)
            P = [e(0.985, 0.66), pt if s < 0 else e(0.99, 1.20), e(0.22, 0.66), e(0.60, 0.64, 0.12)]
            f = (lambda *k: [tuple(k)]) if s > 0 else (lambda *k: [tuple(reversed(k))])
            if s < 0:
                poly("oreille", P, m["o"], -0.02, 0.03, f(0, 3, 1) + f(3, 2, 1))
                Q = [e(0.90, 0.72, 0.03), e(0.88, 1.28, 0.02), e(0.46, 0.74, 0.05), e(0.64, 0.72, 0.13)]
                poly("oreille d", Q, m["p"], 0.02, 0.015, f(0, 3, 1) + f(3, 2, 1))
            else:
                P = [e(0.985, 0.66), e(0.98, 1.17), e(0.70, 1.13), e(0.22, 0.66), e(0.60, 0.64, 0.12)]
                poly("oreille", P, m["o"], -0.02, 0.03, f(0, 1, 4) + f(4, 1, 2) + f(4, 2, 3))
                Q = [e(0.90, 0.72, 0.03), e(0.89, 1.06, 0.03), e(0.70, 1.03, 0.05), e(0.46, 0.74, 0.05), e(0.64, 0.72, 0.13)]
                poly("oreille d", Q, m["p"], 0.02, 0.015, f(0, 1, 4) + f(4, 1, 2) + f(4, 2, 3))
                poly("pointe", [e(1.00, 1.175, 0.06), e(0.67, 1.13, 0.06), e(0.62, 0.86, 0.13)], m["cb"], 0.03, 0.02, f(0, 1, 2))
        # le corps de l'enveloppe et ses trois rabats du dessous
        poly("dos", [(-1, -0.70), (1, -0.70), (1, 0.70), (-1, 0.70)], m["cf"], 0.0, 0.05)
        for s in (-1, 1):
            f = [(0, 1, 2)] if s < 0 else [(2, 1, 0)]
            poly("joue", [(s, 0.70, 0.02), (s, -0.70, 0.02), (s * 0.06, -0.02, 0.07)], m["cb"], 0.05, 0.02, f)
        poly("bas", [(-1, -0.70, 0.02), (1, -0.70, 0.02), (0.16, 0.02, 0.09), (-0.16, 0.02, 0.09)], m["c"], 0.09, 0.02)
        if avion:
            for i in range(9):
                x = -0.925 + i * 0.2235
                poly("liseré", [(x - 0.055, -0.70), (x + 0.055, -0.70), (x + 0.105, -0.60), (x - 0.005, -0.60)], m["r" if i % 2 else "b"], 0.135, 0.006)
        # le rabat du dessus : le masque roux, plié sur son arête, jusqu'au museau
        A, C, D, E_, N = (-1, 0.70, 0.02), (0, 0.70, 0.13), (1, 0.70, 0.02), (0.07, -0.33, 0.17), (-0.07, -0.33, 0.17)
        poly("masque g", [A, N, (0, -0.33, 0.20), C], m["oc"], 0.10, 0.03)
        poly("masque d", [C, (0, -0.33, 0.20), E_, D], m["o"], 0.10, 0.03)
        # la truffe : le cachet de cire
        a = np.linspace(0, 2 * pi, 40, endpoint=False)
        poly("truffe", [(0.185 * (1 + 0.05 * sin(5 * b + 1)) * cos(b), -0.34 + 0.145 * (1 + 0.06 * sin(4 * b)) * sin(b)) for b in a], m["n"], 0.36, 0.06)
        disque("reflet", (-0.06, -0.29), 0.045, m["cb"], 0.375, 18, 0.028, 0.006)
        for s in (-1, 1):
            disque("rose", (s * 0.66, 0.06), 0.105, m["ro"], 0.14, 24, 0.062, 0.008)
    if yeux:
        for s in (-1, 1):
            if clos:
                arc("oeil", (s * 0.37, 0.20), 0.115, 0.024, m["n"], 0.27, radians(20), radians(160))
            else:
                disque("oeil", (s * 0.37, 0.24), 0.072, m["n"], 0.27, 26, 0.105, 0.02)
                disque("éclat", (s * 0.37 - 0.022, 0.285), 0.024, m["cb"], 0.285, 16, 0.028, 0.006)


CADRES = {}


def cadre(s, nom, x0, y0, l, h, ppu):
    photo(s, nom + ".png", x0, y0, l, h, ppu)
    CADRES[nom] = [x0, y0, l, h, ppu]


if "titre" in TRAVAUX:
    s = studio(40)
    r, v = papier("r", hx(PAPIER)), papier("v", hx(ENVERS))
    for n in "LEVOYAGDTHJURNFIS":  # les mots de tous les titres : français, anglais, espagnol, allemand
        if "t_" + n not in CADRES:
            vider()
            lettre(n, r, v)
            cadre(s, "t_" + n, -0.12, -0.14, G[n][0] + 0.24, 1.28, 230)
if "pli" in TRAVAUX:
    s = studio(48)
    r, v = papier("r", hx(PAPIER), None, False, 0.03), papier("v", hx(ENVERS), None, False, 0.03)
    lettre("P", r, v)
    cadre(s, "p_P", -0.10, -0.12, 0.92, 1.24, 640)
    vider()
    # la barre du L est longue : c'est là que Pli vient se poser
    for V, F, U, k in tronc([(B, 1), (B, B), (1.02, B)], 14, -14, n=(24, 5)):
        feuille("L", V, F, U, r if k else v)
    cadre(s, "p_L", -0.10, -0.12, 1.24, 1.24, 640)
    vider()
    for V, F, U, k in tronc([(B, 1), (B, 0)], 14, 14, n=(24, 5)):
        feuille("I", V, F, U, r)
    cadre(s, "p_I", -0.10, -0.14, 0.44, 1.28, 640)
    # le ruban du sous-titre, ses deux bouts repliés dessous en queue d'aronde
    vider()
    r, v = papier("s", hx("6a3a5c"), hx("ffb668")), papier("s2", hx("3f2138"))
    for V, F, U, k in tronc([(0.10, 0), (1.60, 0)], 12, -12, w=0.172, z0=0.10, bombe=0.012, n=(40, 5)):
        feuille("ruban", V, F, U, r)
    for s_, x in ((-1, 0.10), (1, 1.60)):
        q = lambda a, b, c: (x + s_ * a, b, c)
        P = [q(-0.07, -0.128, 0.02), q(0.135, -0.128, 0.02), q(0.075, -0.045, 0.02), q(0.135, 0.040, 0.02), q(-0.07, 0.040, 0.02)]
        poly("bout", P if s_ > 0 else P[::-1], r, 0, 0.012)
        P = [q(-0.018, -0.086, 0.085), q(-0.07, -0.128, 0.03), q(-0.07, -0.070, 0.03)]
        poly("pli", P[::-1] if s_ > 0 else P, v, 0, 0.004)
    cadre(s, "p_ruban", -0.10, -0.20, 1.90, 0.36, 640)
if "ruban" in TRAVAUX:
    s = studio(40)
    m = matieres_renard()
    for nom, r in (
        ("b_papier", papier("bp", hx("fff4de"), None, True)),
        ("b_roux", papier("br", hx("f4702c"), hx("ffc07a"))),
        ("b_lagon", papier("bl", hx("2fa9bb"), hx("c9f2ee"))),
    ):
        vider()
        for V, F, U, k in tronc([(0, B), (2.6, B)], -14, -14, bombe=0.03, n=(60, 7)):
            feuille("bande", V, F, U, r)
        cadre(s, nom, -0.05, -0.05, 2.7, 0.35, 496)
    vider()
    N_, A_, M_, K_, P_, B_ = (1, 0.42, 0.1), (-1, 0.26, 0.42), (-0.30, -0.05, 0.10), (-0.26, -0.62, -0.05), (-0.02, -0.18, 0.12), (0.40, -0.68, 0.36)
    poly("quille", [N_, M_, K_], m["of"], 0, 0.01)
    poly("aile", [N_, A_, M_], m["c"], 0.02, 0.01)
    poly("aile 2", [N_, P_, B_], m["c"], 0.03, 0.01, [(0, 1, 2)])
    cadre(s, "b_avion", -1.1, -0.8, 2.2, 1.4, 90)
if "icone" in TRAVAUX:
    s = studio(64)
    m = matieres_renard()
    renard(m, True, True, False)
    cadre(s, "i_renard", -1.16, -0.86, 2.32, 2.50, 340)
    vider()
    # le ciel : un éventail de papier plissé, et des nuages découpés
    ciel, n1, n2 = papier("ciel", hx("35b9d8")), papier("n1", hx("fffaf0")), papier("n2", hx("bfeaf2"))
    c, N_ = (0.0, -0.62), 32
    for i in range(N_):
        a0, a1 = 2 * pi * i / N_, 2 * pi * (i + 1) / N_
        z = (0.0, 0.42) if i % 2 else (0.42, 0.0)
        poly("pli", [(*c, 0.1), (c[0] + 4 * cos(a0), c[1] + 4 * sin(a0), z[0]), (c[0] + 4 * cos(a1), c[1] + 4 * sin(a1), z[1])], ciel, -1.0, 0.01)
    for z, mat, R_ in (
        (0.15, n2, [(-1.25, -0.62, 0.42), (-0.62, -0.72, 0.40), (0.05, -0.80, 0.36), (0.66, -0.66, 0.42), (1.25, -0.52, 0.46)]),
        (0.45, n1, [(-1.30, -0.98, 0.40), (-0.80, -1.00, 0.34), (-0.30, -1.10, 0.34), (0.24, -1.06, 0.36), (0.80, -0.98, 0.38), (1.32, -0.90, 0.42)]),
    ):
        X = np.linspace(-1.6, 1.6, 400)
        Y = np.full_like(X, -1.6)
        for x, y, r in R_:
            q = r * r - (X - x) ** 2
            Y = np.where(q > 0, np.maximum(Y, y + np.sqrt(np.maximum(q, 0))), Y)
        V = [(x, y_, 0 + z) for x, y in zip(X, Y) for y_ in (-1.7, y)]
        F = [(2 * i, 2 * i + 2, 2 * i + 3, 2 * i + 1) for i in range(len(X) - 1)]
        feuille("nuage", V, F, [(0, 0)] * len(V), mat, 0.03, False)
    cadre(s, "i_fond", -1.2, -1.2, 2.4, 2.4, 427)
json.dump(CADRES, open(os.path.join(SORTIE, "reperes_%s.json" % TRAVAUX.replace(",", "_")), "w"))
print("LETTRES", len(CADRES))
