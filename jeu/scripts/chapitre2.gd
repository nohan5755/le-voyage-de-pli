class_name Chapitre2 extends Node
## Flanelle, l'île qui ne dort pas : missions 6 à 11, habitants, objets et temple des Orgues. L'aventure lui confie tout ce qui n'est pas Édredon
var av: Aventure
var fl: Flanelle
var _pelotes: Array = []
var _voleur: Chipeur
var _halo: Array = []
var _portail: Portail
## la traversée rapide : cinq anneaux au-dessus du vide, à l'est du pont, à portée l'un de l'autre dans les deux sens
const GUE := [Vector3(13, 7.0, 50), Vector3(14, 8.4, 62.5), Vector3(14, 9.0, 75), Vector3(13, 8.4, 87.5), Vector3(12, 7.0, 100)]
var _gue: Array = []
const HABITANTS := ["Girolle", "Tricotin", "Ficelle", "Seraphin", "Marron"]


func preparer(a: Aventure) -> void:
	av = a
	fl = av.flanelle
	fl.joueur = av.joueur
	av.cinema.fl = fl
	av.cinema.tetes()
	fl.moulinet_lance.connect(_moulinet)
	# derrière les battants, au fond du couloir creusé dans la montagne : le portail
	_portail = Portail.new(av.monde.bruit, Vector2(6.1, 6.0), 0.0, ["59388b", "ad6fdd", "fdb3dd", "e7c4ff"], Color("ffd9a0"))
	_portail.position = fl.to_local(pt("PorteO")) + Vector3(0, 2.7, 3.6)
	_portail.rotation.y = PI
	fl.add_child(_portail)
	for i in fl.tambours.size():
		var m: Node3D = fl.tambours[i]
		m.add_to_group("choc")
		m.set_meta("choc", _tambour.bind(i))


func _poser_gue(ici: bool) -> void:
	if ici and _gue.is_empty():
		_gue = GUE.map(func(p): return av._anneau(p))
		for k in _gue.size():
			_gue[k].rotation.y = 0.0
	for m: Node3D in _gue:
		m.visible = ici and not av.monde.dedans


func arrivee() -> bool:
	return av.mission >= 7


func pt(k: String, i := 0) -> Vector3:
	return fl.pt(k, i)


## vrai dès que Pli touche le tourbillon ou se trouve derrière, qu'il coure, saute ou esquive : le couloir entier mène aux Orgues
func dans_portail() -> bool:
	var v := av.joueur.global_position - pt("PorteO")
	var dispo := (
		ouverte()
		and av.commence
		and not av.occupe
		and not av.temple.actif
		and not av.joueur.bloque
		and not av.joueur._retour
		and av.ui.dialogue.is_empty()
	)
	return dispo and absf(v.x) < 4.5 and v.z > 1.9 and v.z < 16.0 and v.y > -4.0 and v.y < 5.5


func ouverte() -> bool:
	return arrivee() and av.mission >= 10 and (av.mission > 10 or av.etape >= 1)


func porte() -> Vector3:
	return pt("PorteO") + Vector3(0, 0, -1.8)


func n(k: String, m: int) -> int:
	return av._compte(k, m)


## --- remettre l'île dans l'état de l'histoire
func appliquer() -> void:
	var ici := arrivee()
	var m := av.mission
	var e := av.etape
	if fl.presente != ici:
		fl.montrer(ici)
	for k in HABITANTS:
		var p: Pnj = av.pnj[k]
		p.visible = ici
		p.process_mode = Node.PROCESS_MODE_INHERIT if ici else Node.PROCESS_MODE_DISABLED
	_poser_gue(ici)
	if not ici:
		_nettoyer()
		return
	av.monde.ranger_iles()
	av.joueur.champignons = av.monde.champignons + fl.champignons
	for i in 3:
		fl.lances[i] = m > 7 or av.faits.has("moulinet%d" % i)
		if fl.lances[i]:
			fl.elan[i] = maxf(fl.elan[i], 2.2)
	fl.ouvrir_col(m > 7 or (m == 7 and e >= 2))
	fl.poser_battants(1.0 if m > 10 or (m == 10 and e >= 1) else 0.0)
	fl.echarpe(1.0 if m > 8 else 0.0)
	fl.calme = 1.0 if m > 11 else 0.0
	fl.paupiere.rotation.z = 0.0 if m > 11 else 1.62
	_nettoyer()
	if m == 8 and e == 1:
		for i in 2:
			if not av.faits.has("pelote%d" % i):
				_pelotes.append(av._objet("Pelote", pt("PeloteV", i) + Vector3(0, 0.3, 0), "pelote%d" % i, _pelote, 0.75, true))
		if not av.faits.has("pelote2"):
			_lacher_voleur()
	for i in 3:
		if m == 9 and av.faits.has("tambour%d" % i):
			fl.tambours[i].set_meta("fait", 1)
	if m == 9 and e == 1:
		for i in 3:
			if not av.faits.has("tambour%d" % i):
				_halo.append(Effets.halo(fl.tambours[i], Color("8fe3ff"), 3.2, 0.5))


func _nettoyer() -> void:
	for h in _halo:
		if is_instance_valid(h):
			h.queue_free()
	_halo = []
	if is_instance_valid(_voleur) and not _voleur.mort:
		av.joueur.ennemis.erase(_voleur)
		_voleur.queue_free()
	_voleur = null
	_pelotes = []


## --- conversations
func conversation(k: String) -> Array:
	var rien := Callable()
	var M := av.mission * 10 + av.etape
	var m := av.mission
	match k:
		"Cachet":
			if M == 60:
				return ["Cachet.60", func(): av.avancer()]
			if M == 61:
				return ["Cachet.61", rien]
			return ["Cachet.libre12" if m >= 12 else "Cachet.libre7", rien]
		"Girolle":
			if M == 70:
				return [
					"Girolle.70",
					func(): _pouvoir("Ta cape sait souffler !", "Appuie sur F", "F|bourrasque : souffle devant les moulinets")
				]
			if M == 71:
				return ["Girolle.71", rien]
			if M == 72:
				return ["Girolle.72", func(): av.lancer_epreuve()]
			if M == 73:
				return ["Girolle.73", av.reprendre_epreuve]
			return ["Girolle.libre12" if m >= 12 else "Girolle.libre", rien]
		"Tricotin":
			if M == 80:
				return [
					"Tricotin.80",
					func():
						_pouvoir(
							"Ta cape sait parer !",
							"Clic droit " + Jeu.PAVE + ", juste au bon moment",
							"Clic droit|se protéger ; juste à temps, le marron repart " + Jeu.PAVE
						)
				]
			if M == 81:
				return ["Tricotin.81", rien]
			if M == 82:
				return [
					"Tricotin.82",
					func():
						await av.cinema.jouer("echarpe")
						av._finir_mission()
				]
			return ["Tricotin.libre12" if m >= 12 else ("Tricotin.libre" if m > 8 else "Tricotin.libre0"), rien]
		"Ficelle":
			if M == 90:
				return [
					"Ficelle.90",
					func():
						_pouvoir(
							"Ta cape sait piquer !",
							"En l'air, F près d'un tambour",
							"F|saute près d'un tambour, puis F : il te renvoie au suivant"
						)
				]
			if M == 91:
				return ["Ficelle.91", rien]
			if M == 92:
				return [
					"Ficelle.92",
					func():
						await av.lancer_epreuve()
						av.ui.dire_astuce("Espace|monter dans le souffle, puis planer de cerceau en cerceau")
				]
			if M == 93:
				return ["Ficelle.93", av.reprendre_epreuve]
			if M == 94:
				return ["Ficelle.94", func(): av._finir_mission()]
			return ["Ficelle.libre12" if m >= 12 else ("Ficelle.libre" if m > 9 else "Ficelle.libre0"), rien]
		"Seraphin":
			if M == 100:
				return [
					"Seraphin.100",
					func():
						av.etape = 1
						await av.cinema.jouer("orgues")
						av._appliquer()
						av.sauver()
				]
			if M in [101, 102]:
				return ["Seraphin.101", rien]
			if M == 110:
				return ["Seraphin.110", func(): av.lancer_epreuve()]
			if M == 111:
				return ["Seraphin.111", av.reprendre_epreuve]
			return ["Seraphin.libre12" if m >= 12 else ("Seraphin.libre" if m > 10 else "Seraphin.libre0"), rien]
		"Marron":
			return ["Marron.libre12" if m >= 12 else "Marron.libre", rien]
	return []


func _pouvoir(titre: String, comment: String, astuce: String) -> void:
	av.avancer()
	Sons.jouer("enigme", -4, 1.0, 0.0)
	av.ui.dire_banniere(titre, comment, "sceau_or")
	av.ui.dire_astuce(astuce)


## --- ce qui arrive en chemin
func _moulinet(i: int) -> void:
	if av.mission != 7 or av.etape != 1 or av.faits.has("moulinet%d" % i):
		return
	av.faits["moulinet%d" % i] = 1
	var k := n("moulinet", 3)
	Sons.jouer("cristal", -2, 0.8 + 0.15 * k, 0.0)
	Effets.anneau(pt("Moulinet", i) + Vector3(0, 6.4, 0), 6.0, Color("ffe27a"), 0.7, false)
	av.ui.dire_banniere("Un moulinet tourne !", "%d sur 3" % k)
	av.joueur.soigner(1)
	av._maj()
	av.sauver()
	if k == 3:
		av._tenir(true)
		await av.get_tree().create_timer(1.5).timeout
		av._tenir(false)
		await av.cinema.jouer("col")
		av.avancer()


func _pelote() -> void:
	_pelotes_dit()


func _pelotes_dit() -> void:
	av.joueur.soigner(1)
	var k := n("pelote", 3)
	av.ui.dire_banniere("Une pelote de retrouvée", "%d sur 3" % k)
	if k == 3:
		av.avancer()


func _lacher_voleur() -> void:
	_voleur = av.naitre("chipeur", pt("Voleur") + Vector3(0, 0.3, 0), "", true)
	_voleur.dore = true
	_voleur.resistance = 4
	_voleur.touche.connect(_voleur_touche)
	_voleur.set_meta("pelote", 1)
	var b := Fabrique.poser(_voleur, av.monde.mailles.Pelote, av.monde.mat_decor, Vector3(0, 1.75, -0.1))
	b.scale = Vector3.ONE * 0.6
	Effets.halo(b, Color("c08af0"), 1.0, 0.6)


func _voleur_touche(_e: Chipeur, reste: int) -> void:
	av.ui.dire_banniere(
		"Touché !",
		["", "Encore un coup, il ne tient plus debout", "Encore deux coups", "Il s'accroche : encore trois coups"][reste]
	)


## face au Chipeur, ce qu'il faut faire, dès le premier regard et jusqu'à la fin de la chasse
func conseil_chasse() -> String:
	if (
		not is_instance_valid(_voleur)
		or _voleur.mort
		or av.occupe
		or _voleur.global_position.distance_to(av.joueur.global_position) > 20.0
	):
		return ""
	return (
		"Clic gauche|il souffle, tape-le maintenant !"
		if _voleur.epuise
		else "Maj|plonger pour le rattraper|Clic gauche|le taper quand il ralentit"
	)


func pelote_rendue(e: Node3D) -> void:
	if av.faits.has("pelote2"):
		return
	av.faits["pelote2"] = 1
	_voleur = null
	Effets.gerbe(e.global_position + Vector3(0, 1, 0), 24, Color("c08af0"), 1.0, 5.0, Vector3.UP, 90, 1.5, 1.0, "petale")
	Sons.jouer("lettre", -2, 1.0, 0.0)
	_pelotes_dit()
	av._maj()
	av.sauver()


func _tambour(i: int) -> void:
	var m: Node3D = fl.tambours[i]
	m.scale = Vector3(1.25, 0.6, 1.25)
	Sons.jouer("tambour", 0, 0.85 + 0.13 * i, 0.0)
	Effets.anneau(m.global_position + Vector3(0, 1.1, 0), 4.5, Color("8fe3ff"), 0.6)
	Effets.gerbe(m.global_position + Vector3(0, 1.2, 0), 20, Color("ffb04a"), 0.9, 5.0, Vector3.UP, 70, 1.5, 0.9, "petale")
	if av.mission != 9 or av.etape != 1 or av.faits.has("tambour%d" % i):
		return
	m.set_meta("fait", 1)
	av.faits["tambour%d" % i] = 1
	var k := n("tambour", 3)
	av.ui.dire_banniere("*BOUM* !".replace("*", ""), "%d tambour%s sur 3" % [k, "s" if k > 1 else ""])
	av._maj()
	av.sauver()
	if k == 3:
		av.avancer()


## --- invites : appeler une île, entrer aux Orgues
var _belv := Vector3.INF
var _prom := Vector3.INF


func belvedere() -> Vector3:
	if not _belv.is_finite():
		_belv = av.cinema.berge(av.monde.tete.oeil_repos() + Vector3(12, 0, 1.5))
	return _belv


func promontoire() -> Vector3:
	if not _prom.is_finite():
		_prom = av.cinema.berge(fl.tete.oeil_repos() + Vector3(11.5, 0, 4.0))
	return _prom


func appel() -> String:
	var p := av.joueur.global_position
	if av.mission == 6 and av.etape == 1 and p.distance_to(belvedere()) < 7.0:
		return "Appeler l'île"
	if av.mission == 11 and av.etape >= 2 and p.distance_to(promontoire()) < 7.0:
		return "Jouer la note"
	return ""


func appeler() -> void:
	if av.mission == 6:
		await av.cinema.jouer("traversee")
		av._finir_mission()
	else:
		await _finale()


func a_la_porte() -> bool:
	return (
		arrivee()
		and av.mission >= 10
		and (av.mission > 10 or av.etape in [1, 2])
		and not av.temple.actif
		and av.joueur.global_position.distance_to(porte()) < 3.0
	)


func note_prise() -> void:
	Effets.gerbe(
		av.joueur.global_position + Vector3(0, 1.2, 0), 40, Color("ffd86a"), 2.0, 6.0, Vector3.UP, 180, 1.0, 1.6, "petale"
	)
	av.etape = 3
	await av._fete()
	av._tenir(true)
	Sons.jouer("orgue", -2, 1.0, 0.0)
	av.joueur.pli.gestes.actif = true
	av.joueur.pli.acteur.jouer(["ecoute"], true)
	var s := Langue.t("La dernière note tremble dans ta patte. Quelque part, deux cent douze tuyaux retiennent leur souffle.")
	av.ui.bulles.recit(s, "0".repeat(s.length()))
	av.ui.bulles.bandeau.n = 400.0
	await av.get_tree().create_timer(3.6).timeout
	av.joueur.pli.gestes.actif = false
	av.joueur.pli.acteur.cesser()
	av.ui.bulles.bandeau = {}
	await av.sortir_temple()
	av._finir_mission()


func _finale() -> void:
	var h0 := av.monde.heure
	av.monde.vitesse_jour = 0.0
	await av.cinema.jouer("berceuse")
	av.monde.heure = 0.04
	av.monde.vitesse_jour = 1.0
	av.ui.dire_banniere(Aventure.MISSIONS[10][0], "Mission accomplie", "sceau_ok")
	av.mission = 12
	av.etape = 0
	av._appliquer()
	av.ui.dire_banniere("Fin du deuxième chapitre", "Deux îles, et du courrier tous les jours", "sceau_or")
	await av._fete()
	av._appliquer()
	av.sauver()
	assert(h0 >= 0.0)


## --- le carnet
func but() -> Array:
	var P := func(k: String) -> Array: return [av.pnj[k].global_position]
	var o := []
	if av.temple.actif:
		return [
			(
				[
					"Fais tourner les trois roues à la fois",
					"Endors les hiboux : renvoie-leur leur lueur",
					"Bondis sur les trois tambours",
					_but_boss()
				][mini(av.temple.etape, 3)]
				if av.mission == 10 and av.etape == 2
				else ""
			),
			[]
		]
	match av.mission * 10 + av.etape:
		60:
			return ["Une drôle de lettre attend chez Madame Cachet", [av.pt("PNJ_Cachet")]]
		61:
			return ["Va parler à l'île, au bout du belvédère", [belvedere()]]
		70:
			return [
				(
					"Traverse le pont et trouve Girolle"
					if av.joueur.global_position.z < 100.0
					else "Trouve Girolle, au centre du village"
				),
				P.call("Girolle")
			]
		71:
			for i in 3:
				if not av.faits.has("moulinet%d" % i):
					o.append(pt("Moulinet", i))
			return ["Relance les moulinets : %d / 3" % n("moulinet", 3), o]
		72:
			return ["Raconte la bonne nouvelle à Girolle", P.call("Girolle")]
		73:
			return ["Descends les crêtes, de cerceau en cerceau", av.courses.reperes()]
		80:
			return ["Va voir Tricotin, à la bergerie", P.call("Tricotin")]
		81:
			for i in 2:
				if not av.faits.has("pelote%d" % i):
					o.append(pt("PeloteV", i))
			if is_instance_valid(_voleur):
				o.append(_voleur.global_position)
			if (
				is_instance_valid(_voleur)
				and (n("pelote", 3) == 2 or _voleur.global_position.distance_to(av.joueur.global_position) < 16.0)
			):
				return ["Rattrape le Chipeur et tape-le : %d / 3" % n("pelote", 3), [_voleur.global_position]]
			return ["Retrouve les pelotes volées : %d / 3" % n("pelote", 3), o]
		82:
			return ["Rapporte la laine à Tricotin", P.call("Tricotin")]
		90:
			return ["Trouve Ficelle, passé le col", P.call("Ficelle")]
		91:
			for i in 3:
				if not av.faits.has("tambour%d" % i):
					o.append(pt("Tambour", i) + Vector3(0, 0.6, 0))
			return ["Bondis sur les tambours : %d / 3" % n("tambour", 3), o]
		92, 94:
			return ["Retourne voir Ficelle", P.call("Ficelle")]
		93:
			return ["Passe les seize cerceaux dans l'ordre", av.courses.reperes()]
		100:
			return ["Porte la clé à Séraphin, devant les Orgues", P.call("Seraphin")]
		101, 102:
			return ["Entre dans les Grandes Orgues", [porte()]]
		110:
			return ["Montre la note à Séraphin", P.call("Seraphin")]
		111:
			return ["Fais la grande ronde au-dessus de Flanelle", av.courses.reperes()]
		120:
			if not av.faits.has("fete"):
				return ["Madame Cachet a l'air de préparer quelque chose", P.call("Cachet")]
		112:
			return ["Joue la note à l'oreille de Flanelle, à l'ouest", [promontoire()]]
	return ["", []]


func _but_boss() -> String:
	if av.orgues.braise:
		return "Attrape la note"
	var b := av.orgues.boss as Insomnie
	if not b or not b.actif or b.mort:
		return "Affronte l'Insomnie"
	return (
		"Frappe son réveil !"
		if b.au_sol()
		else ["", "Renvoie-lui ses lueurs", "Souffle ses feuilles, puis frappe", "Pique sur elle depuis les airs"][b.manche]
	)


func demandeur() -> String:
	return (
		{
			60: "Cachet",
			70: "Girolle",
			72: "Girolle",
			80: "Tricotin",
			82: "Tricotin",
			90: "Ficelle",
			92: "Ficelle",
			94: "Ficelle",
			100: "Seraphin",
			110: "Seraphin"
		}
		. get(av.mission * 10 + av.etape, "" if av.mission != 12 or av.faits.has("fete") else "Cachet")
	)


func _process(_d: float) -> void:
	if not av or not av.commence or not arrivee():
		return
	_portail.ouvert = ouverte() and not av.temple.actif
	if dans_portail():
		av.temple = av.orgues
		av.entrer_temple(0)
		Sons.jouer("souffle", -3, 0.6, 0.0)
	if av.courses.en == "ficelle" and av.courses.lancee and av.courses.i in [11, 12]:
		av.ui.dire_astuce("F|bondis sur le tambour : il te relance vers le ciel")
	var p := av.joueur.global_position
	if not av.temple.actif:
		av.joueur.depart = pt("PNJ_Girolle") + Vector3(1.5, 0.2, 1.5) if p.z > 96.0 else av.pt("Pli") + Vector3(0, 0.1, 0)
	if is_instance_valid(_voleur) and _voleur.global_position.y < pt("Voleur").y - 14.0:
		av.joueur.ennemis.erase(_voleur)
		_voleur.queue_free()
		_lacher_voleur()
	if av.mission == 7 and av.etape == 0 and not av.faits.has("vu_flanelle") and p.z > 105.0:
		av.faits["vu_flanelle"] = 1
		av.ui.dire_banniere("Flanelle", "L'île qui ne dort pas")
