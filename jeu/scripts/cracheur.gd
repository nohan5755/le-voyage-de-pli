class_name Cracheur extends Ennemi
## La Crache-marron garde ses distances et vise. Un marron renvoyé la met par terre d'un coup
var bogue: Mesh
var mat: Material
var _salve := 0


func _penser(d: float, p: Vector3, u: Vector3, dist: float, dy: float, pose: bool) -> float:
	_v.x *= exp(-7.0 * d)
	_v.z *= exp(-7.0 * d)
	var libre := not joueur.bloque and not joueur.abri
	match _e:
		"boude":
			if dist < 13.0 and absf(dy) < 5.0 and libre:
				_etat("vu")
				_v.y = 3.0
				Sons.jouer("grogne", -7, 1.4)
			return 1.0 + 0.04 * sin(_ph * 2.0)
		"vu":
			_tourner(u, d, 8.0)
			if _t > 0.6:
				_etat("suit")
		"suit":
			_tourner(u, d, 6.0)
			if pose and dist < 4.2 and _t > 0.35:
				_v = (-u + u.cross(Vector3.UP) * _cote * 0.7).normalized() * 5.2 + Vector3(0, 3.6, 0)
				_t = 0.0
				_cote = -_cote
				Sons.jouer("pas", -13, 0.7)
			elif _t > 1.3 and dist < 15.0 and _mon_tour():
				_etat("prepare")
			elif dist > 19.0:
				_etat("boude")
		"prepare":
			## elle inspire : le ventre gonfle, c'est le moment de lever la cape
			_tourner(u, d, 7.0)
			var g := minf(1.0, _t / 0.75)
			_m.position = Vector3(0.02 * sin(_t * 60.0) * g, 0, 0)
			if randf() < 0.4:
				Effets.gerbe(p + Vector3(0, 0.55, 0) + u * 1.6, 1, Color("ffe6b0"), 0.2, 4.0, -u, 10, 0.0, 0.28)
			if _t > 0.85:
				_m.position = Vector3.ZERO
				_tirer(u)
				_salve += 1
				_etat("repos")
			return 1.0 + 0.24 * g
		"repos":
			if _t > (0.45 if automne and _salve % 2 == 1 else 1.9):
				_etat("prepare" if automne and _salve % 2 == 1 and dist < 15.0 else "suit")
			return 0.86 + 0.14 * minf(1.0, _t * 3.0)
		"sonne", "rentre", "saute":
			if _t > 1.4 and pose:
				_etat("suit")
			return 0.9 + 0.05 * sin(_ph * 12.0)
	return 1.0


func _tirer(u: Vector3) -> void:
	var o := global_position + Vector3(0, 0.55, 0) + u * 0.75
	var c := joueur.global_position + Vector3(0, 0.5, 0) + Vector3(joueur.velocity.x, 0, joueur.velocity.z) * 0.18
	_v = -u * 4.0
	_ech = 0.7
	Sons.jouer("crache", -3, 1.0, 0.1)
	Effets.gerbe(o, 9, Color("fff3d8"), 0.35, 4.0, u, 30, 0.0, 0.35)
	Tir.lancer(get_parent(), bogue, mat, o, (c - o).normalized() * 9.5, joueur, self, 1.0)


func renvoi(_n: int, dir: Vector3) -> void:
	recevoir_force(4, Vector3(dir.x, 0, dir.z).normalized(), 1.5)


func _animer(d: float, pose: bool) -> void:
	var o := 0.5 * sin(_ph * 4.0) * 0.4
	parties.Feuilles.rotation = Vector3(
		-0.5 if _e == "prepare" else (0.4 if _e == "sonne" else 0.0) + clampf(-_v.y * 0.06, -0.4, 0.4), 0, o * 0.3
	)
	for s in ["L", "R"]:
		parties["Pied" + s].rotation.x = lerpf(parties["Pied" + s].rotation.x, 0.0 if pose else 0.6, 10.0 * d)
