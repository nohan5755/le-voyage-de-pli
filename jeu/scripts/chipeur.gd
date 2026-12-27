class_name Chipeur extends Ennemi
## Le Chipeur s'approche sur la pointe des pattes, chipe un timbre et détale. Le rattraper rend tout, avec un cœur en prime
signal vole(e: Chipeur)
signal rendu(e: Chipeur)
signal fatigue_vue(e: Chipeur)
signal touche(e: Chipeur, reste: int)
const FUITE := 8.4  ## vitesse juste après un coup ; Pli court à 6,4 et ne le rejoint qu'en rusant ou quand il souffle
const FATIGUE := [9.0, 20.0]  ## secondes de course : début de l'essoufflement, puis à bout
# au bout d'une petite minute de chasse, il n'en peut plus
var butin := false
var _fuite := Vector3.ZERO
var _nerf := 0.0
var _timbre: Node3D
var dore := false
var _souffle := 0.0
var epuise := false
# coups à encaisser ; secondes de panique pendant lesquelles il est intouchable
var resistance := 2
var _peur := 0.0


func menace() -> bool:
	return false


## il encaisse un coup à la fois, puis détale de plus belle dans un nuage de fumée
func recevoir(_n: int, dir: Vector3) -> void:
	_encaisser(dir)


func recevoir_force(n: int, dir: Vector3, elan: float) -> void:
	if n > 0:
		_encaisser(dir)
	else:
		_v = dir * 7.0 * elan + Vector3(0, 3.0, 0)


func _encaisser(dir: Vector3) -> void:
	if mort or _peur > 0.0:
		return
	if not dore and not butin:
		super.recevoir(9, dir)
		return
	resistance -= 1
	pv = 2 if resistance > 0 else 1
	if resistance <= 0:
		super.recevoir(9, dir)
		return
	super.recevoir(1, dir)
	_peur = 1.7
	_souffle = 0.0
	epuise = false
	_fuite = Vector3.ZERO
	Sons.jouer("ricane", -3, 1.25)
	Effets.gerbe(global_position + Vector3(0, 0.6, 0), 22, Color("d9c4f0"), 0.9, 3.2, Vector3.UP, 180, 0.3, 0.9)
	touche.emit(self, resistance)


func _penser(d: float, p: Vector3, u: Vector3, dist: float, dy: float, pose: bool) -> float:
	var libre := not joueur.bloque and not joueur.abri
	_nerf += d
	match _e:
		"boude":
			_v.x = 0
			_v.z = 0
			if dist < 11.0 and absf(dy) < 3.0 and libre:
				_etat("vu" if dore or butin else "suit")
			return 1.0 + 0.03 * sin(_ph * 2.0)
		"vu":
			_tourner(u, d, 10.0)
			if _t > 0.35:
				_etat("saute")
		"suit":
			## à pas de loup : il se fige dès que Pli le regarde
			var vu_: bool = joueur._face().dot(-u) > 0.55 and dist < 9.0
			_tourner(u, d, 7.0)
			var w := 0.0 if vu_ and dist > 2.2 else (4.6 if dist < 3.0 else 3.0)
			_v.x = u.x * w
			_v.z = u.z * w
			if dist < 0.95 and absf(dy) < 1.0 and joueur._invinc <= 0.0:
				_chiper(u)
			elif _t > 14.0 or dist > 16.0:
				_etat("rentre")
			if vu_:
				return 0.94
		"saute":
			## il file en zigzag, reprend son souffle de temps en temps
			_souffle += d
			_peur -= d
			var las := smoothstep(FATIGUE[0], FATIGUE[1], _souffle)
			if las >= 1.0 and not epuise:
				epuise = true
				fatigue_vue.emit(self)
			var fatigue := _peur <= 0.0 and fmod(_souffle, 5.2) > lerpf(4.1, 1.5, las)
			if _fuite == Vector3.ZERO or _nerf > 0.7 or _mur(p, p + _v * 0.12):
				_nerf = 0.0
				_fuite = _choisir(p, u)
			var w := lerpf(1.6, 0.0, las) if fatigue else lerpf(FUITE if _peur > 0.0 else (7.2 if dist < 9.0 else 4.4), 3.6, las)
			_tourner(_fuite, d, 9.0)
			_v.x = sin(_cap) * w
			_v.z = cos(_cap) * w
			if pose and not fatigue and randf() < d * 2.0:
				_v.y = 3.2
			if randf() < 0.25:
				Effets.gerbe(p, 1, Color("fff3d8"), 0.3, 1.2, Vector3.UP, 60, 0.2, 0.4)
			if fatigue and randf() < d * lerpf(3.0, 9.0, las):
				Effets.gerbe(p + Vector3(0, 1.0, 0), 1, Color("9fd8f0"), 0.18, 1.6, Vector3.UP, 60, 2.0, 0.5)
			if not butin and not dore and dist > 14.0:
				_etat("rentre")
			return 0.9 if fatigue else 1.0
		"sonne", "etourdi", "repos", "prepare":
			_v.x *= exp(-4.0 * d)
			_v.z *= exp(-4.0 * d)
			_peur -= d
			if _t > (0.45 if _peur > 0.0 else 0.9) and pose:
				_etat("saute" if butin or dore else "suit")
		"rentre":
			var r := _maison - p
			r.y = 0
			_tourner(r.normalized(), d, 8.0)
			_v.x = sin(_cap) * 4.0
			_v.z = cos(_cap) * 4.0
			if r.length() < 1.0 or _t > 9.0:
				_etat("boude")
	return 1.0


func _choisir(p: Vector3, u: Vector3) -> Vector3:
	## la direction la plus dégagée, plutôt loin de Pli et pas trop loin de chez lui
	var m := -u
	var b := -99.0
	var h := _maison - p
	h.y = 0
	for k in 9:
		var a := (k - 4) * 0.55 + randf_range(-0.15, 0.15)
		var x := (-u).rotated(Vector3.UP, a)
		var q := p + x * 3.0
		var s := _sol(q)
		var n := x.dot(-u) + randf() * 0.5 + (x.dot(h.normalized()) * 1.6 if h.length() > 16.0 else 0.0)
		if absf(s - p.y) > 1.2:
			n -= 5.0
		if _mur(p, p + x * 2.6):
			n -= 3.0
		if n > b:
			b = n
			m = x
	return m


func _chiper(u: Vector3) -> void:
	_etat("saute")
	joueur.pli.visage.pendant("surpris", 0.8)
	joueur.pousser_ech(Vector3(1.2, 0.8, 1.2))
	Sons.jouer("ricane", -2)
	Effets.gerbe(global_position + Vector3(0, 0.8, 0), 10, Color("ffe08a"), 0.5, 4.0, Vector3.UP, 80, 1.0, 0.6, "petale")
	butin = true
	_fuite = -u
	vole.emit(self)


func _mourir() -> void:
	rendu.emit(self)
	super()


func _animer(_d: float, _p: bool) -> void:
	var v := Vector2(_v.x, _v.z).length()
	var b := sin(_ph * (3.0 + v * 2.6))
	for s in ["L", "R"]:
		var k := 1.0 if s == "L" else -1.0
		parties["Pied" + s].rotation.x = 0.8 * b * k * minf(1.0, v / 3.0)
		parties["Bras" + s].rotation = Vector3(
			(-1.5 + 0.2 * b * k) if _e == "suit" else -0.8 * b * k * minf(1.0, v / 3.0), 0, 0.15 * k
		)
	_m.position.y = absf(b) * 0.10 * minf(1.0, v / 3.0)
	_m.rotation.x = 0.18 * minf(1.0, v / 6.0)
	parties.Queue.rotation.y = 0.4 * sin(_ph * 5.0)
	parties.Sac.rotation = Vector3(0.10 * b, 0, 0.12 * sin(_ph * 7.0))
	parties.Tete.rotation.y = 0.35 * sin(_ph * 1.7) if _e == "boude" else 0.0
