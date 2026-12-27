class_name Orgues extends Temple
## L'intérieur des Grandes Orgues : souffler, parer, piquer, puis lever l'Insomnie de sa note
var hiboux: Array[Hibou] = []
var roues: Array = []
var tamb: Array = []
var _jets: Array = []
var vents_boss := false


func _init() -> void:
	origine = Vector3(0, 900, 0)
	fichier = "temple2"


func _construire() -> void:
	_pret = true
	_sols()
	_piece("Salle2", Vector3.ZERO)
	_piece("Tuyaux", Vector3.ZERO, false)
	var s := SphereMesh.new()
	s.radius = 150.0
	s.height = 300.0
	_voute = Fabrique.poser(self, s, Fabrique.nuance("reve", {"ton": 1.0}), Vector3(0, 0, -62))
	for i in plan.roues.size():
		var m := _piece("Roue", v(plan.roues[i]))
		var x := MeshInstance3D.new()
		x.mesh = monde.mailles.RouePales
		x.material_override = monde.mat_decor
		x.position = Vector3(0, 1.95, 0.42)
		m.add_child(x)
		var r := {"n": m, "p": x, "elan": 0.0, "reste": 0.0, "fige": false, "h": Effets.halo(x, Color("ffd86a"), 1.7, 0.0)}
		roues.append(r)
		m.add_to_group("souffle")
		m.set_meta("souffle", func(_u: Vector3, f: float): _tourner_roue(r, f))
	for i in plan.hiboux.size():
		var h := Hibou.new()
		add_child(h)
		h.position = v(plan.hiboux[i])
		h.preparer(monde, joueur, i * 0.95)
		h.change.connect(_hiboux)
		hiboux.append(h)
	for a in plan.herses:
		herses.append(_piece("HerseO", v(a)))
	for a in plan.tambours:
		var m := _piece("Tambour", v(a))
		var q := {"n": m, "ok": false, "h": Effets.halo(m, Color("8fe3ff"), 3.2, 0.4)}
		tamb.append(q)
		m.add_to_group("choc")
		m.set_meta("choc", func(): _frapper(q))
	for a in plan.events:
		var c := Colonne.new(monde.bruit, a[3], a[4] + 0.5, Colonne.SONGE, 0.8, true, Color("cfe9ff"))
		add_child(c)
		c.position = v(a)
	for a in plan.bouches:
		var c := Colonne.new(monde.bruit, 1.7, 11.2, Colonne.SONGE, 1.0, true, Color("cfe9ff"))
		add_child(c)
		c.position = v(a)
		c.visible = false
		_jets.append(c)
	var ar := v(plan.arene)
	var corps := StaticBody3D.new()
	corps.collision_layer = 1
	add_child(corps)
	Fabrique.loger(corps, Fabrique.cylindre(15.4, 1.0), ar + Vector3(0, -0.52, 0))
	var paroi := BoxShape3D.new()
	paroi.size = Vector3(2.6, 18, 0.5)
	for i in 40:
		var an := (i + 0.5) / 40.0 * TAU
		if absf(wrapf(an - PI / 2, -PI, PI)) < 0.17:
			continue
		Fabrique.loger(corps, paroi, ar + Vector3(cos(an) * 15.2, 8, sin(an) * 15.2)).rotation.y = -an + PI / 2


func _creer_boss() -> Boss:
	var b := Insomnie.new()
	add_child(b)
	b.position = v(plan.arene) + Vector3(0, 0, -4)
	b.preparer(persos.find_child("Insomnie", true, false), joueur)
	b.vents.connect(_vents)
	b.protege.connect(
		func(): get_parent().ui.dire_banniere("Ses feuilles la protègent", "F pour les souffler, puis frappe !", "sceau_or")
	)
	return b


func _installer(n: int) -> void:
	_ouvrir_scene()
	for a in plan.events:
		joueur.courants.append([g(a), a[3], a[4], false])
	for r in roues:
		r.fige = n >= 1 or visite
		r.elan = 3.0 if r.fige else 0.0
		r.reste = 0.0
	for h in hiboux:
		h.dormir(n >= 2 or visite)
		if h not in joueur.ennemis:
			joueur.ennemis.append(h)
	for q in tamb:
		q.ok = n >= 3 or visite
		q.n.remove_meta("fait") if q.n.has_meta("fait") else null
		(q.h.material_override as ShaderMaterial).set_shader_parameter("force", 0.0 if q.ok else 0.4)
	for i in herses.size():
		herses[i].position.y = v(plan.herses[i]).y - (5.2 if visite or n > i else 0.0)
	_vider()
	_vents(false)
	for a in plan.ennemis:
		if a[4] >= n and not visite:
			_ennemi(a[3], g(a))
	_poser_pli(n)


func _ennemi(t: String, p: Vector3) -> Ennemi:
	var e: Ennemi = get_parent().naitre(t, p, "", true)
	_ennemis.append(e)
	return e


func _renforts() -> void:
	for k in 2:
		var a := PI * k + randf()
		var e := _ennemi("grognon", g(plan.arene) + Vector3(cos(a) * 9.0, 0.2, sin(a) * 9.0))
		e.reveiller()
		Effets.gerbe(e.global_position + Vector3(0, 0.6, 0), 16, Color("ffb070"), 0.6, 3.0, Vector3.UP, 180, 0.2, 0.7)


func _lumiere() -> void:
	super()
	var e := monde.env
	monde.soleil.rotation_degrees = Vector3(-50, -24, 0)
	monde.soleil.light_color = Color("ffd9a8")
	e.ambient_light_color = Color("c9a4e6")
	e.ambient_light_energy = 0.78
	e.fog_light_color = Color("d9607a")


func sortir() -> void:
	super()
	for h in hiboux:
		joueur.ennemis.erase(h)
	for t: Tir in joueur.tirs.duplicate():
		t.finir(false)


func _tourner_roue(r: Dictionary, f: float) -> void:
	if etape != 0 or r.fige or f < 0.55:
		r.elan = maxf(r.elan, 5.0)
		return
	if r.reste <= 0.0:
		Sons.jouer("cristal", -3, 0.8 + 0.15 * roues.filter(func(q): return q.reste > 0.0).size(), 0.0)
		Effets.anneau(r.p.global_position, 1.8, Color("ffe27a"), 0.4, false)
	r.elan = 13.0
	r.reste = 15.0
	if roues.all(func(q): return q.reste > 0.0):
		for q in roues:
			q.fige = true
	if r.fige:
		_passer(1)
		Sons.jouer("enigme", -3, 1.0, 0.0)
		_ouvrir(0)


func _hiboux() -> void:
	if etape == 1 and hiboux.all(func(h): return h.endormi):
		_passer(2)
		Sons.jouer("enigme", -3, 1.0, 0.0)
		_ouvrir(1)


func _frapper(q: Dictionary) -> void:
	q.n.scale = Vector3(1.18, 0.7, 1.18)
	var t := create_tween()
	t.tween_property(q.n, "scale", Vector3.ONE, 0.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	Sons.jouer("tambour", 0, 0.85 + 0.12 * tamb.filter(func(x): return x.ok).size(), 0.0)
	Effets.anneau(q.n.global_position + Vector3(0, 1.0, 0), 4.0, Color("8fe3ff"), 0.6)
	if etape != 2 or q.ok:
		return
	q.ok = true
	q.n.set_meta("fait", 1)
	(q.h.material_override as ShaderMaterial).set_shader_parameter("force", 0.0)
	if tamb.all(func(x): return x.ok):
		_passer(3)
		Sons.jouer("enigme", -3, 1.0, 0.0)
		_ouvrir(2)


func _vents(b: bool) -> void:
	## au troisième mouvement, l'orgue souffle par ses quatre bouches et porte Pli jusqu'à elle
	vents_boss = b
	for c in _jets:
		c.visible = b
	joueur.courants = joueur.courants.filter(func(c): return c[1] != 1.71)
	if b:
		Sons.jouer("bourrasque", -2, 0.7)
		for a in plan.bouches:
			joueur.courants.append([g(a), 1.71, 10.5, false])


func _process(d: float) -> void:
	if not actif:
		return
	_t += d
	var p := joueur.global_position - origine
	for r in roues:
		if not r.fige and r.reste > 0.0:
			r.reste -= d
			if r.reste <= 0.0:
				Sons.jouer("vide", -6, 0.8)
		var but: float = 4.0 if r.fige else (3.0 + r.reste * 0.6 if r.reste > 0.0 else 0.0)
		r.elan = lerpf(r.elan, but, 1.0 - exp(-1.6 * d))
		r.p.rotation.z += r.elan * d
		(r.h.material_override as ShaderMaterial).set_shader_parameter(
			"force", 0.55 if r.fige else (0.55 if r.reste > 4.0 else (0.35 + 0.25 * sin(_t * 16.0) if r.reste > 0.0 else 0.0))
		)
	if etape == 3 and boss and not boss.mort:
		if not boss.actif and p.z < -111.0:
			if not _vu:
				_vu = true
				boss_vu.emit()
		elif boss.actif and p.z > -107.5:
			joueur.global_position = g(plan.arene) + Vector3(0, 0.3, 11.0)
			joueur.cam._pos = joueur.global_position
	if braise:
		braise.rotation.y = _t * 1.5
		braise.position.y = v(plan.arene).y + 1.6 + 0.15 * sin(_t * 2.0)
		if joueur.global_position.distance_to(braise.global_position) < 1.7:
			braise.queue_free()
			braise = null
			braise_prise.emit()


func _victoire() -> void:
	_vents(false)
	super()


func faire_braise() -> void:
	braise = _piece("NoteLa", v(plan.arene) + Vector3(0, 1.6, 0), false)
	var m := Palette.perso(Color("ffc53d")).duplicate()
	m.set_shader_parameter("eclat", Color("fff0a0"))
	m.set_shader_parameter("flash", 0.45)
	braise.material_override = m
	braise.scale = Vector3.ONE * 1.6
	Effets.halo(braise, Color("ffd86a"), 2.6, 0.8)
	Sons.jouer("enigme", -2, 1.2, 0.0)
