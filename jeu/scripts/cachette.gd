class_name Cachette extends Loisir
## Cache-cache avec Puce : une minute pour la trouver. Sa queue dépasse, son rire la trahit
const TEMPS := 60.0
const CACHES := {
	"Arbre": 0.62, "Cerisier": 0.62, "Sapin": 0.62, "Erable": 0.62, "Rocher0": 0.95, "Rocher1": 0.95, "Rocher2": 0.95,
	"Buisson": 0.70, "Tonneau": 0.62, "Caisse": 0.70, "Foin": 1.0, "Puits": 1.35, "Etal": 1.0
}
const RIRES := ["Hi hi !", "Hihihi…", "Pas ici !", "Froid ! Enfin… chut.", "Tu brûles ?", "Pfff… hi hi !"]
var en := false
var _reste := 0.0
var _rire := 0.0
var _coucou := 0.0
var _place := {}
var _dernier := -999.0
var _de := Vector3.ZERO
var _n := 0


## Puce propose une partie, à la fin de ce qu'elle avait à dire
func proposable() -> bool:
	var P: Pnj = av.pnj.Puce
	return (
		av.mission >= 4
		and P.signe == ""
		and not av.temple.actif
		and av.courses.en == ""
		and av.tournees.cours.is_empty()
		and not av.monde.est_nuit()
		and (av.mots.veut("cache") or Time.get_ticks_msec() * 0.001 - _dernier > 75.0)
	)


func _choisir() -> Dictionary:
	## derrière un tronc, un rocher, un tonneau : hors de la vue de Pli, le sol à la même hauteur
	var P: Pnj = av.pnj.Puce
	var o := P.global_position
	var l := []
	for ile: Terrain in [av.monde, av.flanelle]:
		for n in CACHES:
			for v in ile.plan.get(n, []):
				var c := Vector3(v[0], v[1], v[2]) + ile.position * (1.0 if ile != av.monde else 0.0)
				var x := Vector2(c.x - o.x, c.z - o.z).length()
				if x < 5.0 or x > 21.0 + 2.0 * mini(_n, 4) or absf(c.y - o.y) > 1.6:
					continue
				var u := (c - o) * Vector3(1, 0, 1)
				u = u.normalized()
				var p: Vector3 = c + u * float(CACHES[n]) * maxf(float(v[4]), 0.8)
				var r := Fabrique.rayon(j, p + Vector3(0, 1.2, 0), p - Vector3(0, 1.6, 0), 1)
				if r.is_empty() or r.normal.y < 0.86 or absf(r.position.y - c.y) > 0.6:
					continue
				var s: Vector3 = r.position
				# la place d'une souris, et un tour complet libre pour y arriver
				var ok := true
				for k in 6:
					var w := Vector3(cos(k * TAU / 6.0), 0, sin(k * TAU / 6.0))
					if w.dot(u) > -0.4 and Fabrique.rayon(j, s + Vector3(0, 0.45, 0), s + Vector3(0, 0.45, 0) + w * 0.75, 3):
						ok = false
						break
				if ok and not Fabrique.rayon(j, s + u * 1.3 + Vector3(0, 0.8, 0), s + u * 1.3 - Vector3(0, 1.5, 0)).is_empty():
					l.append({"p": s, "u": u, "x": x})
	return l.pick_random() if l else {}


func lancer() -> void:
	var P: Pnj = av.pnj.Puce
	_place = _choisir()
	if _place.is_empty():
		av.journee.souffler("Puce", "Y a pas de cachette, ici !", 2.0)
		return
	en = true
	av._tenir(true)
	_de = P.position
	if av.journee.active:
		av.journee.vies.Puce.mode = "jeu"
	av.ui.voiler(1.0)
	for k in 3:  # Pli compte, les yeux fermés
		await att(0.62)
		Sons.jouer("tic", -5, 0.8 + 0.15 * k, 0.0)
	P.global_position = _place.p
	P._cap = atan2(-_place.u.x, -_place.u.z)
	P._lac = P._cap
	P.affaire = true
	P.marche = 0.0
	P.assis = 0.0
	P.tenir("")
	P.tics = ["chut", "curieux"]
	P.corps.collision_layer = 0
	await att(0.5)
	av.ui.voiler(0.0)
	av._tenir(false)
	_reste = TEMPS
	_rire = 4.0
	av.ui.dire_banniere("Où est Puce ?", "Une minute pour la trouver", "sceau_or")
	av.ui.dire_astuce("!|écoute son rire, cherche sa queue")
	Sons.jouer("fanfare", -10, 1.4, 0.0)


func _process(d: float) -> void:
	if not en or av.occupe or av.cinema.actif:
		return
	var P: Pnj = av.pnj.Puce
	_reste -= d
	av.ui.minuteur = maxf(_reste, 0.0)
	_rire -= d
	_coucou -= d
	var l := P.global_position.distance_to(j.global_position)
	if _rire < 0.0:
		# elle rit de plus en plus souvent, et se penche pour regarder
		_rire = lerpf(3.4, 7.0, clampf(_reste / TEMPS, 0.0, 1.0))
		_coucou = 1.1
		for k in 3:
			get_tree().create_timer(0.13 * k).timeout.connect(
				func(): Sons.jouer("voix", -7.0 - l * 0.75, 1.75 + 0.14 * k)
			)
		av.journee.souffler("Puce", RIRES.pick_random(), 1.5)
		P.acteur.jouer(["rit"])
	var cote: Vector3 = _place.u.cross(Vector3.UP)
	var k := clampf(sin(clampf(_coucou / 1.1, 0.0, 1.0) * PI) * 1.4, 0.0, 1.0)
	P.global_position = _place.p + cote * 0.42 * k
	if l < 1.9 and absf(P.global_position.y - j.global_position.y) < 1.6:
		_finir(true)
	elif _reste <= 0.0 or l > 60.0 or av.temple.actif or av.chez.dedans:
		_finir(false)


func _finir(gagne: bool) -> void:
	en = false
	_dernier = Time.get_ticks_msec() * 0.001
	av.ui.minuteur = -1.0
	av.ui.dire_astuce("")
	var P: Pnj = av.pnj.Puce
	P.tics = []
	P.corps.collision_layer = 1
	P.affaire = false
	P.global_position = _place.p
	P.acteur.jouer(["sursaut", "joie_saute"] if gagne else ["joie_saute", "danse_saute"])
	P.visage.pendant("joie", 3.0)
	if gagne:
		_n += 1
		var x := TEMPS - _reste
		j.pli.visage.pendant("joie", 2.0)
		Effets.gerbe(P.global_position + Vector3(0, 1, 0), 30, Color("ffd86a"), 1.1, 5.0, Vector3.UP, 100, 1.5, 1.4, "petale")
		Sons.jouer("fanfare", -5, 1.2, 0.0)
		av.journee.souffler("Puce", "Trouvée ! Trop fort !", 2.6)
		var r: float = av.faits.get("cache_temps", 0.0)
		if r <= 0.0 or x < r:
			av.faits["cache_temps"] = snappedf(x, 0.1)
		av.ui.dire_banniere("Trouvée !", "En %d secondes" % ceili(x), "sceau_ok")
		if not av.faits.has("cache_gagne"):
			av.faits["cache_gagne"] = 1
			av.ui.dire_banniere("Un dessin de Puce", "Il est accroché chez toi", "sceau_or")
		j.soigner()
		av.mots.vu("cache", "Puce")
	else:
		av.journee.souffler("Puce", "J'ai gagnééé !", 2.6)
		Sons.jouer("ricane", -10, 1.6)
		av.ui.dire_banniere("Puce a gagné !", "Reparle-lui pour une revanche", "sceau_or")
	av.sauver()
	await att(3.0)
	if not is_inside_tree() or en:
		return
	# elle retourne à ses affaires
	if av.journee.active:
		av.journee.reprise("Puce")
	else:
		if P.global_position.distance_to(_de) > 3.0:
			for q in [P.global_position, _de]:
				Effets.gerbe(q + Vector3(0, 0.6, 0), 12, Color("e9dcf5"), 0.8, 3.0, Vector3.UP, 120, 0.6, 1.0)
			Sons.jouer("pouf", -13, 1.4)
		P.position = _de
		P._cap = P.get_meta("cap0")
