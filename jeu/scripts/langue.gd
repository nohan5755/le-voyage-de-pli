class_name Langue
## Les langues du jeu. Le code reste écrit en français : chaque texte est traduit au moment où il s'affiche, par t().
## Les traductions s'écrivent dans atelier/textes/langues, puis atelier/scripts/langues.py fabrique jeu/langues/<code>.json
const TOUTES := ["fr", "en", "es", "de"]
const NOMS := {"fr": "Français", "en": "English", "es": "Español", "de": "Deutsch"}
static var code := "fr"
static var repliques := {}  ## numéro de réplique : [texte, style]
static var manques := {}  ## ce qu'on a affiché sans savoir le traduire ; lu par les essais
static var _mots := {}
static var _modeles: Array = []  # [expression, traduction], pour les phrases à trous
static var _faits := {}  # les phrases à trous déjà traduites
static var _sortis := {}  # ce que t() a rendu : le traduire une seconde fois ne change rien


static func du_mac() -> String:
	## la langue du Mac si le jeu la parle, l'anglais sinon
	var l := OS.get_locale_language()
	return l if l in TOUTES else "en"


static func clavier() -> String:
	## les lettres qui font bouger Pli sur le clavier courant de cette langue
	return "azerty" if code == "fr" else "qwerty"


static func choisir(c: String) -> void:
	code = c if c in TOUTES else "en"
	for q in [repliques, manques, _mots, _faits, _sortis]:
		q.clear()
	_modeles = []
	Repliques.oublier()
	if code == "fr":
		return
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://langues/%s.json" % code))
	repliques = d.repliques
	_mots = d.textes
	for k in _mots:
		for x in _mots[k].split("\n"):  # affiché d'un bloc ou ligne à ligne
			_sortis[x] = true
		_sortis[_mots[k]] = true
	for m in d.modeles:
		_modeles.append([RegEx.create_from_string(m[0]), m[1]])


static func t(s: String) -> String:
	if code == "fr" or s == "":
		return s
	if _mots.has(s):
		return _mots[s]
	if _faits.has(s):
		return _faits[s]
	if _sortis.has(s):
		return s
	for m in _modeles:
		var r: RegExMatch = m[0].search(s)
		if r:
			var o: String = m[1]
			for i in range(1, r.get_group_count() + 1):
				o = o.replace("{%d}" % i, _liste(r.get_string(i)))
			if _faits.size() > 3000:
				_faits.clear()
				_sortis.clear()
			_faits[s] = o
			_sortis[o] = true
			return o
	if s.length() > 3 and not s[0].is_valid_int():
		manques[s] = true
	return s


static func _liste(s: String) -> String:
	## ce qui remplit un trou : un mot, une phrase, ou une suite de noms
	if s.is_valid_float():
		return s
	if _mots.has(s) or not ", " in s:
		return t(s)
	return ", ".join(Array(s.split(", ")).map(func(x): return t(x)))


static func capitales(s: String) -> String:
	return t(s).replace("ß", "ẞ").to_upper()


static func poser(n: Node, s: String) -> void:
	## un texte qui reste affiché : il suit la langue quand on en change
	n.set_meta("fr", s)
	n.add_to_group("traduit")
	n.set("text", t(s))


static func reposer(arbre: SceneTree) -> void:
	for n in arbre.get_nodes_in_group("traduit"):
		if n.has_method("retraduire"):
			n.call("retraduire")
		else:
			n.set("text", t(n.get_meta("fr")))
