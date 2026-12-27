class_name Tournees extends Node
## Ce qu'il y a à faire quand l'histoire se repose : courses, tournée du jour, citrouille de Marron, événements de la nuit
const PRIX := {"courses": 2000, "nuits": 2010, "jours": 2020, "glissades": 2060, "lettres": 2070}
const ORDRE := ["moulin", "temple", "iles", "cretes", "ronde"]
const BORNES := [
	"village", "moulin", "temple", "iles", "cretes", "ronde", "ficelle", "luge_moulin", "luge_colline", "luge_flanelle"
]
## chaque course s'ouvre quand l'histoire l'a fait découvrir. clé : [mission, où]
const OUVRE := {
	"village": [2, "Elle part devant le Relais"],
	"moulin": [3, "Elle part du pied du moulin"],
	"iles": [4, "Elle part de la plus haute des petites îles"],
	"temple": [5, "Elle part de la colline du temple"],
	"cretes": [8, "Elle part des crêtes de Flanelle, au nord-ouest"],
	"ficelle": [10, "Elle part à côté de Ficelle"],
	"ronde": [12, "Elle part à l'est de Flanelle, près du grand souffle"],
	"luge_moulin": [3, "En haut du moulin, à dévaler sur la cape"],
	"luge_colline": [5, "Au sommet de la colline du temple"],
	"luge_flanelle": [8, "Au moulinet du plateau, à Flanelle"]
}
## nom, façon, destinataires, secondes
const COURRIER := [
	["Un soufflé au fromage", "fragile", ["Toufik"], 0.0],
	["Trois cartes postales", "tour", ["Bernique", "Lichen", "Zephyrine"], 120.0],
	["Un télégramme", "urgent", ["Oscar"], 75.0],
	["Un vase bleu", "fragile", ["Seraphin"], 0.0],
	["Des croissants chauds", "urgent", ["Girolle"], 40.0],
	["La gazette du matin", "tour", ["Girolle", "Tricotin", "Marron"], 100.0],
	["Une tarte aux prunes", "fragile", ["Puce"], 0.0],
	["Un colis qui fait tic-tac", "urgent", ["Ficelle"], 65.0],
	["Des œufs frais", "fragile", ["Tricotin"], 0.0],
	["Deux invitations", "tour", ["Cachet", "Aurore"], 100.0],
	["Une lettre parfumée", "urgent", ["Zephyrine"], 40.0]
]
const SITES := [
	[1, 30, -12],
	[1, -14, 22],
	[1, 14, 30],
	[1, 40, 8],
	[1, 0, -44],
	[1, -30, -30],
	[2, -14, -16],
	[2, 22, -8],
	[2, 8, 20],
	[2, -34, 8],
	[2, 34, 18],
	[2, -6, 24]
]
var av: Aventure
var cours := {}
var _bornes := {}
var _colis: MeshInstance3D
var _vie := 0
var _etoile: Node3D
var _or: Chipeur
var _etait_nuit := true
var _t := 0.0
var _kiosque: Label3D


func preparer(a: Aventure) -> void:
	av = a
	_etait_nuit = true
	av.courses.ratee.connect(func(_k): av.ui.dire_banniere("Trop tard !", "Retour au départ : on recommence"))
	for k in BORNES:
		var p: Vector3 = av.courses.depart(k)
		var v: Vector3 = ((av.courses.points(k)[0] - p) * Vector3(1, 0, 1)).normalized()
		var luge: bool = k in Courses.LUGES
		var m := av.monde.piece(
			"DepartLuge" if luge else "Anneau",
			av.courses._terre(p + v * 1.6) if luge else p + v * 2.4 + Vector3(0, 2.1, 0),
			0,
			1.0 if luge else 2.6
		)
		m.reparent(av.flanelle if Courses.TRACES[k][1] == 2 else av.monde)
		m.rotation.y = atan2(v.x, v.z)
		Effets.halo(m, Color("ffc53d"), 1.2, 0.5)
		var l := Fabrique.etiquette(m, 64, 18, 0.0035 if not luge else 0.0088)
		l.position = Vector3(0, 0.95 if not luge else 3.7, 0)
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.visibility_range_end = 28.0
		l.visibility_range_end_margin = 5.0
		m.set_meta("l", l)
		_bornes[k] = m
	_kiosque = Fabrique.etiquette(av.monde, 80, 20, 0.004)
	_kiosque.position = kiosque() + Vector3(0, 4.6, 0)
	Langue.poser(_kiosque, "Tournée du jour")
	_kiosque.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_kiosque.visibility_range_end = 32.0
	_kiosque.visibility_range_end_margin = 5.0
	av.joueur.vie_changee.connect(_choc)
	appliquer()


func kiosque() -> Vector3:
	return Vector3(6.9, 0.4, -12.9)


func ouvert() -> bool:
	return av.connait_flanelle()


func appliquer() -> void:
	_kiosque.visible = ouvert()
	_annoncer()
	for k in BORNES:
		_bornes[k].visible = (
			libre(k) and (av.courses.en == "" or (av.courses.en == k and k in Courses.LUGES)) and not av.cinema.actif
		)
		var r: float = av.faits.get("temps_" + k, 0.0)
		Langue.poser(_bornes[k].get_meta("l"), Courses.TRACES[k][0] + ("\n%.1f s" % r if r > 0.0 else ""))


func _annoncer() -> void:
	## une course vient de s'ouvrir : on le dit une fois, et une partie déjà avancée ne les entend pas toutes d'un coup
	var neuves := BORNES.filter(func(k): return libre(k) and k not in av.faits.get("courses_dites", []))
	if neuves.is_empty():
		return
	av.faits["courses_dites"] = av.faits.get("courses_dites", []) + neuves
	if not av.commence:
		return
	if neuves.size() > 2:
		av.ui.dire_banniere("%d nouvelles courses" % neuves.size(), "Elles t'attendent sur la carte", "sceau_or")
	elif neuves.size() == 2:
		for k in neuves:
			av.ui.dire_banniere(
				("Nouvelle glissade : " if k in Courses.LUGES else "Nouvelle course : ") + Courses.TRACES[k][0],
				OUVRE[k][1],
				"sceau_or"
			)
	else:
		av.ui.dire_banniere(
			("Nouvelle glissade : " if neuves[0] in Courses.LUGES else "Nouvelle course : ") + Courses.TRACES[neuves[0]][0],
			OUVRE[neuves[0]][1],
			"sceau_or"
		)


## --- ce que propose la touche E
func invite() -> String:
	if av.temple.actif:
		return ""
	if (
		ouvert()
		and cours.is_empty()
		and av._chrono < 0.0
		and av.courses.en == ""
		and av.joueur.global_position.distance_to(kiosque()) < 4.0
	):
		return "Prendre la tournée"
	if borne() != "":
		return "Glisser" if borne() in Courses.LUGES else "Courir"
	return ""


func libre(k: String) -> bool:
	return av.mission >= OUVRE[k][0]


func borne() -> String:
	if av.courses.en != "" or not cours.is_empty():
		return ""
	for k in BORNES:
		if libre(k) and av.joueur.global_position.distance_to(av.courses.depart(k)) < 2.6:
			return k
	return ""


func agir() -> void:
	var k := borne()
	if k != "":
		av.courses.tracer(k)
		Sons.jouer("fanfare", -8, 1.3, 0.0)
		av.ui.dire_banniere(
			Courses.TRACES[k][0],
			(
				"%d %s en %d secondes"
				% [Courses.TRACES[k][3].size(), "portes" if k in Courses.LUGES else "cerceaux", av.courses.duree(k)]
			),
			"sceau_or"
		)
		if k in Courses.LUGES:
			av.ui.dire_astuce("C|s'asseoir sur la cape, et la pente fait le reste")
			return
		av.ui.dire_astuce("Espace|garder en l'air ; le chrono part au premier cerceau")
		return
	var n: int = av.faits.get("tournees", 0)
	var c: Array = COURRIER[n % COURRIER.size()]
	_partir({"nom": c[0], "mode": c[1], "qui": c[2].duplicate(), "t": c[3], "src": "kiosque"})


func _partir(c: Dictionary) -> void:
	cours = c
	_vie = av.joueur.vie
	_colis = Fabrique.poser(
		av.joueur.pli,
		av.monde.mailles["Citrouille0" if c.src == "citrouille" else ("Lettre" if c.mode == "tour" else "Colis")],
		av.monde.mat_decor,
		Vector3(0, 1.22, -0.05)
	)
	var b := _colis.get_aabb().size
	_colis.scale = Vector3.ONE * (0.46 / maxf(b.x, maxf(b.y, b.z)))
	Sons.jouer("lettre", -2)
	av.ui.dire_banniere(
		c.nom,
		{
			"fragile": "Fragile ! Pas un seul coup",
			"urgent": "Urgent ! %d secondes" % c.t,
			"tour": "%d adresses, %d secondes" % [c.qui.size(), c.t]
		}[c.mode],
		"sceau_or"
	)
	av.ui.dire_astuce(
		{
			"fragile": "!|évite les monstres, ou pare leurs coups",
			"urgent": "!|coupe par les airs",
			"tour": "!|commence par la plus proche"
		}[c.mode]
	)
	av._maj()


func _lacher() -> void:
	if is_instance_valid(_colis):
		_colis.queue_free()
	if cours.get("t", 0.0) > 0.0:
		av.ui.minuteur = -1.0
	cours = {}


func _choc() -> void:
	var v := av.joueur.vie
	var perdu := v < _vie
	_vie = v
	if not perdu or cours.get("mode", "") != "fragile":
		return
	var p := av.joueur.global_position + Vector3(0, 1.6, 0)
	Effets.gerbe(p, 30, Color("ffb35a") if cours.src == "citrouille" else Color("fff3d8"), 1.0, 5.0, Vector3.UP, 120, 1.6, 0.9)
	Sons.jouer("ecrase", -3, 1.4)
	if cours.src == "citrouille":
		av.faits["puree"] = 1
	var ou := "Marron en a une autre" if cours.src == "citrouille" else "Il y en a un autre au kiosque"
	_lacher()
	av.ui.dire_banniere("Patatras…", ou)
	av._maj()


func conversation(k: String) -> Array:
	if not ouvert():
		return []
	if k == "Girolle" and cours.get("src", "") == "citrouille":
		return [
			"Girolle.citrouillefin",
			func():
				_lacher()
				av.faits["citrouille"] = 1
				_gagner("jours")
		]
	if k in cours.get("qui", []):
		return [k + ".merci", func(): _remettre(k)]
	if k == "Marron" and av.mission >= 8 and not av.faits.has("citrouille"):
		if cours.get("src", "") == "citrouille":
			return ["Marron.citrouille1", Callable()]
		if cours.is_empty():
			return [
				"Marron.puree" if av.faits.has("puree") else "Marron.citrouille",
				func():
					_partir(
						{"nom": "La citrouille de Marron", "mode": "fragile", "qui": ["Girolle"], "t": 0.0, "src": "citrouille"}
					)
			]
	return []


func _remettre(k: String) -> void:
	cours.qui.erase(k)
	Sons.jouer("cristal", -4, 1.2, 0.0)
	Effets.gerbe(
		av.pnj[k].global_position + Vector3(0, 1.6, 0), 14, Color("ffd86a"), 0.8, 3.0, Vector3.UP, 120, 1.0, 0.8, "petale"
	)
	if not cours.qui.is_empty():
		av.ui.dire_banniere("Et d'une !" if cours.qui.size() == 2 else "Plus qu'une !", cours.nom)
		av._maj()
		return
	var no: String = cours.nom
	_lacher()
	av.faits["tournees"] = av.faits.get("tournees", 0) + 1
	av.ui.dire_banniere(no, "Livré, sans une égratignure", "sceau_ok")
	_gagner("jours")


## --- les prix : un timbre tant que la collection n'est pas finie, puis un cœur et des confettis
func _gagner(c: String, rang := -1) -> void:
	var i0: int = PRIX[c]
	var n: int = GardeRobe.COLLECTIONS[c][1].size()
	av.joueur.soigner()
	var id := -1
	if rang >= 0:
		id = i0 + rang if (i0 + rang) not in av.timbres_pris else -1
	else:
		for i in n:
			if (i0 + i) not in av.timbres_pris:
				id = i0 + i
				break
	Effets.gerbe(av.joueur.global_position + Vector3(0, 1, 0), 30, Color("ffd86a"), 1.2, 5.0, Vector3.UP, 100, 1.5, 1.4, "petale")
	if id >= 0:
		av.timbres_pris.append(id)
		av.ui.gagner_timbre(av.timbres_pris.size() - av.voles)
		Sons.jouer("timbre", -3, 1.2, 0.0)
		av.ui.dire_banniere("Un nouveau timbre", GardeRobe.COLLECTIONS[c][0], "sceau_or")
		av._offrir()
	appliquer()
	av._maj()
	av.sauver()
	av._fete()


## une course libre terminée ; celles de l'histoire restent dans Aventure._epreuve_finie
func course_finie(k: String, x: float) -> void:
	av.journee.noter("glissade" if k in Courses.LUGES else "course")
	var r: float = av.faits.get("temps_" + k, 0.0)
	var mieux := r <= 0.0 or x < r
	if mieux:
		av.faits["temps_" + k] = snappedf(x, 0.1)
	av.ui.dire_banniere(
		"%.1f secondes" % x,
		"Nouveau record !" if mieux and r > 0.0 else (Courses.TRACES[k][0] if mieux else "Record à battre : %.1f s" % r),
		"sceau_ok"
	)
	while not av.joueur.is_on_floor():
		await get_tree().process_frame
	if k in ORDRE:
		_gagner("courses", ORDRE.find(k))
		return
	if k in Courses.LUGES:
		_gagner("glissades", Courses.LUGES.find(k))
		return
	av.joueur.soigner()
	Effets.gerbe(av.joueur.global_position + Vector3(0, 1, 0), 30, Color("ffd86a"), 1.2, 5.0, Vector3.UP, 100, 1.5, 1.4, "petale")
	appliquer()
	av._maj()
	av.sauver()
	av._fete()


## --- la nuit : une étoile tombe, ou un Chipeur doré rôde
func sites() -> Array:
	## les endroits dégagés, posés au sol : ni un toit, ni un arbre
	var l := []
	for s in SITES:
		var h := Vector3(s[1], 30, s[2] + (av.flanelle.position.z if s[0] == 2 else 0.0))
		var r := Fabrique.rayon(av.joueur, h, h - Vector3(0, 40, 0), 3)
		if r and r.position.y < 2.2 and r.normal.y > 0.8:
			l.append(r.position)
	return l


func _site() -> Vector3:
	var p := av.joueur.global_position
	var l := sites().filter(func(q): return q.distance_to(p) > 22.0 and q.distance_to(p) < 85.0)
	return l.pick_random() if not l.is_empty() else Vector3.INF


func nuit_tombe(quoi := "") -> void:
	var s := _site()
	if not s.is_finite():
		return
	var n: int = av.faits.get("nuits", 0)
	av.faits["nuits"] = n + 1
	if quoi == "":
		quoi = "etoile" if n % 2 == 0 else "or"
	if quoi == "or":
		_or = av.naitre("chipeur", s + Vector3(0, 0.3, 0), "", s.z > 80.0)
		_or.dore = true
		_or.set_meta("or", 1)
		Effets.halo(_or, Color("ffd34d"), 1.7, 0.8).position.y = 0.9
		av.ui.dire_banniere("Un Chipeur doré rôde", "Attrape-le avant l'aube", "sceau_or")
		Sons.jouer("ricane", -4)
		return
	_etoile = Node3D.new()
	av.add_child(_etoile)
	var m := MeshInstance3D.new()
	m.mesh = _forme()
	var q := Palette.perso(Color("ffd34d")).duplicate()
	q.set_shader_parameter("eclat", Color("fff6c0"))
	q.set_shader_parameter("flash", 0.5)
	m.material_override = q
	_etoile.add_child(m)
	Effets.halo(m, Color("ffe89a"), 2.6, 0.9)
	_etoile.set_meta("m", m)
	var de := s + Vector3(-46, 62, -30)
	_etoile.global_position = de
	Sons.jouer("etoile", 0, 0.9, 0.0)
	av.ui.dire_banniere("Une étoile est tombée", "Va la ramasser avant l'aube", "sceau_or")
	var w := create_tween()
	(
		w
		. tween_method(
			func(x: float):
				if is_instance_valid(_etoile):
					_etoile.global_position = de.lerp(s + Vector3(0, 1.2, 0), x)
					Effets.gerbe(_etoile.global_position, 2, Color("ffe89a"), 0.7, 1.0, Vector3.UP, 180, 0.0, 1.1, "petale"),
			0.0,
			1.0,
			2.2
		)
		. set_trans(Tween.TRANS_QUAD)
		. set_ease(Tween.EASE_IN)
	)
	await w.finished
	if is_instance_valid(_etoile):
		_etoile.set_meta("la", 1)
		Effets.anneau(s + Vector3(0, 0.3, 0), 7.0, Color("ffe89a"), 0.8)
		Effets.gerbe(s, 40, Color("ffe89a"), 1.4, 7.0, Vector3.UP, 80, 1.0, 1.4, "petale")
		Sons.jouer("cristal", 0, 0.7, 0.0)
	if is_instance_valid(_etoile):
		var f := Fabrique.poser(
			_etoile, Fabrique.tube(0.9, 0.5, 30.0), Fabrique.nuance("courant", {"force": 0.8}), Vector3(0, 14, 0)
		)
		f.name = "Rai"
		av._maj()


func or_rendu(_e: Chipeur) -> void:
	_or = null
	av.ui.dire_banniere("Le Chipeur doré est pris !", "Il promet de ne plus recommencer. Encore.", "sceau_ok")
	_gagner("nuits")


static var _f: ArrayMesh


static func _forme() -> ArrayMesh:
	## une étoile à cinq branches, bombée
	if _f:
		return _f
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var P := []
	for i in 10:
		var a := i * TAU / 10.0 + PI / 2
		var r := 0.62 if i % 2 == 0 else 0.30
		P.append(Vector3(cos(a) * r, sin(a) * r, 0))
	for i in 10:
		for s in [1.0, -1.0]:
			var c := Vector3(0, 0, 0.24 * s)
			var a: Vector3 = P[i]
			var b: Vector3 = P[(i + 1) % 10]
			var T := [c, b, a] if s > 0 else [c, a, b]
			var n: Vector3 = (T[2] - T[0]).cross(T[1] - T[0]).normalized()
			for v in T:
				st.set_normal(n)
				st.set_color(Color.WHITE)
				st.add_vertex(v)
	_f = st.commit()
	return _f


## --- sur la carte et dans le ciel
func marqueurs() -> Array:
	var l := []
	for k in cours.get("qui", []):
		l.append({"p": av.pnj[k].global_position + Vector3(0, 2.4, 0), "icone": "sceau_or"})
	if is_instance_valid(_etoile) and _etoile.has_meta("la"):
		l.append({"p": _etoile.global_position + Vector3(0, 1.6, 0), "icone": "sceau_or"})
	if is_instance_valid(_or):
		l.append({"p": _or.global_position + Vector3(0, 2.4, 0), "icone": "sceau_or"})
	if av.courses.en != "" and not av.courses.histoire():
		var c := av.courses.cible()
		if c.is_finite():
			l.append({"p": c})
	return l


## l'étoile tombée ou le Chipeur doré de la nuit, pour la liste des quêtes
func trouvailles() -> Array:
	var l := []
	if is_instance_valid(_etoile) and _etoile.has_meta("la"):
		l.append(
			Quetes._quete("Une étoile est tombée", "Ramasse-la avant l'aube", [_etoile.global_position], "i_timbre", "", true)
		)
	if is_instance_valid(_or):
		l.append(Quetes._quete("Un Chipeur doré rôde", "Attrape-le avant l'aube", [_or.global_position], "i_timbre", "", true))
	return l


func fanions() -> Array:
	return BORNES.filter(libre).map(func(k): return av.courses.depart(k))


func _process(d: float) -> void:
	if not av or not av.commence:
		return
	_t += d
	for k in BORNES:
		# pendant une course, seuls ses propres cerceaux restent dans le ciel
		_bornes[k].visible = (
			libre(k) and (av.courses.en == "" or (av.courses.en == k and k in Courses.LUGES)) and not av.cinema.actif
		)
		if _bornes[k].visible and k not in Courses.LUGES:
			_bornes[k].rotation.z = 0.10 * sin(_t * 1.4 + k.length())
	if cours.get("t", 0.0) > 0.0 and not av.occupe and av.ui.dialogue.is_empty():
		cours.t -= d
		av.ui.minuteur = maxf(cours.t, 0.0)
		if cours.t <= 0.0:
			cours.t = 0.001
			_lacher()
			Sons.jouer("vide", -2, 0.8)
			av.ui.dire_banniere("Trop tard !", "Le kiosque garde toujours une tournée")
			av._maj()
	var nuit := av.monde.est_nuit()
	if nuit and not _etait_nuit and ouvert() and not av.temple.actif and not av.occupe:
		nuit_tombe()
	elif not nuit and _etait_nuit:
		if is_instance_valid(_etoile):
			Effets.gerbe(_etoile.global_position, 16, Color("ffe89a"), 0.8, 3.0)
			_etoile.queue_free()
		if is_instance_valid(_or):
			Effets.gerbe(_or.global_position + Vector3(0, 0.8, 0), 20, Color("ffd34d"), 0.8, 3.0)
			av.joueur.ennemis.erase(_or)
			_or.queue_free()
	_etait_nuit = nuit
	if is_instance_valid(_etoile):
		var m: Node3D = _etoile.get_meta("m")
		m.rotation.y = _t * (2.0 if _etoile.has_meta("la") else 12.0)
		m.position.y = 0.12 * sin(_t * 2.0)
		if _etoile.has_meta("la") and av.joueur.global_position.distance_to(_etoile.global_position) < 2.0:
			_etoile.queue_free()
			_etoile = null
			Sons.jouer("etoile", 0, 1.4, 0.0)
			av.ui.dire_banniere("Une étoile dans la besace", "Elle est encore tiède", "sceau_ok")
			_gagner("nuits")
