class_name Boss extends Node3D
## Le Grand Cauchemar. Trois manches : il charge, frappe le sol ; assommé (mur, ou anneau du front arraché), son étoile s'ouvre aux coups
signal vaincu
signal coup(reste: int)
const PV := 27
const SEUILS := [PV, 18, 9, 0]  ## ce qu'il reste de vie à la fin de chaque manche
const COUPS := 5  ## dégâts encaissés avant qu'il se relève
var rayon := 1.35
var joueur: Joueur
var mort := false
var pv := PV
var centre := Vector3.ZERO
var visage: Visage
var parties := {}
var renforts: Callable
var actif := false
var manche := 1
var _m: Node3D
var _mats: Array[ShaderMaterial] = []
var _e := "dort"
var _t := 0.0
var _ph := 0.0
var _cap := PI
var _dir := Vector3.ZERO
var _bras := 0.0
var _incl := 0.0
var _ondes: Array = []
var _coups := 0
var _suite := 0
var _anneau: Node3D
var _bouche := 0.0
var _coeur: ShaderMaterial
var _pas := 0.0
var _hist := 0


func preparer(src: Node3D, j: Joueur) -> void:
	joueur = j
	var v := Palette.incarner(self, src, {"iris": Color("ff5a7a"), "sombre": Color("14072e"), "cils": 0.0})
	_m = v[0]
	visage = v[1]
	visage.humeur = "effort"
	for x: MeshInstance3D in _m.find_children("*", "MeshInstance3D", true, false):
		parties[String(x.name).get_slice("_", 1)] = x
		var q := Palette.propre(x)
		if q:
			_mats.append(q)
			if String(x.name).ends_with("Coeur"):
				_coeur = q
	_coeur.set_shader_parameter("eclat", Color("fff0a0"))
	_anneau = Node3D.new()
	parties.Anneau.add_child(_anneau)
	_anneau.position = Vector3(0, 0.05, 0.2)
	_anneau.set_meta("arrivee", _arrache)
	_anneau.visible = false
	joueur.anneaux.append(_anneau)
	centre = global_position
	var b := AnimatableBody3D.new()
	b.sync_to_physics = false
	b.collision_layer = 1
	Fabrique.loger(b, Fabrique.cylindre(1.3, 3.0), Vector3(0, 1.5, 0))
	add_child(b)


func reveiller() -> void:
	actif = true
	_etat("rugit")
	Sons.jouer("rugit", 0, 1.0, 0.0)


func _etat(e: String) -> void:
	_e = e
	_t = 0.0
	_anneau.visible = e == "coince"
	_coeur.set_shader_parameter("flash", 0.0)
	if e == "assomme":
		_coups = 0
		joueur.cam.secouer(1.6)
		Sons.jouer("ecrase", 0, 0.7)
		Effets.gerbe(global_position + Vector3(0, 3, 0), 24, Color("ffd86a"), 2.0, 5.0, Vector3.UP, 90, 2.0, 1.1, "petale")


func _arrache() -> void:
	if _e == "coince":
		_etat("assomme")


func recevoir(n: int, dir: Vector3) -> void:
	if mort:
		return
	if _e != "assomme":
		Sons.jouer("matelas", -3, 0.7)
		joueur.velocity = -dir * 6.0 + Vector3(0, 3, 0)
		return
	_encaisser(n)
	visage.pendant("mal", 0.5)
	Effets.gerbe(
		global_position + Vector3(0, 1.6, 0) - dir * 1.3, 14, Color("fff6e2"), 1.4, 4.5, -dir + Vector3.UP, 70, 3.0, 1.0, "plume"
	)
	if pv <= 0:
		mort = true
		joueur.anneaux.erase(_anneau)
		_mourir()
	elif _assez():
		_relever()


## une manche s'arrête toujours pile à son seuil : impossible d'en sauter une
func _encaisser(n: int) -> void:
	pv = maxi(SEUILS[manche], pv - n)
	_coups += n
	create_tween().tween_method(
		func(x: float):
			for m in _mats:
				m.set_shader_parameter("flash", x),
		0.9,
		0.0,
		0.2
	)
	Sons.jouer("touche", 0, 0.75, 0.1)
	coup.emit(pv)


func _assez() -> bool:
	return _coups >= COUPS or pv <= SEUILS[manche]


func _manche_suivante() -> void:
	if pv <= SEUILS[manche]:
		manche = mini(manche + 1, 3)


func _relever() -> void:
	_manche_suivante()
	_etat("rugit")
	Sons.jouer("rugit", -1, 1.1, 0.0)
	_onde(1.4)


func _mourir() -> void:
	_e = "fin"
	visage.humeur = "mal"
	visage._h = 0.0
	for k in 5:
		Sons.jouer("pouf", -3, 0.6 + 0.1 * k)
		joueur.cam.secouer(1.2)
		Effets.gerbe(
			global_position + Vector3(randf_range(-1.5, 1.5), 1.0 + randf() * 3.0, randf_range(-1.5, 1.5)),
			26,
			Color("fff6e2"),
			1.8,
			6.0,
			Vector3.UP,
			120,
			1.2,
			1.6,
			"plume"
		)
		await get_tree().create_timer(0.35).timeout
	Effets.gerbe(global_position + Vector3(0, 2, 0), 120, Color("fff6e2"), 2.4, 11.0, Vector3.UP, 180, 1.2, 3.0, "plume")
	Effets.gerbe(global_position + Vector3(0, 2, 0), 40, Color("ffd86a"), 2.4, 8.0, Vector3.UP, 180, 1.0, 1.6, "petale")
	Sons.jouer("pouf", 2, 0.5)
	visible = false
	vaincu.emit()


func _onde(vit := 1.0) -> void:
	var m := MeshInstance3D.new()
	m.mesh = Fabrique.nappe(Vector2(2, 2))
	m.material_override = Fabrique.nuance("halo", {"anneau": 1.0, "face": 0.0, "teinte": Color("ff8fd0"), "force": 1.0})
	m.top_level = true
	add_child(m)
	m.global_position = global_position + Vector3(0, 0.12, 0)
	_ondes.append([m, 1.6, 8.0 * vit, false])
	joueur.cam.secouer(1.3)
	Sons.jouer("ecrase", 1, 0.8)
	Effets.gerbe(global_position, 30, Color("e7d6ff"), 0.6, 7.0, Vector3.UP, 88, 1.0, 0.7)


func _process(d: float) -> void:
	d = minf(d, 0.05)
	_t += d
	_ph += d
	for o in _ondes.duplicate():
		o[1] += o[2] * d
		o[0].scale = Vector3.ONE * o[1] / 0.84
		o[0].material_override.set_shader_parameter("force", clampf((17.0 - o[1]) * 0.3, 0, 1))
		var w: Vector3 = joueur.global_position - o[0].global_position
		var h := w.y
		w.y = 0
		if not o[3] and absf(w.length() - o[1]) < 0.55 and h < 0.75:
			o[3] = true
			joueur.blesser(w.normalized())
		if o[1] > 17.0:
			o[0].queue_free()
			_ondes.erase(o)
	var p := global_position
	var v := joueur.global_position - p
	v.y = 0
	var dist := v.length()
	var u := v.normalized()
	var lv := 0.0
	var inc := 0.0
	var bo := 0.1
	var vif := [1.0, 1.0, 1.15, 1.35][manche] as float
	match _e:
		"rugit":
			_tourner(u, d, 4.0)
			lv = 0.8 + 0.1 * sin(_t * 40.0)
			bo = 1.0
			inc = -0.25
			joueur.cam.secouer(0.25)
			if _t > 1.5:
				if manche >= 2 and _hist < manche:
					_hist = manche
					renforts.call()
				_etat("marche")
		"marche":
			_tourner(u, d, 2.6 * vif)
			if dist > 2.6:
				global_position += Vector3(sin(_cap), 0, cos(_cap)) * 2.4 * vif * d
			_pas += d * vif
			if _pas > 0.55:
				_pas = 0.0
				Sons.jouer("ecrase", -13, 1.3)
				joueur.cam.secouer(0.18)
			if _t > 1.5 / vif and not joueur.bloque:
				_suite += 1
				_etat("leve" if (_suite % 2 == 0 if manche != 2 else true) else "vise")
		"leve":
			_tourner(u, d, 3.0)
			lv = 1.0
			inc = -0.2
			bo = 0.7
			if _t > 0.95 / vif:
				_onde(vif)
				_etat("coince" if manche >= 2 else "abat")
		"abat":
			lv = -0.35
			inc = 0.35
			if _t > 1.0:
				_etat("marche")
		"coince":
			## poings coincés dans la dalle : l'anneau du front est à portée de cape
			lv = -0.35 + 0.04 * sin(_t * 30.0)
			inc = 0.42
			bo = 0.4 + 0.3 * sin(_t * 12.0)
			if _t > 3.6 / vif:
				_etat("vise" if manche == 3 else "marche")
		"vise":
			_tourner(u, d, 5.0)
			inc = 0.25
			lv = -0.2
			bo = 0.8
			_m.position.x = 0.05 * sin(_t * 60.0)
			_pas += d
			if _pas > 0.16:
				_pas = 0.0
				Effets.gerbe(p - u, 3, Color("fff3d8"), 0.4, 3.0, -u + Vector3.UP, 40, 1.0, 0.4)
			if _t > 1.0 / vif:
				_dir = Vector3(sin(_cap), 0, cos(_cap))
				_etat("charge")
				Sons.jouer("rugit", -3, 1.4, 0.0)
		"charge":
			inc = 0.45
			bo = 1.0
			lv = 0.2 * sin(_t * 20.0)
			var q := p + _dir * 13.0 * vif * d
			_pas += d
			if _pas > 0.12:
				_pas = 0.0
				joueur.cam.secouer(0.3)
				Effets.gerbe(p, 3, Color("fff3d8"), 0.5, 2.0, Vector3.UP, 60, 0.5, 0.5)
			if dist < 1.9:
				joueur.blesser(_dir)
			if Vector2(q.x - centre.x, q.z - centre.z).length() > 12.6:
				_etat("assomme" if manche != 2 else "marche")
			else:
				global_position = q
		"assomme":
			inc = 0.62
			lv = -0.5
			bo = 0.5 + 0.2 * sin(_t * 5.0)
			_coeur.set_shader_parameter("flash", 0.45 + 0.35 * sin(_t * 9.0))
			if _t > 4.6:
				_relever()
		"fin":
			inc = 0.3 * sin(_t * 20.0)
			bo = 1.0
			lv = 0.6
		"dort":
			inc = 0.25
			bo = 0.15 + 0.15 * sin(_ph * 1.2)
	var k := 1.0 - exp(-9.0 * d)
	_bras = lerpf(_bras, lv, k)
	_incl = lerpf(_incl, inc, k)
	_bouche = lerpf(_bouche, bo, k)
	_m.rotation = Vector3(_incl * 0.55, _cap, 0)
	_m.scale = Vector3.ONE * (1.0 + 0.012 * sin(_ph * 2.0))
	if _e != "vise":
		_m.position.x = 0.0
	parties.Corps.rotation.x = _incl * 0.35
	parties.Machoire.rotation.x = 0.45 * _bouche
	var pas := sin(_ph * 6.0 * vif) * (1.0 if _e in ["marche", "charge"] else 0.0)
	parties.Queue.rotation.y = 0.35 * sin(_ph * 2.4)
	parties.Coeur.scale = Vector3.ONE * (1.0 + 0.05 * sin(_ph * 6.0))
	for s in ["L", "R"]:
		var g := 1.0 if s == "L" else -1.0
		parties["Bras" + s].rotation = Vector3(-2.3 * _bras + 0.3 * pas * g, 0, g * 0.35 * maxf(_bras, 0.0))
		parties["Pied" + s].rotation.x = -0.45 * pas * g


func _tourner(u: Vector3, d: float, v: float) -> void:
	_cap = lerp_angle(_cap, atan2(u.x, u.z), 1.0 - exp(-v * d))
