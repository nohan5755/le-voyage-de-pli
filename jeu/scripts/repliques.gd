class_name Repliques
## Le texte, la voix et le jeu de chaque réplique (écrits par atelier/scripts/voix.py)
static var _d := {}
static var _v := {}


static func scene(k: String) -> Array:
	if _d.is_empty():
		_d = JSON.parse_string(FileAccess.get_file_as_string("res://voix/dialogues.json"))
		for l in _d.values():
			for x in l:
				if x.has("options"):
					for o in x.options:
						_traduire(o.ligne)
						o.suite.map(_traduire)
				else:
					_traduire(x)
	return _d.get(k, [])


static func _traduire(l: Dictionary) -> void:
	## la voix est une langue inventée, la même partout : seul le texte change. vite : de quoi finir de l'écrire à l'heure du français
	l["lu"] = l.texte.begins_with("«") and l.texte.ends_with("»")
	l["vite"] = 1.0
	if Langue.repliques.has(l.id):
		var q: Array = Langue.repliques[l.id]
		l["vite"] = maxf(1.0, float(q[0].length()) / maxf(l.texte.length(), 1.0))
		l.texte = q[0]
		l.style = q[1]


static func oublier() -> void:
	_d = {}


static func a(k: String) -> bool:
	return not scene(k).is_empty()


static func voix(id: String) -> AudioStream:
	if not _v.has(id):
		_v[id] = load("res://voix/%s.ogg" % id) if ResourceLoader.exists("res://voix/%s.ogg" % id) else null
	return _v[id]


const CADENCE := 34.0  ## lettres par seconde : la même pour tout le monde, jamais d'à-coup


static func bouche(l: Dictionary, t: float) -> float:
	var b: String = l.get("b", "")
	var i := int(t * 30.0)
	return float(b.unicode_at(i) - 48) / 9.0 if i >= 0 and i < b.length() else 0.0
