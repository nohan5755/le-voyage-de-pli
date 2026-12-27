class_name EnBallon extends Loisir
## La balade en montgolfière : elle part de son escale, près du pont de Flanelle, fait le tour de l'île et revient. On peut sauter quand on veut
const ESCALE := Vector3(7.0, 0.27, 116.0)
var duree := 74.0  ## secondes pour le tour complet
const TAILLE := 1.25
var en := false
var _b: MeshInstance3D
var _estrade: MeshInstance3D
var _tour := Curve3D.new()
var _u := 0.0  ## part du trajet, de 0 à 1
var _part := false
var _t := 0.0
var _bouffee := 0.0


func preparer(a: Aventure) -> void:
	super(a)
	_estrade = av.flanelle.piece("Escale", ESCALE - Flanelle.PLACE, 25.0, 1.0, "maille")
	_b = av.flanelle.piece("Ballon", _repos() - Flanelle.PLACE, 0.0, TAILLE)
	# une boucle large et lente : la montée, les vergers, les crêtes, les orgues, et retour par la bergerie
	var P := [
		_repos(),
		ESCALE + Vector3(2, 13, 3),
		Vector3(44, 27, 122),
		Vector3(66, 33, 158),
		Vector3(42, 37, 196),
		Vector3(0, 41, 186),
		Vector3(-44, 36, 192),
		Vector3(-64, 32, 156),
		Vector3(-36, 26, 122),
		ESCALE + Vector3(-3, 12, 1),
		_repos()
	]
	for i in P.size():
		var v: Vector3 = (P[mini(i + 1, P.size() - 1)] - P[maxi(i - 1, 0)]) * 0.19
		if i in [0, P.size() - 1]:
			v = Vector3(0, 4.0 if i == 0 else -4.0, 0)
		_tour.add_point(P[i], -v, v)


func _repos() -> Vector3:
	return ESCALE + Vector3(0, 0.50, 0)


func ouvert() -> bool:
	return av.mission >= 8


func appliquer() -> void:
	_b.visible = ouvert()
	_estrade.visible = ouvert()
	_estrade.get_child(_estrade.get_child_count() - 1).process_mode = Node.PROCESS_MODE_INHERIT
	for c in _estrade.find_children("*", "StaticBody3D", true, false):
		c.collision_layer = 1 if ouvert() else 0


func invite() -> String:
	if not ouvert() or _part or av.temple.actif or av.courses.en != "" or not av.tournees.cours.is_empty():
		return ""
	return "Monter dans la montgolfière" if j.global_position.distance_to(_repos()) < 2.3 else ""


func agir() -> void:
	en = true
	_part = true
	_u = 0.0
	_t = 0.0
	var a := _estrade.global_basis.z
	prendre_place(_nacelle(), PI, "repos", _repos() + a * 1.35 + Vector3(0, 0.1, 0))
	av.cam.large = 1.55
	Sons.jouer("saut", -8, 1.1)
	Sons.jouer("souffle", -6, 0.6)
	av.ui.dire_banniere("Tout le monde à bord !", "Un tour de Flanelle, vu d'en haut", "sceau_or")
	av.ui.dire_astuce("Souris|regarder|Espace|sauter de la nacelle, et planer")


func _nacelle() -> Vector3:
	return _b.global_position + Vector3(0, 0.42 * TAILLE, 0)


func invite_place() -> String:
	return ""


func _process(d: float) -> void:
	if not _part or av.cinema.actif:
		return
	_t += d
	_u = minf(1.0, _u + d / duree)
	var l := _tour.get_baked_length()
	# il décolle et se pose en douceur
	var k := _u * _u * (3.0 - 2.0 * _u) * 0.5 + _u * 0.5
	_b.global_position = _tour.sample_baked(l * k, true)
	var bal := smoothstep(0.0, 0.06, _u) * (1.0 - smoothstep(0.94, 1.0, _u))
	_b.rotation = Vector3(0.035 * sin(_t * 0.7), 0.25 * sin(_t * 0.09), 0.04 * sin(_t * 0.6)) * bal
	_bouffee -= d
	if _bouffee < 0.0:
		_bouffee = randf_range(5.0, 9.0)
		if _b.global_position.distance_to(j.global_position) < 20.0:
			Sons.jouer("souffle", -14, 0.5)
			Effets.gerbe(_b.global_position + Vector3(0, 2.7 * TAILLE, 0), 8, Color("ffc46a"), 0.4, 3.0, Vector3.UP, 20, -0.4, 0.7)
	if en:
		if j.etat != "pose":
			_descendre()
		else:
			j.suivre_place(_nacelle())
			if _u > 0.30 and not av.faits.has("ballon_fait"):
				av.faits["ballon_fait"] = 1
				av.mots.vu("ballon", "")
			if _u >= 1.0:
				av.mots.vu("ballon", "")
				j.quitter_place()
				_descendre()
				Sons.jouer("reception", -12)
	if _u >= 1.0:
		_part = false
		_b.rotation = Vector3.ZERO


func _descendre() -> void:
	en = false
	av.cam.large = 1.0
	av.ui.dire_astuce("")
	if _u < 0.97 and _u > 0.03:
		Sons.jouer("ressource", -5, 1.0)
		av.ui.dire_astuce("Espace|garder en l'air pour planer")
