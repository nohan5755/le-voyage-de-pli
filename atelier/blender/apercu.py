"""matières d'aperçu et rendu de contrôle dans Blender (le jeu a ses propres shaders)"""

import bpy, math
from mathutils import Vector

h = lambda s: tuple(
    ((int(s[i : i + 2], 16) / 255 + 0.055) / 1.055) ** 2.4 if int(s[i : i + 2], 16) > 10 else int(s[i : i + 2], 16) / 3294
    for i in (0, 2, 4)
) + (1,)
PAL = dict(
    peau=("F07C2A", "FFF0DA", "4B2C36", "F6B9A0"),
    casquette=("157F93", "FFC53D", "23324F", "157F93"),
    cuir_sac=("A8612F", "8A4B26", "A8612F", "A8612F"),
)
UNI = dict(nez="2E1C28", or_="FFC53D", cape="157F93", cuir="7E4526", papier="FFF6E2", bouche="FFF0DA")


def matieres():
    for m in bpy.data.materials:
        m.use_nodes = True
        N = m.node_tree.nodes
        L = m.node_tree.links
        N.clear()
        o = N.new("ShaderNodeOutputMaterial")
        b = N.new("ShaderNodeBsdfPrincipled")
        b.inputs["Roughness"].default_value = 0.75
        L.new(b.outputs[0], o.inputs[0])
        n = m.name
        if n in PAL:
            a = N.new("ShaderNodeVertexColor")
            a.layer_name = "Col"
            s = N.new("ShaderNodeSeparateColor")
            L.new(a.outputs[0], s.inputs[0])
            prev = None
            for i in range(1, 4):
                r = N.new("ShaderNodeMath")
                r.operation = "GREATER_THAN"
                r.inputs[1].default_value = 0.5
                L.new(s.outputs[i - 1], r.inputs[0])
                x = N.new("ShaderNodeMix")
                x.data_type = "RGBA"
                L.new(r.outputs[0], x.inputs[0])
                if prev:
                    L.new(prev, x.inputs[6])
                else:
                    x.inputs[6].default_value = h(PAL[n][0])
                x.inputs[7].default_value = h(PAL[n][i])
                prev = x.outputs[2]
            L.new(prev, b.inputs[0])
        elif n.startswith("oeil"):
            t = N.new("ShaderNodeUVMap")
            v = N.new("ShaderNodeVectorMath")
            v.operation = "DISTANCE"
            v.inputs[1].default_value = (0.5, 0.5, 0)
            L.new(t.outputs[0], v.inputs[0])
            c = N.new("ShaderNodeValToRGB")
            c.color_ramp.interpolation = "CONSTANT"
            c.color_ramp.elements[0].color = h("2A1626")
            c.color_ramp.elements[1].position = 0.46
            c.color_ramp.elements[1].color = (0, 0, 0, 0)
            L.new(v.outputs["Value"], c.inputs[0])
            L.new(c.outputs[0], b.inputs[0])
            L.new(c.outputs[1], b.inputs["Alpha"])
            b.inputs["Roughness"].default_value = 0.15
        elif n == "bouche":
            b.inputs["Alpha"].default_value = 0
        else:
            b.inputs[0].default_value = h(UNI.get(n if n != "or" else "or_", "999999"))


def scene(res=(700, 800)):
    s = bpy.context.scene
    s.render.engine = (
        "BLENDER_EEVEE"
        if "BLENDER_EEVEE" in [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
        else "BLENDER_EEVEE_NEXT"
    )
    s.render.resolution_x, s.render.resolution_y = res
    s.view_settings.view_transform = "Standard"
    w = bpy.data.worlds.new("w")
    s.world = w
    w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.72, 0.9, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 0.7
    l = bpy.data.objects.new("Soleil", bpy.data.lights.new("Soleil", "SUN"))
    l.data.energy = 2.6
    l.rotation_euler = (math.radians(48), 0, math.radians(35))
    s.collection.objects.link(l)
    c = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
    c.data.lens = 70
    s.collection.objects.link(c)
    s.camera = c
    return c


def viser(c, az, el, d, z=0.62):
    a, e = math.radians(az), math.radians(el)
    p = Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e))) * d + Vector((0, 0, z))
    c.location = p
    c.rotation_euler = (Vector((0, 0, z)) - p).to_track_quat("-Z", "Y").to_euler()


def rendu(f):
    bpy.context.scene.render.filepath = f
    bpy.ops.render.render(write_still=True)
