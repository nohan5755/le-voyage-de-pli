class_name PetitsMots extends Loisir
## Le courrier du jour : ici, c'est Pli qui reçoit une lettre. Un petit mot, une envie, jamais de colis ni de chrono. Le merci s'épingle chez lui
## clé : [de qui, dès quelle mission, le mot, l'envie en une ligne, ce qu'il faut voir, à propos de qui]
const MOTS := {
	"banc": ["Cachet", 2, "Mon petit Pli,\nun facteur qui court ne voit rien.\nAssieds-toi sur un banc, un moment, et regarde passer le vent.", "S'asseoir un moment sur un banc", "banc", ""],
	"laine": ["Lichen", 2, "Facteur.\nUn mouton m'a regardé de travers.\nVa le caresser. Pas pour moi. Pour lui.", "Caresser un mouton", "mouton", ""],
	"maire": ["Zephyrine", 2, "Pli !\nBernique fait semblant d'aller bien.\nFais-lui un gros câlin, et ne dis pas que ça vient de moi !", "Faire un câlin à Bernique", "calin", "Bernique"],
	"vent": ["Zephyrine", 3, "Pli !\nJ'ai repassé le vent ce matin.\nPlane un bon coup et dis-moi s'il fait des plis !", "Planer quatre secondes d'affilée", "plane", ""],
	"youpi": ["Puce", 4, "Cher Pli,\naujourd'hui je m'ennuie TROP.\nViens faire « Youpi » devant moi !\n(C'est la touche 2. J'ai vérifié.)", "Faire « Youpi » devant Puce, touche 2", "emote", "Puce"],
	"champi": ["Puce", 4, "Cher Pli,\nle champignon rouge, si on saute dessus, il fait BOING.\nTu peux le faire pour moi ? Très fort ?", "Rebondir sur un champignon rouge", "champi", ""],
	"cache": ["Puce", 4, "Cher Pli,\nje me suis entraînée à me cacher.\nMême moi je ne me trouve plus.\nOn joue ?", "Trouver Puce à cache-cache", "cache", "Puce"],
	"peche": ["Toufik", 4, "Pli,\nça mord, mais je dors.\nTu veux bien attraper quelque chose à ma place ?\nN'importe quoi. Zzz.", "Pêcher quelque chose, au bout de la jetée", "peche", ""],
	"luge": ["Bernique", 4, "Monsieur le facteur,\nil est INTERDIT de dévaler les pentes assis sur une cape.\nPersonne n'obéit. Faites donc comme tout le monde.", "Glisser sur la cape, touche C", "luge", ""],
	"lichen": ["Oscar", 5, "Cher arbre,\nd'après mes calculs, il manque à Lichen un câlin.\nJe n'ai pas trouvé d'erreur.", "Faire un câlin à Lichen", "calin", "Lichen"],
	"belvedere": ["Aurore", 6, "Petit facteur,\nd'ici je vois l'île respirer.\nVa au belvédère, et regarde-la d'en face.\nElle aime bien.", "Aller au belvédère, à l'ouest", "belvedere", ""],
	"sieste": ["Girolle", 8, "Cher Pli,\nje bâille rien qu'en écrivant.\nRentre chez toi et dors une vraie nuit, pour deux.", "Dormir chez toi jusqu'au matin", "dormi", ""],
	"ballon": ["Ficelle", 8, "PLI !\nLa montgolfière ! Celle du pont !\nMonte dedans ! Et si tu SAUTES en route, c'est encore mieux !", "Faire un tour en montgolfière", "ballon", ""],
	"girolle": ["Tricotin", 9, "Facteur,\nGirolle a l'air d'avoir froid.\nUn câlin, c'est un tricot sans aiguilles.", "Faire un câlin à Girolle", "calin", "Girolle"],
	"coucou": ["Seraphin", 11, "Cher ami,\nMarron croit que je l'ignore. J'accordais.\nAllez lui faire « Coucou » de ma part. Touche 1.", "Faire « Coucou » à Marron, touche 1", "emote", "Marron"],
	"automne": ["Marron", 11, "Pli,\nles bancs de Flanelle sont bien mûrs.\nAssieds-toi sur l'un d'eux. Écoute.\nÇa pousse.", "S'asseoir sur un banc de Flanelle", "banc", "flanelle"]
}
const MERCIS := ["Merci, Pli !", "Oh, merci !", "Tu es gentil, tu sais.", "Merci, merci !"]
var _h := -1.0
var _t := 0.0
var _plane := 0.0
var _glisse := 0.0
var _boites: Array = []
var _halo: MeshInstance3D
var _tremble := 0.0


func preparer(a: Aventure) -> void:
	super(a)
	_boites = a.monde.poses.get("Boite", []) + a.flanelle.poses.get("Boite", [])
	j.champignon.connect(func(): vu("champi", ""))


## l'état d'un mot : {id, lu, boite}
func en_cours() -> Dictionary:
	return av.faits.get("mot", {})


func veut(quoi: String) -> bool:
	var m := en_cours()
	return not m.is_empty() and m.lu and MOTS[m.id][4] == quoi


func appliquer() -> void:
	if av.commence and av.mission >= 2 and not av.faits.has("mot") and not av.faits.has("mot_jour"):
		_poster(true)


func nouveau_jour() -> void:
	av.faits.erase("mot_jour")
	if av.mission >= 2 and en_cours().is_empty():
		_poster()


func _poster(premier := false) -> void:
	## un nouveau mot attend dans une boîte ; le tout premier, dans celle de Pli
	var deja: Array = av.faits.get("mots", [])
	var l := MOTS.keys().filter(func(k): return av.mission >= MOTS[k][1])
	var neufs := l.filter(func(k): return k not in deja)
	var der: String = av.faits.get("mot_der", "")
	l = neufs if neufs else l.filter(func(k): return k != der)
	if l.is_empty():
		return
	# d'abord les plus simples, puis au hasard
	var id: String = "banc" if premier and "banc" in l else l.pick_random()
	var n: int = av.monde.poses.Boite.size()
	var B := range(_boites.size() if av.mission >= 8 else n)
	av.faits["mot"] = {"id": id, "lu": false, "boite": n - 1 if premier else B.pick_random()}
	av._maj()


func boite() -> Node3D:
	var m := en_cours()
	return _boites[int(m.boite)] if not m.is_empty() and not m.lu else null


func invite() -> String:
	var b := boite()
	return "Lire ton courrier" if b and b.global_position.distance_to(j.global_position) < 1.3 and not av.temple.actif else ""


func devant() -> bool:
	return invite() != ""


func agir() -> void:
	var m := en_cours()
	if m.is_empty():
		return
	var M: Array = MOTS[m.id]
	av._tenir(true)
	Sons.jouer("lettre", -3)
	Effets.gerbe(boite().global_position + Vector3(0, 1.1, 0), 12, Color("fff3d8"), 0.6, 3.0, Vector3.UP, 70, 0.8, 0.9, "petale")
	await av.ui.lire_mot("Un mot pour toi", M[2], Pnj.NOMS[M[0]].get_slice(",", 0), "p_" + M[0].to_lower())
	m.lu = true
	av.faits["mot"] = m
	av._tenir(false)
	av.ui.dire_banniere(M[3], "", "sceau_or")
	av._maj()
	av.sauver()


## quelque chose vient d'arriver dans le jeu : est-ce ce que demandait le mot ?
func vu(quoi: String, qui: String) -> void:
	var m := en_cours()
	if m.is_empty() or not m.lu:
		return
	var M: Array = MOTS[m.id]
	if M[4] != quoi or (M[5] != "" and M[5] != qui) or (quoi == "dormi" and qui != "matin"):
		return
	av.faits.erase("mot")
	av.faits["mot_jour"] = 1
	av.faits["mot_der"] = m.id
	var L: Array = av.faits.get("mots", [])
	var neuf: bool = m.id not in L
	if neuf:
		av.faits["mots"] = L + [m.id]
	await att(0.9)
	Sons.jouer("carillon", -8, 1.2, 0.0)
	Effets.gerbe(j.global_position + Vector3(0, 1.2, 0), 26, Color("ffd86a"), 1.0, 4.5, Vector3.UP, 100, 1.4, 1.3, "petale")
	j.pli.visage.pendant("joie", 2.0)
	j.soigner()
	av.ui.dire_banniere(
		MERCIS[randi() % MERCIS.size()],
		"%s t'envoie une carte : elle est chez toi" % Pnj.NOMS[M[0]].get_slice(",", 0) if neuf else Pnj.NOMS[M[0]].get_slice(",", 0),
		"sceau_ok"
	)
	av._maj()
	av.sauver()


func quetes() -> Array:
	var m := en_cours()
	if m.is_empty() or av.mission < 2:
		return []
	if not m.lu:
		return [Quetes._quete("Ton courrier du jour", "Un petit mot t'attend dans une boîte aux lettres", [boite().global_position], "i_lettre")]
	var M: Array = MOTS[m.id]
	var ou := []
	match M[4]:
		"calin", "emote", "cache":
			ou = [av.pnj[M[5]].global_position]
		"ballon":
			ou = [EnBallon.ESCALE]
		"peche":
			ou = [Peche.COINS[0][0]]
		"dormi":
			ou = [av.chez.porte()]
		"belvedere":
			ou = [Vector3(-88, 0, -14)]
	return [Quetes._quete(M[3], "Le mot de %s" % Pnj.NOMS[M[0]].get_slice(",", 0), ou, "i_lettre", "", true)]


func marqueurs() -> Array:
	var b := boite()
	if b and b.global_position.distance_to(j.global_position) < 34.0:
		return [{"p": b.global_position + Vector3(0, 2.0, 0), "icone": "sceau_or"}]
	return []


func _process(d: float) -> void:
	if not av or not av.commence:
		return
	_t += d
	# le jour se lève : une nouvelle lettre est arrivée
	var h := av.monde.heure
	if _h > 0.9 and h < 0.1:
		nouveau_jour()
	_h = h
	var b := boite()
	if b and not av.temple.actif and not av.chez.dedans:
		# la boîte frétille par petites secousses
		var l := b.global_position.distance_to(j.global_position)
		if not b.has_meta("cap"):
			b.set_meta("cap", b.rotation)
		if l < 45.0:
			var k := fposmod(_t, 2.6)
			b.rotation = b.get_meta("cap") + Vector3(0, 0, 0.13 * sin(k * 34.0) * exp(-k * 3.2))
			if k < d and l < 13.0:
				Sons.jouer("toc", -20 - l * 0.6, 1.6)
				Effets.gerbe(b.global_position + Vector3(0, 1.25, 0), 3, Color("ffd86a"), 0.35, 1.6, Vector3.UP, 50, 0.4, 0.8, "petale")
	if j.plane:
		var a := _plane
		_plane += d
		if a < 4.0 and _plane >= 4.0:
			vu("plane", "")
	else:
		_plane = 0.0
	if j.etat == "glisse" and j.elan > 3.0:
		var a := _glisse
		_glisse += d
		if a < 2.0 and _glisse >= 2.0:
			vu("luge", "")
	elif j.etat != "glisse":
		_glisse = 0.0
	if veut("belvedere") and Vector2(j.global_position.x + 88.0, j.global_position.z + 14.0).length() < 7.0:
		vu("belvedere", "")
