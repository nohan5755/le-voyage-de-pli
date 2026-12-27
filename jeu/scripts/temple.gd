class_name Temple extends Node3D
## L'intérieur de l'île : cristaux, souffle, dalles, puis le Grand Cauchemar
signal etape_atteinte(n: int)
signal braise_prise
signal boss_vu
const ORIGINE := Vector3(0, 500, 0)
# visite : l'histoire est passée, tout est ouvert, il ne reste que les timbres
var origine := ORIGINE
var fichier := "temple"
var visite := false
var plan: Dictionary
var monde: Monde
var joueur: Joueur
var persos: Node3D
var etape := 0
var boss: Boss
var cristaux: Array[Cristal] = []
var dalles: Array = []
var herses: Array[Node3D] = []
var braise: Node3D
var actif := false
var _t := 0.0
var _anneaux: Array = []
var _ennemis: Array = []
var _pret := false
var _voute: MeshInstance3D


func preparer(m: Monde, j: Joueur, p: Node3D) -> void:
	monde = m
	joueur = j
	persos = p
	plan = JSON.parse_string(FileAccess.get_file_as_string("res://modeles/%s.json" % fichier))
	position = origine
	visible = false


func v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


func g(a: Array) -> Vector3:
	return origine + v(a)


func _piece(n: String, p: Vector3, col := true) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = monde.mailles[n]
	m.material_override = monde.mat_decor
	m.position = p
	add_child(m)
	if col:
		Fabrique.corps(m, m.mesh.create_trimesh_shape(), 1)
	return m


func _sols() -> void:
	## un sol plein sous chaque dallage : ni les joints ni les seuils n'avalent plus les pattes
	var c := StaticBody3D.new()
	c.collision_layer = 1
	add_child(c)
	for a in plan.sols:
		var h: Shape3D
		if a[5] > 0:
			h = Fabrique.cylindre(a[3] * 0.93, 0.6)
		else:
			var b := BoxShape3D.new()
			b.size = Vector3(a[3] * 2.0, 0.6, a[4] * 2.0)
			h = b
		Fabrique.loger(c, h, Vector3(a[0], a[1] - 0.295, a[2]))


func _construire() -> void:
	## bâti seulement à la première visite
	_pret = true
	_sols()
	_piece("Salle", Vector3.ZERO)
	_piece("Cotes", Vector3.ZERO, false)
	var s := SphereMesh.new()
	s.radius = 150.0
	s.height = 300.0
	_voute = Fabrique.poser(self, s, Fabrique.nuance("reve"), Vector3(0, 0, -62))
	for a in plan.cristaux:
		var c := Cristal.new()
		add_child(c)
		c.position = v(a)
		c.preparer(monde)
		c.change.connect(_cristaux)
		cristaux.append(c)
	for i in plan.herses.size():
		var h := _piece("Herse", v(plan.herses[i]))
		herses.append(h)
	for a in plan.dalles:
		var m := _piece("Dalle", v(a))
		dalles.append({"n": m, "ok": false})
	for a in plan.anneaux:
		var m := _piece("Anneau", v(a), false)
		Effets.halo(m, Color("ffcf5a"), 1.3, 0.35)
		_anneaux.append(m)
	for a in plan.events:
		var c := Colonne.new(monde.bruit, 2.0, 12.0, Colonne.SONGE, 0.9, true, Color("ffd46a"))
		add_child(c)
		c.position = v(a)
	# paroi invisible autour de l'arène, ouverte côté couloir
	var ar := v(plan.arene)
	var corps := StaticBody3D.new()
	corps.collision_layer = 1
	add_child(corps)
	Fabrique.loger(corps, Fabrique.cylindre(15.4, 1.0), ar + Vector3(0, -0.52, 0))  # sol plein : les joints du dallage n'avalent plus les pattes
	var paroi := BoxShape3D.new()
	paroi.size = Vector3(2.6, 14, 0.5)
	for i in 40:
		var an := (i + 0.5) / 40.0 * TAU
		if absf(wrapf(an - PI / 2, -PI, PI)) < 0.17:
			continue
		Fabrique.loger(corps, paroi, ar + Vector3(cos(an) * 15.2, 6, sin(an) * 15.2)).rotation.y = -an + PI / 2


func entrer(n: int, libre := false) -> void:
	if not _pret:
		_construire()
	visite = libre
	etape = 9 if libre else n
	_installer(n)
	if not visite:
		_placer_boss()


func _placer_boss() -> void:
	if not boss:
		boss = _creer_boss()
		boss.renforts = _renforts
		boss.vaincu.connect(_victoire)
		boss.process_mode = Node.PROCESS_MODE_DISABLED


func _creer_boss() -> Boss:
	var b := Boss.new()
	add_child(b)
	b.position = v(plan.arene) + Vector3(0, 0, -3)
	b.preparer(persos.find_child("Cauchemar", true, false), joueur)
	return b


func _ouvrir_scene() -> void:
	actif = true
	visible = true
	monde.cacher(true)
	joueur.fond = origine.y - 16.0
	joueur.respire = monde.souffle
	joueur.courants = []


func _poser_pli(n: int) -> void:
	joueur.global_position = g(plan.etapes[n]) + Vector3(0, 0.2, 0)
	joueur.velocity = Vector3.ZERO
	joueur.depart = joueur.global_position
	joueur._sur = joueur.global_position
	joueur._cap = PI
	joueur.cam.lacet = 0.0
	joueur.cam.tangage = -0.2
	joueur.cam._pos = joueur.global_position
	joueur.pli.cape.replacer()
	_lumiere()


func _installer(n: int) -> void:
	_ouvrir_scene()
	for i in plan.events.size():
		joueur.courants.append([g(plan.events[i]), 2.2, 9.6 if i == 0 else 11.5, false])
	for a in _anneaux:
		if a not in joueur.anneaux:
			joueur.anneaux.append(a)
	for c in cristaux:
		c.fige = n >= 1 or visite
		c.allume = c.fige
		if c not in joueur.ennemis:
			joueur.ennemis.append(c)
	for d in dalles:
		d.ok = n >= 3 or visite
		d.n.position.y = v(plan.dalles[dalles.find(d)]).y - (0.2 if d.ok else 0.0)
	for i in herses.size():
		herses[i].position.y = (
			v(plan.herses[i]).y - (5.2 if i == 2 or visite or (i == 0 and n >= 1) or (i == 1 and n >= 3) else 0.0)
		)
	_vider()
	for a in plan.ennemis:
		if (a[1] < 2.0 and n >= 1) or n >= 3 or visite:
			continue
		_ennemi(a[3], g(a))
	_poser_pli(n)


func _vider() -> void:
	for e in _ennemis:
		if is_instance_valid(e):
			joueur.ennemis.erase(e)
			e.queue_free()
	_ennemis = []


func _ennemi(t: String, p: Vector3) -> Ennemi:
	var e := Ennemi.new()
	e.vaincu.connect(get_parent()._chasse)
	get_parent().add_child(e)
	e.global_position = p
	e.preparer(Fabrique.cauchemar(persos, t), joueur, t)
	joueur.ennemis.append(e)
	_ennemis.append(e)
	return e


func _renforts() -> void:
	for k in 2:
		var a := randf() * TAU
		var e := _ennemi(
			"grognon" if boss.manche == 2 else ["grognon", "chauve"][k], g(plan.arene) + Vector3(cos(a) * 9.0, 0.2, sin(a) * 9.0)
		)
		e.reveiller()
		Effets.gerbe(e.global_position + Vector3(0, 0.6, 0), 16, Color("c9b4ff"), 0.6, 3.0, Vector3.UP, 180, 0.2, 0.7)


func assombrir() -> void:
	## la veillée : le jour du rêve baisse, le feu prend le relais
	var e := monde.env
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property(monde.soleil, "light_energy", 0.26, 3.0)
	t.tween_property(monde.soleil, "light_color", Color("9aa0ff"), 3.0)
	t.tween_property(e, "ambient_light_color", Color("5a55b0"), 3.0)
	t.tween_property(e, "ambient_light_energy", 0.62, 3.0)
	t.tween_property(e, "fog_light_color", Color("2c2a66"), 3.0)
	t.tween_property(_voute.material_override, "shader_parameter/soir", 1.0, 3.0).from(0.0)


func _lumiere() -> void:
	(_voute.material_override as ShaderMaterial).set_shader_parameter("soir", 0.0)
	var e := monde.env
	monde.soleil.rotation_degrees = Vector3(-52, 28, 0)
	monde.soleil.light_color = Color("ffe6bd")
	monde.soleil.light_energy = 0.86
	e.ambient_light_color = Color("e2b6dc")
	e.ambient_light_energy = 0.80
	e.fog_light_color = Color("f7a884")
	e.fog_depth_begin = 40.0
	e.fog_depth_end = 260.0
	RenderingServer.global_shader_parameter_set("nuit", 0.0)


func sortir() -> void:
	actif = false
	visible = false
	monde.cacher(false)
	monde.env.fog_depth_begin = 45.0
	monde.env.fog_depth_end = 900.0
	joueur.fond = -17.0
	joueur.courants = []
	for a in _anneaux:
		joueur.anneaux.erase(a)
	for c in cristaux:
		joueur.ennemis.erase(c)
	_vider()
	if boss:
		joueur.ennemis.erase(boss)


func _ouvrir(i: int) -> void:
	Sons.jouer("pierre", -2)
	joueur.cam.secouer(0.5)
	var t := create_tween()
	t.tween_property(herses[i], "position:y", v(plan.herses[i]).y - 5.2, 1.6).set_trans(Tween.TRANS_CUBIC)


func _cristaux() -> void:
	if etape == 0 and cristaux.all(func(c): return c.allume):
		for c in cristaux:
			c.fige = true
	if etape == 0 and cristaux[0].fige:
		_passer(1)
		Sons.jouer("enigme", -3, 1.0, 0.0)
		_ouvrir(0)


func _passer(n: int) -> void:
	etape = n
	joueur.soigner()
	joueur.depart = g(plan.etapes[n]) + Vector3(0, 0.2, 0)
	etape_atteinte.emit(n)


func _process(d: float) -> void:
	if not actif:
		return
	_t += d
	var p := joueur.global_position - origine
	for a in _anneaux:
		a.rotation.y = _t * 0.8
	if etape == 1 and joueur.is_on_floor() and p.y > 3.6 and p.z < -79.0:
		_passer(2)
	if etape == 2 and joueur.etat == "ecrase":
		for x in dalles:
			var w: Vector3 = p - x.n.position
			if x.ok or absf(w.y) > 1.0 or Vector2(w.x, w.z).length() > 1.6:
				continue
			x.ok = true
			create_tween().tween_property(x.n, "position:y", x.n.position.y - 0.2, 0.15)
			Sons.jouer("cristal", -3, 0.6 + 0.2 * dalles.filter(func(q): return q.ok).size(), 0.0)
			Effets.anneau(x.n.global_position + Vector3(0, 0.4, 0), 2.6, Color("7fe8e0"), 0.6)
		if dalles.all(func(q): return q.ok):
			_passer(3)
			Sons.jouer("enigme", -3, 1.0, 0.0)
			_ouvrir(1)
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
		braise.position.y = v(plan.arene).y + 1.5 + 0.15 * sin(_t * 2.0)
		if joueur.global_position.distance_to(braise.global_position) < 1.5:
			braise.queue_free()
			braise = null
			braise_prise.emit()


var _vu := false


func lancer_boss() -> void:
	## appelé quand la cinématique du Grand Cauchemar est finie
	boss.process_mode = Node.PROCESS_MODE_INHERIT
	boss.visible = true
	boss.reveiller()
	joueur.ennemis.append(boss)
	herses[2].position.y = v(plan.herses[2]).y
	etape_atteinte.emit(4)
	_vu = false


func _victoire() -> void:
	for e in _ennemis:
		if is_instance_valid(e) and not e.mort:
			e.recevoir(9, Vector3.UP)
	await get_tree().create_timer(1.4).timeout
	faire_braise()


func faire_braise() -> void:
	braise = _piece("Braise", v(plan.arene) + Vector3(0, 1.5, 0), false)
	var m := Palette.perso(Color("ff9a3d")).duplicate()
	m.set_shader_parameter("eclat", Color("fff0a0"))
	m.set_shader_parameter("flash", 0.45)
	braise.material_override = m
	braise.scale = Vector3.ONE * 1.3
	Effets.halo(braise, Color("ffb347"), 2.6, 0.8)
	Sons.jouer("enigme", -2, 1.2, 0.0)
