class_name CameraJeu extends Camera3D
## Caméra orbitale à la souris : suit avec souplesse, évite les murs, cadre les dialogues
var cible: Joueur
var lacet := 0.0  ## angle autour de Pli
var tangage := -0.26  ## angle vers le haut ou le bas
var recul := 4.6  ## distance choisie à la molette
var _recul := 4.6  ## distance réelle, réduite près d'un mur
var _pos := Vector3.ZERO
var _secousse := 0.0  ## force du tremblement en cours
var _repos := 0.0  ## temps sans toucher la souris
var _fov := 60.0
var _sonde := PhysicsShapeQueryParameters3D.new()
var _boule := SphereShape3D.new()


func _ready() -> void:
	fov = 60.0
	near = 0.08
	far = 1600.0
	_pos = cible.global_position
	make_current()
	_boule.radius = 0.2
	_sonde.shape = _boule
	_sonde.collision_mask = 3


var fixe_fov := 60.0
var fondu := 1.1  ## vitesse de passage entre la vue de jeu et la vue de scène
var fixe := false  ## une scène tient la caméra
var fixe_t := Transform3D.IDENTITY  ## la place que la scène lui donne
var _fx := 0.0


func filmer(oeil: Vector3, vers: Vector3) -> void:
	fixe = true
	fixe_fov = 60.0
	fixe_t = Transform3D(Basis.looking_at(vers - oeil), oeil)


## fin d'une scène : la vue de jeu reprend derrière Pli, du côté demandé ou au plus près s'il est bouché
func rendre(duree: float) -> void:
	fixe = false
	fondu = duree
	tangage = -0.22
	_pos = cible.global_position
	var mieux := lacet
	var note := -1.0
	for a: float in [0.0, 0.35, -0.35, 0.7, -0.7, 1.1, -1.1, 1.6, -1.6, 2.2, -2.2, PI]:
		var place := _place_libre(lacet + a, recul * large)
		if place > note + 0.25:
			note = place
			mieux = lacet + a
		if note > recul * large * 0.85:
			break
	lacet = wrapf(mieux, -PI, PI)


func _place_libre(l: float, loin: float) -> float:
	## jusqu'où la caméra peut reculer derrière Pli dans cette direction
	_sonde.transform.origin = _pos + Vector3(0, 1.12, 0)
	_sonde.motion = Basis.from_euler(Vector3(tangage, l, 0)).z * loin
	var r := get_world_3d().direct_space_state.cast_motion(_sonde)
	return loin * (r[0] if r.size() else 1.0)


var _sens := 0.0


func _contourner(a: Transform3D, b: Transform3D, k: float) -> Transform3D:
	## d'une vue à l'autre en tournant autour du renard, sans jamais lui passer à travers la tête
	var T := a.interpolate_with(b, k)
	if k >= 1.0:
		return T
	var c := cible.global_position + Vector3(0, 0.95, 0)
	var u := a.origin - c
	var v := b.origin - c
	if maxf(u.length(), v.length()) > 9.0:
		return T
	var a0 := atan2(u.x, u.z)
	var e := wrapf(atan2(v.x, v.z) - a0, -PI, PI)
	if _sens == 0.0:
		_sens = 1.0 if e >= 0.0 else -1.0
	if e * _sens < -2.0:
		e += TAU * _sens
	var r := lerpf(Vector2(u.x, u.z).length(), Vector2(v.x, v.z).length(), k)
	T.origin = c + Vector3(sin(a0 + e * k) * r, lerpf(u.y, v.y, k), cos(a0 + e * k) * r)
	return T


func secouer(f: float) -> void:
	_secousse = maxf(_secousse, f)
	Jeu.vibrer(f)


func _unhandled_input(e: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED or fixe:
		return
	if e is InputEventMouseMotion:
		var s := 0.0026 * Jeu.sensibilite
		lacet = wrapf(lacet - e.relative.x * s, -PI, PI)
		tangage = clampf(tangage - e.relative.y * s * (-1.0 if Jeu.inverser else 1.0), -1.25, 0.55)
		_repos = 0.0
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			recul = maxf(2.6, recul - 0.4)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			recul = minf(8.0, recul + 0.4)


func _baton(d: float) -> void:
	## le stick droit : doux au centre, vif au bord
	var v := Input.get_vector("cam_gauche", "cam_droite", "cam_haut", "cam_bas", 0.16)
	if v == Vector2.ZERO or fixe:
		return
	v *= v.length() * Jeu.sensibilite
	lacet = wrapf(lacet - v.x * 3.4 * d, -PI, PI)
	tangage = clampf(tangage - v.y * 2.1 * d * (-1.0 if Jeu.inverser else 1.0), -1.25, 0.55)
	_repos = 0.0


func suivre(d: float) -> void:
	_repos += d
	_baton(d)
	var v := cible.velocity
	var plat := Vector2(v.x, v.z).length()
	# après une seconde sans toucher la souris, la caméra se replace doucement derrière la course
	if _repos > 1.0 and plat > 3.0 and not fixe:
		var but := atan2(-v.x, -v.z)
		var e := wrapf(but - lacet, -PI, PI)
		if absf(e) < 2.5:
			lacet += e * minf(1.0, d * 0.75 * minf(1.0, _repos - 1.0))
	var p := cible.global_position
	var ky := 12.0 if cible.is_on_floor() or v.y < -9.0 or cible.etat == "pique" else 5.0
	_pos.x = lerpf(_pos.x, p.x, 1.0 - exp(-22.0 * d))
	_pos.z = lerpf(_pos.z, p.z, 1.0 - exp(-22.0 * d))
	_pos.y = lerpf(_pos.y, p.y, 1.0 - exp(-ky * d))
	_pos.y = clampf(_pos.y, p.y - 1.1, p.y + 1.6)
	var o := _pos + Vector3(0, 1.12, 0)
	# dans une descente, la vue se penche avec la piste
	var pente := clampf(atan2(-v.y, maxf(plat, 1.0)) * 0.75, -0.15, 0.55) if cible.etat == "glisse" else 0.0
	_devers = lerpf(_devers, pente, 1.0 - exp(-3.0 * d))
	var b := Basis.from_euler(Vector3(clampf(tangage - _devers, -1.3, 0.6), lacet, 0))
	_large = lerpf(_large, large, 1.0 - exp(-1.5 * d))
	var loin := (
		recul
		* _large
		* (1.18 if cible.plane or cible.etat == "glisse" else 1.0)
		* (0.8 + 0.2 * clampf(1.0 + tangage * -0.6, 0.6, 1.3))
	)
	_sonde.transform.origin = o
	_sonde.motion = b.z * loin
	var r := get_world_3d().direct_space_state.cast_motion(_sonde)
	var dd := loin * (r[0] if r.size() else 1.0)
	_recul = lerpf(_recul, dd, 1.0 - exp((-30.0 if dd < _recul else -4.0) * d))
	_recul = minf(_recul, dd + 0.25)
	var T := Transform3D(b, o + b.z * _recul)
	_fx = move_toward(_fx, 1.0 if fixe else 0.0, d * fondu)
	var kf := _fx * _fx * (3.0 - 2.0 * _fx)
	if _fx > 0.0:
		T = _contourner(T, fixe_t, kf)
	else:
		_sens = 0.0
	_secousse = move_toward(_secousse, 0.0, d * 1.6)
	var tt := Time.get_ticks_msec() * 0.001
	T.origin += T.basis * Vector3(sin(tt * 61.0), cos(tt * 53.0), 0) * _secousse * 0.081
	global_transform = T
	_fov = lerpf(
		_fov,
		(
			60.0
			+ (7.0 if cible.plane else 0.0)
			+ (12.0 if cible.etat == "tracte" else 0.0)
			+ (17.0 if cible.etat == "pique" else 0.0)
			+ minf(cible.porte, 8.0) * 1.1
			+ (clampf((cible.elan - 5.0) * 1.5, 0.0, 20.0) if cible.etat == "glisse" else 0.0)
			+ (4.0 if cible.etat == "esquive" else 0.0)
		),
		1.0 - exp(-7.0 * d)
	)
	fov = lerpf(_fov, fixe_fov, kf)


var large := 1.0  ## recul supplémentaire pour les boss
var _large := 1.0
var _devers := 0.0
