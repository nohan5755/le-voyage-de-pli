extends "res://scripts/essai.gd"
## Les plans de la bande-annonce et les images du site, joués par le jeu lui-même : essai=film_nom, avec --write-movie (atelier/film.sh)


func _ready() -> void:
	# tourné hors temps réel : on peut calculer l'image en plus grand qu'elle ne sera
	get_viewport().scaling_3d_scale = float(Jeu.arg("net", "1.4"))
	super()


func _debut() -> void:
	## à partir d'ici, l'image est bonne : le montage coupe ce qui précède
	print("COUPE ", Engine.get_process_frames())


func _fin() -> void:
	print("FIN ", Engine.get_process_frames())


func _decor(m: int, h: float, p: Vector3) -> void:
	## une partie avancée, l'heure voulue, rien à l'écran que le monde
	await debut(m, 0, p)
	i.monde.heure = h
	i.monde.vitesse_jour = 0.0
	i.monde.eclairer_net()
	i.ui._bans.clear()
	i.ui.visible = false
	Sons.regler(0.0)  # la musique est posée au montage
	for k in i.pnj:
		i.pnj[k].signe = ""
	# ni départ de course ni timbre : rien que le paysage
	i.tournees.process_mode = Node.PROCESS_MODE_DISABLED
	for k in i.tournees._bornes:
		i.tournees._bornes[k].visible = false
	for q in get_tree().get_nodes_in_group("timbres"):
		q.visible = false
	for a in i.joueur.anneaux:
		a.visible = i.courses.en != ""
	await att(0.6)


func _camera(pts: Array, vues: Array, d: float, champ := 50.0) -> void:
	## la caméra glisse sur un rail, le regard sur un autre
	var c: Curve3D = i.cinema.rail(pts)
	var v: Curve3D = i.cinema.rail(vues)
	var t := 0.0
	i.cam.fixe = true
	i.cam._fx = 1.0
	_debut()
	while t < d:
		var u := smoothstep(-0.12, 1.12, t / d)
		var o: Vector3 = i.cinema.sur(c, u)
		i.cam.fixe_t = Transform3D(Basis.looking_at(i.cinema.sur(v, u) - o), o)
		i.cam.fixe_fov = champ
		await get_tree().process_frame
		t += get_process_delta_time()
	_fin()


var _sans_mots := false  ## les plans du site : aucun texte flottant


func _suivre(ec: Callable, d: float, champ := 50.0) -> void:
	## la caméra accompagne Pli : ec(t) rend [d'où, vers où], autour de lui
	var t := 0.0
	var p := j.global_position
	i.cam.fixe = true
	i.cam._fx = 1.0
	_debut()
	while t < d:
		if _sans_mots:
			_muet()
		p = p.lerp(j.global_position, 1.0 - exp(-9.0 * get_process_delta_time()))
		var V: Array = ec.call(t)
		i.cam.fixe_t = Transform3D(Basis.looking_at(V[1] - V[0]), p + V[0])
		i.cam.fixe_fov = champ
		await get_tree().process_frame
		t += get_process_delta_time()
	_fin()


func t_film_titre() -> void:
	## l'écran d'accueil sans ses boutons : les lettres se déplient et Pli vient se poser
	i.ui._boutons.visible = false
	i.ui.logo.visible = false
	await att(1.2)
	i.ui.logo.rejouer()
	i.ui.logo.visible = true
	_debut()
	await att(8.0)
	_fin()


func t_film_village() -> void:
	await _decor(12, 0.24, Vector3(0.6, 0.2, 9))
	j._cap = PI
	await _camera(
		[Vector3(-1, 15, 52), Vector3(0, 9.5, 36), Vector3(0.6, 5.6, 21), Vector3(1.6, 3.2, 9)],
		[Vector3(-3, 3, -6), Vector3(-4, 2.5, -8), Vector3(-5, 2.2, -9), Vector3(-6.4, 2.4, -10)],
		7.0,
		52.0
	)


func t_film_photos() -> void:
	## les grandes images du site : [nom, heure, d'où, vers où, champ] ; etape=3 : Phare encore éteint
	await _decor(int(Jeu.arg("etape", "12")), 0.24, Vector3(0.6, 0.2, 9))
	var o: Vector3 = i.flanelle.position
	var ph := pt("Phare")
	i.monde.add_child(Node.new())
	for q in [
		["phare", 0.895, ph + Vector3(-30, 27, 26), ph + Vector3(-9, 24.5, 0), 46.0],
		["phare2", 0.895, ph + Vector3(10, 30, 34), ph + Vector3(-12, 23, 0), 46.0],
		["edredon", 0.22, Vector3(-3, 17, 58), Vector3(1, 2, -6), 48.0],
		["flanelle", 0.36, o + Vector3(6, 14, -88), o + Vector3(1, 3, -28), 48.0],
		["nuit", 0.885, o + Vector3(0.3, 2.6, -42.6), o + Vector3(-5.5, 2.5, -33), 50.0],
		["soir", 0.79, Vector3(80, 7, 34), Vector3(52, 2.0, 4), 50.0],
		["pont", 0.70, Vector3(-46, 26, 62), Vector3(10, -4, 100), 50.0],
		["village", 0.26, Vector3(1.6, 3.2, 9), Vector3(-6.4, 2.4, -10), 50.0],
		["orgues", 0.42, o + Vector3(-16, 27, -2), o + Vector3(1, 13, 56), 50.0],
		["moulin", 0.30, Vector3(-46, 13.5, -20), Vector3(-65, 13.0, -33), 50.0],
		["porte", 0.33, Vector3(1.5, 2.6, -53), Vector3(6.2, 4.2, -69), 56.0],
		["lagon", 0.36, Vector3(50, 9, 34), Vector3(74, 0, 8), 52.0],
		["clavier", 0.34, Vector3(92, 2.2, 8), Vector3(60, 2.0, 10), 58.0],
		["ciel", 0.27, Vector3(-70, 34, 60), Vector3(0, 16, -10), 56.0],
		["patte", 0.40, Vector3(-30, 16, 88), Vector3(2, -1, 62), 50.0]
	]:
		if Jeu.arg("seules") != "" and q[0] not in Jeu.arg("seules").split("+"):
			continue
		i.monde.heure = q[1]
		i.monde.eclairer_net()
		i.cam.fixe = true
		i.cam._fx = 1.0
		i.cam.fixe_t = Transform3D(Basis.looking_at(q[3] - q[2]), q[2])
		i.cam.fixe_fov = q[4]
		j.visible = q[0] == "nuit"
		if q[0] == "nuit":
			j.global_position = f("PNJ_Girolle") + Vector3(1.6, 0.2, -4.5)
			j._cap = PI
		await att(1.2)
		await Fabrique.photo(self, "%s/%s.png" % [Jeu.arg("photos"), q[0]])


func t_film_course() -> void:
	await _decor(12, 0.24, Vector3(0.4, 0.2, 14))
	i.cam.lacet = 0.0
	act("avant", true)
	get_tree().create_timer(1.3).timeout.connect(func(): act("saut", true))
	get_tree().create_timer(1.6).timeout.connect(func(): act("saut", false))
	get_tree().create_timer(2.6).timeout.connect(func(): tape("esquive"))
	await _suivre(func(t): return [Vector3(-2.2 + 0.7 * t, 1.0 + 0.1 * t, -3.6 + 0.35 * t), Vector3(0, 0.75, 0)], 3.8, 46.0)


func t_film_mouton() -> void:
	await _decor(12, 0.30, pt("Mouton") + Vector3(1.2, 0.2, 0.3))
	for m: Mouton in get_tree().get_nodes_in_group("moutons"):
		if m.global_position.distance_to(j.global_position) < 6.0 and m.dispo():
			await poser(m.global_position + Vector3(1.2, 0.1, 0.4))
			break
	_debut()
	await tape("parler")
	await att(5.0)
	_fin()


func t_film_moulin() -> void:
	await _vol("moulin", 0.36, 5.6)


func t_film_ronde() -> void:
	await _vol("ronde", 0.40, 9.0)


func t_film_iles() -> void:
	await _vol("iles", 0.68, 7.0)


func _vol(k: String, h: float, d: float, recul := 5.6) -> void:
	await _decor(12, h, i.courses.depart(k))
	i.courses.tracer(k)
	i.cam.recul = recul
	await att(0.3)
	_debut()
	get_tree().create_timer(d).timeout.connect(_fin)
	await voler(k, d)


func t_film_combat() -> void:
	var c: Vector3 = i.cinema.sol(Vector3(5.0, 4.0, -55.0)) + Vector3(0, 0.1, 0)
	await _decor(12, 0.34, c)
	for g in i.groupes:
		for e in i.groupes[g].vivants:
			if is_instance_valid(e) and e.global_position.distance_to(c) < 34.0:
				j.ennemis.erase(e)
				e.queue_free()
	var L := []
	for q in [
		["grognon", Vector3(0.4, 0, -3.2)],
		["grognon", Vector3(-2.6, 0, -4.0)],
		["grognon", Vector3(2.4, 0, -5.4)],
		["chauve", Vector3(-0.6, 0, -6.5)],
		["grognon", Vector3(-3.6, 0, -6.6)]
	]:
		var e: Ennemi = i.naitre(q[0], i.cinema.sol(c + q[1] + Vector3(0, 2, 0)) + Vector3(0, 0.1, 0))
		e.reveiller()
		L.append(e)
	# de trois quarts, plus près de lui que d'eux : personne ne passe devant l'objectif
	i.cam.fixe = true
	i.cam._fx = 1.0
	i.cam.fixe_fov = 44.0
	var v0 := {"p": j.global_position}
	var filme := func(d: float):
		v0.p = v0.p.lerp(j.global_position, 1.0 - exp(-3.0 * d))
		var o: Vector3 = v0.p + Vector3(3.0, 1.5, 4.2)
		i.cam.fixe_t = Transform3D(Basis.looking_at(v0.p + Vector3(-0.3, 0.75, -1.2) - o), o)
	filme.call(1.0)
	await att(0.5)
	_debut()
	var t := 0.0
	var tc := 0.0
	while t < 6.0:
		L = L.filter(func(e): return is_instance_valid(e) and not e.mort)
		if L.is_empty():
			break
		j._invinc = 1.0
		L.sort_custom(
			func(a, b): return a.global_position.distance_to(j.global_position) < b.global_position.distance_to(j.global_position)
		)
		var v: Vector3 = L[0].global_position - j.global_position
		filme.call(get_process_delta_time())
		i.cam.lacet = atan2(-v.x, -v.z)
		act("avant", Vector2(v.x, v.z).length() > 1.3)
		if v.length() < 2.4 and t - tc > 0.16:
			tc = t
			tape("frapper")
		await get_tree().process_frame
		t += get_process_delta_time()
	act("avant", false)
	await att(0.6)
	_fin()


func t_film_portail() -> void:
	await _decor(12, 0.30, i._porte + i._porte_u * 9.0)
	for g in i.groupes:
		for e in i.groupes[g].vivants:
			if is_instance_valid(e):
				e.visible = false
				e.process_mode = Node.PROCESS_MODE_DISABLED
	i.cam.lacet = atan2(i._porte_u.x, i._porte_u.z)
	i.cam.tangage = 0.10
	i.cam.recul = 4.0
	await att(0.4)
	_debut()
	act("avant", true)
	var t := 0.0
	while not i.temple1.actif and t < 3.2:
		i.cam._repos = 0.0
		await get_tree().process_frame
		t += get_process_delta_time()
	_fin()


func t_film_flanelle() -> void:
	await _decor(12, 0.36, f("PNJ_Girolle") + Vector3(3, 0.2, 5))
	var o: Vector3 = i.flanelle.position
	await _camera(
		[o + Vector3(5, 13, -86), o + Vector3(4.6, 9.6, -72), o + Vector3(4.0, 6.4, -60), o + Vector3(3.0, 4.2, -51)],
		[o + Vector3(0, 5, -28), o + Vector3(0, 4, -28), o + Vector3(-1, 3.4, -28), o + Vector3(-1.5, 3.0, -28)],
		7.0,
		54.0
	)


func t_film_nuit() -> void:
	await _decor(12, 0.885, f("PNJ_Girolle") + Vector3(1.6, 0.2, -4.5))
	var o: Vector3 = i.flanelle.position
	j._cap = PI
	await _camera(
		[o + Vector3(-1.5, 2.2, -50), o + Vector3(-1.0, 2.4, -46), o + Vector3(0.5, 2.8, -41)],
		[o + Vector3(-2, 2.6, -30), o + Vector3(-3, 2.6, -30), o + Vector3(-7, 2.4, -34)],
		5.0,
		50.0
	)


func t_film_soir() -> void:
	await _decor(12, 0.80, Vector3(-2.5, 0.2, 2.0))
	j._cap = PI
	await _camera(
		[Vector3(9, 3.0, 4), Vector3(5, 2.6, 5), Vector3(0, 2.5, 5.5)],
		[Vector3(-7, 2.4, -7), Vector3(-7, 2.4, -7), Vector3(-7.5, 2.6, -8)],
		5.0,
		50.0
	)


func t_film_camp() -> void:
	await _decor(12, 0.3, i._porte + i._porte_u * 1.5)
	i.temple = i.temple1
	await i.entrer_temple(0)
	i.ui._bans.clear()
	var c := Vector3(0, 4, -124)
	i.veillee.en = true
	i.veillee.finie = true
	i.veillee._allumer_camp(c)
	i.veillee._camp[-2].process_mode = Node.PROCESS_MODE_DISABLED  # il reste couché près du feu
	i.veillee._camp[-2].position = c + Vector3(-2.3, 0, -1.9)
	i.veillee._camp[-2].rotation.y = 0.9
	await poser(Temple.ORIGINE + c + Vector3(1.5, 0.1, -1.3))
	j._cap = atan2(-0.4, 1.3)
	await att(3.0)
	j.emote.emit(0)
	var o := Temple.ORIGINE + c
	await _camera(
		[o + Vector3(3.6, 2.2, 6.0), o + Vector3(2.0, 1.7, 5.2), o + Vector3(0.4, 1.3, 4.4)],
		[o + Vector3(0, 0.8, 0), o + Vector3(0.1, 0.8, 0), o + Vector3(0.1, 0.8, 0)],
		4.5,
		46.0
	)


func t_film_capes() -> void:
	## la garde-robe défile sur Pli, un changement par temps
	await _decor(12, 0.24, Vector3(0.4, 0.2, 14))
	var L := [
		["facteur", "facteur"],
		["jardin", "nacre"],
		["champi", "etoile"],
		["citrouille", "automne"],
		["pilote", "tartan"],
		["nuit", "veilleur"],
		["roi", "or"]
	]
	j._cap = 0.0
	i.cam.fixe = true
	i.cam._fx = 1.0
	var p := j.global_position
	_debut()
	for k in L.size():
		j.pli.vetir(L[k][0], L[k][1])
		Effets.gerbe(p + Vector3(0, 0.8, 0), 22, Color("ffd86a"), 0.9, 4.0, Vector3.UP, 120, 1.5, 0.7, "petale")
		j.pli.jouer(["joie", "saluer", "groove", "joie", "saluer", "toupie", "joie"][k], 0.05, 1.0, true)
		var t := 0.0
		while t < 0.75:
			var a := -0.5 + 0.16 * k + 0.12 * t
			i.cam.fixe_t = Transform3D(Basis(), p + Vector3(sin(a) * 2.5, 0.95, cos(a) * 2.5)).looking_at(p + Vector3(0, 0.62, 0))
			i.cam.fixe_fov = 44.0
			await get_tree().process_frame
			t += get_process_delta_time()
	_fin()


func t_film_gros() -> void:
	## les mêmes gestes, vus de près, pour les timbres du site
	await _vol("moulin", 0.36, 7.0, 2.9)


func t_film_gros2() -> void:
	await _vol("cretes", 0.40, 9.0, 2.9)


func t_film_cine() -> void:
	## une cinématique du jeu, entière, avec ses textes ou sans (textes=0)
	pre = "cine"
	get_tree().root.content_scale_factor = 1.45  # les textes se lisent aussi sur un petit écran
	Sons.regler(0.0)
	var b := func():
		while not i.cinema.actif:
			await get_tree().process_frame
		_debut()
	b.call()
	await t_cine()
	_fin()


func _muet() -> void:
	## ni nom, ni signe, ni mot soufflé au-dessus des têtes
	for l: Label3D in get_tree().root.find_children("*", "Label3D", true, false):
		l.layers = 0


func _cadrer(o: Vector3, vers: Vector3, tour := 0.21, champ := 50.0) -> void:
	## tour : on regarde un peu à côté, et le sujet glisse vers la droite de l'image ; le titre du site est à gauche
	i.cam.fixe = true
	i.cam._fx = 1.0
	i.cam.fixe_fov = champ
	i.cam.fixe_t = Transform3D(Basis.looking_at(vers - o).rotated(Vector3.UP, tour), o)


func t_film_anneaux() -> void:
	## la galerie de l'accueil : une course, d'un anneau à l'autre
	var k := Jeu.arg("nom", "moulin")
	await _decor(12, 0.34, i.courses.depart(k))
	i.meteo.fige = true
	i.courses.tracer(k)
	i.cam.recul = 3.3
	i.cam.h_offset = -1.0
	await att(0.3)
	_muet()
	_debut()
	await voler(k, 12.0)
	_fin()


func t_film_balade() -> void:
	## la galerie : il court dans l'automne de Flanelle, vu de face, puis suivi
	var o: Vector3 = i.flanelle.position
	await _decor(12, 0.36, o + Vector3(0.6, 1.5, -74))
	i.meteo.fige = true
	var court := func():
		for z in [-62.0, -50.0, -40.0]:
			await vers(o + Vector3(0.4, 0, z), 6.0, 1.2)
		await vers(f("PNJ_Girolle") + Vector3(-3, 0, 6), 8.0, 1.0)
		await vers(f("PNJ_Girolle") + Vector3(-10, 0, 12), 8.0, 1.0)
	court.call()
	get_tree().create_timer(2.6).timeout.connect(func(): act("saut", true))
	get_tree().create_timer(3.0).timeout.connect(func(): act("saut", false))
	get_tree().create_timer(5.4).timeout.connect(func(): tape("esquive"))
	await att(0.5)
	_debut()
	var t := 0.0
	var p := j.global_position
	while t < 9.0:
		var d := get_process_delta_time()
		_muet()
		p = p.lerp(j.global_position, 1.0 - exp(-10.0 * d))
		# de face d'abord, puis on coupe et on le suit vers le bourg
		var a := 0.55 - 0.05 * t if t < 3.4 else 2.75 - 0.04 * t
		var c := p + Vector3(sin(a) * 3.5, 1.15 + 0.25 * sin(a), cos(a) * 3.5)
		c.y = maxf(c.y, i.cinema.sol(c + Vector3(0, 3, 0)).y + 0.6)
		_cadrer(c, p + Vector3(0, 0.75, 0), 0.24, 52.0)
		await get_tree().process_frame
		t += d
	_fin()


func t_film_bataille() -> void:
	## la galerie : une vraie mêlée, vague après vague
	var c: Vector3 = i.cinema.sol(Vector3(5.0, 4.0, -55.0)) + Vector3(0, 0.1, 0)
	await _decor(12, 0.34, c)
	i.meteo.fige = true
	for g in i.groupes:
		for e in i.groupes[g].vivants:
			if is_instance_valid(e) and e.global_position.distance_to(c) < 34.0:
				j.ennemis.erase(e)
				e.queue_free()
	var L := []
	var venir := func(quoi: String, u: Vector3):
		var e: Ennemi = i.naitre(quoi, i.cinema.sol(j.global_position + u + Vector3(0, 2, 0)) + Vector3(0, 0.1, 0))
		e.reveiller()
		L.append(e)
	for q in [["grognon", 0.4, -3.2], ["grognon", -2.6, -4.0], ["ronfleur", 1.6, -6.0], ["chauve", -0.6, -6.5], ["grognon", -4.0, -6.0]]:
		venir.call(q[0], Vector3(q[1], 0, q[2]))
	var p := j.global_position
	var t := 0.0
	var tc := 0.0
	var tv := 0.0
	await att(0.5)
	_debut()
	while t < 9.0:
		var d := get_process_delta_time()
		_muet()
		L = L.filter(func(e): return is_instance_valid(e) and not e.mort)
		if L.size() < 4 and t - tv > 0.7:
			tv = t
			venir.call(["grognon", "chauve", "grognon"].pick_random(), Vector3(randf_range(-4.5, 1.5), 0, randf_range(-6.0, -4.0)))
		j._invinc = 1.0
		j.soigner()
		L.sort_custom(func(a, b): return a.global_position.distance_to(j.global_position) < b.global_position.distance_to(j.global_position))
		p = p.lerp(j.global_position, 1.0 - exp(-5.0 * d))
		_cadrer(p + Vector3(2.4, 1.4, 4.0), p + Vector3(-0.1, 0.75, -0.8), 0.27, 50.0)
		if not L.is_empty():
			var v: Vector3 = L[0].global_position - j.global_position
			i.cam.lacet = atan2(-v.x, -v.z)
			act("avant", Vector2(v.x, v.z).length() > 1.3)
			if v.length() < 2.6 and t - tc > 0.16:
				tc = t
				tape("frapper")
		await get_tree().process_frame
		t += d
	act("avant", false)
	_fin()


func t_film_boss() -> void:
	await _duel(t_boss, func(): return i.temple1)


func t_film_insomnie() -> void:
	await _duel(t_insomnie, func(): return i.orgues)


func _duel(partie: Callable, ou: Callable) -> void:
	## un combat de boss, joué par son essai ; on filme par la caméra du jeu, décalée
	partie.call()
	while not (ou.call() and ou.call().get("boss") and ou.call().boss.actif):
		await get_tree().process_frame
	Sons.regler(0.0)
	i.ui.visible = false
	i.cam.h_offset = -1.3
	_debut()
	var t := 0.0
	while t < 26.0:
		i.ui.visible = false
		j._invinc = 1.0
		await get_tree().process_frame
		t += get_process_delta_time()
	_fin()
	get_tree().quit()


func t_film_vol() -> void:
	## l'accueil du site : Pli s'envole en tournée, son mouton à côté de lui, le village derrière eux
	await _decor(12, 0.27, Vector3(-8, 0.6, -31))
	i.meteo.fige = true
	i.compagnon.adopter(i.compagnon._tous[0], "Biscuit")
	await att(0.6)
	j.global_position = Vector3(2, 34, -16)
	j.velocity = Vector3.ZERO
	i.cam.lacet = PI
	i.cam._pos = j.global_position
	act("saut", true)
	act("avant", true)
	await att(1.4)
	_sans_mots = true
	await _suivre(
		func(t):
			i.cam.lacet = PI
			return [Vector3(-2.3 + 0.18 * t, 0.7 + 0.05 * t, 4.7 + 0.05 * t), Vector3(-2.5 + 0.12 * t, 0.55, 0)],
		10.0,
		52.0
	)
	act("saut", false)
	act("avant", false)


func t_film_glisse() -> void:
	## une piste, assis sur la cape
	await _decor(12, 0.30, i.courses.depart("luge_" + Jeu.arg("nom", "colline")))
	i.meteo.fige = true
	i.courses.tracer("luge_" + Jeu.arg("nom", "colline"))
	await att(0.3)
	i.cam.recul = 4.2
	viser(i.courses.cible(), -0.2)
	act("avant", true)
	await tape("glisser")
	await att(0.8)
	_debut()
	var t := 0.0
	var der := 0.0
	var p := j.global_position
	var u := Vector3(sin(j._cap), 0, cos(j._cap))
	i.cam.fixe = true
	i.cam._fx = 1.0
	while t < 8.0 and i.courses.en != "":
		viser(i.courses.cible(), -0.2)
		# de trois quarts face, au ras de l'herbe : on le voit rire
		var q := get_process_delta_time()
		p = p.lerp(j.global_position, 1.0 - exp(-14.0 * q))
		u = u.lerp(Vector3(sin(j._cap), 0, cos(j._cap)), 1.0 - exp(-3.0 * q)).normalized()
		var o := p + u * 3.1 + u.cross(Vector3.UP) * 1.7 + Vector3(0, 1.35, 0)
		o.y = maxf(o.y, i.cinema.sol(o + Vector3(0, 3, 0)).y + 0.7)
		i.cam.fixe_fov = 56.0
		_cadrer(o, p + Vector3(0, 0.6, 0), 0.16, 56.0)
		if j.etat == "libre" and j.is_on_floor() and t - der > 0.7:
			der = t
			await tape("glisser")
		await get_tree().process_frame
		t += get_process_delta_time()
	_fin()


func t_film_maison() -> void:
	## chez Pli, le soir, tous ses souvenirs rangés
	await _decor(12, 0.84, i.chez.porte())
	for k in i.livr:
		i.livr[k] = 2
	i.faits.merge({"cache_gagne": 1, "ballon_fait": 1, "citrouille": 1, "fete": 1, "prises": Peche.PRISES.keys(), "mots": PetitsMots.MOTS.keys()}, true)
	i.chez.entrer()
	await att(1.8)
	i.chez._ranger()
	i.ui._bans.clear()
	await poser(ChezPli.ORIGINE + ChezPli.FAUTEUIL + Vector3(-0.8, 0.1, 0.2))
	await tape("parler")
	await att(1.2)
	_muet()
	var o := ChezPli.ORIGINE
	if Jeu.arg("photos") != "":  # la carte postale du site
		_cadrer(o + Vector3(-2.9, 1.45, -1.7), o + Vector3(-0.7, 0.8, 0.9), 0.0, 62.0)
		await att(0.5)
		await Fabrique.photo(self, "%s/maison.png" % Jeu.arg("photos"))
		return
	await _camera(
		[o + Vector3(-3.0, 1.35, -1.9), o + Vector3(-2.9, 1.3, -1.5), o + Vector3(-2.75, 1.2, -1.1)],
		[o + Vector3(-0.6, 0.75, 0.9), o + Vector3(-0.8, 0.75, 0.9), o + Vector3(-1.0, 0.75, 0.9)],
		7.0,
		62.0
	)


func t_film_peche() -> void:
	await _decor(12, 0.77, Vector3(Peche.COINS[0][0].x, 0.4, Peche.COINS[0][0].z))
	i.meteo.fige = true
	await tape("parler")
	await att(1.7)
	_sans_mots = true
	var b: Vector3 = i.peche.bouchon() - j.global_position
	b.y = 0.0
	b = b.normalized()
	var c := b.cross(Vector3.UP)
	get_tree().create_timer(1.6).timeout.connect(func(): i.peche._sortir("lune"))
	await _suivre(func(t): return [c * -(1.9 - 0.08 * t) + b * 2.9 + Vector3(0, 1.0, 0), Vector3(0, 0.85, 0) + b * 0.1], 6.0, 46.0)


func t_film_ballon() -> void:
	await _decor(12, 0.70, EnBallon.ESCALE + Vector3(0, 0.6, 0))
	i.meteo.fige = true
	var B := i.ballon
	await poser(EnBallon.ESCALE + B._estrade.global_basis.z * 1.2 + Vector3(0, 0.4, 0))
	B.duree = 60.0
	await tape("parler")
	await att(13.0)
	i.ui._bans.clear()
	await _suivre(func(t): return [Vector3(6.4 - 0.4 * t, 1.6, -6.8 + 0.3 * t), Vector3(2.4, 1.9, 1.8)], 8.0, 54.0)


func t_film_banc() -> void:
	await _decor(12, 0.78, Vector3(0.6, 0.2, 9))
	i.faits["fete"] = 1
	i._appliquer()
	i.ui._bans.clear()
	i.meteo.fige = true
	for q in get_tree().get_nodes_in_group("timbres"):
		q.visible = false
	var J := i.journee
	for k in J.vies:
		J.vies[k].t = 500.0
	J.vies.Cachet.lieu = 2
	J._poser("Cachet")
	J.vies.Cachet.t = 500.0
	var q1 := Bancs.place(i.bancs.bancs[0], -1.0)
	await poser(q1.p + q1.u * 0.7)
	i.bancs.agir()
	await att(0.9)
	_sans_mots = true
	var u: Vector3 = q1.u
	var c := u.cross(Vector3.UP)
	await _suivre(func(t): return [u * 3.4 + c * (-0.4 - 0.15 * t) + Vector3(0, 1.0, 0), Vector3(0, 0.6, 0) + c * 0.45], 5.0, 44.0)


func t_film_calin() -> void:
	## qui=Zephyrine
	await _decor(12, 0.30, Vector3(0.6, 0.2, 9))
	i.faits["fete"] = 1
	i.meteo.fige = true
	var p: Pnj = i.pnj[Jeu.arg("qui", "Bernique")]
	var u := Vector3(sin(p._cap), 0, cos(p._cap))
	await poser(p.global_position + u * 1.6)
	viser(p.global_position, -0.15)
	await att(0.3)
	var m := p.global_position + u * 0.6
	var c := u.cross(Vector3.UP)
	i.cam.fixe = true
	i.cam._fx = 1.0
	_debut()
	tape("tendre")
	var t := 0.0
	while t < 5.0:
		_muet()
		var o := m + c * 3.1 + u * (1.4 - 0.3 * t) + Vector3(0, 1.3, 0)
		i.cam.fixe = true
		i.cam._fx = 1.0
		i.cam.fixe_fov = 42.0
		i.cam.fixe_t = Transform3D(Basis.looking_at(m + Vector3(0, 0.8, 0) - o), o)
		await get_tree().process_frame
		t += get_process_delta_time()
	_fin()


func t_film_farandole() -> void:
	## la fête : la farandole du générique, sans ses noms
	await _bout("farandole")


func t_film_lampions() -> void:
	await _bout("lampions")


func _bout(b: String) -> void:
	await debut(12, 0)
	Sons.regler(0.0)
	i.monde.vitesse_jour = 0.0
	i.cinema.quoi = b
	i.cinema.jouer("bout")
	i.ui.visible = false
	await att(0.3)
	_debut()
	var t := 0.0
	while i.cinema.actif and t < 26.0:
		i.ui.visible = false
		for l in find_parent("*").find_children("*", "CanvasLayer", true, false):
			l.visible = false
		await get_tree().process_frame
		t += get_process_delta_time()
	_fin()


## les treize, chez eux : [heure, distance, hauteur du regard, tour autour de lui, geste]
const PORTRAITS := {
	"Cachet": [0.30, 3.0, 1.0, 0.0, "salue"],
	"Bernique": [0.24, 3.0, 0.85, 0.0, "salue"],
	"Zephyrine": [0.33, 3.0, 1.05, 0.0, "ouvre"],
	"Toufik": [0.40, 2.8, 0.9, 0.0, "baille"],
	"Lichen": [0.36, 2.6, 0.85, 0.0, "soupir"],
	"Puce": [0.27, 2.0, 0.5, 0.0, "joie_saute"],
	"Oscar": [0.42, 2.4, 0.8, 0.0, "salue"],
	"Aurore": [0.30, 2.5, 1.35, 0.45, "ouvre"],
	"Girolle": [0.88, 2.9, 0.9, 0.0, "baille"],
	"Tricotin": [0.30, 3.0, 1.1, 2.6, "compte"],
	"Ficelle": [0.35, 2.5, 0.85, 0.0, "joie_saute"],
	"Seraphin": [0.70, 3.0, 1.15, 0.0, "reverence"],
	"Marron": [0.28, 2.3, 0.75, 0.9, "ecoute"]
}


func t_film_habitants() -> void:
	## un portrait animé de chacun, là où il vit ; le personnage à droite, la place du texte à gauche
	await _decor(12, 0.30, Vector3(0.6, 0.2, 9))
	i.meteo.fige = true
	j.visible = false
	for k: String in PORTRAITS:
		if Jeu.arg("qui") != "" and k not in Jeu.arg("qui").split("+"):
			continue
		var R: Array = PORTRAITS[k]
		var p: Pnj = i.pnj[k]
		i.monde.heure = R[0]
		i.monde.eclairer_net()
		var u := Vector3(sin(p._cap + float(R[3])), 0, cos(p._cap + float(R[3])))
		var c := u.cross(Vector3.UP)
		j.global_position = p.global_position + u * (float(R[1]) + 0.6) + Vector3(0, 0.4, 0)
		j.velocity = Vector3.ZERO
		j.set_physics_process(false)
		i.cam.fixe = true
		i.cam._fx = 1.0
		i.cam.fixe_fov = 40.0
		var t := -1.2
		while t < 4.6:
			if t < 0.0 and t + get_process_delta_time() >= 0.0:
				print("PLAN ", k, " ", Engine.get_process_frames())
				p.acteur.jouer([R[4]])
			_muet()
			var o: Vector3 = p.global_position + u * float(R[1]) + c * (0.5 - 0.1 * t) + Vector3(0, float(R[2]) + 0.18, 0)
			var v: Vector3 = p.global_position + Vector3(0, float(R[2]), 0) - o
			var B := Basis.looking_at(v)
			# on tourne un peu vers la gauche : l'habitant glisse vers la droite de l'image
			i.cam.fixe_t = Transform3D(B.rotated(Vector3.UP, 0.21), o)
			await get_tree().process_frame
			t += get_process_delta_time()
	_fin()
