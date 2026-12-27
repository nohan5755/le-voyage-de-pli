class_name Veillee extends Node
## Les temples après l'histoire : à chaque visite, leurs mauvais rêves reviennent. Trois salles à calmer, contre la montre,
## des timbres enfermés dans des bulles, et au bout un feu de camp où tout le monde se repose
const PRIX := 2050  ## 2050-2052 : le temple ; 2053-2055 : les Grandes Orgues
const NOMS := ["Une lune", "Deux lunes", "Trois lunes"]
## temps, en secondes, pour garder trois puis deux lunes
const TEMPS := {"temple": [150.0, 240.0], "temple2": [160.0, 250.0]}
## c : centre de la salle ; r : la place qu'on y prend ; z : on y est ; herse : la grille qui s'ouvre après ; timbre : libéré
const SALLES := {
	"temple":
	[
		{
			"nom": "La salle des cristaux",
			"c": Vector3(0, 0, -20),
			"r": Vector2(7, 6),
			"z": -12.5,
			"herse": 0,
			"timbre": 33,
			"vagues": [["grognon", "grognon", "chauve"], ["grognon", "ronfleur", "chauve"]]
		},
		{
			"nom": "La salle des dalles",
			"c": Vector3(0, 4, -88),
			"r": Vector2(7, 7),
			"z": -80.5,
			"herse": 1,
			"timbre": 36,
			"vagues": [["cracheur", "grognon", "chauve"], ["ronfleur", "grognon", "grognon", "chauve"]]
		},
		{
			"nom": "Le nid du Grand Cauchemar",
			"c": Vector3(0, 4, -124),
			"r": Vector2(9, 9),
			"z": -112.0,
			"herse": -1,
			"timbre": -1,
			"vagues":
			[
				["grognon", "grognon", "cracheur"],
				["ronfleur", "chauve", "chauve", "grognon"],
				["ronfleur", "ronfleur", "cracheur", "chauve"]
			]
		}
	],
	"temple2":
	[
		{
			"nom": "La salle des roues",
			"c": Vector3(0, 0, -20),
			"r": Vector2(6, 6),
			"z": -12.5,
			"herse": 0,
			"timbre": 1100,
			"vagues": [["grognon", "cracheur", "grognon"], ["chauve", "chauve", "fouisseur"]]
		},
		{
			"nom": "La salle des hiboux",
			"c": Vector3(0, 0, -45),
			"r": Vector2(7, 5),
			"z": -37.5,
			"herse": 1,
			"timbre": 1101,
			"vagues": [["fouisseur", "grognon", "chauve"], ["ronfleur", "cracheur", "fouisseur"]]
		},
		{
			"nom": "La chambre de l'Insomnie",
			"c": Vector3(0, 4, -124),
			"r": Vector2(9, 9),
			"z": -112.0,
			"herse": -1,
			"timbre": -1,
			"vagues":
			[
				["fouisseur", "fouisseur", "grognon"],
				["cracheur", "cracheur", "chauve", "chauve"],
				["ronfleur", "fouisseur", "grognon", "cracheur"]
			]
		}
	]
}
var av  # l'aventure
var te: Temple
var en := false
var finie := false
var salle := 0
var vague := -1
var temps := -1.0
var foyer := Vector3.INF
var _reste: Array = []
var _pause := 0.0
var _bulles := {}
var _camp: Array[Node3D] = []
var _meubles := {}
var _dehors := 0.0


func preparer(a) -> void:
	av = a


func _cle() -> String:
	return "veille_" + te.fichier


func lunes(t: float) -> int:
	var T: Array = TEMPS[te.fichier]
	return 3 if t <= T[0] else (2 if t <= T[1] else 1)


static func dire_temps(t: float) -> String:
	return ("%d min %02d" % [int(t) / 60, int(t) % 60]) if t >= 60.0 else ("%d s" % int(t))


func ouvrir(t: Temple) -> void:
	## Pli revient dans un temple dont l'histoire est finie
	te = t
	en = true
	finie = false
	salle = 0
	vague = -1
	temps = -1.0
	foyer = Vector3.INF
	_reste = []
	_meubler()
	for s: Dictionary in SALLES[te.fichier]:
		if s.herse >= 0:
			te.herses[s.herse].position.y = te.v(te.plan.herses[s.herse]).y
		_enfermer(s.timbre)
	var r := float(av.faits.get(_cle(), 0.0))
	av.ui.dire_banniere(
		"La veillée",
		"Le temple rêve encore : calme ses trois salles" if r <= 0.0 else "Ton record : " + dire_temps(r) + ", à toi de jouer",
		"sceau_or"
	)


func fermer() -> void:
	if not en:
		return
	en = false
	av.ui.minuteur = -1.0
	for i in _bulles:
		if is_instance_valid(_bulles[i][0]):
			_bulles[i][0].remove_meta("garde")
			_bulles[i][0].scale = _bulles[i][2]
		if is_instance_valid(_bulles[i][1]):
			_bulles[i][1].queue_free()
	_bulles.clear()
	for m in _camp:
		m.queue_free()
	_camp.clear()


# --- le décor
func _poser(n: String, p: Vector3, cap := 0.0, e := 1.0, col := "") -> MeshInstance3D:
	## une pièce de l'île, installée dans le temple, lanternes allumées
	var m: MeshInstance3D = av.monde.piece(n, p, cap, e, col)
	av.monde.poses[n].erase(m)
	m.reparent(te, false)
	for l in m.get_children():
		if l is OmniLight3D:
			av.monde._lampes.erase(l)
			l.visible = true
			l.light_energy = 1.6
	return m


func _mouton(p: Vector3, rayon: float) -> Mouton:
	var m := Mouton.new()
	m.mailles = av.monde.mailles
	m.mat = av.monde.mat_decor
	m.position = p
	m.rayon = rayon
	te.add_child(m)
	return m


func _meubler() -> void:
	## l'entrée est devenue un lieu où l'on s'arrête : des lanternes, un banc, des fanions, deux moutons
	if _meubles.has(te):
		return
	_meubles[te] = true
	var o := te.fichier == "temple2"
	var l := "Lampion" if o else "Lampe"
	for s: float in [-1.0, 1.0]:
		_poser(l, Vector3(5.4 * s, 0, -3.6), 0.0 if s < 0.0 else 180.0, 1.0, "maille")
		_poser(l, Vector3(3.2 * s, 0, -32.2), 0.0 if s < 0.0 else 180.0, 1.0, "maille")
	_poser("Banc", Vector3(-5.6, 0, 1.0), 0.0, 1.0, "maille")
	if o:
		for q in [[5.5, 1.6, "Citrouille0", 0.75], [4.7, 2.5, "Citrouille1", 0.55], [5.9, 0.4, "Citrouille2", 0.6]]:
			_poser(q[2], Vector3(q[0], 0, q[1]), q[0] * 70.0, q[3], "convexe")
	else:
		_poser("Tonneau", Vector3(5.6, 0, 1.7), 20.0, 1.0, "convexe")
		_poser("Caisse", Vector3(5.5, 0, 0.4), 70.0, 1.0, "convexe")
	_mouton(Vector3(3.2, 0.05, -1.4), 2.2)
	_mouton(Vector3(-3.0, 0.05, -2.2), 2.2)


func _allumer_camp(c: Vector3) -> void:
	## la veillée proprement dite : un feu, des rondins, des moutons, et de quoi rentrer
	foyer = te.origine + c
	te.assombrir()
	_camp.append(_poser("Foyer", c, 0.0, 1.0))
	for a: float in [0.6, 2.2, 3.9]:
		_camp.append(_poser("Rondin", c + Vector3(cos(a), 0, sin(a)) * 2.6, -rad_to_deg(a) + 90.0, 1.0, "maille"))
	var v := Vie.new(av.monde)
	v.set_process(false)
	te.add_child(v)
	v.feu(c + Vector3(0, 0.05, 0))
	_camp.append(v)
	var l := OmniLight3D.new()
	l.position = c + Vector3(0, 1.1, 0)
	l.light_color = Color("ff9f4a")
	l.omni_range = 14.0
	l.light_energy = 0.0
	te.add_child(l)
	_camp.append(l)
	create_tween().tween_property(l, "light_energy", 4.2, 2.6)
	for a: float in [1.4, 4.9]:
		_camp.append(_mouton(c + Vector3(cos(a), 0, sin(a)) * 4.2, 2.0))
	Effets.gerbe(foyer + Vector3(0, 0.6, 0), 26, Color("ffc46a"), 0.8, 4.0, Vector3.UP, 60, -0.4, 1.3)


func _enfermer(i: int) -> void:
	## le timbre d'une salle attend dans une bulle de mauvais rêve
	for m: Node3D in get_tree().get_nodes_in_group("timbres"):
		if m.get_meta("i") == i:
			var b := SphereMesh.new()
			b.radius = 0.62
			b.height = 1.24
			var s := StandardMaterial3D.new()
			s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			s.albedo_color = Color(0.42, 0.22, 0.72, 0.42)
			s.emission_enabled = true
			s.emission = Color("7a4fd0")
			s.emission_energy_multiplier = 0.35
			s.rim_enabled = true
			s.rim = 1.0
			s.roughness = 0.25
			var x := Fabrique.poser(te, b, s, te.to_local(m.global_position))
			_bulles[i] = [m, x, m.scale]
			m.scale *= 0.62
			m.set_meta("garde", true)


func _liberer(i: int) -> void:
	if not _bulles.has(i):
		return
	var q: Array = _bulles[i]
	_bulles.erase(i)
	var p: Vector3 = q[1].global_position
	q[1].queue_free()
	Sons.jouer("pouf", -3, 1.3)
	Effets.gerbe(p, 18, Color("c9b4ff"), 0.7, 3.0, Vector3.UP, 180, -0.4, 0.8)
	if is_instance_valid(q[0]):
		q[0].remove_meta("garde")
		q[0].create_tween().tween_property(q[0], "scale", q[2], 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# --- les vagues
func _naitre_vague(s: Dictionary) -> void:
	var V: Array = s.vagues[vague]
	var p: Vector3 = av.joueur.global_position - te.origine
	var d0 := randf() * TAU
	for i in V.size():
		# en couronne, loin de Pli
		var o := Vector3.ZERO
		for e in 12:
			var a: float = d0 + float(i) / V.size() * TAU + e * 0.7
			o = s.c + Vector3(cos(a) * s.r.x, 0.25, sin(a) * s.r.y) * Vector3(0.82, 1, 0.82)
			if Vector2(o.x - p.x, o.z - p.z).length() > 4.0:
				break
		var x: Ennemi = av.naitre(V[i], te.origine + o, "veillee", te.fichier == "temple2")
		te._ennemis.append(x)
		_reste.append(x)
		Effets.gerbe(x.global_position + Vector3(0, 0.6, 0), 16, Color("c9b4ff"), 0.6, 3.0, Vector3.UP, 180, 0.2, 0.7)
		get_tree().create_timer(0.35 + 0.2 * i).timeout.connect(func(): x.reveiller() if is_instance_valid(x) else null)
	Sons.jouer("ricane", -6, 0.9 + 0.1 * vague)


func _process(d: float) -> void:
	if not en or not te.actif:
		return
	for i in _bulles:
		if is_instance_valid(_bulles[i][1]):
			_bulles[i][1].scale = Vector3.ONE * (1.0 + 0.05 * sin(te._t * 2.6 + i))
	if finie:
		return
	if temps >= 0.0 and not av.occupe and not av.ui.dialogue and not av.cinema.actif:
		temps += d
		# le minuteur dit combien de temps il reste pour garder ses lunes
		var T: Array = TEMPS[te.fichier]
		if av._chrono < 0.0 and av.tournees.cours.is_empty():
			av.ui.minuteur = T[0] - temps if temps < T[0] else (T[1] - temps if temps < T[1] else -1.0)
	var S: Array = SALLES[te.fichier]
	var s: Dictionary = S[salle]
	var p: Vector3 = av.joueur.global_position - te.origine
	if vague < 0:
		if p.z < s.z and absf(p.y - s.c.y) < 2.5 and av.joueur.is_on_floor():
			if temps < 0.0:
				temps = 0.0
				Sons.musique("musique_course")
			vague = 0
			av.joueur.depart = av.joueur.global_position
			av.ui.dire_banniere(s.nom, "Renvoie tous les cauchemars au lit")
			_naitre_vague(s)
		return
	if _pause > 0.0:
		_pause -= d
		if _pause <= 0.0:
			vague += 1
			_naitre_vague(s)
		return
	_reste = _reste.filter(func(e): return is_instance_valid(e) and not e.mort)
	for e: Ennemi in _reste:
		# un cauchemar tombé hors de la salle y revient
		var q: Vector3 = e.global_position - te.origine - s.c
		if q.y < -5.0 or Vector2(q.x, q.z).length() > 19.0:
			e.global_position = te.origine + s.c + Vector3(0, 0.6, 0)
	if not _reste.is_empty():
		return
	if vague + 1 < s.vagues.size():
		_pause = 1.1
		return
	_calmer(s)


func _calmer(s: Dictionary) -> void:
	## une salle retrouve son calme
	av.joueur.soigner()
	Sons.jouer("enigme", -3, 1.0 + 0.1 * salle, 0.0)
	_liberer(s.timbre)
	vague = -1
	salle += 1
	if s.herse >= 0:
		te._ouvrir(s.herse)
		av.ui.dire_banniere("Salle apaisée", "%d sur %d, continue !" % [salle, SALLES[te.fichier].size()])
		return
	_gagner(s)


func _gagner(s: Dictionary) -> void:
	av.journee.noter("veillee")
	finie = true
	av.ui.minuteur = -1.0
	Sons.musique("musique_berceuse")
	Sons.jouer("fanfare", -4, 1.0, 0.0)
	var n := lunes(temps)
	var r := float(av.faits.get(_cle(), 0.0))
	var neuf := r <= 0.0 or temps < r
	if neuf:
		av.faits[_cle()] = snappedf(temps, 0.1)
	_allumer_camp(s.c)
	av.ui.dire_banniere(
		NOMS[n - 1] + " sur trois",
		dire_temps(temps) + (", nouveau record !" if neuf and r > 0.0 else (", record : " + dire_temps(r) if r > 0.0 else "")),
		"sceau_or"
	)
	var b := PRIX + (3 if te.fichier == "temple2" else 0)
	var t0 := te
	for k in n:
		if b + k in av.timbres_pris:
			continue
		av.timbres_pris.append(b + k)
		await get_tree().create_timer(0.7).timeout
		var t: Node3D = av.monde.piece("Timbre", t0.origine + s.c + Vector3(0, 1.4, 0), 0, 1.3)
		t.reparent(t0)
		await av._vers_pli(t, t0.origine)
		Sons.jouer("timbre", -3, 1.0 + 0.1 * k, 0.0)
		av.ui.gagner_timbre(av.timbres_pris.size() - av.voles)
	av._offrir()
	av._maj()
	av.sauver()
	if en:
		av.ui.dire_astuce("E|près du feu : rentrer au village")
