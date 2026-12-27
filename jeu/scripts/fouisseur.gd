class_name Fouisseur extends Ennemi
## Le Fouisseur file sous terre et jaillit sous les pattes de Pli ; il faut s'écarter, puis frapper pendant qu'il voit des étoiles
var butte: Mesh
var mat: Material
var _tas: MeshInstance3D
var _fond := -1.3
var _y := -1.3
var _trace := 0.0


func _ready() -> void:
	_tas = Fabrique.poser(self, butte, mat)
	_tas.scale = Vector3.ONE * 0.01


func menace() -> bool:
	return _e in ["prepare", "saute"]


func recevoir(n: int, dir: Vector3) -> void:
	if mort:
		return
	if _y < -0.7 and joueur.etat != "ecrase":
		return
	if _y < -0.7:
		_sortir(true)
		return
	recevoir_force(n, dir, 0.35)


func souffler(u: Vector3, f: float) -> void:
	if mort:
		return
	if _y < -0.7:
		_sortir(true)
	else:
		recevoir_force(1, u, f)


func _sortir(sonne: bool) -> void:
	_fond = 0.0
	_etat("etourdi" if sonne else "saute")
	_v = Vector3(0, 5.5, 0)
	Sons.jouer("ecrase", -7, 1.4)
	Effets.gerbe(global_position, 22, Color("b98a5a"), 0.45, 5.5, Vector3.UP, 35, 1.6, 0.8)
	Effets.anneau(global_position + Vector3(0, 0.1, 0), 1.8, Color("ffe0a0"), 0.35)


func _penser(d: float, p: Vector3, u: Vector3, dist: float, dy: float, _pose: bool) -> float:
	var libre := not joueur.bloque and not joueur.abri
	var et := 1.0
	var tas := 0.0
	match _e:
		"boude":
			_fond = -0.75
			_v.x = 0
			_v.z = 0
			if dist < 9.0 and absf(dy) < 2.5 and libre:
				_etat("vu")
				Sons.jouer("terre", -8, 1.3)
		"vu":
			_tourner(u, d, 9.0)
			_fond = -0.35 if _t < 0.4 else -1.3
			if _t > 0.75:
				_etat("suit")
		"suit":
			tas = 1.0
			_fond = -1.3
			_tourner(u, d, 5.0)
			var vit := minf(6.4, 3.4 + _t * 0.9)
			_v.x = sin(_cap) * vit
			_v.z = cos(_cap) * vit
			_trace += d
			if _trace > 0.10:
				_trace = 0.0
				Effets.gerbe(p, 3, Color("b98a5a"), 0.34, 2.2, Vector3.UP, 55, 1.2, 0.55)
				joueur.cam.secouer(0.05)
			if fmod(_t, 0.7) < d:
				Sons.jouer("terre", -13, 1.1, 0.1)
			if dist < 0.9 and joueur.is_on_floor() and _mon_tour():
				_etat("prepare")
			elif dist > 15.0 or p.distance_to(_maison) > 15.0 or not libre:
				_etat("rentre")
		"prepare":
			tas = 1.0 + 0.25 * sin(_t * 45.0)
			_v.x = 0
			_v.z = 0
			if randf() < 0.5:
				Effets.gerbe(p, 2, Color("b98a5a"), 0.3, 3.0, Vector3.UP, 40, 1.4, 0.4)
			if _t > 0.62:
				_sortir(false)
				if dist < 1.15 and joueur.global_position.y - p.y < 1.2:
					joueur.blesser(u if dist > 0.2 else Vector3.BACK, self)
		"saute":
			tas = 1.0
			if _t > 0.35:
				_etat("etourdi")
		"etourdi":
			tas = 0.8
			et = 1.0 + 0.05 * sin(_t * 9.0)
			_v.x *= exp(-6.0 * d)
			_v.z *= exp(-6.0 * d)
			if _t > 2.3:
				_fond = -1.3
				if _y < -1.1:
					_etat("suit" if libre else "rentre")
		"sonne":
			_fond = 0.0
			_v.x *= exp(-5.0 * d)
			_v.z *= exp(-5.0 * d)
			if _t > 0.7:
				_etat("etourdi")
				_t = 1.0
		"repos":
			_etat("etourdi")
		"rentre":
			tas = 1.0
			_fond = -1.3
			var r := _maison - p
			r.y = 0
			_tourner(r.normalized(), d, 6.0)
			_v.x = sin(_cap) * 4.0
			_v.z = cos(_cap) * 4.0
			if r.length() < 0.8 or _t > 8.0:
				_etat("boude")
	_y = lerpf(_y, _fond, 1.0 - exp(-(16.0 if _fond > _y else 6.0) * d))
	_tas.scale = _tas.scale.lerp(Vector3.ONE * maxf(tas, 0.55 if _e == "boude" else 0.01), 1.0 - exp(-12.0 * d))
	return et


func _animer(_d: float, _p: bool) -> void:
	_m.position.y = _y
	var b := sin(_ph * (16.0 if _e == "etourdi" else 5.0))
	parties.Corps.rotation = Vector3(0, 0, 0.16 * sin(_ph * 5.0) if _e == "etourdi" else 0.0)
	for s in ["L", "R"]:
		var k := 1.0 if s == "L" else -1.0
		parties["Bras" + s].rotation = Vector3(
			-1.6 if _e in ["saute", "vu"] else 0.15 * b * k, 0, 0.3 * k if _e == "etourdi" else 0.0
		)
