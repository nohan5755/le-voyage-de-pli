class_name Mouton extends Node3D
## Mouton-nuage : broute, trottine en suivant le relief, s'écarte quand on passe, s'envole quand on souffle dessus, et adore les caresses
## Les pièces viennent de mouton.py ; la laine bouge dans laine.gdshader, les yeux sont ceux des autres personnages (oeil.gdshader)
const LAINE := [
	Vector4(0, 0.62, 0, 0.42),
	Vector4(0.30, 0.66, -0.16, 0.27),
	Vector4(0.30, 0.64, 0.17, 0.27),
	Vector4(-0.28, 0.66, -0.18, 0.29),
	Vector4(-0.30, 0.62, 0.15, 0.30),
	Vector4(0, 0.80, -0.24, 0.27),
	Vector4(0.02, 0.78, 0.24, 0.28),
	Vector4(0.10, 0.95, 0, 0.27),
	Vector4(-0.22, 0.90, 0, 0.26)
]
var mailles: Dictionary
var mat: Material
var rayon := 4.0
var vole := false
var etat := "libre"
var guide := Callable()  ## adopté, c'est compagnon.gd qui le mène
var somme := false  ## il dort debout
var _corps := Node3D.new()
var _tete := Node3D.new()
var _pattes: Array[Node3D] = []
static var joueur: Joueur  ## celui devant qui on se pousse
static var _mats := {}
var _bas: Array[Node3D] = []  ## sous le genou
var _oreilles: Array[Node3D] = []
var _queue := Node3D.new()
var _machoire := Node3D.new()
var _yeux: Array[ShaderMaterial] = []
var _laines: Array[MeshInstance3D] = []
var _regard := Vector2.ZERO
var _joie := 0.0
var _peur := 0.0
var _clos := false
var _bele := 0.0  ## la bouche encore ouverte
var _mache := 0.0
var _ore := 0.0  ## les oreilles : hauteur et vitesse, un ressort
var _orev := 0.0
var _tic := 1.0
var _tic_o := 0
var _elan := Vector3.ZERO  ## la laine, en retard sur le corps
var _elanv := Vector3.ZERO
var _avant := Vector3.INF
var _gonfle := 0.0
var _surprise := 0.0
var _plainte := 0.0
var _h := randf() * 10.0
# --- l'équipement de vol, au premier envol du mouton adopté
var vol := 0.0  ## 1 : il vole en héros, cape au dos
var _cape: CapeMouton
var _lunettes: Node3D
var _vt := 0.0  ## depuis quand il a quitté le sol
var _tour := ""
var _tour_t := 0.0
var _culbute := Vector3.ZERO  ## tonneau, lacet, looping
var _tangue := 0.0
var _ebroue := 0.0
var _n := VisibleOnScreenNotifier3D.new()
var _base: Vector3
var _but: Vector3
var _t := 0.0
var _p := 0.0
var _v := Vector3.ZERO
var _pente := Vector3.UP
var _marche := 0.0
var _broute := 0.0
var _faim := false
var _cou := Vector3.ZERO
var _cligne := 2.0
var _pose := false
var _ech := Vector3.ONE
var _echv := Vector3.ZERO
var _roule := 0.0


func _ready() -> void:
	add_to_group("moutons")
	add_to_group("souffle")
	set_meta("souffle", souffler)
	_base = position
	_but = position
	rotation.y = randf() * TAU
	_t = randf() * 4.0
	_p = randf() * TAU
	# les pièces regardent +x ; le mouton avance vers +z
	add_child(_corps)
	_corps.rotation.y = -PI / 2
	_laine_de(_corps, "Mouton")
	_corps.add_child(_queue)
	_queue.position = Vector3(-0.56, 0.74, 0)
	_laine_de(_queue, "MoutonQueue")
	_corps.add_child(_tete)
	_tete.position = Vector3(0.44, 0.80, 0)
	_piece(_tete, "MoutonTete", true)
	_laine_de(_tete, "MoutonToupet")
	_tete.add_child(_machoire)
	_machoire.position = Vector3(0.22, -0.11, 0)
	_piece(_machoire, "MoutonMachoire")
	for c: String in ["L", "R"]:
		var o := Fabrique.nuance("oeil", {"cote": 1.0 if c == "L" else -1.0, "iris": Color("e0a63a"), "arcs": Color("fff6e2")})
		o.render_priority = 1
		_piece(_tete, "MoutonOeil" + c).material_override = o
		_yeux.append(o)
		var r := Node3D.new()
		_tete.add_child(r)
		r.position = Vector3(0.150, 0.085, -0.158 if c == "L" else 0.158)
		_piece(r, "MoutonOreille" + c, true)
		_oreilles.append(r)
	for x: float in [0.26, -0.24]:
		for z: float in [0.17, -0.17]:
			var q := Node3D.new()
			_corps.add_child(q)
			q.position = Vector3(x, 0.42, z)
			_piece(q, "MoutonPatte")
			var g := Node3D.new()
			q.add_child(g)
			g.position = Vector3(0, -0.20, 0)
			_piece(g, "MoutonSabot")
			_pattes.append(q)
			_bas.append(g)
	_piece_phase()
	_n.aabb = AABB(Vector3(-1, 0, -1), Vector3(2, 2, 2))
	add_child(_n)


static func _matiere(k: String, base: Material) -> Material:
	if not _mats.has(k):
		var m: ShaderMaterial = Fabrique.nuance("laine", {"bascule": 0.30}) if k == "laine" else base.duplicate()
		m.next_pass = Fabrique.nuance("laine_contour") if k == "laine" else Fabrique.nuance("contour", {"epais": 0.8})
		_mats[k] = m
	return _mats[k]


func _piece(p: Node3D, n: String, ombre := false) -> MeshInstance3D:
	var m := Fabrique.poser(p, mailles[n], _matiere("peau", mat))
	m.visibility_range_end = 110.0
	if ombre:
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return m


func _laine_de(p: Node3D, n: String) -> void:
	var m := _piece(p, n, true)
	m.material_override = _matiere("laine", mat)
	_laines.append(m)


func _piece_phase() -> void:
	for m in _laines:
		m.set_instance_shader_parameter("phase", _h * 3.0)


## il bêle : la bouche s'ouvre avec le son
func beler(volume := -8.0, ton := 1.2) -> void:
	Sons.jouer("meuh", volume, ton)
	_bele = 0.55


func dispo() -> bool:
	return not vole and etat in ["libre", "ami"]


func sol(p: Vector3) -> Dictionary:
	return Fabrique.rayon(self, p + Vector3(0, 1.2, 0), p - Vector3(0, 4.0, 0))


func souffler(u: Vector3, f: float) -> void:
	if etat != "libre":
		return
	_v = u * 5.0 * f + Vector3(0, 6.5 * f, 0)
	vole = true
	_gonfle = 1.0
	beler(-5, randf_range(1.2, 1.5))
	Effets.gerbe(global_position + Vector3(0, 0.6, 0), 10, Color.WHITE, 0.4, 3.0, Vector3.UP, 180, -0.3, 0.9)


func _process(d: float) -> void:
	_ecarter(minf(d, 0.05))
	if _pose and not _n.is_on_screen() and not vole and etat == "libre":
		return
	d = minf(d, 0.05)
	_t -= d
	_echv += (Vector3.ONE - _ech) * 260.0 * d
	_echv *= exp(-11.0 * d)
	_ech += _echv * d
	_corps.scale = _ech.clamp(Vector3.ONE * 0.6, Vector3.ONE * 1.4)
	if vole:
		_planer(d)
	elif etat == "ami" and guide.is_valid():
		guide.call(d)
	elif etat == "libre":
		_paitre(d)
	_membres(d)
	_visage(d)
	_toison(d)


func _fermer(b: bool) -> void:
	_clos = b


# --- céder le passage
func _ecarter(d: float) -> void:
	## Pli approche : un pas de côté avant qu'il n'arrive, et jamais l'un dans l'autre
	if vole or etat not in ["libre", "ami"] or not is_visible_in_tree():
		return
	if is_instance_valid(joueur) and joueur.etat != "pose":
		_ceder(joueur.global_position, Vector3(joueur.velocity.x, 0, joueur.velocity.z), 0.40 * scale.x + 0.29, d, true)
	if _marche > 0.02 and etat == "libre":  # entre eux, ils se contournent
		for m: Mouton in get_tree().get_nodes_in_group("moutons"):
			if m != self and not m.vole and m.global_position.distance_squared_to(global_position) < 2.2:
				_ceder(m.global_position, Vector3.ZERO, 0.40 * scale.x + 0.42 * m.scale.x, d, false)


func _ceder(p: Vector3, vit: Vector3, r: float, d: float, c_est_pli: bool) -> void:
	var o := global_position
	if absf(p.x - o.x) > 3.0 or absf(p.z - o.z) > 3.0 or p.y - o.y > 1.25 * scale.x or o.y - p.y > 1.3:
		return
	# il est plus long que large : on mesure depuis le point le plus proche de son échine
	var u := global_basis.z.normalized()
	var a := clampf((p - o).dot(u), -0.30 * scale.x, 0.48 * scale.x)
	var v := o + u * a - p
	v.y = 0.0
	var l := v.length()
	var n := v / l if l > 0.02 else global_basis.x.normalized()
	if l < r:
		var reste := r - l
		if not _glisser(n, reste) and not _glisser(n.rotated(Vector3.UP, 1.0), reste) and not _glisser(n.rotated(Vector3.UP, -1.0), reste):
			if c_est_pli and joueur.etat == "libre" and not joueur.bloque:  # acculé à une barrière : c'est Pli qui contourne
				joueur.move_and_collide(-n * reste)
	elif c_est_pli and etat == "libre" and vit.length() > 2.2 and l < r + 1.25 and vit.normalized().dot(n) > 0.62:
		var w := vit.normalized().cross(Vector3.UP)
		w = w if w.dot(n) >= 0.0 else -w
		var pas := 3.4 * d
		if not _glisser(w, pas) and not _glisser(-w, pas):
			return
	else:
		return
	_but = position
	_faim = false
	_t = maxf(_t, 1.4)
	if etat == "libre":
		_marche = 1.0
		_p += d * 15.0
		_suivre(d)
	if c_est_pli and vit.length() > 1.0:
		_surprise = 1.0
		if _plainte <= 0.0 and etat == "libre":
			_plainte = randf_range(3.0, 6.0)
			_echv = Vector3(-1.6, 3.6, -1.6)
			beler(-13, randf_range(1.25, 1.55))


func _glisser(u: Vector3, l: float) -> bool:
	## un pas, s'il ne mène ni dans une barrière ni dans le vide
	var o := global_position + Vector3(0, 0.5 * scale.x, 0)
	if Fabrique.rayon(self, o, o + u * (l + 0.62 * scale.x), 3):
		return false
	var r := sol(global_position + u * (l + 0.35))
	if not r or absf(r.position.y - global_position.y) > 0.7 or r.normal.y < 0.7:
		return false
	global_position += u * l
	return true


func _planer(d: float) -> void:
	_v.y -= 2.6 * d
	_v.x *= exp(-0.7 * d)
	_v.z *= exp(-0.7 * d)
	position += _v * d
	_roule = sin(Time.get_ticks_msec() * 0.004) * 0.22
	_marche = 0.7
	_p += d * 14.0
	_pente = _pente.lerp(Vector3.UP, 4.0 * d)
	var h := Vector3(position.x - _base.x, 0, position.z - _base.z)
	if h.length() > rayon:
		position.x -= h.x * d * 1.6
		position.z -= h.z * d * 1.6
	if _v.y > 0.0:
		return
	var r := sol(global_position)
	if r and global_position.y > r.position.y + 0.02:
		return
	if r:
		global_position.y = r.position.y
	else:
		position = _base
	vole = false
	_roule = 0.0
	_but = position
	_t = 1.0
	_echv = Vector3(3.5, -6.0, 3.5)
	Effets.gerbe(global_position, 8, Color.WHITE, 0.35, 2.5, Vector3.UP, 88, 0.5, 0.6)
	Sons.jouer("pas", -8, 0.7)


func _paitre(d: float) -> void:
	if is_instance_valid(cajole) and cajole.global_position.distance_to(global_position) < 9.0:
		_but = position
	var v := _but - position
	v.y = 0
	var va := v.length() > 0.12
	_marche = move_toward(_marche, 1.0 if va else 0.0, d * 4.0)
	if va:
		position += v.normalized() * 0.75 * _marche * d
		rotation.y = lerp_angle(rotation.y, atan2(v.x, v.z), 1.0 - exp(-4.0 * d))
		_p += d * 8.5
		_faim = false
	elif _t < 0.0:
		_t = randf_range(2.5, 7.0)
		_faim = randf() < 0.65
		if randf() < 0.6:
			_partir()
	if va or not _pose:
		_suivre(d)


func _partir() -> void:
	## un coin d'herbe au hasard, si rien ne barre la route et si la pente reste douce
	var a := randf() * TAU
	var q := _base + Vector3(cos(a), 0, sin(a)) * randf() * (rayon - 1.0)
	var o := global_position + Vector3(0, 0.55, 0)
	var g: Vector3 = get_parent().global_transform * q
	var u := g - global_position
	u.y = 0.0
	for i in 3:
		var r := sol(global_position + u * (i + 1) / 3.0)
		if not r or r.normal.y < 0.80 or absf(r.position.y - global_position.y) > 0.9:
			return
	var w := u.normalized()
	for s: float in [-0.45, 0.0, 0.45]:
		var c := w.cross(Vector3.UP) * s
		if Fabrique.rayon(self, o + c, o + c + u + w * 0.9, 3):
			return
	_but = q


func _suivre(d: float) -> void:
	## les quatre pattes au sol : hauteur et inclinaison du terrain sous lui
	var r := sol(global_position)
	if not r:
		return
	var k := 1.0 if not _pose else 1.0 - exp(-14.0 * d)
	_pose = true
	global_position.y = lerpf(global_position.y, r.position.y, k)
	_pente = _pente.lerp(r.normal, 1.0 if k == 1.0 else 1.0 - exp(-6.0 * d)).normalized()


func _membres(d: float) -> void:
	_h += d
	var n := global_basis.orthonormalized().inverse() * _pente
	_corps.basis = (
		Basis(Quaternion(Vector3.UP, n.normalized()))
		* Basis.from_euler(Vector3(0, -PI / 2, 0))
		* Basis(Vector3.UP, _culbute.y)
		* Basis(Vector3.BACK, _tangue + _culbute.z)
		* Basis(Vector3.RIGHT, _roule + _culbute.x + 0.24 * sin(_h * 42.0) * _ebroue)
		* Basis.from_scale(_corps.scale)
	)
	var air := maxf(vol, 0.0)
	for i in 4:
		# le genou plie quand la patte revient vers l'avant
		var f := _p + (0.0 if i in [0, 3] else PI)
		var z := 0.55 * sin(f) * _marche
		var g := -0.85 * maxf(cos(f), 0.0) * _marche
		if air > 0.01:
			var q := _pose_vol(i)
			z = lerpf(z, q.x, air)
			g = lerpf(g, q.y, air)
		_pattes[i].rotation.z = z
		_bas[i].rotation.z = g
	# en culbute, il tourne autour de son ventre et non de ses sabots
	var ventre := Vector3(0, 0.66, 0)
	var k := _corps.basis.orthonormalized() * ventre
	var c := clampf(absf(_culbute.x) + absf(_culbute.z) + absf(_tangue), 0.0, 1.0)
	_corps.position = (ventre - k) * c
	_corps.position.y += 0.030 * absf(sin(_p)) * _marche * (1.0 - air) + 0.004 * sin(_h * 1.7)
	_broute = move_toward(_broute, 1.0 if _faim and etat != "calin" and not vole and air < 0.1 else 0.0, d * 1.6)
	var b := smoothstep(0.0, 1.0, _broute)
	var pres := Vector3.INF
	if is_instance_valid(joueur) and joueur.global_position.distance_to(global_position) < 5.0:
		pres = _corps.global_transform.affine_inverse() * (joueur.global_position + Vector3(0, 0.85, 0)) - Vector3(0.55, 0.85, 0)
	if etat == "libre":
		var y := 0.25 * sin(Time.get_ticks_msec() * 0.0006 + _base.x)
		if pres.is_finite() and pres.x > -0.6:  # il suit des yeux celui qui passe
			y = clampf(atan2(-pres.z, pres.x), -0.75, 0.75)
		_cou = _cou.lerp(Vector3(0, y * (1.0 - b), 0), 1.0 - exp(-4.0 * d))
	_tete.rotation = Vector3(
		_cou.x,
		_cou.y,
		_cou.z - b * (0.72 + 0.07 * sin(Time.get_ticks_msec() * 0.011)) + 0.06 * sin(_p * 2.0) * _marche * (1.0 - air) - 0.55 * _tangue * air + 0.10 * _bele
	)
	_tete.position.y = 0.80 - 0.20 * b
	# les yeux vont là où il regarde
	var r := Vector2(0.35 * sin(_h * 0.7) * sin(_h * 0.31), 0.0)
	if pres.is_finite():
		var w := Basis.from_euler(_tete.rotation).inverse() * pres
		if w.x > 0.0:
			r = Vector2(clampf(w.z / w.x, -1.0, 1.0), clampf(w.y / maxf(w.x, 0.5), -0.8, 0.8))
	_regard = _regard.lerp(r, 1.0 - exp(-9.0 * d))


func _visage(d: float) -> void:
	_surprise = move_toward(_surprise, 0.0, d * 1.5)
	_plainte -= d
	_cligne -= d
	if _cligne < -0.14:
		_cligne = randf_range(1.5, 5.0) if randf() > 0.2 else 0.12
	var ferme := 1.0 - absf(_cligne / 0.07 + 1.0) if _cligne < 0.0 else 0.0
	var ravi := _clos or somme or (_tour != "" and _tour != "salut")
	_joie = move_toward(_joie, 1.0 if ravi else 0.0, d * 9.0)
	_peur = move_toward(_peur, 1.0 if vole else _surprise * 0.7, d * 6.0)
	for o in _yeux:
		o.set_shader_parameter("ferme", clampf(ferme, 0.0, 1.0))
		o.set_shader_parameter("joie", smoothstep(0.35, 0.65, _joie))
		o.set_shader_parameter("dort", 1.0 if somme else 0.0)
		o.set_shader_parameter("peur", _peur)
		o.set_shader_parameter("regard", _regard)
	# il mâche son herbe, rumine un moment, et ouvre la bouche pour bêler
	_bele = move_toward(_bele, 0.0, d)
	_mache = move_toward(_mache, 1.0 if _broute > 0.5 else 0.0, d * (2.0 if _broute > 0.5 else 0.25))
	var ouvre := maxf(smoothstep(0.0, 0.25, _bele) * 0.42, 0.34 if vole else 0.10 * vol)
	var m := _mache * (0.5 + 0.5 * sin(_h * 9.0))
	_machoire.rotation.z = -ouvre - 0.13 * m
	_machoire.position.z = 0.016 * sin(_h * 9.0 + 1.2) * _mache
	# les oreilles : un ressort, un frémissement de temps en temps
	_tic -= d
	if _tic < 0.0:
		_tic = randf_range(1.2, 4.5)
		_tic_o = randi() % 2
	var frem := 0.38 * sin(_tic * 44.0) if _tic < 0.26 and not somme else 0.0
	var but := -0.12 + 0.55 * _surprise - 0.28 * _joie * (1.0 - vol) + 0.15 * sin(_p * 2.0) * _marche * (1.0 - vol) - 0.35 * _broute
	_orev += ((but - _ore) * 170.0 - _elan.y * 260.0) * d
	_orev *= exp(-9.0 * d)
	_ore = clampf(_ore + _orev * d, -1.0, 1.1)
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		var a := _ore + (frem if i == _tic_o else 0.0)
		_oreilles[i].rotation = Vector3(s * (a + 0.10 * vol * sin(_h * 19.0 + i)), s * (0.95 * vol + 0.25 * _joie), 0)
	# la queue frétille quand il est content
	var gai := clampf(_joie + vol * 0.6 + (0.8 if etat == "ami" and _marche > 0.1 else 0.0) + (0.7 if fmod(_h, 6.0) < 0.9 else 0.0), 0.0, 1.0)
	_queue.rotation = Vector3(0, 0.55 * sin(_h * 17.0) * gai, 0.25 * vol)


func _toison(d: float) -> void:
	## la laine a du poids : elle traîne au départ, déborde à l'arrêt, puis se calme
	var v := Vector3.ZERO
	if _avant.is_finite() and d > 0.0:
		v = ((global_position - _avant) / d).limit_length(12.0)
	_avant = global_position
	var l := _corps.global_basis.orthonormalized().inverse() * v
	var but := (-l * 0.016 * Vector3(1.0, 1.2, 1.0) + Vector3(0, 0.012 * sin(_p * 2.0) * _marche, 0)).limit_length(0.085)
	_elanv += (but - _elan) * 210.0 * d
	_elanv *= exp(-7.5 * d)
	_elan = (_elan + _elanv * d).limit_length(0.12)
	_gonfle = lerpf(_gonfle, -0.25 * vol + 0.4 * _surprise, 1.0 - exp(-3.0 * d))
	_ebroue = move_toward(_ebroue, 0.0, d * 1.6)
	var g := _gonfle + 0.9 * _ebroue
	for i in _laines.size():
		_laines[i].set_instance_shader_parameter("elan", _elan if i == 0 else _elan * 0.5)
		_laines[i].set_instance_shader_parameter("gonfle", g if i == 0 else g * 0.5)


# --- le vol en héros
func _equiper() -> void:
	_cape = CapeMouton.new()
	_corps.add_child(_cape)
	_lunettes = Node3D.new()
	_tete.add_child(_lunettes)
	_piece(_lunettes, "MoutonLunettes")
	var v := StandardMaterial3D.new()
	v.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	v.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	v.albedo_color = Color(0.72, 0.93, 1.0, 0.26)
	v.render_priority = 2
	_piece(_lunettes, "MoutonVerres").material_override = v


func _pose_vol(i: int) -> Vector2:
	## hanche et genou de chaque patte en vol ; 0 et 1 devant, 2 et 3 derrière
	var t := _h * 5.0
	match _tour:
		"brasse":  # il nage dans le vide
			var a := _tour_t * 9.0 + (0.0 if i in [0, 3] else PI)
			return Vector2((1.0 if i < 2 else -0.9) + 0.75 * sin(a), -0.5 - 0.5 * cos(a))
		"salut":
			if i == 1:
				return Vector2(1.9 + 0.35 * sin(_tour_t * 15.0), 0.4)
	if i == 0:
		return Vector2(1.52 + 0.04 * sin(t), 0.02)  # le poing en avant
	if i == 1:
		return Vector2(0.75, -1.75)
	return Vector2(-1.32 + 0.10 * sin(t + i * 2.0), -0.18 - 0.10 * sin(t * 1.3 + i))


## appelé à chaque image par son compagnon ; haut : il doit voler ; montee : sa vitesse vers le haut
func heros(d: float, haut: bool, montee: float, vitesse: float, drap: String) -> void:
	_vt = _vt + d if haut else 0.0
	if haut and _vt > 0.22 and vol <= 0.0:
		if not _cape:
			_equiper()
		_cape.vetir(drap)
		_tour = "vrille"
		_tour_t = 0.0
		vol = 0.01
		_gonfle = 1.6
		_echv = Vector3(-3.0, 6.0, -3.0)
		beler(-6, 1.5)
		Sons.jouer("souffle", -12, 1.5)
		Effets.gerbe(global_position + Vector3(0, 0.9, 0), 14, Color.WHITE, 0.4, 3.0, Vector3.UP, 180, -0.2, 0.8)
	if vol <= 0.0:
		return
	var rentre := not haut
	vol = move_toward(vol, 0.0 if rentre else 1.0, d * 3.2)
	# la cape jaillit et claque, puis les lunettes tombent sur les yeux
	var s := _cape.sortie
	_cape.sortie = move_toward(s, 0.0, d * 3.6) if rentre else lerpf(s, 1.0 + 0.16 * exp(-_vt * 2.2) * sin(_vt * 13.0), 1.0 - exp(-9.0 * d))
	_cape.allure = lerpf(_cape.allure, clampf(vitesse / 9.0, 0.0, 1.0), 1.0 - exp(-4.0 * d))
	_cape.animer(d)
	var l := smoothstep(0.45, 0.75, _vt) if not rentre else vol
	_lunettes.visible = vol > 0.05 and (l > 0.0 or _vt > 0.25)
	_lunettes.scale = Vector3.ONE * maxf(minf(l * 1.6, 1.0), 0.02)
	_lunettes.position = Vector3(-0.03, 0.10, 0) * (1.0 - l)
	_tangue = lerpf(_tangue, clampf(montee * 0.075, -0.75, 0.6) * vol, 1.0 - exp(-5.0 * d))
	# de temps en temps, une figure
	_tour_t += d
	_culbute = Vector3.ZERO
	match _tour:
		"vrille":
			_culbute.x = TAU * smoothstep(0.0, 1.0, _tour_t / 0.75)
			_finir(0.75, rentre)
		"looping":
			_culbute.z = TAU * smoothstep(0.0, 1.0, _tour_t / 1.0)
			_finir(1.0, rentre)
		"brasse":
			_finir(2.2, rentre)
		"salut":
			_finir(1.5, rentre)
		_:
			if _tour_t > 2.6 and not rentre:
				_tour = ["vrille", "looping", "brasse", "salut"].pick_random()
				_tour_t = 0.0
				if _tour == "salut":
					beler(-10, 1.4)
	if rentre and vol <= 0.0:  # il replie tout, rebondit et s'ébroue
		_cape.sortie = 0.0
		_cape.animer(0.0)
		_lunettes.visible = false
		_tour = ""
		_culbute = Vector3.ZERO
		_tangue = 0.0
		_ebroue = 1.0
		_echv = Vector3(3.5, -6.5, 3.5)
		Effets.gerbe(global_position + Vector3(0, 0.3, 0), 10, Color.WHITE, 0.35, 2.2, Vector3.UP, 90, 0.4, 0.6)
		Sons.jouer("rebond", -15, 1.4)


func _finir(duree: float, rentre: bool) -> void:
	if _tour_t > duree or (rentre and _tour in ["brasse", "salut"]):
		_tour = ""
		_tour_t = randf_range(-1.8, 1.0)


# --- la caresse
func _laine(x: float, y: float, cote: float) -> Vector3:
	## le point de la toison à cette hauteur et à cette place, vu du côté du renard (repère du corps)
	var z := 0.95
	for i in 12:
		var m := 9.0
		for b: Vector4 in LAINE:
			m = minf(m, Vector3(x - b.x, y - b.y, z * cote - b.z).length() - b.w)
		if m < 0.004:
			break
		z -= m
	return Vector3(x, y, (z + 0.035) * cote)  # les boucles dépassent un peu de ces boules


func _libre(u: Vector3, s: float) -> bool:
	## la place de Pli, d'une épaule à l'autre
	var o := global_position + Vector3(0, 0.6, 0)
	var l := u.cross(Vector3.UP) * 0.26
	for c: Vector3 in [Vector3.ZERO, l, -l]:
		if Fabrique.rayon(self, o + c, o + c + u * (0.51 * s + 0.75), 3):
			return false
	return not sol(global_position + u * (0.51 * s + 0.35)).is_empty()


func _cache(mi: Vector3, o: Vector3) -> bool:
	for m: Mouton in get_tree().get_nodes_in_group("moutons"):
		if (
			m != self
			and m.global_position.distance_to(global_position) < 9.0
			and (
				Geometry3D.get_closest_point_to_segment(m.global_position + Vector3(0, 0.6, 0), mi, o).distance_to(
					m.global_position + Vector3(0, 0.6, 0)
				)
				< 0.95
			)
		):
			return true
	## rien entre la caméra et eux, pas même une barrière
	for y: float in [-0.35, -0.12, 0.1, 0.35, 0.6]:
		for l: float in [-0.55, 0.0, 0.55]:
			var c := (o - mi).cross(Vector3.UP).normalized() * l + Vector3(0, y, 0)
			if Fabrique.rayon(self, o, mi + c, 3):
				return true
	return false


func calin(j: Joueur, cam: CameraJeu) -> void:
	var avant := etat
	etat = "calin"
	cajole = self
	j.bloque = true
	_marche = 0.0
	_faim = false
	_but = position
	j.velocity = Vector3.ZERO
	var s := scale.x
	var pli := j.pli
	var u := j.global_position - global_position
	u.y = 0
	u = u.normalized() if u.length() > 0.05 else global_basis.x.normalized()
	# en pente, Pli se met à la même hauteur que lui plutôt qu'au-dessus ou au-dessous ; et jamais dans un tronc ou une barrière
	var gr := Vector3(_pente.x, 0, _pente.z)
	var places: Array[Vector3] = [u]
	if gr.length() > 0.10:
		var c := gr.normalized().cross(Vector3.UP)
		if c.dot(u) < 0.0:
			c = -c
		places = [c, -c, u]
	for k: float in [0.6, -0.6, 1.2, -1.2, 1.9, -1.9, PI]:
		places.append(u.rotated(Vector3.UP, k))
	for q in places:
		if _libre(q, s):
			u = q
			break
	# il présente le flanc le plus proche ; Pli vient se placer contre lui
	var f := u.cross(Vector3.UP)
	if f.dot(global_basis.z) < 0.0:
		f = -f
	var cap0 := rotation.y
	var cap1 := cap0 + wrapf(atan2(f.x, f.z) - global_rotation.y, -PI, PI)
	var cote := 1.0 if u.dot(f.cross(Vector3.UP)) > 0.0 else -1.0
	var ici := j.global_position
	var la := global_position + u * (0.51 * s + 0.35) + f * 0.10 * s
	var r := sol(la)
	if r:
		la.y = r.position.y
	var jc := j._cap
	var jc1 := jc + wrapf(atan2(-u.x, -u.z) - jc, -PI, PI)
	var mi := (la + global_position) * 0.5 + Vector3(0, 0.62, 0)
	var haut := Vector3(0, 0.8, 0)
	for q: Vector3 in [
		f * 2.35 + u * 0.75,
		f * 2.0 - u * 1.3,
		f * 1.75 + u * 0.55,
		haut + f * 2.0 + u * 0.5,
		haut + f * 1.8 - u * 0.9,
		u * 2.3 + f * 1.5,
		haut + u * 1.6 + f * 1.5,
		-f * 2.35 + u * 0.75,
		-f * 2.0 - u * 1.3,
		haut - f * 1.9 + u * 0.4
	]:
		# toujours au-dessus des herbes, même quand le terrain monte derrière elle
		var o := mi + q + Vector3(0, 0.55, 0)
		var so := Fabrique.rayon(self, Vector3(o.x, mi.y + 5.0, o.z), Vector3(o.x, mi.y - 4.0, o.z), 1)
		if so:
			o.y = maxf(o.y, so.position.y + 0.85)
		if o.y > mi.y + 2.4 or _cache(mi, o + (o - mi) * 0.10):
			continue
		cam.filmer(o, mi)
		cam.fixe_fov = 46.0
		break
	var fondu := cam.fondu
	cam.fondu = 1.9
	var t := 0.0
	var pas := 0
	var fin := 4.3
	pli.caresse.tourne = 0.0
	var gratte := 0.0
	j.forcee = "marche"
	beler(-9, 1.05 / sqrt(s))
	# à hauteur d'épaule du renard, même sur une pente ; il avance d'un rien si sa main ne touche pas encore
	var cy := clampf((la.y + 0.60 - global_position.y) / s, 0.50, 0.92)
	var avance := 0.0
	var devant := false
	var tous := pli.caresse.buts
	while t < fin:
		await get_tree().process_frame
		if not is_inside_tree() or not is_instance_valid(j):
			return
		var d := minf(get_process_delta_time(), 0.05)
		t += d
		var a := smoothstep(0.0, 0.42, t)
		rotation.y = lerpf(cap0, cap1, a)
		_marche = 0.6 * sin(clampf(t / 0.42, 0.0, 1.0) * PI)
		_p += d * 9.0
		if t < 0.6:
			j.global_position = Vector3(lerpf(ici.x, la.x, a), lerpf(ici.y, la.y, a), lerpf(ici.z, la.z, a))
			j._cap = lerpf(jc, jc1, a)
			j.velocity = Vector3.ZERO
		if t > 0.40:
			j.forcee = "caresse"
			pli.caresse.actif = true
			pli.visage.humeur = "joie"
		if t > 0.5:
			_suivre(d)
		if t > 0.65 and t < fin - 0.3 and avance < 0.26:
			var da := clampf(pli.caresse.manque * 5.0 * d, 0.0, 0.5 * d)
			avance += da
			j.global_position -= u * da
		# trois longues caresses de l'épaule vers le dos, puis on gratte derrière la tête à deux pattes
		var w := (t - 0.55) / 0.95
		var tour := int(maxf(w, 0.0))
		var x := fposmod(w, 1.0) if w > 0.0 else 0.0
		gratte = smoothstep(3.25, 3.5, t)
		var glisse := smoothstep(0.0, 0.68, x)
		var retour := smoothstep(0.68, 1.0, x)
		var g := glisse - retour
		var appui := sin(clampf(x / 0.68, 0.0, 1.0) * PI) * (1.0 - gratte) * clampf(w * 4.0, 0.0, 1.0)
		devant = pli.global_basis.x.dot(f) > 0.0  # la patte gauche est-elle du côté de la tête ?
		var mil := -0.02 if devant else 0.20
		var vite := t * 21.0
		var mx := lerpf(lerpf(mil + 0.14 / s, mil - 0.14 / s, g), mil + 0.05 + 0.035 * sin(vite), gratte)
		var main := _laine(mx, cy + 0.05 * sin(g * PI) + 0.03 * gratte * cos(vite), cote)
		main.z += cote * (0.07 * sin(retour * PI) * (1.0 - gratte) - 0.025 * appui)
		var autre := _laine(
			lerpf(0.26 if devant else 0.0, (0.24 if devant else 0.02) - 0.035 * sin(vite), gratte),
			cy - 0.07 + 0.03 * gratte * sin(vite),
			cote
		)
		tous[1] = _corps.global_transform * main
		tous[0] = _corps.global_transform * autre
		pli.caresse.tourne = (0.55 if devant else -0.55) * a
		pli.caresse.penche = (-0.20 if devant else 0.20) + 0.08 * sin(t * 6.6)
		# lui se tourne vers Pli, ferme les yeux et s'appuie contre la main
		var b := smoothstep(0.30, 0.95, t)
		_cou = Vector3(cote * (0.24 * b + 0.10 * sin(t * 6.6) * b), -cote * 0.85 * b, (0.16 + 0.05 * sin(t * 3.3)) * b)
		_roule = cote * (0.07 * b + 0.045 * appui + 0.03 * gratte * sin(vite))
		_fermer(t > 0.75 and t < fin - 0.35)
		_ech = _ech.lerp(
			(
				Vector3(1.0 + 0.03 * appui, 1.0 + 0.035 * appui, 1.0 - 0.075 * appui)
				+ Vector3(0.02, -0.02, 0.02) * gratte * sin(vite)
			),
			1.0 - exp(-12.0 * d)
		)
		if w > 0.0 and tour >= pas and tour < 3:
			pas += 1
			Sons.jouer("souffle", -19, 0.62, 0.05)
			_coeur(_corps.global_transform * Vector3(0.45, 1.12, 0), pas)
			Effets.gerbe(tous[1], 3, Color.WHITE, 0.10, 0.6, u, 60, -0.1, 0.8)
		elif gratte > 0.5 and pas == 3:
			pas = 4
			beler(-7, 1.22 / sqrt(s))
			for i in 4:
				_coeur(_corps.global_transform * Vector3(0.35 - 0.22 * i, 1.15, 0.12 * (i % 2)), i + 1, 0.10 * i)
		if (
			t > 1.3
			and t < fin - 0.4
			and (Input.get_vector("gauche", "droite", "avant", "arriere").length() > 0.4 or Input.is_action_just_pressed("saut"))
		):
			fin = t + 0.25
	# un petit bond de joie, et chacun reprend sa route
	pli.caresse.actif = false
	j.forcee = ""
	cam.fixe = false
	cam.fondu = fondu
	pli.visage.pendant("joie", 1.2)
	j.bloque = false
	_echv = Vector3(-2.0, 4.0, -2.0)
	Sons.jouer("rebond", -16, 1.5)
	var tw := create_tween().set_parallel()
	tw.tween_method(func(x: float): _corps.position.y = 0.30 * sin(x * PI), 0.0, 1.0, 0.36)
	tw.tween_method(
		func(k: float):
			_cou *= k
			_roule *= k,
		1.0,
		0.0,
		0.5
	)
	await tw.finished
	_roule = 0.0
	etat = avant
	cajole = null
	caresse_finie.emit(self)
	_t = randf_range(1.5, 3.0)
	_faim = true


signal caresse_finie(m: Mouton)
static var cajole: Mouton  # pendant ce temps les autres broutent sur place, sans passer devant la caméra
static var _mc: ArrayMesh


func _coeur(p: Vector3, i: int, retard := 0.0) -> void:
	coeur(get_parent(), p, i, retard)


static func coeur(parent: Node, p: Vector3, i: int, retard := 0.0) -> void:
	if not _mc:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for q: Array in [[1.28, -0.01, Color("fff6e2")], [1.0, 0.01, Color("ff5f86")]]:
			for k in 28:
				for a: float in [-1.0, k * TAU / 28.0, (k + 1) * TAU / 28.0]:
					st.set_color(q[2])
					st.set_normal(Vector3.BACK)
					st.add_vertex(
						(
							Vector3(0, 0.0, q[1])
							if a < 0.0
							else (
								(
									Vector3(
										16.0 * pow(sin(a), 3.0),
										13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a) + 2.0,
										0
									)
									* 0.0062
									* q[0]
								)
								+ Vector3(0, 0, q[1])
							)
						)
					)
		_mc = st.commit()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.billboard_keep_scale = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var c := Fabrique.poser(parent, _mc, m)
	c.global_position = p
	c.scale = Vector3.ONE * 0.01
	var o := p
	var tw := c.create_tween()
	tw.tween_interval(maxf(retard, 0.001))
	tw.tween_method(
		func(x: float):
			c.global_position = o + Vector3(0.10 * sin(x * 7.0 + i * 2.0), 0.75 * x, 0)
			c.scale = Vector3.ONE * maxf(1.25 * smoothstep(0.0, 0.18, x) * (1.0 - smoothstep(0.72, 1.0, x)), 0.01),
		0.0,
		1.0,
		1.25
	)
	tw.tween_callback(c.queue_free)
