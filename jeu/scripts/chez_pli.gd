class_name ChezPli extends Loisir
## La maison de Pli : une seule pièce, posée à part comme une maison de poupée. Le mur qui passe devant la caméra s'efface
const ORIGINE := Vector3(0, 300, 0)
const LX := 3.7
const LZ := 3.0
const LIT := Vector3(2.62, 0.62, -1.55)
const FEU := Vector3(-3.55, 0.14, 0.0)
const ARMOIRE := Vector3(2.55, 0.0, 1.95)
const FAUTEUIL := Vector3(-1.75, 0.0, 0.95)
const PANIER := Vector3(-2.55, 0.0, -1.75)
## les souvenirs arrivent tout seuls : [clé, pièce, taille en mètres, place, cap, mur, son histoire]
const SOUVENIRS := [
	["lettre", "CadreLettre", 0.42, Vector3(-2.65, 2.13, -2.93), 0.0, "N", "La première lettre rattrapée"],
	["moulin", "Moulin", 0.44, Vector3(-2.0, 1.90, -2.82), -90.0, "N", "Le moulin de Zéphyrine"],
	["lunettes", "LongueVue", 0.34, Vector3(-1.42, 1.96, -2.80), 60.0, "N", "La vieille longue-vue d'Oscar"],
	["phare", "Phare", 0.50, Vector3(-0.85, 1.90, -2.82), 0.0, "N", "Le Phare, rallumé"],
	["coquillages", "Coquillage", 0.24, Vector3(-0.30, 1.92, -2.80), 30.0, "N", "Un coquillage du lagon, pour Toufik"],
	["tambour", "Tambour", 0.30, Vector3(-2.65, 1.32, -2.81), 0.0, "N", "Un tambour de la course de Ficelle"],
	["citrouille", "Citrouille0", 0.30, Vector3(-2.05, 1.32, -2.81), 20.0, "N", "La citrouille de Marron, entière"],
	["ballon", "Ballon", 0.42, Vector3(-1.42, 1.32, -2.81), 0.0, "N", "Le tour de Flanelle, vu du ciel"],
	["chapeau", "Nid", 0.30, Vector3(-0.85, 1.32, -2.81), 0.0, "N", "Le nid où dormait un chapeau"],
	["orgues", "OrgueKiosque", 0.36, Vector3(-0.28, 1.32, -2.82), 90.0, "N", "La dernière note des Grandes Orgues"],
	["berceuse", "Melodie", 0.30, Vector3(-3.46, 1.58, -0.80), 90.0, "O", "La berceuse de Lichen"],
	["pelote", "Pelote", 0.24, Vector3(-3.46, 1.57, -0.28), 0.0, "O", "Un reste de l'écharpe de Tricotin"],
	["sommeil", "Reveil", 0.26, Vector3(-3.46, 1.57, 0.28), 90.0, "O", "Flanelle dort. Il ne sonne plus"],
	["fete", "Lampion", 0.34, Vector3(-3.46, 1.57, 0.80), 0.0, "O", "Un lampion de la fête des deux îles"],
	["dessin", "DessinPuce", 0.62, Vector3(2.62, 1.86, -2.94), 0.0, "N", "Un dessin de Puce, cache-cache champion"],
	["bocal", "Bocal", 0.27, Vector3(3.55, 1.13, 0.95), -90.0, "E", "Toute la pêche du lagon, en miniature"]
]
var dedans := false
var _n: Node3D
var _murs := {}
var _solides: Array[RID] = []
var _objets := {}
var _cartes: Array = []
var _nom: Label3D
var _lampes: Array = []
var _vitres: StandardMaterial3D
var _fond: StandardMaterial3D
var _t := 0.0
var _lum := 0.0
var _recul := 4.6
var _exclus: Array[RID] = []


func porte() -> Vector3:
	var v: Array = av.monde.plan.MaisonPli[0]
	return Vector3(v[0], v[1], v[2]) + _vers() * 3.0


func _vers() -> Vector3:
	return Basis(Vector3.UP, deg_to_rad(av.monde.plan.MaisonPli[0][3])) * Vector3.RIGHT


func g(p: Vector3) -> Vector3:
	return ORIGINE + p


# --- la pièce, bâtie à la première visite
func _construire() -> void:
	_n = Node3D.new()
	av.add_child(_n)
	_n.position = ORIGINE
	for k in ["N", "S", "E", "O"]:
		_murs[k] = _piece("ChezMur" + k, Vector3.ZERO)
		_murs[k].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_murs["T"] = _piece("ChezToit", Vector3.ZERO, 0.0, false)
	_murs["T"].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_piece("ChezSol", Vector3.ZERO, 0.0, false)
	_piece("ChezTapis", Vector3.ZERO, 0.0, false)
	_piece("ChezLit", Vector3.ZERO)
	_piece("ChezBureau", Vector3.ZERO)
	_piece("ChezArmoire", Vector3.ZERO).reparent(_murs.S)
	_piece("ChezFauteuil", FAUTEUIL, 90.0)
	_piece("ChezPanier", PANIER)
	var v := _piece("ChezVitres", Vector3.ZERO, 0.0, false)
	_vitres = StandardMaterial3D.new()
	_vitres.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_vitres.vertex_color_use_as_albedo = true
	_vitres.disable_fog = true
	v.material_override = _vitres
	v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# autour, une pénombre prune : la chambre est la seule chose qu'on regarde
	var voute := SphereMesh.new()
	voute.radius = 60.0
	voute.height = 120.0
	voute.flip_faces = true
	_fond = StandardMaterial3D.new()
	_fond.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_fond.disable_fog = true
	Fabrique.poser(_n, voute, _fond)
	# un sol plein et quatre parois hautes, que la caméra traverse
	var c := StaticBody3D.new()
	c.collision_layer = 1
	_n.add_child(c)
	_boite(c, Vector3(LX * 2 + 1, 0.6, LZ * 2 + 1), Vector3(0, -0.3, 0))
	var m := StaticBody3D.new()
	m.collision_layer = 1
	_n.add_child(m)
	for s: float in [-1.0, 1.0]:
		_boite(m, Vector3(0.6, 12, LZ * 2 + 1), Vector3(s * (LX + 0.26), 6, 0))
		_boite(m, Vector3(LX * 2 + 1, 12, 0.6), Vector3(0, 6, s * (LZ + 0.26)))
	_boite(m, Vector3(0.95, 3.0, 2.0), Vector3(-LX + 0.42, 1.5, 0))  # le foyer : on ne marche pas dans le feu
	_exclus.append(m.get_rid())
	_exclus.append_array(_solides)
	var f := Vie.new(av.monde)
	f.set_process(false)
	_murs.O.add_child(f)
	f.feu(FEU)
	f.scale = Vector3.ONE
	# le feu, la lampe du bureau, la lanterne du plafond : [lumière, force le jour, force la nuit, tremblement]
	for q in [
		[FEU + Vector3(0.75, 0.55, 0), "ff9a45", 6.0, 0.9, 2.6, 0.12],
		[Vector3(3.05, 1.30, 1.55), "ffc777", 4.0, 0.25, 1.5, 0.02],
		[Vector3(0, 2.9, -0.2), "ffc27a", 7.0, 0.35, 1.7, 0.03]
	]:
		var l := OmniLight3D.new()
		l.position = q[0]
		l.light_color = Color(q[1])
		l.omni_range = q[2]
		l.omni_attenuation = 1.2
		l.light_specular = 0.0
		_n.add_child(l)
		_lampes.append([l, q[3], q[4], q[5]])
	_nom = Fabrique.etiquette(_n, 44, 14, 0.0042)
	_nom.visibility_range_begin = 0.0
	_nom.no_depth_test = true


func _boite(c: Node3D, t: Vector3, p: Vector3) -> void:
	var b := BoxShape3D.new()
	b.size = t
	Fabrique.loger(c, b, p)


func _piece(n: String, p: Vector3, cap := 0.0, dur := true) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = av.monde.mailles[n]
	m.material_override = av.monde.mat_decor
	m.lod_bias = 6.0
	m.position = p
	m.rotation.y = deg_to_rad(cap)
	_n.add_child(m)
	if dur:
		_solides.append(Fabrique.corps(m, av.monde.dure(n), 1).get_rid())
	return m


# --- les souvenirs
func a(k: String) -> bool:
	## l'aventure a-t-elle déjà rapporté celui-ci ?
	var m := av.mission
	match k:
		"lettre":
			return m > 1
		"moulin":
			return m > 2
		"phare":
			return m > 5
		"tambour":
			return m > 9
		"orgues":
			return m > 10
		"pelote":
			return m > 8
		"sommeil":
			return m > 11
		"lunettes", "coquillages", "chapeau", "berceuse":
			return av.livr[k] == 2
		"bocal":
			return av.faits.get("prises", []).size() >= Peche.PRISES.size()
	return av.faits.has({"dessin": "cache_gagne", "ballon": "ballon_fait"}.get(k, k))


func _ranger() -> void:
	for s in SOUVENIRS:
		if _objets.has(s[0]) or not a(s[0]):
			continue
		var m := _piece(s[1], s[3], s[4], false)
		var b := m.get_aabb()
		var e: float = s[2] / maxf(b.size.x, maxf(b.size.y, b.size.z))
		m.scale = Vector3.ONE * e
		if s[0] not in ["lettre", "dessin"]:
			m.position.y -= b.position.y * e
			var c := b.get_center() * e
			m.position -= Basis(Vector3.UP, m.rotation.y) * Vector3(c.x, 0, c.z)
		if s[1] == "Moulin":
			var x := MeshInstance3D.new()
			x.mesh = av.monde.mailles.Ailes
			x.material_override = av.monde.mat_decor
			x.position = Vector3(2.15, 5.05, 0)
			m.add_child(x)
		m.reparent(_murs[s[5]])
		_objets[s[0]] = {"n": m, "nom": s[6], "p": s[3]}
	# les petits mots reçus, épinglés au-dessus du bureau
	for c in _cartes:
		c.queue_free()
	_cartes = []
	var M: Array = av.faits.get("mots", [])
	for i in mini(M.size(), 16):
		var c := _piece(
			"CarteMot%d" % (i % 4), Vector3(LX - 0.06, 1.86 - 0.36 * (i / 8), -2.32 + 0.222 * (i % 8) + 0.02 * (i % 3)), -90.0, false
		)
		c.rotation.x = 0.0
		c.rotate_object_local(Vector3.BACK, 0.09 * sin(i * 2.3))
		c.scale = Vector3.ONE * 0.92
		c.reparent(_murs.E)
		_cartes.append(c)


# --- entrer, sortir
func invite() -> String:
	if not dedans:
		if av.temple.actif or av.courses.en != "" or av._chrono >= 0.0 or av.tournees.cours.get("t", 0.0) > 0.0:
			return ""
		return "Rentrer chez toi" if porte().distance_to(j.global_position) < 1.25 else ""
	var p := j.global_position - ORIGINE
	if p.z > 2.0 and absf(p.x) < 0.85:
		return "Sortir"
	if Vector2(p.x - LIT.x, p.z - LIT.z).length() < 1.75:
		return "Dormir jusqu'au matin" if _tard() else "Faire la sieste jusqu'au soir"
	if Vector2(p.x - ARMOIRE.x, p.z - ARMOIRE.z).length() < 0.95:
		return "Se changer"
	if Vector2(p.x - FAUTEUIL.x, p.z - FAUTEUIL.z).length() < 1.05:
		return "S'asseoir au coin du feu"
	return ""


func agir() -> void:
	var i := invite()
	if i.begins_with("Rentrer"):
		entrer()
	elif i == "Sortir":
		sortir()
	elif i == "Se changer":
		av.ui.pause(true, 3)
	elif i.begins_with("S'asseoir"):
		prendre_place(g(FAUTEUIL + Vector3(0.02, 0.515, 0)), -PI / 2, "assis", g(FAUTEUIL + Vector3(-0.85, 0.05, 0)))
		Sons.jouer("matelas", -12, 1.1)
	elif i != "":
		dormir()


func _tard() -> bool:
	return av.monde.heure > 0.62


func entrer() -> void:
	av._tenir(true)
	Sons.jouer("pierre", -16, 2.0)
	av.ui.voiler(1.0)
	await att(0.55)
	if not _n:
		_construire()
	dedans = true
	_n.visible = true
	av.monde.cacher(true)
	av.flanelle.visible = false
	av.petales.visible = false
	av.flanelle.patte.visible = false
	for q in av.pnj.values():
		q.set_meta("vu", q.visible)
		q.visible = false
	_ranger()
	av.cam._sonde.exclude = _exclus
	_recul = av.cam.recul  # la distance choisie dehors se retrouve à la sortie
	av.cam.recul = 4.4
	_poser(g(Vector3(0, 0.06, 2.1)), PI)
	av.cam.tangage = -0.40
	Sons.ambiance(0.12)
	_eclairer()
	av.compagnon.suivre_porte(g(Vector3(0.7, 0.05, 2.0)))
	await att(0.3)
	av.ui.voiler(0.0)
	av._tenir(false)
	if not av.faits.has("vu_chez"):
		av.faits["vu_chez"] = 1
		av.ui.dire_banniere("Chez Pli", "Tes souvenirs viendront s'y ranger", "sceau_or")
	av._maj()
	av.sauver()


func sortir() -> void:
	av._tenir(true)
	Sons.jouer("pierre", -16, 1.8)
	av.ui.voiler(1.0)
	await att(0.55)
	_quitter()
	var u := _vers()
	_poser(porte() + u * 0.5 + Vector3(0, 0.25, 0), atan2(u.x, u.z))
	await att(0.05)
	av.cam.rendre(8.0)
	av.compagnon.suivre_porte(porte() + u * 0.6 + u.cross(Vector3.UP) * 1.0)
	await att(0.3)
	av.ui.voiler(0.0)
	av._tenir(false)
	av._maj()
	av.sauver()


func _quitter() -> void:
	dedans = false
	_n.visible = false
	av.petales.visible = true
	av.monde.cacher(false)
	av.flanelle.montrer(av.flanelle.presente)
	for q in av.pnj.values():
		q.visible = q.get_meta("vu", true)
	av.cam._sonde.exclude = []
	av.cam.recul = _recul
	av.monde.eclairer_net()
	Sons.ambiance(1.0)


func _poser(p: Vector3, cap: float) -> void:
	j.global_position = p
	j.velocity = Vector3.ZERO
	j._sur = p
	j._cap = cap
	av.cam.lacet = wrapf(cap + PI, -PI, PI)
	av.cam._pos = p
	av.cam._recul = av.cam.recul
	j.pli.cape.replacer()


## où reprendre la partie si on quitte le jeu ici : devant la porte
func seuil() -> Vector3:
	return porte() + _vers() * 0.5 + Vector3(0, 0.1, 0)


# --- dormir
func dormir() -> void:
	var matin := _tard()
	av._tenir(true)
	av.ui.invite = ""
	av.installe = self
	j.prendre_place(g(LIT + Vector3(0, 0.12, -0.35)), 0.0, "sieste", g(Vector3(1.35, 0.08, -1.3)))
	av.cam.filmer(g(Vector3(0.1, 2.25, 0.75)), g(Vector3(2.5, 0.75, -1.75)))
	av.cam.fixe_fov = 46.0
	av.cam.fondu = 1.6
	j.pli.visage.humeur = "dort"
	Sons.jouer("matelas", -10, 0.9)
	Sons.musique("musique_berceuse")
	await att(2.5)
	av.ui.voiler(1.0)
	await att(1.0)
	if matin:
		av.mots.nouveau_jour()
	av.monde.heure = 0.03 if matin else 0.74
	av.monde.eclairer_net()
	_eclairer()
	av.meteo.mettre("beau", 90.0, true)
	j.soigner()
	Sons.jouer("carillon" if matin else "hulule", -12, 1.0, 0.0)
	await att(0.5)
	av.ui.voiler(0.0)
	await att(1.0)
	j.pli.visage.humeur = "normal"
	j.quitter_place()
	av.cam.rendre(2.0)
	j.pli.visage.pendant("joie", 1.4)
	j.pousser_ech(Vector3(0.86, 1.2, 0.86))
	await att(0.5)
	av._tenir(false)
	av.ui.dire_banniere("Bien dormi !" if matin else "Bonne sieste !", "Une belle journée commence" if matin else "Le soir tombe", "sceau_ok")
	av.mots.vu("dormi", "matin" if matin else "soir")
	av.sauver()


# --- chaque image
func _eclairer() -> void:
	var h := av.monde.heure
	av.monde._lumiere(h)
	var c := smoothstep(0.80, 0.86, h) * (1.0 - smoothstep(0.940, 1.0, h))
	var bas := maxf(maxf(1.0 - smoothstep(0.0, 0.10, h), smoothstep(0.70, 0.80, h)) * (1.0 - c), 0.0)
	RenderingServer.global_shader_parameter_set("nuit", c)
	var s := av.monde.soleil
	s.rotation_degrees = Vector3(-62, 34, 0)
	s.light_color = Color("fff0d6").lerp(Color("ffc793"), bas * 0.7).lerp(Color("8fa4ea"), c)
	s.light_energy = lerpf(0.78, 0.22, c)
	var e := av.monde.env
	e.ambient_light_color = Color("dcc6d8").lerp(Color("e8b8a8"), bas * 0.6).lerp(Color("7a78c8"), c)
	e.ambient_light_energy = lerpf(0.78, 0.50, c)
	_vitres.albedo_color = Color("ffffff").lerp(Color("ffc79a"), bas * 0.8).lerp(Color("3a4f96"), c)
	_fond.albedo_color = Color("5b4060").lerp(Color("6a3f52"), bas * 0.7).lerp(Color("241f45"), c)
	_lum = maxf(c, bas * 0.6)


func _process(d: float) -> void:
	if not dedans:
		return
	_t += d
	_eclairer()
	for q in _lampes:
		q[0].light_energy = lerpf(q[1], q[2], _lum) * (1.0 + q[3] * sin(_t * 9.0 + q[2]) * sin(_t * 5.3))
	# un mur ne cache jamais Pli : vu du dehors, il s'efface avec ce qu'il porte
	var p := av.cam.global_position - ORIGINE
	_murs.N.visible = p.z > -LZ + 0.12
	_murs.S.visible = p.z < LZ - 0.75
	_murs.E.visible = p.x < LX - 0.12
	_murs.O.visible = p.x > -LX + 0.12
	_murs["T"].visible = absf(p.x) < LX and absf(p.z) < LZ and p.y < 2.2 + 1.7 * (1.0 - absf(p.x) / LX)
	# le souvenir qu'on regarde de près dit son histoire
	var m := {}
	var l := 1.25
	if not av.occupe:
		for k in _objets:
			var o: Dictionary = _objets[k]
			var v: Vector3 = g(o.p) - j.global_position
			var x := Vector2(v.x, v.z).length() + (0.0 if k != "dessin" else 0.4)
			if x < l and o.n.is_visible_in_tree():
				l = x
				m = o
	_nom.visible = not m.is_empty()
	if m:
		Langue.poser(_nom, m.nom)
		_nom.position = m.p + Vector3(0, 0.62 if m.p.y > 1.7 else 0.46, 0) + Vector3(0, 0, 0.1)
