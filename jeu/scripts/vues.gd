extends Node3D


## Vues fixes du monde. Arguments : vue=x/y/z/cap/tangage,... heure=0.3 ; à trois nombres, x/z/largeur : vue de dessus, sans brume
func _ready() -> void:
	var m := Monde.new()
	add_child(m)
	m.vitesse_jour = 0.0
	m.heure = float(Jeu.arg("heure", "0.3"))
	add_child(Effets.new(m.mailles.Plume))
	var fl := Flanelle.new(m)
	add_child(fl)
	fl.montrer(Jeu.arg("flanelle", "1") == "1")
	m.ecriteaux(m.poses.Panneau, 0)  # langue=en : les panneaux traduits
	m.ecriteaux(fl.poses.Panneau, 5)
	m.enseignes()
	for q: TeteIle in [m.tete, fl.tete]:  # tete=1 : éveillée, tournée vers le large ; tete=0 : éveillée, de notre côté
		if Jeu.arg("tete") != "":
			q.paupiere.rotation.z = 1.45
			q.poser_net(float(Jeu.arg("tete")))
	if Jeu.arg("echarpe") != "":
		fl.echarpe(1.0)
	if Jeu.arg("col") != "":
		fl.ouvrir_col(true)
	for q in Monde.COURANTS + fl.courants(Jeu.arg("course")):
		Colonne.du_monde(m, q)
	var c := Camera3D.new()
	c.fov = 62
	c.far = 1500
	add_child(c)
	c.make_current()
	var k := 0
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	for v in Jeu.arg("vue").split(","):
		var a := v.split_floats("/")
		var dessus := a.size() == 3
		c.projection = Camera3D.PROJECTION_ORTHOGONAL if dessus else Camera3D.PROJECTION_PERSPECTIVE
		m.env.fog_enabled = not dessus
		if dessus:
			c.size = a[2]
			c.position = Vector3(a[0], 60, a[1])
			c.rotation_degrees = Vector3(-90, 0, 0)
		else:
			c.position = Vector3(a[0], a[1], a[2])
			c.rotation_degrees = Vector3(a[4], a[3], 0)
		if a.size() > 5:
			m.heure = a[5]
			m.eclairer_net()
		for i in 14:
			await get_tree().process_frame
		await Fabrique.photo(self, "res://../captures/v_%02d.jpg" % k)
		print(
			"DESSINS ",
			k,
			" ",
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			" TRIANGLES ",
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			" GPU ms ",
			snappedf(RenderingServer.viewport_get_measured_render_time_gpu(vp), 0.1)
		)
		k += 1
		if Jeu.arg("cout") != "":
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			Engine.max_fps = 0
			# coût de chaque famille : on la cache et on remesure
			var fam := {"herbe": [], "feuillage pres": [], "feuillage loin": [], "decor": [], "sol": [], "nuage": []}
			for n: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
				var mt := n.material_override as ShaderMaterial
				var f := mt.shader.resource_path.get_file().get_basename() if mt and mt.shader else ""
				if f == "feuillage":
					f = "feuillage loin" if n.visibility_range_begin > 50.0 else "feuillage pres"
				if fam.has(f) and n.visible:
					fam[f].append(n)
			for f in ["rien"] + fam.keys() + ["ombres"]:
				for n in fam.get(f, []):
					n.visible = false
				if f == "ombres":
					m.soleil.shadow_enabled = false
				for i in 24:
					await get_tree().process_frame
				var t0 := Time.get_ticks_usec()
				for i in 40:
					await get_tree().process_frame
				var g := (Time.get_ticks_usec() - t0) / 40000.0
				print("DESSINS sans ", f, " ", snappedf(g, 0.1))
				for n in fam.get(f, []):
					n.visible = true
			m.soleil.shadow_enabled = true
	get_tree().quit()
