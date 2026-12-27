extends Node3D


## Contrôle visuel des modèles : galerie=Nom,Nom ; fichier=decor5 ; plongee=0.6 pour voir de haut, angles=50,120 ; ou titre=1.0,2.5 : le titre à ces secondes
func _ready() -> void:
	if Jeu.arg("logo") != "":
		await _logo(Jeu.arg("logo"))
		get_tree().quit()
		return
	if Jeu.arg("titre") != "":
		_titre(Jeu.arg("titre").split_floats(","))
		return
	if Jeu.arg("bandeaux") != "":
		_bandeaux(Jeu.arg("bandeaux").split("|"))
		return
	Fabrique.studio(self, Color("b4bdf5"), 0.72, Color("fff0d0"), 0.92, 40)
	var c := Camera3D.new()
	c.fov = 26
	add_child(c)
	var k := 0
	var src: Node3D = (load("res://modeles/%s.glb" % Jeu.arg("fichier", "persos")) as PackedScene).instantiate()
	for nom in Jeu.arg("galerie").split(","):
		var m: Node3D = src.find_child(nom, true, false).duplicate()
		add_child(m)
		m.position = Vector3(0, 0.6 if nom == "Chauve" else 0.0, 0)
		Palette.habiller(m) if Jeu.arg("fichier") in ["", "persos", "persos2"] else null
		if m is MeshInstance3D and Jeu.arg("fichier").begins_with("decor"):
			m.lod_bias = 6.0
			m.material_override = Fabrique.nuance("decor", {"bruit": load("res://textures/bruit.png")})
		var b := AABB()
		for x: MeshInstance3D in ([m] if m is MeshInstance3D else []) + m.find_children("*", "MeshInstance3D", true, false):
			var a := x.global_transform * x.get_aabb()
			b = a if b.size == Vector3.ZERO else b.merge(a)
		var o := b.get_center()
		var r := maxf(b.size.y, maxf(b.size.x, b.size.z) * 0.8) * 2.75
		var angles: Array = Array(Jeu.arg("angles", "120,50").split_floats(","))
		for v: float in [15.0, 60.0, 200.0] if Jeu.arg("fichier") in ["", "persos", "persos2"] else angles:
			c.position = o + Vector3(sin(deg_to_rad(v)), float(Jeu.arg("plongee", "0.16")), cos(deg_to_rad(v))).normalized() * r
			c.look_at(o)
			for i in 4:
				await get_tree().process_frame
			await Fabrique.photo(self, Jeu.arg("dossier", "res://../captures") + "/g_%03d.png" % k)
			k += 1
		m.free()
	src.free()
	get_tree().quit()


func _bandeaux(L: PackedStringArray) -> void:
	## bandeaux="lagon:Plane|corail:Cours" : ces mots écrits sur une bande du menu, fond transparent, pour la bande-annonce et le site
	get_viewport().transparent_bg = true
	var c := Control.new()
	c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(c)
	var tx: Texture2D = load("res://interface/rubans.png")
	var e := float(Jeu.arg("taille", "1.7"))
	var q := {"ton": "", "mot": "", "l": 0.0}
	c.draw.connect(
		func():
			var m := Transform2D(-0.03, Vector2(e, e), 0.0, Vector2(60, 130))
			if q.ton == "":
				return
			Papier.bande(c, tx, q.ton, m, q.l, false)
			Papier.ecrire(
				c,
				q.mot,
				m * Transform2D(0.0, Vector2((q.l - Papier.large(q.mot, 27.0)) * 0.5, 13.5)),
				27.0,
				"encre" if q.ton == "papier" else "clair"
			)
	)
	for k in L.size():
		q.ton = L[k].get_slice(":", 0)
		q.mot = L[k].get_slice(":", 1).to_upper()
		q.l = Papier.ajuster(maxf(Papier.large(q.mot, 27.0) + 84.0, 220.0))
		c.queue_redraw()
		for i in 3:
			await get_tree().process_frame
		await Fabrique.photo(self, Jeu.arg("dossier", "res://../captures") + "/b_%02d.png" % k)
	get_tree().quit()


func _logo(fichier: String) -> void:
	## logo=/chemin/logo.png langue=en : le titre fini, renard compris, sur fond transparent, pour le site
	var vp := SubViewport.new()
	vp.transparent_bg = true
	vp.msaa_2d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var L := Enseigne.new(Enseigne.image())
	L.size = L.format() * 2.5
	vp.size = Vector2i(L.size * 1.25)
	L.position = L.size * 0.08
	vp.add_child(L)
	await get_tree().create_timer(6.0).timeout
	for k in 200:  # les yeux ouverts, et pas en plein geste
		await get_tree().process_frame
		if not L._r.ferme and L._signe <= 0.0:
			break
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(fichier)


func _titre(temps: PackedFloat64Array) -> void:
	RenderingServer.set_default_clear_color(Color("6db8ea"))
	get_viewport().transparent_bg = Jeu.arg("fond") == "0"
	var L := Enseigne.new(load("res://interface/titre.png"))
	L.size = Vector2(1080, 1080.0 * L.J.taille[1] / L.J.taille[0])
	L.position = Vector2(40, 30)
	add_child(L)
	var k := 0
	# mesure=1 : pas de photo, seulement le temps passé à dessiner le titre, le renard et sa queue
	var mesure := Jeu.arg("mesure") != ""
	for t in temps:
		var n := 0
		L.cout = 0
		while L._t < t:
			await get_tree().process_frame
			n += 1
		if mesure:
			print("TITRE à ", t, " s : ", snappedf(L.cout / maxf(n, 1.0) / 1000.0, 0.01), " ms par image, ", n, " images")
			continue
		await Fabrique.photo(self, Jeu.arg("dossier", "res://../captures") + "/g_%03d.png" % k)
		k += 1
	get_tree().quit()
