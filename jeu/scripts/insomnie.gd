class_name Insomnie extends Boss
## L'Insomnie, une chouette qui ne ferme jamais les yeux. Trois mouvements : on lui rend ses lueurs, on souffle ses nuages, on pique sur elle.
## Une fois à terre, le réveil arrêté dans sa poitrine s'offre aux coups
const COUCHES := 4  ## bourrasques pour la déshabiller la première fois ; une de moins ensuite
var feuilles := 0
var _nues: Array[CPUParticles3D] = []
var _recul := Vector3.ZERO
var _vacille := 0.0
var _deja := false
signal vents(b: bool)
signal protege
var _salve := 0
var _y := 0.0
var _vy := 0.0
var _de := Vector3.ZERO
var _a := Vector3.ZERO
var _duree := 1.0
var _aile := 0.15
var _batt := 0.0
var _tour := 0.0
var _prets := 0.0
var _pieds := 0.0
var _pare := 0
var _essouffle := 0.0


func preparer(src: Node3D, j: Joueur) -> void:
	joueur = j
	rayon = 1.45
	var u := Palette.incarner(self, src, {"iris": Color("ffb52e"), "sombre": Color("1b0f2c"), "cils": 0.0})
	_m = u[0]
	visage = u[1]
	visage.humeur = "normal"
	set_meta("milieu", 1.9)
	for x: MeshInstance3D in _m.find_children("*", "MeshInstance3D", true, false):
		parties[String(x.name).get_slice("_", 1)] = x
		var q := Palette.propre(x)
		if q:
			_mats.append(q)
			if String(x.name).ends_with("Coeur"):
				_coeur = q
	_coeur.set_shader_parameter("eclat", Color("fff0a0"))
	centre = global_position + Vector3(0, 0, 4)
	_y = global_position.y
	for k in COUCHES:
		_nues.append(_couche(k))
	var b := AnimatableBody3D.new()
	b.sync_to_physics = false
	b.collision_layer = 1
	Fabrique.loger(b, Fabrique.cylindre(1.25, 3.0), Vector3(0, 1.5, 0))
	add_child(b)


func _couche(k: int) -> CPUParticles3D:
	## une couche du manteau de feuilles : chaque bourrasque en arrache une
	var c := CPUParticles3D.new()
	c.mesh = Fabrique.feuille(Vector2(0.56, 0.38))
	var ms := Effets._mat(Color.WHITE, true).duplicate() as StandardMaterial3D
	ms.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	c.material_override = ms
	var gr := Gradient.new()
	gr.colors = PackedColorArray([Color("ff9a3c"), Color("8f6fc0"), Color("e8503a"), Color("5a3f8a")])
	gr.offsets = PackedFloat32Array([0, 0.35, 0.7, 1])
	c.color_initial_ramp = gr
	c.amount = 90
	c.lifetime = 1.5
	c.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE_SURFACE
	c.emission_sphere_radius = 2.1 + 0.22 * k
	c.gravity = Vector3.ZERO
	c.tangential_accel_min = 6.0
	c.tangential_accel_max = 11.0
	c.radial_accel_min = -9.0
	c.radial_accel_max = -5.0
	c.initial_velocity_min = 0.6
	c.initial_velocity_max = 2.0
	c.spread = 180.0
	c.angular_velocity_max = 320.0
	c.particle_flag_rotate_y = true
	c.angle_max = 360.0
	c.position.y = 2.2
	c.emitting = false
	c.local_coords = true
	add_child(c)
	return c


func _habiller() -> void:
	feuilles = COUCHES - (1 if _deja else 0)
	_deja = true


func reveiller() -> void:
	actif = true
	_etat("rugit")
	Sons.jouer("hulule", 2, 0.8, 0.0)


func menace() -> bool:
	return false


func nuage() -> bool:
	return not mort and _e in ["brume", "rafale"]


func a_portee() -> bool:
	return manche == 3 and _e in ["plane", "crache"]


func au_sol() -> bool:
	return _e in ["assomme", "tombe"]


func _etat(e: String) -> void:
	_e = e
	_t = 0.0
	_coeur.set_shader_parameter("flash", 0.0)
	for k in _nues.size():
		_nues[k].emitting = e in ["brume", "rafale"] and k < feuilles
	if e == "assomme":
		_coups = 0
		visage.pendant("dort", 5.0)
		joueur.cam.secouer(1.6)
		Sons.jouer("ecrase", 0, 0.7)
		Effets.gerbe(global_position + Vector3(0, 3, 0), 24, Color("ffd86a"), 2.0, 5.0, Vector3.UP, 90, 2.0, 1.1, "petale")


func _plumes(n: int, p: Vector3) -> void:
	Effets.gerbe(p, n, Color("8f6fc0"), 1.5, 6.0, Vector3.UP, 180, 1.2, 1.5, "plume")


func renvoi(_n: int, _dir: Vector3) -> void:
	if mort or manche == 2 and _e in ["brume", "rafale"]:
		Effets.anneau(global_position + Vector3(0, 2, 0), 3.0, Color("ffb070"), 0.4, false)
		return
	if _e in ["assomme", "tombe", "rugit"]:
		return
	_plumes(16, global_position + Vector3(0, 2, 0))
	Sons.jouer("hulule", 0, 1.35, 0.0)
	_choir()


func souffler(u: Vector3, f: float) -> void:
	if mort:
		return
	if _e in ["brume", "rafale"] and f > 0.7:
		for c in ["ff9a3c", "8f6fc0", "e8503a"]:
			Effets.gerbe(
				global_position + Vector3(0, 2, 0), 30, Color(c), 1.8, 10.0, u + Vector3(0, 0.4, 0), 70, 0.8, 1.6, "petale"
			)
		feuilles -= 1
		_recul = u * 9.0
		_vacille = 1.0
		Sons.jouer("souffle", 2, 0.7 + 0.12 * (COUCHES - feuilles))
		Sons.jouer("hulule", -3 if feuilles > 0 else 0, 1.2 + 0.1 * (COUCHES - feuilles), 0.0)
		joueur.cam.secouer(0.6)
		Effets.anneau(global_position + Vector3(0, 2, 0), 3.4, Color("ffc06a"), 0.4, false)
		if feuilles <= 0:
			_choir()
		else:
			_nues[feuilles].emitting = false
			visage.pendant("peur", 0.7)


func _choir() -> void:
	## elle perd l'équilibre et retombe, étourdie
	if _y > centre.y + 0.6:
		_etat("tombe")
		_vy = 1.0
	else:
		_etat("assomme")


func recevoir(n: int, dir: Vector3) -> void:
	if mort:
		return
	if manche == 3 and _e in ["plane", "crache"] and _y > centre.y + 2.0:
		_plumes(22, global_position + Vector3(0, 2, 0))
		Sons.jouer("hulule", 0, 1.35, 0.0)
		Sons.jouer("touche", 0, 0.8)
		_choir()
		return
	if nuage():
		protege.emit()
		_plumes(6, global_position + Vector3(0, 1.5, 0))
	if _e != "assomme":
		Sons.jouer("matelas", -3, 0.8)
		joueur.velocity = -dir * 6.0 + Vector3(0, 3, 0)
		return
	_encaisser(n)
	Sons.jouer("tic", -4, 0.7 + 0.08 * _coups)
	_plumes(10, global_position + Vector3(0, 1.8, 0) - dir)
	if pv <= 0:
		mort = true
		vents.emit(false)
		_mourir()
	elif _assez():
		_relever()


func _relever() -> void:
	_manche_suivante()
	visage.pendant("normal", 0.1)
	_etat("rugit")
	Sons.jouer("hulule", 1, 0.9, 0.0)
	_salve = 0
	_chasser()


func _chasser() -> void:
	## d'un coup d'aile, elle repousse Pli sans le blesser
	var v := joueur.global_position - global_position
	v.y = 0
	for k in 3:
		get_tree().create_timer(0.10 * k).timeout.connect(
			func(): Effets.anneau(global_position + Vector3(0, 0.4, 0), 4.0 + 2.5 * k, Color("d9c4ff"), 0.45)
		)
	if v.length() < 6.5 and joueur.etat not in ["pique", "touche"]:
		joueur.velocity = v.normalized() * 13.0 + Vector3(0, 5.0, 0)
		joueur.repousse.emit()
	Sons.jouer("bourrasque", -3, 0.8)


func _mourir() -> void:
	## enfin… elle bâille, rapetisse, et s'endort
	_e = "fin"
	_t = 0.0
	visage.humeur = "dort"
	visage._h = 0.0
	Sons.jouer("hulule", -2, 0.6, 0.0)
	await get_tree().create_timer(1.3).timeout
	for k in 5:
		_plumes(16, global_position + Vector3(randf_range(-1.2, 1.2), 1.0 + randf() * 2.4, randf_range(-1.2, 1.2)))
		Sons.jouer("pouf", -5, 0.8 + 0.12 * k)
		await get_tree().create_timer(0.28).timeout
	Effets.gerbe(global_position + Vector3(0, 1.0, 0), 90, Color("fff6e2"), 1.8, 7.0, Vector3.UP, 180, 1.0, 2.6, "plume")
	Effets.gerbe(global_position + Vector3(0, 1, 0), 30, Color("ffd86a"), 1.6, 6.0, Vector3.UP, 180, 1.0, 1.4, "petale")
	Sons.jouer("pouf", 1, 0.8)
	visible = false
	vaincu.emit()


func _lueur(o: Vector3, vit: Vector3, e: float, tombe := 0.0) -> void:
	Tir.lancer(get_parent(), Hibou._bille(), Hibou._lueur(), o, vit, joueur, self, e, Color("ffd86a"), tombe)


func _envol(vers: Vector3, duree: float) -> void:
	_de = global_position
	_a = vers
	_duree = duree
	_etat("saute")
	Sons.jouer("voile", -3, 0.7)


func _process(d: float) -> void:
	d = minf(d, 0.05)
	_t += d
	_ph += d
	var p := global_position
	var v := joueur.global_position - p
	v.y = 0
	var dist := v.length()
	var u := v.normalized() if dist > 0.1 else Vector3.BACK
	var ouvre := 0.12
	var bat := 0.0
	var inc := 0.0
	var bo := 0.05
	var pi := 0.0
	var vif: float = [1.0, 1.0, 1.12, 1.2][manche]
	match _e:
		"rugit":
			_tourner(u, d, 4.0)
			ouvre = 1.0
			bat = 0.25
			bo = 0.8
			inc = -0.15
			_y = move_toward(_y, centre.y, d * 6.0)
			if _t > 1.5:
				if manche >= 2 and _hist < manche:
					# pas de renforts ici : on n'a d'yeux que pour elle
					_hist = manche
					if manche == 3:
						vents.emit(true)
				_salve = 0
				if manche == 2:
					_habiller()
				_etat(["vise", "vise", "brume", "monte"][manche])
		"vise":
			## premier mouvement : les ailes montent, une lueur gonfle, puis part droit vers Pli
			_tourner(u, d, 6.0)
			var k := clampf(_t / (1.05 / vif), 0.0, 1.0)
			ouvre = k
			inc = -0.12 * k
			bo = k
			if dist < 3.4 and _t > 0.4:
				_chasser()
				_reculer()
				return
			if _t > 1.05 / vif and not joueur.bloque:
				var o := p + Vector3(0, 2.3, 0) + u * 1.6
				_lueur(o, (joueur.global_position + Vector3(0, 0.6, 0) - o).normalized() * 11.0, 1.5)
				Sons.jouer("crache", 0, 0.7)
				_salve += 1
				_etat("souffle")
		"souffle":
			ouvre = 0.6 * exp(-_t * 3.0)
			inc = 0.30 * exp(-_t * 4.0)
			_tourner(u, d, 4.0)
			if _t > 1.0 / vif:
				_reculer() if _salve % 3 == 0 else _etat("vise")
		"saute":
			var k := clampf(_t / _duree, 0.0, 1.0)
			var w := smoothstep(0.0, 1.0, k)
			ouvre = 1.0
			bat = 1.0
			global_position = _de.lerp(_a, w)
			_y = centre.y + 3.0 * sin(k * PI)
			pi = 1.0
			_tourner(u, d, 5.0)
			if k >= 1.0:
				_y = centre.y
				joueur.cam.secouer(0.5)
				Effets.gerbe(global_position, 16, Color("fff3d8"), 0.5, 5.0, Vector3.UP, 88, 1.0, 0.5)
				_etat("brume" if manche == 2 else "vise")
		"brume":
			## deuxième mouvement : cachée dans ses feuilles, elle glisse vers Pli en cercles
			# elle garde ses distances : à Pli de venir souffler
			_essouffle -= d
			var las := _essouffle > 0.0
			_tour += d * 0.5
			var c := centre + Vector3(cos(_tour) * 4.0, 0, sin(_tour) * 4.0)
			var q := (joueur.global_position - p) * 0.35 + (c - p) * 0.65
			q.y = 0
			if dist < 3.6:
				q = -v * 0.4
			global_position += q.limit_length(1.0) * (0.0 if las else 1.9) * d
			_tourner(Vector3.RIGHT.rotated(Vector3.UP, _ph * (2.0 if las else 5.0)), d, 14.0)
			ouvre = 0.45 if las else 0.75
			bat = 0.15 if las else 0.4
			bo = 0.7 if las else 0.05
			inc = 0.18 if las else 0.0
			_y = centre.y + 0.4 + 0.25 * sin(_ph * 3.0)
			pi = 1.0
			if dist < 1.9 and _prets <= 0.0:
				_prets = 1.4
				joueur.blesser(u, self)
			if _t > (5.5 if las else 4.0) and _essouffle <= 0.0:
				_etat("rafale")
		"rafale":
			_tourner(Vector3.RIGHT.rotated(Vector3.UP, _ph * 9.0), d, 16.0)
			ouvre = 1.0
			bat = 0.6
			_y = centre.y + 0.5
			pi = 1.0
			bo = 1.0
			if _t < 0.8 and _t - d <= 0.0:
				Sons.jouer("charge", -3, 0.8)
			if _t > 0.8 and _salve >= 0:
				_salve = -1
				Sons.jouer("crache", -1, 0.9)
				for k in 5:
					var a := k / 5.0 * TAU + _ph
					_lueur(p + Vector3(cos(a), 0.0, sin(a)) * 1.8 + Vector3(0, 0.75, 0), Vector3(cos(a), 0, sin(a)) * 7.0, 0.8)
			if _t > 1.3:
				_salve = 0
				_etat("brume")
				_essouffle = 2.8
		"monte":
			ouvre = 1.0
			bat = 1.0
			pi = 1.0
			_y = move_toward(_y, centre.y + 6.6, d * 5.0)
			_tourner(u, d, 3.0)
			if _t > 1.6:
				_etat("plane")
		"plane":
			## troisième mouvement : elle tourne là-haut, hors de portée… sauf d'un renard qui pique
			_tour += d * 0.42
			var c := centre + Vector3(cos(_tour) * 4.6, 0, sin(_tour) * 4.6)
			global_position += ((c - p) * Vector3(1, 0, 1)).limit_length(1.0) * 4.6 * d
			_y = lerpf(_y, centre.y + 6.4 + 0.5 * sin(_ph * 1.3), 0.05)
			ouvre = 0.9
			bat = 0.7
			pi = 1.0
			_tourner(u, d, 4.0)
			if _t > 2.3 and not joueur.bloque:
				_etat("crache")
		"crache":
			ouvre = 1.0
			bat = 0.3
			pi = 1.0
			bo = 1.0
			inc = 0.30
			_tourner(u, d, 6.0)
			var haut := joueur.global_position.y > centre.y + 2.5
			if _t > 0.75 and _salve == 0:
				_salve = 1
				Sons.jouer("crache", -1, 0.85)
				var o := p + Vector3(0, 1.6, 0) + u * 1.4
				for k in 1 if haut else 3:
					var w := (joueur.global_position + Vector3(0, 0.5, 0) - o).normalized().rotated(
						Vector3.UP, (k - (0.0 if haut else 1.0)) * 0.24
					)
					_lueur(o, w * 9.5, 1.1)
			if _t > 1.2:
				_salve = 0
				_etat("plane")
		"tombe":
			_vy -= 26.0 * d
			_y += _vy * d
			ouvre = 1.0
			bat = 1.6
			inc = 0.5
			bo = 1.0
			pi = 1.0
			if _y <= centre.y:
				_y = centre.y
				_etat("assomme")
		"assomme":
			ouvre = 0.05
			inc = 0.42 + 0.05 * sin(_ph * 3.0)
			bo = 0.25
			_y = move_toward(_y, centre.y, d * 9.0)
			_coeur.set_shader_parameter("flash", 0.45 + 0.35 * sin(_t * 9.0))
			if _t > 5.0:
				_relever()
		"fin":
			ouvre = 0.05
			inc = 0.35
			bo = 1.0 if _t < 1.2 else 0.1
			_y = move_toward(_y, centre.y, d * 9.0)
			var k := lerpf(1.0, 0.30, smoothstep(0.9, 2.6, _t))
			_m.scale = Vector3.ONE * k
		"dort":
			ouvre = 0.08
			inc = 0.03 * sin(_ph)
	# repoussée par une bourrasque : elle glisse en arrière et chancelle
	if _recul.length() > 0.1 or _vacille > 0.0:
		_recul *= exp(-4.5 * d)
		_vacille = maxf(0.0, _vacille - 1.6 * d)
		global_position += _recul * d
		inc += 0.35 * _vacille
	_prets -= d
	global_position.y = _y
	if actif and not mort:
		var r := Vector3(global_position.x - centre.x, 0, global_position.z - centre.z)
		if r.length() > 12.0:
			r = r.normalized() * 12.0
			global_position = Vector3(centre.x + r.x, _y, centre.z + r.z)
	var kk := 1.0 - exp(-9.0 * d)
	_aile = lerpf(_aile, ouvre, kk)
	_batt = lerpf(_batt, bat, kk)
	_incl = lerpf(_incl, inc, kk)
	_bouche = lerpf(_bouche, bo, kk)
	_pieds = lerpf(_pieds, pi, kk)
	var on := sin(_ph * 11.0) * _batt
	_m.rotation = Vector3(_incl, _cap, 0.04 * sin(_ph * 1.7) + 0.38 * _vacille * sin(_ph * 17.0))
	if _e != "fin":
		_m.scale = Vector3.ONE * (1.0 + 0.012 * sin(_ph * 2.0))
	if _batt > 0.5 and fmod(_ph, 0.571) < d:
		Sons.jouer("voile", -12, 0.6)
	for s in ["L", "R"]:
		var g := 1.0 if s == "L" else -1.0
		parties["Aile" + s].rotation = Vector3(0, g * lerpf(1.05, -0.10, _aile), g * (lerpf(-0.75, 0.22, _aile) + 0.55 * on))
		parties["Pied" + s].rotation.x = 0.9 * _pieds + 0.1 * sin(_ph * 5.0 + g)
	parties.Bec.rotation.x = -0.35 * _bouche
	parties.Coeur.scale = Vector3.ONE * (1.0 + 0.03 * sin(_ph * 6.0))
	parties.Coeur.rotation.z = 0.05 * sin(_ph * 14.0) if _e == "assomme" else 0.0


func _reculer() -> void:
	## elle s'envole vers le bord opposé à Pli
	var r := centre - joueur.global_position
	r.y = 0
	var a := atan2(r.z, r.x) + randf_range(-0.7, 0.7)
	_envol(centre + Vector3(cos(a), 0, sin(a)) * 8.0, 1.1)
