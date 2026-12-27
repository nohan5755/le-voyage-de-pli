class_name Flanelle extends Terrain
## La deuxième île : elle arrive au sud quand Édredon l'appelle, et lui prend la patte. Tout est posé dans son repère, l'île entière peut donc glisser
signal moulinet_lance(i: int)
const PLACE := Vector3(0, 0, 160)
## les courses pour lesquelles chaque évent se lève ; vide : il souffle toujours. Même ordre que dans plan2.py
const VENTS := [["ficelle", "ronde"], [], [], ["ronde"], ["cretes"]]
const ROUX := [["ffb84a", "dc5a1e"], ["ffdf62", "e2901f"], ["ff7a4e", "a8222f"], ["ffc98a", "c43f5c"], ["eaa6e6", "8a3f9a"]]
var monde: Monde
var joueur: Joueur
var patte := Node3D.new()
var pales: Array = []
var elan := [0.0, 0.0, 0.0]
var lances := [false, false, false]
var tete: TeteIle
var oeil: MeshInstance3D
var paupiere: MeshInstance3D
var battants: Array[Node3D] = []
var champignons: Array = []
var ballons: Array = []
var cerfs: Array = []
var tas: Array = []
var mur: Node3D
var vent_leve := true
var calme := 0.0
var _t := 0.0
var _feuilles: CPUParticles3D
var presente := false
var tambours: Array = []
var _rafale := 0.0


func _init(m: Monde) -> void:
	monde = m
	bruit = m.bruit
	mat_decor = m.mat_decor
	mailles = m.mailles
	feux = m.feux
	plan = JSON.parse_string(FileAccess.get_file_as_string("res://modeles/plan2.json"))
	position = PLACE


func pt(k: String, i := 0) -> Vector3:
	var v: Array = plan[k][i]
	return position + Vector3(v[0], v[1], v[2])


func cap(k: String, i := 0) -> float:
	return deg_to_rad(plan[k][i][3])


func _ready() -> void:
	_sol()
	_herbe("res://modeles/herbe2.bin", [Color("f3c8ff"), Color("ffb23a"), Color("ff6f7a")])
	_herbe_pont()
	_arbres()
	_objets()
	_eau()
	_bord_de_l_eau()
	var v := Vie.new(self, 8)
	add_child(v)
	v.papillons(70, ["ffd34d", "ff8a4c", "ffffff", "c9a8ff", "ff9fbe"])
	v.lucioles(["Buisson", "Roseau0", "Roseau1", "Champi"], 130)
	v.fumees()
	v.canards(
		[
			Vector2(20.6, -8.6),
			Vector2(26.4, -7.0),
			Vector2(30.6, -4.4),
			Vector2(28.0, -2.2),
			Vector2(24.6, -3.6),
			Vector2(21.4, -5.6)
		],
		-0.42
	)
	_mur_de_vent()
	montrer(false)


func montrer(b: bool) -> void:
	## absente, elle ne se dessine pas et rien ne s'y cogne
	presente = b
	visible = b and not monde.dedans
	patte.visible = visible
	process_mode = Node.PROCESS_MODE_INHERIT if b else Node.PROCESS_MODE_DISABLED
	patte.process_mode = process_mode
	monde._m_nuage.set_shader_parameter("trou", 1.0 if b else 0.0)


func _sol() -> void:
	var s: Node3D = (load("res://modeles/ile2.glb") as PackedScene).instantiate()
	add_child(s)
	var m := _mat_sol("sols2")
	var mp := _mat_sol("sols_pont")
	patte.position = PLACE
	monde.add_child.call_deferred(patte)
	for x: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
		x.material_override = mp if x.name.begins_with("Pa") or x.name.begins_with("Poignee") else m
		Fabrique.corps(x, x.mesh.create_trimesh_shape(), 1)
		if x.name.begins_with("PatteE"):
			x.reparent(patte, false)
		if x.name.begins_with("Patte"):
			_separees.append(x)
		elif x.name.begins_with("Poignee"):
			_jointes.append(x)
	_unir(false)


## les pattes : deux pièces tant qu'elles se cherchent, un seul pont sans couture dès qu'elles se tiennent
var _separees: Array[MeshInstance3D] = []
var _jointes: Array[MeshInstance3D] = []
var unies := false
var _semis_pont: Array[Node] = []


func _herbe_pont() -> void:
	var n := get_child_count()
	_herbe("res://modeles/herbe_pont.bin", [Color("f3c8ff"), Color("ffb23a"), Color("ff86ab")], plan.FleursPont)
	_semis_pont.assign(get_children().slice(n))
	_unir(unies)


func _unir(b: bool) -> void:
	unies = b
	for x in _semis_pont:
		x.visible = b
	for x in _separees:
		x.visible = not b
		x.process_mode = Node.PROCESS_MODE_DISABLED if b else Node.PROCESS_MODE_INHERIT
	for x in _jointes:
		x.visible = b
		x.process_mode = Node.PROCESS_MODE_INHERIT if b else Node.PROCESS_MODE_DISABLED


func _arbres() -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 23
	var P := {"feuille": load("res://textures/feuille.png"), "lisere": 0.0, "bascule": 0.35}
	var pres := _modeles_arbres(g)
	g.seed = 23
	var loin := _modeles_arbres(g, 9.0, 1.75)
	var mats := []
	var cyl := Fabrique.cylindre(0.3, 3.4)
	for c in ROUX:
		mats.append(_mat("feuillage", P.merged({"clair": Color(c[0]), "fonce": Color(c[1])})))
	mats.append(_mat("feuillage", P.merged({"clair": Color("6cc9a0"), "fonce": Color("176a68")})))
	for nom in ["Erable", "Sapin"]:
		var lots := {}
		var i := 0
		for v in plan[nom]:
			# les couleurs vont par bosquets, avec quelques arbres à contre-courant
			var c := (
				5
				if nom == "Sapin"
				else (int(floor(v[0] / 17.0) + 3.0 * floor(v[2] / 19.0)) + 40 + (i % 3 if i % 4 == 0 else 0)) % 5
			)
			if c == 4 and i % 3 != 0:
				c = i % 4
			var q := (3 + i % 2) if nom == "Sapin" else i % 3
			lots.get_or_add(Vector2i(q, c), []).append(
				Transform3D(Basis(Vector3.UP, deg_to_rad(v[3])).scaled(Vector3.ONE * v[4]), Vector3(v[0], v[1], v[2]))
			)
			Fabrique.corps(self, cyl, 2, Vector3(v[0], v[1] + 1.6, v[2]))
			i += 1
		for l: Vector2i in lots:
			_semer(pres[l.x][0], mat_decor, lots[l], true, 150.0, 0.0, 36.0)
			_semer(pres[l.x][1], mats[l.y], lots[l], true, 85.0, 0.0, 30.0)
			_semer(loin[l.x][1], mats[l.y], lots[l], false, 0.0, 85.0, 30.0)
	var bu := []
	for i in 3:
		var bl := []
		for k in 4:
			bl.append(
				[Vector3(cos(k * 1.7 + i) * 0.42, 0.28 + 0.1 * (k % 2), sin(k * 1.7 + i) * 0.42), g.randf_range(0.36, 0.52)]
			)
		bu.append(feuillage(bl, g, 60.0))
	var magenta := [_mat("feuillage", P.merged({"clair": Color("ff8fc0"), "fonce": Color("b02a6a")})), mats[1], mats[5]]
	var lb := {}
	var j := 0
	for v in plan.Buisson:
		lb.get_or_add(Vector2i(j % 3, (j * 7 / 3) % 3), []).append(
			Transform3D(Basis.from_scale(Vector3.ONE * v[4]), Vector3(v[0], v[1], v[2]))
		)
		j += 1
	for l: Vector2i in lb:
		_semer(bu[l.x], magenta[l.y], lb[l], true, 110.0, 0.0, 36.0)


func _objets() -> void:
	for n in [
		"Citrouillette",
		"Gland",
		"Bolet",
		"Bergerie",
		"Cabanon",
		"CitrouilleG",
		"Orgues",
		"PorteO",
		"Pont",
		"Ponton",
		"Barque",
		"Moulinet",
		"Event",
		"Perchoir",
		"Rouet",
		"Epouvantail",
		"Brouette",
		"Tambour",
		"Lampion",
		"Guirlande",
		"Panneau",
		"Banc",
		"Boite",
		"Caisse",
		"Tonneau",
		"Foin",
		"Barriere",
		"Champignon",
		"Champi",
		"Rocher0",
		"Rocher1",
		"Rocher2",
		"Citrouille0",
		"Citrouille1",
		"Citrouille2"
	]:
		for i: int in plan[n].size():
			var v: Array = plan[n][i]
			var m := piece(
				"Champignon" if n == "Champi" else n,
				Vector3(v[0], v[1] + (0.12 if n in ["Citrouillette", "Gland", "Bolet", "Bergerie", "Cabanon"] else 0.0), v[2]),
				v[3],
				v[4],
				(
					""
					if n in ["Guirlande", "Champi"]
					else (
						"convexe"
						if (
							n.begins_with("Rocher")
							or n.begins_with("Citrouille") and n.length() == 11
							or n in ["Caisse", "Tonneau"]
						)
						else "maille"
					)
				),
				"Panneau%d" % (5 + i) if n == "Panneau" else ""
			)
			if (
				n
				not in [
					"Citrouillette",
					"Gland",
					"Bolet",
					"Bergerie",
					"Cabanon",
					"CitrouilleG",
					"Orgues",
					"PorteO",
					"Pont",
					"Moulinet"
				]
			):
				m.visibility_range_end = 110.0
			match n:
				"Moulinet":
					var a := Node3D.new()
					add_child(a)
					a.position = m.position + m.basis * Vector3(0.52, 6.45, 0)
					a.rotation.y = m.rotation.y
					var x := piece("MoulinetPales", Vector3.ZERO)
					x.reparent(a, false)
					x.position = Vector3.ZERO
					x.rotation = Vector3.ZERO
					pales.append(x)
					var k := pales.size() - 1
					m.add_to_group("souffle")
					m.set_meta("souffle", _souffle_moulinet.bind(k))
					m.set_meta("rayon", 2.5)
				"Champignon":
					champignons.append(m)
				"Tambour":
					tambours.append(m)
				"Barque":
					_barque = m
				"PorteO":
					for s: float in [1.0, -1.0]:
						var x := Node3D.new()
						add_child(x)
						x.transform = m.transform * Transform3D(Basis.IDENTITY, Vector3(-0.1, 0, 2.85 * s))
						var y := piece("BattantO", Vector3.ZERO)
						y.reparent(x, false)
						y.position = Vector3.ZERO
						y.rotation = Vector3.ZERO
						y.scale = Vector3(1, 1, s)
						Fabrique.corps(y, dure("BattantO"), 1)
						battants.append(x)
	for v in plan.Mouton:
		var m := Mouton.new()
		m.mailles = mailles
		m.mat = mat_decor
		m.position = Vector3(v[0], v[1], v[2])
		m.scale = Vector3.ONE * v[4]
		m.rayon = 3.6
		add_child(m)
	for v in plan.TasFeuilles:
		var m := piece("TasFeuilles", Vector3(v[0], v[1], v[2]), v[3], v[4])
		m.visibility_range_end = 90.0
		m.add_to_group("souffle")
		m.set_meta("souffle", func(u: Vector3, f: float): _eparpiller(m, u * 5.0 * f))
		tas.append(m)
	for v in plan.Ballon:
		var m := piece("Ballon", Vector3(v[0], v[1], v[2]), v[3], 1.6)
		ballons.append(m)
	for v in plan.CerfVolant:
		var m := piece("CerfVolant", Vector3(v[0], v[1], v[2]), v[3], v[4])
		cerfs.append(m)
	var T: Array = plan.Tete2[0]
	tete = TeteIle.new(
		self,
		"Tete2",
		"TetePaupiere2",
		Vector3(9.5, 6.2, 3.0),
		[Vector3(18, -4, -22), Vector3(-14, 0, 11), Vector2(3, 16)],
		{
			"lisere": 0.10,
			"bascule": 0.12,
			"peau": Color("c49abd"),
			"joint": Color("8f618c"),
			"ventre": Color("f5dfc8"),
			"mousse_a": Color("e8892c"),
			"mousse_b": Color("f4b43c"),
			"mousse_c": Color("c0502a"),
			"ombre": Color("5e3a66")
		}
	)
	tete.position = Vector3(T[0], T[1], T[2])
	add_child(tete)
	oeil = tete.oeil
	paupiere = tete.paupiere
	paupiere.rotation.z = 1.62
	_feuilles = CPUParticles3D.new()
	_feuilles.mesh = Fabrique.feuille(Vector2(0.21, 0.14))
	_feuilles.material_override = Effets._mat(Color.WHITE, true)
	var gr := Gradient.new()
	gr.colors = PackedColorArray([Color("ff9a3c"), Color("ffd45a"), Color("e8503a"), Color("d9708a")])
	gr.offsets = PackedFloat32Array([0, 0.35, 0.7, 1])
	_feuilles.color_initial_ramp = gr
	_feuilles.amount = 110
	_feuilles.lifetime = 9.0
	_feuilles.preprocess = 9.0
	_feuilles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_feuilles.emission_box_extents = Vector3(20, 5, 20)
	_feuilles.direction = Vector3(-1, -0.2, 0.3)
	_feuilles.spread = 35
	_feuilles.gravity = Vector3(-0.2, -0.22, 0.1)
	_feuilles.initial_velocity_min = 0.6
	_feuilles.initial_velocity_max = 1.9
	_feuilles.angular_velocity_max = 260
	_feuilles.angle_max = 360
	_feuilles.particle_flag_rotate_y = true
	add_child(_feuilles)


func _eau() -> void:
	var s: Array = plan.Saut
	var pied := Vector3(s[0], -0.42, s[2] - 2.3)
	_plan_eau(-0.42, _mat("eau", {"impact": Vector4(PLACE.x + pied.x, PLACE.z + pied.z, 2.3, 1.0)}))
	var e := Ecume.new(bruit, 2.2)
	add_child(e)
	e.position = pied
	e.rotation.y = PI
	_cascade(Vector3.ZERO, (s[1] + 0.66) / 0.911, 2.3, 2.6, true).transform = Transform3D(
		Basis(Vector3.UP, PI / 2), Vector3(s[0], s[1] + 0.12, s[2])
	)
	_cascade(Vector3(plan.Chute[0] - 0.8, -0.40, plan.Chute[1]), 32.0, 3.0, 3.4)


func _mur_de_vent() -> void:
	mur = Node3D.new()
	add_child(mur)
	mur.position = Vector3(plan.Col[0], 0, plan.Col[2] - 5.0)
	var mt := _mat("muraille")
	for k in 3:
		Fabrique.poser(mur, Fabrique.carre(Vector2(11, 9)), mt, Vector3(0, 4.2, -k * 1.3))
	var f := _feuilles.duplicate() as CPUParticles3D
	mur.add_child(f)
	f.position = Vector3(0, 2.5, 1.0)
	f.amount = 90
	f.lifetime = 1.6
	f.preprocess = 2.0
	f.emission_box_extents = Vector3(4.5, 3, 1)
	f.direction = Vector3(0.7, 0.15, -1)
	f.spread = 18
	f.initial_velocity_min = 7.0
	f.initial_velocity_max = 13.0
	f.gravity = Vector3(0, 0.5, 0)


func ouvrir_col(b: bool) -> void:
	vent_leve = not b
	mur.visible = not b
	mur.process_mode = Node.PROCESS_MODE_DISABLED if b else Node.PROCESS_MODE_INHERIT


func _souffle_moulinet(_u: Vector3, f: float, k: int) -> void:
	elan[k] = maxf(elan[k], 3.0 + 9.0 * f)
	if f > 0.55 and not lances[k]:
		lances[k] = true
		moulinet_lance.emit(k)


func _eparpiller(m: MeshInstance3D, v: Vector3) -> void:
	## un tas de feuilles qui vole en l'air, puis se reforme quand on regarde ailleurs
	if not m.visible:
		return
	m.visible = false
	var p := m.global_position
	for c in ["ff9a3c", "ffd45a", "e8503a"]:
		Effets.gerbe(p + Vector3(0, 0.4, 0), 14, Color(c), 0.9, 4.5, Vector3.UP + v * 0.25, 70, 1.4, 1.5, "petale")
	Sons.jouer("souffle", -8, 1.5, 0.1)
	m.set_meta("retour", _t + 40.0)


func courants(course := "") -> Array:
	## deux colonnes d'air soufflent toujours ; les autres dorment, et ne se lèvent que pour la course qui en a besoin
	var l := []
	for i in plan.Event.size():
		if VENTS[i].is_empty() or course in VENTS[i]:
			var v: Array = plan.Event[i]
			l.append([position + Vector3(v[0], v[1] + 0.3, v[2]), 1.7, 15.0 if v[0] < 0.0 else 12.5])
	if course == "ronde":  # un souffle de plus à mi-parcours : la ronde passe ainsi au-dessus des arbres
		l.append([position + Vector3(41.0, 0.3, 24.5), 1.7, 12.5])
	return l


func poser_battants(k: float) -> void:
	for i in 2:
		battants[i].rotation.y = deg_to_rad(plan.PorteO[0][3]) + (1.7 if i == 0 else -1.7) * k


func _process(d: float) -> void:
	var u := position.is_equal_approx(PLACE) and patte.position.is_equal_approx(PLACE) and patte.rotation.is_zero_approx()
	if u != unies:
		_unir(u)
	_barque.position.y = float(plan.Barque[0][1]) + 0.025 * sin(_t * 1.25)
	_barque.rotation.x = 0.035 * sin(_t * 0.9)
	_barque.rotation.z = 0.025 * sin(_t * 1.15 + 1.0)
	allumer(monde._soir)
	_t += d
	for i in 3:
		elan[i] = move_toward(elan[i], 2.2 if lances[i] else 0.0, d * 1.6)
		pales[i].rotation.x += elan[i] * d
	for i in ballons.size():
		var b: Node3D = ballons[i]
		var v: Array = plan.Ballon[i]
		b.position = Vector3(
			v[0] + 7.0 * sin(_t * 0.05 + i * 2.0), v[1] + 1.4 * sin(_t * 0.31 + i), v[2] + 7.0 * cos(_t * 0.043 + i)
		)
		b.rotation.z = 0.04 * sin(_t * 0.6 + i)
	for i in cerfs.size():
		var c: Node3D = cerfs[i]
		var v: Array = plan.CerfVolant[i]
		c.position = Vector3(v[0] + 2.2 * sin(_t * 0.7 + i * 1.7), v[1] + 1.1 * sin(_t * 1.1 + i), v[2] + 1.2 * cos(_t * 0.6 + i))
		c.rotation = Vector3(0.35 * sin(_t * 0.9 + i), 0.5 + 0.5 * sin(_t * 0.4 + i), 0.45)
	for i in tambours.size():
		tambours[i].scale = tambours[i].scale.lerp(Vector3.ONE, 1.0 - exp(-7.0 * d))
	if not joueur:
		return
	var p := joueur.global_position
	_feuilles.global_position = p + Vector3(0, 4.5, 0)
	_feuilles.emitting = p.z > 70.0
	_feuilles.speed_scale = lerpf(1.0, 0.45, calme)
	for m: MeshInstance3D in tas:
		if m.visible:
			if p.distance_squared_to(m.global_position) < 1.1 and Vector2(joueur.velocity.x, joueur.velocity.z).length() > 2.5:
				_eparpiller(m, joueur.velocity)
		elif _t > float(m.get_meta("retour", 0.0)) and p.distance_to(m.global_position) > 25.0:
			m.visible = true
	# tant que les moulinets dorment, le vent barre toute la crête
	var q := p - global_position
	if vent_leve and not joueur.bloque and absf(q.x) < 85.0:
		var x := q.x
		var ligne := 13.0 - 4.0 * sin(x * 0.05 + 0.5) - 2.0 * sin(x * 0.13) - 7.5
		if q.z > ligne and q.z < ligne + 30.0:
			joueur.velocity.z = minf(joueur.velocity.z, -11.0)
			joueur.velocity.y = maxf(joueur.velocity.y, 1.5 if q.y < 10.0 else -2.0)
			_rafale -= d
			if _rafale < 0.0:
				_rafale = 0.35
				Sons.jouer("bourrasque", -9, 1.2, 0.1)
				Effets.gerbe(p + Vector3(0, 0.8, 1.0), 12, Color("ffb04a"), 0.8, 9.0, Vector3(0, 0.1, -1), 25, 0.0, 0.7, "petale")
				joueur.repousse.emit()


## --- l'écharpe de Tricotin : deux tours et un nœud, posés sur la peau même du cou
const COU_BASE := Vector3(18, -7, -22)
const COU_LONG := 0.5  ## une tranche tous les cinquante centimètres
const LAINE := [["b67cff", 1.8], ["ffd06a", 0.6], ["b67cff", 0.9], ["fff0dc", 0.3], ["ff7aa8", 1.2], ["fff0dc", 0.3]]
const TOURS := 2.2
const DEBUT := 8.0 / 56.0
var _barque: MeshInstance3D
var _ech: MeshInstance3D
var _peau_cou: Array = []  # le rayon du cou, par tranche et par angle, relevé sur le modèle
var _nappe_ech := []
var _rangs := 0
var _tout := PackedInt32Array()
var laine: ShaderMaterial  ## la même laine, libre : le ruban que Pli déroule


func _axes() -> Array:
	var d := Vector3(-14, 6, 11).normalized()
	var x := d.cross(Vector3.UP).normalized()
	return [d, x, x.cross(d)]


func _relever_cou() -> void:
	if _peau_cou:
		return
	var X := _axes()
	const S := 34
	const K := 96
	var t: Array = (mailles.Tete2 as Mesh).surface_get_arrays(0)
	var V: PackedVector3Array = t[Mesh.ARRAY_VERTEX]
	var C: PackedColorArray = t[Mesh.ARRAY_COLOR]
	for _s in S:
		var l := PackedFloat32Array()
		l.resize(K)
		_peau_cou.append(l)
	for i in V.size():
		if C[i].a > 0.05:  # les touffes ne comptent pas
			continue
		var v := V[i] - COU_BASE
		var s := int(v.dot(X[0]) / COU_LONG)
		if s < 0 or s >= S:
			continue
		var p := Vector2(v.dot(X[1]), v.dot(X[2]))
		if p.length() > 16.0:
			continue
		var k := posmod(roundi(p.angle() / TAU * K), K)
		_peau_cou[s][k] = maxf(_peau_cou[s][k], p.length())
	# les cases vides prennent la valeur de leurs voisines
	for _i in 5:
		for s in S:
			for k in K:
				if _peau_cou[s][k] <= 0.0:
					var m := 0.0
					for q in [[s, k - 1], [s, k + 1], [s - 1, k], [s + 1, k]]:
						if q[0] >= 0 and q[0] < S:
							m = maxf(m, _peau_cou[q[0]][posmod(q[1], K)])
					_peau_cou[s][k] = m


func _rayon_cou(s: float, a: float) -> float:
	var x := clampf(s / COU_LONG - 0.5, 0.0, 32.0)
	var y := fposmod(a / TAU, 1.0) * 96.0
	var i := int(x)
	var k := int(y)
	var A: PackedFloat32Array = _peau_cou[i]
	var B: PackedFloat32Array = _peau_cou[i + 1]
	return lerpf(lerpf(A[k % 96], A[(k + 1) % 96], y - k), lerpf(B[k % 96], B[(k + 1) % 96], y - k), x - i)


func _sur_cou(s: float, a: float, h: float) -> Vector3:
	var X := _axes()
	return COU_BASE + X[0] * s + (X[1] * cos(a) + X[2] * sin(a)) * (_rayon_cou(s, a) + h)


func cou() -> Array:
	## le tour du cou, là où passe l'écharpe : points et normales, dans le repère de l'île
	_relever_cou()
	var T: Array = plan.Tete2[0]
	var X := _axes()
	var l := []
	for k in 57:
		var a := k * TAU / 56.0
		l.append([Vector3(T[0], T[1], T[2]) + _sur_cou(MILIEU, a, 0.6), X[1] * cos(a) + X[2] * sin(a)])
	return l


const MILIEU := 7.0


func _bande_ech(t: float) -> Array:
	## où passe l'écharpe après t tours : [milieu, demi-largeur]
	return [MILIEU + lerpf(-0.85, 0.95, t / TOURS) + 0.30 * sin(t * 9.0) + 0.16 * sin(t * 23.0 + 1.0), 1.75 + 0.20 * sin(t * 13.0 + 2.0) + 0.12 * sin(t * 31.0)]


func _bosse(t: float, v: float) -> float:
	## l'épaisseur de la laine, de bord à bord : les bords touchent la peau, des plis courent le long
	var b := pow(maxf(0.0, 1.0 - pow(absf(v), 5.0)), 0.5)
	return 0.46 * b * (1.0 + 0.22 * sin(v * 5.5 + t * 6.0) + 0.14 * sin(v * 9.0 - t * 17.0)) - 0.10


func _coudre() -> void:
	## toute l'écharpe d'un coup ; pendant la scène, on n'en montre que le début
	_relever_cou()
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var G := PackedFloat32Array()
	var C := PackedColorArray()
	var U := PackedVector2Array()
	var W := PackedVector2Array()
	var X := _axes()
	const M := 15
	var pas := 0.72
	var tour := 0.0
	for k in 16:
		tour += _sur_cou(MILIEU, k * TAU / 16.0, 0.3).distance_to(_sur_cou(MILIEU, (k + 1) * TAU / 16.0, 0.3))
	var n := int(TOURS * tour / pas)
	var somme := 0.0
	for q in LAINE:
		somme += q[1]
	var teinte := func(y: float) -> Color:
		var r := fposmod(y, somme)
		for q in LAINE:
			if r < q[1]:
				return Color(q[0]).srgb_to_linear().linear_to_srgb()
			r -= q[1]
		return Color("b67cff")
	# une nappe : pt(i, v) donne le point du rang i ; chaque bande de rangs a sa couleur, sans mélange
	var nappe := func(nb: int, pt: Callable, y0: float, ombre: Callable, renverse := false) -> void:
		var L := []
		for i in nb + 1:
			var l := []
			for j in M:
				l.append(pt.call(i, j / (M - 1.0) * 2.0 - 1.0))
			L.append(l)
		for i in nb:
			var y := y0 + i * pas
			var c: Color = teinte.call(y)
			var k0 := V.size()
			for w in 2:
				for j in M:
					var p: Vector3 = L[i + w][j]
					var u: Vector3 = (L[i + w][mini(j + 1, M - 1)] - L[i + w][maxi(j - 1, 0)]).normalized()
					var v: Vector3 = (L[mini(i + w + 1, nb)][j] - L[maxi(i + w - 1, 0)][j]).normalized()
					var no := u.cross(v).normalized() * (-1.0 if renverse else 1.0)
					V.append(p)
					N.append(no)
					G.append_array([u.x, u.y, u.z, 1.0])
					C.append(c)
					U.append(Vector2(j / (M - 1.0), y + w * pas))
					W.append(Vector2(0, ombre.call(i + w, j / (M - 1.0) * 2.0 - 1.0)))
			for j in M - 1:
				var a := k0 + j
				for q in [a, a + 1, a + M, a + 1, a + M + 1, a + M]:
					_tout.append(q)
	var angle := func(i: float) -> float: return (DEBUT + TOURS * i / n) * TAU
	var point := func(i: int, v: float) -> Vector3:
		var t := TOURS * i / n
		var b := _bande_ech(t)
		var s: float = b[0] + v * b[1]
		var h := _bosse(t, v)
		if t > 1.0:  # le second tour monte sur le premier
			var b0 := _bande_ech(t - 1.0)
			var v0: float = (s - b0[0]) / b0[1]
			if absf(v0) < 1.0:
				h += maxf(0.0, _bosse(t - 1.0, v0)) * 0.9
		return _sur_cou(s, angle.call(i), h)
	var bord := func(_i: int, v: float) -> float: return 1.0 - 0.75 * pow(absf(v), 6.0)
	nappe.call(n, point, 0.0, bord)
	_rangs = _tout.size()
	# le nœud, du côté où l'on vient voir Flanelle, et deux pans qui tombent
	var an: float = angle.call(n)
	var ks: float = _bande_ech(TOURS)[0]
	var o := _sur_cou(ks, an, 0.75)
	var u: Vector3 = X[1] * cos(an) + X[2] * sin(an)
	var le: Vector3 = X[0].cross(u)
	nappe.call(
		10,
		func(i: int, v: float) -> Vector3:
			var a := i * TAU / 10.0
			var r := 1.0 + 0.10 * sin(a * 3.0 + v * 4.0)
			return (
				o
				+ X[0] * v * 1.15
				+ (u * cos(a) * 0.95 + le * sin(a) * 1.25) * r * sqrt(maxf(0.02, 1.0 - v * v * 0.80))
			),
		2.7,
		func(_i: int, v: float) -> float: return 1.0 - 0.6 * v * v,
		true
	)
	for c: float in [-1.0, 1.0]:
		var nb := 9 if c < 0.0 else 12
		var ph := c * 2.0
		var pan := func(i: int, v: float) -> Vector3:
			# il glisse sur la joue du cou, puis pend dans le vide
			var y := i * pas
			var a := an + (y + 0.6) / 10.5
			var libre := maxf(0.0, a - PI * 1.03)
			var large := 1.35 + 0.18 * minf(y, 3.0) + 0.10 * sin(y * 1.7 + ph)
			var s := ks + c * (0.7 + 0.33 * y) + v * large
			var p := _sur_cou(s, minf(a, PI * 1.03), 0.30 + 0.16 * sin(v * 4.5 + y * 0.7 + ph) + 0.10 * sin(y * 1.3 + ph))
			return p + Vector3(0, -1, 0) * libre * 10.5 + (X[1] * -1.0) * 0.35 * sin(libre * 5.0 + v)
		nappe.call(nb, pan, 1.4 + c, func(_i: int, _v: float) -> float: return 1.0)
		# les franges
		for f in 13:
			var v := (f + 0.5) / 13.0 * 2.0 - 1.0
			var a: Vector3 = pan.call(nb, v)
			var d: Vector3 = (a - pan.call(nb - 1, v)).normalized().lerp(Vector3.DOWN, 0.5)
			var co := Color(["ffd06a", "ff7aa8", "fff0dc"][f % 3], 0.0)
			var k0 := V.size()
			for q in 4:
				var r: float = [0.05, 0.085, 0.10, 0.03][q]
				var m: Vector3 = a + d * (0.42 * q - 0.05) + X[0] * 0.05 * sin(q * 2.0 + f)
				for w in 6:
					var e: Vector3 = X[0] * cos(w * TAU / 5.0) + u * sin(w * TAU / 5.0)
					V.append(m + e * r)
					N.append(e)
					G.append_array([0.0, 1.0, 0.0, 1.0])
					C.append(co)
					U.append(Vector2(w / 5.0, q * 0.4))
					W.append(Vector2(0, 1))
			for q in 3:
				for w in 5:
					var z := k0 + q * 6 + w
					for y in [z, z + 6, z + 1, z + 1, z + 6, z + 7]:
						_tout.append(y)
	_nappe_ech.resize(Mesh.ARRAY_MAX)
	_nappe_ech[Mesh.ARRAY_VERTEX] = V
	_nappe_ech[Mesh.ARRAY_NORMAL] = N
	_nappe_ech[Mesh.ARRAY_TANGENT] = G
	_nappe_ech[Mesh.ARRAY_COLOR] = C
	_nappe_ech[Mesh.ARRAY_TEX_UV] = U
	_nappe_ech[Mesh.ARRAY_TEX_UV2] = W


func echarpe(u: float) -> void:
	if u <= 0.0:
		if _ech:
			_ech.visible = false
		return
	if not _ech:
		_coudre()
		var m := _mat("tricot", {"lisere": 0.12, "bascule": 0.25})
		tete.accorder(m)
		_ech = MeshInstance3D.new()
		_ech.mesh = ArrayMesh.new()
		_ech.material_override = m
		_ech.extra_cull_margin = 20.0
		tete.add_child(_ech)
		tete._placer()
	_ech.visible = true
	var I := _tout if u >= 1.0 else _tout.slice(0, maxi(1, int(_rangs / 84.0 * u)) * 84)
	if u >= 1.0 and _ech.has_meta("fini"):
		return
	_nappe_ech[Mesh.ARRAY_INDEX] = I
	var a := _ech.mesh as ArrayMesh
	a.clear_surfaces()
	a.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _nappe_ech)
	if u >= 1.0:
		_ech.set_meta("fini", true)
	else:
		_ech.remove_meta("fini")


func ruban_libre() -> ShaderMaterial:
	if not laine:
		laine = _mat("tricot", {"plie": 0.0, "mailles": 7.0, "rang": 0.11, "bascule": 0.25})
	return laine


static func ruban(P: Array, large: float, epais := 1.0) -> ArrayMesh:
	## le ruban que Pli déroule en volant : une bande tricotée, épaisse, aux mêmes rayures
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var C := [Color("b67cff"), Color("b67cff"), Color("ffd06a"), Color("b67cff"), Color("ff7aa8"), Color("ff7aa8")]
	var S := [Vector2(-1, 0.1), Vector2(-0.8, 0.42), Vector2(0, 0.5), Vector2(0.8, 0.42), Vector2(1, 0.1), Vector2(0, 0.0)]
	var m := S.size()
	var R := []
	for i in P.size():
		var t: Vector3 = P[mini(i + 1, P.size() - 1)][0] - P[maxi(i - 1, 0)][0]
		t = t.normalized() if t.length() > 0.001 else Vector3.RIGHT
		var no: Vector3 = P[i][1]
		var b := t.cross(no).normalized()
		no = b.cross(t).normalized()
		R.append([P[i][0], b, no])
	for i in P.size() - 1:
		var co: Color = C[(i / 2) % C.size()]
		for w in [i, i + 1]:
			for q: Vector2 in S:
				st.set_color(co)
				st.set_uv(Vector2(q.x * 0.5 + 0.5, w * 0.55))
				st.set_uv2(Vector2(0, 1))
				st.set_tangent(Plane(R[w][1], 1.0))
				st.set_normal((R[w][1] * q.x * 0.6 + R[w][2] * (1.0 if q.y > 0.05 else -1.0)).normalized())
				st.add_vertex(R[w][0] + R[w][1] * q.x * large * 0.5 + R[w][2] * q.y * epais)
		for k in m:
			var a := i * m * 2 + k
			var b := i * m * 2 + (k + 1) % m
			for x in [a, b, a + m, b, b + m, a + m]:
				st.add_index(x)
	return st.commit()
