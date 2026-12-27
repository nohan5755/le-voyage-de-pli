class_name Compagnon extends Loisir
## Le mouton de Pli : on l'adopte après quelques caresses, on le nomme, il suit. Laissé libre, il se promène partout, et la nuit il dort devant la maison
const CARESSES := 3
const VITE := 8.4
var m: Mouton
var nom := ""
var suit := false
var _tous: Array[Mouton] = []
var _liens := {}  ## combien de fois chacun a été caressé
var _nom: Label3D
var _vol := 0.0  ## 0 : au sol ; 1 : il flotte
var _bloque := 0.0
var _peur := 0.0
var _dodo := 0.0
var _route: PackedVector3Array = []
var _i := 0
var _pause := 3.0
var _t := 0.0
var _hs := 0.0
var _cap := 0.0


func preparer(a: Aventure) -> void:
	super(a)
	Mouton.joueur = j
	for q in get_tree().get_nodes_in_group("moutons"):
		_tous.append(q)


func appliquer() -> void:
	## la partie relue le remet où il était
	if m or not av.commence or not av.faits.has("mouton"):
		return
	var F: Dictionary = av.faits.mouton
	_prendre(_tous[int(F.i)], F.nom)
	suit = F.suit
	var p := Vector3(F.p[0], F.p[1], F.p[2])
	m.global_position = j.global_position + Vector3(1.0, 0.2, 0.8) if suit else p


func noter() -> void:
	if m:
		var p := m.global_position if m.global_position.y < 200.0 else av.chez.seuil()
		av.faits["mouton"] = {"i": _tous.find(m), "nom": nom, "suit": suit, "p": [p.x, p.y, p.z]}


func _prendre(q: Mouton, n: String) -> void:
	m = q
	nom = n
	m.reparent(av)
	m.vole = false
	m.etat = "ami"
	m.guide = _vivre
	_nom = Fabrique.etiquette(m, 56, 18, 0.0042 / m.scale.x)
	_nom.text = n
	_nom.position = Vector3(0, 1.62, 0)
	_nom.visibility_range_end = 9.0
	_nom.visibility_range_end_margin = 2.0
	_nom.visible = true


func _pres() -> Mouton:
	var q := av._mouton()
	return q if q and not av.cachette.en else null


func tendre() -> String:
	var q := _pres()
	if not q or av._proche_pnj():
		return ""
	if q == m:
		return "Ne plus suivre" if suit else "Viens avec moi"
	return "Adopter" if not m and _liens.get(q, 0) >= CARESSES else ""


func cajoler() -> void:
	var q := _pres()
	if not q:
		return
	if q != m:
		_nommer(q)
		return
	suit = not suit
	_route = []
	_pause = 1.5
	m.beler(-7, 1.35 if suit else 1.1)
	m._echv = Vector3(-2.0, 4.5, -2.0)
	Mouton.coeur(av, m.global_position + Vector3(0, 1.1, 0), 1)
	av.ui.dire_banniere(
		"%s te suit !" % nom if suit else "%s part se promener" % nom,
		"" if suit else "Tu le croiseras sur les îles ; la nuit, il dort devant chez toi",
		"sceau_or"
	)
	j.pli.visage.pendant("joie", 1.2)
	av.sauver()


## une caresse vient de finir
func caresse(q: Mouton) -> void:
	if q == m or m:
		return
	var n: int = _liens.get(q, 0) + 1
	_liens[q] = n
	if n >= CARESSES:
		av.ui.dire_astuce("X|adopter ce mouton")
	elif n == CARESSES - 1:
		av.ui.dire_astuce("E|encore une caresse, et il ne voudra plus te quitter")


func _nommer(q: Mouton) -> void:
	av._tenir(true)
	var n: String = await av.ui.demander_nom("Comment s'appelle-t-il ?", ["Flocon", "Biscotte", "Nuage", "Édouard"])
	av._tenir(false)
	if n == "":
		return
	adopter(q, n)


func adopter(q: Mouton, n: String) -> void:
	_prendre(q, n)
	suit = true
	Sons.jouer("fanfare", -6, 1.2, 0.0)
	m.beler(-5, 1.4)
	for i in 5:
		Mouton.coeur(av, m.global_position + Vector3(0, 1.0 + 0.1 * i, 0), i + 1, 0.12 * i)
	Effets.gerbe(m.global_position + Vector3(0, 0.8, 0), 26, Color("ffd86a"), 1.0, 4.0, Vector3.UP, 100, 1.2, 1.3, "petale")
	m._echv = Vector3(-3.0, 6.0, -3.0)
	av.ui.dire_banniere("Bienvenue, %s !" % n, "Il te suivra partout", "sceau_or")
	av.ui.dire_astuce("X|à côté de lui : le laisser se promener, ou le rappeler")
	noter()
	av.sauver()


## Pli vient de passer une porte
func suivre_porte(p: Vector3) -> void:
	if m and suit:
		_arriver(p)


func _arriver(p: Vector3) -> void:
	Effets.gerbe(m.global_position + Vector3(0, 0.6, 0), 10, Color.WHITE, 0.4, 2.5, Vector3.UP, 180, -0.2, 0.7)
	m.global_position = p
	_vol = 0.0
	_bloque = 0.0
	Effets.gerbe(p + Vector3(0, 0.6, 0), 10, Color.WHITE, 0.4, 2.5, Vector3.UP, 180, -0.2, 0.7)


# --- sa vie, une image à la fois : appelée par le mouton lui-même
func _vivre(d: float) -> void:
	_t += d
	m.visible = not av.cinema.actif and not (av.temple.actif) and (suit or not av.chez.dedans)
	if not m.visible:
		return
	var c := av.cam.global_position.distance_to(m.global_position + Vector3(0, 0.7, 0))
	if c < (1.9 if av.occupe else 1.25):  # jamais contre l'objectif
		m.visible = false
		return
	if suit:
		_suivre(d)
	else:
		_flaner(d)
	m._corps.position.y += 0.10 * sin(_t * 2.6) * _vol


func _suivre(d: float) -> void:
	_cap = m.rotation.y
	var J := j.global_position
	var o := m.global_position
	if o.distance_to(J) > 26.0 or absf(o.y - J.y) > 18.0:
		_arriver(J - j._face() * 1.6 + Vector3(0, 0.2, 0))
		return
	# chez Pli, il file sur son coussin dès que son ami s'installe
	var au_lit: bool = av.chez.dedans and (j.etat == "pose" or j._repos > 4.0)
	var menace := false
	for e in j.ennemis:
		if is_instance_valid(e) and not e.mort and e is Node3D and e.global_position.distance_to(J) < 7.5 and e.has_method("recevoir_force"):
			menace = true
			break
	_peur = move_toward(_peur, 1.0 if menace else 0.0, d * 2.5)
	var ou := av.chez.g(ChezPli.PANIER) + Vector3(0, 0.10, 0) if au_lit else J - j._face() * (0.95 if menace else lerpf(0.85, 0.25, _vol)) + j._face().cross(Vector3.UP) * (0.5 if menace else lerpf(1.05, 1.75, _vol))
	if j.etat == "pose" and not au_lit:
		ou = J + j._face() * 0.75 + j._face().cross(Vector3.UP) * 1.15
	elif j.is_on_floor() and not au_lit and not menace:
		# dos à un mur, sa place habituelle est prise : l'autre côté, sinon devant
		var c := j._face().cross(Vector3.UP)
		for q: Vector3 in [ou - J, -j._face() * 0.85 - c * 1.05, j._face() * 0.7 + c * 1.1, j._face() * 0.7 - c * 1.1]:
			if not Fabrique.rayon(m, J + Vector3(0, 0.55, 0), J + Vector3(0, 0.55, 0) + q * 1.45, 3):
				ou = J + q
				break
	if not au_lit:
		ou += Vector3(j.velocity.x, 0, j.velocity.z) * 0.16  # il anticipe la course de Pli
	var v := ou - o
	v.y = 0.0
	var l := v.length()
	# il quitte le sol quand Pli vole, quand le terrain manque ou quand quelque chose barre la route
	# Pli à terre, le sol se cherche à sa hauteur : sous un avant-toit, il ne grimpe pas sur les tuiles
	var r := m.sol(Vector3(o.x, minf(o.y, J.y + 0.6), o.z) if j.is_on_floor() else o)
	var haut: bool = j.plane or j.etat in ["tracte", "pique", "bond"] or absf(J.y - o.y) > 1.3 or r.is_empty() or (j.etat == "pose" and av.ballon.en)
	_vol = move_toward(_vol, 1.0 if haut or _bloque > 0.0 else 0.0, d * 3.0)
	_bloque -= d
	var but := clampf((l - 0.30) * 4.6, 0.0, VITE * (1.9 if l > 7.0 else 1.05)) if l > (0.9 if m._marche < 0.05 and not au_lit else 0.40) else 0.0
	_hs = move_toward(_hs, but, d * 26.0)
	if _hs > 0.05 and l > 0.02:
		var u := v / l
		if _vol < 0.5 and l > 1.0 and Fabrique.rayon(m, o + Vector3(0, 0.55, 0), o + Vector3(0, 0.55, 0) + u * 0.95, 3):
			_bloque = 0.8
		m.global_position += u * minf(_hs * d, l)
		# en vol, il garde le cap de Pli ; au sol, il va droit devant lui
		m.rotation.y = lerp_angle(m.rotation.y, j._cap if m.vol > 0.3 else atan2(u.x, u.z), 1.0 - exp(-8.0 * d))
		m._p += d * (8.0 + _hs * 1.6)
	elif not au_lit:
		m.rotation.y = lerp_angle(m.rotation.y, j._cap if m.vol > 0.3 else atan2(J.x - o.x, J.z - o.z), 1.0 - exp(-3.0 * d))
	m._marche = move_toward(m._marche, clampf(_hs / 2.0, 0.0, 1.0), d * 6.0)
	if _vol > 0.05:
		var y := maxf(J.y + 0.35, (r.position.y + 0.5) if r else -1e9)
		if _bloque > 0.0:
			y += 1.5
		m.global_position.y = lerpf(o.y, y if haut or _bloque > 0.0 else o.y, 1.0 - exp(-5.0 * d))
		m._marche *= 1.0 - m.vol
		m._pente = m._pente.lerp(Vector3.UP, 1.0 - exp(-4.0 * d))
		m._roule = (0.12 * sin(_t * 3.0) + clampf(wrapf(m.rotation.y - _cap, -PI, PI) / maxf(d, 0.001) * -0.14, -0.6, 0.6)) * _vol  # il s'incline dans les virages
		if not haut and _bloque <= 0.0:
			m.global_position.y = lerpf(m.global_position.y, r.position.y, 1.0 - exp(-7.0 * d))
	else:
		m._roule = 0.0
		m._suivre(d)
	# un petit bond par-dessus un muret ne mérite pas la cape
	var envol: bool = j.plane or j.etat in ["tracte", "pique", "bond"] or (haut and absf(J.y - o.y) > 2.4) or (j.etat == "pose" and av.ballon.en)
	m.heros(d, envol and _vol > 0.3, (m.global_position.y - o.y) / maxf(d, 0.001), Vector2(j.velocity.x, j.velocity.z).length(), j.pli.drap)
	# au repos il s'endort ; un cauchemar près de lui, il tremble, les yeux fermés
	_dodo = _dodo + d if _hs < 0.05 and not menace else 0.0
	m.somme = _dodo > 9.0 or _peur > 0.5
	if _peur > 0.5:
		m._roule = 0.05 * sin(_t * 38.0)
	m._faim = _dodo > 3.0 and _dodo < 9.0 and not av.chez.dedans
	m._cou = Vector3(0, 0, -0.35) if _dodo > 9.0 else Vector3.ZERO


func _flaner(d: float) -> void:
	m.somme = false
	if m.vol > 0.0:
		m.heros(d, false, 0.0, 0.0, j.pli.drap)
	if av.occupe or av.cinema.actif or av.chez.dedans or av.temple.actif:
		return
	var loin := m.global_position.distance_to(j.global_position)
	# à la nuit tombée, il rentre dormir devant la maison
	var nuit := av.monde.heure > 0.80 and av.monde.heure < 0.985
	var lit := av.chez.porte() + av.chez._vers().cross(Vector3.UP) * 1.9
	if nuit:
		if Vector2(m.global_position.x - lit.x, m.global_position.z - lit.z).length() < 1.0:
			m._marche = move_toward(m._marche, 0.0, d * 4.0)
			m.somme = true
			m._cou = Vector3(0, 0, -0.35)
			m._suivre(d)
			return
		if loin > 60.0 and lit.distance_to(j.global_position) > 60.0:
			m.global_position = lit + Vector3(0, 0.2, 0)
			_route = []
			return
		if _route.is_empty() or _route[-1].distance_to(lit) > 1.5:
			_tracer(lit)
	if loin < 2.5 and not nuit:  # son ami est là : il s'arrête et le regarde
		var J := j.global_position - m.global_position
		m._marche = move_toward(m._marche, 0.0, d * 5.0)
		m._faim = false
		m.rotation.y = lerp_angle(m.rotation.y, atan2(J.x, J.z), 1.0 - exp(-3.0 * d))
		m._suivre(d)
		return
	if _route.is_empty():
		_pause -= d
		m._marche = move_toward(m._marche, 0.0, d * 4.0)
		m._faim = _pause > 1.0
		m._suivre(d)
		if _pause < 0.0:
			var g: AStar3D = av.journee._g
			var n := g.get_point_ids()
			# une balade d'une île à l'autre, une fois le pont ouvert ; jamais trop loin d'un coup
			for essai in 12:
				var q := g.get_point_position(n[randi() % n.size()])
				var x := Vector2(q.x - m.global_position.x, q.z - m.global_position.z).length()
				if x > 8.0 and x < 48.0 and (av.connait_flanelle() or q.z < 38.0):
					_tracer(q)
					break
			_pause = 2.0
		return
	m._faim = false
	var v := _route[_i] - m.global_position
	v.y = 0.0
	var l := v.length()
	if l < 0.35:
		_i += 1
		if _i >= _route.size():
			_route = []
			_pause = randf_range(6.0, 18.0)
		return
	m._marche = move_toward(m._marche, 1.0, d * 4.0)
	m.global_position += v / l * minf(1.25 * m._marche * d, l)
	m.rotation.y = lerp_angle(m.rotation.y, atan2(v.x, v.z), 1.0 - exp(-4.0 * d))
	m._p += d * 9.5
	if loin < 60.0 or Engine.get_process_frames() % 40 == 0:
		if m.sol(m.global_position).is_empty():
			m.global_position.y = av.journee._sol(m.global_position.x, m.global_position.z)
		m._suivre(d)


func _tracer(but: Vector3) -> void:
	var g: AStar3D = av.journee._g
	var o := m.global_position
	var P := g.get_point_path(g.get_closest_point(Vector3(o.x, 0, o.z)), g.get_closest_point(Vector3(but.x, 0, but.z)))
	# il marche au bord du chemin, dans l'herbe
	var l: PackedVector3Array = []
	for i in P.size():
		var u: Vector3 = (P[mini(i + 1, P.size() - 1)] - P[maxi(i - 1, 0)]).normalized()
		var bord := 0.25 if absf(P[i].z - 64.0) < 30.0 else 0.95  # sur le pont, il reste au milieu
		l.append(P[i] - u.cross(Vector3.UP) * bord)
	if av.chez.porte().distance_to(but) < 4.0:
		l.append(but)
	_route = l
	_i = 0
