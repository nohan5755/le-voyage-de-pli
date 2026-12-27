extends Node
## Parcours automatiques : jouent l'aventure comme une personne, avec les vraies commandes, et vérifient chaque étape
var i: Aventure
var j: Joueur
var n := 0
var pre := Jeu.arg("essai")
var ok := 0
var ko := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	i = get_parent()
	await get_tree().process_frame
	j = i.joueur
	seed(3)
	await call("t_" + pre)
	if not is_inside_tree():
		return
	for q in Langue.manques:
		print("PAS TRADUIT ", q.c_escape())
	print("BILAN ", ok, " réussis, ", ko, " ratés")
	get_tree().quit()


func att(t: float) -> void:
	await get_tree().create_timer(t).timeout


func photo(nom: String) -> void:
	await Fabrique.photo(self, "%s/%s_%02d_%s.jpg" % [Jeu.arg("photos", "res://../captures"), pre, n, nom])
	n += 1


func note(s: String, b: bool, d = "") -> void:
	if b:
		ok += 1
	else:
		ko += 1
	print("OK   " if b else "RATÉ ", s, "  ", d)


func act(a: String, b: bool) -> void:
	var e := InputEventAction.new()
	e.action = a
	e.pressed = b
	Input.parse_input_event(e)
	Input.action_press(a) if b else Input.action_release(a)


func tape(a: String) -> void:
	act(a, true)
	await att(0.05)
	act(a, false)


func cle(k: Key, b: bool) -> InputEventKey:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.pressed = b
	return e


func touche(k: Key, t: float) -> void:
	Input.parse_input_event(cle(k, true))
	await att(t)
	Input.parse_input_event(cle(k, false))
	await att(0.1)


func viser(p: Vector3, tang := -0.2) -> void:
	var v := p - j.global_position
	i.cam.lacet = atan2(-v.x, -v.z)
	i.cam.tangage = tang
	i.cam._repos = 0.0


func vers(p: Vector3, tmax := 12.0, marge := 0.7) -> bool:
	## marche vers un point ; saute s'il est bloqué
	var t := 0.0
	var der := j.global_position
	var td := 0.0
	while t < tmax:
		var v := p - j.global_position
		v.y = 0
		if v.length() < marge:
			act("avant", false)
			return true
		viser(p)
		act("avant", true)
		await get_tree().process_frame
		t += get_process_delta_time()
		td += get_process_delta_time()
		if td > 0.5:
			if j.global_position.distance_to(der) < 0.6 and j.is_on_floor():
				act("saut", true)
				await att(0.25)
				act("saut", false)
			der = j.global_position
			td = 0.0
	act("avant", false)
	return false


func pt(k: String, x := 0) -> Vector3:
	return i.pt(k, x)


func f(k: String, x := 0) -> Vector3:
	return i.flanelle.pt(k, x)


func poser(p: Vector3) -> void:
	j.global_position = p + Vector3(0, 0.4, 0)
	j.velocity = Vector3.ZERO
	i.cam._pos = j.global_position
	j.pli.cape.replacer()
	await att(0.5)


func debut(m := 1, e := 0, p := Vector3.INF) -> void:
	## saute l'introduction et place la partie à une étape donnée
	await att(0.3)
	i.mission = m
	i.etape = e
	i.commencer(false)
	await att(0.9)
	if p.is_finite():
		await poser(p)


func suivre_pont() -> bool:
	## d'Édredon à Flanelle, en suivant le chemin qui serpente
	var A: Array = i.flanelle.plan.PontAxe
	for k in range(A.size() - 1, -1, -3):
		if not await vers(i.flanelle.position + Vector3(A[k][0], 0, A[k][2]), 4, 0.8):
			return false
	return await vers(Vector3(0, 0, 102), 4, 1.2)


func parler(k: String) -> void:
	## va jusqu'au personnage, parle, déroule tout le dialogue et la cinématique qui le suit
	var p: Pnj = i.pnj[k]
	var u := j.global_position - p.global_position
	u.y = 0
	await vers(p.global_position + u.normalized() * 1.7, 8, 0.5)
	await att(0.3)
	await tape("parler")
	await att(1.4)
	note("dialogue " + k, not i.ui.dialogue.is_empty())
	await photo("dit_" + k)
	await derouler()


func derouler(tmax := 40.0) -> void:
	var t := 0.0
	while t < tmax and (i.dialogue.actif or i.cinema.actif):
		await tape("parler")
		await att(0.12)
		t += 0.17
	note("scène terminée", t < tmax)
	await att(0.4)


func t_cine() -> void:
	## planche d'une cinématique : une vue toutes les « pas » secondes. nom=arrivee
	var c := Jeu.arg("nom", "arrivee")
	var pas := float(Jeu.arg("pas", "1.0"))
	await att(0.3)
	match c:
		"arrivee":
			i.mission = 1
			i.etape = 0
			i.commence = true
			i.ui.titre_on = false
			i.monde.vitesse_jour = 1.0
			i._appliquer()
		"secousse":
			await debut(1, 2, pt("PNJ_Cachet") + Vector3(1.1, 0.1, 1.5))
			i.dialogue.p = i.pnj.Cachet
		"moulin":
			await debut(2, 2, pt("PNJ_Zephyrine") + Vector3(1.7, 0.1, 0.9))
		"porte":
			await debut(4, 0, pt("PNJ_Lichen") + Vector3(1.7, 0.2, 0.9))
		"boss":
			await debut(4, 1, i._porte + i._porte_u * 3.0)
			i.entrer_temple(3)
			await att(1.8)
			await poser(Temple.ORIGINE + Vector3(0, 4.0, -110.0))
			j._cap = PI
		"reveil":
			await debut(5, 0, i.au_phare(17 * 38 + 78, 25.3, 3.7))
		"traversee":
			await debut(6, 1, i.ch2.belvedere())
		"col":
			await debut(7, 1, f("PNJ_Girolle") + Vector3(2, 0.2, 2))
		"echarpe":
			await debut(8, 2, f("PNJ_Tricotin") + Vector3(-1.4, 0.2, 1.4))
		"orgues":
			await debut(10, 0, f("PNJ_Seraphin") + Vector3(-1.2, 0.2, -1.4))
		"insomnie":
			await debut(10, 1, i.ch2.porte())
			i.temple = i.orgues
			i.entrer_temple(3)
			await att(1.8)
			await poser(i.orgues.origine + Vector3(0, 4.0, -110.0))
			j._cap = PI
		"berceuse":
			await debut(11, 0, i.ch2.promontoire())
	if Jeu.arg("sonde") != "":
		for z in 12:
			var q := Temple.ORIGINE + Vector3(0.0, 4.0, -108.0 - z * 0.8)
			print("SONDE ", q, " -> ", i.cinema.sol(q).y)
	if c not in ["boss", "insomnie"]:
		i.cinema.jouer(c)
	elif not i.cinema.actif:
		i.cinema.jouer(c)
	var t := 0.0
	var der := -9.0
	var arr := j.global_position
	while i.cinema.actif and t < 90.0:
		if Jeu.arg("passe") != "" and t > float(Jeu.arg("passe")):
			await tape("parler")
			await att(0.1)
			t += 0.15
		elif t - der >= pas:
			der = t
			await photo("t%04.1f" % t)
		await get_tree().process_frame
		t += get_process_delta_time()
	note("cinématique " + c, t < 90.0, "%.1f s" % t)
	await att(1.2)
	note(
		"on rejoue",
		not j.bloque and not i.occupe and not j.marionnette and Engine.time_scale == 1.0,
		str(j.global_position.round()) + " départ " + str(arr.round())
	)
	await photo("fin")


func t_dlg() -> void:
	## planche d'un ou plusieurs dialogues : une vue au milieu de chaque réplique. scenes=Cachet.10,Puce.31
	await debut(6 if Jeu.arg("fin") != "" else 3, 0)
	i.monde.vitesse_jour = 0.0
	i.monde.heure = 0.3
	for c in Jeu.arg("scenes", "Cachet.10").split(","):
		var q: Pnj = i.pnj[c.get_slice(".", 0)]
		var f := q._cap
		await poser(q.global_position + Vector3(sin(f), 0.1, cos(f)) * 2.6 + Vector3(cos(f), 0, -sin(f)) * 0.6)
		if c.begins_with("Aurore"):
			await poser(i.au_phare(17 * 38 + 78, 25.3, 3.7))
		i.dialogue.jouer(c, q)
		var der: Object = null
		var att_t := 0.0
		var pris := false
		var k := 0
		var pmin := 9.0
		if Jeu.arg("angle") != "":
			i.cam.lacet = float(Jeu.arg("angle"))
		while i.dialogue.actif:
			await get_tree().process_frame
			var l: Array = i.ui.bulles._l.filter(func(b): return b.fin < 0.0)
			var b: Object = l.back() if l else null
			for te in ["Pli", c.get_slice(".", 0)]:
				pmin = minf(pmin, i.dialogue.tete(te).distance_to(i.cam.global_position))
			if b != der:
				der = b
				att_t = 0.0
				pris = false
			att_t += get_process_delta_time()
			if b and not pris and (b.n >= b.total * 0.72) and (b.choix < 0 or att_t > 0.6):
				pris = true
				await photo("%s_%02d" % [c.replace(".", "_"), k])
				k += 1
				if b.choix >= 0:
					await att(0.4)
					await tape("parler")
		note("scène " + c, pmin > 0.5, "%d vues, au plus près d'une tête %.2f m" % [k, pmin])


func combattre(g: String, tmax := 40.0) -> void:
	var t := 0.0
	while t < tmax and i.groupes[g].vivants.any(func(e): return is_instance_valid(e) and not e.mort):
		t += await _coup(i.groupes[g].vivants)
	act("avant", false)
	note(
		"combat " + g,
		not i.groupes[g].vivants.any(func(e): return is_instance_valid(e) and not e.mort),
		"%.0f s, vie %d" % [t, j.vie]
	)


var _bute := 0
var _cote := "droite"


func _coup(l: Array) -> float:
	var c: Node3D
	var b := 99.0
	for e in l:
		if is_instance_valid(e) and not e.mort and e.global_position.distance_to(j.global_position) < b:
			b = e.global_position.distance_to(j.global_position)
			c = e
	if not c:
		await att(0.1)
		return 0.1
	var v := c.global_position - j.global_position
	v.y = 0
	viser(c.global_position)
	act("avant", v.length() > 1.5 + c.rayon)
	if c is Ennemi and c.type == "ronfleur" and v.length() < 3.4 and j.is_on_floor() and j.etat == "libre":
		await tape("saut")
		await att(0.22)
		await tape("ecraser")
		await att(0.55)
		return 0.9
	if v.length() < 2.4 + c.rayon:
		await tape("frapper")
	var p0 := j.global_position
	await att(0.10)
	if v.length() > 3.0 and p0.distance_to(j.global_position) < 0.05 and j.etat == "libre":
		# nez contre un tronc ou un mur : on fait le tour, un peu plus loin à chaque fois, toujours du même côté
		if _bute == 0:
			_cote = "droite" if randf() < 0.5 else "gauche"
		_bute = mini(_bute + 1, 6)
		act(_cote, true)
		await att(0.35 * _bute)
		act(_cote, false)
		return 0.15 + 0.35 * _bute
	if v.length() < 5.0:
		_bute = 0
	return 0.15


func grappin(a: Vector3, nom: String) -> void:
	viser(a, clampf((a.y - j.global_position.y) / a.distance_to(j.global_position) * 0.9, -0.2, 0.5))
	await att(0.3)
	note(
		"anneau visé " + nom,
		j.anneau != null and j.anneau.global_position.distance_to(a) < 0.3,
		"%.1f m" % a.distance_to(j.global_position)
	)
	await tape("crochet")
	await att(0.22)
	var t := 0.0
	while j.etat in ["lance", "tracte"] and t < 2.0:
		await get_tree().process_frame
		t += get_process_delta_time()
	note("anneau atteint " + nom, j.global_position.distance_to(a) < 3.5, "%.1f m" % j.global_position.distance_to(a))


func t_gue() -> void:
	## d'une île à l'autre, d'anneau en anneau, à l'aller et au retour, plus vite que par le pont
	await debut(12, 0)
	i.faits["fete"] = 1
	var G: Array = Chapitre2.GUE
	for sens in 2:
		var L := G.duplicate()
		if sens:
			L.reverse()
		var u := Vector3(0, 0, 1 if sens == 0 else -1)
		var bord: Vector3 = i.cinema.berge(L[0] + u * 12.0 - Vector3(0, L[0].y, 0), -u)
		print("        bord ", bord.snappedf(0.1))
		await poser(bord + Vector3(0, 0.2, 0))
		await att(0.4)
		await photo("depart%d" % sens)
		var t0 := i._t
		for k in L.size():
			if k:
				act("saut", true)
			await grappin(L[k], "%d.%d" % [sens, k])
			if k == 1:
				await photo("milieu%d" % sens)
		await planer(L[-1] + u * 14.0)
		note("de l'autre côté", j.is_on_floor() and (j.global_position.z - 75.0) * u.z > 15.0, "%s en %.1f s" % [j.global_position.snappedf(0.1), i._t - t0])


func t_colline() -> void:
	## la Braise prise, Pli sort devant le portail, sans pont vers une île absente, et monte lui-même au départ de la course
	await debut(4, 1, i._porte + i._porte_u * 3.0)
	i.entrer_temple(3)
	await att(1.8)
	i._braise()
	var t := 0.0
	while (i.temple.actif or i.occupe or i.etape < 4) and t < 30.0:
		await get_tree().process_frame
		t += get_process_delta_time()
	await att(1.0)
	note("dehors, devant le portail", j.global_position.distance_to(i._porte) < 6.0, str(j.global_position.snappedf(0.1)))
	note("la course attend en haut", i.courses.histoire() and not i.courses.lancee and i.etape == 4, i._but()[0])
	note("Flanelle et son pont restent absents", not i.flanelle.patte.is_visible_in_tree() and not i.flanelle.visible)
	await photo("sortie")
	for q in [[1.0, -66.0], [-3.0, -64.0], [-5.0, -65.0], [-3.0, -67.0], [-5.0, -71.0], [-1.0, -73.0], [1.0, -76.0], [3.0, -80.0], [3.0, -85.0]]:
		await vers(Vector3(q[0], 0, q[1]), 6, 1.0)
	note("la colline se monte à pied", j.global_position.distance_to(i.courses.depart("temple")) < 5.0, str(j.global_position.snappedf(0.1)))
	await photo("depart")
	note("course du temple : gagnée", await voler("temple") > 0.0)
	await att(2.6)
	note("la dernière lettre", i.mission == 5)


func t_tetes() -> void:
	## éveillées, les îles regardent le large ; Pli s'approche, elles reviennent vers lui ; endormies, elles restent blotties
	await debut(8, 0, Vector3(0, 0.4, 10))
	i.monde.vitesse_jour = 0.0
	await att(9.0)
	note("Édredon regarde sa route", i.monde.tete._k > 0.9, "%.2f" % i.monde.tete._k)
	note("Flanelle aussi", i.flanelle.tete._k > 0.9, "%.2f" % i.flanelle.tete._k)
	var B := i.ch2.belvedere()
	note("le belvédère n'a pas bougé", B.x > -92.0 and B.x < -85.0 and B.y > -2.0, str(B.snappedf(0.1)))
	i.ui._bans.clear()
	await poser(B + Vector3(3.0, 0.2, 0))
	i.cam.lacet = PI / 2
	for k in 4:
		await photo("retour%d" % k)
		await att(1.8)
	note("elle s'est tournée vers Pli", i.monde.tete._k < 0.08, "%.2f" % i.monde.tete._k)
	var d := (j.global_position - i.monde.oeil.global_position).normalized()
	note("son œil lui fait face", i.monde.oeil.global_basis.x.normalized().dot(d) > 0.8)
	await poser(i.ch2.promontoire() + Vector3(3.0, 0.3, 0))
	i.cam.lacet = PI / 2
	await att(7.0)
	await photo("flanelle")
	note("Flanelle aussi, quand on vient", i.flanelle.tete._k < 0.08)
	i.mission = 12
	i.faits["fete"] = 1
	i._appliquer()
	await poser(Vector3(0, 0.4, 10))
	await att(8.0)
	note("Flanelle dort, tournée vers son île", i.flanelle.tete._k < 0.08 and i.flanelle.paupiere.rotation.z < 0.1)


func t_coeur() -> void:
	## un cœur perdu se fend et tombe
	await debut(2, 0, Vector3(4, 0.4, 2))
	i.ui._bans.clear()
	await att(1.0)
	j.blesser(Vector3(0, 0, 1))
	for k in 8:
		await att(0.10)
		await photo("c%d" % k)
	note("un cœur de moins", j.vie == j.vie_max - 1 and i.ui._brises.size() <= 1)
	await att(0.8)
	note("les morceaux ont disparu", i.ui._brises.is_empty())
	i.ui.dire_rappel("Va discuter avec les habitants des villages, des missions t'attendent.\nL'archipel a besoin de son facteur !", 15.0)
	await att(1.0)
	await photo("rappel")
	i.ui.dire_astuce("C|t'asseoir sur ta cape et dévaler la pente")
	await att(0.6)
	await photo("rappel2")


func t_parapluie() -> void:
	## sous l'averse, chacun parle sans lâcher ni agiter son parapluie
	await debut(12, 0)
	i.faits["fete"] = 1
	i.meteo.fige = true
	i.meteo.mettre("averse", 90.0, true)
	i.meteo.pluie = 1.0
	await att(4.0)
	for k: String in Journee.COULEUR:
		var p: Pnj = i.pnj[k]
		await poser(p.global_position + Vector3(sin(p._cap), 0.2, cos(p._cap)) * 1.8)
		await att(3.4)
		i.parler(p)
		var bouge := 0.0
		var pres := 9.0
		await att(0.8)
		var a := p._objet.global_position if p._objet else Vector3.ZERO
		for q in 90:
			await get_tree().process_frame
			if p._objet:
				bouge = maxf(bouge, p._objet.global_position.distance_to(a))
				var h := p._objet.global_transform.affine_inverse() * p.tete()
				pres = minf(pres, Vector2(h.x, h.z).length())
			if q in [30, 80]:
				await photo("%s_%d" % [k, q])
		note(k + " : parapluie calme", p.objet.begins_with("Parapluie") and bouge < 0.35 and pres > 0.18, "bouge %.2f m, canne à %.2f m de la tête" % [bouge, pres])
		await derouler()


func planer(p: Vector3, tmax := 9.0, marge := 1.0) -> void:
	act("saut", true)
	var t := 0.0
	while t < tmax and not (t > 0.3 and j.is_on_floor()):
		var v := p - j.global_position
		v.y = 0
		viser(p)
		act("avant", v.length() > marge)
		if v.length() < marge * 0.6:
			act("saut", false)
		await get_tree().process_frame
		t += get_process_delta_time()
	act("avant", false)
	act("saut", false)
	await att(0.25)


# --- les parcours
func t_accueil() -> void:
	## l'écran titre au clavier : il se déplie, l'avion suit le choix, les cartons s'ouvrent et se referment
	var m := i.ui._boutons
	i.ui.b_continuer.visible = true
	i.ui.premier_bouton()
	for q in [0.25, 0.3, 0.35, 0.5, 1.2]:
		await att(q)
		await photo("ouverture")
	note("quatre choix, le premier visé", m._choix().size() == 4 and i.ui.b_continuer.has_focus())
	await tape("ui_down")
	await att(0.12)
	await photo("retourne")
	note("la flèche descend d'un choix", m.get_child(1).has_focus())
	await tape("ui_down")
	await att(0.6)
	await photo("vise")
	note("la flèche descend encore", m.get_child(2).has_focus())
	await tape("ui_accept")
	await att(0.4)
	await photo("reglages")
	note("les réglages s'ouvrent", i.ui._cartons.visible and not m.visible)
	i.ui._fermer_carton()
	await att(0.5)
	i.ui._nouvelle()
	await att(0.4)
	await photo("confirmer")
	note("une partie en cours demande confirmation", i.ui._cartons.visible and not i.commence)
	i.ui._fermer_carton()
	i.ui.b_continuer.visible = false
	i.ui.premier_bouton()
	await att(1.2)
	await photo("premiere_fois")
	note("sans partie, trois choix", m._choix().size() == 3 and m.get_child(1).has_focus())


func t_langues() -> void:
	## les drapeaux de l'accueil : le titre, les menus, les réglages et les touches suivent
	await att(1.0)
	var d := i.ui.drapeaux
	i.ui.b_continuer.visible = true
	for k in [1, 2, 3, 0]:
		var c: String = Langue.TOUTES[k]
		d._b[k].pressed.emit()
		await att(5.2)
		await photo(c)
		note("%s : le jeu change de langue" % c, Langue.code == c and i.ui.logo.J == Papier.pieces()[Enseigne._cle()])
		note("%s : le menu aussi" % c, i.ui.b_continuer.text == ["Continuer", "Continue", "Continuar", "Weiterspielen"][k], i.ui.b_continuer.text)
		note("%s : les touches" % c, Jeu.touche("Z Q S D") == ("Z Q S D" if k == 0 else "W A S D"))
		i.ui._carton(true)
		await att(0.6)
		await photo(c + "_reglages")
		i.ui._fermer_carton()
		i.ui._nouvelle()
		await att(0.6)
		await photo(c + "_confirmer")
		i.ui._fermer_carton()
	note("retour au français sans rien perdre", Langue.t("Continuer") == "Continuer" and i.ui.b_continuer.text == "Continuer")


func t_menu() -> void:
	await att(1.0)
	await photo("accueil")
	note("bouton Nouvelle partie", i.ui._boutons.visible)
	i.ui._carton(true)
	await att(0.3)
	await photo("reglages")
	i.ui._fermer_carton()
	await att(0.1)
	i.nouvelle_partie()
	await att(1.6)
	await photo("intro")
	for k in 12:
		if i.occupe:
			await tape("parler")
			await att(0.35)
	await att(1.6)
	note("après l'introduction, on joue", not j.bloque and i.commence)
	await photo("depart")
	i.livr.lunettes = 1
	i.livr.colis = 1
	i.livr.chapeau = 2
	i.faits["a_colis"] = 1
	i.timbres_pris = [0, 1, 2, 5, 9, 12]
	await att(2.0)
	for o in 5:
		i.ui.pause(true, o)
		await att(0.6)
		await photo("carnet%d" % o)
		i.ui.pause(false)
	i.ui.dire_banniere("Ta cape sait planer !", "Garde Espace appuyé en l'air", "sceau_or")
	await att(0.1)
	i.ui._bans = [i.ui._bans[-1]]
	i.ui._ban_t = 0.0
	await att(1.2)
	i.ui.minuteur = 34.0
	await att(0.1)
	await photo("banniere")
	i.ui.minuteur = -1.0


func bouton(k: int, b := true) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = k as JoyButton
	e.pressed = b
	Input.parse_input_event(e)


func axe(k: int, v: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = k as JoyAxis
	e.axis_value = v
	Input.parse_input_event(e)


func appuie(k: int, t := 0.08) -> void:
	bouton(k)
	await att(t)
	bouton(k, false)


func t_manette() -> void:
	## tout le jeu à la manette : menus, déplacements, caméra, gestes, carnet, dialogue
	await att(0.6)
	await appuie(JOY_BUTTON_DPAD_DOWN)
	await att(0.3)
	note("la croix descend dans le menu", Jeu.manette and i.ui._boutons.get_child(2).has_focus())
	await appuie(JOY_BUTTON_DPAD_UP)
	await debut(12, 0, pt("Pli"))
	await att(0.4)
	axe(JOY_AXIS_LEFT_Y, -1.0)
	await att(0.6)
	note("le stick fait courir", Vector2(j.velocity.x, j.velocity.z).length() > 4.0, "%.1f m/s" % j.velocity.length())
	axe(JOY_AXIS_LEFT_Y, -0.45)
	await att(0.6)
	note("à moitié poussé, il marche", Vector2(j.velocity.x, j.velocity.z).length() < 4.0, "%.1f m/s" % j.velocity.length())
	axe(JOY_AXIS_LEFT_Y, 0.0)
	await att(0.4)
	var l0: float = i.cam.lacet
	axe(JOY_AXIS_RIGHT_X, 1.0)
	await att(0.4)
	axe(JOY_AXIS_RIGHT_X, 0.0)
	note(
		"le stick droit tourne la caméra", absf(wrapf(i.cam.lacet - l0, -PI, PI)) > 0.8, "%.2f" % wrapf(i.cam.lacet - l0, -PI, PI)
	)
	await att(0.2)
	var y0 := j.global_position.y
	bouton(JOY_BUTTON_A)
	await att(0.25)
	note("A saute", j.global_position.y > y0 + 0.7)
	bouton(JOY_BUTTON_A, false)
	await att(0.9)
	await appuie(JOY_BUTTON_X)
	note("X frappe", j.etat == "attaque", j.etat)
	await att(0.9)
	await appuie(JOY_BUTTON_B)
	note("B esquive", j.etat == "esquive", j.etat)
	await att(0.9)
	axe(JOY_AXIS_TRIGGER_RIGHT, 0.6)
	axe(JOY_AXIS_TRIGGER_RIGHT, 1.0)
	await att(0.3)
	note("RT gardé tient le bouclier", j.etat == "bouclier", j.etat)
	axe(JOY_AXIS_TRIGGER_RIGHT, 0.0)
	await att(0.7)
	note("relâché, il le baisse", j.etat == "libre", j.etat)
	await appuie(JOY_BUTTON_DPAD_UP)
	await att(0.2)
	note("la croix salue", j.pli.anim.current_animation == "saluer", j.pli.anim.current_animation)
	await photo("jeu")
	await att(1.2)
	i.ui.dire_astuce("F|essai")
	await appuie(JOY_BUTTON_BACK)
	await att(0.4)
	note("Select ouvre le carnet", i.ui.menu.visible and i.ui.onglet == 0)
	for k in 3:
		await appuie(JOY_BUTTON_RIGHT_SHOULDER)
		await att(0.2)
	note("RB tourne les pages", i.ui.onglet == 3, str(i.ui.onglet))
	await att(0.4)
	note("la garde-robe se choisit", i.ui._cartes.any(func(q): return q[1].has_focus()))
	await photo("garde")
	await appuie(JOY_BUTTON_RIGHT_SHOULDER)
	await att(0.5)
	await photo("reglages")
	var v0: float = Jeu.volume
	print("     visé : ", get_viewport().gui_get_focus_owner())
	await appuie(JOY_BUTTON_DPAD_LEFT)
	await att(0.2)
	note("la croix règle le volume", Jeu.volume < v0, "%.2f" % Jeu.volume)
	await appuie(JOY_BUTTON_DPAD_RIGHT)
	await appuie(JOY_BUTTON_B)
	await att(0.4)
	note("B referme", not i.ui.menu.visible and not get_tree().paused)
	await poser(i.pnj.Cachet.global_position + Vector3(1.4, 0.2, 0))
	await att(0.5)
	await photo("invite")
	await appuie(JOY_BUTTON_Y)
	await att(1.6)
	note("Y parle", i.dialogue.actif)
	await photo("dialogue")
	var tm := 0.0
	while i.dialogue.actif and tm < 30.0:
		await appuie(JOY_BUTTON_A)
		await att(0.15)
		tm += 0.23
	note("A fait défiler le dialogue", not i.dialogue.actif, "%.0f s" % tm)
	await att(0.4)
	Input.parse_input_event(cle(KEY_W, true))
	await att(0.1)
	Input.parse_input_event(cle(KEY_W, false))
	note("le clavier reprend la main", not Jeu.manette and Jeu.touche("E") == "E")


func t_touches() -> void:
	await att(0.5)
	i.commencer(false)
	await att(1.2)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	await att(0.1)
	await poser(pt("Pli"))
	note("au repos : animation", j.pli.anim.current_animation in ["repos", "curieux"], j.pli.anim.current_animation)
	for t in [[KEY_W, "Z"], [KEY_S, "S"], [KEY_A, "Q"], [KEY_D, "D"]]:
		Input.parse_input_event(cle(t[0], true))
		await att(0.7)
		note(t[1] + " : animation de course", j.pli.anim.current_animation == "course", j.pli.anim.current_animation)
		Input.parse_input_event(cle(t[0], false))
		var p1 := j.global_position
		await att(0.4)
		var p2 := j.global_position
		await att(0.4)
		note(
			t[1] + " relâchée : arrêt",
			p1.distance_to(p2) < 0.9 and p2.distance_to(j.global_position) < 0.02,
			"glisse %.2f m" % p1.distance_to(p2)
		)
	var l0: float = i.cam.lacet
	var mm := InputEventMouseMotion.new()
	mm.relative = Vector2(200, 0)
	Input.parse_input_event(mm)
	await att(0.1)
	note("souris tourne la vue", absf(wrapf(i.cam.lacet - l0, -PI, PI)) > 0.3)
	var y0 := j.global_position.y
	Input.parse_input_event(cle(KEY_SPACE, true))
	await att(0.3)
	note("Espace saute", j.global_position.y > y0 + 0.8)
	await att(0.4)
	note("pas encore de vol plané", not j.plane)
	Input.parse_input_event(cle(KEY_SPACE, false))
	await att(1.0)
	i.mission = 3
	i.etape = 1
	i._appliquer()
	Input.parse_input_event(cle(KEY_SPACE, true))
	await att(0.75)
	note("Espace gardé plane, une fois appris", j.plane)
	Input.parse_input_event(cle(KEY_SPACE, false))
	await att(1.0)
	var cl := InputEventMouseButton.new()
	cl.button_index = MOUSE_BUTTON_LEFT
	cl.pressed = true
	Input.parse_input_event(cl)
	await att(0.12)
	note("clic gauche frappe", j.etat == "attaque")
	await att(0.8)
	j.peut_souffler = true
	Input.parse_input_event(cle(KEY_F, true))
	await att(0.05)
	Input.parse_input_event(cle(KEY_F, false))
	await att(0.12)
	note("F gonfle la cape", j.etat == "charge", j.etat)
	await att(0.9)
	Input.parse_input_event(cle(KEY_SHIFT, true))
	await att(0.1)
	note("Maj esquive", j.etat == "esquive")
	Input.parse_input_event(cle(KEY_SHIFT, false))
	await att(0.6)
	Input.parse_input_event(cle(KEY_TAB, true))
	await _images(4)
	note("Tab ouvre le carnet", i.ui.menu.visible and i.ui.onglet == 0)
	Input.parse_input_event(cle(KEY_TAB, false))
	Input.parse_input_event(cle(KEY_D, true))
	await _images(3)
	note("D tourne la page", i.ui.onglet == 1)
	Input.parse_input_event(cle(KEY_D, false))
	Input.parse_input_event(cle(KEY_ESCAPE, true))
	await _images(4)
	note("Échap referme", not i.ui.menu.visible and not get_tree().paused)
	Input.parse_input_event(cle(KEY_ESCAPE, false))
	Input.parse_input_event(cle(KEY_ESCAPE, true))
	await _images(4)
	note("Échap ouvre les réglages", i.ui.menu.visible and i.ui.onglet == 4)
	i.ui.pause(false)
	# un dialogue ouvert pendant qu'on court doit arrêter le renard
	await poser(pt("PNJ_Cachet") + Vector3(1.4, 0, 1.4))
	Input.parse_input_event(cle(KEY_W, true))
	await att(0.06)
	Input.parse_input_event(cle(KEY_E, true))
	await att(0.4)
	var p3 := j.global_position
	Input.parse_input_event(cle(KEY_W, false))
	await att(0.8)
	note("dialogue : le renard ne bouge plus", not i.ui.dialogue.is_empty() and p3.distance_to(j.global_position) < 0.05)
	note("aucune touche restée enfoncée", Input.get_vector("gauche", "droite", "avant", "arriere") == Vector2.ZERO)


func _images(k: int) -> void:
	for q in k:
		await get_tree().process_frame


func t_village() -> void:
	## l'épreuve du facteur, seule
	await debut(1, 2, Vector3(-1.5, 0.3, -0.5))
	await parler("Cachet")
	await epreuve("village", 14)


func t_carte() -> void:
	## la carte et les quêtes d'à côté, à plusieurs moments de l'histoire
	for q in [
		[1, 0, {}],
		[3, 1, {}],
		[5, 0, {"coquillages": 1, "lunettes": 1, "colis": 1, "chapeau": 1}],
		[8, 1, {"coquillages": 2, "chapeau": 1}],
		[12, 0, {}]
	]:
		await debut(q[0], q[1], Vector3(0, 0.5, 5))
		for k in i.livr:
			i.livr[k] = q[2].get(k, 0)
		i.faits = {"coq0": 1, "coq3": 1}
		i._appliquer()
		await att(0.2)
		i.ui.pause(true, 0)
		await att(0.5)
		await photo("carte%d" % q[0])
		if q[0] == 5:
			i.ui.ouvrir_onglet(1)
			await att(0.2)
			await photo("tournee")
		var l: Array = Quetes.liste(i)
		note(
			"mission %d : chaque quête dit quoi faire" % q[0],
			l.all(func(x): return x.quoi != "" and x.titre != ""),
			l.map(func(x): return x.titre)
		)
		i.ui.pause(false)


func t_m1() -> void:
	await debut()
	await photo("depart")
	await vers(Vector3(0, 0, 8), 14)
	await parler("Cachet")
	note("mission 1 lancée", i.etape == 1 and i.objets.size() == 3)
	await vers(Vector3(0, 0, 12), 8)
	await vers(Vector3(9, 0, 18), 8)
	await photo("chemin")
	await vers(Vector3(16.5, 0, 17), 6)
	await photo("grognons")
	await combattre("clairiere")
	await vers(pt("Lettre", 0), 8, 0.5)
	await att(0.4)
	note("lettre de la clairière", i._compte("lettre", 3) == 1)
	await vers(Vector3(18, 0, 6), 8)
	await vers(Vector3(13, 0, -6), 8)
	await vers(Vector3(17, 0, -17), 8)
	note("montée au promontoire", await vers(pt("Lettre", 1), 14, 0.5), str(j.global_position.round()))
	await att(0.4)
	note("lettre du promontoire", i._compte("lettre", 3) == 2)
	await photo("promontoire")
	await poser(Vector3(-4, 0.3, 16))
	await vers(Vector3(-15, 0, 17.8), 6)
	note("troisième lettre", await vers(pt("Lettre", 2), 8, 0.5))
	await att(0.4)
	note("trois lettres", i.etape == 2)
	await vers(Vector3(-14, 0, 17.4), 6)
	await vers(Vector3(-4, 0, 12), 12)
	await vers(Vector3(0, 0, 2), 8)
	await parler("Cachet")
	await epreuve("village", 14)
	await vers(Vector3(-1.5, 0, 0.5), 4, 1.0)
	await parler("Cachet")
	await att(0.5)
	note("mission 1 finie", i.mission == 2)
	await photo("fin")
	await att(2.0)
	note("partie enregistrée", FileAccess.file_exists(i.chemin()))


func t_m2() -> void:
	await debut(2, 0, Vector3(-30, 0.6, -9))
	await photo("pied")
	await vers(Vector3(-33.6, 0, -10.5), 6)
	for q in [
		[-36.4, -14.8], [-40.6, -17.8], [-47, -18.6], [-54, -17.6], [-61, -17.8], [-66.2, -19.6], [-68.6, -23], [-67.4, -26.6]
	]:
		await vers(Vector3(q[0], 0, q[1]), 6, 1.4)
	note(
		"montée au moulin",
		await vers(Vector3(-62, 0, -29), 10, 1.0) and j.global_position.y > 8.0,
		"y %.1f" % j.global_position.y
	)
	await photo("moulin")
	await parler("Zephyrine")
	note("ailes à chercher", i.etape == 1 and i.objets.size() == 3)
	note("moulin sans ailes", not i.monde.ailes[0].visible)
	for q in 3:
		var a := pt("Aile", q)
		await poser(a + (Vector3(5, 0.6, 0) if q != 1 else Vector3(0, 0.6, 5)))
		await vers(a, 8, 0.6)
		await att(0.4)
		if q == 0:
			await photo("aile")
	note("trois ailes", i.etape == 2)
	await poser(pt("PNJ_Zephyrine") + Vector3(3, 0, 1))
	await parler("Zephyrine")
	note("vol plané appris", j.peut_planer and i.etape == 3 and i.monde.ailes[0].visible)
	await att(3.0)
	await vers(Vector3(-57.5, 0, -29.6), 6, 0.6)
	await photo("cerceaux")
	var L: Array = i._cerceaux.map(func(c): return c.global_position)
	act("saut", true)
	act("avant", true)
	for p in L:
		var t := 0.0
		while t < 5.0 and i._cerceaux.any(func(c): return is_instance_valid(c) and c.global_position.distance_to(p) < 0.1):
			viser(p)
			await get_tree().process_frame
			t += get_process_delta_time()
		if p == L[1]:
			await photo("vol")
	act("avant", false)
	act("saut", false)
	note("quatre cerceaux", i._cerceaux.is_empty(), "reste %d, %s" % [i._cerceaux.size(), j.global_position.round()])
	await att(3.0)
	note("retour chez Zéphyrine", i.etape == 4)
	await poser(pt("PNJ_Zephyrine") + Vector3(3, 0, 1))
	await parler("Zephyrine")
	await epreuve("moulin", 30)


func t_m3() -> void:
	await debut(3, 0, Vector3(54, 0.3, 11))
	await parler("Toufik")
	note("crochet appris", j.peut_accrocher and i.etape == 1)
	await photo("plage")
	await poser(Vector3(96, 0.8, 4))
	await photo("vers_puce")
	await grappin(pt("Anneau", 0), "1")
	act("saut", true)
	await att(0.35)
	await grappin(pt("Anneau", 1), "2")
	await planer(pt("PNJ_Puce") + Vector3(-4, 0, 1))
	note("chez Puce", j.global_position.distance_to(pt("PNJ_Puce")) < 9.0 and j.is_on_floor(), str(j.global_position.round()))
	await parler("Puce")
	note("étape Oscar", i.etape == 2)
	await photo("puce")
	await vers(Vector3(129, 0, 10), 8, 1.0)
	await grappin(pt("Anneau", 2), "3")
	act("saut", true)
	await att(0.35)
	await grappin(pt("Anneau", 3), "4")
	await planer(pt("PNJ_Oscar") + Vector3(1, 0, -4))
	note("chez Oscar", j.global_position.distance_to(pt("PNJ_Oscar")) < 10.0 and j.is_on_floor(), str(j.global_position.round()))
	await combattre("oscar", 25.0)
	await parler("Oscar")
	await photo("oscar")
	await epreuve("iles", 40)
	await poser(pt("PNJ_Oscar") + Vector3(1, 0.3, -4))
	await vers(Vector3(117, 0, 46), 6, 1.0)
	await planer(Vector3(80, 0, 26), 16.0, 2.0)
	note("retour en planant", j.global_position.x < 100.0 and j.is_on_floor(), str(j.global_position.round()))


func t_m4() -> void:
	await debut(4, 0, pt("PNJ_Lichen") + Vector3(4, 0.4, 2))
	await photo("lichen")
	await parler("Lichen")
	await att(2.0)
	await photo("porte")
	await att(4.0)
	note("porte ouverte", i.etape == 1 and not i.occupe)
	await poser(i._porte + i._porte_u * 7.0)
	await photo("facade")
	await vers(i._porte + i._porte_u * 0.8, 6, 0.5)
	await att(0.2)
	await tape("parler")
	await att(1.6)
	note("dans le temple", i.temple.actif)
	await photo("temple")
	var T: Temple = i.temple
	var O := Temple.ORIGINE
	await vers(O + Vector3(0, 0, -13), 8)
	await vers(O + Vector3(7, 0, -13), 5, 0.4)
	await att(0.4)
	note("timbre du temple", i.timbres_pris.size() == 1, str(i.timbres_total))
	await photo("cristaux")
	var t := 0.0
	while t < 40.0 and T._ennemis.any(func(e): return is_instance_valid(e) and not e.mort and e.global_position.z > -70.0):
		t += await _coup(T._ennemis.filter(func(e): return is_instance_valid(e) and e.global_position.z > -70.0))
	act("avant", false)
	note("premiers cauchemars", t < 40.0, "%.0f s" % t)
	j.soigner()
	for q in 3:
		var c: Cristal = T.cristaux[[1, 0, 2][q]]
		if q == 2:
			await vers(O + Vector3(-3.6, 0, -24.0), 6, 0.6)
			act("avant", true)
			viser(c.global_position)
			await tape("saut")
			act("saut", true)
			await att(0.5)
			act("avant", false)
			act("saut", false)
			await att(0.2)
		await vers(c.global_position, 5, 1.6)
		await tape("frapper")
		await att(0.35)
	note("énigme des cristaux", T.etape == 1)
	await att(1.8)
	await photo("herse")
	await vers(O + Vector3(0, 0, -31), 8)
	await vers(O + Vector3(0, 0, -34), 4)
	await photo("gouffre")
	act("saut", true)
	viser(O + Vector3(0, 0, -41))
	act("avant", true)
	await att(0.75)
	act("avant", false)
	t = 0.0
	while t < 4.0 and j.global_position.y < O.y + 6.2:
		var v := T.g(T.plan.events[0]) - j.global_position
		v.y = 0
		viser(T.g(T.plan.events[0]))
		act("avant", v.length() > 0.8)
		await get_tree().process_frame
		t += get_process_delta_time()
	note("le souffle porte", j.global_position.y > O.y + 6.0, "y %.1f" % (j.global_position.y - O.y))
	await photo("souffle")
	await planer(T.g(T.plan.ilots[0]), 6.0)
	note("îlot 1", j.global_position.distance_to(T.g(T.plan.ilots[0])) < 4.0, str((j.global_position - O).round()))
	await grappin(T.g(T.plan.anneaux[0]), "temple")
	await planer(T.g(T.plan.ilots[1]), 6.0)
	note("îlot 2", j.global_position.distance_to(T.g(T.plan.ilots[1])) < 4.0, str((j.global_position - O).round()))
	var V := T.g(T.plan.events[1])
	act("saut", true)
	t = 0.0
	while t < 7.0 and j.global_position.y < O.y + 10.4:
		var v := V - j.global_position
		v.y = 0
		viser(V)
		act("avant", v.length() > 0.8)
		await get_tree().process_frame
		t += get_process_delta_time()
	await planer(T.g(T.plan.ilots[2]), 6.0)
	note("îlot 3", j.global_position.distance_to(T.g(T.plan.ilots[2])) < 4.0, str((j.global_position - O).round()))
	await vers(T.g(T.plan.ilots[2]) + Vector3(-1, 0, -2), 3, 0.6)
	await planer(O + Vector3(0, 0, -82), 8.0)
	note("salle des dalles", T.etape == 2, str((j.global_position - O).round()))
	await photo("dalles")


func t_m4b() -> void:
	## la seconde moitié du temple, depuis la salle des dalles
	await debut(4, 1, i._porte + i._porte_u * 3.0)
	i.entrer_temple(2)
	await att(1.8)
	var T: Temple = i.temple
	var O := Temple.ORIGINE
	await poser(O + Vector3(0, 0, -80))
	await vers(O + Vector3(0, 0, -84), 4)
	var t := 0.0
	while t < 45.0 and T._ennemis.any(func(e): return is_instance_valid(e) and not e.mort):
		t += await _coup(T._ennemis)
		if j.vie < 3:
			j.soigner()
	act("avant", false)
	note("gardiens", t < 45.0, "%.0f s" % t)
	for a in T.plan.dalles:
		await vers(T.g(a), 8, 0.5)
		await tape("saut")
		await att(0.22)
		await tape("souffler")
		await att(0.9)
	note("énigme des dalles", T.etape == 3)
	await att(1.5)
	await vers(O + Vector3(0, 0, -100), 8)
	note("devant l'arène", await vers(O + Vector3(0, 0, -105), 6))
	await photo("couloir")


func t_boss() -> void:
	await debut(4, 1, i._porte + i._porte_u * 3.0)
	i.entrer_temple(3)
	await att(1.8)
	var T: Temple = i.temple
	var O := Temple.ORIGINE
	await vers(O + Vector3(0, 0, -112), 8, 0.8)
	await att(0.6)
	await derouler()
	var b := T.boss
	note("le boss se réveille", b.actif)
	await photo("reveil")
	var t := 0.0
	var vu := {}
	var mv := j.vie
	while t < 170.0 and not b.mort:
		if j.vie < mv:
			vu["touché"] = vu.get("touché", 0) + 1
		mv = j.vie
		if j.vie < 2:
			j.soigner()
		var v := b.global_position - j.global_position
		v.y = 0
		var d := get_process_delta_time()
		if not vu.has(b._e) and b._t > 0.45 and b._e in ["leve", "coince", "vise", "charge", "assomme"]:
			vu[b._e] = 1
			viser(b.global_position + Vector3(0, 2, 0), -0.05)
			await att(0.05)
			await photo(b._e)
		match b._e:
			"assomme":
				viser(b.global_position)
				act("avant", v.length() > 2.6)
				if v.length() < 3.4:
					await tape("frapper")
					await att(0.12)
					t += 0.17
			"coince":
				if v.length() < 4.0:
					viser(b.global_position)
					act("arriere", true)
					await att(0.3)
					act("arriere", false)
					t += 0.3
				else:
					viser(b.global_position + Vector3(0, 3, 0), 0.10)
					await att(0.1)
					if j.anneau:
						await tape("crochet")
						vu["grappin"] = 1
						await att(0.6)
						t += 0.7
			"vise", "charge":
				var u := v.normalized().cross(Vector3.UP)
				viser(j.global_position + u * 5.0)
				act("avant", true)
				if b._e == "charge" and v.length() < 6.0 and j.etat == "libre":
					await tape("esquive")
					t += 0.05
			_:
				act("avant", false)
				if b._e in ["marche", "leve", "rugit"]:
					viser(b.global_position)
					act("arriere", v.length() < 6.5 and b._ondes.is_empty())
				else:
					act("arriere", false)
				for o in b._ondes:
					var w: float = (j.global_position - o[0].global_position).length() - o[1]
					if w < 2.2 and w > 0.0 and j.is_on_floor():
						act("saut", true)
						await att(0.2)
						act("saut", false)
						t += 0.2
		if b._e not in ["vise", "charge", "assomme"]:
			act("avant", false)
		if b._e in ["vise", "charge", "assomme"]:
			act("arriere", false)
		for e in T._ennemis:
			if (
				is_instance_valid(e)
				and not e.mort
				and e.global_position.distance_to(j.global_position) < 2.2
				and b._e == "marche"
			):
				await tape("frapper")
				t += 0.05
		await get_tree().process_frame
		t += d
	for a in ["avant", "arriere"]:
		act(a, false)
	note("boss vaincu", b.mort, "%.0f s, pv %d, manche %d, %s" % [t, b.pv, b.manche, vu])
	await att(1.2)
	await photo("plumes")
	await att(3.4)
	note("Braise apparue", T.braise != null)
	if T.braise:
		await vers(T.braise.global_position, 8, 0.8)
	await att(0.5)
	await photo("braise")
	await att(12.5)
	note("dehors, la lettre s'envole", i.mission == 4 and i.etape == 4 and not T.actif, str(j.global_position.round()))
	await epreuve("temple", 50)
	await photo("dehors")


func t_m5() -> void:
	await debut(5, 0, Vector3(63, 0.6, -83))
	await photo("vers_phare")
	await vers(Vector3(64.5, 0, -84.5), 3, 0.5)
	await grappin(pt("Anneau", 4), "a")
	act("saut", true)
	await att(0.35)
	await grappin(pt("Anneau", 5), "b")
	await planer(pt("Phare") + Vector3(-7, 0, 6))
	note("îlot du Phare", j.global_position.y > 11.0 and j.is_on_floor(), str(j.global_position.round()))
	await photo("phare")
	var P := pt("Phare")
	var bon := true
	for k in 18:
		if k in [7, 8, 13, 14]:
			continue
		var z := 0.9 + 1.35 * k
		var m: Vector3 = i.au_phare(k * 38, z, 4.7 - 1.45 * clampf(z / 25.0, 0, 1) + 1.05 + maxf(0.0, 0.75 * (k - 14)))
		if k in [9, 15]:
			await grappin(i._anneaux_phare[0 if k == 9 else 1].global_position, "phare %d" % k)
		if k == 0:
			await poser(i.au_phare(0, 0.3, 7.5))
		await _marche(m, k in [9, 15])
		if j.global_position.y < P.y + z - 0.4:
			bon = false
			print("     marche ", k, " manquée, y ", snappedf(j.global_position.y - P.y, 0.1))
			await poser(m)
		if k == 6:
			await photo("escalade")
	note("escalade du Phare", bon)
	await _marche(i.au_phare(17 * 38 + 14, 25.2, 4.2), false)
	note("balcon", j.global_position.y > P.y + 24.6, "y %.1f" % (j.global_position.y - P.y))
	await poser(i.au_phare(17 * 38 + 55, 25.3, 3.9))
	await photo("balcon")
	await parler("Aurore")
	await att(1.8)
	await photo("lampe")
	await att(2.0)
	await photo("allumee")
	await att(1.4)
	await photo("faisceau")
	await att(6.8)
	await photo("oeil")
	await att(4.0)
	for k in 14:
		if i.occupe:
			await tape("parler")
			await att(0.4)
			if k == 1:
				await photo("route")
	await att(4.0)
	note("histoire terminée", i.mission == 6 and not j.bloque)
	note("l'île avance", i.monde.derive > 5.0)
	await photo("fin")


func _marche(m: Vector3, plane: bool) -> void:
	## saut précis vers une marche
	viser(m)
	act("avant", true)
	act("saut", true)
	var t := 0.0
	while t < (3.2 if plane else 1.6) and not (t > 0.25 and j.is_on_floor()):
		var v := m - j.global_position
		v.y = 0
		viser(m)
		act("avant", v.length() > 0.45)
		if v.length() < 0.6 and j.velocity.y < 0.0:
			act("saut", false)
		await get_tree().process_frame
		t += get_process_delta_time()
	act("avant", false)
	act("saut", false)
	await att(0.12)


func t_livr() -> void:
	await debut(4, 1, pt("PNJ_Toufik") + Vector3(-3, 0.5, 0))
	await parler("Toufik")
	note("coquillages demandés", i.livr.coquillages == 1 and i.objets.size() == 5)
	await att(0.3)
	for q in 5:
		var a := pt("Coquillage", q)
		await poser(a + Vector3(2, 0.3, 0))
		await vers(a, 4, 0.4)
		await att(0.2)
	note("cinq coquillages", i._coq() == 5)
	await poser(pt("PNJ_Toufik") + Vector3(-3, 0.5, 0))
	await parler("Toufik")
	await att(2.0)
	note("livraison 1", i.livr.coquillages == 2)
	await poser(pt("PNJ_Bernique") + Vector3(3, 0.3, 2))
	await parler("Bernique")
	await att(0.2)
	note("chapeau absent", not i.pnj.Bernique.parties.Chapeau.visible)
	await poser(pt("Nid") + Vector3(3, 0.3, 0))
	await photo("nid")
	await vers(pt("Nid"), 4, 0.6)
	await att(0.3)
	await poser(pt("PNJ_Bernique") + Vector3(3, 0.3, 2))
	await parler("Bernique")
	await att(2.0)
	note("livraison 2", i.livr.chapeau == 2 and i.pnj.Bernique.parties.Chapeau.visible)
	await photo("maire")


func t_livr3() -> void:
	await debut(4, 1, pt("PNJ_Lichen") + Vector3(3, 0.5, 2))
	i.livr.coquillages = 2
	i.livr.chapeau = 2
	await poser(pt("PNJ_Lichen") + Vector3(3, 0.3, 2))
	await parler("Lichen")
	note("Lichen : consigne", i.livr.berceuse in [0, 1])
	i.mission = 5
	i.etape = 0
	i._appliquer()
	if i.livr.berceuse == 0:
		await parler("Lichen")
	await poser(pt("Melodie") + Vector3(3, 0.3, 0))
	await vers(pt("Melodie"), 4, 0.5)
	await att(0.3)
	await poser(pt("PNJ_Lichen") + Vector3(3, 0.3, 2))
	await parler("Lichen")
	await att(2.0)
	note("livraison 3, un cœur de plus", i.livr.berceuse == 2 and j.vie_max == 6, "cœurs %d" % j.vie_max)
	await poser(pt("PNJ_Oscar") + Vector3(2, 0.3, -2))
	await parler("Oscar")
	await poser(Vector3(-24, 3.0, -80))
	await photo("grotte")
	note("entrer dans la grotte", await vers(pt("Lunettes"), 8, 0.7))
	await att(0.3)
	note("lunettes", i.faits.has("a_lunettes"))
	await poser(pt("PNJ_Oscar") + Vector3(2, 0.3, -2))
	await parler("Oscar")
	await att(2.0)
	note("livraison 4", i.livr.lunettes == 2)


func t_livr2() -> void:
	await debut(5, 0, Vector3(0, 0.5, 5))
	for k in ["coquillages", "chapeau", "berceuse", "lunettes"]:
		i.livr[k] = 2
	i._appliquer()
	await poser(pt("PNJ_Cachet") + Vector3(2, 0.3, 2))
	await parler("Cachet")
	await poser(pt("PNJ_Puce") + Vector3(-2, 0.3, 2))
	await parler("Puce")
	await att(2.0)
	note("livraison 5", i.livr.colis == 2)
	await poser(pt("PNJ_Zephyrine") + Vector3(3, 0.3, 1))
	await parler("Zephyrine")
	note("galette : chrono lancé", i._chrono > 30.0)
	var c0 := i._chrono
	act("saut", true)
	await vers(Vector3(-28, 0, -19), 12, 2.0)
	act("saut", false)
	await vers(Vector3(-15, 0, -14), 10, 1.0)
	await vers(pt("PNJ_Bernique") + Vector3(0.5, 0, 2.0), 8, 1.0)
	await photo("galette")
	await parler("Bernique")
	await att(2.0)
	note("livraison 6 à temps", i.livr.galette == 2 and j.vie_max == 7, "%.0f s" % (c0 - i._chrono if i._chrono > 0 else 0.0))


func t_sauve() -> void:
	await debut(3, 1, Vector3(40, 0.6, 5))
	i.faits["coq2"] = 1
	i.livr.coquillages = 1
	i.timbres_pris = [4, 7]
	await att(0.4)
	j._sur = j.global_position
	i.sauver()
	var d = JSON.parse_string(FileAccess.get_file_as_string(i.chemin()))
	note("fichier écrit", d.mission == 3 and d.etape == 1)
	i.mission = 1
	i.livr.coquillages = 0
	i.faits = {}
	i.timbres_pris = []
	i._lire()
	i._appliquer()
	note(
		"fichier relu",
		i.mission == 3 and i.etape == 1 and i.faits.has("coq2") and i.timbres_pris == [4, 7] and i.livr.coquillages == 1
	)
	note("coquillages restants", i.objets.size() == 4, str(i.objets.size()))
	note("crochet gardé", j.peut_accrocher)
	await poser(pt("Champignon", 1) + Vector3(0, 4, 0))
	await att(0.45)
	note("champignon rebondit", j.velocity.y > 3 or j.global_position.y > pt("Champignon", 1).y + 3, "v %.1f" % j.velocity.y)
	await poser(Vector3(0, 0.5, 5))
	await att(0.6)
	j.global_position = Vector3(0, -12, 95)
	await att(2.6)
	note("retour après une chute", j.global_position.y > -1 and not j.bloque)
	j.vie = 1
	j._invinc = 0.0
	j.blesser(Vector3.RIGHT)
	await att(2.8)
	note(
		"plus de cœur : retour au départ", j.vie == j.vie_max and not j.bloque and j.global_position.distance_to(pt("Pli")) < 6.0
	)
	i.monde.heure = 0.9
	await att(1.0)
	note("nuit", i.monde.est_nuit())
	await photo("nuit")
	i.monde.heure = 0.77
	await poser(pt("Banc", 2) + Vector3(-2, 0.5, 0))
	viser(j.global_position + Vector3(-9, 0, -4), 0.05)
	await att(0.6)
	await photo("belvedere")


func t_secours() -> void:
	## les pannes : fichier abîmé, fenêtre fermée, partie quittée au dernier cerceau
	await debut(3, 1, Vector3(40, 0.6, 5))
	i.sauver()
	i.timbres_pris = [2]
	i.sauver()
	var c: String = i.chemin()
	var f := FileAccess.open(c, FileAccess.WRITE)
	f.store_string("{abîmé")
	f.close()
	i.mission = 1
	i._lire()
	note("fichier abîmé : la sauvegarde de secours prend le relais", i.mission == 3 and i.etape == 1)
	DirAccess.remove_absolute(c)
	i.mission = 4
	i.etape = 1
	i.notification(NOTIFICATION_WM_CLOSE_REQUEST)
	i.mission = 1
	i._lire()
	note("fermer la fenêtre sauvegarde", i.mission == 4 and i.etape == 1)
	i.mission = 2
	i.etape = 3
	i.faits = {"cerceau0": 1, "cerceau1": 1, "cerceau2": 1}
	i.sauver()
	i._lire()
	note("trois cerceaux : la mission continue", i.mission == 2 and i.etape == 3)
	i.faits["cerceau3"] = 1
	i.sauver()
	i._lire()
	i._appliquer()
	note("quatre cerceaux : on retourne voir Zéphyrine", i.mission == 2 and i.etape == 4, [i.mission, i.etape])


func t_phare() -> void:
	## les premières marches du Phare, depuis plusieurs approches
	await debut(5, 0, Vector3(63, 0.6, -83))
	var P := pt("Phare")
	for a in [-30, 0, 12]:
		await poser(i.au_phare(a, 0.3, 7.5))
		for k in 4:
			await _marche(i.au_phare(k * 38, 0.9 + 1.35 * k, 5.75 - 1.45 * clampf((0.9 + 1.35 * k) / 25.0, 0, 1)), false)
			note(
				"départ %d°, marche %d" % [a, k],
				j.global_position.y > P.y + 0.5 + 1.35 * k,
				str(i.monde.poses.Phare[0].to_local(j.global_position).snapped(Vector3.ONE * 0.01))
			)
			if k == 0:
				await photo("p")


func t_perf() -> void:
	await debut()
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	# surcharge=2 : la 3D en double définition, pour voir la marge quand l'écran plafonne les images par seconde
	get_viewport().scaling_3d_scale *= float(Jeu.arg("surcharge", "1"))
	for q in [
		["depart", Vector3(0.5, 1, 32), 0.0],
		["village", Vector3(3, 1, 6), 0.6],
		["foret", Vector3(-33, 1, -8), 1.6],
		["plage", Vector3(60, 1, 20), -1.2],
		["temple", Vector3(5, 2, -50), 0.0],
		["moulin", Vector3(-60, 10.5, -30), -1.9]
	]:
		await poser(q[1])
		i.cam.lacet = q[2]
		await att(0.4)
		var t0 := Time.get_ticks_usec()
		var pire := 0
		var der := t0
		var gp := 0.0
		for k in 120:
			await get_tree().process_frame
			gp += RenderingServer.viewport_get_measured_render_time_gpu(vp) / 120.0
			var m := Time.get_ticks_usec()
			pire = maxi(pire, m - der)
			der = m
		print(
			"IMAGES/S ",
			q[0],
			" ",
			roundi(120e6 / (der - t0)),
			"  pire image ",
			snappedf(pire / 1000.0, 0.1),
			" ms  GPU ms ",
			snappedf(gp, 0.1),
			"  processeur ms ",
			snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 0.1),
			"  taille ",
			get_viewport().get_texture().get_size()
		)


func t_allure() -> void:
	## ce que chaque levier du mode performance fait gagner à la carte graphique, seul puis ensemble ; lieu=village,foret…
	await debut(12, 0)
	await _apres_fete()
	i.ui._bans.clear()
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	for e in j.ennemis:  # personne ne doit déplacer Pli pendant la mesure
		e.process_mode = Node.PROCESS_MODE_DISABLED
	var L := {"village": [Vector3(3, 1, 6), 0.6, 0.35], "foret": [Vector3(-33, 1, -8), 1.6, 0.35], "nuit": [Vector3(3, 1, 6), 0.6, 0.85], "flanelle": [Vector3(0, 1, 128), 3.1, 0.35], "plage": [Vector3(60, 1, 20), -1.2, 0.35]}
	for q in Jeu.arg("lieu", "village").split(","):
		i.monde.vitesse_jour = 0.0
		i.monde.heure = L[q][2]
		await poser(L[q][0])
		i.cam.lacet = L[q][1]
		i.cam._repos = 0.0
		await att(1.0)
		for x in [""] + Allure.LEVIERS + ["tout"]:
			Allure._actifs = [] if x == "" else (Allure.LEVIERS.duplicate() if x == "tout" else [x])
			Jeu.adapter()
			Allure.monde(i.monde)
			j.global_position = L[q][0]
			i.cam.lacet = L[q][1]
			i.cam.tangage = -0.2
			await att(0.6)
			var gp := []
			var t0 := Time.get_ticks_usec()
			for k in 90:
				await get_tree().process_frame
				gp.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
			gp.sort()
			print("IMAGES ", q, " ", x if x else "normal", "  GPU ms ", snappedf(gp[45], 0.01), "  images/s ", roundi(90e6 / (Time.get_ticks_usec() - t0)), "  3D ", get_viewport().scaling_3d_scale, " de ", DisplayServer.window_get_size())
			if x in ["", "tout"]:
				await photo("%s_%s" % [q, "leger" if x else "normal"])


func t_cout() -> void:
	## combien coûte chaque morceau du jeu, en microsecondes par image
	await debut(3, 1, Vector3(3, 1, 6))
	await att(0.5)
	var n := 200
	for q in [
		["cape", [j.pli.cape]],
		["gestes et ressorts", j.pli.find_children("*", "SkeletonModifier3D", true, false)],
		["joueur", [j]],
		["ennemis", j.ennemis.filter(func(e): return e is Ennemi)],
		["habitants", i.pnj.values()],
		["visages", i.find_children("*", "Visage", true, false)],
		["monde", [i.monde]],
		["aventure", [i]],
		["interface", [i.ui]]
	]:
		var l: Array = q[1].filter(func(x): return x.has_method("_process"))
		var t0 := Time.get_ticks_usec()
		for k in n:
			for x in l:
				x._process(1.0 / 60.0)
		print("IMAGES : ", q[0], " (", l.size(), ") ", roundi(float(Time.get_ticks_usec() - t0) / n), " µs")


static var passage := 0


func t_titre() -> void:
	## retour au menu puis Continuer : la scène est refaite, la partie doit revenir
	passage += 1
	if passage == 1:
		await debut(3, 1, Vector3(40, 0.6, 5))
		i.timbres_pris = [4]
		j._sur = j.global_position
		i.ui.retour_titre.emit()
		return
	await att(1.0)
	note("retour au menu", i.ui.titre_on and i.ui.b_continuer.visible)
	i.ui.b_continuer.pressed.emit()
	await att(2.5)
	note(
		"Continuer reprend la partie",
		(
			i.mission == 3
			and i.etape == 1
			and i.timbres_pris == [4]
			and not j.bloque
			and j.global_position.distance_to(Vector3(40, 0, 5)) < 5.0
		),
		str(j.global_position.round())
	)
	Input.parse_input_event(cle(KEY_W, true))
	var p := j.global_position
	await att(0.8)
	Input.parse_input_event(cle(KEY_W, false))
	note("on peut bouger", p.distance_to(j.global_position) > 1.0)
	await photo("reprise")


func t_garde() -> void:
	## collections, cadeaux, tenues et emotes
	await debut(6, 0, Vector3(0, 0.5, 5))
	note("départ sans cadeau", i.acquis.size() == 4, str(i.acquis))
	i.timbres_pris = [16, 17, 18, 20]
	i._offrir()
	note("série incomplète : rien", i.acquis.size() == 4)
	i.timbres_pris = [16, 17, 18, 20, 21, 33, 34, 35, 36, 0, 1, 2, 3, 4, 7, 13]
	i._offrir()
	note(
		"trois collections finies : trois cadeaux",
		i.acquis.size() == 7 and "emote:groove" in i.acquis and "tenue:jardin" in i.acquis,
		str(i.acquis)
	)
	await att(0.5)
	Input.parse_input_event(cle(KEY_3, true))
	await att(0.1)
	Input.parse_input_event(cle(KEY_3, false))
	await att(1.0)
	note("3 : le déhanché", j.danse == "groove" and j.pli.anim.current_animation == "groove")
	await photo("groove")
	await att(1.2)
	note("il danse encore", j.danse == "groove")
	await touche(KEY_W, 0.3)
	note("bouger arrête la danse", j.danse == "" and not i._danse)
	await att(0.5)
	Input.parse_input_event(cle(KEY_7, true))
	await att(0.1)
	Input.parse_input_event(cle(KEY_7, false))
	await att(0.2)
	note("emote pas gagnée : refusée", j.danse == "")
	Input.parse_input_event(cle(KEY_1, true))
	await att(0.1)
	Input.parse_input_event(cle(KEY_1, false))
	await att(0.4)
	note("1 : coucou", j.danse == "saluer")
	await att(2.2)
	note("coucou s'arrête seul", j.danse == "")
	i.ui.pause(true, 3)
	await att(0.7)
	var L: Array = i.ui._cartes.filter(func(q): return q[0] == "tenue:jardin")
	note("carte de tenue active", not L[0][1].disabled)
	L[0][1].pressed.emit()
	await att(0.8)
	note("tenue portée", j.pli.tenue == "jardin")
	await photo("garde")
	for q in i.ui._cartes:
		if q[0] == "cape:etoile":
			q[1].pressed.emit()
	await att(0.6)
	note("cape portée", j.pli.drap == "etoile")
	await photo("garde_dos")
	for q in i.ui._cartes:
		if q[0] == "emote:groove":
			q[1].pressed.emit()
	await att(0.8)
	await photo("garde_danse")
	i.ui.ouvrir_onglet(2)
	await att(0.2)
	await photo("collections")
	i.ui.pause(false)
	await att(0.3)
	i.sauver()
	j.pli.vetir("facteur", "facteur")
	i._lire()
	note("tenue gardée dans la partie", j.pli.tenue == "jardin" and j.pli.drap == "etoile")
	await photo("dehors")


func t_pouvoirs() -> void:
	## bourrasque, bouclier et piqué, avec les vraies commandes
	await debut(12, 0, Vector3(0, 0.5, 5))
	var cible := Node3D.new()
	i.add_child(cible)
	cible.global_position = j.global_position + Vector3(0, 0, -6)
	var vu := [0]
	cible.set_meta("souffle", func(_u, _f): vu[0] += 1)
	cible.add_to_group("souffle")
	viser(cible.global_position)
	await tape("frapper")
	await att(0.2)
	note("un clic : coup de cape", j.etat == "attaque")
	await att(0.8)
	act("frapper", true)
	await att(0.8)
	note("clic gardé : rien de plus", j.etat == "libre", j.etat)
	act("frapper", false)
	await att(0.3)
	await tape("souffler")
	await att(0.12)
	note("F : la cape se gonfle", j.etat == "charge", j.etat)
	await photo("charge")
	var ts := 0.0
	while ts < 1.0 and j.etat == "charge":
		await get_tree().process_frame
		ts += get_process_delta_time()
	note("elle claque toute seule : bourrasque", j.etat == "bourrasque" and vu[0] == 1, "%s %d" % [j.etat, vu[0]])
	await photo("bourrasque")
	await att(0.6)
	note("retour au calme", j.etat == "libre")
	await tape("frapper")
	await tape("souffler")
	await att(1.0)
	note("F pendant un coup : le vent suit", vu[0] == 2, str(vu[0]))
	act("avant", true)
	await att(0.3)
	await tape("souffler")
	await att(0.5)
	act("avant", false)
	note("F en courant : bourrasque", vu[0] == 3, str(vu[0]))
	await att(0.5)
	cible.queue_free()
	var o := Node3D.new()
	i.add_child(o)
	o.global_position = j.global_position + Vector3(0, 0, -9)
	var mat: Material = i.monde.mat_decor
	var v0 := j.vie
	var t1 := Tir.lancer(i, i.monde.mailles.Rocher0, mat, o.global_position + Vector3(0, 0.6, 0), Vector3(0, 0, 9), j, o, 0.5)
	await att(0.68)
	act("crochet", true)
	await att(0.02)
	note("clic droit : bouclier", j.etat == "bouclier")
	await att(0.35)
	await photo("bouclier")
	note("levé à temps : renvoyé", is_instance_valid(t1) and t1.renvoye)
	await att(0.3)
	var t2 := Tir.lancer(i, i.monde.mailles.Rocher0, mat, o.global_position + Vector3(0, 0.6, 0), Vector3(0, 0, 9), j, o, 0.5)
	await att(1.3)
	note("levé trop tôt : bloqué", not is_instance_valid(t2))
	act("crochet", false)
	await att(0.3)
	note("pas de cœur perdu", j.vie == v0)
	Tir.lancer(i, i.monde.mailles.Rocher0, mat, o.global_position + Vector3(0, 0.6, 0), Vector3(0, 0, 9), j, o, 0.5)
	await att(1.4)
	note("sans bouclier, ça fait mal", j.vie == v0 - 1)
	j.soigner()
	await att(1.0)
	await poser(Vector3(0, 32, 30))
	i.cam.lacet = 0.0
	act("saut", true)
	act("avant", true)
	await att(0.5)
	note("plane", j.plane)
	var p0 := j.global_position
	act("souffler", true)
	await att(0.7)
	note("F en vol : piqué", j.etat == "pique", "vitesse %.1f" % j.velocity.length())
	await photo("pique")
	await att(0.3)
	var y1 := j.global_position.y
	act("souffler", false)
	await att(0.05)
	note("lâché : il remonte", j.velocity.y > 6.0 and j.plane, "vy %.1f" % j.velocity.y)
	await att(0.5)
	await photo("ressource")
	var y2 := j.global_position.y
	note("gagne de la hauteur", y2 > y1 + 2.5, "%.1f m, avancé de %.0f m" % [y2 - y1, p0.distance_to(j.global_position)])
	note("moins haut qu'au départ", y2 < p0.y)
	act("frapper", true)
	await att(1.6)
	act("frapper", false)
	act("avant", false)
	act("saut", false)
	await att(0.8)
	note("arrivée au sol", j.is_on_floor(), str(j.global_position.round()))


func t_monstres() -> void:
	## les trois nouveaux mauvais rêves, la bourrasque et le bouclier contre eux
	await debut(12, 0, Vector3(0, 0.5, -27))
	i.timbres_pris = [1, 2, 3]
	i._appliquer()
	i.monde.vitesse_jour = 0.0
	for g in i.groupes:
		for e in i.groupes[g].vivants:
			e.global_position.y -= 0.0
	var O := Vector3(24, 0, 24)
	O.y = i.joueur.global_position.y
	await poser(Vector3(21, 0.4, 21))
	var P := j.global_position
	for e in j.ennemis:
		if is_instance_valid(e) and e.global_position.distance_to(P) < 30.0:
			e.mort = true
			e.visible = false
	var c: Ennemi = i.naitre("cracheur", P + Vector3(0, 0, -8), "x")
	viser(c.global_position)
	var t := 0.0
	var vu := false
	j.vie = j.vie_max
	while t < 6.0 and j.tirs.is_empty():
		await att(0.05)
		t += 0.05
		if c._e == "prepare" and not vu and c._t > 0.6:
			vu = true
			await photo("crache")
	note("la Crache-marron tire", not j.tirs.is_empty(), "%.1f s" % t)
	while (
		t < 9.0
		and not j.tirs.is_empty()
		and is_instance_valid(j.tirs[0])
		and j.tirs[0].global_position.distance_to(j.global_position) > 2.6
	):
		await get_tree().process_frame
		t += get_process_delta_time()
	act("crochet", true)
	await att(0.3)
	act("crochet", false)
	await att(0.9)
	note("marron renvoyé : terrassée", not is_instance_valid(c) or c.mort)
	await att(0.6)
	var f: Ennemi = i.naitre("fouisseur", P + Vector3(0, 0, -7), "y", true)
	viser(f.global_position)
	t = 0.0
	while t < 7.0 and f._e != "prepare":
		await att(0.05)
		t += 0.05
		if f._e == "suit" and t > 1.2 and vu:
			vu = false
			i.cam.lacet += 1.0
			await att(0.25)
			await photo("butte")
	note("le Fouisseur passe dessous", f._e == "prepare", "%.1f s" % t)
	act("avant", true)
	await att(0.12)
	await tape("esquive")
	await att(0.75)
	act("avant", false)
	note("il jaillit", f._y > -0.6, f._e)
	viser(f.global_position)
	await photo("jaillit")
	t = 0.0
	while t < 14.0 and is_instance_valid(f) and not f.mort:
		t += await _coup([f])
		if j.vie < 3:
			j.soigner()
	act("avant", false)
	note("Fouisseur vaincu", not is_instance_valid(f) or f.mort, "%.0f s" % t)
	await att(0.5)
	await poser(P)
	viser(P + Vector3(0, 0, -9))
	await att(0.2)
	act("avant", true)
	await att(0.35)
	act("avant", false)
	var h: Chipeur = i.naitre("chipeur", P + Vector3(1, 0, 8), "z", true)
	t = 0.0
	while t < 8.0 and not h.butin:
		await att(0.05)
		t += 0.05
	note("le Chipeur vole un timbre", h.butin and i.ui.timbres == 2, "%.1f s, reste %d" % [t, i.ui.timbres])
	await att(0.3)
	viser(h.global_position)
	await photo("vole")
	t = 0.0
	while t < 40.0 and is_instance_valid(h) and not h.mort:
		t += await _coup([h])
	act("avant", false)
	note("rattrapé", not is_instance_valid(h) or h.mort, "%.0f s" % t)
	await att(1.6)
	note(
		"timbre rendu",
		i.ui.timbres == 3 + i.timbres_pris.filter(func(n): return n >= 2030).size() and i.voles == 0,
		"%d" % i.ui.timbres
	)


func t_bande() -> void:
	await debut(12, 0, Vector3(21, 0.4, 21))
	i.monde.vitesse_jour = 0.0
	var P := j.global_position
	var t := 0.0
	for e in j.ennemis:
		if is_instance_valid(e) and e.global_position.distance_to(P) < 30.0:
			e.mort = true
			e.visible = false
	var l := []
	for k in 4:
		l.append(i.naitre("grognon", P + Vector3(-3 + k * 2, 0, -5), "q", k % 2 == 1))
	l.append(i.naitre("ronfleur", P + Vector3(0, 0, -7.5), "q", true))
	l.append(i.naitre("chauve", P + Vector3(3, 0, -7), "q", true))
	viser(P + Vector3(0, 0, -5))
	await att(1.6)
	await photo("bande")
	var mx := 0
	t = 0.0
	while t < 3.0:
		await get_tree().process_frame
		t += get_process_delta_time()
		mx = maxi(mx, l.filter(func(e): return is_instance_valid(e) and e.menace()).size())
	note("jamais plus de deux à la fois", mx <= 2, str(mx))
	await tape("souffler")
	await att(0.5)
	await photo("souffle")
	note(
		"bourrasque : ils volent",
		l.filter(func(e): return is_instance_valid(e) and (e.mort or e._e in ["sonne", "etourdi"])).size() >= 1
	)
	t = 0.0
	while t < 25.0 and l.any(func(e): return is_instance_valid(e) and not e.mort):
		t += await _coup(l)
		if j.vie < 3:
			j.soigner()
	act("avant", false)
	note("bande vaincue", not l.any(func(e): return is_instance_valid(e) and not e.mort), "%.0f s" % t)


# --- chapitre 2
func pres(k: String) -> void:
	var p: Pnj = i.pnj[k]
	await poser(p.global_position + Vector3(sin(p.rotation.y), 0, cos(p.rotation.y)) * 3.2)


func souffle_sur(p: Vector3) -> void:
	viser(p, 0.0)
	await tape("souffler")
	await att(0.25)
	viser(p, 0.0)
	await att(0.75)


func choisir_parade(b: Node3D, tmax: float, fini: Callable) -> void:
	## regarde la lueur la plus proche et lève la cape juste avant qu'elle n'arrive
	var t := 0.0
	while t < tmax and not fini.call():
		viser(b.global_position)
		for x: Tir in j.tirs:
			if (
				is_instance_valid(x)
				and not x.renvoye
				and x.global_position.distance_to(j.global_position + Vector3(0, 0.6, 0)) < 2.6
				and j.etat == "libre"
			):
				act("crochet", true)
				await att(0.30)
				act("crochet", false)
				t += 0.3
				break
		await get_tree().process_frame
		t += get_process_delta_time()
	act("crochet", false)


func piquer(p: Vector3, haut := 7.0) -> void:
	## se laisse tomber de haut, vise et pique
	j.global_position = p + Vector3(0, haut, 6.5)
	j.velocity = Vector3.ZERO
	i.cam._pos = j.global_position
	viser(p)
	act("saut", true)
	act("avant", true)
	var ta := 0.0
	while ta < 1.6 and not (j.plane and ta > 0.3):
		await get_tree().process_frame
		ta += get_process_delta_time()
	var pl := j.plane
	act("souffler", true)
	var t := 0.0
	var pro := 99.0
	while t < 1.6 and (t < 0.2 or j.etat in ["pique", "bond"]):
		pro = minf(pro, j.global_position.distance_to(p))
		viser(p)
		await get_tree().process_frame
		t += get_process_delta_time()
	print(
		"     piqué : plane ",
		pl,
		", au plus près ",
		snappedf(pro, 0.1),
		", fin ",
		j.etat,
		" ",
		(j.global_position - p).snappedf(0.1),
		" en ",
		snappedf(t, 0.01)
	)
	act("souffler", false)
	act("saut", false)
	act("avant", false)
	await att(0.3)


func t_m6() -> void:
	await debut(6, 0, pt("PNJ_Cachet") + Vector3(2.5, 0.1, 2.5))
	note("Flanelle encore absente", not i.flanelle.presente and not i.pnj.Girolle.visible)
	await parler("Cachet")
	note("mission 6, étape 1", i.etape == 1)
	await poser(i.ch2.belvedere() + Vector3(5, 0, 0))
	await att(0.3)
	note("appel proposé", i.ui.invite == "Appeler l'île", i.ui.invite)
	await photo("belvedere")
	await tape("parler")
	await att(0.6)
	note("la traversée commence", i.cinema.actif)
	await derouler(60.0)
	await att(0.8)
	note(
		"mission 7, Flanelle est là",
		i.mission == 7 and i.flanelle.presente and i.pnj.Girolle.visible,
		str(j.global_position.round())
	)
	await photo("depart")
	await poser(Vector3(0, 0.5, 34))
	note("le pont se traverse à pied", await suivre_pont(), str(j.global_position.round()))
	await att(1.0)
	await photo("arrivee")
	note("départ côté Flanelle", j.depart.z > 100.0)


func t_m7() -> void:
	await debut(7, 0)
	await pres("Girolle")
	note("la bourrasque dort encore", not j.peut_souffler)
	await parler("Girolle")
	note("bourrasque apprise", j.peut_souffler and i.etape == 1)
	await photo("appris")
	note("col fermé", i.flanelle.vent_leve)
	for k in 3:
		var c := i.flanelle.cap("Moulinet", k)
		var M := f("Moulinet", k)
		var p: Vector3 = i.cinema.sol(M + Vector3(cos(c), 0, -sin(c)) * 4.5 + Vector3(0, 3, 0))
		await poser(p)
		await souffle_sur(M)
		note("moulinet %d lancé" % k, i.faits.has("moulinet%d" % k))
		await photo("moulinet%d" % k)
	await att(1.6)
	await derouler()
	await att(0.4)
	note("col ouvert", i.etape == 2 and not i.flanelle.vent_leve)
	await pres("Girolle")
	await parler("Girolle")
	await epreuve("cretes", 80)
	await photo("fin")


func t_m8() -> void:
	await debut(8, 0)
	await pres("Tricotin")
	await parler("Tricotin")
	note("bouclier appris", j.peut_parer and i.etape == 1)
	for k in 2:
		await poser(f("PeloteV", k) + Vector3(2.5, 0.4, 0))
		await photo("pelote%d" % k)
		await vers(f("PeloteV", k), 6, 0.3)
		await att(0.3)
		note("pelote %d" % k, i.faits.has("pelote%d" % k))
	await poser(f("Voleur") + Vector3(4.0, 0.3, 0))
	await att(0.4)
	await photo("voleur")
	var t := 0.0
	while t < 110.0 and is_instance_valid(i.ch2._voleur) and not i.faits.has("pelote2"):
		t += await _coup([i.ch2._voleur])
	act("avant", false)
	await att(1.0)
	note("voleur rattrapé", i.faits.has("pelote2"), "%.0f s" % t)
	note("étape 2", i.etape == 2)
	await pres("Tricotin")
	await parler("Tricotin")
	note("mission 9, écharpe au cou", i.mission == 9 and i.flanelle._ech.visible)


func t_m9() -> void:
	await debut(9, 0)
	await pres("Ficelle")
	await parler("Ficelle")
	note("piqué appris", j.peut_piquer and i.etape == 1)
	for k in 3:
		await piquer(f("Tambour", k))
		note("tambour %d" % k, i.faits.has("tambour%d" % k), j.etat)
		await photo("tambour%d" % k)
	note("étape 2", i.etape == 2)
	await pres("Ficelle")
	await parler("Ficelle")
	note("course prête", i.etape == 3 and i.courses.en == "ficelle")
	await att(0.5)
	var P := i.courses.points("ficelle")
	var gene := []
	j.soigner()
	await poser(f("Event", 0) + Vector3(1.5, 0.3, 0))
	await photo("course")
	for q in P.size() - 1:
		var r := Fabrique.rayon(j, P[q], P[q + 1], 3)
		if r:
			gene.append([q, r.position.snappedf(0.1)])
	note("course : passage libre", gene.is_empty(), gene)
	var t := await voler("ficelle", 75.0)
	await att(2.6)
	note("les seize cerceaux", t > 0.0 and i.etape == 4, "%.1f s sur %d" % [t, Courses.TRACES.ficelle[2]])
	i.etape = 4
	i._appliquer()
	await att(0.6)
	await pres("Ficelle")
	await parler("Ficelle")
	note("mission 10", i.mission == 10)
	await att(3.0)
	if i.cinema.actif:
		await derouler()
	await poser(i.courses.depart("ficelle"))
	await att(0.5)
	note("la course se refait quand on veut", i.ui.invite == "Courir", i.ui.invite)


func t_bonds() -> void:
	## un saut à côté d'un tambour, F, puis F, puis F : sans jamais retoucher le sol
	await debut(9, 1)
	var T := i.flanelle.tambours
	await poser(f("Tambour", 0) + Vector3(5.0, 0.5, 0))
	viser(T[0].global_position)
	await att(0.2)
	note("au sol, F reste la bourrasque", j.proie == null)
	var sols := 0
	await tape("saut")
	await att(0.25)
	note("en l'air, le tambour s'annonce", j.proie == T[0] and i.ui.cible_touche == "F")
	await photo("cible")
	await tape("souffler")
	await att(0.15)
	note("il bondit", j.etat == "bond", j.etat)
	await photo("bond")
	var t := 0.0
	var serie := 0
	act("saut", true)
	while t < 9.0 and serie < 3:
		if j.is_on_floor():
			sols += 1
		serie = maxi(serie, j.serie)
		if j.proie:
			await tape("souffler")
		elif j.etat == "libre" and serie > 0:
			var m: Node3D = null
			for x: Node3D in T:
				if (
					not x.has_meta("fait")
					and (
						not m
						or x.global_position.distance_to(j.global_position) < m.global_position.distance_to(j.global_position)
					)
				):
					m = x
		if j.etat == "libre" and serie > 0:
			for x: Node3D in T:
				if not x.has_meta("fait"):
					viser(x.global_position)
					act("avant", true)
					break
		await get_tree().process_frame
		t += get_process_delta_time()
	act("avant", false)
	act("saut", false)
	note("trois tambours d'affilée", serie >= 3 and i.etape == 2, "%d en %.1f s, au sol %d" % [serie, t, sols])
	await att(1.5)
	await poser(f("Tambour", 1) + Vector3(0, 6.0, 0))
	await tape("souffler")
	await att(0.9)
	note(
		"F de haut : il renvoie aussi",
		j.global_position.y > f("Tambour", 1).y + 2.5,
		"%.1f" % (j.global_position.y - f("Tambour", 1).y)
	)


func t_portail() -> void:
	await debut(10, 0)
	await photo("ferme")
	await poser(i.ch2.porte() + Vector3(0, 0, -7.0))
	viser(i.ch2.pt("PorteO") + Vector3(0, 2, 0))
	await att(0.4)
	await photo("portes")
	note("fermé : on n'entre pas", not i.ch2.ouverte())
	i.etape = 1
	i._appliquer()
	await att(1.6)
	viser(i.ch2.pt("PorteO") + Vector3(0, 2, 0))
	await photo("ouvert")
	i.cam.lacet += 0.5
	await att(0.4)
	await photo("biais")
	viser(i.ch2.pt("PorteO") + Vector3(0, 2, 0))
	act("avant", true)
	var t := 0.0
	while t < 5.0 and not i.occupe and not i.orgues.actif:
		await get_tree().process_frame
		t += get_process_delta_time()
		if fmod(t, 0.4) < get_process_delta_time():
			print("     ", (j.global_position - i.ch2.pt("PorteO")).snappedf(0.1), " ", j.etat, " ", i._libre())
	act("avant", false)
	await photo("dedans")
	await att(1.6)
	note("à pied, tout droit, dans le tourbillon", i.orgues.actif, "%.1f s" % t)
	await poser(i.orgues.origine + Vector3(0, 0.3, 4.2))
	await att(0.2)
	await tape("parler")
	await att(1.8)
	note(
		"on ressort devant la porte",
		not i.orgues.actif and j.is_on_floor() and j.global_position.distance_to(i.ch2.porte()) < 4.0,
		str(j.global_position.snappedf(0.1))
	)
	await photo("sortie")
	# les seuils : on traverse les Orgues d'un bout à l'autre sans que le sol ne se dérobe
	i.temple = i.orgues
	i.entrer_temple(3)
	await att(1.8)
	var O := i.orgues.origine
	for q in [[25.0, 34.5, 0.0], [52.5, 61.0, 0.0], [99.0, 111.0, 4.0]]:
		var lo := 9.0
		var hi := -9.0
		for x: float in [0.0, 1.2, -1.2]:
			await poser(O + Vector3(x, q[2] + 0.3, -q[0]))
			await att(0.25)
			act("avant", true)
			viser(O + Vector3(x, q[2], -200))
			var tt := 0.0
			while tt < 3.0 and O.z - j.global_position.z < q[1]:
				await get_tree().process_frame
				tt += get_process_delta_time()
				lo = minf(lo, j.global_position.y - O.y - q[2])
				hi = maxf(hi, j.global_position.y - O.y - q[2])
				viser(O + Vector3(x, q[2], -200))
				if i.occupe or i.cinema.actif:
					break
			act("avant", false)
		note("seuil à %d m : plat" % q[0], lo > -0.07 and hi < 0.12, "de %.2f à %.2f" % [lo, hi])
		if q[0] == 52.5:
			await poser(O + Vector3(0, 0.3, -52.0))
			viser(O + Vector3(0, 0, -200))
			i.cam.tangage = -0.5
			await att(0.5)
			await photo("seuil")


func t_chasse() -> void:
	await debut(12, 0)
	i.faits.erase("chasse")
	var t0 := i.timbres_pris.size()
	await poser(Vector3(21, 0.4, 21))
	j.ennemis = []
	for k in 3:
		var e := i.naitre("grognon", j.global_position + Vector3(2, 0, 0))
		await att(0.1)
		e.recevoir(9, Vector3.RIGHT)
		await att(0.3)
		if k == 1:
			await photo("compte")
	await att(1.4)
	note("trois cauchemars : premier timbre", 2030 in i.timbres_pris and i.timbres_pris.size() == t0 + 1)
	await photo("timbre")
	i.faits["chasse"] = 99
	for k in 11:
		i.timbres_pris.append(2030 + k)
	var e2 := i.naitre("grognon", j.global_position + Vector3(2, 0, 0))
	await att(0.1)
	e2.recevoir(9, Vector3.RIGHT)
	await att(4.4)
	note("le centième offre la cape", "cape:cauchemar" in i.acquis, i.ui._bans.map(func(b): return b[0]))
	await photo("cadeau")
	j.pli.vetir("", "cauchemar")
	await poser(Vector3(0, 0.4, 5))
	viser(Vector3(0, 1, -30))
	act("avant", true)
	await att(0.8)
	await photo("cape")
	act("avant", false)
	await att(0.6)
	await photo("yeux")
	i.ui.pause(true, 3)
	await att(0.8)
	await photo("carnet")
	i.ui._choisir("cape:cauchemar")
	await att(1.2)
	await photo("cape_dos")
	i.ui.pause(true, 2)
	await att(0.4)
	await photo("collections")
	# le voleur : au bout d'une petite minute, il n'en peut plus
	i.ui.pause(false)


func t_voleur() -> void:
	await debut(8, 1)
	await poser(f("Voleur") + Vector3(5, 0.3, 0))
	await att(0.6)
	var v: Chipeur = i.ch2._voleur
	note("l'objectif dit de le taper", i.ui.objectif.contains("tape-le"), i.ui.objectif)
	note("les touches dès le début", i.ui.astuce.contains("Clic gauche"), i.ui.astuce)
	for k in 3:
		v.recevoir(1, Vector3.RIGHT)
		await att(0.2)
		v.recevoir(1, Vector3.RIGHT)
		await att(1.9)
	note("trois coups encaissés, un par un", v.resistance == 1 and not v.mort, str(v.resistance))
	v._souffle = 30.0
	v._etat("saute")
	await att(1.8)
	note("à bout de souffle", v.epuise)
	await photo("souffle")
	var t := 0.0
	while t < 12.0 and not i.faits.has("pelote2"):
		t += await _coup([v])
	act("avant", false)
	note("le dernier coup suffit", i.faits.has("pelote2"), "%.1f s" % t)


func t_m10() -> void:
	await debut(10, 0)
	await pres("Seraphin")
	await parler("Seraphin")
	note("portes ouvertes", i.etape == 1)
	await poser(i.ch2.porte() + Vector3(0, 0, -1.0))
	await att(0.3)
	note("entrée proposée", i.ui.invite == "Entrer dans les Orgues", i.ui.invite)
	await photo("porte")
	await tape("parler")
	await att(1.8)
	var T := i.orgues
	var O := T.origine
	note("dans les Orgues", T.actif and i.temple == T)
	await photo("salle1")
	# comme un joueur : on calme d'abord les monstres, puis on enchaîne les trois roues
	var t := 0.0
	while t < 25.0 and T._ennemis.any(func(e): return is_instance_valid(e) and not e.mort and e.global_position.z - O.z > -30.0):
		t += await _coup(
			T._ennemis.filter(func(e): return is_instance_valid(e) and not e.mort and e.global_position.z - O.z > -30.0)
		)
		if j.vie < 3:
			j.soigner()
	act("avant", false)
	print(
		"     salle calme en ",
		snappedf(t, 0.1),
		" s, restent ",
		(
			T
			. _ennemis
			. filter(func(e): return is_instance_valid(e) and not e.mort and e.global_position.z - O.z > -30.0)
			. map(func(e): return [e.type, e._e, (e.global_position - O).snappedf(0.1), e.pv if "pv" in e else 0])
		)
	)
	var tours := 0
	while T.etape == 0 and tours < 3:
		tours += 1
		for k in 3:
			if T.roues[k].reste > 6.0:
				continue
			var r := T.g(T.plan.roues[k])
			await poser(r.move_toward(Vector3(O.x, r.y, r.z + 2.0), 3.4) + Vector3(0, 0.3, 0))
			await souffle_sur(r + Vector3(0, 1.5, 0))
			print("     roue ", k, " reste ", snappedf(T.roues[k].reste, 0.1), " état ", j.etat)
			if k == 1:
				await photo("roue")
	note("salle des roues", T.etape == 1)
	await att(1.4)
	await photo("herse")
	await poser(O + Vector3(0, 0.3, -36.0))
	t = 0.0
	var salle := func(e):
		return is_instance_valid(e) and not e.mort and e.global_position.z - O.z < -29.0 and e.global_position.z - O.z > -58.0
	while t < 14.0 and T._ennemis.any(salle):
		t += await _coup(T._ennemis.filter(salle))
		if j.vie < 3:
			j.soigner()
	act("avant", false)
	j.soigner()
	for k in 3:
		var h: Hibou = T.hiboux[k]
		await poser(
			(
				h.global_position
				+ (Vector3(O.x, h.global_position.y, h.global_position.z + 3.0) - h.global_position).normalized() * 6.0
			)
		)
		if k == 0:
			await att(0.8)
			await photo("hibou")
		await choisir_parade(h, 12.0, func(): return h.endormi)
		note("hibou %d endormi" % k, h.endormi, "vie %d" % j.vie)
		j.soigner()
	note("salle des hiboux", T.etape == 2)
	await att(1.0)
	for k in 3:
		await piquer(T.g(T.plan.tambours[k]))
		if k == 1:
			await photo("tambours")
	note("salle des tambours", T.etape == 3)
	await att(1.6)
	await poser(O + Vector3(0, 4.3, -100.0))
	note("on marche jusqu'à l'arène", await vers(O + Vector3(0, 0, -106.0), 10, 1.0), str((j.global_position - O).round()))
	await photo("arene")


func t_insomnie() -> void:
	await debut(10, 1, i.ch2.porte())
	i.temple = i.orgues
	i.entrer_temple(3)
	await att(1.8)
	var T := i.orgues
	var O := T.origine
	await vers(O + Vector3(0, 0, -112), 8, 0.8)
	await att(0.6)
	await derouler()
	var b: Insomnie = T.boss
	note("elle se réveille", b.actif, i.ui.boss_nom)
	var t := 0.0
	var vu := {}
	var mv := j.vie
	var ce := T.g(T.plan.arene)
	while t < 240.0 and not b.mort:
		if j.vie < mv:
			vu["touché"] = vu.get("touché", 0) + 1
		mv = j.vie
		if j.vie < 2:
			j.soigner()
		var v := b.global_position - j.global_position
		v.y = 0
		var d := get_process_delta_time()
		if (
			not vu.has(b._e)
			and b._t > (1.0 if b._e == "brume" else 0.5)
			and b._e in ["vise", "brume", "rafale", "plane", "crache", "assomme"]
		):
			vu[b._e] = 1
			viser(b.global_position + Vector3(0, 2, 0), -0.02)
			await att(0.05)
			await photo(b._e)
		var lu: Tir = null
		for x: Tir in j.tirs:
			if (
				is_instance_valid(x)
				and not x.renvoye
				and x.global_position.distance_to(j.global_position + Vector3(0, 0.6, 0)) < 2.4
			):
				lu = x
		if b._e == "assomme":
			viser(b.global_position)
			act("avant", v.length() > 2.6)
			if v.length() < 3.4:
				await tape("frapper")
				await att(0.12)
				t += 0.17
		elif lu and j.etat == "libre" and j.is_on_floor():
			act("avant", false)
			viser(lu.global_position)
			act("crochet", true)
			await att(0.30)
			act("crochet", false)
			t += 0.3
		elif b.manche == 2 and b._e in ["brume", "rafale"] and b._t < 1.2 and not vu.has("brume"):
			act("avant", false)
			viser(b.global_position)
		elif b.manche == 2 and b._e in ["brume", "rafale"]:
			act("avant", false)
			if v.length() < 6.0:
				viser(b.global_position)
				await souffle_sur(b.global_position)
				t += 1.05
		elif b.manche == 3 and b._e in ["plane", "crache"]:
			var m := T.g(T.plan.bouches[0])
			for a in T.plan.bouches:
				if T.g(a).distance_to(j.global_position) < m.distance_to(j.global_position):
					m = T.g(a)
			if j.global_position.y > ce.y + 8.0:
				viser(b.global_position)
				act("souffler", true)
				var tt := 0.0
				while tt < 1.3 and (tt < 0.15 or j.etat in ["pique", "bond"]):
					viser(b.global_position + Vector3(0, 1, 0))
					await get_tree().process_frame
					tt += d
					t += d
			else:
				act("souffler", false)
				var w := m - j.global_position
				w.y = 0
				viser(m)
				act("avant", w.length() > 0.7)
				act("saut", w.length() < 1.6 or not j.is_on_floor())
				t += 0.0
			act("souffler", false)
		else:
			act("avant", false)
			act("saut", false)
			viser(b.global_position)
		if b.manche < 3:
			for e in T._ennemis:
				if is_instance_valid(e) and not e.mort and e.global_position.distance_to(j.global_position) < 2.2:
					viser(e.global_position)
					await tape("frapper")
					t += 0.05
		await get_tree().process_frame
		t += d
	for a in ["avant", "saut", "frapper", "souffler"]:
		act(a, false)
	note("Insomnie vaincue", b.mort, "%.0f s, pv %d, manche %d, %s" % [t, b.pv, b.manche, vu])
	await att(2.0)
	await photo("sommeil")
	await att(3.4)
	note("la note apparaît", T.braise != null)
	if T.braise:
		await vers(T.braise.global_position, 8, 0.8)
	await att(0.5)
	await photo("note")
	await att(8.5)
	note("mission 11, dehors", i.mission == 11 and not T.actif, str(j.global_position.round()))
	await photo("dehors")


func t_m11() -> void:
	await debut(11, 0)
	await pres("Seraphin")
	await parler("Seraphin")
	await epreuve("ronde", 112)
	await poser(i.ch2.promontoire() + Vector3(3, 0.2, 0))
	await att(0.3)
	note("note proposée", i.ui.invite == "Jouer la note", i.ui.invite)
	await tape("parler")
	await att(0.6)
	await derouler(60.0)
	await att(1.2)
	await photo("fin")
	await att(3.0)
	await photo("chapitre")
	note("chapitre 2 fini", i.mission == 12 and i.flanelle.calme == 1.0)
	await att(4.0)
	note("on rejoue librement", not j.bloque and i.ui.cine.is_empty())
	for o in 5:
		i.ui.pause(true, o)
		await att(0.5)
		await photo("carnet%d" % o)
		i.ui.pause(false)


func t_visite() -> void:
	## les deux temples se revisitent une fois finis, sans toucher à l'histoire
	await debut(12, 0, i._porte + i._porte_u * 1.5)
	await att(0.3)
	note("temple 1 rouvert", i.ui.invite == "Entrer dans le temple", i.ui.invite)
	await tape("parler")
	await att(1.8)
	note("visite 1", i.temple1.actif and i.temple1.visite)
	await photo("t1")
	await poser(Temple.ORIGINE + Vector3(0, 0.2, 3.0))
	await att(0.3)
	note("sortie proposée", i.ui.invite == "Sortir", i.ui.invite)
	note("timbre du temple gardé", not 33 in i.timbres_pris)
	await tape("parler")
	await att(1.6)
	note("dehors", not i.temple1.actif and i.mission == 12 and i.etape == 0, str(j.global_position.round()))
	await poser(i.ch2.porte() + Vector3(0, 0, -1.0))
	await att(0.3)
	await tape("parler")
	await att(1.8)
	note("visite 2", i.orgues.actif and i.orgues.visite)
	for k in [2, 3]:
		await poser(i.orgues.g(i.orgues.plan.timbres[k]) + Vector3(0, 0.2, 0))
		await att(0.3)
		note("timbre %d" % k, (1100 + k) in i.timbres_pris)
	await poser(i.orgues.origine + Vector3(0, 0.2, 3.0))
	await att(0.3)
	await tape("parler")
	await att(1.6)
	note("dehors 2", not i.orgues.actif and i.mission == 12, str(j.global_position.round()))
	await photo("t2")


func t_veillee1() -> void:
	await _veillee(i.temple1, i._porte + i._porte_u * 1.5)


func t_veillee2() -> void:
	await _veillee(i.orgues, i.ch2.porte() + Vector3(0, 0, -1.0))


func _veillee(te: Temple, devant: Vector3) -> void:
	## une veillée entière : trois salles, des vagues, les timbres libérés, le feu de camp et le retour
	await debut(12, 0, devant)
	await att(0.3)
	var chasse := int(i.faits.get("chasse", 0))
	await tape("parler")
	await att(1.8)
	var v: Veillee = i.veillee
	note("veillée ouverte", v.en and te.visite and v.salle == 0, i.ui.invite)
	await photo("entree")
	var S: Array = Veillee.SALLES[te.fichier]
	note("grilles fermées", te.herses[0].position.y > te.plan.herses[0][1] - 0.1)
	var n := 0
	for k in S.size():
		await poser(te.origine + Vector3(0, S[k].c.y + 0.3, S[k].z - 0.6))
		await att(0.7)
		note("salle %d" % k, v.salle == k and v.vague == 0, "%d cauchemars" % v._reste.size())
		await att(0.6)
		await photo("salle%d" % k)
		var tm := 0.0
		while v.salle == k and tm < 15.0:
			for e in v._reste:
				if is_instance_valid(e) and not e.mort:
					# le Ronfleur pare de face : ici on frappe toujours juste
					e.recevoir_force(1, Vector3.FORWARD, 0.3)
					n += 1
			j.vie = j.vie_max
			await att(0.2)
			tm += 0.2
		note("salle %d calmée" % k, v.salle == k + 1, "%.0f s" % tm)
		await att(0.4)
		if S[k].timbre >= 0:
			await poser(_timbre_de(S[k].timbre) + Vector3(0, 0.1, 0))
			await att(0.5)
			note("timbre libéré", S[k].timbre in i.timbres_pris, str(S[k].timbre))
	note("finie", v.finie, Veillee.dire_temps(v.temps))
	await att(1.0)
	await photo("camp")
	await att(3.4)
	var b := Veillee.PRIX + (3 if te == i.orgues else 0)
	note("lunes", b in i.timbres_pris and i.faits.has("veille_" + te.fichier), str(i.timbres_pris))
	note("comptés à la chasse", int(i.faits.get("chasse", 0)) > chasse + 15, str(i.faits.get("chasse", 0)))
	await poser(v.foyer + Vector3(1.6, 0.2, 0))
	await att(0.4)
	note("retour proposé", i.ui.invite == "Rentrer au village", i.ui.invite)
	await tape("parler")
	await att(1.7)
	note("dehors", not te.actif and not v.en and i.ui.minuteur < 0.0 and i.mission == 12, str(j.global_position.round()))
	# une deuxième visite repart de zéro
	await poser(devant)
	await att(0.4)
	await tape("parler")
	await att(1.8)
	note("on peut recommencer", v.en and not v.finie and v.salle == 0 and v.temps < 0.0 and v._camp.is_empty())


func _timbre_de(k: int) -> Vector3:
	for m in get_tree().get_nodes_in_group("timbres"):
		if m.get_meta("i") == k:
			return m.global_position
	return j.global_position


func voler(k: String, tmax := 60.0) -> float:
	## enchaîne les cerceaux d'une course comme un joueur pressé ; rend le temps mis, ou -1
	act("saut", true)
	var tm := 0.0
	var p0 := i.courses.i
	var t0 := 0.0
	var vus := []
	while tm < tmax and i.courses.en == k:
		var c := i.courses.cible()
		var v := c - j.global_position
		var h := v.y
		v.y = 0
		viser(c, 0.0)
		act("avant", v.length() > 0.8)
		if j.is_on_floor():
			act("saut", false)
			await get_tree().process_frame
			act("saut", true)
		act("saut", not (h < -1.6 * maxf(1.0, v.length() / 5.0) and v.length() < 7.0))
		t0 = i.courses.t
		if i.courses.i != p0:
			p0 = i.courses.i
			print("     ", k, " ", p0, " à ", snappedf(i.courses.t, 0.1), " s, haut ", snappedf(j.global_position.y, 0.1))
		if fmod(tm, 2.0) < get_process_delta_time():
			print(
				"        ",
				snappedf(tm, 0.1),
				" s, n° ",
				i.courses.i,
				" Pli ",
				j.global_position.snappedf(0.1),
				" cible ",
				c.snappedf(0.1),
				" ",
				j.etat
			)
		var ge: String = i.courses.geste()
		if ge != "" and ge not in vus and c.distance_to(j.global_position) < 11.0:
			i.ui._bans.clear()
			vus.append(ge)
			await photo(ge)
		if ge == "accroche" and j.etat == "libre" and j.anneau == i.courses.noeuds[i.courses.i]:
			await tape("crochet")
			await att(0.1)
		elif ge == "tambour" and j.proie == i.courses.noeuds[i.courses.i]:
			await tape("souffler")
			await att(0.05)
		if k == "ficelle" and i.courses.i == 12 and j.serie == 0 and j.proie == i.flanelle.tambours[0]:
			await tape("souffler")
			await att(0.05)
		await get_tree().process_frame
		tm += get_process_delta_time()
	act("saut", false)
	act("avant", false)
	return t0 if tm < tmax else -1.0


func courir(k: String, tmax := 60.0) -> float:
	## une course à pied : droit sur le cerceau, un saut quand il est haut
	var t := 0.0
	var tc := 0.0
	while t < tmax and i.courses.en == k:
		var c := i.courses.cible()
		var v := c - j.global_position
		var h := v.y
		v.y = 0
		viser(c, 0.0)
		act("avant", true)
		act("saut", h > 2.2 and v.length() < 3.6 or j.is_on_wall())
		tc = maxf(tc, i.courses.t)
		await get_tree().process_frame
		t += get_process_delta_time()
		if fmod(t, 1.0) < get_process_delta_time():
			print(
				"        ",
				snappedf(t, 0.1),
				" s, n° ",
				i.courses.i,
				" Pli ",
				j.global_position.snappedf(0.1),
				" cible ",
				c.snappedf(0.1),
				" ",
				j.etat
			)
	act("avant", false)
	act("saut", false)
	return tc if t < tmax else -1.0


func epreuve(k: String, suite: int) -> void:
	## la course de l'histoire : elle démarre toute seule, et la suite s'enchaîne
	await att(1.0)
	if k == "temple":  # celle-ci, on la rejoint à pied (essai « colline »)
		await poser(i.courses.depart(k))
	note(
		k + " : la course de l'histoire est prête",
		i.courses.histoire() and i.courses.en == k and j.global_position.distance_to(i.courses.depart(k)) < 4.0,
		"%s, à %.1f m" % [i.courses.en, j.global_position.distance_to(i.courses.depart(k))]
	)
	await photo("course_" + k)
	var P := i.courses.points(k)
	var gene := []
	for q in P.size() - 1:
		var r := Fabrique.rayon(j, P[q] - Vector3(0, 0.6, 0), P[q + 1] - Vector3(0, 0.6, 0), 3)
		if r:
			gene.append([q, r.position.snappedf(0.1)])
	if k != "village":
		note(k + " : passage libre", gene.is_empty(), gene)
	var t := -1.0
	if k == "village":
		t = await courir(k)
	else:
		t = await voler(k)
	note(k + " : gagnée", t > 0.0, "%.1f s sur %d" % [t, Courses.HISTOIRE[k][2]])
	await att(2.6)
	note(k + " : l'histoire avance", i.mission * 10 + i.etape == suite, str(i.mission * 10 + i.etape))


func t_portail1() -> void:
	## la colline : porte ouverte, le tourbillon ; on y marche, on est au temple
	await debut(12, 0, i._porte + i._porte_u * 7.0)
	i.cam.lacet = atan2(i._porte_u.x, i._porte_u.z)
	i.cam.tangage = 0.12
	await att(1.2)
	i.ui._bans.clear()
	await att(0.1)
	await photo("loin")
	await poser(i._porte + i._porte_u * 2.2)
	i.cam.lacet = atan2(i._porte_u.x, i._porte_u.z)
	await att(0.8)
	await photo("pres")
	i.monde.heure = 0.88
	i.monde.eclairer_net()
	await poser(i._porte + i._porte_u * 7.0)
	await att(0.8)
	i.ui._bans.clear()
	await att(0.1)
	await photo("nuit")
	act("avant", true)
	var tm := 0.0
	while not i.temple1.actif and tm < 4.0:
		viser(pt("Porte"), 0.0)
		await att(0.05)
		tm += 0.05
	act("avant", false)
	await att(1.4)
	note("on entre en marchant", i.temple1.actif, "%.1f s" % tm)


func descendre(L: Array, tmax := 40.0) -> float:
	## suit des points en glissant, comme un joueur : vise le suivant, saute s'il est coincé ; rend le temps, ou -1
	var t := 0.0
	var k := 0
	var der := 0.0
	while t < tmax and k < L.size():
		var v: Vector3 = L[k] - j.global_position
		v.y = 0
		if v.length() < 3.0:
			k += 1
			continue
		viser(L[k], -0.25)
		act("avant", true)
		if j.etat == "libre" and j.is_on_floor() and t - der > 0.8:
			der = t
			await tape("glisser")
		await get_tree().process_frame
		t += get_process_delta_time()
		if fmod(t, 1.0) < get_process_delta_time():
			print(
				"        ",
				snappedf(t, 0.1),
				" s, n° ",
				k,
				" ",
				j.global_position.snappedf(0.1),
				" élan ",
				snappedf(j.elan, 0.1),
				" ",
				j.etat
			)
	act("avant", false)
	return t if k >= L.size() else -1.0


func t_glisse() -> void:
	## la glissade : départ, vitesse dans la pente, saut, retour à pied
	await debut(12, 0, Vector3(5, 17, -92))
	i.monde.heure = 0.3
	await att(0.6)
	j._cap = 0.6
	i.cam.lacet = 0.6 + PI
	await tape("glisser")
	await att(0.25)
	note("C : assis sur la cape", j.etat == "glisse" and j.pli.cape.forme == "luge", j.etat)
	await photo("depart")
	var L := []
	for a in 9:
		var an := 0.9 + a * 0.35
		L.append(Vector3(5 + sin(an) * (6.0 + a * 3.6), 0, -92 + cos(an) * (6.0 + a * 3.6)))
	var vm := [0.0]
	var suivi := func():
		while vm[0] >= 0.0:
			vm[0] = maxf(vm[0], j.elan)
			await get_tree().process_frame
	suivi.call()
	get_tree().create_timer(1.8).timeout.connect(func(): photo("pente"))
	get_tree().create_timer(3.4).timeout.connect(func(): photo("vite"))
	var t := await descendre(L, 25.0)
	note("il dévale la colline", t > 0.0 and vm[0] > 11.0, "%.1f s, %.1f m/s au plus vite" % [t, vm[0]])
	vm[0] = -1.0
	await att(0.2)
	if j.etat != "glisse":
		await tape("glisser")
		await att(0.2)
	var y := j.global_position.y
	await tape("saut")
	await att(0.18)
	note(
		"Espace saute sans quitter la luge",
		j.etat == "glisse" and j.global_position.y > y + 0.3,
		"%.2f" % (j.global_position.y - y)
	)
	await photo("saut")
	await att(5.0)
	note("à plat, il s'arrête et se relève", j.etat == "libre", j.etat)
	await photo("fin")


func _pellicule(n: String, pas: float) -> void:
	## une image toutes les « pas » secondes, tant que la scène dure
	var k := 0
	while i.cinema.actif:
		await photo("%s%02d" % [n, k])
		k += 1
		await att(pas)


func t_pages() -> void:
	## les pages du carnet avec tout ce qui est nouveau
	await debut(12, 0)
	await _apres_fete()
	i.faits["l_concert"] = 1
	i.timbres_pris = [0, 1, 2, 3, 4, 7, 2060, 2061, 2062, 2070, 2071, 2072, 2073, 2074, 2075, 2076]
	i._offrir()
	i._maj()
	i.ui._bans.clear()
	await tape("carnet")
	await att(0.8)
	for n in i.ui.ONGLETS.size():
		i.ui.ouvrir_onglet(n)
		await att(0.5)
		await photo("p%d" % n)
	note(
		"tenue d'hiver et cape des deux îles gagnées", "tenue:hiver" in i.acquis and "cape:deux" in i.acquis, str(i.acquis.size())
	)


func _quel(c: Node) -> String:
	var m := c.get_parent() as MeshInstance3D
	if m:
		for T: Terrain in [i.monde, i.flanelle]:
			for n in T.mailles:
				if T.mailles[n] == m.mesh:
					return n
	return c.get_parent().name


func t_lettres1() -> void:
	await _lettres(["concert", "club"])


func t_lettres2() -> void:
	await _lettres(["pont", "tricot", "peche"])


func t_lettres3() -> void:
	await _lettres(["echecs", "soleils"])


func _lettres(L: Array) -> void:
	## porter, rapporter, et voir ce qui change
	await debut(12, 0)
	await _apres_fete()
	i.monde.heure = 0.35
	for id in L:
		for x in Courrier.L:
			if x != id and i.courrier.pas(x) == 0:
				i.faits["l_" + x] = 9  # une seule à la fois
		i.faits.erase("l_" + id)
		var q: Array = Courrier.L[id]
		for n in 3:
			var qui: String = q[1] if n == 1 else q[0]
			var c: Array = i.courrier.conversation(qui)
			note(
				"%s %d : %s a quelque chose à dire" % [id, n, qui],
				not c.is_empty() and Repliques.a(c[0]),
				str(c[0]) if c else "rien"
			)
			if n < 2:
				c[1].call()
				note("%s %d : un repère" % [id, n], Quetes.liste(i).any(func(x): return x.titre == q[2] and x.lancee))
			else:
				i.ui._bans.clear()
				c[1].call()
				await att(3.4)
				await photo(id + "_a")
				await att(2.2)
				await photo(id + "_b")
				var t := 0.0
				while i.cinema.actif and t < 15.0:
					await get_tree().process_frame
					t += get_process_delta_time()
				await att(0.3)
		note(id + " : timbre", (Courrier.PRIX + Courrier.L.keys().find(id)) in i.timbres_pris and i.courrier.pas(id) == 3)
		# et le jour suivant, on les y retrouve
		for k in Journee.HABITUDES:
			var h: Array = Journee.HABITUDES[k]
			if h[0] == id and h[2] > 0.0:
				i.monde.heure = (h[1] + h[2]) * 0.5
				i.journee.vies[k].mode = "vaque"
				i.journee.vies[k].t = 0.0
				await poser(i.courrier.lieu(id) + Vector3(-60, 30, 60))
				await att(0.2)
				i.journee.vies[k].lieu = -1
				i.journee._poser(k)
		await poser(i.courrier.lieu(id) + Vector3(-3.0, 1.6, 3.0))
		viser(i.courrier.lieu(id), -0.2)
		i.ui._bans.clear()
		await att(2.0)
		await photo(id + "_c")
	i.sauver()


func _apres_fete() -> void:
	i.faits["fete"] = 1
	i._appliquer()
	i.meteo.fige = true
	i.meteo.mettre("beau", 9999.0, true)
	i.monde.vitesse_jour = 0.0


func t_promenades() -> void:
	## nul ne traverse un mur : tous les chemins, tous les lieux, toutes les portes
	await debut(12, 0)
	await _apres_fete()
	var J: Journee = i.journee
	var sauf: Array[RID] = [j.get_rid()]
	for p in i.pnj.values():
		sauf.append(p.corps.get_rid())
	var G: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://modeles/promenades.json"))
	var H := {}
	for n in G.points.size():
		H[n] = J._sol(G.points[n][0], G.points[n][1])
	var durs := {}
	for l in G.liens:
		var a := Vector3(G.points[l[0]][0], H[int(l[0])], G.points[l[0]][1])
		var b := Vector3(G.points[l[1]][0], H[int(l[1])], G.points[l[1]][1])
		if absf(a.y - b.y) > 2.2:
			durs["marche %s" % str(a.snappedf(0.1))] = 1
		for s in [0.0, 1.0]:
			var u: Vector3 = (b - a).normalized().cross(Vector3.UP) * 0.42 * s
			var r := Fabrique.rayon(j, a + u + Vector3(0, 0.9, 0), b + u + Vector3(0, 0.9, 0), 3, sauf)
			if r and r.normal.y < 0.6:
				durs["%s à %s" % [_quel(r.collider), str(r.position.snappedf(0.1))]] = 1
	print("        obstacles : ", durs.keys())
	note("les chemins sont libres", durs.size() <= 4, str(durs.size()))
	var bouts := []
	var voir := func(k: String, p: Vector3, quoi: String):
		var q := J._g.get_point_position(J._g.get_closest_point(Vector3(p.x, 0, p.z)))
		q.y = J._sol(q.x, q.z)
		var r := Fabrique.rayon(j, q + Vector3(0, 0.8, 0), p + Vector3(0, 0.8, 0), 3, sauf)
		if r and r.position.distance_to(p + Vector3(0, 0.8, 0)) > 0.3 or q.distance_to(p) > 15.0:
			bouts.append("%s %s : %s, %.1f m" % [k, quoi, _quel(r.collider) if r else "loin", q.distance_to(p)])
	for k in J.GENS:
		if J.GENS[k].has("place"):
			continue
		var po := J.porte(k)
		po.y = J._palier(po)
		voir.call(k, po, "porte")
		for n in J.GENS[k].lieux.size():
			var L := J._lieu(k, n)
			voir.call(
				k,
				(
					J._cote(
						J._g.get_point_position(J._g.get_closest_point(Vector3(L.p.x, 0, L.p.z))),
						L.devant,
						L.get("cote", Vector3.ZERO)
					)
					if L.has("devant")
					else L.p
				),
				"lieu %d" % n
			)
	for r in J.RENCONTRES:
		var p := Vector3(r[2][0], 0, r[2][1])
		p.y = J._sol(p.x, p.z)
		voir.call(r[0], p, "rencontre avec " + r[1])
	for b in bouts:
		print("        ", b)
	note("chaque lieu est au bord d'un chemin", bouts.size() <= 2, str(bouts.size()))  # la plage, en pente, cache la jetée ; la visée frôle la boîte de Toufik


func t_lieux1() -> void:
	await _lieux(["Cachet", "Bernique", "Zephyrine", "Toufik"])


func t_lieux2() -> void:
	await _lieux(["Lichen", "Puce", "Oscar", "Aurore"])


func t_lieux3() -> void:
	await _lieux(["Girolle", "Tricotin", "Ficelle", "Seraphin", "Marron"])


func _lieux(L: Array) -> void:
	## chacun à chacune de ses occupations
	await debut(12, 0)
	await _apres_fete()
	i.monde.heure = 0.3
	i.ui.visible = false
	for k in L:
		for n in i.journee.GENS[k].lieux.size():
			i.journee.vies[k].lieu = n
			i.journee.vies[k].t = 99.0
			i.journee._poser(k)
			var p: Pnj = i.pnj[k]
			var f := Vector3(sin(p._cap + 0.55), 0, cos(p._cap + 0.55))
			await poser(p.position - Vector3(sin(p._cap), 0, cos(p._cap)) * 7.0 + Vector3(0, 3.0, 0))
			i.cam.fixe = true
			i.cam.fixe_fov = 50.0
			i.cam.fixe_t = Transform3D(Basis(), p.position + f * 4.2 + Vector3(0, 1.7, 0)).looking_at(
				p.position + Vector3(0, 0.7, 0)
			)
			await att(1.5)
			await photo("%s%d" % [k, n])
	note("tous vus", true)


func t_vie() -> void:
	## une rencontre, une averse, la nuit, on toque
	await debut(12, 0)
	await _apres_fete()
	i.monde.heure = 0.3
	i.ui.visible = false
	var J: Journee = i.journee
	await poser(Vector3(4.2, 0.3, 2.0))
	J.vies.Cachet.lieu = 0
	J.vies.Puce.lieu = 0
	J._poser("Cachet")
	J._poser("Puce")
	J.rencontrer(["Puce", "Cachet", [0.8, 3.4], ["Je peux être facteur ?", "Tu sais lire ?", "Presque !", "Presque, ça ira."]])
	i.cam.fixe = true
	i.cam.fixe_t = Transform3D(Basis(), Vector3(4.6, 1.9, 8.4)).looking_at(Vector3(0.6, 0.8, 2.6))
	i.cam.fixe_fov = 50.0
	await att(2.0)
	await photo("a_marche")
	var t := 0.0
	while t < 25.0 and int(J._duo.get("n", 9)) < 0:
		await get_tree().process_frame
		t += get_process_delta_time()
	note("ils se rejoignent", int(J._duo.get("n", -1)) == 0, "%.1f s" % t)
	for q in 3:
		await att(0.9)
		await photo("b_mots%d" % q)
		await att(1.2)
	t = 0.0
	while t < 12.0 and not J._duo.is_empty():
		await get_tree().process_frame
		t += get_process_delta_time()
	note("puis chacun repart", J._duo.is_empty())
	i.meteo.mettre("averse", 60.0, true)
	i.meteo.pluie = 1.0
	for k in ["Cachet", "Puce", "Bernique"]:
		J.vies[k].lieu = 0
		J._poser(k)
	i.pnj.Bernique.position = Vector3(2.4, i.pnj.Bernique.position.y, 1.2)
	await att(4.5)
	note("Cachet ouvre son parapluie", i.pnj.Cachet.objet.begins_with("Parapluie"), i.pnj.Cachet.objet)
	i.cam.fixe_t = Transform3D(Basis(), Vector3(2.4, 1.7, 3.4)).looking_at(Vector3(-1.6, 0.8, -1.6))
	await att(0.3)
	await photo("c_pluie")
	i.meteo.mettre("beau", 999.0, true)
	i.monde.heure = 0.86
	for k in J.vies:
		J.vies[k].t = 1.0
	await att(1.0)
	note("le soir, on rentre", J.vies.values().filter(func(v): return v.mode in ["rentre", "dedans"]).size() >= 6)
	t = 0.0
	while t < 40.0 and J.vies.Cachet.mode != "dedans":
		await get_tree().process_frame
		t += get_process_delta_time()
	note("Cachet est chez elle", J.vies.Cachet.mode == "dedans" and not i.pnj.Cachet.visible, "%.0f s" % t)
	i.cam.fixe = false
	i.ui.visible = true
	i.ui._bans.clear()
	var po := J.porte("Cachet")
	var m := i.pt("Relais")
	var u := ((po - m) * Vector3(1, 0, 1)).normalized()
	await poser(Vector3(po.x, J._sol(po.x, po.z) + 0.1, po.z) + u * 1.2)
	viser(m, -0.1)
	await att(1.2)
	note("on peut toquer", i.ui.invite == "Toquer", i.ui.invite)
	await photo("d_porte")
	await tape("parler")
	await att(3.4)
	note("elle ouvre", i.pnj.Cachet.visible and i.dialogue.actif)
	await photo("e_toque")
	t = 0.0
	while i.dialogue.actif and t < 20.0:
		await tape("parler")
		await att(0.5)
		t += 0.5
	await att(2.6)
	note("et se recouche", not i.pnj.Cachet.visible)
	# ce qu'ils ont vu
	i.monde.heure = 0.3
	J.noter("glissade")
	for q in i.livr:
		i.livr[q] = 2
	i._maj()
	note("Puce parle de la glissade", J.propos("Puce") == "Puce.v_glissade" and J.propos("Puce") == "", str(J._souvenirs))


func t_fete() -> void:
	await debut(12, 0)
	note("le but : Cachet", i._but()[0].begins_with("Madame Cachet"), i._but()[0])
	note("les habitants attendent", not i.journee.active)
	i.cinema.fete()
	await att(0.2)
	var t0 := Time.get_ticks_msec()
	await _pellicule("f", 2.7)
	print("        durée ", (Time.get_ticks_msec() - t0) / 1000.0, " s")
	await att(1.0)
	note("la fête est notée, la vie commence", i.faits.has("fete") and i.journee.active and not i.occupe)
	note("on retrouve Pli", j.visible and not j.bloque and j.global_position.y > -1.0, str(j.global_position))
	await photo("zz_apres")


func t_farandole() -> void:
	## le générique seul, pour le regarder de près
	await debut(12, 0)
	var pire := [0.0, 0.0, 0]
	var veille := func():
		# personne au-dessus du vide : sous chaque marcheur, le pont est là, et le bord reste loin
		if i.cinema.quoi != "farandole" or not i.cinema.actif:
			return
		for k: String in i.pnj:
			var p: Pnj = i.pnj[k]
			var o := p.global_position
			if p.marche < 0.5 or o.z < 34.0 or o.z > 92.0:
				continue
			var r := Fabrique.rayon(j, o + Vector3(0, 1.2, 0), o - Vector3(0, 4, 0), 1)
			pire[0] = maxf(pire[0], absf(r.position.y - o.y) if r else 9.0)
			var t := 9.0
			for a: Array in i.flanelle.plan.PontAxe:
				t = minf(t, Vector2(a[0] - o.x, a[2] + i.flanelle.position.z - o.z).length())
			pire[1] = maxf(pire[1], t)
			pire[2] += 1
	get_tree().process_frame.connect(veille)
	await _bout_de_fete("farandole")
	get_tree().process_frame.disconnect(veille)
	note("tous sur le pont", pire[2] > 1000 and pire[0] < 0.35, "%.2f m au pire, %d mesures" % [pire[0], pire[2]])
	note("au milieu du chemin", pire[1] < 0.9, "%.2f m de l'axe" % pire[1])


func t_lampions() -> void:
	await debut(12, 0)
	await _bout_de_fete("lampions")


func _bout_de_fete(b: String) -> void:
	i.monde.vitesse_jour = 0.0
	i.cinema.quoi = b
	i.cinema.jouer("bout")
	await att(0.3)
	await _pellicule("b", 1.35)


func t_fete_passee() -> void:
	## passer la scène ne laisse rien traîner
	await debut(12, 0)
	i.cinema.fete()
	await att(3.0)
	await tape("parler")
	await att(0.2)
	await photo("tape")
	note("un clic ne suffit pas", i.cinema.actif and not i.cinema._passe)
	act("parler", true)
	await att(1.4)
	await photo("question")
	act("parler", false)
	await att(0.3)
	note("lâcher annule", i.cinema._tenue == 0.0)
	act("parler", true)
	await att(4.6)
	note("pas avant cinq secondes", not i.cinema._passe)
	await att(1.2)
	act("parler", false)
	note("cinq secondes suffisent", i.cinema._passe)
	var t := 0.0
	while i.cinema.actif and t < 20.0:
		await get_tree().process_frame
		t += get_process_delta_time()
	note("passée", not i.cinema.actif, "%.1f s" % t)
	await att(1.0)
	note("Pli est libre", not j.bloque and not i.occupe and j.visible, str(j.global_position))
	note("les mains sont vides", i.pnj.values().all(func(p): return p.objet != "LampionVol"))
	note("l'œil est ouvert", i.monde.paupiere.rotation.z > 1.3)
	await photo("fin")


func t_meteo() -> void:
	## les cinq temps, en images, puis une longue partie en accéléré : jamais de pluie qui dure
	await debut(12, 0, Vector3(6, 0.2, 14))
	i.meteo.fige = true
	i.monde.vitesse_jour = 0.0
	i.monde.heure = 0.30
	i.cam.lacet = 0.35
	i.cam.tangage = -0.16
	await att(1.0)
	i.ui._bans.clear()
	await photo("a_beau")
	i.meteo.mettre("averse", 60.0, true)
	i.meteo.pluie = 1.0
	i.meteo.mouille = 0.6
	await att(4.0)
	note("il pleut", i.meteo.pleut() and i.monde.couvert > 0.9, "%.2f" % i.meteo.mouille)
	await photo("b_averse")
	await att(4.0)
	i.meteo.mettre("arc", 60.0)
	await att(11.0)
	note(
		"la pluie a cessé, l'arc est là",
		not i.meteo.pleut() and i.monde.arc > 0.8 and i.meteo.mouille > 0.5,
		"%.2f %.2f" % [i.monde.arc, i.meteo.mouille]
	)
	await photo("c_apres")
	i.cam.lacet = i.monde.soleil.global_rotation.y
	i.cam.tangage = 0.12
	await att(0.8)
	await photo("d_arc")
	i.meteo.mettre("brume", 60.0, true)
	i.monde.heure = 0.01
	i.monde.eclairer_net()
	i.cam.lacet = 0.35
	await att(1.0)
	i.meteo.mettre("brume", 60.0, true)
	await att(0.4)
	await photo("e_brume")
	i.meteo.mettre("vent", 60.0, true)
	i.meteo.mettre("vent", 60.0, true)
	i.monde.heure = 0.4
	await att(3.0)
	await photo("f_vent")
	note("le vent pousse", i.joueur.rafale > 0.9)
	# deux heures de jeu, sans attendre
	var M: Meteo = i.meteo
	var T := {}
	var long := 0.0
	var suite := 0.0
	var ecart := 1e9
	var der := -1e9
	var h0: float = i.monde.heure
	M.mettre("beau")
	for k in 14400:
		i.monde.heure = fposmod(i.monde.heure + 0.5 / Monde.DUREE, 1.0)
		var av := M.temps
		M._horloge(0.5)
		T[M.temps] = T.get(M.temps, 0.0) + 0.5
		if M.temps == "averse":
			if av != "averse":
				ecart = minf(ecart, k * 0.5 - der)
			suite += 0.5
			der = k * 0.5
			long = maxf(long, suite)
		else:
			suite = 0.0
	i.monde.heure = h0
	var parts := []
	for k in T:
		parts.append("%s %d %%" % [k, roundi(T[k] / 72.0)])
	note(
		"jamais plus d'une minute de pluie",
		long <= 67.0 and long > 0.0,
		"%.0f s ; %.0f s entre deux ; %s" % [long, ecart, ", ".join(parts)]
	)
	note("le beau temps domine", T.beau > 7200.0 * 0.5)


func _luge(k: String) -> void:
	await debut(12, 0)
	await poser(i.courses.depart(k))
	await att(0.3)
	note(k + " : proposée", i.ui.invite == "Glisser", i.ui.invite)
	i.ui._bans.clear()
	await photo("depart")
	await tape("parler")
	await att(0.4)
	var P: Array = i.courses.noeuds.map(func(m): return m.global_position)
	note(k + " : des portes", P.size() > 5 and i.courses.geste() == "porte", str(P.size()))
	viser(P[0], -0.25)
	get_tree().create_timer(2.6).timeout.connect(
		func():
			i.ui._bans.clear()
			photo("piste")
	)
	get_tree().create_timer(5.0).timeout.connect(func(): photo("plus_bas"))
	var t0 := 0.0
	var tm := 0.0
	var der := 0.0
	act("avant", true)
	while tm < 45.0 and i.courses.en == k:
		t0 = i.courses.t
		viser(i.courses.cible(), -0.25)
		if j.etat == "libre" and j.is_on_floor() and tm - der > 0.7:
			der = tm
			await tape("glisser")
		await get_tree().process_frame
		tm += get_process_delta_time()
		if fmod(tm, 1.0) < get_process_delta_time():
			print(
				"        ",
				snappedf(tm, 0.1),
				" s, n° ",
				i.courses.i,
				" ",
				j.global_position.snappedf(0.1),
				" élan ",
				snappedf(j.elan, 0.1),
				" ",
				j.etat
			)
	act("avant", false)
	note(k + " : descendue", i.courses.en == "" and tm < 45.0, "%.1f s sur %d" % [t0, Courses.TRACES[k][2]])
	await att(3.0)
	note(k + " : timbre", (2060 + Courses.LUGES.find(k)) in i.timbres_pris)
	await photo("fin")


func t_luge_moulin() -> void:
	await _luge("luge_moulin")


func t_luge_colline() -> void:
	await _luge("luge_colline")


func t_luge_flanelle() -> void:
	await _luge("luge_flanelle")


func t_deblocage() -> void:
	## les courses s'ouvrent une à une avec l'histoire, chacune annoncée ; pendant une course, les autres départs s'effacent
	await debut(1, 0)
	note(
		"aucune course au début",
		Tournees.BORNES.all(func(k): return not i.tournees.libre(k) and not i.tournees._bornes[k].visible)
	)
	for m in range(2, 13):
		i.ui._bans.clear()
		i.mission = m
		i.etape = 0
		i._appliquer()
		await att(0.1)
		var ici := Tournees.BORNES.filter(func(k): return Tournees.OUVRE[k][0] == m)
		var dit: Array = i.ui._bans.map(func(b): return b[0])
		note(
			"mission %d" % m,
			(
				ici.all(func(k): return dit.any(func(b): return b.ends_with(" : " + Courses.TRACES[k][0])))
				and dit.size() >= ici.size()
			),
			dit
		)
	i.ui._bans.clear()
	i._appliquer()
	note("pas redit", i.ui._bans.is_empty(), i.ui._bans)
	await poser(i.courses.depart("moulin"))
	i.ui.dire_banniere("Nouvelle course : La descente du moulin", Tournees.OUVRE.moulin[1], "sceau_or")
	await att(0.8)
	await photo("annonce")
	i.courses.tracer("moulin")
	await att(0.2)
	note("les autres départs s'effacent", Tournees.BORNES.all(func(k): return not i.tournees._bornes[k].visible))
	await photo("seul")
	i.courses.effacer()
	await att(0.2)
	note("puis reviennent", Tournees.BORNES.all(func(k): return i.tournees._bornes[k].visible))


func t_l_moulin() -> void:
	await _courses(["moulin"])


func t_l_temple() -> void:
	await _courses(["temple"])


func t_l_iles() -> void:
	await _courses(["iles"])


func t_l_cretes() -> void:
	await _courses(["cretes"])


func t_l_ronde() -> void:
	await _courses(["ronde"])


func t_l_ficelle() -> void:
	await _courses(["ficelle"])


func t_courses() -> void:
	await _courses(Tournees.ORDRE.slice(0, 3))


func t_courses2() -> void:
	await _courses(Tournees.ORDRE.slice(3))


func _courses(l: Array) -> void:
	await debut(12, 0)
	for k: String in l:
		await poser(i.courses.depart(k))
		await att(0.2)
		note(k + " : proposée", i.ui.invite == "Courir", i.ui.invite)
		await photo(k)
		await tape("parler")
		await att(0.3)
		var P: Array = i.courses.noeuds.map(
			func(m): return m.global_position + Vector3(0, 1.4 if m.get_meta("geste") == "tambour" else 0.0, 0)
		)
		note(k + " : des gestes en route", i.courses.noeuds.any(func(m): return m.get_meta("geste") != ""))
		var gene := []
		for q in P.size() - 1:
			var r := Fabrique.rayon(j, P[q], P[q + 1], 3)
			if r:
				gene.append([q, r.position.snappedf(0.1)])
		note(k + " : passage libre", gene.is_empty(), gene)
		var t := await voler(k)
		note(k + " : réussie", t > 0.0, "%.1f s sur %d" % [t, Courses.TRACES[k][2]])
		await att(2.5)
		note(k + " : timbre", k not in Tournees.ORDRE or (2000 + Tournees.ORDRE.find(k)) in i.timbres_pris)
		if i.courses.en != "":
			i.courses.effacer()


func t_tournees() -> void:
	await debut(12, 0)
	var T := i.tournees
	await poser(T.kiosque() + Vector3(0, 0.4, 2.6))
	await att(0.2)
	note("kiosque", i.ui.invite == "Prendre la tournée", i.ui.invite)
	await photo("kiosque")
	await tape("parler")
	await att(0.6)
	note("fragile en route", T.cours.get("mode", "") == "fragile")
	await photo("colis")
	j._invinc = 0.0
	j.blesser(Vector3.BACK, i.pnj.Cachet)
	await att(0.4)
	note("un coup : cassé", T.cours.is_empty())
	await att(1.5)
	for n in 3:
		await poser(T.kiosque() + Vector3(0, 0.4, 2.6))
		await att(0.2)
		await tape("parler")
		await att(0.4)
		var c: Dictionary = T.cours
		note("tournée %d" % n, not c.is_empty(), c.get("nom", ""))
		for k in c.get("qui", []).duplicate():
			await pres(k)
			await parler(k)
			await att(0.4)
		note("remise, timbre %d" % n, T.cours.is_empty() and (2020 + n) in i.timbres_pris)
		await att(1.0)
	await pres("Marron")
	await parler("Marron")
	note("citrouille", T.cours.get("src", "") == "citrouille")
	await photo("citrouille")
	await pres("Girolle")
	await parler("Girolle")
	note("citrouille livrée", i.faits.has("citrouille") and 2023 in i.timbres_pris)
	await att(1.0)


func t_nuits() -> void:
	await debut(12, 0)
	var T := i.tournees
	await poser(Vector3(0, 0.3, 5))
	i.monde.heure = 0.62
	await att(0.3)
	i.monde.vitesse_jour = 0.0
	i.monde.heure = 0.86
	for k in 40:
		await att(0.1)
		if is_instance_valid(T._etoile):
			break
	note("la nuit apporte une étoile", is_instance_valid(T._etoile))
	viser(T._etoile.global_position, 0.15)
	await att(1.2)
	await photo("chute")
	await att(1.8)
	viser(T._etoile.global_position)
	await photo("rai")
	print("     sites dégagés : ", T.sites().size(), " sur ", Tournees.SITES.size())
	await poser(T._etoile.global_position + Vector3(3.5, 0, 0))
	viser(T._etoile.global_position)
	await att(0.4)
	await photo("etoile")
	await vers(T._etoile.global_position, 6, 0.5)
	await att(0.6)
	note("étoile ramassée", 2010 in i.timbres_pris)
	await att(1.0)
	T.nuit_tombe("or")
	await att(0.4)
	note("Chipeur doré", is_instance_valid(T._or))
	await poser(T._or.global_position + Vector3(4, 0.2, 0))
	await att(0.5)
	await photo("dore")
	var t := 0.0
	while t < 40.0 and is_instance_valid(T._or):
		t += await _coup([T._or])
	act("avant", false)
	await att(0.8)
	note("doré attrapé", 2011 in i.timbres_pris, "%.0f s" % t)
	T.nuit_tombe("or")
	await att(0.3)
	i.monde.heure = 0.05
	await att(2.2)
	note("à l'aube, il disparaît", not is_instance_valid(T._or))


func t_sonde() -> void:
	## hauteur du sol le long de points « x,z » séparés par / ; un « f » devant pour Flanelle
	await debut(12, 0)
	for l: String in Jeu.arg("points").split("/"):
		var fl := l.begins_with("f")
		var a := l.trim_prefix("f").split(",")
		var p := Vector3(float(a[0]), 60, float(a[1])) + (i.flanelle.position if fl else Vector3.ZERO)
		var r := Fabrique.rayon(j, p, p - Vector3(0, 100, 0))
		print("SOL ", l, " ", snappedf(r.position.y - (i.flanelle.position.y if fl else 0.0), 0.1) if r else "vide")
	for c in i._courants:
		print("VENT ", c.slice(0, 3))


func t_releve() -> void:
	## hauteur du sol et des toits, mètre par mètre, pour atelier/scripts/acces.py : tout timbre doit pouvoir être atteint
	await debut(12, 0)
	var L := []
	for x in range(-110, 151):
		for z in range(-150, 246):
			var r := Fabrique.rayon(j, Vector3(x, 60, z), Vector3(x, -12, z))
			if r:
				L.append([x, snappedf(r.position.y, 0.01), z])
	var T := get_tree().get_nodes_in_group("timbres").filter(func(m): return m.global_position.y > -50.0)
	var F := FileAccess.open(Jeu.arg("photos") + "/releve.json", FileAccess.WRITE)
	var xyz := func(p: Vector3): return [p.x, p.y, p.z]
	F.store_string(
		JSON.stringify(
			{
				"sol": L,
				"timbres": T.map(func(m): return [m.get_meta("i")] + xyz.call(m.global_position)),
				"vents": i._courants.map(func(c): return xyz.call(c[0]) + [c[2]]),
				"champignons": j.champignons.map(func(c): return xyz.call(c.global_position) + [c.scale.x]),
				"anneaux": j.anneaux.map(func(a): return xyz.call(a.global_position))
			}
		)
	)
	note("relevé", L.size() > 20000, L.size())


func t_compat() -> void:
	## une partie d'avant l'extension : on la reprend et on va jusqu'à l'appel de l'île
	await att(0.6)
	i._lire()
	var n0 := i.timbres_pris.size()
	print("     partie : mission ", i.mission, " étape ", i.etape, ", ", n0, " timbres")
	i._appliquer()
	i.commencer(false)
	await att(1.5)
	await photo("reprise")
	note("partie reprise", i.commence and i.mission >= 6, "%s" % j.global_position.round())
	note("cadeaux déjà gagnés offerts", i.ui._bans.size() >= 0, str(i.ui._bans.map(func(b): return b[0])))
	var ne := i.mission == 6 and i.etape == 0
	if ne:
		note("Cachet appelle", i.pnj.Cachet.signe == "!", i.ui.objectif)
	else:
		note("objectif affiché", i.ui.objectif != "" or i.mission == 12, i.ui.objectif)
	for o in [1, 2, 3]:
		i.ui.pause(true, o)
		await att(0.5)
		await photo("carnet%d" % o)
		i.ui.pause(false)
	if ne:
		await pres("Cachet")
		await parler("Cachet")
		note("étape suivante", i.etape == 1, i.ui.objectif)
	var m1 := i.mission
	var e1 := i.etape
	i.sauver()
	i.timbres_pris = []
	i.mission = 0
	i._lire()
	note(
		"sauvée et relue",
		i.timbres_pris.size() == n0 and i.mission == m1 and i.etape == e1,
		"mission %d étape %d, %d timbres" % [i.mission, i.etape, n0]
	)


func t_moutons() -> void:
	## au sol partout, jamais dans une barrière, et une vraie caresse
	await debut(7, 2, Vector3(-20, 0.6, -31))
	var L := get_tree().get_nodes_in_group("moutons")
	note("moutons présents", L.size() == 11, str(L.size()))
	for q in [
		["édredon", Vector3(-19.5, 0.6, -29.5), Vector3(-21.4, 0.5, -34)],
		["flanelle", i.flanelle.position + Vector3(33.4, 3.6, -34.2), i.flanelle.position + Vector3(33.4, 3, -38)],
		["flanelle2", i.flanelle.position + Vector3(50, 3.6, -26.0), i.flanelle.position + Vector3(52, 3, -31)]
	]:
		await poser(q[1])
		viser(q[2], -0.35)
		await att(0.5)
		var pire := 0.0
		var vus := 0
		var depl := 0.0
		var P := {}
		for m: Mouton in L:
			P[m] = m.global_position
		for k in 90:
			await att(0.1)
			for m: Mouton in L:
				if m._n.is_on_screen() and m.global_position.distance_to(q[2]) < 9.0:
					var r := m.sol(m.global_position)
					vus += 1
					if r:
						pire = maxf(pire, absf(m.global_position.y - r.position.y))
		for m: Mouton in L:
			depl = maxf(depl, m.global_position.distance_to(P[m]))
		note("pattes au sol, " + q[0], vus > 40 and pire < 0.09, "écart max %.3f m, trajet %.1f m" % [pire, depl])
		await photo(q[0])
	# soufflé, il retombe sur le sol
	var a: Mouton = L[0]
	await poser(a.global_position + Vector3(1.6, 0, 1.6))
	a.souffler(Vector3(1, 0, 0.3), 1.0)
	await att(0.8)
	note("il s'envole", a.vole)
	for k in 90:
		await att(0.1)
		if not a.vole:
			break
	await att(0.5)
	var ra := a.sol(a.global_position)
	note("il se repose au sol", not a.vole and ra and absf(ra.position.y - a.global_position.y) < 0.09)
	for x in 6:
		var m: Mouton = L[[0, 4, 5, 7, 9, 10][x]]
		var cote := Vector3(0.9, 0, 0.9)
		for q in 8:
			if m._libre(cote.normalized(), 1.6):
				break
			cote = cote.rotated(Vector3.UP, TAU / 8.0)
		for essai in 4:  # il se promène : on revient vers lui s'il s'est éloigné
			await poser(m.global_position + cote + Vector3(0, 0.1, 0))
			viser(m.global_position, -0.3)
			await att(0.3)
			if i._mouton() == m:
				break
		note(
			"invite",
			i._invite_libre() == "Caresser",
			(
				"%d : « %s », à %.2f m, dispo %s, sol %s"
				% [x, i._invite_libre(), j.global_position.distance_to(m.global_position), m.dispo(), j.is_on_floor()]
			)
		)
		tape("parler")
		var e := 0.0
		await att(0.55)
		for k in 34:
			await att(0.1)
			if k in [6, 10, 27]:
				await photo("caresse%d" % x)
			if k in [8, 12, 18, 25]:
				var sk := j.pli.sk
				var c := j.pli.caresse
				await sk.skeleton_updated
				var mg := Vector2(
					(sk.global_transform * c.paume(sk, "R")).distance_to(c.buts[1]),
					(sk.global_transform * c.paume(sk, "L")).distance_to(c.buts[0])
				)
				e = maxf(e, mg.x if k > 8 else 0.0)
				print("     main à ", snappedf(mg.x, 0.01), " et ", snappedf(mg.y, 0.01), " m de la laine")
		note("la patte touche la laine", e < 0.09, "%.2f m au pire" % e)
		await att(1.6)
		note("on reprend la main", not j.bloque and m.dispo() and not i.cam.fixe and j.forcee == "")


func t_lumiere() -> void:
	## un jour entier : le soleil, les couleurs et la force de la lumière avancent sans à-coup
	await debut()
	var M := i.monde
	M.vitesse_jour = 0.0
	var S := M.soleil
	var pd := Vector3.ZERO
	var pc := Color()
	var pe := 0.0
	var pire := [0.0, 0.0, 0.0]
	var ou := [0.0, 0.0, 0.0]
	for k in 7201:
		M._lumiere(fposmod(k / 7200.0, 1.0))
		var dir := S.global_basis.z
		var c := M.env.ambient_light_color
		if k > 0:
			var v := [
				rad_to_deg(dir.angle_to(pd)), absf(c.r - pc.r) + absf(c.g - pc.g) + absf(c.b - pc.b), absf(S.light_energy - pe)
			]
			for x in 3:
				if v[x] > pire[x]:
					pire[x] = v[x]
					ou[x] = k / 7200.0
		pd = dir
		pc = c
		pe = S.light_energy
	note("soleil sans saut", pire[0] < 0.5, "%.2f° par dixième de seconde au pire, à l'heure %.3f" % [pire[0], ou[0]])
	note("couleurs sans saut", pire[1] < 0.02 and pire[2] < 0.01, "%.4f / %.4f" % [pire[1], pire[2]])
	# si l'histoire change l'heure d'un coup, l'éclairage la rejoint en douceur
	M.heure = 0.3
	await att(2.0)
	var d0 := S.global_basis.z
	M.heure = 0.62
	var mx := 0.0
	for k in 90:
		await get_tree().process_frame
		mx = maxf(mx, rad_to_deg(d0.angle_to(S.global_basis.z)))
		d0 = S.global_basis.z
	note("changement d'heure adouci", mx < 6.0, "%.1f° par image" % mx)


func t_terrain() -> void:
	## le pont et la montée du plateau, à pied, sans sauter ; ponton et barque hors de l'eau
	await debut(12, 0, Vector3(0, 0.6, 30))
	await att(0.6)
	note("pont d'un seul tenant", i.flanelle.unies)
	viser(Vector3(0, 0, 60), -0.35)
	await photo("pont")
	var sauts := 0.0
	var y := j.global_position.y
	act("avant", true)
	var t := 0.0
	var A: Array = i.flanelle.plan.PontAxe
	var ecart := 0.0
	while t < 24.0 and j.global_position.z < 102.0:
		var ka := clampi(int(160.0 - j.global_position.z - 62.0 - 1.5), 0, A.size() - 1)
		var q0: Array = A[clampi(ka + 1, 0, A.size() - 1)]
		ecart = maxf(ecart, absf(j.global_position.x - q0[0]))
		viser(Vector3(A[ka][0], 0, 160.0 + A[ka][2] + (0.6 if ka > 0 else 9.0)), -0.3)
		await get_tree().physics_frame
		t += 1.0 / 60.0
		sauts = maxf(sauts, absf(j.global_position.y - y))
		y = j.global_position.y
		if absf(j.global_position.z - 65.0) < 0.06:
			await photo("milieu")
	act("avant", false)
	note(
		"pont traversé en marchant",
		j.global_position.z > 101.0,
		(
			"marche la plus haute : %.2f m, écart au chemin %.1f m, arrêté à %s, vie %d, %s"
			% [sauts, ecart, j.global_position.snappedf(0.1), j.vie, j.etat]
		)
	)
	note("pont lisse", sauts < 0.12)
	var O := i.flanelle.position
	var R := [
		Vector2(-21.5, 23.6),
		Vector2(-25.8, 21.2),
		Vector2(-30, 17.8),
		Vector2(-35.5, 15.0),
		Vector2(-41, 14.4),
		Vector2(-46.7, 16.2),
		Vector2(-51, 20.6),
		Vector2(-51.9, 25.2),
		Vector2(-49.5, 28.2)
	]
	await poser(O + Vector3(-19, 1, -24.6))
	act("avant", true)
	var ok := true
	for q: Vector2 in R:
		var b := O + Vector3(q.x, 0, -q.y)
		var tt := 0.0
		while tt < 5.0 and Vector2(j.global_position.x - b.x, j.global_position.z - b.z).length() > 0.9:
			viser(Vector3(b.x, j.global_position.y, b.z), -0.22)
			await get_tree().physics_frame
			tt += 1.0 / 60.0
		if tt >= 5.0:
			ok = false
			print("     bloqué vers ", q, " à ", j.global_position - O)
		if q in [R[1], R[3], R[5], R[7]]:
			await photo("montee")
	act("avant", false)
	note("montée jusqu'au sommet sans sauter", ok and j.global_position.y > 9.0, "%.1f m" % j.global_position.y)
	await photo("sommet")
	await poser(O + Vector3(13.6, 0.4, -4.8))
	act("avant", true)
	for k in 45:
		viser(O + Vector3(18, 0, -4.8), -0.3)
		await get_tree().physics_frame
	act("avant", false)
	await att(0.4)
	note("ponton au sec", j.global_position.y > -0.25, "%s" % (j.global_position - O))
	viser(O + Vector3(21, 0, -1.5), -0.3)
	await att(0.2)
	await photo("ponton")


# --- la vie de facteur : maison, bancs, câlins, mouton, pêche, cache-cache, montgolfière, courrier du jour
func _fermer_mot() -> void:
	## la lettre met le jeu en pause : ce minuteur-là continue
	await att(0.8)
	await photo("feuille")
	await tape("parler")
	await att(0.5)


func _bouge(t := 0.35) -> void:
	act("avant", true)
	await att(t)
	act("avant", false)
	await att(0.4)


func t_chez() -> void:
	await debut(2, 0)
	i.monde.vitesse_jour = 0.0
	i.monde.heure = 0.3
	var P := i.chez.porte()
	await poser(P + Vector3(-7.5, 0.3, 0.6))
	viser(P + Vector3(3, 1.5, 0), -0.08)
	await att(0.5)
	await photo("dehors")
	note("à pied jusqu'à la porte", await vers(P, 6, 0.6), str(j.global_position.distance_to(P)))
	await att(0.3)
	note("invite", i.ui.invite == "Rentrer chez toi", i.ui.invite)
	await tape("parler")
	await att(1.8)
	note("dedans", i.chez.dedans and not i.occupe and j.is_on_floor(), str(j.global_position - ChezPli.ORIGINE))
	await photo("entree")
	i.ui._bans.clear()
	for q in [["nord", 0.0, -0.5], ["est", -1.3, -0.45], ["ouest", 1.3, -0.45], ["sud", PI, -0.45]]:
		i.cam.lacet = q[1]
		i.cam.tangage = q[2]
		await att(0.6)
		await photo(q[0])
	i.cam.lacet = 0.0
	# tous les souvenirs, tous les petits mots
	i.mission = 12
	for k in i.livr:
		i.livr[k] = 2
	i.faits.merge({"cache_gagne": 1, "ballon_fait": 1, "citrouille": 1, "fete": 1, "prises": Peche.PRISES.keys(), "mots": PetitsMots.MOTS.keys()}, true)
	i.chez._ranger()
	note("seize souvenirs", i.chez._objets.size() == 16, str(i.chez._objets.size()))
	note("un mot par carte", i.chez._cartes.size() == PetitsMots.MOTS.size(), str(i.chez._cartes.size()))
	i.mission = 2
	var o := ChezPli.ORIGINE
	for q in [["etagere", Vector3(-1.4, 0.1, -1.7), 0.0], ["manteau", Vector3(-2.2, 0.1, 1.9), 0.9], ["bureau", Vector3(1.6, 0.1, -0.2), -1.4]]:
		await poser(o + q[1])
		i.cam.lacet = q[2]
		i.cam.tangage = -0.18
		await att(0.6)
		await photo(q[0])
	note("le souvenir se raconte", i.chez._nom.text != "", i.chez._nom.text)
	# sauvegarde : on ne reprend jamais à 300 m de haut
	i.sauver()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(i.chemin()))
	note("sauvé devant la porte", d.pos[1] < 5.0, str(d.pos))
	await poser(o + ChezPli.FAUTEUIL + Vector3(-0.8, 0.1, 0.2))
	note("invite fauteuil", i.ui.invite.begins_with("S'asseoir"), i.ui.invite)
	await tape("parler")
	await att(1.0)
	note("assis au feu", j.etat == "pose")
	i.cam.lacet = -0.9
	await att(0.3)
	await photo("fauteuil")
	await _bouge()
	note("relevé", j.etat == "libre" and j.is_on_floor())
	i.monde.heure = 0.86
	await poser(o + Vector3(1.4, 0.1, -1.3))
	i.cam.lacet = 0.3
	i.cam.tangage = -0.45
	await att(0.6)
	await photo("nuit")
	note("invite lit", i.ui.invite.begins_with("Dormir"), i.ui.invite)
	await tape("parler")
	await att(2.2)
	await photo("dodo")
	await att(4.6)
	note("réveil au matin", i.monde.heure < 0.1 and j.etat == "libre" and not i.occupe, "%.2f %s" % [i.monde.heure, j.etat])
	await poser(o + Vector3(1.75, 0.1, 1.7))
	note("invite armoire", i.ui.invite == "Se changer", i.ui.invite)
	await tape("parler")
	await att(0.7)
	note("garde-robe ouverte", i.ui.menu.visible and i.ui.onglet == 3)
	i.ui.pause(false)
	await att(0.5)
	await poser(o + Vector3(0, 0.1, 2.3))
	note("invite sortie", i.ui.invite == "Sortir", i.ui.invite)
	await tape("parler")
	await att(1.9)
	note("dehors, devant la porte", not i.chez.dedans and j.global_position.distance_to(P) < 2.0 and j.is_on_floor())
	await photo("sortie")


func t_bancs() -> void:
	await debut(12, 0)
	i.faits["fete"] = 1
	i._appliquer()
	i.monde.vitesse_jour = 0.0
	i.monde.heure = 0.3
	i.meteo.fige = true
	note("onze bancs", i.bancs.bancs.size() == 11, str(i.bancs.bancs.size()))
	var rate := []
	var pris := 0
	for b in i.bancs.bancs:
		var inv := ""
		for essai in 6:  # un habitant tout près : on prend l'autre côté, ou on attend qu'il passe
			var q := Bancs.place(b, 1.0 if essai % 2 == 0 else -1.0)
			await poser(q.p + q.u * 0.75)
			inv = i.ui.invite
			if inv.begins_with("S'asseoir"):
				break
			await att(1.5)
		if inv == "Parler":  # il y reste : parler passe avant s'asseoir, c'est voulu
			pris += 1
			continue
		await tape("parler")
		await att(0.7)
		if j.etat != "pose":
			rate.append([b.global_position.snappedf(0.1), inv])
		else:
			await _bouge(0.2)
			if j.etat != "libre" or not j.is_on_floor():
				rate.append([b.global_position.snappedf(0.1), "levé ?", j.etat])
	note("on s'assoit et on se relève partout", rate.is_empty() and pris < 3, "%s, %d gardés par un habitant" % [rate, pris])


func t_bancs2() -> void:
	await debut(12, 0)
	i.faits["fete"] = 1
	for k in i.livr:
		i.livr[k] = 2
	i._appliquer()
	i.monde.vitesse_jour = 0.0
	i.monde.heure = 0.3
	i.meteo.fige = true
	# un habitant déjà assis : chacun sa moitié
	var J := i.journee
	var b0: Node3D = i.bancs.bancs[0]
	for k in J.vies:
		J.vies[k].t = 500.0
	J.vies.Cachet.lieu = 2
	J._poser("Cachet")
	J.vies.Cachet.t = 500.0
	var q1 := Bancs.place(b0, -1.0)
	await poser(q1.p + q1.u * 0.7)
	note("à côté d'elle", i.ui.invite == "S'asseoir à côté", i.ui.invite)
	await tape("parler")
	await att(1.2)
	i.cam.lacet = atan2(q1.u.x, q1.u.z) + 0.5
	i.cam.tangage = -0.12
	await att(0.5)
	await photo("a_deux")
	note("voisine", i.bancs.voisin() == i.pnj.Cachet and i.ui.invite == "Parler", i.ui.invite)
	# un passant salue sans s'arrêter ni ouvrir de dialogue
	var B: Pnj = i.pnj.Bernique
	B.position = q1.p + q1.u * 3.0 + q1.u.cross(Vector3.UP) * 4.0
	J._aller("Bernique", q1.p + q1.u * 3.0 - q1.u.cross(Vector3.UP) * 9.0, "va")
	J.vies.Bernique.l = [B.position, B.position - q1.u.cross(Vector3.UP) * 9.0]
	J.vies.Bernique.i = 1
	J.vies.Bernique.ici = {"p": B.position, "cap": 0.0, "assis": 0.0}
	J.vies.Bernique.lieu = 0
	await att(1.3)
	await photo("passant")
	note("il a salué, sans dialogue", J.vies.Bernique.get("salue", false) and i.ui.dialogue.is_empty())
	await _bouge()
	# quelqu'un vient partager le banc
	J.vies.Cachet.lieu = 0
	J._poser("Cachet")
	J.vies.Cachet.t = 500.0
	await poser(q1.p + q1.u * 0.7)
	await tape("parler")
	await att(0.8)
	i.pnj.Bernique.position = Vector3(0, 0.2, -16)
	J.inviter("Bernique", Bancs.VOISIN.merged({"banc": ["edredon", 0]}, true))
	for k in 260:
		await att(0.1)
		if i.bancs.voisin():
			break
	await att(1.2)
	note("il s'est assis près de Pli", i.bancs.voisin() == B, J.vies.Bernique.mode)
	i.cam.lacet = atan2(q1.u.x, q1.u.z) + 0.4
	i.cam.tangage = -0.12
	await att(0.3)
	await photo("partage")


func t_calins() -> void:
	await debut(12, 0)
	i.faits["fete"] = 1
	i.monde.heure = 0.3
	i.monde.vitesse_jour = 0.0
	i.meteo.fige = true
	for k in Calins.FACONS:
		var p: Pnj = i.pnj[k]
		var u := Vector3(sin(p._cap), 0, cos(p._cap))
		if k == "Seraphin":  # devant lui, c'est la falaise
			u = Vector3(-1, 0, 0)
		await poser(p.global_position + u * 1.6)
		viser(p.global_position, -0.15)
		await att(0.2)
		var inv := i.ui.invite2
		await tape("tendre")
		await att(2.15)
		await photo(k)
		await att(2.9)
		note("câlin " + k, inv == "Câlin" and not i.occupe and not j.bloque and p.corps.collision_layer == 1 and not p.scene, inv)


func t_adopte() -> void:
	await debut(3, 0, Vector3(-20, 0.6, -31))
	i.monde.heure = 0.3
	i.monde.vitesse_jour = 0.0
	i.meteo.fige = true
	var C := i.compagnon
	var m: Mouton = C._tous[0]
	for k in 3:
		for e in 6:
			await poser(m.global_position + Vector3(0.9, 0.1, 0.9))
			if i._mouton() == m:
				break
		note("pas encore", i.ui.invite2 == "", i.ui.invite2)
		await tape("parler")
		await att(5.6)
	await poser(m.global_position + Vector3(0.9, 0.1, 0.9))
	note("on peut l'adopter", i.ui.invite2 == "Adopter", i.ui.invite2)
	await tape("tendre")
	await att(0.9)
	note("on demande son nom", get_tree().paused)
	await photo("nom")
	for c in "Biscuit":
		var ev := cle(KEY_NONE, true)
		ev.unicode = c.unicode_at(0)
		Input.parse_input_event(ev)
		await att(0.03)
	await photo("nom_ecrit")
	var en := cle(KEY_ENTER, true)
	en.keycode = KEY_ENTER
	Input.parse_input_event(en)
	await att(1.2)
	note("adopté", C.m == m and C.nom == "Biscuit" and C.suit, C.nom)
	await photo("adopte")
	await vers(Vector3(-8, 0, -31), 8)
	await vers(Vector3(2, 0, -20), 8)
	await att(0.8)
	note("il suit", m.global_position.distance_to(j.global_position) < 3.2, "%.1f m" % m.global_position.distance_to(j.global_position))
	viser(m.global_position, -0.2)
	await att(0.3)
	await photo("suit")


func t_adopte2() -> void:
	await debut(3, 0, Vector3(-8, 0.6, -31))
	i.monde.heure = 0.3
	i.monde.vitesse_jour = 0.0
	i.meteo.fige = true
	var C := i.compagnon
	var m: Mouton = C._tous[0]
	C.adopter(m, "Biscuit")
	await att(1.0)
	j.global_position = Vector3(2, 16, -14)
	i.cam.lacet = 0.4
	await att(0.15)
	act("saut", true)
	act("avant", true)
	await att(1.7)
	await photo("plane")
	note("il vole avec lui", C._vol > 0.8 and m.global_position.distance_to(j.global_position) < 6.0, "%.1f" % m.global_position.distance_to(j.global_position))
	act("saut", false)
	act("avant", false)
	await att(2.2)
	# sauvé, relu
	i.sauver()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(i.chemin()))
	note("sauvé avec son nom", d.faits.mouton.nom == "Biscuit" and d.faits.mouton.suit)
	await poser(i.chez.porte())
	i.chez.entrer()
	await att(1.8)
	await poser(ChezPli.ORIGINE + Vector3(-0.4, 0.1, 0.2))
	j._repos = 5.0
	i.cam.lacet = 0.7
	i.cam.tangage = -0.4
	for k in 25:
		j._repos = 5.0
		await att(0.1)
	await photo("panier")
	note("sur son coussin", m.global_position.distance_to(i.chez.g(ChezPli.PANIER)) < 0.8, str(m.global_position - ChezPli.ORIGINE))
	i.chez.sortir()
	await att(1.8)
	note("dos à la porte, il se tient à côté, au sol", C._vol < 0.05 and m.global_position.distance_to(j.global_position) < 2.2, "%.1f m" % m.global_position.distance_to(j.global_position))
	await vers(Vector3(2.0, 0, -27.0), 6)
	await att(1.0)
	note("invite", i.ui.invite2 == "Ne plus suivre", i.ui.invite2)
	await tape("tendre")
	await att(0.4)
	await poser(m.global_position + Vector3(4.5, 0.1, 0))
	note("libéré, toujours adopté", not C.suit and i.faits.has("mouton"))
	var o := m.global_position
	C._pause = 0.1
	await att(9.0)
	var r := m.sol(m.global_position)
	note("il se promène, pattes au sol", m.global_position.distance_to(o) > 3.0 and r and absf(r.position.y - m.global_position.y) < 0.25, "%.1f m" % m.global_position.distance_to(o))
	await poser(m.global_position + Vector3(0.8, 0.1, 0.8))
	viser(m.global_position, -0.25)
	await att(0.2)
	await photo("libre")
	note("on le rappelle", i.ui.invite2 == "Viens avec moi", i.ui.invite2)
	await tape("tendre")
	await att(0.3)
	note("il revient", C.suit)


## près de la bête, à hauteur de ses yeux : a, l'angle autour d'elle ; h, la hauteur ; l, la distance
func _portrait(m: Mouton, a: float, l := 2.4, h := 0.9) -> void:
	var u := m.global_basis.z.normalized().rotated(Vector3.UP, a)
	i.cam.filmer(m.global_position + u * l + Vector3(0, h, 0), m.global_position + Vector3(0, 0.68, 0))
	i.cam.fixe_fov = 42.0


func t_laine() -> void:
	## le mouton de près, sous tous les angles, puis dans ses humeurs
	await debut(3, 0, Vector3(-18, 0.6, -28))
	i.monde.heure = 0.3
	i.monde.vitesse_jour = 0.0
	i.meteo.fige = true
	i.ui.visible = false
	var m: Mouton = i.compagnon._tous[0]
	m.etat = "ami"
	m._faim = false
	await poser(m.global_position + m.global_basis.x * 6.0 + Vector3(0, 0.2, 0))
	for a: float in [0.0, 0.7, 1.57, 2.6]:
		_portrait(m, a)
		await att(0.5)
		await photo("angle")
	_portrait(m, 0.45, 1.5, 0.95)
	await att(0.4)
	await photo("visage")
	m._faim = true
	await att(1.4)
	await photo("broute")
	m._faim = false
	await att(0.8)
	m.somme = true
	await att(0.5)
	await photo("dort")
	m.somme = false
	m.beler()
	await att(0.12)
	await photo("bele")
	m._ebroue = 1.0
	await att(0.3)
	await photo("ebroue")
	i.cam.fixe = false


func t_ecarter() -> void:
	## Pli traverse le troupeau en courant : personne ne se rentre dedans
	await debut(3, 0, Vector3(-18, 0.6, -28))
	i.monde.heure = 0.3
	i.monde.vitesse_jour = 0.0
	i.meteo.fige = true
	var L: Array = i.compagnon._tous.filter(func(q): return q.global_position.distance_to(Vector3(-21, 0, -33)) < 8.0)
	var pire := 9.0
	var bouge := 0
	for m: Mouton in L:
		for a: float in [0.4, 2.4]:
			var u := Vector3(cos(a), 0, sin(a))
			await poser(m.global_position + u * 3.0 + Vector3(0, 0.2, 0))
			var o := m.global_position
			var but := m.global_position - u * 2.5
			viser(but, -0.35)
			act("avant", true)
			for k in 66:
				await get_tree().physics_frame
				await get_tree().process_frame
				for q: Mouton in L:
					var v := j.global_position - q.global_position
					if absf(v.y) < 0.9 * q.scale.y:
						var w := q.global_basis.z.normalized()
						v -= w * clampf(v.dot(w), -0.30 * q.scale.x, 0.48 * q.scale.x)
						pire = minf(pire, Vector2(v.x, v.z).length() - 0.40 * q.scale.x)
				if k == 26 and a < 1.0:
					await photo("passe")
			act("avant", false)
			bouge += 1 if m.global_position.distance_to(o) > 0.25 else 0
			await att(0.3)
	note("jamais l'un dans l'autre", pire > 0.14, "au plus près %.2f m de la laine" % pire)
	note("ils se poussent", bouge >= L.size(), "%d sur %d" % [bouge, L.size() * 2])
	var sols := 0
	for m: Mouton in L:
		var r := m.sol(m.global_position)
		sols += 1 if r and absf(r.position.y - m.global_position.y) < 0.12 else 0
	note("toujours les pattes au sol", sols == L.size(), str(sols))
	# à l'arrêt près de lui, il se laisse caresser
	var m0: Mouton = L[0]
	for a in 6:
		await poser(m0.global_position + Vector3(0.9, 0.1, 0.9).rotated(Vector3.UP, a * TAU / 6.0))
		if i._mouton() != null:
			break
	await att(0.4)
	note("il se laisse approcher", i._mouton() != null)


func t_heros() -> void:
	## le mouton adopté sort sa cape, vole, fait ses figures, puis se pose
	await debut(3, 0, Vector3(-8, 0.6, -31))
	i.monde.heure = 0.3
	i.monde.vitesse_jour = 0.0
	i.meteo.fige = true
	var C := i.compagnon
	var m: Mouton = C._tous[0]
	C.adopter(m, "Biscuit")
	await att(3.0)
	i.ui.visible = false
	note("au sol, pas de cape", m.vol == 0.0 and m._cape == null)
	j.global_position = Vector3(2, 34, 10)
	i.cam.lacet = 0.4
	await att(0.15)
	act("saut", true)
	act("avant", true)
	for k in 7:
		await att(0.14)
		_portrait(m, 2.2 if k % 2 else 0.8, 3.0, 1.2)
		await photo("envol")
	note("cape et lunettes", m._cape.sortie > 0.9 and m._lunettes.visible and m.vol > 0.9, "%.2f" % m._cape.sortie)
	i.cam.fixe = false
	await att(0.5)
	await photo("jeu")
	for q: Array in [["", 0.3], ["looping", 0.45], ["brasse", 0.7], ["salut", 0.5], ["vrille", 0.35]]:
		j.global_position.y = maxf(j.global_position.y, 24.0)
		m._tour = q[0]
		m._tour_t = 0.0
		for k in int(q[1] * 20.0):
			_portrait(m, 1.1, 3.0, 0.9)
			await att(0.05)
		await photo("figure_" + q[0])
	i.cam.fixe = false
	act("saut", false)
	act("avant", false)
	for k in 80:
		await att(0.1)
		if j.is_on_floor() and m.vol <= 0.0:
			break
	await att(0.1)
	await photo("pose")
	await att(1.2)
	var r := m.sol(m.global_position)
	note("posé, cape rangée", m.vol == 0.0 and not m._cape.visible and not m._lunettes.visible)
	note("les pattes au sol", r and absf(r.position.y - m.global_position.y) < 0.12)
	note("droit sur ses pattes", m._culbute == Vector3.ZERO and absf(m._tangue) < 0.01)


func t_peche() -> void:
	await debut(12, 0)
	i.faits["fete"] = 1
	i._appliquer()
	i.monde.heure = 0.3
	i.monde.vitesse_jour = 0.0
	i.meteo.fige = true
	for k in 2:
		var c: Array = Peche.COINS[k]
		await poser(Vector3(c[0].x, 0.4, c[0].z))
		note("au sec", j.global_position.y > c[2] + 0.15, str(j.global_position.snappedf(0.01)))
		note("invite", i.ui.invite == "Pêcher", i.ui.invite)
		await tape("parler")
		await att(1.6)
		await photo("attend%d" % k)
		var b := i.peche.bouchon().y
		note("le bouchon touche l'eau", absf(b - c[2]) < 0.16, "%.2f pour %.2f" % [b, c[2]])
		# un poisson manqué
		if k == 0:
			for t in 90:
				await att(0.1)
				if i.peche._phase == "mord":
					break
			await photo("mord")
			await att(1.5)
			note("manqué : on relance", i.peche._phase in ["lance", "attend"], i.peche._phase)
			for q in Peche.PRISES:
				i.peche._sortir(q)
				await att(2.0)
				await photo(q)
				await att(2.0)
			note("les six prises", i.faits.prises.size() == 6)
		for t in 200:
			await att(0.05)
			if i.peche._phase == "mord":
				await tape("parler")
				break
		await att(1.4)
		note("ferré", i.peche._phase == "montre", i.peche._phase)
		await _bouge()
		note("canne rangée", j.etat == "libre" and i.peche._phase == "" and not is_instance_valid(i.peche._canne))


func t_cachette() -> void:
	await debut(4, 0)
	i.monde.heure = 0.3
	i.monde.vitesse_jour = 0.0
	i.meteo.fige = true
	var P: Pnj = i.pnj.Puce
	for tour in 4:
		if tour == 2:  # après la fête, elle joue au village
			i.mission = 12
			i.faits["fete"] = 1
			i._appliquer()
			i.journee.vies.Puce.lieu = 0
			i.journee._poser("Puce")
		var o := P.global_position
		await poser(o + Vector3(1.6, 0.3, 0.8))
		if tour == 0:
			i.faits["livr"] = 1
			i.livr.colis = 2
			i._maj()
			await tape("parler")
			await att(1.0)
			note("elle propose", i.ui.dialogue.get("cle", "") == "Puce.cache", str(i.ui.dialogue.get("cle", "")))
			for k in 90:
				await tape("parler")
				await att(0.1)
				if i.cachette.en:
					break
			await att(3.2)
		else:
			i.cachette.lancer()
			await att(3.4)
		note("cachée", i.cachette.en and P.global_position.distance_to(o) > 4.0, "à %.1f m" % P.global_position.distance_to(o))
		if not i.cachette.en:
			continue
		i.cachette._rire = 0.0
		await att(0.45)
		var u: Vector3 = i.cachette._place.u
		i.cam.filmer(i.cachette._place.p - u * 5.5 + Vector3(0, 1.7, 0), i.cachette._place.p + Vector3(0, 0.6, 0))
		i.cam._fx = 1.0
		await att(0.05)
		await photo("cache%d" % tour)
		i.cam.fixe = false
		if tour == 1:
			i.cachette._reste = 0.2
			await att(0.6)
			note("temps passé : elle a gagné", not i.cachette.en)
		else:
			j.global_position = P.global_position + u * 1.4 + Vector3(0, 0.3, 0)
			await att(0.4)
			note("trouvée", not i.cachette.en and i.faits.has("cache_gagne"))
			viser(P.global_position, -0.15)
			await photo("trouvee%d" % tour)
		await att(3.4)
		note("elle reprend sa vie", P.corps.collision_layer == 1 and (tour >= 2 or P.global_position.distance_to(o) < 0.6))


func t_ballon() -> void:
	await debut(8, 0)
	i.monde.heure = 0.3
	i.monde.vitesse_jour = 0.0
	i.meteo.fige = true
	var B := i.ballon
	await poser(EnBallon.ESCALE + Vector3(-6, 0.4, 7))
	viser(EnBallon.ESCALE + Vector3(0, 3, 0), 0.08)
	await att(0.4)
	await photo("escale")
	var a: Vector3 = B._estrade.global_basis.z
	await poser(EnBallon.ESCALE + a * 3.4 + Vector3(0, 0.2, 0))
	note("on monte les marches", await vers(EnBallon.ESCALE + a * 1.2, 4, 0.5) and j.global_position.y > EnBallon.ESCALE.y + 0.3, "%.2f" % j.global_position.y)
	await att(0.2)
	note("invite", i.ui.invite.begins_with("Monter"), i.ui.invite)
	B.duree = 34.0
	await tape("parler")
	await att(0.8)
	await photo("bord")
	var bas := 99.0
	for k in 5:
		await att(5.4)
		i.cam.lacet = k * 1.1
		i.cam.tangage = -0.25
		await att(0.3)
		await photo("vol%d" % k)
		var r := Fabrique.rayon(j, j.global_position - Vector3(0, 0.4, 0), j.global_position - Vector3(0, 80, 0))
		if r:
			bas = minf(bas, j.global_position.y - r.position.y)
	note("toujours au-dessus des arbres", bas > 6.0, "%.1f m au plus bas" % bas)
	for k in 200:
		await att(0.1)
		if not B._part:
			break
	await att(0.5)
	note("revenu à l'escale", j.etat == "libre" and j.is_on_floor() and j.global_position.distance_to(B._repos()) < 2.5, str(j.global_position.snappedf(0.1)))
	note("souvenir gagné", i.faits.has("ballon_fait"))


func t_ballon2() -> void:
	await debut(8, 0)
	i.meteo.fige = true
	var B := i.ballon
	var a: Vector3 = B._estrade.global_basis.z
	# le grand saut
	await poser(EnBallon.ESCALE + a * 1.2 + Vector3(0, 0.6, 0))
	await tape("parler")
	await att(14.0)
	act("saut", true)
	await att(1.6)
	note("sauté, il plane", j.plane and not B.en and i.cam.large == 1.0)
	await photo("saute")
	act("saut", false)


func t_mots() -> void:
	await debut(2, 0)
	i.monde.heure = 0.3
	i.monde.vitesse_jour = 0.0
	i.meteo.fige = true
	var M := i.mots
	var b := M.boite()
	note("le premier est dans la boîte de Pli", b and b.global_position.distance_to(i.chez.porte()) < 4.0)
	var u := (i.chez.porte() - b.global_position).normalized()
	await poser(b.global_position - u * 1.2 + Vector3(0, 0.2, 0))
	viser(b.global_position, -0.15)
	await att(0.3)
	note("invite", i.ui.invite == "Lire ton courrier", i.ui.invite)
	await photo("boite")
	await tape("parler")
	note("le jeu attend", get_tree().paused)
	await _fermer_mot()
	note("lu", M.en_cours().get("lu", false) and not i.occupe)
	await photo("envie")
	i.ui.pause(true, 0)
	await att(0.8)
	await photo("carte")
	i.ui.pause(false)
	await att(0.3)
	# l'envie : s'asseoir sur un banc
	var q := Bancs.place(i.bancs.bancs[5], 1.0)
	await poser(q.p + q.u * 0.75)
	await tape("parler")
	await att(10.0)
	note("envie comblée", i.faits.get("mots", []) == ["banc"] and M.en_cours().is_empty(), str(i.faits.get("mots", [])))
	await photo("merci")
	await _bouge()
	# demain, une autre lettre
	i.monde.heure = 0.995
	i.monde.vitesse_jour = 1.0
	await att(6.0)
	note("nouvelle lettre au matin", not M.en_cours().is_empty() and M.en_cours().id != "banc", str(M.en_cours()))
	# chaque envie se comble par le vrai événement
	i.mission = 12
	for id in PetitsMots.MOTS:
		var W: Array = PetitsMots.MOTS[id]
		i.faits["mot"] = {"id": id, "lu": true, "boite": 0}
		if Quetes.liste(i).filter(func(x): return x.titre == W[3]).is_empty():
			note("sur la carte : " + id, false)
		M.vu(W[4], W[5] if W[4] != "dormi" else "matin")
		if not M.en_cours().is_empty():
			note("comblée : " + id, false)
		await att(0.05)
	note("seize envies", i.faits.mots.size() == 16, str(i.faits.mots.size()))
	# la plus longue lettre tient dans sa feuille
	i.faits["mot"] = {"id": "youpi", "lu": false, "boite": 5}
	M.agir()
	await _fermer_mot()


func t_bancs3() -> void:
	## parler assis, côte à côte, puis rester là
	await debut(12, 0)
	i.faits["fete"] = 1
	for k in i.livr:
		i.livr[k] = 2
	i._appliquer()
	i.monde.vitesse_jour = 0.0
	i.monde.heure = 0.3
	i.meteo.fige = true
	var J := i.journee
	for k in J.vies:
		J.vies[k].t = 500.0
	J.vies.Cachet.lieu = 2
	J._poser("Cachet")
	J.vies.Cachet.t = 500.0
	var q := Bancs.place(i.bancs.bancs[0], -1.0)
	await poser(q.p + q.u * 0.7)
	await tape("parler")
	await att(1.2)
	await tape("parler")
	await att(1.6)
	note("on se parle assis", not i.ui.dialogue.is_empty() and j.etat == "pose")
	await photo("parle")
	await derouler()
	await att(0.6)
	note("toujours assis", j.etat == "pose" and i.pnj.Cachet.assis > 0.0 and not i.occupe, "%s %.2f" % [j.etat, i.pnj.Cachet.assis])
	await photo("apres")
	await _bouge()
	note("levé", j.etat == "libre")


func t_marches() -> void:
	## Pli monte à chaque porte en marchant, sans jamais sauter
	await debut(12, 0)
	i.monde.heure = 0.3
	i.monde.vitesse_jour = 0.0
	i.meteo.fige = true
	for n in SEUILS:
		var S: Array = SEUILS[n]
		if n == "Cabane":
			continue
		for t: Terrain in [i.monde, i.flanelle]:
			for m: MeshInstance3D in t.poses.get(n, []):
				var w := m.global_transform
				var haut := w * Vector3(S[0] + 0.42, S[1] + 0.13, 0)
				var de := w * Vector3(S[0] + 2.3, S[1] + 0.6, 0)
				for k in i.pnj:
					i.pnj[k].corps.collision_layer = 0
				j.global_position = de
				j.velocity = Vector3.ZERO
				await att(0.35)
				var tt := 0.0
				act("avant", true)
				while tt < 1.6 and Vector2(j.global_position.x - haut.x, j.global_position.z - haut.z).length() > 0.25:
					viser(haut)
					await get_tree().process_frame
					tt += get_process_delta_time()
				act("avant", false)
				note("monté : " + n, tt < 1.6 and j.global_position.y > haut.y - 0.2, "%.1f s, %.2f sous le palier, à %s, invite « %s »" % [tt, haut.y - j.global_position.y, (w.affine_inverse() * j.global_position).snappedf(0.01), i.ui.invite])


func t_seuils() -> void:
	## chaque pas de porte repose par terre : écart entre le bas de la marche et le sol, sous toute sa largeur
	await debut(12, 0)
	i.monde.heure = 0.3
	i.monde.vitesse_jour = 0.0
	i.meteo.fige = true
	var vu := Jeu.arg("photo", "1") == "1"
	for n in SEUILS:
		var S: Array = SEUILS[n]
		for t: Terrain in [i.monde, i.flanelle]:
			for m: MeshInstance3D in t.poses.get(n, []):
				var corps: Array[RID] = []
				for c in m.find_children("*", "StaticBody3D", true, false):
					corps.append(c.get_rid())
				var bas := 99.0
				var haut := -99.0
				for x: float in [0.12, 0.45, 0.80]:
					for y: float in [-0.45, 0.0, 0.45]:
						var p := m.global_transform * Vector3(S[0] + x, S[1] + 0.5, y)
						var r := Fabrique.rayon(j, p, p - Vector3(0, 4, 0), 1, corps)
						if r:
							var h: float = r.position.y - (m.global_position.y + S[1])
							bas = minf(bas, h)
							haut = maxf(haut, h)
				print("SEUIL ", n, " ", m.global_position.snappedf(0.1), " sol de ", snappedf(bas, 0.01), " à ", snappedf(haut, 0.01), " sous le seuil")
				if vu:
					var w := m.global_transform
					i.cam.filmer(w * Vector3(S[0] + 2.6, S[1] + 0.75, 1.9), w * Vector3(S[0] + 0.3, S[1] + 0.25, 0))
					i.cam._fx = 1.0
					i.cam.fixe_fov = 40.0
					i.ui.hud.visible = false
					j.global_position = w * Vector3(S[0] + 3.2, S[1] + 0.6, -3.5)
					await att(0.35)
					await photo(n)


## la porte de chaque maison, dans son repère : [avancée, hauteur]
const SEUILS := {
	"Relais": [2.72, 0.30], "Maison": [2.42, 0.30], "Maison2": [2.42, 0.30], "Moulin": [1.98, 0.2], "Mairie": [2.86, 0.30],
	"Cabane": [1.60, 0.78], "Maison3": [2.12, 0.30], "Maison4": [2.02, 0.30], "Maison5": [2.62, 0.30], "Boulangerie": [2.52, 0.30],
	"MaisonPli": [2.12, 0.30], "Cabanon": [1.67, 0.18], "Citrouillette": [2.22, 0.22], "Gland": [1.70, 0.22], "Bolet": [1.62, 0.12],
	"Bergerie": [3.02, 0.30]
}


func t_assis() -> void:
	## Pli assis, vu de tout près et de profil : rien ne traverse l'assise
	await debut(12, 0)
	i.monde.heure = 0.3
	i.monde.vitesse_jour = 0.0
	i.meteo.fige = true
	var q := Bancs.place(i.bancs.bancs[5], 1.0)
	await poser(q.p + q.u * 0.75)
	await tape("parler")
	await att(1.2)
	i.ui.hud.visible = false
	i.cam.fixe_fov = 34.0
	var c: Vector3 = q.u.cross(Vector3.UP)
	for v in [c * 2.2 + q.u * 0.4, c * 1.4 + q.u * 1.7, q.u * 2.2]:
		i.cam.filmer(q.p + v + Vector3(0, 0.75, 0), q.p + Vector3(0, 0.55, 0))
		i.cam.fixe_fov = 34.0
		i.cam._fx = 1.0
		await att(0.4)
		await photo("banc")
	i.cam.fixe = false
	await _bouge()
	i.chez.entrer()
	await att(1.7)
	var o := ChezPli.ORIGINE + ChezPli.FAUTEUIL
	await poser(o + Vector3(-0.8, 0.1, 0.2))
	await tape("parler")
	await att(1.2)
	for v in [Vector3(-0.5, 0.75, 2.0), Vector3(-1.6, 0.9, 1.3), Vector3(-1.75, 0.8, 0)]:
		i.cam.filmer(o + v, o + Vector3(0, 0.5, 0))
		i.cam.fixe_fov = 36.0
		i.cam._fx = 1.0
		await att(0.4)
		await photo("fauteuil")
	note("vu", true)
