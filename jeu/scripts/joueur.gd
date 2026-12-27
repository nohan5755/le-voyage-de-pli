class_name Joueur extends CharacterBody3D
## Déplacements de Pli : course nerveuse, saut tolérant, planer, grappin, coups de cape, esquive
signal vie_changee
signal coup_porte
signal repousse
const VITESSE := 6.4  ## course, en mètres par seconde
const MARCHE := 2.4  ## pas tranquille
const SAUT := 9.4  ## élan du saut
const G_MONTE := 23.0  ## gravité pendant la montée
const G_TOMBE := 34.0  ## gravité pendant la chute, plus forte : le saut paraît vif
const PORTEE := 17.0  ## longueur du grappin
var pli: Pli
var cam: CameraJeu
var etat := "libre"  ## ce que fait Pli : libre, attaque, esquive, tracte, bond, pique, parade, aie, scene…
var plane := false  ## cape ouverte
var bloque := false  ## le joueur n'a pas la main (menu, dialogue)
var vie := 5
var vie_max := 5
var _t := 0.0  ## temps passé dans l'état en cours
var _coyote := 0.0  ## délai de grâce pour sauter juste après un bord
var _tampon := 0.0  ## saut demandé un peu trop tôt, gardé en mémoire
var _cap := PI  ## direction du corps, en radians
var _anim_t := 0.0
var _combo := 0  ## numéro du coup de cape, de 1 à 3
var _combo_t := 0.0  ## temps restant pour enchaîner
var _file := false  ## coup suivant déjà demandé
var _touches := []  ## ennemis déjà frappés par ce coup
var _invinc := 0.0  ## invincible pendant ce temps
var _froid := 0.0  ## attente avant la prochaine esquive
var _dir := Vector3.ZERO  ## direction voulue par le joueur
var _air := false  ## était en l'air à l'image précédente
var _sur := Vector3.ZERO  ## dernier endroit sûr, où l'on revient après une chute
var _sur_t := 0.0
var _pas := 0.0  ## distance depuis le dernier bruit de pas
var _ech := Vector3.ONE  ## étirement et écrasement du corps
var _echv := Vector3.ZERO  ## vitesse de cet étirement
var _ombre: MeshInstance3D
var _repos := 0.0  ## temps sans bouger
var _penche := 0.0  ## inclinaison dans les virages
var anneau: Node3D  ## anneau du grappin visé
var _cible: Node3D
var ennemis: Array = []  ## tout ce qui peut être frappé
var anneaux: Array = []  ## tout ce qui peut être accroché
var champignons: Array = []  ## tout ce qui fait rebondir
var _arret := 0.0  ## image figée un instant à l'impact d'un coup
var _plane_t := 0.0  ## temps passé à planer
var _vise := Vector3.ZERO


func _ready() -> void:
	collision_layer = 4
	collision_mask = 3
	floor_max_angle = deg_to_rad(52)
	floor_snap_length = 0.35
	motion_mode = MOTION_MODE_GROUNDED
	process_priority = 0
	Fabrique.loger(self, Fabrique.capsule(0.27, 1.05), Vector3(0, 0.53, 0))
	pli = Pli.new()
	add_child(pli)
	pli.rotation.y = _cap
	_ombre = MeshInstance3D.new()
	_ombre.mesh = Fabrique.nappe(Vector2(0.9, 0.9))
	_ombre.material_override = Fabrique.nuance("ombre")
	_ombre.top_level = true
	add_child(_ombre)
	_sur = global_position


func entree() -> Vector3:
	if bloque:
		if not guide.is_finite() or not is_on_floor():
			return Vector3.ZERO
		var g := guide - global_position
		g.y = 0
		var l := g.length()
		if l < 0.12:
			guide = Vector3.INF
			return Vector3.ZERO
		return g / l * clampf(l * 0.55, 0.16, 0.42)
	var v := Input.get_vector("gauche", "droite", "avant", "arriere")
	return Basis(Vector3.UP, cam.lacet) * Vector3(v.x, 0, v.y)


func _unhandled_input(e: InputEvent) -> void:
	if bloque:
		return
	if proie and (e.is_action_pressed("souffler") or e.is_action_pressed("ecraser") or plane and e.is_action_pressed("frapper")):
		bondir(proie)
	elif e.is_action_pressed("souffler"):
		_f_presse()
	elif e.is_action_pressed("frapper"):
		piquer() if plane and peut_piquer else frapper()
	elif e.is_action_pressed("crochet"):
		accrocher() if anneau and not _menace() or not peut_parer else lever()
	elif e.is_action_pressed("esquive"):
		esquiver()
	elif e.is_action_pressed("saut"):
		_tampon = 0.14
	elif e.is_action_pressed("glisser"):
		glisser()
	elif e.is_action_pressed("ecraser") and plane and peut_piquer:
		piquer()
	elif e.is_action_pressed("ecraser"):
		ecraser()
	elif is_on_floor() and etat == "libre":
		for k in 8:
			if e.is_action_pressed("emote%d" % (k + 1)):
				emote.emit(k)
		if Jeu.croix(e) >= 0:
			emote.emit(Jeu.croix(e) + (4 if Input.is_action_pressed("ecraser") else 0))


func _f_presse() -> void:
	## F fait tout : au sol la bourrasque, en vol le piqué, en l'air l'écrasement
	if plane and peut_piquer:
		piquer()
	elif _peut_ecraser():
		ecraser()
	else:
		_vouloir_vent()


func _peut_ecraser() -> bool:
	## assez haut pour écraser ; juste avant de toucher le sol, F reste une bourrasque
	return (
		not is_on_floor()
		and _coyote <= 0.0
		and etat in ["libre", "attaque"]
		and not (velocity.y < 0.0 and test_move(global_transform, Vector3(0, -0.55, 0)))
	)


func ecraser() -> void:
	if is_on_floor() or etat not in ["libre", "attaque"]:
		return
	_etat("pilonne")
	plane = false
	pli.cape.forme = "libre"
	velocity = Vector3(0, 3.2, 0)
	pli.jouer("pilonne", 0.05, 1.0, true)
	Sons.jouer("souffle", -6, 0.8)


func _etat(e: String) -> void:
	if etat == "pose" and e != "pose":
		collision_layer = 4
		_repos = 0.0
	if etat in ["pique", "bond"] and e != etat:
		pli.cape.vent = Vector3.ZERO
	if etat == "glisse" and e != "glisse":
		floor_max_angle = deg_to_rad(52)
		floor_snap_length = 0.35
		floor_stop_on_slope = true
		_pente = Vector3.UP
		pli.cape.forme = "libre"
		pli.cape.vent = Vector3.ZERO
		Sons.tenir("glisse", 0.0)
	if etat == "charge" and e != "charge":
		pli.cape.material_override.set_shader_parameter("gonfle", 0.0)
	etat = e
	_t = 0.0


func _fumee(d: float) -> void:
	if pli.drap == "cauchemar" and Vector2(velocity.x, velocity.z).length() > 3.0 and randf() < d * 14.0:
		Effets.gerbe(
			global_position - _face() * 0.35 + Vector3(0, randf_range(0.2, 0.7), 0),
			1,
			Color("a86be8"),
			0.34,
			0.6,
			Vector3.UP,
			60,
			-0.5,
			0.8
		)


func pousser_ech(v: Vector3) -> void:
	_ech = v


func _process(d: float) -> void:
	d = minf(d, 0.05)
	if _arret > 0.0:
		_arret -= d
		pli.anim.speed_scale = 0.05
		cam.suivre(d)
		if _arret <= 0.0:
			pli.anim.speed_scale = 1.0
		return
	if marionnette:
		_scene(d)
		return
	if etat == "pose":
		_rester(d)
		return
	_t += d
	_tampon -= d
	_coyote -= d
	_combo_t -= d
	_invinc -= d
	_froid -= d
	_veut_vent -= d
	_dir = entree()
	var sol := is_on_floor()
	if sol:
		_coyote = 0.12
	match etat:
		"libre":
			_libre(d, sol)
		"attaque":
			_attaque(d, sol)
		"esquive":
			var k := 1.0 - clampf(_t / 0.40, 0, 1)
			var v := _vise * lerpf(5.5, 11.5, k)
			velocity.x = v.x
			velocity.z = v.z
			velocity.y -= G_TOMBE * d
			if _tampon > 0.0 and _t > 0.12 and _coyote > 0.0:
				_sauter()
			elif _t > 0.38:
				_etat("libre")
				_froid = 0.12
		"charge":
			_charger(d, sol)
		"bourrasque":
			velocity.y -= G_TOMBE * 0.6 * d
			velocity.x *= exp(-9.0 * d)
			velocity.z *= exp(-9.0 * d)
			_etat("libre") if _t > 0.40 or (_t > 0.16 and _tampon > 0.0) else null
		"bouclier":
			_parade(d, sol)
		"pique":
			_piquer(d)
		"bond":
			_bondir(d)
		"lance":
			velocity = velocity.lerp(Vector3.ZERO, 1.0 - exp(-14.0 * d))
			_tirer() if _t > 0.13 else null
		"tracte":
			_tracte(d)
		"pilonne":
			_pilonne(d, sol)
		"glisse":
			_glisser(d, sol)
		"ecrase":
			velocity = Vector3(0, -2, 0)
			_etat("libre") if _t > 0.34 or (_t > 0.12 and _tampon > 0.0) else null
		"touche":
			velocity.y -= G_TOMBE * d
			velocity.x *= exp(-3.0 * d)
			velocity.z *= exp(-3.0 * d)
			_etat("libre") if _t > 0.42 else null
	var vy := velocity.y
	move_and_slide()
	var s2 := is_on_floor()
	if s2 and _air and etat != "tracte":
		_atterrir(vy)
	_air = not s2
	if s2 and plane:
		_fin_plane()
	_champignons()
	_securite(d)
	_visuel(d)
	cam.suivre(d)
	RenderingServer.global_shader_parameter_set("joueur", global_position)
	_viser_anneau()
	_viser_proie(d)
	_fumee(d)


func _deplacer(d: float, sol: bool, vmax: float) -> void:
	var h := Vector3(velocity.x, 0, velocity.z)
	var but := _dir * vmax
	var a := 0.0
	if _dir.length() > 0.05:
		a = 52.0 if sol else 21.0
		if sol and h.dot(but) < 0.0:
			a = 90.0
	else:
		a = 58.0 if sol else 11.0
	h = h.move_toward(but, a * d)
	velocity.x = h.x
	velocity.z = h.z
	if _dir.length() > 0.05:
		_tourner(atan2(_dir.x, _dir.z), d, 15.0 if sol else 8.0)


func _tourner(c: float, d: float, v: float) -> void:
	var e := wrapf(c - _cap, -PI, PI)
	_penche = lerpf(_penche, clampf(-e * 0.55, -0.30, 0.30), 1.0 - exp(-9.0 * d))
	_cap = wrapf(_cap + e * (1.0 - exp(-v * d)), -PI, PI)


func _libre(d: float, sol: bool) -> void:
	var tient := Input.is_action_pressed("saut") and not bloque
	if _tampon > 0.0 and _coyote > 0.0:
		_sauter()
		sol = false
	elif not sol and tient and velocity.y < 1.0 and not plane and _coyote <= 0.0 and peut_planer:
		plane = true
		_plane_t = 0.0
		velocity.y = maxf(velocity.y, -1.0)
		pli.cape.forme = "voile"
		pousser_ech(Vector3(0.88, 1.16, 0.88))
		Sons.jouer("voile", -4)
	if plane and not tient:
		_fin_plane()
	if plane:
		_plane_t += d
		var m := _montee()
		velocity.y = move_toward(velocity.y, -1.55 if m <= 0.0 else m, (26.0 if velocity.y < -1.55 or m > 0.0 else 14.0) * d)
		porte = move_toward(porte, 0.0, d * 2.6)
		_deplacer(d, false, 7.4 + porte)
		if rafale > 0.05:  # le grand vent pousse la cape vers l'est, et retient la chute
			velocity += Vector3(1.0, 0, 0.35).normalized() * 9.0 * rafale * d
			velocity.y = maxf(velocity.y, -1.55 + 0.75 * rafale)
	else:
		if sol:
			porte = 0.0
		if _veut_vent > 0.0 and sol and not bloque:
			_veut_vent = 0.0
			_etat("charge")
			_charge = 0.0
			pli.jouer("charge", 0.12)
			pli.cape.forme = "charge"
			pli.visage.pendant("effort", 0.8)
			Sons.jouer("charge", -7, 1.0, 0.0)
			return
		velocity.y -= (
			(G_MONTE if velocity.y > 0.0 and (tient or _ressort > 0.0) else (G_TOMBE * 1.25 if velocity.y > 0.0 else G_TOMBE)) * d
		)
		velocity.y = maxf(velocity.y, -24.0)
		_deplacer(d, sol, VITESSE)


func _montee() -> float:
	## courants d'air : [base, rayon, hauteur, au rythme de la respiration ?]
	for c in courants:
		var v: Vector3 = global_position - c[0]
		if v.y > -1.0 and v.y < c[2] and Vector2(v.x, v.z).length() < c[1] and (not c[3] or respire.call() > -0.25):
			return 6.5 * clampf((c[2] - v.y) * 0.5, 0.15, 1.0)
	return 0.0


func _fin_plane() -> void:
	plane = false
	pli.cape.forme = "libre"


func _sauter() -> void:
	_tampon = 0.0
	_coyote = 0.0
	velocity.y = SAUT
	_etat("libre")
	pli.cape.forme = "libre"
	pousser_ech(Vector3(0.80, 1.28, 0.80))
	pli.jouer("saut", 0.04, 1.0, true)
	_anim_t = 0.26
	Sons.jouer("saut", -7)
	Effets.gerbe(global_position, 7, Color("fff3d8"), 0.20, 2.2, Vector3.UP, 85.0, 1.0, 0.4)


func _atterrir(vy: float) -> void:
	if etat == "pilonne":
		return
	if vy < -5.0:
		var f := clampf(-vy / 20.0, 0.25, 1.0)
		pousser_ech(Vector3(1.0 + 0.30 * f, 1.0 - 0.36 * f, 1.0 + 0.30 * f))
		Sons.jouer("reception", -14 + 8 * f)
		Effets.gerbe(global_position, int(6 + 8 * f), Color("fff3d8"), 0.18 + 0.12 * f, 2.6, Vector3.UP, 88.0, 0.6, 0.45)
		if etat == "libre" and _dir.length() < 0.1:
			pli.jouer("reception", 0.03, 1.0, true)
			_anim_t = 0.24


func rebondir(v: float) -> void:
	velocity.y = v
	_coyote = 0.0
	_tampon = 0.0
	_fin_plane()
	_etat("libre")
	_air = true
	pousser_ech(Vector3(0.72, 1.42, 0.72))
	pli.jouer("saut", 0.04, 1.0, true)
	_anim_t = 0.35
	pli.visage.pendant("joie", 0.9)


func _champignons() -> void:
	if velocity.y > 1.0:
		return
	for c: Node3D in champignons:
		var e := c.scale.x
		var v := global_position - c.global_position
		if Vector2(v.x, v.z).length() < 1.02 * e and v.y > 0.72 * e and v.y < 1.75 * e:
			rebondir(17.0 if etat != "pilonne" else 20.0)
			Sons.jouer("rebond", -3)
			champignon.emit()
			var t := c.create_tween()
			t.tween_property(c, "scale", Vector3(e * 1.22, e * 0.68, e * 1.22), 0.06)
			t.tween_property(c, "scale", Vector3.ONE * e, 0.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
			return


# --- coups de cape
func frapper() -> void:
	if etat == "attaque":
		_file = true
		return
	if etat not in ["libre", "esquive"]:
		return
	if _combo_t <= 0.0 or _combo >= 3:
		_combo = 0
	_combo += 1
	_file = false
	_touches = []
	_fin_plane()
	_etat("attaque")
	var n := _combo if is_on_floor() else 2
	pli.jouer("attaque%d" % n, 0.03, 1.0, true)
	pli.cape.forme = "tourbillon"
	pli.cape.tour = -1.0 if n == 2 else 1.0
	pli.visage.pendant("effort", 0.45)
	Sons.jouer("coup", -5, [1.0, 1.12, 0.85][n - 1])
	var c := _proche(4.2)
	var dir := _dir if _dir.length() > 0.1 else Vector3(sin(_cap), 0, cos(_cap))
	if c:
		dir = c.global_position - global_position
		dir.y = 0
	var dist := dir.length() if c else 99.0
	dir = dir.normalized()
	_cap = atan2(dir.x, dir.z)
	_vise = dir * clampf((dist - 0.9 - c.rayon) * 5.0, 0.0, 6.5) if c else dir * 4.2
	if not is_on_floor():
		velocity.y = maxf(velocity.y, 2.6)


func _proche(r: float) -> Node3D:
	var m: Node3D = null
	var b := r
	for e in ennemis:
		if not is_instance_valid(e) or e.mort:
			continue
		var v: Vector3 = e.global_position - global_position
		if absf(v.y) > 2.8:
			continue
		var l: float = (
			v.length() - e.rayon - (0.8 if _dir.length() > 0.1 and v.normalized().dot(_dir.normalized()) > 0.5 else 0.0)
		)
		if l < b:
			b = l
			m = e
	return m


func _attaque(d: float, sol: bool) -> void:
	var duree := 0.62 if _combo == 3 and sol else 0.36
	var k := clampf(1.0 - _t / 0.26, 0, 1)
	var h := Vector3(velocity.x, 0, velocity.z).lerp(_vise * k + _dir * 2.0, 1.0 - exp(-18.0 * d))
	velocity.x = h.x
	velocity.z = h.z
	velocity.y -= (G_TOMBE * 0.55) * d
	if _t > 0.05 and _t < (0.50 if _combo == 3 else 0.30):
		for e in ennemis:
			if not is_instance_valid(e) or e.mort or e in _touches:
				continue
			var v: Vector3 = e.global_position + Vector3(0, 0.4, 0) - (global_position + Vector3(0, 0.5, 0))
			if Vector2(v.x, v.z).length() < 1.75 + e.rayon and absf(v.y) < 1.6 + e.rayon:
				_touches.append(e)
				e.recevoir(2 if _combo == 3 else 1, Vector3(v.x, 0, v.z).normalized())
				_arret = 0.055 if _combo < 3 else 0.09
				cam.secouer(0.35 if _combo < 3 else 0.7)
				coup_porte.emit()
	if _t > duree * 0.62 and _file and _combo < 3:
		_etat("libre")
		_combo_t = 1.0
		frapper()
		return
	if _tampon > 0.0 and _coyote > 0.0 and _t > 0.16:
		_combo_t = 0.4
		_sauter()
		return
	if _t > duree:
		pli.cape.forme = "libre"
		_combo_t = 0.38 if _combo < 3 else 0.0
		_etat("libre")
	elif _t > duree - 0.10:
		pli.cape.forme = "libre"


# --- bourrasque : une pression sur F, la cape se gonfle puis claque toute seule
signal emote(k: int)
signal souffle_lache(o: Vector3, dir: Vector3, f: float)
signal impact(p: Vector3)
var peut_souffler := false
var peut_parer := false
var peut_piquer := false
var tirs: Array = []
var porte := 0.0
var _veut_vent := 0.0
var _charge := 0.0
var _vit := 0.0


# retenu un instant : demandé pendant un coup ou juste avant de toucher le sol, il part quand même
func _vouloir_vent() -> void:
	if peut_souffler:
		_veut_vent = 0.5


func _face() -> Vector3:
	return Vector3(sin(_cap), 0, cos(_cap))


func _charger(d: float, sol: bool) -> void:
	## Pli regarde où regarde la caméra, un peu aidé vers ce qui attend du vent
	var c := -cam.global_basis.z
	c.y = 0
	c = c.normalized()
	var m := 0.86
	for n: Node3D in (
		get_tree().get_nodes_in_group("souffle") + ennemis.filter(func(e): return is_instance_valid(e) and not e.mort)
	):
		var v := n.global_position - global_position
		v.y = 0
		var l := v.length()
		if l < 10.0 and l > 0.5 and v.dot(c) / l > m and n.is_visible_in_tree():
			m = v.dot(c) / l
			c = v / l
	for e in ennemis:
		if is_instance_valid(e) and e.has_method("nuage") and e.nuage() and e.global_position.distance_to(global_position) < 12.0:
			c = ((e.global_position - global_position) * Vector3(1, 0, 1)).normalized()
	_tourner(atan2(c.x, c.z), d, 14.0)
	_deplacer_doux(d, 2.2)
	velocity.y -= G_TOMBE * d
	var avant := _charge
	_charge = minf(1.0, _charge + d / 0.26)
	pli.cape.material_override.set_shader_parameter(
		"gonfle", _charge * (0.75 + 0.25 * sin(_t * 22.0)) if _charge >= 1.0 else _charge * 0.6
	)
	if avant < 1.0 and _charge >= 1.0:
		Sons.jouer("timbre", -11, 0.8, 0.0)
		pousser_ech(Vector3(1.12, 0.90, 1.12))
		Effets.anneau(global_position + Vector3(0, 0.5, 0), 1.3, Color("bff3ff"), 0.3, false)
	if randf() < 0.5:
		var a := randf() * TAU
		var o := global_position + Vector3(cos(a), randf_range(0.2, 1.2), sin(a)) * 1.5
		Effets.gerbe(o, 1, Color("e8fbff"), 0.16, 4.5, global_position + Vector3(0, 0.6, 0) - o, 6, 0.0, 0.32)
	if _tampon > 0.0 and _coyote > 0.0:
		_sauter()
		return
	if not sol and _t > 0.2:
		pli.cape.forme = "libre"
		_etat("libre")
		return
	if bloque:
		pli.cape.forme = "libre"
		_etat("libre")
		return
	if _t > 0.32:
		_souffler(1.0)


func _deplacer_doux(d: float, vmax: float) -> void:
	var h := Vector3(velocity.x, 0, velocity.z).move_toward(_dir * vmax, 40.0 * d)
	velocity.x = h.x
	velocity.z = h.z


func _souffler(f: float) -> void:
	var u := _face()
	_etat("bourrasque")
	pli.jouer("souffle", 0.03, 1.0, true)
	pli.cape.forme = "tourbillon"
	pli.cape.tour = 1.0
	get_tree().create_timer(0.30).timeout.connect(
		func():
			if etat in ["bourrasque", "libre"] and not plane:
				pli.cape.forme = "libre"
	)
	pousser_ech(Vector3(0.82, 1.22, 0.82))
	velocity = -u * 5.0 * f + Vector3(0, 1.2, 0)
	Sons.jouer("bourrasque", -2 + 3.0 * (f - 1.0), lerpf(1.25, 1.0, f))
	cam.secouer(0.6 * f)
	var o := global_position + Vector3(0, 0.45, 0)
	Effets.vague(o, u, f)
	Effets.gerbe(global_position, 14, Color("fff3d8"), 0.3, 6.0, u, 50, 0.4, 0.5)
	souffle_lache.emit(o, u, f)
	var L := 9.0 * f
	for e in ennemis:
		if (
			is_instance_valid(e)
			and not e.mort
			and e.has_method("souffler")
			and dans_vent(e.global_position, L + (3.0 if e.has_method("nuage") and e.nuage() else 0.0))
		):
			e.souffler(u, f)
	for t: Tir in tirs.duplicate():
		if is_instance_valid(t) and dans_vent(t.global_position, L):
			t.renvoyer(u)
	for n: Node3D in get_tree().get_nodes_in_group("souffle"):
		if dans_vent(n.global_position, L + 1.0) and n.is_visible_in_tree():
			(n.get_meta("souffle") as Callable).call(u, f)


func dans_vent(p: Vector3, l: float) -> bool:
	var v := p - global_position
	var y := v.y
	v.y = 0
	var r := v.length()
	return r < l and absf(y) < 2.2 + r * 0.35 and (r < 1.3 or v.dot(_face()) / r > 0.72)


# --- bouclier : clic droit ; levé juste à temps, il renvoie
func _menace() -> bool:
	for t: Tir in tirs:
		if is_instance_valid(t) and not t.renvoye and t.global_position.distance_to(global_position) < 11.0:
			return true
	return ennemis.any(
		func(e):
			return (
				is_instance_valid(e)
				and not e.mort
				and e.has_method("menace")
				and e.menace()
				and e.global_position.distance_to(global_position) < 5.5 + e.rayon
			)
	)


func lever() -> void:
	if etat not in ["libre", "attaque", "charge", "bourrasque"]:
		return
	_fin_plane()
	_etat("bouclier")
	pli.jouer("bouclier", 0.06)
	pli.cape.forme = "bouclier"
	pli.cape.poids = maxf(pli.cape.poids, 0.45)
	pli.visage.pendant("effort", 0.4)
	Sons.jouer("bouclier", -6)
	pousser_ech(Vector3(1.10, 0.90, 1.10))
	_pare_t = 0.0
	var m: Node3D = null
	var b := 12.0
	for t: Tir in tirs:
		if is_instance_valid(t) and not t.renvoye and t.global_position.distance_to(global_position) < b:
			b = t.global_position.distance_to(global_position)
			m = t
	if not m:
		m = _proche(5.0)
	var v := m.global_position - global_position if m else -cam.global_basis.z
	_cap = atan2(v.x, v.z)


var _pare_t := 0.0


func _parade(d: float, _sol: bool) -> void:
	_deplacer_doux(d, 1.9)
	velocity.y -= G_TOMBE * d
	_pare_t -= d
	var m := _proche(6.0)
	for t: Tir in tirs:
		if is_instance_valid(t) and not t.renvoye and t.global_position.distance_to(global_position) < 12.0:
			m = t
	if m:
		_tourner(atan2(m.global_position.x - global_position.x, m.global_position.z - global_position.z), d, 12.0)
	elif _dir.length() > 0.1:
		_tourner(atan2(_dir.x, _dir.z), d, 5.0)
	if _tampon > 0.0 and _coyote > 0.0:
		_sauter()
	elif (not Input.is_action_pressed("crochet") or bloque) and _t > 0.26:
		pli.cape.forme = "libre"
		_etat("libre")


func parer(dir: Vector3) -> String:
	## dir : le sens du coup ; rend « parfait », « bloque » ou rien
	if etat != "bouclier" or dir.dot(_face()) > -0.15 and Vector2(dir.x, dir.z).length() > 0.3:
		return ""
	var bien := _t < 0.42
	pli.jouer("pare", 0.02, 1.0, true)
	get_tree().create_timer(0.26).timeout.connect(
		func():
			if etat == "bouclier":
				pli.jouer("bouclier", 0.1)
	)
	pousser_ech(Vector3(1.22, 0.82, 1.22))
	velocity = Vector3(dir.x, 0, dir.z).normalized() * (2.0 if bien else 5.0)
	cam.secouer(0.5)
	var c := global_position + _face() * 0.7 + Vector3(0, 0.6, 0)
	if bien:
		_arret = 0.07
		Effets.anneau(c, 2.2, Color("fff0a8"), 0.35, false)
		Effets.gerbe(c, 14, Color("ffe08a"), 0.8, 6.0, _face(), 70, 1.0, 0.5, "petale")
		pli.visage.pendant("fier", 0.8)
		parade.emit()
		return "parfait"
	Sons.jouer("matelas", -3)
	Effets.anneau(c, 1.3, Color("e8fbff"), 0.25, false)
	return "bloque"


signal parade
# --- le bond : dès qu'un tambour est à portée, en l'air, une pression sur F ; Pli y file, le frappe, et la peau le renvoie vers le suivant
var proie: Node3D
var _but: Node3D
var _de := Vector3.ZERO
var _duree := 0.5
var _dernier: Node3D
var _ressort := 0.0
var serie := 0


func _haut_de(n: Node3D) -> Vector3:
	return n.global_position + Vector3(0, float(n.get_meta("milieu", 1.0)), 0)


func _viser_proie(d: float) -> void:
	_ressort -= d
	if is_on_floor():
		serie = 0
		_dernier = null
	proie = null
	if not peut_piquer or bloque or is_on_floor() or _coyote > 0.0 or etat not in ["libre", "attaque"]:
		return
	var b := 1e9
	var o := global_position + Vector3(0, 0.6, 0)
	var c := -cam.global_basis.z
	c.y = 0
	c = c.normalized() if _dir.length() < 0.1 else (c.normalized() + _dir * 1.5).normalized()
	var L := (
		get_tree().get_nodes_in_group("choc")
		+ ennemis.filter(func(e): return is_instance_valid(e) and not e.mort and e.has_method("a_portee") and e.a_portee())
	)
	for n: Node3D in L:
		if n == _dernier and L.size() > 1 or not n.is_visible_in_tree():
			continue
		var h := _haut_de(n)
		var v := h - o
		var haut := -v.y
		v.y = 0
		var l := v.length()
		if l > 12.0 + 2.6 * clampf(haut, 0.0, 6.0) or haut < -3.0:
			continue
		var s := l - 9.0 * v.normalized().dot(c) + (14.0 if n.has_meta("fait") else 0.0)
		if s >= b or l > 4.0 and v.normalized().dot(c) < -0.1:
			continue
		if Fabrique.rayon(self, o, h + Vector3(0, 0.7, 0)):
			continue
		b = s
		proie = n


func bondir(n: Node3D) -> void:
	_fin_plane()
	_but = n
	_de = global_position
	_duree = clampf(_de.distance_to(_haut_de(n)) / 23.0, 0.34, 0.95)
	_etat("bond")
	proie = null
	pli.jouer("pique", 0.08)
	pli.cape.forme = "libre"
	Sons.jouer("pique", -4, 1.0 + 0.08 * serie)
	pousser_ech(Vector3(0.82, 1.24, 0.82))
	pli.visage.pendant("effort", 1.0)


func _bondir(d: float) -> void:
	if not is_instance_valid(_but):
		_etat("libre")
		return
	var h := _haut_de(_but)
	var k := clampf(_t / _duree, 0.0, 1.0)
	var w := k * (0.55 + 0.45 * k)
	var m := (_de + h) * 0.5
	m.y = maxf(_de.y, h.y) + 1.2 + 0.10 * _de.distance_to(h)
	var p := _de.lerp(m, w).lerp(m.lerp(h, w), w)
	velocity = ((p - global_position) / maxf(d, 0.001)).limit_length(46.0)
	var u := h - _de
	_tourner(atan2(u.x, u.z), d, 16.0)
	pli.cape.vent = -velocity.limit_length(24.0) * 3.0 + Vector3(0, 9.0, 0)
	Effets.gerbe(
		global_position + Vector3(randf_range(-0.6, 0.6), randf_range(0.0, 1.1), randf_range(-0.6, 0.6)),
		1,
		Color("e8fbff"),
		0.20,
		1.0,
		-velocity.normalized(),
		5,
		0.0,
		0.45
	)
	if global_position.distance_to(h) < (1.1 if _but.has_meta("choc") else 1.9) or k >= 1.0 and _t > _duree + 0.12:
		_percuter(u)


func _percuter(u: Vector3) -> void:
	var n := _but
	if global_position.distance_to(_haut_de(n)) > 3.2:
		_etat("libre")
		velocity = velocity.limit_length(7.0)
		return
	u.y = 0
	u = u.normalized()
	_dernier = n
	serie += 1
	cam.secouer(1.0)
	_arret = 0.05
	Sons.jouer("ecrase", -4, 1.1)
	impact.emit(global_position)
	Effets.gerbe(global_position, 18, Color("fff3d8"), 0.30, 5.5, Vector3.UP, 80.0, 1.0, 0.5)
	if n.has_meta("choc"):
		(n.get_meta("choc") as Callable).call()
	elif n.has_method("recevoir"):
		n.recevoir(2, u)
		coup_porte.emit()
	for e in ennemis:
		if e != n and is_instance_valid(e) and not e.mort and e.global_position.distance_to(global_position) < 2.9 + e.rayon:
			e.recevoir(2, (e.global_position - global_position).normalized())
	_renvoyer(u)


func _renvoyer(u: Vector3) -> void:
	## la peau du tambour se détend : assez haut pour viser le suivant
	rebondir(17.5)
	_ressort = 0.8
	Sons.jouer("rebond", -5, 1.0 + 0.10 * serie)
	velocity.x = u.x * 2.5
	velocity.z = u.z * 2.5


# --- piqué libre : en planant sans tambour à portée, garder F pour plonger, lâcher pour remonter
func piquer() -> void:
	if not plane or bloque:
		return
	var h := Vector3(velocity.x, 0, velocity.z)
	if h.length() < 2.0:
		h = _face()
	_vise = h.normalized()
	_vit = maxf(h.length() + 3.0, 10.0)
	plane = false
	_etat("pique")
	pli.jouer("pique", 0.10)
	pli.cape.forme = "libre"
	Sons.jouer("pique", -4)
	pousser_ech(Vector3(0.84, 1.20, 0.84))
	pli.visage.pendant("effort", 2.0)


func _piquer(d: float) -> void:
	_vit = minf(_vit + 21.0 * d, 24.0)
	var u := _vise
	if _dir.length() > 0.1:
		u = (u + _dir * d * 3.2).normalized()
	var pente := -0.72 * smoothstep(0.0, 0.16, _t)
	var v := Vector3(u.x * cos(pente), sin(pente), u.z * cos(pente))
	var c := _devant()
	if c:
		var w := (c.global_position + Vector3(0, 0.4, 0) - global_position).normalized()
		v = v.lerp(w, 0.75).normalized()
		u = Vector3(v.x, 0, v.z).normalized() if Vector2(v.x, v.z).length() > 0.05 else u
	_vise = u
	velocity = v * _vit
	_tourner(atan2(u.x, u.z), d, 12.0)
	pli.cape.vent = -velocity * 3.4 + Vector3(0, 9.0, 0)
	if randf() < 0.8:
		Effets.gerbe(
			global_position + Vector3(randf_range(-0.7, 0.7), randf_range(0.0, 1.2), randf_range(-0.7, 0.7)),
			1,
			Color("e8fbff"),
			0.20,
			1.0,
			-v,
			5,
			0.0,
			0.45
		)
	if c and c.global_position.distance_to(global_position) < 1.5 + c.rayon:
		c.recevoir(2, u)
		cam.secouer(0.8)
		_arret = 0.07
		coup_porte.emit()
		_ressource()
		return
	if is_on_floor() and _t > 0.05:
		_choc()
		return
	if (
		is_on_wall() and _t > 0.1
		or _t > 2.4
		or (
			not (Input.is_action_pressed("souffler") or Input.is_action_pressed("frapper") or Input.is_action_pressed("ecraser"))
			and _t > 0.14
		)
	):
		_ressource()


func _devant() -> Node3D:
	var m: Node3D = null
	var b := 9.0
	for e in ennemis:
		if is_instance_valid(e) and not e.mort:
			var v: Vector3 = e.global_position - global_position
			var l := v.length()
			if l < b and v.y < 1.5 and v.normalized().dot(velocity.normalized()) > 0.80:
				b = l
				m = e
	return m


func _ressource() -> void:
	## la vitesse du plongeon devient de la hauteur et de l'élan
	_etat("libre")
	var f := clampf((_vit - 9.0) / 15.0, 0.0, 1.0)
	velocity = _vise * _vit * 0.72 + Vector3(0, lerpf(5.5, 13.5, f), 0)
	porte = maxf(porte, _vit * 0.72 - 7.4)
	plane = true
	_plane_t = 0.0
	_coyote = 0.0
	pli.cape.forme = "voile"
	pli.jouer("plane", 0.12)
	pousser_ech(Vector3(0.80, 1.30, 0.80))
	Sons.jouer("ressource", -3, lerpf(0.85, 1.1, f))
	Effets.anneau(global_position, 2.4, Color("bff3ff"), 0.4, false)
	pli.visage.pendant("joie", 0.8)


func _choc() -> void:
	## l'arrivée au sol, après un piqué ou un pilonnage
	_etat("ecrase")
	pli.cape.forme = "libre"
	pli.jouer("ecrase", 0.02, 1.0, true)
	pousser_ech(Vector3(1.45, 0.55, 1.45))
	cam.secouer(1.0)
	Sons.jouer("ecrase", -1)
	Effets.anneau(global_position + Vector3(0, 0.12, 0), 3.0, Color("ffd98a"))
	Effets.gerbe(global_position, 22, Color("fff3d8"), 0.34, 5.5, Vector3.UP, 88.0, 1.0, 0.55)
	impact.emit(global_position)
	for e in ennemis:
		if is_instance_valid(e) and not e.mort and e.global_position.distance_to(global_position) < 2.9 + e.rayon:
			e.recevoir(2, (e.global_position - global_position).normalized())
	for n: Node3D in get_tree().get_nodes_in_group("choc"):
		if n.is_visible_in_tree() and n.global_position.distance_to(global_position) < 3.0:
			(n.get_meta("choc") as Callable).call()
			_dernier = n
			serie += 1
			_renvoyer(_face())


# --- la glissade : la cape devient une luge, la pente fait le reste
signal glissade(depart: bool)
var peut_glisser := false
var _arrivee := false
var elan := 0.0  ## vitesse sur la cape, en mètres par seconde
var _pente := Vector3.UP  ## la pente sous lui, adoucie : Pli s'y couche
var _lent := 0.0
var _vire := 0.0
var _enair := 0.0


func glisser() -> void:
	## C : s'asseoir sur la cape, ou se relever
	if etat == "glisse":
		_relever()
		return
	if not peut_glisser or bloque or etat not in ["libre", "attaque", "esquive"]:
		return
	var h := Vector3(velocity.x, 0, velocity.z)
	_vise = h.normalized() if h.length() > 1.0 else _face()
	_fin_plane()
	_etat("glisse")
	floor_max_angle = deg_to_rad(68)
	floor_snap_length = 0.7
	floor_stop_on_slope = false
	elan = maxf(h.length(), 3.0) + 2.2
	_lent = 0.0
	_arrivee = false
	_enair = 0.0
	pli.cape.forme = "luge"
	pli.jouer("glisse_depart", 0.05, 1.0, true)
	Sons.jouer("voile", -7, 1.25)
	Sons.jouer("saut", -11, 1.2)
	glissade.emit(true)


func relancer(e: float) -> void:
	## un coup de vent dans le dos
	if etat == "glisse":
		elan = maxf(elan, minf(elan + e, 14.0))
		pousser_ech(Vector3(0.9, 0.94, 1.14))
		Sons.jouer("souffle", -9, 1.3)


func ebrouer() -> void:
	## il secoue sa fourrure : les gouttes volent
	pli.jouer("ebroue", 0.08, 1.0, true)
	_anim_t = 1.25
	pli.visage.pendant("effort", 0.9)
	Sons.jouer("goutte", -6, 0.9)
	for k in 5:
		get_tree().create_timer(0.22 + 0.13 * k).timeout.connect(
			func(): Effets.gerbe(global_position + Vector3(0, 0.75, 0), 9, Color("d9f2ff"), 0.32, 4.2, Vector3.UP, 95, 1.0, 0.5)
		)


func arriver() -> void:
	## la ligne est passée : il freine et se relève
	_arrivee = etat == "glisse"


func _relever() -> void:
	_etat("libre")
	velocity.x = _vise.x * minf(elan, 5.0)
	velocity.z = _vise.z * minf(elan, 5.0)
	glissade.emit(false)
	if is_on_floor() and elan < 6.0:
		pli.jouer("glisse_fin", 0.06, 1.0, true)
		_anim_t = 1.05
	else:
		pousser_ech(Vector3(0.85, 1.2, 0.85))
		pli.jouer("saut", 0.05, 1.0, true)
		_anim_t = 0.2
	elan = 0.0


func _glisser(d: float, sol: bool) -> void:
	var n := get_floor_normal() if sol else Vector3.UP
	_pente = _pente.lerp(n, 1.0 - exp(-(11.0 if sol else 2.5) * d)).normalized()
	# tourner : le corps penche, et la pente tire toujours un peu vers le bas
	var veut := 0.0
	if _dir.length() > 0.1:
		veut = clampf(wrapf(atan2(_dir.x, _dir.z) - atan2(_vise.x, _vise.z), -PI, PI), -1.2, 1.2)
		if _dir.dot(_vise) < -0.6:
			veut = 0.0
			elan = move_toward(elan, 0.0, 13.0 * d)  # tirer en arrière freine
	_vire = lerpf(_vire, veut, 1.0 - exp(-9.0 * d))
	_vise = _vise.rotated(Vector3.UP, _vire * (2.5 if sol else 1.3) * d)
	_cap = atan2(_vise.x, _vise.z)
	if sol:
		_enair = 0.0
		_vise = (_vise + Vector3(n.x, 0, n.z) * d * 1.3).normalized()
		var t := (_vise - n * _vise.dot(n)).normalized()
		elan += (-t.y * 31.0 - 1.3 - 0.013 * elan * elan) * d
		if elan < 4.0 and t.y < 0.3 and _dir.dot(_vise) > 0.4:
			elan += 13.0 * d  # presque arrêté, il pousse avec les pattes
		if _arrivee:
			elan = move_toward(elan, 0.0, 15.0 * d)
		elan = clampf(elan, 0.0, 18.0)
		velocity = t * elan
		_lent = _lent + d * (1.0 if elan < 1.7 else 0.25) if elan < 4.6 else 0.0
		if _tampon > 0.0:
			_tampon = 0.0
			velocity.y = maxf(velocity.y, 0.0) + SAUT * 0.86
			floor_snap_length = 0.0
			pousser_ech(Vector3(0.84, 1.22, 0.84))
			Sons.jouer("saut", -6, 1.1)
		if _lent > 0.35:
			_relever()
			return
	else:
		_enair += d
		velocity.y = maxf(velocity.y - G_TOMBE * 0.72 * d, -24.0)
		velocity.x = _vise.x * elan
		velocity.z = _vise.z * elan
		if velocity.y < 0.0:
			floor_snap_length = 0.7
		if _tampon > 0.0 and _enair > 0.12 and peut_planer:
			# un deuxième appui en l'air : la luge redevient une voile
			_tampon = 0.0
			_etat("libre")
			_coyote = 0.0
			glissade.emit(false)
			return
	if is_on_wall() and elan > 3.0:
		var m := get_wall_normal()
		m.y = 0
		m = m.normalized()
		if _vise.dot(m) < -0.35:
			_vise = _vise.bounce(m).normalized()
			cam.secouer(clampf(elan * 0.05, 0.2, 0.8))
			Sons.jouer("reception", -6)
			Effets.gerbe(global_position + Vector3(0, 0.5, 0), 8, Color("fff3d8"), 0.3, 3.0, m, 60, 1.0, 0.5)
			elan *= 0.42
			pousser_ech(Vector3(1.2, 0.8, 1.2))
	# un cauchemar sur la piste ? Boule de quilles
	for e in ennemis:
		if is_instance_valid(e) and not e.mort and e.has_method("recevoir_force") and elan > 5.0:
			var w: Vector3 = e.global_position - global_position
			if w.length() < 1.35 + e.rayon and w.dot(_vise) > 0.0:
				e.recevoir_force(3, (_vise + w.normalized() * 0.4).normalized(), 1.5)
				coup_porte.emit()
				_arret = 0.035
				Sons.jouer("matelas", -3, 1.1)
				Effets.gerbe(e.global_position + Vector3(0, 0.6, 0), 8, Color("ffd86a"), 0.6, 4.0, Vector3.UP, 90, 1.5, 0.7)
	pli.cape.vent = -velocity.limit_length(16.0) * 1.5
	_visuel_glisse(d, sol)


func _visuel_glisse(d: float, sol: bool) -> void:
	if _t > 0.38:
		pli.jouer("glisse_haut" if (elan > 12.5 or _enair > 0.16) else "glisse", 0.22)
	if elan > 9.0:
		pli.visage.pendant("joie", 0.4)
	Sons.tenir("glisse", clampf(elan / 13.0, 0.12, 1.0) if sol else 0.0, clampf(0.75 + elan * 0.028, 0.8, 1.35))
	if sol and randf() < d * (6.0 + elan * 3.2):
		var c := Color("fff3d8")
		if randf() < 0.6:
			c = (
				[Color("e8963a"), Color("d9562e"), Color("f0c04a")].pick_random()
				if global_position.z > 74.0
				else [Color("a5d84e"), Color("7fc24a"), Color("d9f08a")].pick_random()
			)
		var cote := _vise.cross(Vector3.UP) * randf_range(-0.34, 0.34)
		Effets.gerbe(
			global_position - _vise * 0.45 + cote,
			1,
			c,
			randf_range(0.22, 0.5),
			1.6 + elan * 0.16,
			(-_vise * 0.5 + Vector3.UP + cote * (1.0 + absf(_vire))).normalized(),
			32,
			1.1,
			0.55
		)


func esquiver() -> void:
	if etat == "glisse":
		_relever()
		return
	if etat == "charge":
		pli.cape.forme = "libre"
		_etat("libre")
	if etat not in ["libre", "attaque", "bouclier"] or _froid > 0.0:
		return
	_vise = (_dir if _dir.length() > 0.1 else Vector3(sin(_cap), 0, cos(_cap))).normalized()
	_cap = atan2(_vise.x, _vise.z)
	_fin_plane()
	_etat("esquive")
	velocity.y = maxf(velocity.y, 1.2 if is_on_floor() else 3.0)
	_invinc = 0.36
	pli.jouer("esquive", 0.04, 1.0, true)
	Sons.jouer("souffle", -7, 1.15)
	Effets.gerbe(global_position, 7, Color("fff3d8"), 0.22, 3.0, -_vise + Vector3.UP * 0.4, 35.0, 0.5, 0.4)
	if not is_on_floor():
		_froid = 0.9


func _pilonne(d: float, sol: bool) -> void:
	if _t < 0.22:
		velocity = Vector3(0, 1.5, 0)
	else:
		velocity = Vector3(0, -26, 0)
	if sol and _t > 0.2:
		_choc()


# --- grappin
func _viser_anneau() -> void:
	anneau = null
	if not peut_accrocher:
		return
	var m: Node3D = null
	var b := 0.72
	var o := global_position + Vector3(0, 0.8, 0)
	for a: Node3D in anneaux:
		if not a.is_visible_in_tree():
			continue
		var v := a.global_position - o
		var l := v.length()
		if l > PORTEE or l < 1.6:
			continue
		var s := (a.global_position - cam.global_position).normalized().dot(-cam.global_basis.z)
		if s <= b:
			continue
		if Fabrique.rayon(self, o, a.global_position):
			continue
		b = s
		m = a
	anneau = m


func accrocher() -> void:
	if etat not in ["libre", "attaque"]:
		return
	if not anneau:
		Sons.jouer("vide", -12)
		return
	_cible = anneau
	_fin_plane()
	_etat("lance")
	var v := _cible.global_position - global_position
	_cap = atan2(v.x, v.z)
	pli.jouer("lancer", 0.04, 1.0, true)
	pli.cape.cible_grappin = _cible.global_position
	pli.cape.forme = "grappin"
	Sons.jouer("lance", -4)


func _tirer() -> void:
	if not is_instance_valid(_cible):
		pli.cape.forme = "libre"
		_etat("libre")
		return
	_etat("tracte")
	pli.jouer("tracte", 0.08)
	Sons.jouer("accroche", -3)
	cam.secouer(0.25)
	Effets.anneau(_cible.global_position, 1.1, Color("ffe08a"), 0.3, false)
	velocity = (_cible.global_position - global_position).normalized() * 6.0
	collision_mask = 0


func _tracte(d: float) -> void:
	if not is_instance_valid(_cible):
		collision_mask = 3
		pli.cape.forme = "libre"
		_etat("libre")
		return
	var v := _cible.global_position - Vector3(0, 0.9, 0) - global_position
	var l := v.length()
	var vit := minf(velocity.length() + 75.0 * d, 23.0)
	velocity = v.normalized() * vit
	_cap = atan2(v.x, v.z)
	if l < maxf(0.7, vit * d * 1.5) or _t > 1.6:
		collision_mask = 3
		if is_instance_valid(_cible) and _cible.has_meta("arrivee"):
			(_cible.get_meta("arrivee") as Callable).call()
	if l < maxf(0.7, vit * d * 1.5) or _t > 1.6:
		pli.cape.forme = "libre"
		var h := Vector3(v.x, 0, v.z).normalized()
		velocity = h * 6.8 + Vector3(0, 9.6, 0)
		_etat("libre")
		_coyote = 0.0
		_air = true
		pli.jouer("saut", 0.05, 1.0, true)
		_anim_t = 0.3
		pousser_ech(Vector3(0.8, 1.3, 0.8))
		Sons.jouer("saut", -8, 1.2)
		pli.visage.pendant("joie", 0.7)


# --- dégâts et retour au sol
func blesser(dir: Vector3, qui: Node3D = null) -> void:
	if bloque or _invinc > 0.0 or etat == "pose" or etat == "glisse" and elan > 5.0 or etat in ["touche", "tracte", "pilonne", "pique", "bond"]:
		return
	var p := parer(dir)
	if p != "":
		_invinc = 0.25
		if qui and is_instance_valid(qui) and qui.has_method("contrer"):
			qui.contrer(p == "parfait", -dir)
	if p != "":
		return
	danse = ""
	pli.cape.forme = "libre"
	vie -= 1
	_invinc = 1.3
	_fin_plane()
	_etat("touche")
	velocity = dir * 5.5 + Vector3(0, 5.0, 0)
	pli.jouer("touche", 0.03, 1.0, true)
	pli.visage.pendant("mal", 0.5)
	cam.secouer(0.9)
	Sons.jouer("aie", -3)
	vie_changee.emit()
	if vie <= 0:
		ramener(true)


func soigner(n := 99) -> void:
	vie = mini(vie_max, vie + n)
	vie_changee.emit()


func _securite(d: float) -> void:
	_sur_t -= d
	if is_on_floor() and _sur_t <= 0.0 and etat == "libre":
		var ok := true
		for a in 4:
			var o := global_position + Vector3(cos(a * PI / 2), 0, sin(a * PI / 2)) * 1.3 + Vector3(0, 0.8, 0)
			if not Fabrique.rayon(self, o, o + Vector3(0, -2.5, 0)):
				ok = false
				break
		if ok:
			_sur = global_position
			_sur_t = 0.4
	if global_position.y < fond and not _retour:
		ramener(false)


var _retour := false
signal retour(fatal: bool)


func ramener(fatal: bool) -> void:
	if _retour:
		return
	_retour = true
	bloque = true
	retour.emit(fatal)
	await get_tree().create_timer(0.55 if not fatal else 1.1).timeout
	if fatal:
		vie = vie_max
		vie_changee.emit()
		_sur = depart
	global_position = _sur + Vector3(0, 0.5, 0)
	velocity = Vector3.ZERO
	collision_mask = 3
	_fin_plane()
	_etat("libre")
	pli.cape.replacer()
	cam._pos = global_position
	_invinc = 1.5
	await get_tree().create_timer(0.25).timeout
	bloque = false
	_retour = false


var depart := Vector3.ZERO
var fond := -17.0
var peut_planer := true
var rafale := 0.0  ## le grand vent, de 0 à 1
var abri := false
var peut_accrocher := true
var courants: Array = []
var respire: Callable


# --- image
func _visuel(d: float) -> void:
	_anim_t -= d
	var v := Vector2(velocity.x, velocity.z).length()
	var sol := is_on_floor()
	_penche = lerpf(_penche, 0.0, 1.0 - exp(-5.0 * d))
	if danse != "" and (etat != "libre" or not sol or v > 0.4 or _dir.length() > 0.1):
		finir_danse()
	if etat == "libre" and _anim_t <= 0.0:
		if plane:
			pli.jouer("plane", 0.14)
		elif not sol:
			if velocity.y < 1.5 or _anim_t < -0.3:
				pli.jouer("chute", 0.18)
		elif v > 3.4:
			pli.jouer("course", 0.10, clampf(v / VITESSE, 0.6, 1.2))
			_repos = 0.0
		elif v > 0.35:
			pli.jouer("marche", 0.12, clampf(v / MARCHE, 0.5, 1.5))
			_repos = 0.0
		else:
			_repos += d
			if forcee != "":
				pli.jouer(forcee, 0.2)
			elif danse != "":
				_repos = 0.0
				if pli.anim.is_playing():
					pli.jouer(danse, 0.16)
				else:
					finir_danse()
			elif _repos > 7.0:
				pli.jouer("curieux", 0.25)
				if _repos > 10.9:
					_repos = 0.0
			else:
				pli.jouer("repos", 0.18)
	if sol and etat == "libre" and v > 1.0:
		_pas += d * v / VITESSE / 0.23 * (1.0 if v > 3.4 else 1.5)
		if _pas > 1.0:
			_pas = fmod(_pas, 1.0)
			Sons.jouer("pas", -17, 1.0, 0.14)
			if v > 3.4:
				Effets.gerbe(global_position - velocity * 0.03, 2, Color("fff3d8"), 0.13, 0.9, Vector3.UP, 60.0, 0.2, 0.35)
	_rebondir(d)
	if etat == "glisse":
		var q := Basis(Quaternion(Vector3.UP, _pente)) * Basis(Vector3.UP, _cap)
		pli.basis = (q * Basis(Vector3.BACK, clampf(-_vire * 0.42, -0.5, 0.5))).orthonormalized()
	else:
		pli.basis = Basis(Vector3.UP, _cap) * Basis(Vector3.BACK, _penche * clampf(v / 5.0, 0, 1) * (1.6 if plane else 1.0))
	pli.scale = _ech * pli.souple()
	pli.visible = _invinc <= 0.0 or etat == "esquive" or fmod(_invinc, 0.16) < 0.10 or _invinc < 0.36
	Sons.planer(clampf(_plane_t * 3.0, 0, 1) if plane else (0.8 if etat == "tracte" else (1.0 if etat == "pique" else 0.0)))
	if sol:
		_ombre.visible = false
	else:
		_porter_ombre(-99.0)


func _rebondir(d: float) -> void:
	_echv += (Vector3.ONE - _ech) * 420.0 * d
	_echv *= exp(-17.0 * d)
	_ech = (_ech + _echv * d).clamp(Vector3.ONE * 0.5, Vector3.ONE * 1.6)


func _porter_ombre(mini: float) -> void:
	## l'ombre ronde sous les pattes, dès que le sol est à plus de « mini »
	var r := Fabrique.rayon(self, global_position + Vector3(0, 0.3, 0), global_position + Vector3(0, -30, 0))
	var h: float = global_position.y - r.position.y if r else -100.0
	_ombre.visible = h > mini
	if _ombre.visible:
		var n: Vector3 = r.normal
		_ombre.global_transform = Transform3D(
			Basis(Quaternion(Vector3.UP, n)).scaled(Vector3.ONE * clampf(1.15 - h * 0.03, 0.6, 1.15)), r.position + n * 0.05
		)


# --- installé : assis sur un banc, une canne à pêche en pattes, dans la nacelle d'un ballon ou au lit
signal champignon
var _siege := Vector3.ZERO
var _sortie := Vector3.INF  ## où il se retrouve en se levant ; rien : là où il est
var _posture := "assis"
var _lache := false  ## les touches de marche ont été relâchées depuis qu'il s'est installé


func prendre_place(p: Vector3, cap: float, posture: String, sortie := Vector3.INF) -> void:
	_fin_plane()
	pli.cape.forme = "libre"
	if danse != "":
		finir_danse()
	_siege = p
	_sortie = sortie
	_posture = posture
	_lache = false
	_vise = Vector3(sin(cap), 0, cos(cap))
	velocity = Vector3.ZERO
	_tampon = 0.0
	forcee = ""
	collision_layer = 0
	_etat("pose")
	pousser_ech(Vector3(1.12, 0.88, 1.12))


func suivre_place(p: Vector3) -> void:
	_siege = p


func quitter_place(saut := false) -> void:
	if etat != "pose":
		return
	if _sortie.is_finite() and global_position.distance_to(_sortie) < 2.6:
		global_position = _sortie
	velocity = _dir * 4.5 + Vector3(0, SAUT * 0.9, 0) if saut else Vector3.ZERO
	_etat("libre")
	_tampon = 0.0
	_coyote = 0.0
	_air = saut
	_anim_t = 0.0
	pousser_ech(Vector3(0.88, 1.14, 0.88))
	if saut:
		Sons.jouer("saut", -8)


func _rester(d: float) -> void:
	_t += d
	_tampon -= d
	_repos += d
	velocity = Vector3.ZERO
	_dir = entree() if not bloque else Vector3.ZERO
	if _dir.length() < 0.1:
		_lache = true
	global_position = global_position.lerp(_siege, 1.0 - exp(-13.0 * d)) if _t < 0.7 else _siege
	_cap = lerp_angle(_cap, atan2(_vise.x, _vise.z), 1.0 - exp(-10.0 * d))
	pli.jouer(forcee if forcee != "" else _posture, 0.22)
	_rebondir(d)
	pli.basis = Basis(Vector3.UP, _cap)
	pli.scale = _ech * pli.souple()
	pli.visible = true
	_ombre.visible = false
	Sons.planer(0.0)
	cam.suivre(d)
	RenderingServer.global_shader_parameter_set("joueur", global_position)
	if not bloque and _t > 0.4 and (_tampon > 0.0 or (_lache and _dir.length() > 0.4)):
		quitter_place(_tampon > 0.0)


var forcee := ""
var danse := ""
signal danse_finie


func danser(a: String) -> void:
	danse = a
	pli.jouer(a, 0.16, 1.0, true)


func finir_danse() -> void:
	danse = ""
	danse_finie.emit()


func regarder(p: Vector3, d: float) -> void:
	_tourner(atan2(p.x - global_position.x, p.z - global_position.z), d, 9.0)


# --- quand l'histoire tient les ficelles
var marionnette := false  ## les cinématiques placent le renard elles-mêmes
var guide := Vector3.INF  ## pendant un dialogue, quelques pas jusqu'à la bonne distance


func _scene(d: float) -> void:
	velocity = Vector3.ZERO
	_penche = lerpf(_penche, 0.0, 1.0 - exp(-5.0 * d))
	_rebondir(d)
	pli.basis = Basis(Vector3.UP, _cap) * Basis(Vector3.BACK, _penche)
	pli.scale = _ech * pli.souple()
	pli.visible = true
	RenderingServer.global_shader_parameter_set("joueur", global_position)
	cam.suivre(d)
	_porter_ombre(0.12)
