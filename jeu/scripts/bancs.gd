class_name Bancs extends Loisir
## S'asseoir sur les bancs des deux îles, seul ou à côté de quelqu'un. On regarde, on se tait, les passants saluent
const COTE := 0.43  ## chacun sa moitié de banc
const ASSISE := 0.49  ## hauteur de l'assise, où Pli pose les fesses
const SALUTS := ["Bonjour, Pli !", "Salut, facteur !", "Belle place !", "Repose-toi bien.", "Oh, Pli !", "On est bien, là, hein ?"]
const VOISIN := {"banc": [], "g": ["regarde_ailleurs", "admire", "hume", "oui", "soupir"]}
var bancs: Array[Node3D] = []
var _t := 0.0  ## depuis quand Pli est assis
var _essai := 0.0
var _salue := 0.0


func preparer(a: Aventure) -> void:
	super(a)
	bancs.assign(a.monde.poses.get("Banc", []) + a.flanelle.poses.get("Banc", []))


## la place d'un côté du banc (1 ou -1), et le sens où l'on regarde
static func place(b: Node3D, cote: float) -> Dictionary:
	var u := b.global_basis.x.normalized()
	return {"p": b.global_position + u * 0.10 + u.cross(Vector3.UP) * COTE * cote, "cap": atan2(u.x, u.z), "u": u}


func _occupant(p: Vector3) -> Pnj:
	for k in av.pnj:
		var q: Pnj = av.pnj[k]
		if q.visible and q.assis > 0.0 and q.global_position.distance_to(p) < 0.45:
			return q
	return null


## le côté libre d'un banc pour un habitant : jamais sur les genoux de Pli
func cote_libre(b: Node3D) -> float:
	return -1.0 if j.etat == "pose" and j.global_position.distance_to(place(b, 1.0).p) < 0.6 else 1.0


func voisin() -> Pnj:
	for k in av.pnj:
		var q: Pnj = av.pnj[k]
		if q.visible and q.assis > 0.0 and q.global_position.distance_to(j.global_position) < 1.3:
			return q
	return null


func _choix() -> Dictionary:
	## la place libre la plus proche
	var m := {}
	var l := 1.45
	for b in bancs:
		if not b.is_visible_in_tree() or b.global_position.distance_to(j.global_position) > 2.6:
			continue
		for c: float in [1.0, -1.0]:
			var q := place(b, c)
			var x: float = (q.p + q.u * 0.35).distance_to(j.global_position)
			if x < l and not _occupant(q.p):
				l = x
				m = q
				m.voisin = _occupant(place(b, -c).p)
	return m


func invite() -> String:
	var q := _choix()
	if q.is_empty():
		return ""
	return "S'asseoir à côté" if q.voisin else "S'asseoir"


func devant() -> bool:
	var q := _choix()
	return not q.is_empty() and q.voisin != null and q.voisin.signe == ""


func agir() -> void:
	var q := _choix()
	if q.is_empty():
		return
	_t = 0.0
	_essai = 9.0
	prendre_place(q.p + Vector3(0, ASSISE, 0), q.cap, "assis", q.p + q.u * 0.85)
	Sons.jouer("matelas", -15, 1.3)
	if q.voisin:
		q.voisin.acteur.jouer(["salue"])
		q.voisin.visage.pendant("joie", 1.6)
		saluer()
	elif not av.faits.has("vu_banc"):
		av.faits["vu_banc"] = 1
		av.ui.dire_astuce("Souris|regarder autour de toi|Z Q S D|te lever")


func assis() -> bool:
	return j.etat == "pose" and av.installe == self


func invite_place() -> String:
	return "Parler" if voisin() else ""


func agir_place() -> void:
	if voisin():
		av.parler(voisin())


func saluer() -> void:
	## Pli répond d'un signe de la patte, sans rien interrompre
	if _salue > 0.0:
		return
	_salue = 1.9
	j.pli.gestes.actif = true
	j.pli.acteur.jouer(["salue"])
	j.pli.visage.pendant("joie", 1.6)


## un habitant passe devant le banc : il salue et poursuit sa route
func passer(k: String) -> void:
	var p: Pnj = av.pnj[k]
	p.acteur.jouer(["salue"])
	p.visage.pendant("joie", 1.5)
	if randf() < 0.6:
		av.journee.souffler(k, SALUTS.pick_random(), 2.2)
	get_tree().create_timer(0.7).timeout.connect(func(): saluer() if assis() else null)


func _process(d: float) -> void:
	if not av or not av.commence:
		return
	if _salue > 0.0:
		_salue -= d
		if _salue <= 0.0 and not av.occupe and av.installe == self:
			j.pli.gestes.actif = false
	if not assis() or av.occupe:
		return
	var avant := _t
	_t += d
	if avant < 8.0 and _t >= 8.0:
		av.mots.vu("banc", "flanelle" if j.global_position.z > 80.0 else "edredon")
	_essai -= d
	if _essai < 0.0:
		_essai = 7.0
		if not voisin() and randf() < 0.45:
			_inviter()


func _inviter() -> void:
	## quelqu'un des environs vient partager le banc, un moment
	var J := av.journee
	if not J.active or J._nuit() or av.meteo.pleut():
		return
	var b: Node3D = null
	for q in bancs:
		if q.global_position.distance_to(j.global_position) < 1.0:
			b = q
	if not b:
		return
	var l := J.vies.keys().filter(
		func(k):
			var V: Dictionary = J.vies[k]
			var x: float = av.pnj[k].global_position.distance_to(j.global_position)
			return (
				V.mode == "vaque"
				and V.lieu >= 0
				and not J.GENS[k].has("place")
				and av.pnj[k].signe == ""
				and x > 5.0
				and x < 42.0
			)
	)
	if l.is_empty():
		return
	var i := bancs.find(b)
	var n: int = av.monde.poses.Banc.size()
	J.inviter(l.pick_random(), VOISIN.merged({"banc": ["edredon", i] if i < n else ["flanelle", i - n]}, true))
