class_name Courrier extends Node
## Les correspondances : un habitant écrit à un autre, Pli porte la lettre, puis la réponse, et le village change pour de bon
const PRIX := 2070
## [qui écrit, à qui, titre, ce qui a changé, où regarder]
const L := {
	"concert": ["Seraphin", "Zephyrine", "Un concert de plus", "Séraphin joue au kiosque, à la tombée du jour"],
	"club": ["Puce", "Ficelle", "Le club des Fonceurs", "Puce et Ficelle ont leur quartier général à Flanelle"],
	"pont": ["Girolle", "Bernique", "L'inauguration", "Le pont a ses deux arches fleuries"],
	"tricot": ["Tricotin", "Cachet", "Qui a froid ?", "Les lampadaires du village portent la laine"],
	"peche": ["Toufik", "Marron", "Un lac qui se tait", "Toufik a son coin de pêche à Flanelle"],
	"echecs": ["Lichen", "Oscar", "Une partie à deux", "Oscar vient jouer aux échecs chez Lichen"],
	"soleils": ["Aurore", "Marron", "Des soleils au phare", "Les tournesols fleurissent au pied du phare"]
}
const ENSEMBLE := 3  ## lettres proposées en même temps

var av: Aventure
var _poses := {}


func preparer(a: Aventure) -> void:
	av = a


func ouvert() -> bool:
	return av.mission >= 12 and av.faits.has("fete")


func pas(id: String) -> int:
	## 0 : pas commencée ; 1 : la lettre ; 2 : la réponse ; 3 : finie
	return int(av.faits.get("l_" + id, 0))


func proposees() -> Array:
	if not ouvert():
		return []
	var n := L.keys().filter(func(k): return pas(k) in [1, 2]).size()
	return L.keys().filter(func(k): return pas(k) == 0).slice(0, maxi(0, ENSEMBLE - n))


func conversation(k: String) -> Array:
	if not ouvert():
		return []
	for id in L:
		if pas(id) == 1 and L[id][1] == k:
			return ["%s.%s_b" % [k, id], func(): _porter(id, 2)]
		if pas(id) == 2 and L[id][0] == k:
			return ["%s.%s_c" % [k, id], func(): _finir(id)]
	for id in proposees():
		if L[id][0] == k:
			return ["%s.%s_a" % [k, id], func(): _porter(id, 1)]
	return []


func _nom(k: String) -> String:
	return Pnj.NOMS[k].get_slice(",", 0)


func _porter(id: String, n: int) -> void:
	av.faits["l_" + id] = n
	Sons.jouer("lettre", -4)
	av.ui.dire_banniere(L[id][2], "Une %s pour %s" % ["lettre" if n == 1 else "réponse", _nom(L[id][2 - n])], "sceau_or")
	av._maj()
	av.sauver()


func _finir(id: String) -> void:
	av.faits["l_" + id] = 3
	av.cinema.quoi = id
	await av.cinema.jouer("change")
	if not is_inside_tree():
		return
	av.tournees._gagner("lettres", L.keys().find(id))
	av.ui.dire_banniere(L[id][2], L[id][3], "sceau_or")


func quetes() -> Array:
	var l := []
	for id in L:
		if pas(id) in [1, 2]:
			var k: String = L[id][2 - pas(id)]
			l.append(
				Quetes._voir(
					av,
					L[id][2],
					("Porte la lettre à %s" if pas(id) == 1 else "Rapporte la réponse à %s") % _nom(k),
					k,
					"i_melodie" if id == "concert" else "i_colis",
					true
				)
			)
			l[-1].groupe = "Les correspondances"
	for id in proposees():
		l.append(Quetes._voir(av, L[id][2], "%s a une lettre à te confier" % _nom(L[id][0]), L[id][0], "i_colis"))
		l[-1].groupe = "Les correspondances"
	return l


## --- ce qui change dans les villages
func appliquer() -> void:
	for id in L:
		if pas(id) == 3:
			poser(id)


func lieu(id: String) -> Vector3:
	## le cœur de ce qui change
	var F := Flanelle.PLACE
	match id:
		"concert":
			return Vector3(6.9, 0.55, -12.9)
		"club":
			return F + Vector3(-14.0, 0, 32.2)
		"pont":
			return Vector3(0, 0, 40.4)
		"tricot":
			return Vector3(-4.7, 0, -11.9)
		"peche":
			return F + Vector3(12.2, 0, -8.4)
		"echecs":
			return Vector3(-50.5, 0, -3.6)
	return av.pt("Phare")


func poser(id: String) -> Array:
	## met en place les objets de cette histoire, une seule fois ; les rend
	if _poses.has(id):
		return _poses[id]
	var l := []
	var p := lieu(id)
	match id:
		"concert":
			l.append(_piece("OrgueKiosque", p, -25.0, true))
		"club":
			l.append(_piece("ClubFonceurs", p, 70.0, true))
		"pont":
			l.append(_piece("ArchePont", p, 0.0, true))
			l.append(_piece("ArchePont", Vector3(0, 0, 90.2), 180.0, true))
		"tricot":
			for v in av.monde.plan.Lampe:
				var m := av.monde.piece("TricotLampe", Vector3(v[0], v[1], v[2]), v[3], 1.0)
				m.visibility_range_end = 90.0
				l.append(m)
		"peche":
			l.append(_piece("CoinPeche", p, -60.0, false))
		"echecs":
			l.append(_piece("Echiquier", p, 0.0, true))
		"soleils":
			var g := RandomNumberGenerator.new()
			g.seed = 5
			for i in 22:
				var a := i / 22.0 * TAU + g.randf_range(-0.08, 0.08)
				var q := p + Vector3(cos(a), 0, sin(a)) * g.randf_range(6.6, 8.6)
				var r := Fabrique.rayon(av.joueur, q + Vector3(0, 6, 0), q - Vector3(0, 5, 0))
				# ni sur le seuil, ni sur une pente, ni contre un mur
				if r.is_empty() or r.normal.y < 0.8 or absf(r.position.y - p.y) > 1.6:
					continue
				l.append(
					av.monde.piece(
						"Tournesol%d" % (i % 3), r.position, rad_to_deg(-a) + g.randf_range(-20, 20), g.randf_range(0.8, 1.1)
					)
				)
	_poses[id] = l
	return l


func _piece(n: String, p: Vector3, cap: float, dur: bool) -> MeshInstance3D:
	var r := Fabrique.rayon(av.joueur, p + Vector3(0, 2.4, 0), p - Vector3(0, 6, 0))
	return av.monde.piece(n, r.position if r else p, cap, 1.0, "maille" if dur else "")
