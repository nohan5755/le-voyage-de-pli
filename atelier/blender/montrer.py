import bpy


def f():
    for w in bpy.context.window_manager.windows:
        for a in w.screen.areas:
            if a.type == "VIEW_3D":
                s = a.spaces.active
                s.shading.type = "MATERIAL"
                s.shading.use_scene_lights = True
                s.shading.use_scene_world = True
                s.overlay.show_floor = False
                s.region_3d.view_perspective = "CAMERA"
                for o in bpy.data.objects:
                    if o.type == "ARMATURE":
                        o.hide_set(True)
                a.tag_redraw()


bpy.app.timers.register(f, first_interval=1.5)
