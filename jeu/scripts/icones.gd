class_name Icones extends Node3D
var que_garde := Jeu.arg("que") != ""


## Rend les icônes et portraits de l'interface depuis les modèles du jeu, et la vue de dessus pour la carte
func _ready() -> void:
	if Jeu.arg("carte") != "":
		await _ciel(Jeu.arg("carte"))
		get_tree().quit()
		return
	var m := Monde.new()
	var vp := SubViewport.new()
	vp.size = Vector2i.ONE * int(Jeu.arg("cote", "192")) * 2
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var w := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("c9c6f2")
	e.ambient_light_energy = 0.85
	w.environment = e
	vp.add_child(w)
	var l := DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-38, 24, 0)
	l.light_color = Color("fff0d8")
	l.light_energy = 0.92
	l.shadow_enabled = que_garde
	vp.add_child(l)
	var c := Camera3D.new()
	c.fov = 20
	vp.add_child(c)
	var P := (load("res://modeles/persos.glb") as PackedScene).instantiate()
	add_child(P)
	P.add_child((load("res://modeles/persos2.glb") as PackedScene).instantiate())
	P.visible = false
	if Jeu.arg("que") == "objets":
		await _objets(m, vp, c)
		m.free()
		get_tree().quit()
		return
	if Jeu.arg("que") != "":
		await _garde_robe(vp, c, Jeu.arg("que"))
		m.free()
		get_tree().quit()
		return
	for q in [
		["Lettre", 25, 12, 0],
		["Timbre", 12, 5, 0],
		["Aile", 90, 5, 25],
		["Coquillage", 20, 40, 0],
		["Lunettes", 25, 20, 0],
		["Melodie", 20, 12, 0],
		["Colis", 30, 25, 0],
		["Galette", 20, 40, 0],
		["Nid", 20, 30, 0],
		["Braise", 0, 5, 0],
		["Coeur", 0, 5, 0],
		["Anneau", 20, 8, 0],
		["Champignon", 0, 12, 0],
		["Pelote", 0, 12, 0],
		["Cle", 20, 10, 0],
		["NoteLa", 10, 8, 0],
		["FeuilleL", 10, 8, 0]
	]:
		var o := MeshInstance3D.new()
		o.mesh = m.mailles[q[0]]
		o.material_override = m.mat_decor.duplicate()
		o.material_override.next_pass = Fabrique.nuance("contour", {"epais": 1.6})
		vp.add_child(o)
		o.rotation_degrees = Vector3(0, 0, q[3])
		var b := o.get_aabb()
		var r := b.size.length() * 0.5
		var ct2: Vector3 = o.basis * b.get_center()
		var y := deg_to_rad(q[1])
		var x := deg_to_rad(q[2])
		c.position = ct2 + Vector3(sin(y) * cos(x), sin(x), cos(y) * cos(x)) * r / tan(deg_to_rad(10)) * 0.98
		c.look_at(ct2)
		await _prendre(vp, "i_" + String(q[0]).to_lower())
		o.free()
	for q in [
		["Cachet", 1.22, 0.62],
		["Bernique", 0.92, 0.62],
		["Zephyrine", 1.24, 0.50],
		["Toufik", 1.08, 0.46],
		["Lichen", 1.0, 0.46],
		["Puce", 0.62, 0.44],
		["Oscar", 0.92, 0.50],
		["Aurore", 1.55, 0.44],
		["Grognon", 0.72, 0.72],
		["Ronfleur", 1.0, 1.15],
		["Chauve", 0.05, 0.62],
		["Cauchemar", 2.9, 2.0],
		["Pli", 0.86, 0.46],
		["Girolle", 1.05, 0.62],
		["Tricotin", 1.35, 0.66],
		["Ficelle", 0.98, 0.46],
		["Seraphin", 1.35, 0.62],
		["Marron", 0.82, 0.48],
		["Insomnie", 2.4, 1.9]
	]:
		var n: Node3D
		var pli: Pli
		if q[0] == "Pli":
			pli = Pli.new()
			n = pli
			vp.add_child(n)
		elif q[0] == "Cachet":
			n = m.decor.find_child("CachetP", true, false).duplicate()
			vp.add_child(n)
			n.position = Vector3.ZERO
			var v := Pnj.new()
			var j := Joueur.new()
			j.position = Vector3(0, 0, 4)
			vp.add_child(j)
			n.free()
			v.joueur = j
			vp.add_child(v)
			v.preparer("Cachet", m.decor.find_child("CachetP", true, false), j)
			v._cap = 0.0
			v._m.rotation.y = 0.0
			n = v
			j.visible = false
			j.process_mode = Node.PROCESS_MODE_DISABLED
		else:
			n = P.find_child(q[0], true, false).duplicate()
			vp.add_child(n)
			n.position = Vector3.ZERO
			var h := Palette.habiller(n)
			for y: ShaderMaterial in h.yeux:
				y.set_shader_parameter("iris", Color(Pnj.IRIS.get(q[0], "ffd34d")))
				y.set_shader_parameter("cils", 1.0 if q[0] in ["Zephyrine", "Puce", "Aurore", "Girolle"] else 0.0)
		var o := Vector3(0, q[1], 0)
		var a := deg_to_rad(14.0 if q[0] != "Aurore" else 38.0)
		c.position = o + Vector3(sin(a), 0.06, cos(a)) * (q[2] / tan(deg_to_rad(10)))
		c.look_at(o)
		await _prendre(vp, "p_" + String(q[0]).to_lower())
		n.free()
	m.free()
	get_tree().quit()


## tenues, capes et emotes de la garde-robe
func _garde_robe(vp: SubViewport, c: Camera3D, que: String) -> void:
	if que == "t":
		for q in GardeRobe.TENUES:
			await _pli(vp, c, q, "facteur", "repos", 0.0, Vector3(0, 0.98, 0), 0.40, 20.0, "t_" + q)
	if que == "c":
		for q in GardeRobe.CAPES:
			await _pli(vp, c, "facteur", q, "repos", 0.0, Vector3(0, 0.36, 0), 0.40, 196.0, "c_" + q)
	if que == "s":  # le site : Pli en grand, détouré
		await _pli(vp, c, "facteur", "facteur", "plane", 0.3, Vector3(0, 0.78, 0), 1.05, 28.0, "s_plane", "joie", "voile")
		await _pli(vp, c, "facteur", "facteur", "saluer", 0.9, Vector3(0, 0.62, 0), 0.74, 22.0, "s_salue", "joie")
		await _pli(vp, c, "facteur", "facteur", "course", 0.18, Vector3(0, 0.62, 0), 0.80, 62.0, "s_course", "joie")
		await _pli(vp, c, "nuit", "etoile", "sieste", 0.3, Vector3(0, 0.34, 0), 0.72, 70.0, "s_sieste", "dort")
	if que == "e":
		for q in GardeRobe.EMOTES:
			await _pli(
				vp,
				c,
				"facteur",
				"facteur",
				GardeRobe.EMOTES[q][1],
				{
					"coucou": 0.9,
					"youpi": 1.2,
					"groove": 0.75,
					"salto": 0.45,
					"reverence": 1.0,
					"toupie": 0.0,
					"cosaque": 0.22,
					"sieste": 0.3
				}[q],
				Vector3(0, 0.62 if q != "sieste" else 0.34, 0),
				0.72,
				24.0 if q != "sieste" else 70.0,
				"e_" + q,
				GardeRobe.EMOTES[q][2]
			)


func _pli(
	vp: SubViewport,
	c: Camera3D,
	t: String,
	k: String,
	a: String,
	s: float,
	o: Vector3,
	r: float,
	y: float,
	nom: String,
	hum := "normal",
	forme := "libre"
) -> void:
	var p := Pli.new()
	vp.add_child(p)
	p.vetir(t, k)
	p.cape.forme = forme
	p.jouer(a, 0.0)
	p.visage.humeur = hum
	var w := deg_to_rad(y)
	c.position = o + Vector3(sin(w), 0.10, cos(w)) * (r / tan(deg_to_rad(10)))
	c.look_at(o)
	for i in 16:
		await get_tree().process_frame
		p.anim.seek(s, true)
	await _prendre(vp, nom)
	p.free()


func _prendre(vp: SubViewport, nom: String) -> void:
	for i in 5:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var i := vp.get_texture().get_image()
	i.convert(Image.FORMAT_RGBA8)
	var t := int(Jeu.arg("cote", "192"))
	i.resize(t, t, Image.INTERPOLATE_LANCZOS)
	i.save_png("%s/%s.png" % [Jeu.arg("dossier", "res://interface/icones"), nom])


func _objets(m: Monde, vp: SubViewport, c: Camera3D) -> void:
	## liste=Moulin,Phare : ces pièces du décor, détourées, pour les timbres (atelier/scripts/timbres.py)
	for q in Jeu.arg("liste").split(","):
		var o := MeshInstance3D.new()
		o.mesh = m.mailles[q]
		o.lod_bias = 8.0
		o.material_override = m.mat_decor
		vp.add_child(o)
		var b := o.get_aabb()
		var ct := b.get_center()
		var plat := b.size.x < b.size.z * 0.5
		var y := deg_to_rad(68.0 if plat else 24.0)
		var r := maxf(b.size.y, Vector2(b.size.x, b.size.z).length() * 0.8) * 0.5
		c.far = 4000.0
		c.position = ct + Vector3(sin(y), 0.24, cos(y)).normalized() * r / tan(deg_to_rad(10)) * 1.12
		c.look_at(ct)
		await _prendre(vp, "m_" + q)
		o.free()


const CIEL := {"ciel1": [Vector3(14, 0, -26), 236.0], "ciel2": [Vector3(4, 0, 44), 296.0]}


## l'archipel vu du ciel, détouré, pour la carte du carnet ; Interface.sur_carte() fait la même projection
func _ciel(n: String) -> void:
	var m := Monde.new()
	add_child(m)
	m.vitesse_jour = 0.0
	if n == "ciel2":
		var f := Flanelle.new(m)
		add_child(f)
		f.montrer(true)
		f.ouvrir_col(true)
	m.heure = 0.36
	m.env.fog_enabled = false
	m.env.glow_enabled = false
	m.env.ssao_enabled = false
	m.env.background_mode = Environment.BG_CLEAR_COLOR
	RenderingServer.set_default_clear_color(Color(0, 0, 0, 0))
	get_viewport().transparent_bg = true
	m.soleil.directional_shadow_max_distance = 420.0
	m.soleil.shadow_bias = 0.3
	m.soleil.shadow_normal_bias = 3.0
	for x in m._iles_loin:
		x.visible = false
	for g: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		g.visibility_range_end = 0.0
		var mt := g.material_override as ShaderMaterial
		var s := mt.shader.resource_path.get_file().get_basename() if mt and mt.shader else ""
		if s in ["nuage", "trait_vent", "papillon", "luciole", "colonne", "ruban_air", "courant", "fumee"]:
			g.visible = false
		elif g is MeshInstance3D and (g as MeshInstance3D).get_aabb().size.x > 500.0:
			g.visible = false
	var c := Camera3D.new()
	c.projection = Camera3D.PROJECTION_ORTHOGONAL
	c.size = CIEL[n][1]
	c.near = 1.0
	c.far = 700.0
	add_child(c)
	c.rotation_degrees.x = -42.0
	c.position = CIEL[n][0] + c.basis.z * 260.0
	c.make_current()
	get_viewport().scaling_3d_scale = 1.0
	for i in 20:
		await get_tree().process_frame
	await Fabrique.photo(self, "res://../captures/%s.png" % n)
