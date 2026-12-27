class_name Journee extends Node
## La journée des habitants, une fois l'histoire finie : ils vont, viennent, se croisent, rentrent le soir et disent ce qu'ils ont vu
const PAS := 1.45  ## mètres par seconde
const SOIR := 0.80
const MATIN := 0.985
## chez : [maison, laquelle, distance de la porte] ; lieux : où, ce qu'on y regarde, gestes, objet, assise (cap du banc)
const GENS := {
	"Cachet":
	{
		"chez": ["Relais", 0, 2.72],
		"lieux":
		[
			{"p": [-3.6, -3.0], "v": [0, 3], "g": ["lit", "compte", "reflechit"], "o": "Livre"},
			{"p": [3.7, 1.2], "v": [6.2, 1.7], "g": ["curieux", "compte", "reflechit", "oui"]},
			{"banc": ["edredon", 0], "g": ["boit", "regarde_ailleurs"], "o": "Tasse"},
			{"p": [-7.6, 17.2], "v": [-12.2, 22.4], "g": ["hume", "oui", "joie"]}
		]
	},
	"Bernique":
	{
		"chez": ["Mairie", 0, 2.86],
		"lieux":
		[
			{"p": [-2.6, -17.2], "v": [1, -15], "g": ["ouvre", "compte", "salue"]},
			{"p": [2.6, -11.6], "v": [6.9, -12.9], "g": ["ouvre", "montre_haut", "oui"]},
			{"p": [-4.9, -27.4], "v": [-6.4, -28.5], "g": ["curieux", "penche", "compte"]},
			{"p": [-9.0, 18.4], "v": [-12.2, 22.4], "g": ["hume", "joie", "hume"]}
		]
	},
	"Zephyrine":
	{
		"chez": ["Moulin", 0, 2.9],
		"lieux":
		[
			{"p": [-60.6, -31.4], "v": [-57, -28], "g": ["balaie"], "o": "Balai"},
			{"p": [-7.0, 16.0], "v": [-12.2, 22.4], "g": ["montre", "ouvre", "oui"]},
			{"p": [-30.2, -5.6], "v": [-30, -16], "g": ["montre_haut", "reflechit", "admire"]}
		]
	},
	"Toufik":
	{
		"chez": ["Cabane", 0, 2.4],
		"lieux":
		[
			{"p": [61.4, 15.2], "v": [66, 17], "g": ["dort", "dort", "soupir"]},
			{"p": [66.4, 12.2], "par": [60.0, 14.5], "v": [74, 9.4], "g": ["peche"], "o": "CannePeche"},
			{"p": [22.2, 20.0], "v": [23.5, 21.9], "g": ["boit", "admire"], "o": "Tasse"}
		]
	},
	"Lichen":
	{
		"chez": ["Terrier", 0, 2.3],
		"lieux":
		[
			{"p": [-48.2, 7.2], "v": [-46, 10], "g": ["arrose"], "o": "Arrosoir"},
			{"banc": ["edredon", 2], "g": ["lit"], "o": "Livre"},
			{"p": [-30.6, -3.6], "v": [-32, 4], "g": ["croise", "admire", "soupir"]}
		]
	},
	"Puce":
	{
		"chez": ["Maison2", 0, 2.5],
		"lieux":
		[
			{"p": [1.4, 0.4], "v": [0, -8], "g": ["joie_saute", "curieux", "montre_haut"]},
			{"p": [-8.6, -33.4], "v": [-11.8, -38.6], "g": ["penche", "joie_saute", "salue"]},
			{"p": [3.2, -15.2], "v": [6.9, -12.9], "g": ["danse_saute", "danse_twist", "rit"]},
			{"p": [12.6, -11.0], "v": [20, -4], "g": ["penche", "montre", "curieux"]}
		]
	},
	"Oscar":
	{
		"place": true,
		"lieux":
		[
			{"p": [125.0, 52.0], "v": [120, 60], "g": ["lit", "compte", "reflechit"], "o": "Livre"},
			{"p": [122.6, 53.4], "v": [60, 10], "g": ["longue_vue"], "o": "LongueVue"}
		]
	},
	"Aurore": {"place": true, "lieux": [{"fixe": true, "g": ["longue_vue", "admire", "salue"], "o": "LongueVue"}]},
	"Girolle":
	{
		"chez": ["Bolet", 0, 1.9, 1],
		"lieux":
		[
			{"p": [-3.6, 129.4], "v": [0, 127], "g": ["salue", "oui", "ouvre"]},
			{"banc": ["flanelle", 1], "g": ["boit", "dort"], "o": "Tasse"},
			{"p": [13.4, 154.9], "v": [22, 156], "g": ["admire", "etire", "hume"]},
			{"p": [1.0, 138.0], "v": [-6, 134], "g": ["balaie"], "o": "Balai"}
		]
	},
	"Tricotin":
	{
		"chez": ["Bergerie", 0, 2.6, 1],
		"lieux":
		[
			{"p": [37.4, 128.6], "v": [35, 124], "g": ["tricote"], "o": "Tricot"},
			{"banc": ["flanelle", 0], "g": ["tricote", "tricote", "admire"], "o": "Tricot"},
			{"p": [30.6, 129.4], "v": [32, 122], "g": ["compte", "compte", "baille"]}
		]
	},
	"Ficelle":
	{
		"chez": ["Cabanon", 0, 2.2, 1],
		"lieux":
		[
			{"p": [-21.4, 192.4], "v": [-19, 196], "g": ["joie_saute", "montre_haut", "curieux"]},
			{"p": [3.9, 135.4], "v": [2, 142], "g": ["danse_saute", "danse_twist", "joie_saute"]},
			{"p": [-9.8, 151.0], "v": [-12.5, 154], "g": ["admire", "montre_haut", "joie"]},
			{"p": [2.2, 186.0], "v": [0, 200], "g": ["etire", "joie_saute", "tape"]}
		]
	},
	"Seraphin":
	{
		"chez": ["Gland", 3, 2.0, 1],
		"lieux":
		[
			{"p": [3.8, 197.6], "v": [0, 206], "g": ["chante", "ouvre", "ecoute"]},
			{"p": [-1.4, 126.0], "v": [0, 132], "g": ["reverence", "chante", "ecoute"]},
			{"p": [12.4, 156.4], "v": [20, 160], "g": ["ecoute", "admire"]}
		]
	},
	"Marron":
	{
		"chez": ["Citrouillette", 2, 2.5, 1],
		"lieux":
		[
			{"p": [38.4, 191.6], "v": [38, 203], "g": ["arrose"], "o": "Arrosoir"},
			{"p": [44.6, 184.0], "v": [51, 200], "g": ["ecoute", "tape", "curieux"]},
			{"banc": ["flanelle", 4], "g": ["boit", "ecoute"], "o": "Tasse"}
		]
	}
}
## deux voisins, un lieu, quelques mots
const RENCONTRES := [
	["Cachet", "Bernique", [0.4, -6.0], ["Une lettre pour la mairie.", "Encore des compliments ?", "Une facture.", "Ah."]],
	["Cachet", "Zephyrine", [-1.6, 14.4], ["Le vent est bien, aujourd'hui.", "Merci, je l'ai repassé.", "Ça se voit !"]],
	["Bernique", "Zephyrine", [-3.4, 15.2], ["Une galette ?", "Je suis au régime.", "Deux, alors.", "Deux."]],
	["Puce", "Cachet", [0.8, 3.4], ["Je peux être facteur ?", "Tu sais lire ?", "Presque !", "Presque, ça ira."]],
	["Puce", "Bernique", [1.2, -20.4], ["Pourquoi tu marches doucement ?", "Je réfléchis.", "À quoi ?", "À marcher."]],
	["Lichen", "Zephyrine", [-41.0, -20.0], ["Trop de bruit, au village.", "Il y a toi, moi, et un merle.", "Trop de merles."]],
	["Lichen", "Puce", [-22.0, -6.0], ["T'as déjà rigolé ?", "Une fois.", "C'était bien ?", "…Oui."]],
	["Toufik", "Lichen", [30.0, 9.0], ["Bien dormi ?", "Je dors encore.", "Je comprends mieux."]],
	["Girolle", "Seraphin", [-2.0, 134.6], ["J'ai rêvé de vous.", "En quelle tonalité ?", "En pantoufles."]],
	["Girolle", "Tricotin", [22.0, 129.8], ["Encore un bonnet ?", "C'est une île, ça prend froid.", "Soit."]],
	["Ficelle", "Marron", [24.0, 187.4], ["On fait la course ?", "J'ai gagné.", "On n'est pas partis !", "Justement."]],
	["Ficelle", "Girolle", [1.8, 140.6], ["Plus vite, madame la maire !", "Je flâne. C'est officiel."]],
	["Marron", "Tricotin", [41.0, 134.6], ["Tes moutons ronflent faux.", "Tes citrouilles aussi.", "Ils s'entendent bien."]],
	["Seraphin", "Marron", [12.0, 188.0], ["Vous entendez ce silence ?", "Très bien accordé.", "N'est-ce pas !"]],
	["Bernique", "Girolle", [0.6, 66.0], ["Madame la maire.", "Monsieur le maire.", "Belle patte.", "Belle patte aussi."]],
	["Puce", "Ficelle", [0.4, 84.0], ["T'es rapide comment ?", "Comme ÇA !", "Trop fort !"]]
]
## les rendez-vous qu'une correspondance a fait naître : [histoire, de quelle heure à quelle heure, lieu]
const HABITUDES := {
	"Seraphin": ["concert", 0.55, 0.80, {"p": [0, 0], "piece": 0, "devant": 0.92, "g": ["joue_orgue"]}],
	"Zephyrine": ["concert", 0.60, 0.80, {"p": [2.6, -14.8], "v": [6.9, -12.9], "g": ["danse_valse", "applaudit", "admire"]}],
	"Bernique": ["concert", 0.62, 0.80, {"p": [1.9, -12.4], "v": [6.9, -12.9], "g": ["danse_carapace", "applaudit"]}],
	"Cachet": ["concert", 0.63, 0.80, {"p": [2.3, -10.3], "v": [6.9, -12.9], "g": ["danse_bras", "applaudit", "admire"]}],
	"Puce": ["club", 0.12, 0.45, {"p": [-11.9, 194.0], "v": [-11.4, 192.0], "g": ["joie_saute", "danse_saute", "tape"]}],
	"Ficelle":
	["club", 0.12, 0.45, {"p": [-11.4, 192.0], "v": [-11.9, 194.0], "g": ["danse_twist", "joie_saute", "montre_haut"]}],
	"Toufik": ["peche", 0.10, 0.60, {"p": [16.9, 155.2], "v": [30, 156], "g": ["peche"], "o": "CannePeche"}],
	"Lichen": ["echecs", 0.25, 0.62, {"p": [0, 0], "piece": 0, "devant": 0.92, "assis": 0.42, "g": ["echecs"]}],
	"Oscar": ["echecs", 0.25, 0.62, {"p": [0, 0], "piece": 0, "devant": -0.92, "assis": 0.42, "g": ["echecs", "reflechit"]}],
	"Aurore": ["soleils", 0.0, 0.0, {}]
}
const COULEUR := {
	"Cachet": "Parapluie3",
	"Bernique": "Parapluie1",
	"Zephyrine": "Parapluie2",
	"Toufik": "ParapluieF",
	"Lichen": "ParapluieF",
	"Oscar": "Parapluie1",
	"Girolle": "Parapluie0",
	"Tricotin": "Parapluie3",
	"Seraphin": "Parapluie1",
	"Marron": "Parapluie2"
}

var av: Aventure
var active := false
var vies := {}  ## par habitant : ce qu'il fait, où il va
var _g := AStar3D.new()
var _attente := 25.0
var _duo := {}
var _deja := {}
var _souvenirs: Array = []
var _bulles := {}


func preparer(a: Aventure) -> void:
	av = a
	Pnj.monde = a.monde
	var G: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://modeles/promenades.json"))
	for i in G.points.size():
		_g.add_point(i, Vector3(G.points[i][0], 0, G.points[i][1]))
	for l in G.liens:
		_g.connect_points(int(l[0]), int(l[1]))
	for k in GENS:
		vies[k] = {"mode": "vaque", "lieu": 0, "t": randf_range(8, 30), "l": [], "i": 0, "parap": randf_range(0.5, 3.0)}
		var b := Fabrique.etiquette(av.pnj[k], 40, 14, 0.0052)
		b.width = 520.0
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_bulles[k] = b


func _plan(k: String) -> Terrain:
	return av.flanelle if k in Chapitre2.HABITANTS else av.monde


## le sol, vu du ciel : sous les toits et les guirlandes, mais jamais le dessous de l'île
func _sol(x: float, z: float, y0 := 40.0) -> float:
	var y := y0
	var bas := 0.0
	for i in 5:
		var r := Fabrique.rayon(av.joueur, Vector3(x, y, z), Vector3(x, -2.6, z))
		if r.is_empty():
			break
		bas = r.position.y
		y = bas - 0.4
	return bas


func _palier(p: Vector3) -> float:
	## devant une porte, on se tient sur les marches, pas dessous
	var r := Fabrique.rayon(av.joueur, Vector3(p.x, p.y + 1.6, p.z), Vector3(p.x, p.y - 2.6, p.z))
	return r.position.y if r else _sol(p.x, p.z)


func porte(k: String) -> Vector3:
	var c: Array = GENS[k].chez
	var t := _plan(k)
	var v: Array = t.plan[c[0]][c[1]]
	var p := Vector3(v[0], v[1], v[2]) + Basis(Vector3.UP, deg_to_rad(v[3])) * Vector3(c[2] * v[4] + 0.55, 0, 0)
	p.z += Flanelle.PLACE.z if t == av.flanelle else 0.0
	return p


func _lieu(k: String, n: int) -> Dictionary:
	## où se tenir, et vers où se tourner
	var L: Dictionary = _occupation(k, n)
	if L.has("piece"):  # contre un meuble : du côté où l'on s'assoit
		var m: Node3D = av.courrier.poser(HABITUDES[k][0])[0]
		var u := m.global_basis.z.normalized() * float(L.devant)
		return {"p": m.global_position + u, "cap": atan2(-u.x, -u.z), "assis": L.get("assis", 0.0)}
	if L.has("fixe"):
		return {"p": av.pnj[k].position, "cap": av.pnj[k].get_meta("cap0"), "assis": 0.0}
	if L.has("banc"):
		# chacun sa moitié de banc : l'autre reste libre pour Pli
		var t: Terrain = av.monde if L.banc[0] == "edredon" else av.flanelle
		var b: Node3D = t.poses.Banc[L.banc[1]]
		var q0 := Bancs.place(b, av.bancs.cote_libre(b))
		var u: Vector3 = q0.u
		return {"p": q0.p, "cap": q0.cap, "assis": 0.26, "devant": q0.p + u * 1.0, "cote": u.cross(Vector3.UP) * 1.6}
	var q := Vector3(L.p[0], 0, L.p[1])
	q.y = _sol(q.x, q.z)
	var R := {"p": q, "cap": atan2(L.v[0] - q.x, L.v[1] - q.z), "assis": 0.0}
	if L.has("par"):
		R.devant = Vector3(L.par[0], q.y, L.par[1])
	return R


func _occupation(k: String, n: int) -> Dictionary:
	if n == VISITE:
		return vies[k].visite
	return HABITUDES[k][3] if n < 0 else GENS[k].lieux[n]


## partager un moment le banc où Pli s'est assis
const VISITE := -2


func inviter(k: String, visite: Dictionary) -> void:
	var V: Dictionary = vies[k]
	V.visite = visite
	V.lieu = VISITE
	V.ici = _lieu(k, VISITE)
	_aller(k, V.ici.p, "va", V.ici.devant)


func reprise(k: String) -> void:
	## il sort d'un jeu : quelques instants sur place, puis il reprend sa journée
	var V: Dictionary = vies[k]
	V.mode = "vaque"
	V.lieu = 0
	V.t = 1.5
	V.depart = {}
	V.ici = {"p": av.pnj[k].position, "cap": av.pnj[k]._cap, "assis": 0.0}


func souffler(k: String, mot: String, duree := 2.0) -> void:
	## un mot au-dessus de la tête, qui s'efface tout seul
	if _duo and k in _duo.r:
		return
	dire(k, mot)
	await get_tree().create_timer(duree).timeout
	if _bulles[k].get_meta("fr", "") == mot and not (_duo and k in _duo.r):
		_muet(k)


func _place_libre(k: String, n: int) -> bool:
	## personne n'y est déjà, personne n'y va
	var p: Vector3 = _lieu(k, n).p
	for q in vies:
		if q != k and ((vies[q].has("ici") and p.distance_to(vies[q].ici.p) < 2.4) or p.distance_to(av.pnj[q].position) < 1.6):
			return false
	return true


func _habitude(k: String) -> bool:
	## est-ce l'heure de son rendez-vous ?
	if not HABITUDES.has(k) or av.courrier.pas(HABITUDES[k][0]) != 3:
		return false
	var h := av.monde.heure
	return h > HABITUDES[k][1] and h < HABITUDES[k][2]


func concert() -> bool:
	## Séraphin joue, et Pli est assez près pour l'entendre
	return (
		active
		and vies.Seraphin.mode == "vaque"
		and vies.Seraphin.lieu == -1
		and av.pnj.Seraphin.global_position.distance_to(av.joueur.global_position) < 34.0
	)


## --- mise en route
func appliquer() -> void:
	## la vie commence quand l'histoire est finie
	var oui: bool = av.mission >= 12 and av.commence and av.faits.has("fete")
	if oui == active:
		return
	active = oui
	if active:
		reprendre()


func ranger() -> void:
	## une cinématique commence : chacun revient à sa place de l'histoire, les mains libres
	_duo = {}
	for k in vies:
		var p: Pnj = av.pnj[k]
		_dehors(p, true)
		_muet(k)
		p.affaire = false
		p.assis = 0.0
		p.marche = 0.0
		p.tics = []
		p.tenir("")
		p.position = p.get_meta("p0")
		p._cap = p.get_meta("cap0")
		p._lac = p._cap


func reprendre() -> void:
	## on les retrouve chacun à une occupation, sans les voir arriver
	if not active:
		return
	for k in vies:
		var V: Dictionary = vies[k]
		if _nuit() and not GENS[k].has("place"):
			_entrer(k)
			continue
		var l := range(GENS[k].lieux.size()).filter(func(q): return _place_libre(k, q))
		V.lieu = -1 if _habitude(k) else (l.pick_random() if l else 0)
		V.t = randf_range(15, 60)
		_poser(k)


func _poser(k: String) -> void:
	var V: Dictionary = vies[k]
	var p: Pnj = av.pnj[k]
	var L := _lieu(k, V.lieu)
	_dehors(p, true)
	p.position = L.p
	p._cap = L.cap
	p._lac = L.cap
	_installer(k, L)


func _installer(k: String, L: Dictionary) -> void:
	var V: Dictionary = vies[k]
	var p: Pnj = av.pnj[k]
	V.mode = "vaque"
	V.ici = L
	V.depart = L
	p.position = L.p
	p.assis = L.assis
	p._cap = L.cap
	p.marche = 0.0
	p.affaire = true
	p.tics = _occupation(k, V.lieu).g
	p.tenir(_parapluie(k) if _parapluie(k) != "" else _occupation(k, V.lieu).get("o", ""))


func _dehors(p: Pnj, oui: bool) -> void:
	p.visible = oui and (p.cle not in Chapitre2.HABITANTS or av.ch2.arrivee())
	p.corps.collision_layer = 1 if oui else 0


func _nuit() -> bool:
	var h := av.monde.heure
	return h > SOIR and h < MATIN


## --- marcher
func _aller(k: String, but: Vector3, mode: String, devant := Vector3.INF) -> void:
	var p: Pnj = av.pnj[k]
	var V: Dictionary = vies[k]
	var l: Array = []
	# loin des yeux, personne ne le voit marcher : il y est déjà
	var J := av.joueur.global_position
	if (
		GENS[k].has("place") and p.position.distance_to(but) > 12.0
		or (p.position.distance_to(but) > 45.0 and p.position.distance_to(J) > 45.0 and but.distance_to(J) > 45.0)
	):
		if p.position.distance_to(J) < 45.0 or but.distance_to(J) < 45.0:  # Oscar vole d'une île à l'autre : on ne voit que ses plumes
			for o in [p.position, but]:
				Effets.gerbe(o + Vector3(0, 0.8, 0), 16, Color("e9dcf5"), 1.0, 3.5, Vector3.UP, 120, 0.6, 1.2)
			Sons.jouer("pouf", -14, 1.2)
		p.position = but
	if GENS[k].has("place"):
		l = [p.position, but]
	else:
		var a := _g.get_closest_point(Vector3(p.position.x, 0, p.position.z))
		var b := _g.get_closest_point(Vector3(but.x, 0, but.z))
		l = [p.position]
		var tot := 0.0
		for q in _g.get_point_path(a, b):
			l.append(q)
		# on contourne le banc avant de s'y asseoir, et de même en se levant
		var c0: Vector3 = V.get("depart", {}).get("cote", Vector3.ZERO)
		if c0 != Vector3.ZERO and l.size() > 1:
			l.insert(1, V.depart.devant)
			l.insert(2, _cote(l[2], V.depart.devant, c0))
		elif V.get("depart", {}).has("devant"):
			l.insert(1, V.depart.devant)
		if devant.is_finite():
			var c1: Vector3 = V.ici.get("cote", Vector3.ZERO)
			if c1 != Vector3.ZERO:
				l.append(_cote(l[-1], devant, c1))
			l.append(devant)
		l.append(but)
		# tenir sa droite, pour croiser les autres
		for i in range(1, l.size() - 1):
			var u: Vector3 = l[i + 1] - l[i - 1]
			u.y = 0
			tot += u.length()
			if i > 1 and i < l.size() - 2:
				l[i] = l[i] + u.normalized().cross(Vector3.UP) * 0.42
	V.l = l
	V.depart = {}
	V.i = 1
	V.mode = mode
	V.but = but
	p.assis = 0.0
	p.affaire = true
	p.tics = []
	p.acteur.cesser()
	p.tenir(_parapluie(k))


func _cote(de: Vector3, devant: Vector3, c: Vector3) -> Vector3:
	## par quel bout du banc passer : le plus proche, sauf si un arbre barre la route
	var s := 1.0 if c.dot(de - devant) >= 0.0 else -1.0
	var y := Vector3(0, devant.y + 0.8, 0)
	var plat := Vector3(1, 0, 1)
	if Fabrique.rayon(av.joueur, de * plat + y, (devant + c * s) * plat + y, 3):
		s = -s
	return devant + c * s


func _parapluie(k: String) -> String:
	return COULEUR.get(k, "") if av.meteo.pluie > 0.15 else ""


func _avancer(k: String, d: float) -> bool:
	## un pas de plus sur son chemin ; vrai à l'arrivée
	var V: Dictionary = vies[k]
	var p: Pnj = av.pnj[k]
	var vite := (
		PAS
		* (1.9 if k in ["Puce", "Ficelle"] else (0.8 if k in ["Bernique", "Toufik"] else 1.0))
		* (1.35 if av.meteo.pleut() else 1.0)
	)
	var reste := vite * d
	while V.i < V.l.size():
		var u: Vector3 = V.l[V.i] - p.position
		u.y = 0
		var l := u.length()
		if l > 0.02:
			p._cap = lerp_angle(p._cap, atan2(u.x, u.z), 1.0 - exp(-7.0 * d))
		if l > reste:
			p.position += u / l * reste
			break
		p.position += u
		reste -= l
		V.i += 1
	p.marche = move_toward(p.marche, 1.0, d * 4.0)
	# le sol sous ses pas ; de loin, une fois de temps en temps suffit
	var loin := p.global_position.distance_to(av.joueur.global_position)
	V.sol = V.get("sol", 0.0) - d
	if loin < 60.0 or V.sol < 0.0:
		V.sol = 0.6
		var r := Fabrique.rayon(
			av.joueur, p.position + Vector3(0, 1.3, 0), p.position - Vector3(0, 2.2, 0), 1, [p.corps.get_rid()]
		)
		if r and r.collider != av.joueur:
			p.position.y = lerpf(p.position.y, r.position.y, 1.0 - exp(-14.0 * d)) if loin < 60.0 else r.position.y
		elif r.is_empty():
			p.position.y = _sol(p.position.x, p.position.z)
	return V.i >= V.l.size()


## --- chaque image
func _process(d: float) -> void:
	_averse(d)
	if not active or av.occupe or av.cinema.actif or av.monde.dedans:
		return
	d = minf(d, 0.1)
	for k in vies:
		_vivre(k, d)
	_se_croiser(d)


func _vivre(k: String, d: float) -> void:
	var V: Dictionary = vies[k]
	var p: Pnj = av.pnj[k]
	if p.scene:
		V.parlait = true
		return
	if V.get("parlait", false):
		V.parlait = false
		p.affaire = true
		if V.mode == "vaque":
			_installer(k, V.ici)
	var pres := p.global_position.distance_to(av.joueur.global_position)
	match V.mode:
		"vaque":
			V.t -= d
			if _nuit() and not GENS[k].has("place"):
				if V.t < 50.0:  # pas tous à la même seconde
					_rentrer(k)
			elif V.t < 0.0 or _habitude(k) != (V.lieu == -1):
				var n: int = GENS[k].lieux.size()
				if _habitude(k):
					if V.lieu == -1:
						V.t = 30.0
						return
					V.lieu = -1
				elif n == 1:
					V.t = 30.0
					return
				else:
					var l := range(n).filter(func(q): return q != V.lieu and _place_libre(k, q))
					if l.is_empty():
						V.t = 12.0
						return
					V.lieu = l.pick_random()
				var L := _lieu(k, V.lieu)
				V.ici = L
				_aller(k, L.p, "va", L.get("devant", Vector3.INF))
		"va", "rentre", "rejoint":
			if V.mode == "va" and _nuit() and not GENS[k].has("place"):
				_rentrer(k)  # la nuit tombe en chemin : demi-tour
				return
			# il est assis sur un banc : on le salue sans s'arrêter
			if av.bancs.assis() and V.lieu != VISITE:
				if pres < 6.5 and not V.get("salue", false):
					V.salue = true
					av.bancs.passer(k)
				elif pres > 14.0:
					V.salue = false
				V.pause = 9.0
			# Pli est là, tout près : on s'arrête un instant pour lui dire bonjour
			if pres < 2.3 and V.get("pause", 0.0) < 5.0 and V.mode != "rejoint":
				V.pause = V.get("pause", 0.0) + d
				p.marche = move_toward(p.marche, 0.0, d * 5.0)
				if p.affaire:
					p.affaire = false
					p.acteur.jouer(["salue"])
				return
			p.affaire = true
			if pres > 6.0:
				V.pause = 0.0
			if _avancer(k, d):
				p.marche = 0.0
				if V.mode == "va":
					V.t = randf_range(28.0, 60.0)
					if _occupation(k, V.lieu).has("banc"):
						V.ici = _lieu(k, V.lieu)  # Pli s'est peut-être assis entre-temps
						if V.lieu == VISITE and av.bancs.assis():
							p.acteur.jouer(["salue"])
							av.bancs.saluer()
					_installer(k, V.ici)
				elif V.mode == "rentre":
					_entrer(k)
				else:
					V.mode = "attend"
		"attend":
			p.marche = move_toward(p.marche, 0.0, d * 5.0)
		"dedans":
			if not _nuit():
				V.t -= d
				if V.t < 0.0:
					_sortir(k)


func _rentrer(k: String) -> void:
	_aller(k, porte(k), "rentre")


func _entrer(k: String) -> void:
	var V: Dictionary = vies[k]
	var p: Pnj = av.pnj[k]
	V.mode = "dedans"
	V.t = randf_range(2.0, 26.0)
	p.position = porte(k)
	p.position.y = _palier(p.position)
	p.marche = 0.0
	p.tenir("")
	if p.visible and p.global_position.distance_to(av.joueur.global_position) < 30.0:
		Sons.jouer("pierre", -20, 2.2)
	_dehors(p, false)


func _sortir(k: String) -> void:
	var V: Dictionary = vies[k]
	var p: Pnj = av.pnj[k]
	_seuil(k)
	p.acteur.jouer(["etire"])
	V.lieu = 0
	V.ici = _lieu(k, 0)
	_aller(k, V.ici.p, "va", V.ici.get("devant", Vector3.INF))
	p.acteur.jouer(["etire"])


func _seuil(k: String) -> void:
	var p: Pnj = av.pnj[k]
	var c := _plan(k).plan[GENS[k].chez[0]][GENS[k].chez[1]] as Array
	var u := Basis(Vector3.UP, deg_to_rad(c[3])) * Vector3.RIGHT
	p.position = porte(k)
	p.position.y = _palier(p.position)
	p._cap = atan2(u.x, u.z)
	p._lac = p._cap
	_dehors(p, true)


## --- toquer à la porte
func maison() -> String:
	## qui dort derrière la porte devant laquelle se tient Pli ?
	if not active:
		return ""
	for k in vies:
		if vies[k].mode == "dedans" and not av.pnj[k].visible and porte(k).distance_to(av.joueur.global_position) < 2.3:
			return k
	return ""


func toquer(k: String) -> void:
	var p: Pnj = av.pnj[k]
	av.occupe = true
	av.joueur.bloque = true
	av.ui.invite = ""
	Sons.jouer("toc", -3)
	await get_tree().create_timer(1.0).timeout
	_seuil(k)
	p.affaire = false
	p.visage.pendant("dort", 1.6)
	p.acteur.jouer(["baille"])
	Sons.jouer("pierre", -18, 2.2)
	await get_tree().create_timer(1.5).timeout
	av.occupe = false
	av.joueur.bloque = false
	vies[k].mode = "seuil"
	if p.signe != "" or not av.tournees.conversation(k).is_empty():
		await av.parler(p)  # il avait quelque chose à dire, ou attendait un colis : la nuit n'y change rien
	else:
		await av.dialogue.jouer(k + ".toque", p)
	if not is_inside_tree() or not active:
		return
	p.acteur.jouer(["salue"])
	await get_tree().create_timer(1.6).timeout
	if vies[k].mode == "seuil":
		_entrer(k)


## --- les rencontres
func _se_croiser(d: float) -> void:
	if not _duo.is_empty():
		_bavarder(d)
		return
	_attente -= d
	if _attente > 0.0 or _nuit():
		return
	_attente = 6.0
	var l := RENCONTRES.filter(
		func(r):
			if vies[r[0]].mode != "vaque" or vies[r[1]].mode != "vaque":
				return false
			var p := Vector3(r[2][0], 0, r[2][1])
			return (
				av.pnj[r[0]].position.distance_to(p) < 60.0
				and av.pnj[r[1]].position.distance_to(p) < 60.0
				and not _deja.has(r[3][0])
			)
	)
	if l.is_empty():
		_deja = {}
		return
	# de préférence près de Pli : c'est lui qui regarde
	l.sort_custom(
		func(a, b):
			var j := av.joueur.global_position
			return Vector3(a[2][0], 0, a[2][1]).distance_to(j) < Vector3(b[2][0], 0, b[2][1]).distance_to(j)
	)
	rencontrer(l[0])


func rencontrer(r: Array) -> void:
	_deja[r[3][0]] = 1
	_duo = {"r": r, "n": -1, "t": 0.0, "max": 95.0}
	var p := Vector3(r[2][0], 0, r[2][1])
	for i in 2:
		_aller(r[i], p + Vector3(0.62 * (i * 2 - 1), 0, 0.2 * (i * 2 - 1)), "rejoint")


func _bavarder(d: float) -> void:
	var r: Array = _duo.r
	var a: Pnj = av.pnj[r[0]]
	var b: Pnj = av.pnj[r[1]]
	_duo.max -= d
	if a.scene or b.scene or _duo.max < 0.0 or av.meteo.pleut():
		_finir_duo()
		return
	if vies[r[0]].mode != "attend" or vies[r[1]].mode != "attend":
		for i in 2:  # le premier arrivé fait signe à l'autre
			var p: Pnj = [a, b][i]
			var q: Pnj = [b, a][i]
			if vies[r[i]].mode == "attend":
				p._cap = lerp_angle(p._cap, atan2(q.position.x - p.position.x, q.position.z - p.position.z), 1.0 - exp(-5.0 * d))
				if q.position.distance_to(p.position) < 9.0 and not _duo.has("signe"):
					_duo.signe = 1
					p.acteur.jouer(["salue"])
		return
	for i in 2:
		var p: Pnj = [a, b][i]
		var q: Pnj = [b, a][i]
		p._cap = lerp_angle(p._cap, atan2(q.position.x - p.position.x, q.position.z - p.position.z), 1.0 - exp(-6.0 * d))
	_duo.t -= d
	if _duo.t > 0.0:
		return
	if _duo.n >= 0:
		_muet(r[_duo.n % 2])
	_duo.n += 1
	if _duo.n >= r[3].size():
		for p: Pnj in [a, b]:
			p.acteur.jouer([["salue", "rit", "oui"].pick_random()])
			p.visage.pendant("joie", 1.5)
		_finir_duo()
		return
	var qui: String = r[_duo.n % 2]
	var mot: String = r[3][_duo.n]
	_duo.t = 1.5 + 0.055 * mot.length()
	dire(qui, mot)
	av.pnj[qui].acteur.jouer(
		(
			["ouvre"]
			if mot.ends_with(".") and mot.length() > 12
			else (["joie_saute"] if mot.ends_with("!") else (["curieux"] if mot.ends_with("?") else ["oui"]))
		)
	)


func dire(k: String, mot: String) -> void:
	## quelques mots au-dessus de la tête, qu'on lit en passant
	var b: Label3D = _bulles[k]
	var p: Pnj = av.pnj[k]
	Langue.poser(b, mot)
	b.visible = true
	b.position.y = p.hauteur() + (0.42 if p.signe == "" or p.scene else 1.0)
	b.scale = Vector3.ONE * 0.2
	b.create_tween().tween_property(b, "scale", Vector3.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var l := p.global_position.distance_to(av.joueur.global_position)
	if l < 14.0:
		Sons.jouer(
			"voix", -15 - l * 0.8, {"Puce": 1.6, "Ficelle": 1.45, "Bernique": 0.72, "Lichen": 0.78, "Tricotin": 0.82}.get(k, 1.08)
		)


func _muet(k: String) -> void:
	_bulles[k].visible = false


func _finir_duo() -> void:
	for i in 2:
		var k: String = _duo.r[i]
		_muet(k)
		if vies[k].mode in ["attend", "rejoint"]:
			vies[k].mode = "vaque"
			vies[k].t = 1.2 + 1.5 * i
			vies[k].ici = {"p": av.pnj[k].position, "cap": av.pnj[k]._cap, "assis": 0.0}
			av.pnj[k].tics = []
			av.pnj[k].marche = 0.0
	_duo = {}
	_attente = randf_range(35.0, 70.0)


## --- la pluie : chacun ouvre son parapluie, les petits sautent dans les flaques
func _averse(d: float) -> void:
	if av.occupe or av.cinema.actif or not av.commence:
		return
	var pl := av.meteo.pluie > 0.15
	for k in vies:
		var V: Dictionary = vies[k]
		var p: Pnj = av.pnj[k]
		if p.scene or not p.visible:
			continue
		if V.get("mouille", false) != pl:
			V.parap -= d
			if V.parap > 0.0:
				continue
			V.parap = randf_range(0.4, 3.0)
			V.mouille = pl
			if pl and COULEUR.has(k):
				p.tenir(COULEUR[k])
				p.acteur.jouer(["parapluie"])
				p.set_meta("tics", p.tics)
				p.tics = ["parapluie"]
			elif pl:
				p.set_meta("tics", p.tics)
				p.tics = ["joie_saute", "danse_saute", "danse_twist"]
				p.visage.pendant("joie", 5.0)
			else:
				p.tenir(_occupation(k, V.lieu).get("o", "") if active and V.mode == "vaque" else "")
				p.tics = p.get_meta("tics", [])
		elif pl and not active and COULEUR.has(k) and not p.acteur.occupe():
			p.acteur.jouer(["parapluie"])
		if pl and not COULEUR.has(k) and p.acteur.h > 0.0:
			V.plouf = true
		elif V.get("plouf", false):
			V.plouf = false
			Effets.gerbe(p.global_position + Vector3(0, 0.08, 0), 7, Color("d9f2ff"), 0.4, 3.0, Vector3.UP, 60, 1.0, 0.5)


## --- ce qu'ils ont vu : un mot sur ce que Pli vient de faire
func noter(quoi: String) -> void:
	_souvenirs.erase(quoi)
	_souvenirs.push_front(quoi)
	if _souvenirs.size() > 4:
		_souvenirs.pop_back()


func propos(k: String) -> String:
	## la réplique du moment, ou rien ; jamais deux fois la même dans une partie
	if av.mission < 12:
		return ""
	var l: Array = []
	if av.meteo.pleut():
		l.append("pluie")
	elif av.meteo.arc > 0.4:
		l.append("arc")
	elif av.meteo.rafale > 0.6:
		l.append("vent")
	l.append_array(_souvenirs)
	if av.joueur.pli.tenue != "facteur":
		l.append("tenue")
	for q in l:
		var c := "%s.v_%s" % [k, q]
		if Repliques.a(c) and not _deja.has(c):
			_deja[c] = 1
			return c
	return ""
