class_name Dialogue extends Node
## Met en scène une conversation : voix, bulles, gestes, regards et caméra avancent ensemble
var av: Aventure
var ui: Interface
var cam: CameraJeu
var j: Joueur
var actif := false
var p: Pnj
var _voix: AudioStreamPlayer
var _pousse := false
var _t := 0.0
var _choix := -1
var _nch := 0
var _plan := ""
var _tp := 0.0
var _cote := 1.0
var _tete := {}
var _qui := ""
var _vers := Vector3.INF
var _der := ""
var _objet: MeshInstance3D
var _lecteur := ""
var _a_lire := false
var _recu := false
var _lit_apres := false
var _regle := 1.0
var _halo: MeshInstance3D
var _range := 0.0
var _piece := ""
var _ob_t := -1.0
var _derive := 0.0
var _garde := 0.0
const OBJET := {
	"Zephyrine.20": "Lettre",
	"Toufik.30": "Lettre",
	"Cachet.12": "Lettre",
	"Zephyrine.22": "Aile",
	"Toufik.coqfin": "Coquillage",
	"Oscar.lunettesfin": "Lunettes",
	"Lichen.berceusefin": "Melodie",
	"Bernique.chapeaufin": "Nid",
	"Puce.31": "Lettre",
	"Aurore.50": "Lettre",
	"Tricotin.82": "Pelote",
	"Seraphin.100": "Cle"
}


func preparer(a: Aventure) -> void:
	av = a
	ui = a.ui
	cam = a.cam
	j = a.joueur
	_voix = AudioStreamPlayer.new()
	add_child(_voix)


func lieu(n: String) -> Vector3:
	match n:
		"Belvedere":
			return av.monde.tete.oeil_repos() + Vector3(12, 0, 0)
		"Pont7":
			return Vector3(0, 0, 60)
		"Orgues":
			return av.flanelle.pt("Orgues") + Vector3(0, 14, 0)
		"Piliers0":
			return av.flanelle.pt("Event") + Vector3(0, 11, 0)
		"Horizon":
			return Vector3(-420, 25, -20)
		"Cerceau":
			return Vector3(-46.0, 9.8, -26.0)
		"Lagon":
			return Vector3(80, 0, 8)
		"Lampe":
			return av.monde.lentille.position
		"Oscar":
			return av.pt("PNJ_Oscar")
		"Phare":
			return av.pt("Phare") + Vector3(0, 20, 0)
	if n.begins_with("PNJ_") and av.pnj.has(n.trim_prefix("PNJ_")):
		return av.pnj[n.trim_prefix("PNJ_")].global_position
	if n == "Pelote0":
		return av.flanelle.pt("PeloteV")
	var i := n.right(1)
	if i.is_valid_int() and av.flanelle.plan.has(n.left(-1)):
		return av.flanelle.pt(n.left(-1), int(i)) + Vector3(0, 1.5, 0)
	return av.pt(n.left(-1), int(i)) if i.is_valid_int() else av.pt(n)


func tete(q: String) -> Vector3:
	if q == "Pli":
		var sk := j.pli.sk
		return sk.global_transform * (sk.get_bone_global_pose(sk.find_bone("head")).origin + Vector3(0, 0.17, 0))
	return p.tete()


func tete_calme(q: String) -> Vector3:
	## la tête sans ses sauts : la bulle et la caméra ne bondissent pas avec elle
	return p.tete_calme() if q != "Pli" else tete(q) - Vector3(0, j.pli.position.y, 0)


func dire_voix(l: Dictionary, db := 0.0) -> void:
	var s := Repliques.voix(l.id) if l.has("id") and l.has("d") else null
	_voix.stop()
	if s:
		_voix.stream = s
		_voix.volume_db = linear_to_db(maxf(Jeu.voix, 0.001)) + 1.5 + db
		_voix.play()


func taire() -> void:
	if _voix.playing:
		var t := create_tween()
		t.tween_property(_voix, "volume_db", -50.0, 0.12)
		t.tween_callback(_voix.stop)


# --- la conversation
func jouer(cle: String, perso: Pnj) -> void:
	p = perso
	actif = true
	j.bloque = true
	av.occupe = true
	ui.invite = ""
	ui.dire_astuce("")
	ui.dialogue = {"qui": p.cle, "cle": cle}
	Sons.baisser(true)
	_qui = ""
	_der = ""
	_plan = ""
	_piece = OBJET.get(cle, "")
	p.scene = true
	p.regarde = Vector3.INF
	p.acteur.cesser()
	p.visage.pendant("normal", 0.0)
	j.pli.gestes.actif = true
	j.pli.acteur.cesser()
	_placer()
	_tete = {"Pli": tete_calme("Pli"), p.cle: tete_calme(p.cle)}
	_choisir_cote()
	var L := Repliques.scene(cle)
	for i in L.size():
		_lit_apres = L.slice(i).any(func(l): return "lit" in l.get("gestes", []) and l.nom == p.cle)
		if L[i].has("options"):
			await _question(L[i].options)
		else:
			await _replique(L[i], L[i + 1] if i + 1 < L.size() else {})
		if not is_inside_tree():
			return
	ui.bulles.fermer()
	ui.bulles.bandeau = {}
	taire()
	_lacher()
	var assise := p.assis
	p.rendre()
	p.assis = assise  # qui parlait assis reste assis
	j.pli.rendre()
	j.guide = Vector3.INF
	# la vue de jeu reprend du même côté que le dernier plan, pour ne pas désorienter
	var f := -cam.fixe_t.basis.z
	cam.lacet = atan2(-f.x, -f.z)
	cam.rendre(2.6)
	ui.dialogue = {}
	Sons.baisser(false)
	await get_tree().create_timer(0.16).timeout
	actif = false
	j.bloque = false
	av.occupe = false


func _placer() -> void:
	## Pli fait deux pas pour se mettre à bonne distance, devant le personnage
	var v := j.global_position - p.global_position
	v.y = 0
	var l := v.length()
	var f := Vector3(sin(p._cap), 0, cos(p._cap))
	var u := v.normalized() if l > 0.2 else f
	var bon := 2.05 if p.cle in ["Bernique", "Aurore"] else 1.85
	if u.dot(f) < 0.2 and p.cle != "Aurore":
		u = (u + f * 0.7).normalized()
	if absf(l - bon) > 0.15:
		var but := p.global_position + u * bon
		var r := Fabrique.rayon(j, but + Vector3(0, 1.0, 0), but + Vector3(0, -1.2, 0))
		if r and absf(r.position.y - j.global_position.y) < 0.5:
			j.guide = but
	get_tree().create_timer(1.6).timeout.connect(func(): j.guide = Vector3.INF)


func _trame() -> float:
	## une image de la conversation ; renvoie le temps écoulé, zéro si le jeu est en pause
	await get_tree().process_frame
	if get_tree().paused:
		_pousse = false
		return 0.0
	var d := minf(get_process_delta_time(), 0.05)
	_garde -= d
	_vivre(d)
	return d


func _vivre(d: float) -> void:
	j._repos = 0.0
	if not j.guide.is_finite():
		j.regarder(p.global_position, d * 0.75)
	var w := p.global_position - j.global_position
	var r := clampf(wrapf(atan2(w.x, w.z) - j._cap, -PI, PI), -0.7, 0.7)
	j.pli.acteur.regard_y = lerpf(j.pli.acteur.regard_y, r, 1.0 - exp(-7.0 * d))
	var dy := tete(p.cle).y - tete("Pli").y
	j.pli.visage.regard = (
		Vector2(0.45 * sin(_tp * 2.6), -2.4)
		if j.pli.acteur.geste() == "lit"
		else Vector2(clampf(-j.pli.acteur.x[Acteur.TY] * 0.9, -0.8, 0.8), clampf(dy * 0.8 + j.pli.acteur.x[Acteur.TX], -0.6, 0.7))
	)
	for q in _tete:
		_tete[q] = _tete[q].lerp(tete_calme(q), 1.0 - exp(-5.0 * d))
	_porter(d)
	_cadrer(d)


func _replique(l: Dictionary, suiv: Dictionary) -> void:
	if l.nom == "*":
		await _recit(l)
		return
	var pli: bool = l.nom == "Pli"
	var A: Acteur = j.pli.acteur if pli else p.acteur
	var B: Acteur = p.acteur if pli else j.pli.acteur
	var V: Visage = j.pli.visage if pli else p.visage
	var W: Visage = p.visage if pli else j.pli.visage
	var coupe: bool = l.coupe
	if coupe:
		B.v[Acteur.CX] -= 0.8
		B.v[Acteur.SQ] += 0.6
	V._h = 0.0
	V.humeur = l.humeur
	if "sursaut" in l.gestes and l.humeur == "normal":
		V.pendant("peur", 0.9)
	# la lettre continue
	var g: Array = l.gestes.duplicate()
	if _a_lire and _recu and l.nom == _lecteur and g.is_empty() and l.lu:
		g = ["lit"]
	A.jouer(g, true)
	A.parle = true
	B.parle = false
	W.ouv = 0.0
	if not pli:
		p.vise = lieu(l.vers) if l.vers != "" else Vector3.INF
		j.pli.acteur.cesser()
	else:
		p.vise = Vector3.INF
		p.acteur.cesser()
		if W.humeur in ["dort", "effort", "mal"]:
			W.humeur = "normal"
	if "seisme" in g:
		cam.secouer(2.0)
		Sons.jouer("seisme", -4, 1.0, 0.0)
		Effets.gerbe(j.global_position + Vector3(0, 3, 0), 16, Color("ffd3e0"), 1.6, 1.6, Vector3.DOWN, 80, 1.0, 2.0, "petale")
	if pli and "montre_objet" in g:
		_montrer()
	elif not pli and _ob_t < 0.0 and _objet:
		_ob_t = 0.0
		_lecteur = p.cle
		_a_lire = _lit_apres
	if "lit" in g:
		_lire(l.nom)
	elif _recu and l.nom == _lecteur:
		_a_lire = false
	_filmer(l)
	dire_voix(l)
	var autre: String = p.cle if pli else "Pli"
	var b := ui.bulles.dire(
		l.nom,
		Pnj.NOMS.get(l.nom, "Pli") if l.nom != _der else "",
		l.texte,
		l.style,
		l.humeur,
		func(): return tete_calme(l.nom),
		[func(): return tete_calme(autre)]
	)
	b.bout = func(): return tete(l.nom)
	_der = l.nom
	var t := 0.0
	var D: float = l.d if Langue.code == "fr" else maxf(l.d, l.texte.length() / Repliques.CADENCE + 0.25)  # une traduction plus longue a le temps de s'écrire
	var ac: Array = l.a.duplicate()
	var reagi := false
	var lu := false
	var attente: float = 0.75 + 0.018 * l.texte.length() + (1.1 if suiv.is_empty() else 0.0)
	var couper: bool = suiv.get("coupe", false)
	_pousse = false
	_garde = 0.12
	ui.dialogue["n"] = 0
	while true:
		var d: float = await _trame()
		if not is_inside_tree():
			return
		t += d
		var o := Repliques.bouche(l, t) if not lu else 0.0
		V.ouv = o
		A.ouv = o
		b.bouche = o
		b.n += d * (Repliques.CADENCE if not lu else 260.0)
		while ac and t >= ac[0]:
			ac.pop_front()
			A.accent(1.0 if not lu else 0.0)
		if not reagi and t > minf(0.40, D * 0.5):
			reagi = true
			B.reagir(l.humeur)
			if l.humeur in ["joie", "peur"] and W.humeur == "normal":
				W.pendant(l.humeur, 1.1)
		if t > D - 0.1 or lu:
			A.parle = false
		if l.vers != "" and t > maxf(D * 0.72, 1.5) and not pli:
			p.vise = Vector3.INF
		if couper and t > D - 0.24:
			break
		var fini := b.n >= b.total + 3
		b.prete = fini and not couper
		if _pousse:
			_pousse = false
			if _garde > 0.0:
				pass
			elif not fini and t < D * 0.93:
				lu = true
				taire()
			else:
				break
		if Jeu.auto and fini and not couper:
			var q := (t - D) / attente if not lu else 0.0
			b.attente = clampf(q, 0.0, 1.0)
			if q >= 1.0:
				break
	if t < D and not couper:
		taire()
	A.parle = false
	V.ouv = 0.0
	A.garde = false
	if l.humeur in ["dort", "mal"] and suiv.get("nom", "") != l.nom:
		pass
	if randf() < 0.35 and not suiv.is_empty() and suiv.get("nom", "") == l.nom:
		B.reagir("normal")


func _recit(l: Dictionary) -> void:
	ui.bulles.fermer()
	ui.bulles.recit(l.texte, l.style)
	_filmer({"plan": "large", "nom": p.cle, "vers": "", "d": 4.0})
	var t := 0.0
	_pousse = false
	_garde = 0.12
	var n: int = l.texte.length()
	while true:
		var d: float = await _trame()
		if not is_inside_tree():
			return
		t += d
		ui.bulles.bandeau.n += d * Repliques.CADENCE
		if _pousse:
			_pousse = false
			if ui.bulles.bandeau.n < n:
				ui.bulles.bandeau.n = n + 30.0
			else:
				break
		if Jeu.auto and t > n / Repliques.CADENCE + 2.2:
			break
	ui.bulles.bandeau = {}


func _question(O: Array) -> void:
	## Pli répond : deux phrases au choix, puis le personnage réagit à celle-là
	_choix = 0
	_nch = O.size()
	p.acteur.jouer(["curieux"])
	j.pli.acteur.jouer(["reflechit"], true)
	_filmer({"plan": "contre", "nom": p.cle, "vers": "", "d": 3.0})
	_pousse = false
	_garde = 0.30
	ui.bulles.proposer(
		O.map(func(o): return o.ligne.texte),
		O.map(func(o): return o.ligne.style),
		func(): return tete("Pli"),
		[func(): return tete(p.cle)]
	)
	ui.bulles.choisir(0)
	ui.dialogue["choix"] = _nch
	while true:
		await _trame()
		if not is_inside_tree():
			return
		if _pousse:
			_pousse = false
			if _garde <= 0.0:
				break
	var o: Dictionary = O[_choix]
	ui.dialogue.erase("choix")
	_nch = 0
	Sons.jouer("valide", -10)
	await _replique(o.ligne, o.suite[0] if o.suite else {"nom": p.cle})
	for i in o.suite.size():
		await _replique(o.suite[i], o.suite[i + 1] if i + 1 < o.suite.size() else {"nom": p.cle})


func entree(e: InputEvent) -> bool:
	if _nch > 0:
		var s := 0
		if e.is_action_pressed("avant") or e.is_action_pressed("gauche") or Jeu.croix(e) in [0, 3]:
			s = -1
		elif e.is_action_pressed("arriere") or e.is_action_pressed("droite") or Jeu.croix(e) in [1, 2]:
			s = 1
		elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			s = -1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1
		if s != 0:
			_choix = posmod(_choix + s, _nch)
			ui.bulles.choisir(_choix)
			Sons.jouer("page", -14, 1.2)
			return true
	if e.is_action_pressed("parler") or e.is_action_pressed("saut") or e.is_action_pressed("frapper"):
		_pousse = true
		return true
	return false


# --- l'objet que Pli remet
func _montrer() -> void:
	_lacher()
	var n: String = _piece if not (p.cle == "Aurore" and ui.dialogue.get("remis", false)) else "Braise"
	if n == "":
		return
	ui.dialogue["remis"] = true
	_prendre(n)


func _prendre(n: String) -> void:
	_objet = av.monde.piece(n, Vector3.ZERO, 0, 0.01)
	_objet.reparent(av)
	_halo = Effets.halo(_objet, Color("fff0c0"), 0.8, 0.45)
	_objet.set_meta(
		"e",
		(
			{
				"Aile": 0.20,
				"Nid": 0.42,
				"Lettre": 0.50,
				"Braise": 0.30,
				"Feuillet": 0.72,
				"Lunettes": 0.6,
				"Melodie": 0.55,
				"Coquillage": 0.6
			}
			. get(n, 0.55)
		)
	)
	_objet.set_meta("a", 0.0)
	_ob_t = -1.0
	Sons.jouer("lettre", -9, 1.2)


func _porter(d: float) -> void:
	## Pli tend l'objet, il passe dans les pattes de l'autre ; s'il doit être lu, il y reste jusqu'à la fin de la lecture
	if not _objet:
		return
	var a: float = _objet.get_meta("a") + d
	_objet.set_meta("a", a)
	var e: float = _objet.get_meta("e") * (1.0 - exp(-a * 9.0) * cos(a * 14.0))
	var T := Transform3D.IDENTITY
	if _lecteur != "Pli" or _ob_t < 0.0:
		var u := Vector3(sin(j._cap), 0, cos(j._cap))
		T = Transform3D(
			Basis(Vector3.UP, j._cap + 0.35 * sin(a * 1.6)),
			j.global_position + u * 0.40 + Vector3(0, 0.50 + 0.03 * sin(a * 4.0), 0)
		)
	if _ob_t >= 0.0:
		_ob_t += d * 1.9
		var k := smoothstep(0.0, 1.0, _ob_t)
		var B := _en_pattes()
		T = (
			Transform3D(T.basis.slerp(B.basis, k), T.origin.lerp(B.origin, k) + Vector3(0, sin(k * PI) * 0.35, 0))
			if _lecteur != "Pli"
			else B
		)
		if _ob_t >= 1.0 and not _recu:
			_recu = true
			Sons.jouer("timbre", -9, 1.1)
			(j.pli.acteur if _lecteur == "Pli" else p.acteur).v[Acteur.SQ] += 0.8
		if _ob_t > 1.0 and not _a_lire:
			_range += d
		e *= lerpf(1.0, _regle, k) * (1.0 - smoothstep(0.0, 0.26, _range))
		if _halo and _a_lire:
			_halo.material_override.set_shader_parameter("force", 0.45 * (1.0 - k))
		if _range > 0.27:
			_lacher()
			return
	_objet.global_transform = Transform3D(T.basis.scaled(Vector3.ONE * maxf(e, 0.01)), T.origin)


func _en_pattes() -> Transform3D:
	## entre les pattes du lecteur, tourné vers ses yeux
	var P: Array[Vector3] = j.pli.pattes() if _lecteur == "Pli" else p.pattes()
	var o := p.global_position + Vector3(0, p.hauteur() * 0.55, 0)
	if P:
		o = P[0] if P.size() == 1 else (P[0] + P[1]) * 0.5
	var cap := j._cap if _lecteur == "Pli" else p._lac
	var u := Vector3(sin(cap), 0, cos(cap))
	o += u * 0.03 - Vector3(0, 0.12 if _lecteur == "Puce" else 0.03, 0)
	var z := (tete(_lecteur) + Vector3(0, 0.05, 0) - o).normalized()
	return Transform3D(Basis.looking_at(-z, Vector3.UP), o)


func _lire(q: String) -> void:
	## une lettre se lit dépliée ; si personne ne l'a tendue, le lecteur la sort lui-même
	_a_lire = true
	_lecteur = q
	_range = 0.0
	_regle = {"Puce": 0.62, "Zephyrine": 0.85, "Pli": 0.62}.get(q, 1.0)
	var n := "Melodie" if _piece == "Melodie" else "Feuillet"
	if not _objet:
		_prendre(n)
		_ob_t = 1.0
		_recu = true
	elif n == "Feuillet" and _objet.mesh != av.monde.mailles.Feuillet:
		_objet.mesh = av.monde.mailles.Feuillet
		_objet.set_meta("a", 0.0)
		Sons.jouer("page", -6)


func _lacher() -> void:
	if _objet:
		_objet.queue_free()
		_objet = null
	_ob_t = -1.0
	_regle = 1.0
	_range = 0.0
	_recu = false
	_a_lire = false
	_lecteur = ""


# --- la caméra
func _choisir_cote() -> void:
	## garde pendant toute la scène le côté le plus dégagé
	var b := -1.0
	for c: float in [1.0, -1.0]:
		_cote = c
		var n := 0.0
		for t in ["deux", "epaule", "gros", "large"]:
			for q in ["Pli", p.cle]:
				_qui = q
				n += _libre(_vue(t, 0.0))
		if n > b + 0.05:
			b = n
			_derive = c
	_cote = _derive
	_qui = ""


func _axe() -> Vector3:
	var a := j.global_position - p.global_position
	a.y = 0
	return a.normalized()


func _vue(t: String, u: float) -> Array:
	## [œil, regard, champ, tête visée]
	var a := _axe()
	var s := a.cross(Vector3.UP) * _cote
	var pli := _qui == "Pli"
	var S: Vector3 = _tete["Pli" if pli else p.cle]
	var L: Vector3 = _tete[p.cle if pli else "Pli"]
	var v := -a if pli else a
	var mi := (S + L) * 0.5
	var k: float = {"Cachet": 1.18, "Bernique": 1.45, "Aurore": 1.3, "Puce": 1.0}.get(p.cle, 1.12) if not pli else 0.98
	var sw := 0.05 * sin(u * 0.7)
	var up := Vector3.UP
	match t:
		"epaule":
			return [
				(
					L
					+ v * (1.30 if not pli else 1.15)
					+ s * (0.98 if not pli else 1.0)
					+ up * (0.36 if not pli else 0.16)
					- v * 0.10 * u
				),
				S.lerp(L, 0.10) + s * 0.10 + up * 0.02,
				40.0,
				S
			]
		"gros":
			var o := (v * 0.88 + s * (0.42 + sw)).normalized()
			return [S + o * (1.75 * k + 0.05 - 0.09 * u) + up * 0.05, S + o.cross(up) * 0.16 * _cote + up * 0.04, 36.0, S]
		"contre":
			var o := (-v * 0.88 + s * 0.42).normalized()
			return [L + o * (1.75 - 0.07 * u) + up * 0.06, L + o.cross(up) * -0.10 * _cote + up * 0.12, 40.0, L]
		"bas":
			var o := (v * 0.80 + s * 0.6).normalized()
			var e := S + o * (1.95 * k - 0.05 * u)
			e.y = (p.global_position.y if not pli else j.global_position.y) + 0.55 + 0.03 * u
			return [e, S + up * 0.05, 48.0, S]
		"large":
			return [mi + (s * 4.6 + a * (0.9 - 0.35 * u)) + up * 1.25, mi + up * 0.15, 46.0, mi]
		"montre":
			var w := _vers - S
			w.y = 0
			w = w.normalized()
			var ss := w.cross(up) * _cote
			return [S - w * (1.7 + 0.05 * u) + ss * 0.95 + up * 0.35, S + w * 1.6 + up * 0.12 + ss * 0.1, 50.0, S]
	return [mi + s * (2.95 - 0.10 * u) + a * (0.25 + sw) + up * 0.22, mi + up * 0.10, 42.0, mi]


func _libre(V: Array) -> float:
	var ex: Array[RID] = [j.get_rid()]
	for c in p.get_children():
		if c is StaticBody3D:
			ex.append(c.get_rid())
	var n := 1.0
	for dec in [Vector3.ZERO, Vector3(0, 0.25, 0)]:
		var r := Fabrique.rayon(j, V[3] + dec, V[0] + (V[0] - V[3]).normalized() * 0.25, 3, ex)
		if r:
			n = minf(n, ((r.position - V[3]).length()) / (V[0] - V[3]).length())
	return n


func _filmer(l: Dictionary) -> void:
	var t: String = l.plan
	var neuf: bool = l.nom != _qui
	var court: bool = l.d < 1.5
	_qui = l.nom
	if t == "" and l.vers != "" and l.nom != "Pli":
		t = "montre"
	if t == "":
		if _plan == "":
			t = "deux"
		elif court and _plan in ["deux", "large"]:
			return
		elif not neuf and _tp < 2.6 and _plan in ["deux", "gros", "epaule", "bas"]:
			return
		else:
			t = "deux" if court else ("epaule" if _plan not in ["epaule"] else ("gros" if randf() < 0.6 else "deux"))
	elif t == _plan and not neuf and l.vers == "":
		return
	if t == "montre":
		_vers = lieu(l.vers)
	var b := 0.0
	var choix := t
	for q: String in [t, "gros", "epaule", "deux", "large", "bas", "contre"]:
		var n := _libre(_vue(q, 0.0))
		if n > 0.97:
			choix = q
			break
		if n > b:
			b = n
			choix = q
	t = choix
	_plan = t
	_tp = 0.0
	if not cam.fixe:
		cam.fondu = 2.4
		cam.fixe = true
	_poser(0.0)
	if cam._fx > 0.6:
		cam._fx = 1.0


func _cadrer(d: float) -> void:
	_tp += d
	_poser(d)


func _poser(_d: float) -> void:
	if _plan == "":
		return
	var V := _vue(_plan, _tp * (1.0 - 0.04 * minf(_tp, 8.0)))
	var lib := _libre(V)
	var o: Vector3 = V[0]
	if lib < 1.0:
		o = V[3].lerp(o, maxf(lib - 0.05, 0.62))
	# jamais dans une tête
	for q: Vector3 in _tete.values():
		var w := o - q
		if w.length() < 0.72:
			o = q + w.normalized() * 0.72
	# caméra à l'épaule, à peine
	var tt := Time.get_ticks_msec() * 0.001
	o += Vector3(sin(tt * 0.9), sin(tt * 1.3 + 1.0), sin(tt * 0.7 + 2.0)) * 0.012
	cam.fixe_t = Transform3D(Basis.looking_at(V[1] - o), o)
	cam.fixe_fov = V[2]
