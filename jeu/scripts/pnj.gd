class_name Pnj extends Node3D
## Un habitant : respire, regarde Pli, parle avec les mains
const NOMS := {
	"Cachet": "Madame Cachet",
	"Bernique": "Bernique, le maire",
	"Zephyrine": "Zéphyrine",
	"Toufik": "Toufik",
	"Lichen": "Lichen",
	"Puce": "Puce",
	"Oscar": "Oscar",
	"Aurore": "Aurore",
	"Girolle": "Girolle, maire de Nuit-Blanche",
	"Tricotin": "Tricotin",
	"Ficelle": "Ficelle",
	"Seraphin": "Séraphin, organiste",
	"Marron": "Marron",
	"Edredon": "Édredon",
	"Flanelle": "Flanelle"
}
const IRIS := {
	"Cachet": "2f8f7a",
	"Bernique": "3a7fc4",
	"Zephyrine": "4aa36b",
	"Toufik": "6b4a3c",
	"Lichen": "b0702c",
	"Puce": "7a55c4",
	"Oscar": "f0a020",
	"Aurore": "2c8fc0",
	"Girolle": "b0602a",
	"Tricotin": "e0a030",
	"Ficelle": "1b9c8c",
	"Seraphin": "d98a1e",
	"Marron": "5a3f30"
}

var cle := ""
var nom := ""
var visage: Visage
var joueur: Joueur
var parties := {}
var corps: StaticBody3D
var _m: Node3D
var _t := randf() * 9.0
var _cap := 0.0
var _bases := {}
var _bulle: Label3D
var signe := "":
	set = _signer


func preparer(k: String, src: Node3D, j: Joueur) -> void:
	cle = k
	nom = NOMS[k]
	joueur = j
	var v := Palette.incarner(
		self, src, {"iris": Color(IRIS[k]), "cils": 1.0 if k in ["Cachet", "Zephyrine", "Puce", "Aurore", "Girolle"] else 0.0}
	)
	_m = v[0]
	visage = v[1]
	_cap = rotation.y
	rotation.y = 0
	_m.rotation.y = _cap
	_lac = _cap
	var P := {
		"tortue": Palette.perso(Color("7fc46b"), true, Color("fdf0c4"), Palette.BRUN),
		"carapace": Palette.perso(Color("9a5a3c"), true, Color("f0c56a"), Color("e8d3a0")),
		"chale": Palette.perso(Color("c4476b")),
		"cheveux": Palette.perso(Color("f3eef6"))
	}
	for x in _m.find_children("*", "Node3D", true, false):
		var n := String(x.name).trim_prefix(k + "_")
		n = {"CBrasL": "BrasL", "CBrasR": "BrasR", "CTeteP": "Tete"}.get(n, n)
		parties[n] = x
		_bases[n] = x.position
		if x is MeshInstance3D:
			x.visibility_range_end = 90.0
			var q: Material = x.mesh.surface_get_material(0)
			if q and P.has(q.resource_name):
				x.set_surface_override_material(0, P[q.resource_name])
	corps = Fabrique.corps(self, Fabrique.capsule(0.42, 1.5), 1, Vector3(0, 0.75, 0))
	_bulle = Fabrique.etiquette(self, 150, 40, 0.0045)


func _signer(s: String) -> void:
	if s == signe or not _bulle:
		return
	signe = s
	_bulle.text = s
	_bulle.visible = s != ""
	_bulle.modulate = Color("ffc53d") if s == "!" else Color("8fe3ff")


func hauteur() -> float:
	return (
		{
			"Puce": 1.05,
			"Aurore": 2.0,
			"Bernique": 1.55,
			"Cachet": 1.65,
			"Girolle": 1.6,
			"Tricotin": 1.8,
			"Ficelle": 1.35,
			"Seraphin": 1.7,
			"Marron": 1.2
		}
		. get(cle, 1.55)
	)


## caractère : [vivacité, ampleur du corps, ampleur des bras, main prise, tics quand personne ne lui parle]
const CARAC := {
	"Cachet": [0.85, 0.8, 0.8, "", ["reflechit", "soupir", "regarde_ailleurs", "oui"]],
	"Bernique": [1.05, 1.0, 0.8, "", ["ouvre", "compte", "salue", "tape"]],
	"Zephyrine": [1.05, 1.1, 0.9, "", ["ouvre", "montre_haut", "reflechit", "soupir"]],
	"Toufik": [0.72, 0.9, 0.9, "R", ["dort", "dort", "soupir"]],
	"Lichen": [0.82, 0.8, 0.9, "R", ["croise", "soupir", "non", "regarde_ailleurs"]],
	"Puce": [1.35, 1.25, 1.0, "", ["joie_saute", "curieux", "montre_haut", "regarde_ailleurs"]],
	"Oscar": [0.9, 1.0, 0.75, "", ["regarde_ailleurs", "reflechit", "compte", "salue"]],
	"Aurore": [0.8, 0.8, 0.9, "L", ["regarde_ailleurs", "soupir", "montre_haut"]],
	"Girolle": [1.0, 0.9, 1.0, "", ["reflechit", "soupir", "montre_haut", "vacille"]],
	"Tricotin": [0.8, 0.8, 0.8, "", ["compte", "compte", "soupir", "reflechit"]],
	"Ficelle": [1.45, 1.25, 1.15, "", ["joie_saute", "montre_haut", "curieux", "tape"]],
	"Seraphin": [0.85, 0.9, 1.0, "", ["ouvre", "ecoute", "salue", "reflechit"]],
	"Marron": [0.75, 0.9, 0.9, "", ["ecoute", "reflechit", "tape", "curieux"]]
}
var acteur := Acteur.new()
var scene := false
var vise := Vector3.INF
var regarde := Vector3.INF
var _vc := 0.0
var _lac := 0.0
var _tic := randf_range(3.0, 9.0)
var _vu := false
var marche := 0.0
var affaire := false  ## il vaque : il ne se tourne vers Pli que si on lui parle
var tics: Array = []  ## les gestes de son occupation, à la place de ses tics
var assis := 0.0  ## hauteur de l'assise ; 0 : debout
var objet := ""
var _objet: MeshInstance3D
var _pm := 0.0
var _rot := {}


func _pret() -> void:
	var c: Array = CARAC[cle]
	acteur.vif = c[0]
	acteur.amp = c[1]
	acteur.bras = c[2]
	acteur.tenu = c[3]
	for n in parties:
		_rot[n] = parties[n].rotation
	for co in ["L", "R"]:
		var m := parties.get("Bras" + co) as MeshInstance3D
		if not m:
			continue
		var b := Vector3.ZERO
		for v in m.mesh.get_faces():
			if v.length_squared() > b.length_squared():
				b = v
		_bout[co] = b


## centre du visage, un peu sous le milieu quand il y a chignon, oreilles ou grand chapeau
const VIS := {"Girolle": 0.02, "Tricotin": -0.02, "Cachet": -0.16, "Puce": -0.12, "Bernique": 0.0}


func tete() -> Vector3:
	return (
		Vector3(0, VIS.get(cle, 0.0), 0)
		+ (
			(parties.Tete as Node3D).global_transform * (parties.Tete as MeshInstance3D).get_aabb().get_center()
			if parties.has("Tete") and parties.Tete is MeshInstance3D
			else global_position + Vector3(0, hauteur() * 0.8, 0)
		)
	)


func tete_calme() -> Vector3:
	## la même, sans les sauts ni les rebonds : c'est elle que suivent la bulle et la caméra
	return tete() - Vector3(0, acteur.h, 0)


## pointe des pattes avant ; une seule quand l'autre tient déjà un bâton ou une lanterne
func pattes() -> Array[Vector3]:
	var l: Array[Vector3] = []
	for c in ["L", "R"]:
		if c != acteur.tenu and _bout.has(c) and c != _patte_abri():
			l.append((parties["Bras" + c] as Node3D).global_transform * (_bout[c] as Vector3))
	return l


var _bout := {}


func _process(d: float) -> void:
	if _rot.is_empty():
		_pret()
	var v := joueur.global_position - global_position
	var l := v.length()
	if l > 90.0 and not scene:
		return
	d = minf(d, 0.05)
	_t += d
	var pres := (l < 5.5 and not affaire) or scene
	var A := acteur
	var X := A.x
	# le corps se tourne vers celui qui parle, ou vers ce qu'il montre ; un ressort, jamais d'à-coup
	var ou := regarde if regarde.is_finite() else joueur.global_position
	var w := ou - global_position
	var face := atan2(w.x, w.z) if pres else _cap
	var but := face
	if vise.is_finite():
		var u := vise - global_position
		but = face + clampf(wrapf(atan2(u.x, u.z) - face, -PI, PI), -1.9, 1.9)
	var act := _lac
	var e := wrapf(but - act, -PI, PI)
	if absf(e) < 0.7 and not scene and pres:
		e = 0.0
	_vc += (e * 34.0 - _vc * 10.5) * d
	_lac = wrapf(act + _vc * d, -PI, PI)
	var reste := wrapf(face - _lac, -PI, PI)
	A.regard_y = lerpf(
		A.regard_y,
		clampf(reste, -0.95, 0.95) if not vise.is_finite() else clampf(wrapf(but - _lac, -PI, PI), -0.9, 0.9),
		1.0 - exp(-7.0 * d)
	)
	var lit := A.geste() == "lit"
	var haut := (joueur.global_position.y + 0.95 - tete().y) / maxf(l, 1.0) if pres and not vise.is_finite() else 0.0
	visage.regard = (
		Vector2(clampf(reste * 1.2 - X[Acteur.TY], -0.8, 0.8), clampf(X[Acteur.TX] * 0.8 + haut * 0.6, -0.6, 0.6))
		if not lit
		else Vector2(0.45 * sin(_t * 2.6), -2.4)
	)
	if not scene:
		_seul(d, l) if not affaire else _oeuvrer()
	A.avancer(d)
	_pm += d * marche * CADENCE
	var pas := absf(sin(_pm)) * marche
	var sq := X[Acteur.SQ]
	var B := (
		Basis(Vector3.UP, _lac + X[Acteur.CY])
		* Basis.from_euler(Vector3(X[Acteur.CX] + 0.05 * marche, 0, X[Acteur.CZ] + 0.06 * sin(_pm) * marche))
	)
	var yaw := _lac
	if marche > 0.0:
		_marcher()
	_m.transform = Transform3D(
		B.scaled_local(Vector3(1.0 - sq * 0.5, 1.0 + sq, 1.0 - sq * 0.5)),
		Basis(Vector3.UP, yaw) * Vector3(0, 0, X[Acteur.AV]) + Vector3(0, A.h + 0.05 * pas + assis, 0)
	)
	var ca := X[Acteur.CA] if cle == "Bernique" else 0.0
	if parties.has("Tete"):
		parties.Tete.rotation = Vector3(X[Acteur.TX] - X[Acteur.CX] * 0.6, X[Acteur.TY], X[Acteur.TZ])
		parties.Tete.position = _bases.Tete + Vector3(0, -0.42 * ca, -0.10 * ca)
	for i in 2:
		var n: String = ["BrasL", "BrasR"][i]
		if not parties.has(n):
			continue
		var s := 1.0 if i == 0 else -1.0
		var lx := X[Acteur.LX + 2 * i]
		var lz := X[Acteur.LZ + 2 * i]
		if _abri > 0.0 and n.right(1) == _patte_abri():  # cette patte tient la canne, quoi que disent les autres
			lx = lerpf(lx, 1.30 + 0.02 * sin(_t * 1.3), ease(_abri, -2.0))
			lz = lerpf(lz, 0.62, ease(_abri, -2.0))
		parties[n].rotation = (
			_rot[n]
			+ Vector3(
				-lx * (1.0 - 0.7 * ca) - s * 0.30 * sin(_pm) * marche * (0.35 if A.tenu == n.right(1) else 1.0), 0, s * lz + 0.0
			)
		)
		parties[n].position = _bases[n] + Vector3(-s * 0.16 * ca, -0.12 * ca, 0)
	_abri = move_toward(_abri, 1.0 if objet.begins_with("Parapluie") else 0.0, d * 3.0)
	if parties.has("Queue"):
		parties.Queue.rotation = (
			_rot.Queue
			+ Vector3(0, (0.24 + 0.20 * clampf(X[Acteur.QU], -0.8, 2.0)) * sin(_t * (2.1 + 2.5 * maxf(X[Acteur.QU], 0.0))), 0)
		)
	# petits détails : barbe, bec, moustache, chapeau, aigrette suivent la voix et les secousses
	var o := visage._o if visage.bouche else A.ouv
	for q in [["Barbe", 0.22], ["Bec", 0.16], ["Moustache", 0.18]]:
		if parties.has(q[0]):
			parties[q[0]].rotation = _rot[q[0]] + Vector3(-q[1] * o, 0, 0.05 * sin(_t * 3.0))
	if parties.has("Chapeau"):
		parties.Chapeau.position.y = _bases.Chapeau.y + clampf(A.v[Acteur.SQ] * 0.03, -0.02, 0.09) + 0.06 * A.h
	if parties.has("Aigrette"):
		parties.Aigrette.rotation = _rot.Aigrette + Vector3(clampf(A.v[Acteur.TX] * 0.05, -0.2, 0.2), 0, 0)
	if _objet:
		_porter()
	if _bulle.visible:
		_bulle.position.y = hauteur() + 0.38 + 0.07 * sin(_t * 3.4)


## ce qu'il tient. A deux mains ou d'une seule ; penché vers l'avant selon le geste
const DEUX := ["Livre", "Tricot", "LongueVue", "LampionVol"]

static var monde: Monde  ## où prendre les formes de ce qu'on tient


func tenir(n: String) -> void:
	if n == objet:
		return
	objet = n
	_canne = Vector3.INF
	if _objet:
		_objet.queue_free()
		_objet = null
	if n == "":
		return
	_objet = MeshInstance3D.new()
	_objet.mesh = monde.mailles[n]
	_objet.material_override = monde.mat_decor if n != "LampionVol" else monde._mat("lampion")
	_objet.visibility_range_end = 60.0
	add_child(_objet)
	_objet.scale = Vector3.ONE * 0.01
	(
		create_tween()
		. tween_property(_objet, "scale", Vector3.ONE * (0.62 if n == "LampionVol" else 1.0), 0.35)
		. set_trans(Tween.TRANS_BACK)
		. set_ease(Tween.EASE_OUT)
	)


func _porter() -> void:
	var X := acteur.x
	var e := _objet.scale
	var c := "L" if acteur.tenu == "R" else "R"
	var s := 1.0 if c == "L" else -1.0
	if not _bout.has(c):
		_objet.visible = false
		return
	var p: Vector3 = (parties["Bras" + c] as Node3D).global_transform * (_bout[c] as Vector3)
	var y := Basis(Vector3.UP, _lac + X[Acteur.CY])
	var i := Vector3.ZERO
	if objet in DEUX and acteur.tenu == "":
		var l := pattes()
		p = (l[0] + l[1]) * 0.5
	match objet:
		"Livre":
			p += y * Vector3(0, 0.03, 0.06)
			i = Vector3(-0.55, PI, 0)
		"Tricot":
			i = Vector3(0.2, 0, 0)
		"LongueVue":
			p = tete() + y * Vector3(0.0, 0.05, 0.42)
			i = Vector3(-0.10, 0, 0)
		"LampionVol":
			p += Vector3(0, -0.10, 0) + y * Vector3(0, 0, 0.06)
		"Balai":
			i = Vector3(0.30, 0, s * (0.15 + 0.5 * X[Acteur.CY]))
			p.y = maxf(p.y, global_position.y + assis + 1.02 * cos(0.35))
		"Arrosoir":
			i = Vector3(0.75 * smoothstep(0.10, 0.18, X[Acteur.CX]), 0, 0)
		"CannePeche":
			i = Vector3(0.35 - 0.6 * X[Acteur.CX], 0, 0)
		"Tasse":
			i = Vector3(-0.7 * smoothstep(-0.05, -0.2, X[Acteur.TX]), 0, 0)
		_:
			if objet.begins_with("Parapluie"):
				# la canne reste droite à côté de la tête, à peine penchée vers elle ; elle suit le corps, pas les gestes
				y = Basis(Vector3.UP, _lac)
				var q := y.inverse() * (p - global_position)
				_canne = q if not _canne.is_finite() else _canne.lerp(q, 0.12)
				p = global_position + y * _canne
				i = Vector3(-0.06 + 0.02 * sin(_t * 1.7), 0, 0.13 * signf(_canne.x) + 0.02 * sin(_t * 1.3))
	_objet.global_transform = Transform3D(y * Basis.from_euler(i), p)
	_objet.scale = e


var _abri := 0.0  ## 1 : une patte est prise par le parapluie
var _canne := Vector3.INF


func _patte_abri() -> String:
	## la patte qui tient le parapluie : celle qui est libre
	return "" if not objet.begins_with("Parapluie") else ("L" if acteur.tenu == "R" else "R")


func _oeuvrer() -> void:
	## il refait le geste de son occupation, sans se lasser
	acteur.parle = false
	if tics and not acteur.occupe():
		acteur.jouer([tics[randi() % tics.size()]])


const CADENCE := 10.5  ## pas, en radians par seconde


func _marcher() -> void:
	## un pied après l'autre : il se lève en avançant, puis repart en arrière bien à plat
	for q: Array in [["PiedL", 0.0], ["PiedR", PI]]:
		var pied: Node3D = parties.get(q[0])
		if not pied:
			continue
		var a := _pm + float(q[1])
		pied.rotation = _rot[q[0]] + Vector3(-0.62 * sin(a) * marche, 0, 0)
		pied.position = _bases[q[0]] + Vector3(0, 0.085 * maxf(0.0, cos(a)), 0.05 * sin(a)) * marche


func _seul(d: float, l: float) -> void:
	## personne ne lui parle : il salue Pli qui arrive, puis vit sa vie
	acteur.parle = false
	_tic -= d
	if l < 7.0 and not _vu:
		_vu = true
		_tic = randf_range(5.0, 9.0)
		acteur.jouer(["sursaut", "salue"] if cle == "Puce" else (["regarde_ailleurs"] if cle == "Lichen" else ["salue"]))
		visage.pendant("joie", 1.4)
	elif l > 16.0:
		_vu = false
	if _tic < 0.0:
		_tic = randf_range(6.0, 13.0)
		var g: Array = CARAC[cle][4]
		var n: String = g[randi() % g.size()]
		acteur.jouer([n])
		visage.pendant("dort", 3.4) if n == "dort" else null


func rendre() -> void:
	## fin de scène : il reprend sa vie
	scene = false
	assis = 0.0
	regarde = Vector3.INF
	vise = Vector3.INF
	marche = 0.0
	acteur.cesser()
	acteur.parle = false
	visage.humeur = "normal"
	visage.ouv = -1.0
	_vu = true
	_tic = 6.0
