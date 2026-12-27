class_name Ennemi extends Node3D
## Mauvais rêves : le Grognon bondit, le Ronfleur se protège derrière son oreiller, la Chauve-songe plonge.
## Ils se préviennent, tournent autour de Pli et n'attaquent jamais à plus de deux ; bourrasque et bouclier les renversent
signal vaincu(e: Ennemi)
const IRIS := {
	"grognon": "ffd34d",
	"ronfleur": "8fe3ff",
	"chauve": "ff9d3d",
	"cracheur": "ffd34d",
	"fouisseur": "ffe08a",
	"chipeur": "9ff0c8"
}
const PV := {"grognon": 3, "ronfleur": 7, "chauve": 2, "cracheur": 3, "fouisseur": 3, "chipeur": 2}
## livrée d'automne : matière d'origine → [fond, détail, ventre]
const AUTOMNE := {
	"grognon": ["c4502e", "7a2436", "ffcf6a"],
	"ronfleur": ["8a4a7a", "4a2050", "ffb86a"],
	"chauve": ["d9546a", "8a2450", "ffd97a"],
	"cracheur": ["b0623a", "ffd97a", "7a2a4a"],
	"fouisseur": ["7a4a86", "ffb06a", "ffe0c0"],
	"chipeur": ["c9783a", "4a2438", "ffeed2"]
}
var type := "grognon"
var groupe := ""
var rayon := 0.0
var joueur: Joueur
var mort := false
var pv := 2
var visage: Visage
var parties := {}
var _m: Node3D
var _mats: Array[ShaderMaterial] = []
var _e := "boude"
var _t := 0.0
var _v := Vector3.ZERO
var _maison := Vector3.ZERO
var _cap := 0.0
var _ph := randf() * TAU
var _bulle: Label3D
var _ech := 1.0
var _sommeil: Label3D
var _pas := 0.0
var _bras := 0.0


func preparer(src: Node3D, j: Joueur, t: String) -> void:
	type = t
	joueur = j
	pv = PV[t]
	rayon = {"ronfleur": 0.45, "chauve": 0.1, "cracheur": 0.15, "fouisseur": 0.1}.get(t, 0.0)
	set_meta("milieu", 0.9 if t == "ronfleur" else 0.55)
	var v := Palette.incarner(self, src, {"iris": Color(IRIS[t]), "sombre": Color("1c0f3a"), "cils": 0.0})
	_m = v[0]
	visage = v[1]
	visage.humeur = "effort"
	for x: MeshInstance3D in _m.find_children("*", "MeshInstance3D", true, false):
		parties[String(x.name).get_slice("_", 1)] = x
		x.visibility_range_end = 80.0
		var q := Palette.propre(x)
		if q:
			_mats.append(q)
		if q and automne:
			_livree(x, q)
	_bulle = _texte("!", 130, Color("ffc53d"))
	_sommeil = _texte("z", 90, Color("cfe0ff"))
	_maison = global_position
	_cap = randf() * TAU
	if t == "chauve":
		_m.position.y = 0.45


var automne := false


func _livree(x: MeshInstance3D, q: ShaderMaterial) -> void:
	var L: Array = AUTOMNE[type]
	var n := String(x.name).get_slice("_", 1)
	if n in ["Oreiller", "Bonnet", "Feuilles", "Casque", "Sac"]:
		q.set_shader_parameter(
			"base",
			{
				"Bonnet": Color("ffc53d"),
				"Oreiller": Color("ffe0b0"),
				"Feuilles": Color("8fc94a"),
				"Casque": Color("d98a3a"),
				"Sac": Color("5f9a6a")
			}[n]
		)
		return
	q.set_shader_parameter("base", Color(L[0]))
	q.set_shader_parameter("c1", Color(L[1]))
	if n == "Corps":
		q.set_shader_parameter("c2", Color(L[2]))


func _haut() -> float:
	return {"ronfleur": 2.2, "chauve": 1.2, "cracheur": 1.6, "fouisseur": 1.6, "chipeur": 1.5}.get(type, 1.55)


# --- à plusieurs : prévenir les voisins, attaquer chacun son tour
func _copains() -> Array:
	return joueur.ennemis.filter(
		func(e):
			return (
				is_instance_valid(e)
				and e is Ennemi
				and e != self
				and not e.mort
				and e.global_position.distance_to(global_position) < 13.0
			)
	)


func _mon_tour() -> bool:
	return _copains().filter(func(e): return e._e in ["prepare", "saute"]).size() < 2


func menace() -> bool:
	return _e in ["prepare", "saute"]


func contrer(parfait: bool, dir: Vector3) -> void:
	## son coup vient de taper dans la cape
	if mort:
		return
	if parfait:
		recevoir_force(1 if type != "ronfleur" else 2, dir, 1.4)
	else:
		_v = dir * 6.0 + Vector3(0, 3.0, 0)
		_etat("repos")
		_ech = 0.8


func renvoi(n: int, dir: Vector3) -> void:
	recevoir_force(n + 1, Vector3(dir.x, 0, dir.z).normalized(), 1.0)


func souffler(u: Vector3, f: float) -> void:
	## emporté par la bourrasque ; le Ronfleur perd l'équilibre derrière son oreiller
	if mort:
		return
	if type == "ronfleur":
		_v = u * 6.0 * f
		_ech = 0.8
		flash()
		visage.pendant("mal", 0.8)
		_etat("etourdi")
		return
	recevoir_force(1 if f > 0.85 else 0, u, 1.5 * f)


func recevoir_force(n: int, dir: Vector3, elan: float) -> void:
	pv -= n
	_v = dir * 8.5 * elan + Vector3(0, 5.0 * minf(elan, 1.3), 0)
	flash()
	visage.pendant("mal", 0.8)
	_etat("sonne" if type != "ronfleur" else "etourdi")
	Sons.jouer("touche", -3, 0.9, 0.12)
	Effets.gerbe(global_position + Vector3(0, 0.6, 0), 8, Color("fff6e2"), 1.0, 4.0, dir + Vector3.UP, 60.0, 3.0, 0.8, "plume")
	if pv <= 0:
		mort = true
		vaincu.emit(self)
		_mourir()


func _texte(s: String, t: int, c: Color) -> Label3D:
	var b := Fabrique.etiquette(self, t, 34, 0.005)
	b.text = s
	b.modulate = c
	b.position.y = _haut()
	return b


func _sol(p: Vector3) -> float:
	var r := Fabrique.rayon(self, p + Vector3(0, 1.6, 0), p + Vector3(0, -7, 0))
	return r.position.y if r else -999.0


func _etat(e: String) -> void:
	_e = e
	_t = 0.0
	_bulle.visible = e == "vu"
	if e == "vu":
		for c in _copains():
			if c.groupe == groupe and c._e == "boude" and c.type != "ronfleur":
				get_tree().create_timer(randf_range(0.25, 0.7)).timeout.connect(
					func():
						if is_instance_valid(c) and c._e == "boude" and not joueur.bloque:
							c._etat("vu")
				)


func reveiller() -> void:
	if _e == "boude":
		_etat("vu")


func recevoir(n: int, dir: Vector3) -> void:
	if mort:
		return
	if type == "ronfleur" and _e != "etourdi" and joueur.etat != "ecrase" and dir.dot(Vector3(sin(_cap), 0, cos(_cap))) < 0.15:
		_ech = 0.86
		Sons.jouer("matelas", -2)
		joueur.velocity = -dir * 7.0 + Vector3(0, 3.0, 0)
		Effets.gerbe(
			global_position - dir * 0.8 + Vector3(0, 0.7, 0), 5, Color("fff6e2"), 0.9, 3.0, Vector3.UP, 80, 2.0, 0.7, "plume"
		)
		if _e == "boude":
			_etat("vu")
		return
	pv -= n
	_v = dir * (7.5 if type != "ronfleur" else 3.0) + Vector3(0, 4.5 if type != "ronfleur" else 2.0, 0)
	flash()
	visage.pendant("mal", 0.6)
	_etat("sonne")
	Sons.jouer("touche", -2, 1.0, 0.12)
	Effets.gerbe(global_position + Vector3(0, 0.6, 0), 6, Color("fff6e2"), 1.0, 3.5, Vector3.UP, 80.0, 3.0, 0.8, "plume")
	Effets.anneau(global_position + Vector3(0, 0.5, 0), 1.2, Color("fff0c0"), 0.22, false)
	if pv <= 0:
		mort = true
		vaincu.emit(self)
		_mourir()


func flash() -> void:
	create_tween().tween_method(
		func(x: float):
			for m in _mats:
				m.set_shader_parameter("flash", x),
		1.0,
		0.0,
		0.22
	)


func _mourir() -> void:
	var g := 1.0 if type != "ronfleur" else 1.8
	_bulle.visible = false
	_sommeil.visible = false
	await get_tree().create_timer(0.26).timeout
	Sons.jouer("pouf", -1, 1.0 / sqrt(g))
	var c := global_position + Vector3(0, 0.5 * g, 0)
	Effets.gerbe(c, int(26 * g), Color("fff6e2"), 1.3, 5.0, Vector3.UP, 100.0, 1.6, 1.7, "plume")
	Effets.gerbe(c, 14, Color("c9b4ff"), 0.55 * g, 2.8, Vector3.UP, 180.0, -0.6, 0.6)
	visible = false
	await get_tree().create_timer(2.0).timeout
	queue_free()


func _process(d: float) -> void:
	if mort and not visible:
		return
	var p := global_position
	var v := joueur.global_position - p
	var dist := v.length()
	if dist > 48.0:
		return
	d = minf(d, 0.05)
	_t += d
	_ph += d
	var dy := v.y
	v.y = 0
	var u := v.normalized()
	var sol := _sol(p)
	var vole := type == "chauve"
	var pose := p.y <= sol + 0.03
	var et := 1.0
	_sommeil.visible = _e == "boude" and not mort
	if _sommeil.visible:
		var k := fposmod(_ph * 0.5, 1.0)
		_sommeil.position = Vector3(0.25 + 0.2 * k, _haut() - 0.3 + 0.6 * k, 0)
		_sommeil.modulate.a = sin(k * PI)
		_sommeil.outline_modulate.a = sin(k * PI)
		_sommeil.scale = Vector3.ONE * (0.5 + 0.6 * k)
	if (joueur.abri or joueur.bloque) and _e in ["vu", "suit", "prepare"]:
		_etat("rentre")
	if vole:
		_voler(d, p, u, dist, dy, sol)
	else:
		et = _penser(d, p, u, dist, dy, pose)
		_v.y -= 20.0 * d
		var q := p + _v * d
		var s2 := sol if q.x == p.x and q.z == p.z else _sol(q)
		if s2 < p.y - 1.8 or s2 > p.y + 0.9 or _mur(p, q):
			q.x = p.x
			q.z = p.z
			s2 = sol
		if q.y < s2:
			if _v.y < -3.0:
				_ech = 0.72
			q.y = s2
			_v.y = 0.0
			if type == "grognon" and _e in ["suit", "rentre"]:
				_v.x = 0
				_v.z = 0
		global_position = q
	_ech = lerpf(_ech, 1.0, 1.0 - exp(-11.0 * d))
	var h := et * _ech * (1.0 + clampf(_v.y * 0.035, -0.12, 0.2) * (0.0 if vole else 1.0))
	_m.scale = Vector3(1.0 / sqrt(h), h, 1.0 / sqrt(h))
	_m.rotation.y = _cap + (_t * 14.0 * (1.0 - minf(_t, 0.7) / 0.7) if _e == "sonne" and type != "ronfleur" else 0.0)
	_animer(d, pose)
	for g in joueur.ennemis:
		if g != self and is_instance_valid(g) and not g.mort and g is Ennemi:
			var w: Vector3 = global_position - g.global_position
			w.y = 0
			var l: float = 0.95 + rayon + g.rayon
			if w.length() < l and w.length() > 0.01:
				global_position += w.normalized() * (l - w.length()) * 0.5


func _penser(d: float, p: Vector3, u: Vector3, dist: float, dy: float, pose: bool) -> float:
	var et := 1.0
	match _e:
		"boude":
			et = 1.0 + 0.05 * sin(_ph * 2.2)
			if dist < (7.5 if type == "grognon" else 6.0) and absf(dy) < 2.5 and not joueur.bloque and not joueur.abri:
				_etat("vu")
				_v.y = 3.6 if type == "grognon" else 1.5
				Sons.jouer("grogne", -6, 1.0 if type == "grognon" else 0.6)
		"vu":
			_tourner(u, d, 8.0)
			if _t > 0.55:
				_etat("suit")
		"suit":
			_suivre_g(d, u, dist, pose) if type == "grognon" else _suivre_r(d, u, dist)
		"prepare":
			_tourner(u, d, 8.0 if type == "grognon" else 2.5)
			et = 1.0 - (0.42 if type == "grognon" else 0.15) * minf(1.0, _t / 0.35) + 0.02 * sin(_t * 70.0)
			_v.x = 0
			_v.z = 0
			if _t > (0.55 if type == "grognon" else 0.8):
				_etat("saute")
				var f := u if type == "grognon" else Vector3(sin(_cap), 0, cos(_cap))
				_v = f * (6.6 if type == "grognon" else 11.0) + Vector3(0, 4.6 if type == "grognon" else 1.0, 0)
				Sons.jouer("grogne", -5, 1.35 if type == "grognon" else 0.75)
		"saute":
			if dist < 0.95 + rayon and _t > 0.08:
				_etat("repos")
				joueur.blesser(u, self)
			elif type == "grognon" and pose and _t > 0.2:
				_etat("repos")
			elif type == "ronfleur" and _t > 0.55:
				_etat("etourdi")
				Sons.jouer("vide", -6, 0.7)
		"repos":
			_v.x *= exp(-8.0 * d)
			_v.z *= exp(-8.0 * d)
			et = 0.92 + 0.04 * sin(_ph * 9.0)
			if _t > 1.0:
				_etat("suit")
		"etourdi":
			_v.x *= exp(-6.0 * d)
			_v.z *= exp(-6.0 * d)
			et = 0.95 + 0.05 * sin(_ph * 5.0)
			if _t > 2.0:
				_etat("suit")
		"sonne":
			_v.x *= exp(-3.5 * d)
			_v.z *= exp(-3.5 * d)
			if _t > (0.7 if type == "grognon" else 0.4) and pose:
				_etat("suit")
		"rentre":
			var r := _maison - p
			r.y = 0
			_tourner(r.normalized(), d, 8.0)
			if r.length() < 1.0:
				_etat("boude")
			elif pose and _t > 0.12:
				_v = r.normalized() * 3.0 + Vector3(0, 3.0 if type == "grognon" else 0.0, 0)
				_t = 0.0
	return et


func _mur(p: Vector3, q: Vector3) -> bool:
	var w := q - p
	w.y = 0
	if w.length() < 0.001:
		return false
	return not (
		Fabrique.rayon(self, p + Vector3(0, 0.6, 0), p + Vector3(0, 0.6, 0) + w.normalized() * (0.45 + rayon), 3).is_empty()
	)


var _cote := 1.0 if randf() < 0.5 else -1.0
var _garde := 0.0
var _feinte := 0.0


func _suivre_g(d: float, u: Vector3, dist: float, pose: bool) -> void:
	## s'approche par bonds, tourne autour de Pli en attendant son tour, esquive parfois un coup de cape
	_tourner(u, d, 8.0)
	_garde -= d
	_feinte -= d
	var tour := _garde <= 0.0 and _mon_tour()
	if pose and joueur.etat == "attaque" and joueur._t < 0.12 and dist < 2.6 and _feinte < 0.0 and randf() < 0.4:
		_feinte = 3.0
		_v = (-u + u.cross(Vector3.UP) * _cote).normalized() * 5.5 + Vector3(0, 3.6, 0)
		_t = -0.35
		_ech = 0.8
		Sons.jouer("souffle", -14, 1.5)
		return
	if pose and _t > 0.12:
		var dir := u
		if not tour and dist < 5.2:
			dir = (u.cross(Vector3.UP) * _cote + u * clampf((dist - 3.9) * 0.8, -1.0, 1.0)).normalized()
			if randf() < 0.12:
				_cote = -_cote
		_v = dir * (3.6 if tour else 2.6) + Vector3(0, 3.3 if tour else 2.4, 0)
		_t = 0.0
		Sons.jouer("pas", -16, 0.6)
	if pose and dist < 2.5 and tour:
		_etat("prepare")
		_v = Vector3.ZERO
		_garde = randf_range(1.2, 2.4)
	if dist > 14.0 or global_position.distance_to(_maison) > 14.0:
		_etat("rentre")


func _suivre_r(d: float, u: Vector3, dist: float) -> void:
	_tourner(u, d, 2.6)
	_v.x = sin(_cap) * 1.7
	_v.z = cos(_cap) * 1.7
	_pas += d
	if _pas > 0.5:
		_pas = 0.0
		Sons.jouer("pas", -9, 0.4)
	if dist < 3.6 and _t > 0.8 and _mon_tour():
		_etat("prepare")
	if dist > 13.0 or global_position.distance_to(_maison) > 12.0:
		_etat("rentre")


func _voler(d: float, p: Vector3, u: Vector3, dist: float, dy: float, sol: float) -> void:
	var base := maxf(sol, _maison.y - 1.5)
	var but := p
	var vit := 3.0
	match _e:
		"boude":
			but = _maison + Vector3(cos(_ph * 0.6) * 1.2, 2.3 + 0.2 * sin(_ph * 2.0), sin(_ph * 0.6) * 1.2)
			_tourner(Vector3(-sin(_ph * 0.6), 0, cos(_ph * 0.6)), d, 4.0)
			if dist < 9.0 and absf(dy) < 5.0 and not joueur.bloque and not joueur.abri:
				_etat("vu")
				Sons.jouer("grogne", -7, 1.8)
		"vu", "suit":
			var a := _ph * 1.1
			but = joueur.global_position + Vector3(cos(a) * 3.6, 2.2, sin(a) * 3.6)
			vit = 5.0
			_tourner(u, d, 8.0)
			if _e == "vu" and _t > 0.6:
				_etat("suit")
			elif _e == "suit" and _t > 1.7 and _mon_tour():
				_etat("prepare")
			if dist > 16.0 or p.distance_to(_maison) > 18.0:
				_etat("rentre")
		"prepare":
			but = p + Vector3(0, 0.5, 0) - u * 0.4
			_tourner(u, d, 9.0)
			_bras = 1.0
			if _t > 0.5:
				_etat("saute")
				_v = (joueur.global_position + Vector3(0, 0.3, 0) - p).normalized() * 10.5
				Sons.jouer("souffle", -5, 1.3)
		"saute":
			but = p + _v
			vit = 10.5
			if dist < 0.95:
				_etat("repos")
				joueur.blesser(u, self)
			elif _t > 0.75 or p.y < base + 0.3:
				_etat("repos")
		"repos":
			but = Vector3(p.x, base + 0.45, p.z)
			vit = 3.0
			if _t > 1.5:
				_etat("suit")
		"sonne":
			but = p + _v
			vit = _v.length()
			_v *= exp(-4.0 * d)
			if _t > 0.7:
				_etat("suit")
		"rentre":
			but = _maison + Vector3(0, 2.3, 0)
			vit = 4.5
			_tourner((but - p).normalized(), d, 5.0)
			if p.distance_to(but) < 1.0:
				_etat("boude")
	var q := p.move_toward(but, vit * d)
	q.y = maxf(q.y, sol + 0.25)
	global_position = q


func _animer(d: float, pose: bool) -> void:
	var leve := 1.0 if _e in ["prepare", "saute", "sonne"] else 0.0
	_bras = lerpf(_bras, leve, 1.0 - exp(-10.0 * d))
	var b := sin(_ph * (3.0 if _e == "boude" else 11.0))
	if type == "chauve":
		var a := sin(_ph * (26.0 if _e == "prepare" else (9.0 if _e == "boude" else 15.0))) * 0.75
		if _e == "saute":
			a = 0.7
		parties.AileL.rotation.z = a
		parties.AileR.rotation.z = -a
		_m.position.y = 0.45 - 0.09 * a
		_m.rotation.x = 0.5 if _e == "saute" else 0.0
		return
	if type not in ["grognon", "ronfleur"]:
		return
	for s in ["L", "R"]:
		var k := 1.0 if s == "L" else -1.0
		var br: Node3D = parties["Bras" + s]
		var pi_: Node3D = parties["Pied" + s]
		br.rotation = Vector3(-1.9 * _bras + 0.25 * b * k, 0, k * (0.12 * b + 0.5 * _bras))
		pi_.rotation.x = (0.6 * b * k if _e in ["suit", "rentre"] and pose else (0.5 if not pose else 0.0))
	if parties.has("Bonnet"):
		parties.Bonnet.rotation = Vector3(clampf(-_v.y * 0.05, -0.35, 0.35), 0, 0.10 * sin(_ph * 4.0))
	if parties.has("Queue"):
		parties.Queue.rotation = Vector3(0.15 * sin(_ph * 5.0), 0.5 * sin(_ph * 4.0), 0)
	if parties.has("Oreiller"):
		var o: Node3D = parties.Oreiller
		o.scale = Vector3.ONE * (1.0 + 0.03 * sin(_ph * 2.2))
		o.rotation.z = 0.35 * sin(_ph * 5.0) if _e == "etourdi" else 0.0


func _tourner(u: Vector3, d: float, v: float) -> void:
	if u.length() > 0.1:
		_cap = lerp_angle(_cap, atan2(u.x, u.z), 1.0 - exp(-v * d))
