class_name Peche extends Loisir
## La pêche : on lance, on attend, et quand le bouchon plonge on appuie sur E. Tout mord, même ce qui n'est pas un poisson
## ce qui mord : [pièce, nom, ce qu'on en dit, chance]
const PRISES := {
	"echarpe": ["PoissonEcharpe", "Un poisson-écharpe", "Frileux, mais très élégant", 26],
	"oreiller": ["PoissonOreiller", "Un poisson-oreiller", "Il ronfle. Doucement, on le remet", 22],
	"lune": ["PoissonLune", "Un poisson-lune", "Il a l'air de savoir quelque chose", 14],
	"botte": ["Botte", "Une botte", "Pointure : beaucoup trop grand", 16],
	"bouteille": ["BouteilleMot", "Une bouteille", "", 12],
	"reveil": ["Reveil", "Un réveil", "Il retarde de cent hivers", 10]
}
const MESSAGES := [
	"« Bonjour. Fin du message. »",
	"« Rendez-moi ma botte. — Un inconnu »",
	"« Celui qui lit ceci est très gentil. »",
	"« La mer est grande, j'ai vérifié. »",
	"« Ne réveillez pas l'eau. »"
]
const TOUFIK := ["Joli.", "Zzz… bravo.", "Moi, j'ai eu une algue.", "Doucement, tu réveilles l'eau."]
## les coins : [place, où regarder, hauteur de l'eau]
const COINS := [
	[Vector3(70.85, 0, 10.6), Vector3(78, 0, 8.2), -1.05],
	[Vector3(16.5, 0, 155.9), Vector3(22, 0, 160.5), -0.42]
]
const ATTENTE := [2.2, 5.6]
const REFLEXE := 1.15  ## secondes pour ferrer
var _phase := ""  # lance, attend, mord, sort, montre
var _t := 0.0
var _duree := 0.0
var _coin: Array = []
var _canne: MeshInstance3D
var _penche := 0.0
var _touche := 0.0
var _prise: MeshInstance3D
var _de := Vector3.ZERO
var _suite := 0


func _libre() -> Array:
	if av.mission < 4 or av.temple.actif or av.courses.en != "":
		return []
	for c in COINS:
		var v: Vector3 = c[0] - j.global_position
		if Vector2(v.x, v.z).length() < 1.7 and absf(j.global_position.y) < 2.5:
			return c
	return []


func invite() -> String:
	return "Pêcher" if not _libre().is_empty() else ""


func devant() -> bool:
	return invite() != "" and av.pnj.Toufik.signe == ""


func agir() -> void:
	_coin = _libre()
	if _coin.is_empty():
		return
	var p: Vector3 = Vector3(_coin[0].x, j.global_position.y, _coin[0].z)
	var r := Fabrique.rayon(j, p + Vector3(0, 1.0, 0), p - Vector3(0, 1.5, 0))
	if r:
		p.y = r.position.y
	var v: Vector3 = _coin[1] - p
	prendre_place(p, atan2(v.x, v.z), "repos", p)
	_canne = MeshInstance3D.new()
	_canne.mesh = av.monde.mailles.CannePeche
	_canne.material_override = av.monde.mat_decor
	av.add_child(_canne)
	j.pli.gestes.actif = true
	j.pli.acteur.jouer(["peche"], true)
	av.cam.lacet = atan2(-v.x, -v.z) + 0.55
	av.cam.tangage = -0.24
	_suite = 0
	_aller("lance", 0.7)
	av.ui.dire_astuce("E|quand le bouchon plonge|Z Q S D|ranger la canne")


func _aller(p: String, d: float) -> void:
	_phase = p
	_t = 0.0
	_duree = d


func invite_place() -> String:
	return "Remonter !" if _phase == "mord" else ""


func agir_place() -> void:
	if _phase == "mord":
		_sortir()
	elif _phase == "attend":
		# trop tôt : le bouchon sursaute, on relance
		Sons.jouer("vide", -13)
		_touche = -0.35
		_aller("lance", 1.1)


func _unhandled_input(e: InputEvent) -> void:
	if _phase != "" and e.is_action_pressed("frapper") and not av.occupe and av.installe == self:
		agir_place()


func bouchon() -> Vector3:
	return _canne.global_transform * Vector3(0, -0.72, 2.05)


func _process(d: float) -> void:
	if _phase == "":
		return
	if j.etat != "pose" or av.installe != self:
		_ranger()
		return
	if av.occupe:
		return
	_t += d
	var acte := j.pli.acteur
	if not acte.occupe():
		acte.jouer(["peche"], true)
	# la canne est tenue à deux pattes ; elle s'incline jusqu'à ce que le bouchon touche l'eau
	var P := j.pli.pattes()
	var o := (P[0] + P[1]) * 0.5
	var bas: float = clampf((o.y - 0.72 - (_coin[2] + 0.07)) / 2.05, -0.2, 0.75)
	var but := bas
	match _phase:
		"lance":
			but = lerpf(-0.75, bas, smoothstep(0.25, 1.0, _t / _duree))
			if _t >= _duree:
				Sons.jouer("goutte", -9, 0.8)
				Effets.gerbe(bouchon(), 7, Color("d9f2ff"), 0.3, 2.0, Vector3.UP, 60, 1.0, 0.5)
				_aller("attend", randf_range(ATTENTE[0], ATTENTE[1]))
		"attend":
			_touche = move_toward(_touche, 0.0, d * 0.5)
			if randf() < d * 0.5 and _t < _duree - 0.8:  # une fausse alerte
				_touche = 0.06
				Sons.jouer("goutte", -20, 1.3)
			if _t >= _duree:
				_aller("mord", REFLEXE)
				Sons.jouer("goutte", -3, 0.6)
				Sons.jouer("tic", -8, 1.5)
				Effets.gerbe(bouchon(), 16, Color("d9f2ff"), 0.45, 3.4, Vector3.UP, 50, 1.2, 0.6)
				Effets.anneau(Vector3(bouchon().x, _coin[2] + 0.04, bouchon().z), 1.0, Color("e8fbff"), 0.5)
				j.pli.visage.pendant("surpris", 1.0)
				Jeu.vibrer(0.5)
		"mord":
			_touche = 0.17 + 0.05 * sin(_t * 34.0)
			if _t >= _duree:
				_touche = 0.0
				Sons.jouer("vide", -11, 0.9)
				av.ui.dire_astuce("E|plus vite, dès que le bouchon plonge")
				_aller("lance", 1.3)
		"sort":
			but = bas - 1.05 * smoothstep(0.0, 0.25, _t)
			var k := clampf(_t / _duree, 0.0, 1.0)
			var a := j.global_position + j._face() * 0.42 + Vector3(0, 1.62, 0)
			_prise.global_position = _de.lerp(a, k) + Vector3(0, 1.5 * sin(k * PI), 0)
			_prise.rotation = Vector3(0, _t * 9.0, 0.5 * sin(_t * 20.0))
			if k >= 1.0:
				_montrer()
		"montre":
			but = bas - 1.05
			# il se tourne vers nous et la tient fièrement à bout de pattes
			_canne.visible = false
			var c := av.cam.global_position - j.global_position
			j._vise = Vector3(c.x, 0, c.z).normalized()
			_prise.global_position = o + j._face() * 0.10 + Vector3(0, (0.10 if _prise.get_meta("k") == "reveil" else 0.42) + 0.02 * sin(_t * 4.0), 0)
			_prise.rotation = Vector3(0, j._cap - PI / 2 - 0.35 + 0.25 * sin(_t * 2.0), 0.16 * sin(_t * 11.0) * exp(-_t))
			if _t >= _duree:
				_rejeter()
	_penche = lerpf(_penche, but, 1.0 - exp(-14.0 * d))
	_canne.global_transform = Transform3D(
		Basis(Vector3.UP, j._cap) * Basis(Vector3.RIGHT, _penche + maxf(_touche, -0.3)), o
	)


func _tirage() -> String:
	## d'abord ce que Pli n'a jamais vu, une fois sur deux
	var neuf := PRISES.keys().filter(func(k): return k not in av.faits.get("prises", []))
	var l: Array = neuf if neuf and randf() < 0.55 else PRISES.keys()
	var s := 0
	for k in l:
		s += PRISES[k][3]
	var x := randi() % s
	for k in l:
		x -= PRISES[k][3]
		if x < 0:
			return k
	return l[0]


func _sortir(quoi := "") -> void:
	quoi = quoi if quoi != "" else _tirage()
	_touche = 0.0
	_de = Vector3(bouchon().x, _coin[2], bouchon().z)
	_prise = MeshInstance3D.new()
	_prise.mesh = av.monde.mailles[PRISES[quoi][0]]
	_prise.material_override = av.monde.mat_decor
	_prise.set_meta("k", quoi)
	av.add_child(_prise)
	_prise.scale = Vector3.ONE * (1.25 if quoi != "reveil" else 1.6)
	_prise.global_position = _de
	Sons.jouer("goutte", 0, 0.7)
	Sons.jouer("ressource", -8, 1.3)
	Effets.gerbe(_de, 26, Color("d9f2ff"), 0.6, 5.0, Vector3.UP, 45, 1.4, 0.8)
	j.pli.visage.pendant("effort", 0.7)
	_aller("sort", 0.75)


func _montrer() -> void:
	var k: String = _prise.get_meta("k")
	var L: Array = av.faits.get("prises", [])
	var neuf := k not in L
	if neuf:
		av.faits["prises"] = L + [k]
	Sons.jouer("timbre", -5, 1.1, 0.0)
	Effets.gerbe(_prise.global_position, 14, Color("ffd86a"), 0.7, 3.0, Vector3.UP, 180, 1.0, 0.8, "petale")
	j.pli.visage.pendant("joie", 2.2)
	j.pousser_ech(Vector3(0.9, 1.12, 0.9))
	av.ui.dire_banniere(PRISES[k][1], PRISES[k][2] if k != "bouteille" else MESSAGES.pick_random(), "sceau_or" if neuf else "sceau_ok")
	if neuf and av.faits.prises.size() == PRISES.size():
		av.ui.dire_banniere("Toute la pêche du lagon", "Un petit bocal t'attend chez toi", "sceau_or")
	var T: Pnj = av.pnj.Toufik
	if T.visible and T.global_position.distance_to(j.global_position) < 9.0:
		av.journee.souffler("Toufik", TOUFIK[_suite % TOUFIK.size()], 2.4)
	_suite += 1
	av.mots.vu("peche", k)
	j.pli.acteur.jouer(["montre_objet", "montre_objet"], true)
	_aller("montre", 3.0)


func _rejeter() -> void:
	## tout repart à l'eau, d'une pirouette
	var p := _prise
	_prise = null
	_canne.visible = true
	j._vise = (_coin[1] - _coin[0]) * Vector3(1, 0, 1)
	j.pli.acteur.jouer(["peche"], true)
	var a := p.global_position
	var b := Vector3(_de.x, _coin[2] - 0.3, _de.z)
	var w := p.create_tween()
	w.tween_method(
		func(x: float):
			p.global_position = a.lerp(b, x) + Vector3(0, 1.1 * sin(x * PI), 0)
			p.rotation.x = x * 9.0,
		0.0,
		1.0,
		0.6
	)
	w.tween_callback(
		func():
			Sons.jouer("goutte", -7, 0.8)
			Effets.gerbe(b + Vector3(0, 0.35, 0), 14, Color("d9f2ff"), 0.4, 3.0, Vector3.UP, 50, 1.2, 0.6)
			p.queue_free()
	)
	_aller("lance", 1.2)


func _ranger() -> void:
	_phase = ""
	_touche = 0.0
	for n in [_canne, _prise]:
		if is_instance_valid(n):
			n.queue_free()
	_canne = null
	_prise = null
	if not av.occupe:
		j.pli.gestes.actif = false
		j.pli.acteur.cesser()
	av.ui.dire_astuce("")
