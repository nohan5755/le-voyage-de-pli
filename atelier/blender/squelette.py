import bpy
from mathutils import Vector
from renard_corps import TR

OS = [
    ("root", None, (0, 0, 0), (0, 0.12, 0)),
    ("hips", "root", (0, 0, 0.29), (0, 0, 0.36)),
    ("spine", "hips", (0, 0, 0.36), (0, 0, 0.44)),
    ("chest", "spine", (0, 0, 0.44), (0, 0, 0.555)),
    ("neck", "chest", (0, 0, 0.555), (0, 0, 0.64)),
    ("head", "neck", (0, 0, 0.64), (0, 0, 0.95)),
]
for s, c in ((1, "L"), (-1, "R")):
    OS += [
        ("ear1." + c, "head", (s * 0.13, 0.03, 0.93), (s * 0.185, 0.035, 1.04)),
        ("ear2." + c, "ear1." + c, (s * 0.185, 0.035, 1.04), (s * 0.232, 0.045, 1.2)),
        ("arm." + c, "chest", (s * 0.09, 0, 0.515), (s * 0.19, 0, 0.425)),
        ("forearm." + c, "arm." + c, (s * 0.19, 0, 0.425), (s * 0.285, -0.005, 0.335)),
        ("hand." + c, "forearm." + c, (s * 0.285, -0.005, 0.335), (s * 0.335, -0.01, 0.285)),
        ("thigh." + c, "hips", (s * 0.063, 0, 0.275), (s * 0.07, -0.006, 0.165)),
        ("shin." + c, "thigh." + c, (s * 0.07, -0.006, 0.165), (s * 0.072, 0.008, 0.055)),
        ("foot." + c, "shin." + c, (s * 0.072, 0.008, 0.055), (s * 0.077, -0.10, 0.03)),
    ]
OS += [("tail%d" % (i + 1), "hips" if i == 0 else "tail%d" % i, TR[i], TR[i + 1]) for i in range(5)]


def creer(objets, nom="Renard"):
    a = bpy.data.armatures.new(nom)
    r = bpy.data.objects.new(nom, a)
    bpy.context.collection.objects.link(r)
    bpy.context.view_layer.objects.active = r
    bpy.ops.object.mode_set(mode="EDIT")
    for n, p, h, t in OS:
        b = a.edit_bones.new(n)
        b.head = h
        b.tail = t
        if p:
            b.parent = a.edit_bones[p]
    # repère identique partout : l'axe X de chaque os regarde vers la gauche du personnage autant que possible
    for b in a.edit_bones:
        d = (b.tail - b.head).normalized()
        x = Vector((1, 0, 0))
        z = x.cross(d)
        if z.length < 0.2:
            z = Vector((0, -1, 0))
        b.align_roll(z)
    bpy.ops.object.mode_set(mode="OBJECT")
    for o in objets:
        o.parent = r
        m = o.modifiers.new("Squelette", "ARMATURE")
        m.object = r
    return r
