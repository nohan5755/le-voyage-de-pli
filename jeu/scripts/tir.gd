class_name Tir extends Node3D
## Ce qu'un mauvais rêve crache : vole droit, se renvoie au bouclier ou d'une bourrasque
var joueur: Joueur
var de: Node3D
var v := Vector3.ZERO
var renvoye := false
var force := 1
var rayon := 0.32
var _t := 0.0
var _m: Node3D
var _axe := Vector3.RIGHT
var chute := 0.0
var teinte := Color("ffb070")


static func lancer(
	p: Node3D,
	forme: Mesh,
	mat: Material,
	o: Vector3,
	vit: Vector3,
	j: Joueur,
	source: Node3D,
	e := 1.0,
	col := Color("ffb070"),
	tombe := 0.0
) -> Tir:
	var t := Tir.new()
	p.add_child(t)
	t.global_position = o
	t.v = vit
	t.joueur = j
	t.de = source
	t.chute = tombe
	t.teinte = col
	t.rayon = 0.32 * e
	t._m = Fabrique.poser(t, forme, mat)
	t._m.scale = Vector3.ONE * e
	t._axe = vit.normalized().cross(Vector3.UP).normalized()
	Effets.halo(t, col, 0.75 * e, 0.6)
	j.tirs.append(t)
	return t


func finir(eclat := true) -> void:
	if eclat:
		Effets.gerbe(global_position, 8, teinte, 0.45, 3.0, Vector3.UP, 180, 2.0, 0.4)
		Sons.jouer("pouf", -12, 1.7)
	joueur.tirs.erase(self)
	queue_free()


func renvoyer(dir := Vector3.ZERO) -> void:
	## repart vers qui l'a lancé, plus vite, sans jamais le manquer
	renvoye = true
	_t = 0.0
	chute = 0.0
	var but := _but() - global_position
	if not is_instance_valid(de):
		but = dir if dir != Vector3.ZERO else -v
	v = but.normalized() * maxf(v.length() * 1.7, 17.0)
	teinte = Color("8fe3ff")
	Effets.anneau(global_position, 1.8, Color("bff3ff"), 0.35, false)
	Effets.gerbe(global_position, 12, Color("e8fbff"), 0.5, 6.0, v.normalized(), 40, 0.5, 0.4)
	Sons.jouer("renvoi", -2)


func _but() -> Vector3:
	return de.global_position + Vector3(0, de.get_meta("milieu", 0.6), 0) if is_instance_valid(de) else global_position + v


func _process(d: float) -> void:
	_t += d
	if _t > 6.0 or (joueur.bloque and not renvoye):
		finir(_t < 6.0)
		return
	if renvoye and is_instance_valid(de):
		v = v.lerp((_but() - global_position).normalized() * v.length(), 1.0 - exp(-12.0 * d))
	v.y -= chute * d
	var p := global_position
	var q := p + v * d
	_m.rotate(_axe, d * 9.0)
	if randf() < 0.35:
		Effets.gerbe(p, 1, teinte, 0.22, 0.4, Vector3.UP, 180, 0.0, 0.4)
	if renvoye:
		for e in joueur.ennemis:
			if (
				is_instance_valid(e)
				and not e.mort
				and (e.global_position + Vector3(0, e.get_meta("milieu", 0.6), 0)).distance_to(q) < 0.8 + e.rayon
			):
				(
					e.renvoi(force, v.normalized())
					if e.has_method("renvoi")
					else e.recevoir(force + 1, Vector3(v.x, 0, v.z).normalized())
				)
				finir()
				return
	else:
		var c := joueur.global_position + Vector3(0, 0.55, 0)
		var w := c - q
		if w.length() < 0.50 + rayon:
			match joueur.parer(v.normalized()):
				"parfait":
					renvoyer()
					return
				"bloque":
					finir()
					return
				_:
					if joueur.etat == "attaque":
						finir()
						return
					if joueur._invinc <= 0.0:
						joueur.blesser(Vector3(v.x, 0, v.z).normalized())
						finir()
						return
	if Fabrique.rayon(self, p, q):
		finir()
		return
	global_position = q
