class_name GardeRobe
## Collections de timbres, et ce qu'elles offrent : tenues, capes, emotes. Ni inventaire ni monnaie : une série finie, un cadeau.
## collection : [nom, indices des timbres, sorte du cadeau, cadeau, île]
const COLLECTIONS := {
	"village": ["Le village", [0, 1, 2, 3, 4, 7], "tenue", "jardin", 1],
	"foret": ["La forêt et le moulin", [5, 6, 8, 9, 10, 11, 12], "tenue", "champi", 1],
	"rivage": ["Le rivage", [13, 14, 15, 19, 22], "cape", "nacre", 1],
	"hauteurs": ["Les hauteurs du nord", [16, 17, 18, 20, 21], "emote", "groove", 1],
	"iles": ["Les petites îles", [23, 24, 25, 26, 27, 28, 29, 30, 31, 32], "emote", "salto", 1],
	"temple": ["Le temple sous la colline", [33, 34, 35, 36], "cape", "etoile", 1],
	"glissades": ["Les glissades", [2060, 2061, 2062], "tenue", "hiver", 1],
	"tournee": ["Les livraisons", [], "emote", "reverence", 1],
	"veillees": ["Les veillées des temples", [2050, 2051, 2052, 2053, 2054, 2055], "cape", "veilleur", 1],
	"monstres":
	["Les cauchemars", [2030, 2031, 2032, 2033, 2034, 2035, 2036, 2037, 2038, 2039, 2040, 2041], "cape", "cauchemar", 2],
	"bourg": ["Le bourg du vent", [1000, 1001, 1002, 1003, 1004, 1005], "cape", "tartan", 2],
	"vergers": ["Les vergers", [1006, 1007, 1008, 1009, 1010, 1011], "tenue", "citrouille", 2],
	"cretes": ["Les crêtes", [1012, 1013, 1014, 1015, 1016, 1017], "emote", "toupie", 2],
	"orgues": ["Les Grandes Orgues", [1100, 1101, 1102, 1103], "emote", "cosaque", 2],
	"courses": ["Les courses", [2000, 2001, 2002, 2003, 2004], "tenue", "pilote", 2],
	"nuits": ["Les nuits", [2010, 2011, 2012, 2013], "tenue", "nuit", 2],
	"jours": ["Les tournées du jour", [2020, 2021, 2022, 2023, 2024], "emote", "sieste", 2],
	"lettres": ["Les correspondances", [2070, 2071, 2072, 2073, 2074, 2075, 2076], "cape", "deux", 2]
}
const TENUES := {
	"facteur": "Facteur",
	"jardin": "Jardinier",
	"champi": "Bondinet",
	"citrouille": "Citrouille",
	"pilote": "Aviateur",
	"nuit": "Rêveur",
	"hiver": "Lugeur",
	"roi": "Roi des songes"
}
## cape : [nom, dehors, dedans, bande, ourlet, motif]
const CAPES := {
	"facteur": ["Facteur", "16869a", "ffbd4d", "fff2db", "ffc53d", 0],
	"nacre": ["Nacre", "f7d9ea", "ff9fb8", "ffffff", "8fd6de", 1],
	"etoile": ["Nuit étoilée", "26307a", "8a6be0", "ffe9a0", "ffd34d", 2],
	"tartan": ["Tartan", "b8333d", "ffb45a", "2f5a4a", "ffd98a", 3],
	"automne": ["Feuilles mortes", "e8742c", "ffd05a", "a8322f", "7a2f4a", 4],
	"arc": ["Arc-en-ciel", "ff6b6b", "fff2db", "ffffff", "ffffff", 5],
	"or": ["Cape d'or", "ffc22e", "e8443e", "fff6d0", "ffffff", 6],
	"cauchemar": ["Cauchemar", "2a1650", "ff5aa8", "8a4fd8", "c08cff", 7],
	"deux": ["Les deux îles", "4fb06a", "f28a2e", "fff2db", "ffd34d", 3],
	"veilleur": ["Feu de camp", "1d2f5e", "ff9a3d", "ffe3a0", "ff8a3c", 8]
}
## emote : [nom, animation, humeur, danse ?, tourne en boucle ?]
const EMOTES := {
	"coucou": ["Coucou", "saluer", "joie", false, false],
	"youpi": ["Youpi", "joie", "joie", false, false],
	"groove": ["Le déhanché", "groove", "joie", true, true],
	"salto": ["Le salto", "salto", "joie", false, false],
	"reverence": ["La révérence", "reverence", "fier", false, false],
	"toupie": ["La toupie", "toupie", "joie", true, true],
	"cosaque": ["Le casse-noisette", "cosaque", "effort", true, true],
	"sieste": ["La sieste", "sieste", "dort", false, true]
}


static func timbres_de(k: String, livr: Dictionary, pris: Array) -> Array:
	## [combien, sur combien] pour cette collection
	if k == "tournee":
		return [livr.values().filter(func(x): return x == 2).size(), livr.size()]
	var l: Array = COLLECTIONS[k][1]
	return [l.filter(func(i): return i in pris).size(), l.size()]


static func finie(k: String, livr: Dictionary, pris: Array) -> bool:
	var n := timbres_de(k, livr, pris)
	return n[0] >= n[1]


static func acquis(livr: Dictionary, pris: Array, fin2 := false) -> Array:
	## tout ce que Pli possède, sous la forme « sorte:nom »
	var l := ["tenue:facteur", "cape:facteur", "emote:coucou", "emote:youpi"]
	var tout := true
	for k in COLLECTIONS:
		if finie(k, livr, pris):
			l.append("%s:%s" % [COLLECTIONS[k][2], COLLECTIONS[k][3]])
		# la chasse et les veillées sont des défis à part : l'or n'en dépend pas
		elif k not in ["monstres", "veillees"]:
			tout = false
	if fin2:
		l.append("cape:automne")
	# les sept collections de la première île offrent la cape arc-en-ciel
	var ile1 := COLLECTIONS.keys().filter(func(k): return COLLECTIONS[k][4] == 1 and k not in ["veillees", "glissades"])
	if ile1.filter(func(k): return "%s:%s" % [COLLECTIONS[k][2], COLLECTIONS[k][3]] in l).size() == 7:
		l.append("cape:arc")
	if tout:
		l.append_array(["tenue:roi", "cape:or"])
	return l


static func nom(c: String) -> String:
	var q := c.split(":")
	return TENUES[q[1]] if q[0] == "tenue" else (CAPES[q[1]][0] if q[0] == "cape" else EMOTES[q[1]][0])


static func provenance(c: String) -> String:
	## d'où vient ce cadeau, en clair
	match c:
		"cape:cauchemar":
			return "Exclusive : renvoyer cent cauchemars au lit"
		"tenue:facteur", "cape:facteur", "emote:coucou", "emote:youpi":
			return "Tu l'as depuis le premier jour"
		"cape:veilleur":
			return "Exclusive : trois lunes à la veillée de chaque temple"
		"cape:automne":
			return "Cadeau de Flanelle, quand elle s'endort"
		"cape:arc":
			return "Finir les sept collections d'Édredon"
		"tenue:roi", "cape:or":
			return "Finir toutes les collections"
	for k in COLLECTIONS:
		if "%s:%s" % [COLLECTIONS[k][2], COLLECTIONS[k][3]] == c:
			return "Collection : " + COLLECTIONS[k][0]
	return ""


static func habiller(p: Pli, tenue: String, cape: String) -> void:
	for m: MeshInstance3D in p.modele.find_children("T_*", "MeshInstance3D", true, false):
		m.visible = String(m.name).begins_with("T_%s_" % tenue)
	for n in ["Casquette", "Badge"]:
		var m := p.modele.find_child(n, true, false) as MeshInstance3D
		if m:
			m.visible = tenue == "facteur"
	var c: Array = CAPES[cape]
	var q := p.cape.material_override as ShaderMaterial
	q.set_shader_parameter("dehors", Color(c[1]))
	q.set_shader_parameter("dedans", Color(c[2]))
	q.set_shader_parameter("bande", Color(c[3]))
	q.set_shader_parameter("ourlet", Color(c[4]))
	q.set_shader_parameter("motif", c[5])
	var col := p.modele.find_child("Collier", true, false) as MeshInstance3D
	if col:
		col.set_surface_override_material(0, Palette.perso(Color(c[1])))
