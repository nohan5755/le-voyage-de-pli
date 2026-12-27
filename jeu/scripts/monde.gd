class_name Monde extends Terrain
## Construit l'archipel : terrain, végétation, bâtiments, ciel, nuages, eau, cycle du jour
## les colonnes d'air d'Édredon : [pied, rayon, hauteur, un évent de pierre au sol ?]
const COURANTS := [
	[Vector3(-50.5, -0.5, -27.5), 3.2, 13.5, false],
	[Vector3(-30, 0.95, -80.0), 2.4, 12.0, true],
	[Vector3(103.0, 0.0, 7.0), 2.2, 11.0, false]
]
var decor: Node3D
var ailes: Array[Node3D] = []
var decor2: Node3D
var decor3: Node3D
var decor5: Node3D
var decor6: Node3D
var decor7: Node3D
var betes: Node3D
var _barque: MeshInstance3D
var env: Environment
var soleil: DirectionalLight3D
var mat_ciel: ShaderMaterial
var heure := 0.18
var vitesse_jour := 1.0
var nuit := 0.0
var eau_lagon: MeshInstance3D
var moulin_marche := 0.12
var battants: Array[Node3D] = []
var tete: TeteIle
var paupiere: Node3D
var oeil: Node3D
var lentille: MeshInstance3D
var champignons: Array = []
var dedans := false
var _v_ailes := 0.0
var temple: Node3D
var temple2: Node3D
var avance := 0.0
var derive := 0.0
var couvert := 0.0  ## la météo : ciel gris, brume, arc-en-ciel, de 0 à 1
var brume := 0.0
var arc := 0.0
var _iles_loin: Array[Node3D] = []
var _m_nuage: ShaderMaterial


static func charger_plan() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://modeles/plan.json"))


func _init() -> void:
	plan = charger_plan()
	bruit = load("res://textures/bruit.png")
	decor = (load("res://modeles/decor.glb") as PackedScene).instantiate()
	decor2 = (load("res://modeles/decor2.glb") as PackedScene).instantiate()
	decor3 = (load("res://modeles/decor3.glb") as PackedScene).instantiate()
	temple = (load("res://modeles/temple.glb") as PackedScene).instantiate()
	temple2 = (load("res://modeles/temple2.glb") as PackedScene).instantiate()
	decor5 = (load("res://modeles/decor5.glb") as PackedScene).instantiate()
	decor6 = (load("res://modeles/decor6.glb") as PackedScene).instantiate()
	decor7 = (load("res://modeles/decor7.glb") as PackedScene).instantiate()
	mots = (load("res://modeles/panneaux.glb") as PackedScene).instantiate()
	betes = (load("res://modeles/mouton.glb") as PackedScene).instantiate()
	mat_decor = _mat("decor")
	for d in [mots, betes, decor, decor2, decor3, decor5, decor6, decor7, temple, temple2]:
		for m: MeshInstance3D in d.find_children("*", "MeshInstance3D", true, false):
			mailles[String(m.name)] = m.mesh
		for f: Node3D in d.find_children("*_feu*", "Node3D", true, false):
			feux.get_or_add(String(f.name).get_slice("_feu", 0), []).append(f.position)


var mots: Node3D  ## les panneaux dans les autres langues (panneaux.py)


func ecriteaux(poteaux: Array, debut: int) -> void:
	## les poteaux indicateurs parlent la langue du jeu
	var l := "" if Langue.code == "fr" else "_" + Langue.code
	for i in poteaux.size():
		poteaux[i].mesh = mailles["Panneau%d%s" % [debut + i, l]]


func enseignes() -> void:
	## la poste et la mairie ont leur mot gravé en français ; une planchette traduite vient se poser devant
	for q in [["Relais", "EnseignePoste"], ["Mairie", "EnseigneMairie"]]:
		var m: MeshInstance3D = poses[q[0]][0]
		var e := m.get_node_or_null("Mot") as MeshInstance3D
		if not e:
			e = MeshInstance3D.new()
			e.name = "Mot"
			e.material_override = mat_decor
			e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			e.visibility_range_end = 120.0
			m.add_child(e)
		e.visible = Langue.code != "fr"
		if e.visible:
			e.mesh = mailles["%s_%s" % [q[1], Langue.code]]


func cacher(b: bool) -> void:
	## pendant la visite du temple, l'île n'est plus dessinée
	dedans = b
	for n in get_children():
		if n is GeometryInstance3D or (n is Node3D and not n is Light3D and not n is WorldEnvironment):
			n.visible = not b


func _exit_tree() -> void:
	decor.queue_free()
	decor2.queue_free()
	decor3.queue_free()
	decor5.queue_free()
	decor6.queue_free()
	decor7.queue_free()
	betes.queue_free()
	mots.queue_free()
	temple.queue_free()
	temple2.queue_free()


func _ready() -> void:
	_ciel()
	_sol()
	_herbe("res://modeles/herbe.bin", [Color("fff3e0"), Color("ffcf4a"), Color("ff86ab")])
	_objets()
	_nuages()
	_eau()
	_bord_de_l_eau()
	var v := Vie.new(self)
	add_child(v)
	v.papillons(110, ["ffffff", "ffd34d", "7fd4ff", "ff9fbe", "ffb45a"])
	v.lucioles(["Buisson", "Roseau0", "Roseau1", "Cerisier"], 130)
	v.fumees()
	v.mouettes([[Vector3(82, 17, 12), 19.0, 4], [Vector3(plan.Phare[0][0], plan.Phare[0][1] + 22.0, plan.Phare[0][2]), 12.0, 4]])
	v.canards(
		[
			Vector2(17.4, -3.4),
			Vector2(20.4, -6.2),
			Vector2(24.2, -5.0),
			Vector2(26.6, -2.6),
			Vector2(23.4, -0.2),
			Vector2(19.4, 0.4)
		],
		plan.Eau[1]
	)
	v.feu(Vector3(plan.Foyer[0][0], plan.Foyer[0][1] + 0.05, plan.Foyer[0][2]))
	v.traits_de_vent(3)


func _ciel() -> void:
	var w := WorldEnvironment.new()
	var e := Environment.new()
	w.environment = e
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	mat_ciel = _mat("ciel")
	e.sky.sky_material = mat_ciel
	e.sky.process_mode = Sky.PROCESS_MODE_REALTIME
	e.sky.radiance_size = Sky.RADIANCE_SIZE_256
	env = e
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("b4bdf5")
	e.ambient_light_energy = 0.72
	e.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	e.glow_enabled = true
	e.glow_intensity = 0.45
	e.glow_bloom = 0.04
	e.glow_hdr_threshold = 1.0
	e.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	e.fog_enabled = true
	e.fog_mode = Environment.FOG_MODE_DEPTH
	e.fog_light_color = Color("a9dcf5")
	e.fog_depth_begin = 45.0
	e.fog_depth_end = 900.0
	e.fog_density = 0.85
	e.fog_depth_curve = 0.9
	e.fog_sky_affect = 0.0
	e.fog_sun_scatter = 0.08
	e.ssao_enabled = true
	e.ssao_radius = 0.7
	e.ssao_intensity = 1.1
	e.ssao_light_affect = 0.12
	e.adjustment_enabled = true
	e.adjustment_saturation = 1.08
	e.adjustment_contrast = 1.03
	add_child(w)
	var l := DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-44, -38, 0)
	l.light_color = Color("fff0d0")
	l.light_energy = 0.92
	l.shadow_enabled = true
	l.directional_shadow_max_distance = 72.0
	l.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	l.shadow_blur = 1.3
	l.shadow_bias = 0.04
	l.shadow_normal_bias = 1.6
	l.directional_shadow_split_1 = 0.22
	l.directional_shadow_blend_splits = true
	l.name = "Soleil"
	add_child(l)
	soleil = l


func _sol() -> void:
	var s: Node3D = (load("res://modeles/ile.glb") as PackedScene).instantiate()
	add_child(s)
	var m := _mat_sol("sols1")
	for x: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
		x.material_override = m
		Fabrique.corps(x, x.mesh.create_trimesh_shape(), 1)


func _objets() -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 11
	var tex := load("res://textures/feuille.png")
	var arbres := _modeles_arbres(g)
	var P := {"feuille": tex, "lisere": 0.0, "bascule": 0.35}
	var verts := [_mat("feuillage", P), _mat("feuillage", P.merged({"clair": Color("c3dc3e"), "fonce": Color("3f9b46")}))]
	var rose := _mat("feuillage", P.merged({"clair": Color("ffc9d9"), "fonce": Color("e8678f")}))
	var sapin := _mat("feuillage", P.merged({"clair": Color("74d190"), "fonce": Color("1d7f63")}))
	var cyl := Fabrique.cylindre(0.3, 3.4)
	for nom in ["Arbre", "Cerisier", "Sapin"]:
		var lots := {}
		var i := 0
		for v in plan[nom]:
			var q := (3 + i % 2) if nom == "Sapin" else i % 3
			var c := i % 2 if nom == "Arbre" else 0
			var T := Transform3D(Basis(Vector3.UP, deg_to_rad(v[3])).scaled(Vector3.ONE * v[4]), Vector3(v[0], v[1], v[2]))
			lots.get_or_add(Vector2i(q, c), []).append(T)
			Fabrique.corps(self, cyl, 2, Vector3(v[0], v[1] + 1.6, v[2]))
			i += 1
		for l: Vector2i in lots:
			_semer(arbres[l.x][0], mat_decor, lots[l], true, 190.0, 0.0, 36.0)
			_semer(
				arbres[l.x][1],
				rose if nom == "Cerisier" else (sapin if nom == "Sapin" else verts[l.y]),
				lots[l],
				true,
				0.0,
				0.0,
				36.0
			)
	var bu := []
	for i in 3:
		var bl := []
		for k in 4:
			bl.append(
				[Vector3(cos(k * 1.7 + i) * 0.42, 0.28 + 0.1 * (k % 2), sin(k * 1.7 + i) * 0.42), g.randf_range(0.36, 0.52)]
			)
		bu.append(feuillage(bl, g, 60.0))
	var lb := {}
	var j := 0
	for v in plan.Buisson:
		lb.get_or_add(Vector2i(j % 3, j % 2), []).append(
			Transform3D(Basis.from_scale(Vector3.ONE * v[4]), Vector3(v[0], v[1], v[2]))
		)
		j += 1
	for l: Vector2i in lb:
		_semer(bu[l.x], verts[l.y], lb[l], true, 130.0, 0.0, 36.0)
	for n in [
		"Relais",
		"Maison",
		"Maison2",
		"Mairie",
		"Cabane",
		"Terrier",
		"Moulin",
		"Lampe",
		"Barriere",
		"Boite",
		"Panneau",
		"Champignon",
		"Palmier",
		"Banc",
		"Etal",
		"Barque",
		"Jetee",
		"Foyer",
		"Rondin",
		"Event",
		"Pont",
		"Colonne",
		"ColonneC",
		"Arche",
		"Porte",
		"Phare",
		"Maison3",
		"Maison4",
		"Maison5",
		"Boulangerie",
		"Etable",
		"Grange",
		"Cabanon",
		"Kiosque",
		"Puits",
		"Foin",
		"Linge",
		"Fanions",
		"Potager",
		"MaisonPli",
		"PasPli"
	]:
		for i: int in plan[n].size():
			var v: Array = plan[n][i]
			var m := piece(
				n,
				Vector3(
					v[0],
					(
						v[1]
						+ (
							0.12
							if (
								n
								in [
									"Relais",
									"Maison",
									"Maison2",
									"Mairie",
									"Maison3",
									"Maison4",
									"Maison5",
									"Boulangerie",
									"Etable",
									"Grange",
									"Cabanon",
									"MaisonPli"
								]
							)
							else 0.0
						)
					),
					v[2]
				),
				v[3],
				v[4],
				"maille" if n not in ["Linge", "Fanions", "Potager", "Event"] else "",
				"Panneau%d" % i if n == "Panneau" else ""
			)
			if n in ["Lampe", "Barriere", "Boite", "Panneau", "Banc", "Etal", "Linge", "Fanions", "Potager", "Foin", "Puits"]:
				m.visibility_range_end = 120.0
			match n:
				"Moulin":
					ailes.append(piece("Ailes", m.position + m.basis * Vector3(2.15, 5.05, 0), v[3]))
				"Champignon":
					champignons.append(m)
				"Barque":
					_barque = m
				"Porte":
					for b in ["BattantG", "BattantD"]:
						var x := Node3D.new()
						add_child(x)
						x.position = m.position + m.basis * Vector3(0, 0, 2.0 if b == "BattantG" else -2.0) * (-1.0)
						x.rotation.y = m.rotation.y
						var y := piece(b, Vector3.ZERO)
						y.reparent(x, false)
						y.position = Vector3(0, 0, 2.0 if b == "BattantG" else -2.0)
						Fabrique.corps(y, dure(b), 1)
						battants.append(x)
				"Phare":
					lentille = piece("Lentille", m.position + Vector3(0, 27.4, 0))
					lentille.material_override = _mat("lentille")
	for n in ["Rocher0", "Rocher1", "Rocher2", "Caisse", "Tonneau", "Coquille", "Etoile"]:
		for v in plan[n]:
			var m := piece(n, Vector3(v[0], v[1], v[2]), v[3], v[4], "convexe" if n not in ["Coquille", "Etoile"] else "")
			m.visibility_range_end = 120.0
	for v in plan.Mouton:
		var m := Mouton.new()
		m.mailles = mailles
		m.mat = mat_decor
		m.position = Vector3(v[0], v[1], v[2])
		m.scale = Vector3.ONE * v[4]
		m.rayon = 3.8
		add_child(m)
	# la tête de l'île, qui dort à l'ouest
	var t: Array = plan.Tete[0]
	tete = TeteIle.new(
		self,
		"Tete",
		"TetePaupiere",
		Vector3(9.2, 5.2, 4.0),
		[Vector3(16, -4, -26), Vector3(-1, 0, 1), Vector2(3, 18)],
		{"lisere": 0.10, "bascule": 0.12}
	)
	tete.position = Vector3(t[0], t[1], t[2])
	add_child(tete)
	oeil = tete.oeil
	paupiere = tete.paupiere
	# au loin : d'autres îles
	# les deux îles d'un seul tenant
	var gr: Array[Mesh] = []
	for n in ["Grand1_0", "Grand2_0"]:
		var x := find_child(n, true, false) as MeshInstance3D
		if x:
			gr.append(x.mesh)
	var ms := _mat_sol()
	var loin := {}
	for v in [
		[Vector3(-190, -14, -300), 4.2, 200.0],
		[Vector3(300, 4, -200), 3.4, 110.0],
		[Vector3(-330, 26, 90), 3.0, 300.0],
		[Vector3(210, -20, 260), 4.0, 20.0],
		[Vector3(20, 30, -420), 4.6, 70.0]
	]:
		if gr.is_empty():
			break
		var c: Vector3 = [Vector3(OSC[0], OSC[1], OSC[2]), Vector3(91, 12.5, -107)][loin.size() % 2]
		var B := Basis(Vector3.UP, deg_to_rad(v[2])).scaled(Vector3.ONE * v[1])
		var m := Fabrique.poser(self, gr[loin.size() % 2], ms)
		m.transform = Transform3D(B, v[0] - B * c)
		_iles_loin.append(m)
		loin[v[0]] = 1
		for i in 16:
			var a := g.randf() * TAU
			var r: float = g.randf_range(2.0, 9.5) * v[1]
			var x := Fabrique.poser(self, arbres[i % 3][1], verts[i % 2], v[0] + Vector3(cos(a) * r, -1.5, sin(a) * r))
			x.scale = Vector3.ONE * 0.8 * v[1]
			_iles_loin.append(x)
	for n in _iles_loin:
		n.set_meta("x", n.position.x)


const OSC := [124.0, 11.0, 50.0]


func _nuages() -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 21
	var m := _mat("nuage")
	_m_nuage = m
	var l := [[], [], [], []]
	for i in 260:
		var a := g.randf() * TAU
		var r := 105.0 + 430.0 * pow(g.randf(), 0.8)
		var e := g.randf_range(16.0, 34.0) * (0.75 + r / 420.0)
		l[i % 4].append(
			Transform3D(
				Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3(e, e * g.randf_range(0.55, 0.85), e)),
				Vector3(cos(a) * r, -48.0 + g.randf_range(-5, 5), sin(a) * r)
			)
		)
	for i in 26:
		var a := g.randf() * TAU
		var r := g.randf_range(190.0, 460.0)
		var e := g.randf_range(13.0, 30.0)
		l[i % 4].append(
			Transform3D(
				Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3(e, e * 0.6, e)),
				Vector3(cos(a) * r, g.randf_range(28.0, 110.0), sin(a) * r)
			)
		)
	for i in 4:
		Fabrique.semis(self, mailles["Nuage%d" % i], m, l[i]).extra_cull_margin = 2000.0
	mer = StandardMaterial3D.new()
	mer.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mer.albedo_color = Color("cfe8f8")
	Fabrique.poser(self, Fabrique.nappe(Vector2(3000, 3000)), mer, Vector3(0, -52, 0))


var mer: StandardMaterial3D


func _eau() -> void:
	_plan_eau(plan.Eau[1], _mat("eau", {"ruisseau": 1.0}))
	eau_lagon = _nappe(Vector2.ONE, Vector3(0, NIVEAU, 0), _mat("eau", {"large": 1.0}))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var N: Array = plan.Nappe
	for i in N.size():
		for q in [[plan.Lagon[0], plan.Lagon[1]], N[(i + 1) % N.size()], N[i]]:
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(q[0], 0, q[1]))
	eau_lagon.mesh = st.commit()
	_cascade(Vector3(plan.Chute[0] - 0.8, NIVEAU + 0.02, plan.Chute[1]), 30.0, 3.0, 6.0)


const NIVEAU := -1.12


# la respiration de l'île, une toutes les six secondes
func souffle() -> float:
	return sin(Time.get_ticks_msec() * 0.00105)


func ranger_iles() -> void:
	## Flanelle est amarrée : l'archipel ne dérive plus, les îles du lointain reprennent leur place d'origine, loin du pont
	derive = 0.0
	for n in _iles_loin:
		n.position.x = n.get_meta("x")
		n.visible = true


func cacher_iles_sud() -> void:
	## pendant la traversée, aucune île du lointain ne passe là où Flanelle accoste
	for n in _iles_loin:
		if n.position.z > 40.0:
			n.visible = false


func _process(d: float) -> void:
	if dedans:
		heure = fposmod(heure + d * vitesse_jour / DUREE, 1.0)
		return
	if derive > 0.0:
		avance += derive * d
		_m_nuage.set_shader_parameter("avance", avance)
		for n in _iles_loin:
			n.position.x += derive * d
			if n.position.x > 620.0:
				n.position.x -= 1240.0
	_v_ailes += d * moulin_marche * 4.6
	for a in ailes:
		a.basis = Basis(Vector3.UP, deg_to_rad(plan.Moulin[0][3])) * Basis(Vector3.RIGHT, _v_ailes)
	eau_lagon.position.y = NIVEAU + 0.16 * souffle()
	# la barque flotte : elle monte avec la respiration de l'île et roule un peu
	var tb := Time.get_ticks_msec() * 0.001
	_barque.position.y = eau_lagon.position.y + 0.02 * sin(tb * 1.25)
	_barque.rotation.x = 0.035 * sin(tb * 0.9)
	_barque.rotation.z = 0.022 * sin(tb * 1.15 + 1.0)
	heure = fposmod(heure + d * vitesse_jour / DUREE, 1.0)
	_lum = heure if _lum < 0.0 else fposmod(_lum + wrapf(heure - _lum, -0.5, 0.5) * (1.0 - exp(-3.5 * d)), 1.0)
	_lumiere(_lum)


var _lum := -1.0  # l'heure de l'éclairage : elle rejoint celle du jeu par le plus court chemin, sans jamais sauter


func eclairer_net() -> void:
	_lum = -1.0


const DUREE := 720.0  # secondes : dix minutes de jour, deux de nuit


func est_nuit() -> bool:
	return nuit > 0.5


func _lumiere(heure: float) -> void:
	## heure 0 : lever du soleil ; 0.83 : coucher ; la nuit est courte, bleue et claire
	var c := smoothstep(0.80, 0.86, heure) * (1.0 - smoothstep(0.940, 1.0, heure))
	nuit = c
	var bas := maxf(maxf(1.0 - smoothstep(0.0, 0.10, heure), smoothstep(0.70, 0.80, heure)) * (1.0 - c), 0.0)
	RenderingServer.global_shader_parameter_set("nuit", c if not dedans else 0.0)
	RenderingServer.global_shader_parameter_set("dore", bas)
	mat_ciel.set_shader_parameter("nuit", c)
	mat_ciel.set_shader_parameter("dore", bas)
	if dedans:
		return
	allumer(maxf(c, bas * 0.55))
	var h := clampf(heure / 0.83, 0.0, 1.0) if heure < 0.90 else 0.0  # au cœur de la nuit la lune éclaire seule : le soleil en profite pour repasser à l'est
	var el := lerpf(24.0, 50.0, sin(h * PI))
	var az := lerpf(28.0, -104.0, h)
	soleil.rotation_degrees = Vector3(-lerpf(el, 42.0, c), lerpf(az, -38.0, c), 0)
	soleil.light_color = Color("fff0d0").lerp(Color("ffb877"), bas * 0.75).lerp(Color("9db8ff"), c)
	soleil.light_energy = lerpf(0.92, 0.50, c)
	env.ambient_light_color = Color("b4bdf5").lerp(Color("d8b2e0"), bas * 0.6).lerp(Color("6f86e8"), c)
	env.ambient_light_energy = lerpf(0.72, 0.62, c)
	env.fog_light_color = Color("a9dcf5").lerp(Color("ffc9a8"), bas * 0.8).lerp(Color("31508f"), c)
	mer.albedo_color = Color("cfe8f8").lerp(Color("f3b596"), bas * 0.8).lerp(Color("4a68a8"), c)
	_temps_qu_il_fait(c, az)


func _temps_qu_il_fait(c: float, az: float) -> void:
	mat_ciel.set_shader_parameter("couvert", couvert)
	mat_ciel.set_shader_parameter("brume", brume)
	mat_ciel.set_shader_parameter("arc", arc)
	_m_nuage.set_shader_parameter("couvert", couvert)
	if arc > 0.0:  # il se lève en face du soleil
		var a := deg_to_rad(az)
		mat_ciel.set_shader_parameter("arc_dir", Vector3(-sin(a), -0.10, -cos(a)))
	if couvert > 0.0:
		soleil.light_energy *= 1.0 - 0.50 * couvert
		soleil.light_color = soleil.light_color.lerp(Color("d6e2ff"), couvert * 0.7)
		env.ambient_light_color = env.ambient_light_color.lerp(Color("a9bfe6"), couvert * 0.7)
		env.ambient_light_energy += 0.10 * couvert
	var gris := Color("b9cbe0").lerp(Color("31508f"), c)
	env.fog_light_color = env.fog_light_color.lerp(gris, couvert * 0.8).lerp(
		Color("eef0f2").lerp(Color("4a68a8"), c), brume * 0.9
	)
	mer.albedo_color = mer.albedo_color.lerp(gris, couvert * 0.7)
	env.fog_depth_begin = lerpf(lerpf(45.0, 20.0, couvert), 4.0, brume)
	env.fog_depth_end = lerpf(lerpf(900.0, 420.0, couvert), 58.0, brume)
	env.fog_depth_curve = lerpf(0.9, 0.7, brume)
