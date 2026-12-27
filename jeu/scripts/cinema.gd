class_name Cinema extends Node
## Les six cinématiques du premier chapitre, et les outils de toutes. Tout y bouge : personnages, objets et caméra. E une fois : « passer », E encore : on passe. La fête finale, elle, demande de garder E ou le clic cinq secondes.
var fl: Flanelle
var av: Aventure
var ui: Interface
var cam: CameraJeu
var j: Joueur
var mo: Monde
var actif := false
var nom := ""
var _passe := false
var _vue: Callable
var _tv := 0.0
var _tw: Array[Tween] = []
var _restes: Array = []
var _dits: Array = []
var _boucles: Array = []
var _demande := 0.0
const TENIR := 5.0  ## secondes à garder la touche pour passer la fête finale
var _tenue := 0.0
var _lachee := false  ## la touche qui a lancé la scène ne compte pas
var _caches: Array = []
var _t := 0.0


func preparer(a: Aventure) -> void:
	av = a
	ui = a.ui
	cam = a.cam
	j = a.joueur
	mo = a.monde


func jouer(n: String) -> void:
	nom = n
	actif = true
	_passe = false
	_demande = 0.0
	_tenue = 0.0
	_lachee = false
	_t = 0.0
	av.occupe = true
	j.bloque = true
	j.marionnette = true
	ui.cine = {"passe": 0.0}
	ui.invite = ""
	ui.dire_astuce("")
	Sons.baisser(true)
	for q in [mo.tete, fl.tete if fl else null]:  # pendant une scène, la tête des îles suit la mise en scène
		if q:
			q.poser_net(0.0)
	if av.journee:
		av.journee.ranger()
		av.meteo.mettre("beau", 40.0, true)
	await call("_" + n)
	if not is_inside_tree():
		return
	Engine.time_scale = 1.0
	_finir_tout()
	ui.bulles.fermer()
	ui.bulles.bandeau = {}
	ui.cine = {}
	av.dialogue.taire()
	Sons.baisser(false)
	for r in _restes:
		if is_instance_valid(r):
			r.queue_free()
	for c in _caches:
		if is_instance_valid(c):
			c.visible = true
	_restes = []
	_caches = []
	_boucles = []
	_dits = []
	_vue = Callable()
	j.marionnette = false
	j.velocity = Vector3.ZERO
	j._etat("libre")
	j.pli.rendre()
	j.pli.cape.forme = "libre"
	j.pli.cape.vent = Vector3.ZERO
	j._sur = j.global_position
	j.pli.jouer("repos", 0.2)
	for k in av.pnj:
		var p: Pnj = av.pnj[k]
		if p.scene:
			p.rendre()
	cam.rendre(1.6)
	if _passe:
		cam._fx = 0.0
		ui.voiler(0.0)
	for q in [mo.tete, fl.tete if fl else null]:
		if q:
			q.pose = NAN
			q.vite = 1.0
	actif = false
	av.occupe = false
	j.bloque = false
	if av.journee:
		av.journee.reprendre()


func entree(e: InputEvent) -> void:
	if not (e.is_action_pressed("parler") or e.is_action_pressed("saut") or e.is_action_pressed("frapper")) or _passe:
		return
	if nom == "fete":
		_demande = 2.6
		return
	if _demande > 0.0 and ui._voile_but < 1.0:
		ui.voiler(1.0)
		_couper()
	else:
		_demande = 2.6


func _retenir(d: float) -> void:
	## la fête finale ne se passe pas d'un doigt distrait
	var bas := Input.is_action_pressed("parler") or Input.is_action_pressed("frapper")
	_lachee = _lachee or not bas
	if _passe or ui._voile_but >= 1.0 and _tenue >= TENIR:
		return
	_tenue = _tenue + d if bas and _lachee else 0.0
	ui.cine["tenue"] = _tenue / TENIR
	ui.cine["sur"] = _tenue >= 1.0
	if _tenue >= TENIR:
		ui.voiler(1.0)
		_couper()


func _couper() -> void:
	await get_tree().create_timer(0.36, true, false, true).timeout
	_passe = true
	_finir_tout()


func _finir_tout() -> void:
	for t in _tw:
		if t and t.is_valid():
			t.custom_step(200.0)


# --- outils
func att(t: float) -> void:
	var e := 0.0
	while e < t and not _passe:
		await get_tree().process_frame
		if not is_inside_tree():
			return
		if not get_tree().paused:
			e += get_process_delta_time()


func anime(f: Callable, d: float, tr := Tween.TRANS_SINE, ea := Tween.EASE_IN_OUT, delai := 0.0) -> void:
	## f reçoit de 0 à 1 ; si l'on passe la scène, l'arrivée est posée tout de suite
	if _passe:
		f.call(1.0)
		return
	_tw = _tw.filter(func(t): return t and t.is_valid())
	var t := create_tween()
	if delai > 0.0:
		t.tween_interval(delai)
	t.tween_method(f, 0.0, 1.0, d).set_trans(tr).set_ease(ea)
	_tw.append(t)


func apres(d: float, f: Callable) -> void:
	anime(
		func(x):
			if x >= 1.0:
				f.call(),
		0.02,
		Tween.TRANS_LINEAR,
		Tween.EASE_IN,
		d
	)


func boucle(f: Callable) -> void:
	_boucles.append(f)


func plan(f: Callable, coupe := true) -> void:
	_vue = f
	_tv = 0.0
	cam.fixe = true
	_voir()
	if coupe:
		cam._fx = 1.0


func _voir() -> void:
	var V: Array = _vue.call(_tv)
	var d: Vector3 = V[1] - V[0]
	cam.fixe_t = Transform3D(Basis.looking_at(d) * Basis(Vector3.BACK, V[3] if V.size() > 3 else 0.0), V[0])
	cam.fixe_fov = V[2] if V.size() > 2 else 50.0


func rail(pts: Array) -> Curve3D:
	## courbe souple passant par tous les points
	var c := Curve3D.new()
	c.bake_interval = 0.15
	for i in pts.size():
		var a: Vector3 = pts[maxi(i - 1, 0)]
		var b: Vector3 = pts[mini(i + 1, pts.size() - 1)]
		var t := (b - a) / 6.0
		c.add_point(pts[i], -t, t)
	return c


func sur(c: Curve3D, u: float) -> Vector3:
	return c.sample_baked(clampf(u, 0.0, 1.0) * c.get_baked_length(), true)


func sol(p: Vector3, haut := 2.5) -> Vector3:
	var r := Fabrique.rayon(j, p + Vector3(0, haut, 0), p + Vector3(0, -40, 0))
	return r.position if r else p


func vue_libre(c: Vector3, s: Vector3, dist: float, h: float, cibles: Array) -> Vector3:
	## parmi plusieurs angles, la direction d'où rien ne cache les cibles
	var mieux := s
	var note := -99.0
	var gene := pres(["Boite", "Lampe", "Panneau", "Banc", "Etal", "Tonneau", "Caisse", "Cloture"], c, dist + 2.5)
	for a: float in [0.0, 0.3, -0.3, 0.6, -0.6, PI, PI + 0.3, PI - 0.3, PI + 0.6, PI - 0.6, 0.9, -0.9]:
		var d := s.rotated(Vector3.UP, a)
		var o := c + d * dist + Vector3(0, h, 0)
		var n := -absf(sin(a)) * 0.3
		for k: Vector3 in cibles:
			if Fabrique.rayon(j, k + (o - k).normalized() * 0.7, o):
				n -= 1.0
		for m in gene:
			var g: Vector3 = m.global_position - c
			g.y = 0
			var l := clampf(g.dot(d), 0.0, dist + 0.6)
			if l > 0.5 and (g - d * l).length() < 0.35 + 0.22 * l:
				n -= 1.5
		if n > note:
			note = n
			mieux = d
	return mieux


func prop(n: String, p: Vector3, e := 1.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mo.mailles[n]
	m.material_override = mo.mat_decor
	av.add_child(m)
	m.global_position = p
	m.scale = Vector3.ONE * e
	_restes.append(m)
	return m


func pantin(t: String, p: Vector3) -> Ennemi:
	## un cauchemar de théâtre : même modèle, aucune règle de jeu
	var e := Ennemi.new()
	av.add_child(e)
	e.global_position = p
	e.preparer(Fabrique.cauchemar(av.persos, t), j, t)
	e.set_process(false)
	e._sommeil.visible = false
	_restes.append(e)
	return e


func cacher(l: Array) -> void:
	for n in l:
		if is_instance_valid(n) and n.visible:
			n.visible = false
			_caches.append(n)


func scene(k: String) -> Pnj:
	var p: Pnj = av.pnj[k]
	p.scene = true
	p.acteur.cesser()
	return p


func pli_joue(g: Array, hum := "normal", tenir := true) -> void:
	j.pli.gestes.actif = true
	j.pli.acteur.jouer(g, tenir)
	j.pli.visage._h = 0.0
	j.pli.visage.humeur = hum


func joue(p: Pnj, g: Array, hum := "normal", tenir := true) -> void:
	p.acteur.jouer(g, tenir)
	p.visage._h = 0.0
	p.visage.humeur = hum


func pousse(v: Vector3) -> void:
	j.pousser_ech(v)


func suit_pli(c: Curve3D, d: float, anim: String, au_sol := true, tr := Tween.TRANS_LINEAR, ea := Tween.EASE_IN_OUT) -> void:
	j.pli.jouer(
		anim,
		0.12,
		(
			1.0
			if anim not in ["course", "marche"]
			else clampf(c.get_baked_length() / d / (6.8 if anim == "course" else 1.9), 0.5, 1.6)
		)
	)
	anime(
		func(u: float):
			var p := sur(c, u)
			var q := sur(c, u + 0.03) - sur(c, u - 0.03)
			p = sol(p) if au_sol else p
			j.global_position = p
			if Vector2(q.x, q.z).length() > 0.01:
				var e := wrapf(atan2(q.x, q.z) - j._cap, -PI, PI)
				j._penche = lerpf(j._penche, clampf(-e * 1.2, -0.3, 0.3), 0.3)
				j._cap = lerp_angle(j._cap, atan2(q.x, q.z), 0.35),
		d,
		tr,
		ea
	)


func dit(i: int, bulle := true) -> float:
	## une réplique du bloc « cine.<nom> », dans une bulle ou en voix hors champ ; rend sa durée
	var l: Dictionary = Repliques.scene("cine." + nom)[i]
	if _passe:
		return 0.0
	av.dialogue.dire_voix(l)
	var pli: bool = l.nom == "Pli"
	var o := {
		"l": l,
		"t": 0.0,
		"ac": l.a.duplicate(),
		"A": j.pli.acteur if pli else (geants[l.nom][0] if geants.has(l.nom) else av.pnj[l.nom].acteur),
		"V": j.pli.visage if pli else (geants[l.nom][1] if geants.has(l.nom) else av.pnj[l.nom].visage),
		"bulle": bulle
	}
	for q in _dits:
		q.A.parle = false
		q.V.ouv = 0.0
	_dits = [o]
	if bulle:
		ui.bulles.bandeau = {}
		o.V._h = 0.0
		o.V.humeur = l.humeur
		o["nom"] = l.nom
		o["b"] = ui.bulles.dire(l.nom, Pnj.NOMS.get(l.nom, "Pli"), l.texte, l.style, l.humeur, _bouche_de.bind(l.nom, true), [])
		o.b.bout = _bouche_de.bind(l.nom)
	else:
		ui.bulles.fermer()
		ui.bulles.recit(l.texte, l.style)
	return l.d


var geants := {}  ## les îles parlent aussi : [acteur, visage, d'où vient la voix]


func _bouche_de(n: String, calme := false) -> Vector3:
	## calme : sans les sauts, pour que la bulle ne bondisse pas avec celui qui parle
	if geants.has(n):
		return (geants[n][2] as Callable).call()
	if n == "Pli":
		return av.dialogue.tete_calme(n) if calme else av.dialogue.tete(n)
	return av.pnj[n].tete_calme() if calme else av.pnj[n].tete()


func _process(d: float) -> void:
	if not actif:
		return
	_t += d
	_demande = maxf(0.0, _demande - d / maxf(Engine.time_scale, 0.1))
	if nom == "fete" and ui.cine:
		_retenir(d)
	if ui.cine:
		ui.cine.passe = minf(_demande, 0.5) if ui._voile_but < 1.0 else 0.0
	for f in _boucles:
		f.call(d, _t)
	for o in _dits.duplicate():
		o.t += d
		var n: float = o.t * Repliques.CADENCE * o.l.vite
		if o.bulle:
			var b := Repliques.bouche(o.l, o.t)
			o.V.ouv = b
			o.A.ouv = b
			o.A.parle = o.t < o.l.d - 0.1
			o.b.n = n
			while o.ac and o.t >= o.ac[0]:
				o.ac.pop_front()
				o.A.accent(1.0)
			# celui qui parle est sorti du cadre
			if o.t > 0.15 and not o.get("hors", false) and not cam.is_position_in_frustum(_bouche_de(o.nom)):
				o.hors = true
				ui.bulles.fermer()
			if o.t > o.l.d + 0.9:
				ui.bulles.fermer()
				o.V.ouv = -1.0
				_dits.erase(o)
		else:
			if ui.bulles.bandeau:
				ui.bulles.bandeau.n = n
			if o.t > o.l.d + 1.1:
				ui.bulles.bandeau = {}
				_dits.erase(o)
	if _vue.is_valid():
		_tv += d
		_voir()


func petales(p: Vector3, n := 24, r := 6.0) -> void:
	for i in 4:
		Effets.gerbe(
			p + Vector3(randf_range(-r, r), randf_range(2.5, 5.0), randf_range(-r, r)),
			n / 4,
			Color("ffd3e0"),
			1.6,
			1.6,
			Vector3.DOWN,
			80,
			0.8,
			2.6,
			"petale"
		)


func pluie(m: Mesh, p: Vector3, bte: Vector3, n: int, vie: float, e := 1.0) -> CPUParticles3D:
	var c := CPUParticles3D.new()
	c.mesh = m
	c.material_override = mo.mat_decor
	c.amount = n
	c.lifetime = vie
	c.preprocess = vie * 0.6
	c.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	c.emission_box_extents = bte
	c.direction = Vector3(1, -0.4, 0.2)
	c.spread = 30.0
	c.gravity = Vector3(0.3, -0.5, 0)
	c.initial_velocity_min = 1.0
	c.initial_velocity_max = 3.0
	c.angle_min = -180
	c.angle_max = 180
	c.angular_velocity_min = -140
	c.angular_velocity_max = 140
	c.particle_flag_rotate_y = true
	c.scale_amount_min = e * 0.7
	c.scale_amount_max = e * 1.2
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	av.add_child(c)
	c.global_position = p
	_restes.append(c)
	return c


func sautille(l: Array, f: Callable) -> void:
	## le mobilier bondit au rythme de la secousse ; f donne la force de 0 à 1
	var b := l.map(func(n): return n.transform)
	var ph := l.map(func(_n): return randf() * TAU)
	boucle(
		func(_d, t):
			for i in l.size():
				var k: float = f.call()
				var h := absf(sin(t * 11.0 + ph[i]))
				l[i].transform = (
					b[i].translated(Vector3(0, h * 0.24 * k, 0))
					* Transform3D(
						Basis.from_euler(Vector3(sin(t * 13.0 + ph[i]), 0, cos(t * 12.0 + ph[i])) * 0.07 * k), Vector3.ZERO
					)
				)
	)


func pres(noms: Array, p: Vector3, r: float) -> Array:
	var l := []
	for n in noms:
		for m in mo.poses.get(n, []):
			if is_instance_valid(m) and m.global_position.distance_to(p) < r:
				l.append(m)
	return l


# --- 1. La lettre s'envole, Pli la rattrape
func _arrivee() -> void:
	var L := mo.lentille.position
	var fin := av.pt("Pli")
	var feu: ShaderMaterial = mo.lentille.material_override
	mo.vitesse_jour = 0.0
	mo.heure = 0.90
	feu.set_shader_parameter("feu", 1.0)
	av._allumer_faisceau()
	av._faisceau.visible = true
	Sons.musique("musique_nuit")
	var G: Array = []
	for g in av.groupes:
		G += av.groupes[g].vivants.filter(
			func(e): return is_instance_valid(e) and e.global_position.distance_to(Vector3(20, 0, 22)) < 16.0
		)
	cacher(G)
	j.global_position = Vector3(26, 0, 24)
	j.global_position = sol(j.global_position)
	j.pli.cape.replacer()
	# le Phare, la nuit : la vue tourne autour de la lampe, qui vacille et s'éteint
	plan(
		func(t: float):
			var a := 0.35 + t * 0.10
			return [
				L + Vector3(sin(a) * (30.0 - t * 1.9), -7.0 + t * 1.15, cos(a) * (30.0 - t * 1.9)),
				L + Vector3(0, -5.0 + t * 0.7, 0),
				48.0
			]
	)
	await att(0.7)
	var d := dit(0, false)
	await att(d - 1.3)
	anime(
		func(u):
			feu.set_shader_parameter("feu", clampf((1.0 - u) + 0.6 * sin(u * 26.0) * (1.0 - u), 0.0, 1.0))
			av._faisceau.visible = u < 0.9 and sin(u * 30.0) > -0.3,
		1.3,
		Tween.TRANS_LINEAR
	)
	Sons.jouer("vide", -2, 0.5)
	await att(1.35)
	# un souffle : des lettres jaillissent de la lampe éteinte
	av._eteindre_faisceau()
	Sons.jouer("souffle", 0, 0.6)
	Effets.anneau(L, 7.0, Color("bfe6ff"), 0.8, false)
	cam.secouer(0.5)
	var lettre := prop("Lettre", L, 1.7)
	Effets.halo(lettre, Color("fff0c0"), 0.9, 0.5)
	var autres := []
	for k in 6:
		autres.append(prop("Lettre", L, 1.5))
	for k in 6:
		var a := k * 1.05 + 0.4
		var c := rail(
			[
				L,
				L + Vector3(cos(a) * 7, 4.0 + k % 3, sin(a) * 7),
				L + Vector3(cos(a + 0.5) * 24, 3.0, sin(a + 0.5) * 24),
				L + Vector3(cos(a + 0.9) * 60, -8, sin(a + 0.9) * 60)
			]
		)
		var m: Node3D = autres[k]
		anime(
			func(u):
				m.global_position = sur(c, u)
				m.rotation = Vector3(u * 9.0, u * 13.0 + k, u * 7.0),
			4.5,
			Tween.TRANS_QUAD,
			Tween.EASE_OUT
		)
	var vol := rail(
		[
			L,
			L + Vector3(-5, 4, 6),
			Vector3(74, 40, -70),
			Vector3(58, 27, -36),
			Vector3(40, 17, -14),
			Vector3(33, 9, 4),
			Vector3(28, 4.4, 15),
			Vector3(21, 2.6, 21)
		]
	)
	var bat := func(m: Node3D, u: float, c: Curve3D):
		var p := sur(c, u)
		var q := sur(c, u + 0.01) - p
		m.global_position = p + Vector3(0, 0.25 * sin(_t * 5.0), 0)
		m.rotation = Vector3(-PI / 2 + 0.6 * sin(_t * 7.0), atan2(q.x, q.z), 0.7 * sin(_t * 4.3))
	var D: float = Repliques.scene("cine.arrivee")[1].d + 1.3
	anime(func(u): bat.call(lettre, u, vol), D, Tween.TRANS_QUAD, Tween.EASE_IN_OUT)
	await att(0.95)
	# la vue vole derrière la lettre, au-dessus des îles, pendant que le jour se lève
	var der := [L + Vector3(4, 5, -4), lettre.global_position]
	plan(
		func(_x):
			var p := lettre.global_position
			der[1] = der[1].lerp(p, 0.10)
			var e: Vector3 = p + (der[0] - p).limit_length(6.5)
			der[0] = der[0].lerp(e + Vector3(0, 0.35, 0), 0.16)
			return [der[0], p + Vector3(0, -0.5, 0), 58.0, 0.10 * sin(_t * 1.1)]
	)
	anime(func(u): mo.heure = fposmod(0.90 + 0.16 * u, 1.0), D - 0.6, Tween.TRANS_SINE)
	dit(1, false)
	await att(D - 1.9)
	# les mauvais rêves sortent de terre et sautent après elle
	Sons.musique("musique")
	var C := Vector3(20, 0, 21.5)
	C = sol(C)
	var gr := []
	for k in 5:
		var a := k * 1.25 + 0.3
		var p := sol(C + Vector3(cos(a), 0, sin(a)) * (1.5 + 0.7 * (k % 2)))
		var e := pantin("grognon", p)
		e.scale = Vector3.ONE * 0.01
		gr.append(e)
	anime(func(u): lettre.scale = Vector3.ONE * lerpf(1.7, 0.85, u), 1.0)
	var tour := rail(
		[
			Vector3(24, 3.4, 17),
			C + Vector3(2.2, 1.9, 1.2),
			C + Vector3(-0.6, 1.5, 2.4),
			C + Vector3(-2.6, 1.8, 0.2),
			C + Vector3(-0.4, 2.3, -2.2),
			C + Vector3(2.6, 1.7, -0.6),
			C + Vector3(3.6, 1.6, 2.6),
			Vector3(27, 2.2, 26)
		]
	)
	var D2 := maxf(Repliques.scene("cine.arrivee")[2].d + 0.3, 5.0)
	anime(func(u): bat.call(lettre, u, tour), D2, Tween.TRANS_LINEAR)
	plan(
		func(t: float):
			return [
				C + Vector3(5.4 - t * 0.55, 0.75 + t * 0.16, 4.6 + t * 0.30),
				C.lerp(lettre.global_position, 0.35) + Vector3(0, 0.7, 0),
				50.0
			]
	)
	dit(2, false)
	for k in 5:
		var e: Ennemi = gr[k]
		apres(
			0.35 + 0.42 * k,
			func():
				Sons.jouer("pouf", -7, 1.1 + 0.1 * k)
				Sons.jouer("grogne", -9, 1.1 + 0.08 * k)
				Effets.gerbe(e.global_position + Vector3(0, 0.3, 0), 12, Color("c9b4ff"), 0.5, 3.0, Vector3.UP, 80, 1.0, 0.6)
		)
		anime(func(u): e.scale = Vector3.ONE * maxf(u, 0.01), 0.55, Tween.TRANS_BACK, Tween.EASE_OUT, 0.35 + 0.42 * k)
	boucle(
		func(dd, t):
			_ecarter(gr)
			for k in 5:
				_sauteur(gr[k], C, lettre.global_position, t * 1.0 + k * 0.37, dd)
	)
	await att(D2 - 1.0)
	# Pli déboule, disperse les Grognons et court derrière
	var piste := rail(
		[
			sol(Vector3(27.5, 0, 28)),
			Vector3(23, 0, 26.2),
			Vector3(17, 0, 25.6),
			Vector3(11.5, 0, 28.0),
			Vector3(6.5, 0, 31.5),
			Vector3(2.4, 0, 33.6)
		]
	)
	j.global_position = sol(sur(piste, 0.0))
	j._cap = -PI / 2
	j.pli.cape.replacer()
	j.pli.gestes.actif = false
	var D3: float = 5.4
	suit_pli(piste, D3, "course")
	var fuite := func(u: float):
		var p := sol(sur(piste, minf(u + 0.085, 1.0)))
		lettre.global_position = (
			p + Vector3(0, 1.15 + 0.35 * sin(u * 19.0) + 0.6 * smoothstep(0.93, 1.0, u), 0.35 * sin(u * 13.0))
		)
		lettre.rotation = Vector3(-PI / 2 + 0.7 * sin(_t * 9.0), _t * 2.0, 0.5 * sin(_t * 6.0))
	lettre.scale = Vector3.ONE * 0.55
	anime(fuite, D3, Tween.TRANS_LINEAR)
	pli_joue(["brave"], "effort")
	plan(
		func(t: float):
			var p := j.global_position
			var u := Vector3(sin(j._cap), 0, cos(j._cap))
			var s := u.cross(Vector3.UP)
			return [
				p + u * (4.6 - t * 0.25) + s * (-2.2 * cos(t * 0.5)) + Vector3(0, 0.9 + 0.12 * t, 0),
				p + u * 0.8 + Vector3(0, 0.75, 0),
				50.0
			]
	)
	boucle(
		func(_d, _x):
			if j.pli.anim.current_animation == "course" and fmod(_t, 0.24) < _d:
				Sons.jouer("pas", -15, 1.0, 0.14)
				Effets.gerbe(j.global_position, 2, Color("fff3d8"), 0.14, 0.9, Vector3.UP, 60.0, 0.2, 0.35)
	)
	dit(4)
	await att(2.0)
	dit(3, false)
	await att(D3 - 2.05)
	# le saut : le temps ralentit, la patte se referme sur l'enveloppe
	var a0 := j.global_position
	var a1 := sol(fin)
	var haut := (a0 + a1) * 0.5 + Vector3(0, 1.75, 0)
	j.pli.jouer("saut", 0.05, 1.0, true)
	Sons.jouer("saut", -4)
	pousse(Vector3(0.78, 1.32, 0.78))
	Effets.gerbe(a0, 14, Color("fff3d8"), 0.25, 3.0, Vector3.UP, 80)
	var l0 := lettre.global_position
	var cap0 := j._cap
	plan(
		func(t: float):
			return [
				a1 + Vector3(-1.2 + t * 0.35, 0.95, -3.7 + 0.3 * t),
				(j.global_position + Vector3(0, 0.80, 0)).lerp(lettre.global_position, 0.25).lerp(a1 + Vector3(0, 0.9, 0), 0.25),
				52.0,
				-0.05
			]
	)
	anime(func(u): Engine.time_scale = lerpf(1.0, 0.30, smoothstep(0.15, 0.45, u)) if u < 0.72 else 1.0, 0.62, Tween.TRANS_LINEAR)
	anime(
		func(u):
			j.global_position = a0.lerp(a1, u) + Vector3(0, 4.0 * 1.55 * u * (1.0 - u), 0)
			j._cap = cap0 + (TAU + wrapf(PI * 0.80 - cap0, -PI, PI)) * smoothstep(0.35, 1.0, u)
			lettre.global_position = (
				l0.lerp(haut + Vector3(0, 0.35, 0), smoothstep(0.0, 0.42, u))
				if u < 0.44
				else j.global_position + Vector3(0, 0.95, 0)
			),
		0.86,
		Tween.TRANS_LINEAR
	)
	pli_joue(["joie"], "effort")
	await att(0.37)
	Effets.anneau(lettre.global_position, 1.9, Color("fff0c0"), 0.5, false)
	Effets.gerbe(lettre.global_position, 16, Color("ffe9a8"), 1.2, 3.5, Vector3.UP, 180, 1.0, 0.8, "petale")
	Sons.jouer("lettre", 0, 1.0, 0.0)
	j.pli.visage.humeur = "joie"
	await att(0.49)
	Engine.time_scale = 1.0
	j.pli.jouer("reception", 0.03, 1.0, true)
	pousse(Vector3(1.4, 0.6, 1.4))
	Sons.jouer("reception", -4)
	Effets.gerbe(a1, 14, Color("fff3d8"), 0.3, 3.0, Vector3.UP, 85)
	await att(0.22)
	j.pli.jouer("repos", 0.2)
	var tient := func(_d, _x):
		if is_instance_valid(lettre):
			var u := Vector3(sin(j._cap), 0, cos(j._cap))
			lettre.global_transform = Transform3D(
				Basis(Vector3.UP, j._cap + 0.2 * sin(_t * 3.0)).scaled(Vector3.ONE * 0.34),
				(
					j.global_position
					+ u * 0.34
					+ u.cross(Vector3.UP) * 0.16
					+ Vector3(0, 0.47 + 0.50 * clampf(j.pli.acteur.x[Acteur.RX] - 1.4, 0.0, 1.0) + 0.02 * sin(_t * 5.0), 0)
				)
			)
	boucle(tient)
	pli_joue(["montre_objet", "joie_saute", "salue"], "joie")
	plan(
		func(t: float):
			return [a1 + Vector3(1.55 - t * 0.12, 0.62 + t * 0.05, -1.9 + t * 0.10), a1 + Vector3(0.12, 0.78, 0), 40.0]
	)
	await att(0.25)
	d = dit(5)
	await att(maxf(d, 2.0) + 0.9)
	j.global_position = fin
	j.global_position = sol(fin)
	j._cap = lerp_angle(j._cap, PI, 1.0)
	mo.heure = 0.06
	mo.vitesse_jour = 1.0
	feu.set_shader_parameter("feu", 0.0)
	av._eteindre_faisceau()
	cam.lacet = 0.0
	j.pli.cape.replacer()


func _ecarter(l: Array) -> void:
	for a in l:
		for b in l:
			if a != b and is_instance_valid(a) and is_instance_valid(b):
				var v: Vector3 = a.global_position - b.global_position
				v.y = 0
				if v.length() < 1.35:
					a.global_position += (v.normalized() if v.length() > 0.01 else Vector3.RIGHT) * 0.05


func _sauteur(e: Ennemi, c: Vector3, but: Vector3, t: float, _d: float) -> void:
	if not is_instance_valid(e) or e.scale.x < 0.5:
		return
	var f := fmod(t * 1.35, 1.0)
	var h := sin(f * PI)
	var p := e.global_position
	var v := but - p
	v.y = 0
	var y0: float = e.get_meta("y", p.y)
	e.set_meta("y", y0)
	p.y = y0 + 0.95 * h
	if f > 0.05 and f < 0.95 and v.length() > 0.5:
		p += v.normalized() * 0.022
	e.global_position = p
	e._m.rotation.y = lerp_angle(e._m.rotation.y, atan2(v.x, v.z), 0.2)
	var q := 0.22 * cos(f * TAU) * (1.0 if f < 0.12 or f > 0.88 else 0.4)
	e._m.scale = Vector3(1.0 + q, 1.0 - q, 1.0 + q)
	for b in ["BrasL", "BrasR"]:
		if e.parties.has(b):
			e.parties[b].rotation.x = -2.2 * h


# --- 2. La première secousse
func _secousse() -> void:
	var c := scene("Cachet")
	var P := c.global_position
	var u := j.global_position - P
	u.y = 0
	u = u.normalized()
	var s := vue_libre(
		(P + j.global_position) * 0.5, u.cross(Vector3.UP) * av.dialogue._cote, 3.7, 0.7, [c.tete(), av.dialogue.tete("Pli")]
	)
	u = u - s * u.dot(s)
	u = u.normalized()
	var f := [0.0]
	c.regarde = j.global_position
	var l := pres(["Caisse", "Tonneau", "Banc", "Boite", "Lampe", "Panneau", "Etal"], P, 24.0)
	sautille(l, func(): return f[0])
	var mil := (P + j.global_position) * 0.5
	Sons.musique("")
	Sons.jouer("seisme", -6, 0.8, 0.0)
	joue(c, ["ecoute"])
	pli_joue(["ecoute"], "peur")
	# ras du sol : un caillou se met à danser
	var gal := []
	for k in 9:
		var p := sol(mil + s * (1.7 + 0.2 * (k % 3)) + u * (k - 4) * 0.20)
		gal.append([prop("Rocher0", p, 0.030 + 0.012 * (k % 3)), p, randf() * 6.0])
	boucle(
		func(_d, t):
			for g in gal:
				g[0].global_position = g[1] + Vector3(0, absf(sin(t * 15.0 + g[2])) * 0.22 * f[0], 0)
				g[0].rotation = Vector3(t * 6.0, t * 4.0, 0) * f[0]
	)
	anime(func(x): f[0] = x, 1.5, Tween.TRANS_QUAD, Tween.EASE_IN)
	plan(
		func(t: float):
			return [sol(mil + s * 2.75) + Vector3(0, 0.16 + 0.05 * t, 0) + u * (0.5 - 0.3 * t), mil + Vector3(0, 0.36, 0), 46.0]
	)
	await att(1.5)
	# tout le village tangue
	cam.secouer(2.4)
	Sons.jouer("seisme", 1, 1.0, 0.0)
	petales(mil, 32)
	joue(c, ["vacille"], "peur")
	pli_joue(["vacille"], "peur")
	boucle(
		func(_d, _t2):
			if f[0] > 0.5 and nom == "secousse":
				cam.secouer(0.9 * f[0])
	)
	plan(
		func(t: float):
			return [
				mil + s * (3.6 - 0.25 * t) + u * 0.4 + Vector3(0, 0.75 + 0.1 * t, 0),
				mil + Vector3(0, 0.82, 0),
				50.0,
				0.10 * sin(t * 4.2)
			]
	)
	await att(0.35)
	dit(0)
	for k in 3:
		apres(
			0.5 + 0.7 * k,
			func():
				Sons.jouer("ecrase", -9, 0.7)
				petales(mil, 16)
		)
	await att(1.7)
	var d := dit(1)
	await att(d + 0.25)
	ui.bulles.fermer()
	# la vue file vers l'ouest, au ras des cimes, jusqu'à… quelque chose qui frémit
	var O := mo.oeil.global_position
	var v := rail(
		[
			P + Vector3(-9, 9.5, -3),
			Vector3(-40, 11.5, -6),
			Vector3(-72, 11.0, -8.5),
			Vector3(-92, 7.8, -8.0),
			O + Vector3(8.4, -0.5, 2.0)
		]
	)
	plan(
		func(t: float):
			var x := 1.0 - pow(1.0 - clampf(t / 2.3, 0, 1), 2.2)
			var o := sur(v, x)
			return [
				o,
				sur(v, x + 0.12).lerp(O + Vector3(2.4, -1.2, 0.4), smoothstep(0.45, 0.95, x)),
				lerpf(74.0, 30.0, smoothstep(0.3, 1.0, x)),
				0.14 * sin(t * 2.0) * (1.0 - x)
			]
	)
	Sons.jouer("souffle", -2, 0.5)
	await att(1.9)
	Sons.jouer("eveil", -1, 0.62, 0.0)
	anime(func(x): av._oeil(0.075 * sin(x * PI) * (1.0 + 0.25 * sin(x * 40.0))), 1.5)
	for k in 5:
		Effets.gerbe(O + Vector3(3.0, 2.6 - k * 0.3, -2.4 + k * 1.2), 8, Color("d9cfae"), 0.35, 1.4, Vector3.DOWN, 40, 3.0, 1.2)
	anime(func(x): f[0] = 1.0 - x, 1.5)
	await att(1.75)
	av._oeil(0.0)
	f[0] = 0.0
	# plus rien. Une dernière pierre retombe.
	joue(c, ["sursaut"], "peur")
	pli_joue(["sursaut"], "peur")
	plan(func(t: float): return [mil + s * (2.9 - 0.12 * t) + Vector3(0, 0.62, 0), mil + Vector3(0, 0.80, 0), 44.0])
	Sons.jouer("matelas", -10, 1.4)
	petales(mil, 12, 2.0)
	await att(1.0)


# --- 3. Le moulin repart, Pli s'envole
func _moulin() -> void:
	var z := scene("Zephyrine")
	var Z := z.global_position
	var A: MeshInstance3D = mo.ailes[0]
	var H := A.global_position
	var B := Basis(Vector3.UP, deg_to_rad(mo.plan.Moulin[0][3]))
	var av0 := B * Vector3.RIGHT
	var u := j.global_position - Z
	u.y = 0
	u = u.normalized()
	var dep := j.global_position
	z.regarde = H
	A.visible = false
	mo.moulin_marche = 0.0
	mo._v_ailes = 0.0
	var P := []
	for k in 3:
		var p := sol(Z + av0.rotated(Vector3.UP, -0.9 + 0.9 * k) * 1.5)
		var m := prop("Aile", p, 1.0)
		P.append([m, p])
		m.global_transform = Transform3D(Basis.from_euler(Vector3(1.35, k * 1.1, 0)), p + Vector3(0, 0.12, 0))
	var pose := func(k: int):
		return Transform3D(B * Basis(Vector3.RIGHT, k * TAU / 3.0) * Basis.from_scale(Vector3.ONE * 1.78), H + av0 * 0.12)
	pli_joue(["montre_haut"], "peur")
	plan(
		func(t: float):
			return [
				Z + av0 * 6.4 + Vector3(0, 0.55, 0) + av0.cross(Vector3.UP) * (2.6 - 0.35 * t),
				(Z + Vector3(0, 0.9, 0)).lerp(H, 0.30 + 0.16 * minf(t, 3.0)),
				60.0,
				0.03 * sin(t)
			]
	)
	joue(z, ["montre_haut", "montre_haut", "joie_saute"], "effort")
	await att(0.25)
	dit(0)
	for k in 3:
		var m: Node3D = P[k][0]
		var t0: Transform3D = m.global_transform
		var t1: Transform3D = pose.call(k)
		var mi := (t0.origin + t1.origin) * 0.5 + av0 * (3.4 - k * 0.8) + Vector3(0, 1.5, 0)
		var c := rail([t0.origin, mi, t1.origin])
		Sons.jouer("lance", -3, 0.8 + 0.1 * k)
		Effets.gerbe(t0.origin, 12, Color("fff3d8"), 0.3, 3.5, Vector3.UP, 60)
		anime(
			func(x):
				var q := t0.basis.get_rotation_quaternion().slerp(t1.basis.get_rotation_quaternion(), smoothstep(0.3, 1.0, x))
				m.global_transform = Transform3D(
					Basis(q) * Basis(Vector3.RIGHT, (1.0 - x) * TAU * 2.0) * Basis.from_scale(Vector3.ONE * lerpf(1.0, 1.78, x)),
					sur(c, x)
				),
			0.80,
			Tween.TRANS_QUAD,
			Tween.EASE_IN
		)
		await att(0.80)
		Sons.jouer("ecrase", -5, 1.2 + 0.15 * k)
		Sons.jouer("timbre", -5, 0.8 + 0.2 * k)
		cam.secouer(0.7)
		Effets.anneau(H + av0 * 0.4, 2.6, Color("ffe08a"), 0.4, false)
		Effets.gerbe(H + av0 * 0.4, 14, Color("ffe9a8"), 0.9, 4.0, av0, 80, 2.0, 0.7, "petale")
		z.acteur.accent(1.2)
		if k == 1:
			dit(1)
		await att(0.16)
	for q in P:
		q[0].visible = false
	# les ailes s'ébranlent, un grand souffle balaie la butte
	A.visible = true
	anime(func(x): mo.moulin_marche = 2.4 * x, 1.6, Tween.TRANS_QUAD, Tween.EASE_IN)
	Sons.jouer("pierre", -4, 1.3)
	joue(z, ["joie_saute", "ouvre"], "joie")
	j.pli.cape.vent = av0 * 16.0
	j.pli.cape.forme = "libre"
	pli_joue(["vent"], "peur")
	j._cap = atan2(-av0.x, -av0.z)
	plan(
		func(t: float):
			return [
				H + av0 * (4.6 + 1.2 * t) + av0.cross(Vector3.UP) * (2.2 - 0.6 * t) + Vector3(0, -1.6 - 0.9 * t, 0),
				H + Vector3(0, -0.4 - 0.9 * t, 0),
				56.0,
				0.08 - 0.05 * t
			]
	)
	await att(1.3)
	Sons.jouer("souffle", 2, 0.55)
	cam.secouer(0.8)
	var por := mo.poses.Moulin[0].global_position + av0 * 2.4 + Vector3(0, 1.0, 0) as Vector3
	for k in 6:
		apres(
			k * 0.10,
			func():
				Effets.gerbe(por, 14, Color("fffdf2"), 1.3, 7.5, av0 + Vector3(0, 0.15, 0), 30, -0.4, 1.5)
				Effets.gerbe(
					por + Vector3(randf_range(-2, 2), 0.5, randf_range(-2, 2)),
					8,
					Color("a7d65a"),
					0.9,
					8.0,
					av0,
					50,
					0.5,
					1.6,
					"petale"
				)
		)
	await att(0.35)
	# la cape s'ouvre toute seule
	var d0 := sol(dep)
	var haut := rail(
		[
			d0,
			d0 + Vector3(0, 2.2, 0) + av0 * 1.5,
			H + av0 * 7.0 + Vector3(0, 0.6, 0),
			H + av0 * 4.2 + av0.cross(Vector3.UP) * 6.8 + Vector3(0, 2.6, 0),
			H - av0 * 5.8 + av0.cross(Vector3.UP) * 4.2 + Vector3(0, 3.6, 0),
			H - av0 * 4.6 - av0.cross(Vector3.UP) * 6.2 + Vector3(0, 2.8, 0),
			H + av0 * 6.4 - av0.cross(Vector3.UP) * 4.4 + Vector3(0, -0.6, 0),
			d0 + av0 * 2.6 + Vector3(0, 1.2, 0),
			d0
		]
	)
	j.pli.cape.vent = Vector3.ZERO
	j.pli.cape.forme = "voile"
	Sons.jouer("voile", 0)
	pousse(Vector3(0.8, 1.35, 0.8))
	j.pli.gestes.actif = false
	j.pli.visage.humeur = "peur"
	Effets.anneau(d0 + Vector3(0, 0.2, 0), 3.0, Color("bff3ff"), 0.5)
	suit_pli(haut, 7.4, "plane", false, Tween.TRANS_SINE)
	boucle(
		func(_d, _x):
			Sons.planer(0.8 if j.pli.cape.forme == "voile" else 0.0)
			if randf() < 0.3 and j.pli.cape.forme == "voile":
				Effets.gerbe(j.global_position - Vector3(0, 1.0, 0), 1, Color("e8fbff"), 0.16, 2.0, Vector3.UP, 30, -2.0, 0.6)
	)
	plan(
		func(t: float):
			var p := j.global_position
			return [
				d0 + av0 * 5.6 + av0.cross(Vector3.UP) * (3.2 - t * 0.5) + Vector3(0, 0.7 + t * 0.9, 0),
				p + Vector3(0, 0.6, 0),
				54.0
			]
	)
	dit(2)
	await att(1.9)
	var der := [j.global_position + Vector3(0, 1, 0)]
	plan(
		func(t: float):
			var p := j.global_position
			var v := Vector3(sin(j._cap), 0, cos(j._cap))
			var a := 0.45 + 2.3 * smoothstep(1.1, 2.9, t)
			var o := p + (v * cos(a) + v.cross(Vector3.UP) * sin(a)) * 3.0 + Vector3(0, 0.15 + 0.3 * t, 0)
			der[0] = der[0].lerp(o, 0.10 if t > 0.05 else 1.0)
			return [
				der[0], p + v * 0.9 * smoothstep(1.4, 3.0, t) + Vector3(0, 0.65, 0), 62.0, clampf(-j._penche * 0.6, -0.2, 0.2)
			]
	)
	await att(0.8)
	j.pli.visage.humeur = "joie"
	dit(3)
	await att(3.2)
	z.regarde = d0
	plan(
		func(t: float):
			return [
				d0 + av0 * 3.6 + av0.cross(Vector3.UP) * (1.6 - 0.2 * t) + Vector3(0, 0.75, 0),
				j.global_position.lerp(d0, 0.45) + Vector3(0, 0.6, 0),
				52.0
			]
	)
	await att(1.4)
	j.pli.cape.forme = "libre"
	j.global_position = d0
	j.pli.jouer("reception", 0.04, 1.0, true)
	pousse(Vector3(1.4, 0.62, 1.4))
	Sons.jouer("reception", -3)
	Effets.gerbe(d0, 16, Color("fff3d8"), 0.3, 3.0, Vector3.UP, 85)
	anime(func(x): mo.moulin_marche = lerpf(2.4, 1.0, x), 1.0)
	var w := Z - d0
	j._cap = atan2(w.x, w.z)
	await att(0.25)
	j.pli.jouer("repos", 0.15)
	pli_joue(["joie_saute"], "joie")
	joue(z, ["joie_saute"], "joie")
	await att(1.0)
	A.visible = true
	mo.moulin_marche = 1.0
	Sons.planer(0.0)


# --- 4. La porte du temple
func _porte() -> void:
	var D := av._porte
	var u := av._porte_u
	var s := u.cross(Vector3.UP)
	var l := scene("Lichen")
	var a0 := l.global_position
	var a1 := j.global_position
	var c1 := j._cap
	ui.voiler(1.0)
	await att(0.42)
	l.global_position = sol(D + u * 7.4 + s * 0.4)
	l.regarde = D
	l._lac = atan2(-u.x, -u.z)
	j.global_position = sol(D + u * 8.4 - s * 1.3)
	j._cap = l._lac
	j.pli.cape.replacer()
	Sons.musique("")
	for g in av.groupes:
		cacher(av.groupes[g].vivants.filter(func(e): return is_instance_valid(e) and e.global_position.distance_to(D) < 38.0))
	var f := [0.0]
	var bt: Array[Node3D] = mo.battants
	av._battants(0.0)
	plan(
		func(t: float):
			return [
				D + u * (12.6 - 0.8 * t) + s * (2.8 - 0.5 * t) + Vector3(0, 0.7 + 0.2 * t, 0),
				D + u * 2.0 + Vector3(0, 1.9, 0),
				52.0
			]
	)
	ui.voiler(0.0)
	await att(0.25)
	# Lichen s'avance de son pas bougon, Pli trottine derrière
	anime(func(x): l.marche = x, 0.2)
	var l0 := l.global_position
	var l1 := sol(D + u * 4.6 + s * 0.3)
	anime(func(x): l.global_position = l0.lerp(l1, x), 2.5, Tween.TRANS_LINEAR)
	suit_pli(rail([j.global_position, sol(D + u * 5.9 - s * 1.2)]), 2.3, "marche")
	await att(2.4)
	anime(func(x): l.marche = 1.0 - x, 0.2)
	await att(0.1)
	j.pli.jouer("repos", 0.2)
	pli_joue(["curieux"])
	# trois coups de bâton : la pierre répond
	plan(
		func(t: float):
			return [
				l1 + u * 1.1 + s * (2.1 - 0.15 * t) + Vector3(0, 0.45, 0), l1 - u * 0.9 + Vector3(0, 0.95 + 0.10 * t, 0), 56.0
			]
	)
	dit(0)
	var br: Node3D = l.parties.get("BrasR")
	for k in 3:
		anime(func(x): f[0] = 0.75 * sin(x * PI * 0.5) if x < 0.6 else 0.75 * (1.0 - (x - 0.6) / 0.4), 0.34, Tween.TRANS_LINEAR)
		if k == 0:
			boucle(
				func(_d, _x):
					if br and nom == "porte":
						br.rotation.x -= f[0]
						l.acteur.x[Acteur.CX] = lerpf(l.acteur.x[Acteur.CX], -0.12 if f[0] > 0.2 else 0.12, 0.25)
			)
		await att(0.34)
		f[0] = 0.0
		cam.secouer(0.9 + 0.3 * k)
		Sons.jouer("ecrase", -3 + k, 0.9 - 0.08 * k)
		Effets.anneau(l1 - u * 0.4 + Vector3(0, 0.12, 0), 3.4 + 1.2 * k, Color("bff08a"), 0.7)
		Effets.gerbe(l1 - u * 0.4, 8, Color("e9dcb8"), 0.25, 2.5, Vector3.UP, 80)
		Effets.gerbe(
			D + Vector3(0, 4.6, 0) + s * randf_range(-1.5, 1.5), 12, Color("d9cfae"), 0.30, 1.2, Vector3.DOWN, 40, 5.0, 1.2
		)
		for b in bt:
			b.position += Vector3(0, 0.03, 0) if k % 2 == 0 else Vector3(0, -0.03, 0)
		await att(0.30)
	for b in bt:
		b.position.y -= 0.03
	# les battants s'ouvrent, un souffle chaud emporte tout
	l.acteur.jouer(["recule"], true)
	plan(
		func(t: float):
			return [D + u * (7.6 + 0.5 * t) - s * (0.6 - 0.4 * t) + Vector3(0, 0.6 + 0.1 * t, 0), D + Vector3(0, 2.0, 0), 58.0]
	)
	Sons.jouer("pierre", 1, 0.9)
	anime(func(x): av._battants(x), 2.0, Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
	boucle(
		func(_d, _x):
			if nom == "porte" and _tv < 1.6:
				cam.secouer(0.35)
	)
	await att(0.9)
	Sons.jouer("souffle", 2, 0.5)
	j.pli.cape.vent = u * 22.0
	pli_joue(["vent"], "mal")
	joue(l, ["vent"], "mal")
	for k in 9:
		apres(
			0.12 * k,
			func():
				Effets.gerbe(
					D + Vector3(0, 1.2 + randf() * 1.6, 0) + s * randf_range(-1.2, 1.2),
					9,
					Color("ffe6c9"),
					0.8,
					9.0,
					u,
					22,
					-0.3,
					1.1
				)
				Effets.gerbe(D + Vector3(0, 1.5, 0), 5, Color("ffd3e0"), 1.2, 9.0, u, 30, 0.2, 1.5, "petale")
		)
	for k in 5:
		var e := pantin("chauve" if k == 2 else "grognon", D - u * 1.6 + Vector3(0, 0.8, 0))
		var but: Vector3 = D + u * (17.0 + k) + s * ([-5.0, 4.0, 0.6, -2.2, 6.5][k]) + Vector3(0, [3.0, 4.5, 6.0, 2.2, 3.4][k], 0)
		var c := rail([e.global_position, D + u * 3.0 + s * ([-1.4, 1.2, 0.2, -0.7, 1.6][k]) + Vector3(0, 1.9 + 0.3 * k, 0), but])
		e.visible = false
		e.visage.humeur = "mal"
		apres(
			0.25 + 0.22 * k,
			func():
				e.visible = true
				Sons.jouer("grogne", -5, 1.3 + 0.1 * k)
		)
		anime(
			func(x):
				e.global_position = sur(c, x)
				e._m.rotation = Vector3(x * 14.0, x * 5.0, x * 9.0 + k),
			1.15,
			Tween.TRANS_QUAD,
			Tween.EASE_IN,
			0.25 + 0.22 * k
		)
	await att(2.6)
	# le calme. Et dans le noir, deux yeux
	j.pli.cape.vent = Vector3.ZERO
	joue(l, ["croise"], "effort")
	var yeux := []
	for q: float in [-1.0, 1.0]:
		var y := _oeil_noir(D - u * 0.12 + Vector3(0, 2.2, 0) + s * 0.62 * q, u, q)
		yeux.append(y)
	pli_joue(["penche"], "murmure")
	plan(
		func(t: float):
			return [
				j.global_position + u * 1.7 - s * 0.9 + Vector3(0, 1.15, 0),
				D + Vector3(0, 1.45 + 0.05 * t, 0),
				lerpf(50.0, 40.0, smoothstep(0.0, 3.4, t))
			]
	)
	await att(0.25)
	var d := dit(1)
	await att(d + 0.15)
	Sons.jouer("eveil", -5, 0.7, 0.0)
	anime(
		func(x):
			for y in yeux:
				y.scale = Vector3(1, maxf(x, 0.01), 1),
		0.35,
		Tween.TRANS_BACK,
		Tween.EASE_OUT
	)
	await att(0.85)
	anime(
		func(x):
			for y in yeux:
				y.scale.y = maxf(absf(2.0 * x - 1.0), 0.02),
		0.20
	)
	await att(0.5)
	plan(
		func(t: float):
			return [
				j.global_position - u * (1.7 - 0.1 * t) + s * 0.5 + Vector3(0, 0.72, 0),
				j.global_position + Vector3(0, 0.80, 0),
				42.0
			]
	)
	pli_joue(["recule"], "peur")
	d = dit(2)
	await att(d + 0.5)
	ui.voiler(1.0)
	await att(0.45)
	l.global_position = a0
	j.global_position = a1
	j._cap = c1
	j.pli.cape.replacer()
	av._battants(1.0)
	cam._fx = 0.0
	ui.voiler(0.0)


func _oeil_noir(p: Vector3, u: Vector3, q: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var g := QuadMesh.new()
	g.size = Vector2(0.62, 0.50)
	m.mesh = g
	var x := StandardMaterial3D.new()
	x.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	x.albedo_color = Color("ff9ad0")
	var im := Image.create(96, 80, false, Image.FORMAT_RGBA8)
	for a in 96:
		for b in 80:
			var v := Vector2((a - 47.5) / 46.0, (b - 39.5) / 38.0)
			var k := v.length() < 1.0 and v.y > -0.15 - 0.75 * v.x * q
			var pu := Vector2(v.x * 3.4, (v.y - 0.15) * 1.5).length() < 1.0
			im.set_pixel(a, b, Color(0.12, 0.02, 0.2, 1) if k and pu else (Color(1, 1, 1, 1) if k else Color(1, 1, 1, 0)))
	x.albedo_texture = ImageTexture.create_from_image(im)
	x.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.material_override = x
	av.add_child(m)
	m.global_transform = Transform3D(Basis(Vector3.UP, atan2(u.x, u.z)), p)
	m.scale.y = 0.01
	_restes.append(m)
	return m


# --- 5. Le Grand Cauchemar se rassemble
func _boss() -> void:
	var T := av.temple
	var C := T.g(T.plan.arene)
	var b := T.boss
	b.visible = false
	b.process_mode = Node.PROCESS_MODE_DISABLED
	var dep := C + Vector3(0, 0, 10.2)
	var H := T.herses[2]
	var hy := T.v(T.plan.herses[2]).y
	Sons.musique("")
	# Pli entre sur la pointe des pattes ; la herse tombe derrière lui
	j._cap = PI
	suit_pli(rail([j.global_position, dep]), 1.5, "marche")
	plan(
		func(t: float): return [dep + Vector3(-1.9 + 0.3 * t, 0.55, -2.9 + 0.2 * t), j.global_position + Vector3(0, 0.8, 0), 50.0]
	)
	await att(0.4)
	var d := dit(0)
	await att(maxf(d - 0.2, 1.15))
	j.pli.jouer("repos", 0.2)
	anime(
		func(x): H.position.y = lerpf(hy + 4.0 if H.position.y > hy else hy - 5.2, hy, x), 0.30, Tween.TRANS_QUAD, Tween.EASE_IN
	)
	await att(0.30)
	cam.secouer(1.6)
	Sons.jouer("ecrase", 0, 0.8)
	Sons.jouer("pierre", -3, 1.3)
	Effets.gerbe(dep + Vector3(0, 0.2, 5.0), 24, Color("e7d6ff"), 0.5, 4.0, Vector3.UP, 80)
	pli_joue(["sursaut"], "peur")
	pousse(Vector3(0.8, 1.3, 0.8))
	await att(0.55)
	# des miettes de cauchemar accourent de partout et s'entassent
	var N := 20
	var gr := []
	for k in N:
		var a := k * TAU / N + 0.2
		var e := pantin("grognon" if k % 4 else "chauve", C + Vector3(cos(a) * 14.0, 0, sin(a) * 14.0))
		e.scale = Vector3.ONE * 0.85
		gr.append([e, a, 0.085 * k])
	var bo := MeshInstance3D.new()
	var sp := SphereMesh.new()
	sp.radius = 1.0
	sp.height = 2.0
	bo.mesh = sp
	bo.material_override = Palette.perso(Color("3a1f73"))
	av.add_child(bo)
	bo.global_position = C + Vector3(0, 0.6, -3)
	bo.scale = Vector3.ONE * 0.01
	_restes.append(bo)
	var gros := [0.0]
	var colle := []
	boucle(
		func(_d, _x):
			if nom != "boss" or not is_instance_valid(bo):
				return
			var g: float = gros[0]
			var w := 0.06 * sin(_t * 17.0)
			bo.scale = Vector3(g * (1.0 + w), g * (1.15 - w), g * (1.0 + w)) + Vector3.ONE * 0.01
			bo.global_position = C + Vector3(0, 0.3 + g * 0.95, -3) + Vector3(sin(_t * 31.0), 0, cos(_t * 27.0)) * 0.05 * g
			for q in colle:
				var e: Ennemi = q[0]
				var n: Vector3 = (q[1] as Vector3).rotated(Vector3.UP, _t * 1.4)
				e.visible = bo.visible
				e.global_position = bo.global_position + n * g * 0.96 - Vector3(0, 0.55, 0)
				e.scale = Vector3.ONE * (1.20 + 0.10 * sin(_t * 23.0 + n.x * 9.0))
				e._m.rotation = Vector3(n.y * -0.5, atan2(n.x, n.z), 0.25 * sin(_t * 15.0 + n.z * 7.0))
	)
	for q in gr:
		var e: Ennemi = q[0]
		var a: float = q[1]
		var ph := randf() * 6.0
		anime(
			func(x):
				var r: float = 14.0 * (1.0 - x)
				var an: float = a + x * 2.6
				var k: float = smoothstep(0.80, 1.0, x)
				e.global_position = (
					C
					+ Vector3(
						cos(an) * r,
						0.9 * absf(sin(x * 16.0 + ph)) + 2.4 * k * (1.0 - k) * 2.0 + gros[0] * k,
						sin(an) * r - 3.0 * x
					)
				)
				e._m.rotation.y = -an - PI
				e.scale = Vector3.ONE * lerpf(0.85, 0.05, k),
			1.75,
			Tween.TRANS_QUAD,
			Tween.EASE_IN,
			q[2]
		)
		apres(
			1.76 + q[2],
			func():
				e.visible = false
				gros[0] = minf(gros[0] + 0.09, 1.8)
				e.visible = true
				colle.append(
					[
						e,
						Vector3(
							cos(a * 7.64) * sqrt(1.0 - pow(1.0 - 2.0 * (q[2] / 1.62), 2.0)),
							1.0 - 2.0 * (q[2] / 1.62),
							sin(a * 7.64) * sqrt(1.0 - pow(1.0 - 2.0 * (q[2] / 1.62), 2.0))
						)
					]
				)
				Sons.jouer("pouf", -8, 1.5 - gros[0] * 0.45)
				Effets.gerbe(bo.global_position, 8, Color("c9b4ff"), 0.6, 4.0, Vector3.UP, 180, 1.0, 0.6)
		)
	Sons.jouer("grogne", -4, 0.8)
	plan(
		func(t: float):
			var a := 0.95 - t * 0.30
			return [
				C + Vector3(sin(a) * (11.0 - t * 0.9), 5.2 - t * 0.95, cos(a) * (11.0 - t * 0.9) - 1.0),
				C + Vector3(0, 0.8 + t * 0.3, -3),
				56.0,
				0.05 * sin(t * 2.0)
			]
	)
	pli_joue(["recule"], "peur")
	await att(2.1)
	plan(
		func(t: float):
			return [
				dep + Vector3(-1.75 + 0.2 * t, 1.25 - 0.1 * t, 3.0 - 0.3 * t),
				(dep + Vector3(0, 0.75, 0)).lerp(C + Vector3(0, 1.0, -3), 0.42),
				52.0,
				0.03 * sin(t * 5.0)
			]
	)
	dit(1)
	await att(1.65)
	ui.bulles.fermer()
	# elles gonflent… et le Grand Cauchemar éclot
	Sons.jouer("eveil", 0, 0.5, 0.0)
	anime(func(x): gros[0] = lerpf(1.7, 1.15, x) + 0.12 * sin(x * 40.0), 0.6)
	plan(func(t: float): return [C + Vector3(-2.2, 0.5, 4.6 - 0.4 * t), C + Vector3(0, 1.7 + 0.8 * t, -3), 62.0, -0.07])
	await att(0.62)
	bo.visible = false
	b.visible = true
	b.global_position = C + Vector3(0, 0, -3)
	b._m.rotation.y = 0.0
	b._cap = 0.0
	b.visage.process_mode = Node.PROCESS_MODE_ALWAYS
	anime(
		func(x): b._m.scale = Vector3(2.0 - x, x, 2.0 - x) if x > 0.05 else Vector3.ONE * 0.05,
		0.75,
		Tween.TRANS_ELASTIC,
		Tween.EASE_OUT
	)
	Sons.jouer("pouf", 2, 0.45)
	cam.secouer(1.6)
	Effets.gerbe(C + Vector3(0, 2, -3), 60, Color("c9b4ff"), 1.4, 9.0, Vector3.UP, 180, 0.8, 1.2)
	Effets.gerbe(C + Vector3(0, 2, -3), 30, Color("fff6e2"), 1.6, 8.0, Vector3.UP, 180, 1.2, 1.6, "plume")
	await att(0.7)
	# le rugissement pousse Pli jusqu'à la herse
	Sons.jouer("rugit", 2, 0.9, 0.0)
	Sons.musique("musique_boss")
	if b.visage.bouche:
		b.visage.humeur = "effort"
	for k in 5:
		apres(
			0.16 * k,
			func():
				Effets.anneau(C + Vector3(0, 2.4, -1.5), 5.0 + 2.0 * k, Color("ff8fd0"), 0.55, false)
				cam.secouer(1.5)
		)
	anime(
		func(x):
			for n in ["BrasL", "BrasR"]:
				if b.parties.has(n):
					b.parties[n].rotation.x = -2.0 * sin(x * PI)
					if b.parties.has("Machoire"):
						b.parties.Machoire.rotation.x = 0.5 * sin(x * PI) + 0.06 * sin(x * 60.0),
		1.5,
		Tween.TRANS_LINEAR
	)
	plan(func(t: float): return [C + Vector3(1.4 - 0.4 * t, 1.0, 13.4), C + Vector3(-0.2, 2.1, -3), 54.0, 0.04 * sin(t * 6.0)])
	j.pli.cape.vent = Vector3(0, 0, 26)
	pli_joue(["vent"], "mal")
	anime(func(x): j.global_position = dep + Vector3(0, 0, 1.3 * x), 1.2, Tween.TRANS_QUAD, Tween.EASE_OUT)
	boucle(
		func(_d, _x):
			if nom == "boss" and j.pli.cape.vent.z > 1.0:
				Effets.gerbe(j.global_position, 2, Color("e7d6ff"), 0.22, 3.0, Vector3(0, 0.4, 1), 30, 0.5, 0.4)
	)
	await att(1.5)
	# Pli resserre son écharpe
	j.pli.cape.vent = Vector3(0, 0, 5)
	pli_joue(["non", "brave"], "effort")
	plan(
		func(t: float):
			return [j.global_position + Vector3(0.75, 0.42, -1.75 + 0.12 * t), j.global_position + Vector3(0, 0.76, 0), 42.0]
	)
	await att(0.35)
	d = dit(2)
	await att(d + 0.35)
	b.visible = true
	b._m.scale = Vector3.ONE
	H.position.y = hy
	j.global_position = dep + Vector3(0, 0.1, 1.0)
	cam.lacet = 0.0


# --- 6. L'île ouvre un œil
func _reveil() -> void:
	var L := mo.lentille.position
	var A := scene("Aurore")
	var u := j.global_position - A.global_position
	u.y = 0
	u = u.normalized()
	var feu: ShaderMaterial = mo.lentille.material_override
	var h0 := mo.heure
	var h1 := 0.74
	A.regarde = L
	anime(func(x): mo.heure = lerpf(h0 if h0 < 0.78 else 0.6, h1, x), 1.2)
	Sons.musique("musique_nuit")
	# la Braise quitte les pattes de Pli et monte dans la lampe
	var dep := j.global_position
	var hc := L - dep
	hc.y = 0
	j._cap = atan2(hc.x, hc.z)
	var ce := -hc.normalized()
	var br := prop("Braise", dep + Vector3(0, 0.7, 0), 0.34)
	Effets.halo(br, Color("ffb347"), 1.6, 0.8)
	pli_joue(["montre_objet", "montre_haut"], "joie")
	var c := rail(
		[dep + ce * -0.4 + Vector3(0, 0.7, 0), dep - ce * 0.5 + Vector3(0, 2.2, 0), L + ce * 1.4 + Vector3(0, 1.0, 0), L]
	)
	plan(
		func(t: float):
			var s := ce.cross(Vector3.UP)
			return [
				dep + ce * 1.1 + s * (1.9 - 0.2 * t) + Vector3(0, 0.45, 0),
				dep.lerp(L, 0.22 + 0.14 * t) + Vector3(0, 0.55, 0),
				62.0
			]
	)
	dit(0)
	await att(0.9)
	Sons.jouer("lettre", 0, 0.8, 0.0)
	anime(
		func(x):
			br.global_position = sur(c, x)
			br.rotation.y = x * 14.0
			br.scale = Vector3.ONE * (0.34 + 0.8 * x),
		1.5,
		Tween.TRANS_SINE
	)
	boucle(
		func(_d, _x):
			if is_instance_valid(br) and br.visible and fmod(_t, 0.06) < _d:
				Effets.gerbe(br.global_position, 2, Color("ffd86a"), 0.5, 1.0, Vector3.DOWN, 60, 1.0, 0.7, "petale")
	)
	await att(1.5)
	br.visible = false
	Sons.jouer("enigme", 1, 1.0, 0.0)
	cam.secouer(0.8)
	anime(func(x): feu.set_shader_parameter("feu", x), 0.7)
	for k in 3:
		apres(0.14 * k, func(): Effets.anneau(L, 6.0 + 5.0 * k, Color("ffe08a"), 0.9, false))
	Effets.gerbe(L, 70, Color("ffe08a"), 2.4, 11.0, Vector3.UP, 180, 0.6, 2.0, "petale")
	pli_joue(["joie_saute"], "joie")
	joue(A, ["joie", "ouvre"], "joie")
	av._allumer_faisceau()
	av._faisceau.visible = true
	# le faisceau balaie l'archipel, la vue vole avec lui jusqu'au village
	var d1 := 0.0
	var fa := rail(
		[L + Vector3(9, 2, 9), L + Vector3(-12, 6, 20), Vector3(50, 34, -40), Vector3(22, 17, -4), Vector3(6, 6.5, 14)]
	)
	plan(
		func(t: float):
			var w := u.rotated(Vector3.UP, 0.75 - 0.35 * t)
			return [A.global_position + w * (2.9 - 0.2 * t) + Vector3(0, 1.35, 0), A.tete() - Vector3(0, 0.25, 0), 46.0, 0.03 * t]
	)
	await att(0.25)
	d1 = dit(1)
	await att(d1 + 0.35)
	ui.bulles.fermer()
	plan(
		func(t: float):
			var x := smoothstep(0.0, 1.0, t / 3.4)
			return [sur(fa, x), L.lerp(Vector3(-7, 1.5, -12), smoothstep(0.10, 0.75, x)), 60.0, 0.08 * sin(x * PI)]
	)
	await att(3.2)
	# ça bouge ! Chacun sursaute à sa façon
	Sons.jouer("seisme", 1, 0.8, 0.0)
	var f := [1.0]
	sautille(
		pres(["Caisse", "Tonneau", "Banc", "Boite", "Lampe", "Panneau", "Etal"], Vector3(0, 0, 0), 30.0), func(): return f[0]
	)
	boucle(
		func(_d, _x):
			if nom == "reveil" and f[0] > 0.1:
				cam.secouer(0.7 * f[0])
	)
	for q in [
		["Toufik", ["dort"], "dort", ["sursaut"], "peur", -1],
		["Puce", ["joie_saute"], "joie", ["joie_saute"], "joie", 2],
		["Bernique", ["cache"], "peur", ["ouvre", "vacille"], "peur", 3],
		["Cachet", ["vacille"], "peur", ["joie_saute"], "joie", -1]
	]:
		var p := scene(q[0])
		joue(p, q[1], q[2])
		var a: float = p._cap
		p._lac = a
		var fr := Vector3(sin(a), 0, cos(a))
		var si := fr.cross(Vector3.UP)
		p.regarde = p.global_position + fr * 6.0
		var k: float = 1.35 if q[0] == "Bernique" else 1.0
		petales(p.global_position, 14, 2.5)
		plan(
			func(t: float):
				return [
					p.global_position + fr * (2.7 - 0.4 * t) * k + si * 0.9 + Vector3(0, 0.75, 0),
					p.tete() - Vector3(0, 0.15, 0),
					48.0,
					0.07 * sin(t * 7.0)
				]
		)
		await att(0.30)
		joue(p, q[3], q[4])
		dit(q[5]) if q[5] >= 0 else 0.0
		await att(1.15 if q[5] < 0 else 1.45)
	# tout à l'ouest, une paupière
	Sons.jouer("eveil", 3, 1.0, 0.0)
	var O := mo.oeil.global_position
	var x: ShaderMaterial = mo.oeil.material_override
	plan(func(t: float): return [O + Vector3(9.5 + 1.9 * t, 0.6 + 0.35 * t, 2.2 + 0.7 * t), O + Vector3(0, 0.1, 0), 50.0])
	av._oeil(0.0)
	var lu := OmniLight3D.new()
	lu.light_color = Color("ffe2b0")
	lu.light_energy = 3.2
	lu.omni_range = 26.0
	lu.omni_attenuation = 0.6
	av.add_child(lu)
	lu.global_position = O + Vector3(11, 5, 4)
	_restes.append(lu)
	for k in 6:
		apres(
			0.25 * k,
			func():
				Effets.gerbe(O + Vector3(2.0, 3.0, randf_range(-3, 3)), 10, Color("d9cfae"), 0.5, 2.0, Vector3.DOWN, 50, 4.0, 1.4)
		)
	anime(func(k): av._oeil(0.32 * k), 0.7)
	await att(0.75)
	anime(func(k): av._oeil(0.32 - 0.24 * k), 0.25)
	await att(0.3)
	anime(func(k): av._oeil(0.08 + 1.17 * k), 1.2, Tween.TRANS_BACK, Tween.EASE_OUT)
	f[0] = 0.3
	await att(0.8)
	anime(func(k): x.set_shader_parameter("regard", Vector2(0.8 * sin(k * TAU), 0.15 * sin(k * TAU * 2.0))), 1.8)
	await att(1.0)
	anime(func(k): av._oeil(lerpf(1.25, 1.0, k) - 0.85 * sin(k * PI)), 0.35)
	Sons.jouer("matelas", -4, 0.6)
	await att(0.85)
	# elle lève la tête, s'ébroue, et se tourne vers le large : c'est là qu'elle va
	var T := mo.tete
	var ici := T.to_local(sol(Vector3(-119, 24, -15), 10.0))  # la place de Pli sur son front
	Sons.jouer("seisme", -3, 0.6, 0.0)
	T.vite = 1.9
	T.pose = 1.0
	x.set_shader_parameter("regard", Vector2(0.35, 0.10))
	for k in 9:
		apres(
			0.16 * k,
			func():
				var p := T.to_global(T.place(Vector3(randf_range(-9, 9), randf_range(4, 10), randf_range(-8, 16))))
				Effets.gerbe(p, 12, Color(["a5d65a", "d9cfae", "79ba4d"][k % 3]), 0.7, 3.5, Vector3.DOWN, 70, 5.0, 1.6, "petale")
		)
	plan(
		func(t: float):
			return [T.position + Vector3(-13.0 - 1.6 * t, 5.0 + 0.5 * t, 52.0 - 1.6 * t), T.position + Vector3(-7.0 - 1.0 * t, 4.6, 3.0), 50.0, -0.02]
	)
	await att(2.0)
	x.set_shader_parameter("regard", Vector2(-0.10, 0.12))
	await att(1.3)
	# l'île se met en route ; Pli est à la proue, cape au vent
	Sons.musique("musique")
	Sons.jouer("seisme", -2, 0.7, 0.0)
	anime(func(k): mo.derive = 26.0 * k, 1.5)
	f[0] = 0.15
	var pr := T.to_global(T.place(ici))
	var proue := [true]
	boucle(
		func(_d, _x):
			if nom == "reveil" and proue[0]:
				j.global_position = T.to_global(T.place(ici))
	)
	j.global_position = pr
	j._cap = TeteIle.LARGE
	j.pli.cape.replacer()
	j.pli.cape.vent = Vector3(24, 2, 0)
	pli_joue(["brave", "joie"], "joie")
	pluie(mo.mailles.Lettre, pr + Vector3(-8, 9, 0), Vector3(16, 5, 14), 46, 5.0, 1.3)
	plan(
		func(t: float):
			return [pr + Vector3(-3.1 - 0.15 * t, 0.35 + 0.10 * t, 2.0 - 0.5 * t), pr + Vector3(0, 0.95, 0), 52.0, -0.04]
	)
	await att(0.4)
	dit(4)
	await att(2.3)
	pluie(mo.mailles.Lettre, pr + Vector3(40, 26, 10), Vector3(70, 12, 50), 120, 8.0, 2.2)
	pli_joue(["salue", "ouvre"], "joie")
	plan(
		func(t: float):
			var k := smoothstep(0.0, 9.0, t)
			return [
				pr + Vector3(-7.0 - 74.0 * k, 2.2 + 44.0 * k, 5.5 + 64.0 * k),
				pr.lerp(Vector3(-14, 2, -14), smoothstep(0.1, 0.9, k)) + Vector3(0, 0.8, 0),
				lerpf(50.0, 58.0, k)
			]
	)
	await att(0.9)
	var d := dit(5, false)
	await att(d + 0.25)
	d = dit(6, false)
	await att(d + 1.3)
	# la vue de jeu reprend le long du balcon, jamais dans la lanterne
	ui.voiler(1.0)
	await att(0.45)
	proue[0] = false
	av._oeil(1.0)
	mo.derive = 9.0
	feu.set_shader_parameter("feu", 1.0)
	av._allumer_faisceau()
	mo.heure = h1
	j.global_position = dep
	j._cap = atan2(-u.x, -u.z)
	j.pli.cape.vent = Vector3.ZERO
	j.pli.cape.replacer()
	cam.lacet = atan2(ce.z, -ce.x)
	cam._fx = 0.0
	ui.voiler(0.0)
	f[0] = 0.0
