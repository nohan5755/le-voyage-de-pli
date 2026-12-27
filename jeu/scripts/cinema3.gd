class_name Cinema3 extends Cinema2
## Après l'histoire : la fête des deux îles et son générique, et ce que chaque correspondance change
const TOUS := [
	"Cachet",
	"Bernique",
	"Zephyrine",
	"Toufik",
	"Lichen",
	"Puce",
	"Oscar",
	"Aurore",
	"Girolle",
	"Tricotin",
	"Ficelle",
	"Seraphin",
	"Marron"
]
const DANSES := {
	"Cachet": "danse_bras",
	"Bernique": "danse_carapace",
	"Zephyrine": "danse_valse",
	"Toufik": "danse_valse",
	"Lichen": "danse_twist",
	"Puce": "danse_saute",
	"Oscar": "danse_bras",
	"Aurore": "danse_valse",
	"Girolle": "danse_twist",
	"Tricotin": "danse_carapace",
	"Ficelle": "danse_saute",
	"Seraphin": "joue_orgue",
	"Marron": "danse_twist"
}
## le générique : dans l'ordre de la farandole
const ROLES := [
	["Cachet", "a gardé le secret (trois jours, un record)"],
	["Bernique", "avait préparé un discours"],
	["Puce", "l'a presque dit à tout le monde"],
	["Zephyrine", "a réglé le vent"],
	["Toufik", "s'est réveillé exprès"],
	["Lichen", "s'est beaucoup amusé, mais chut"],
	["Oscar", "avait tout calculé"],
	["Aurore", "a tenu la lumière"],
	["Girolle", "a dansé, puis dormi, puis dansé"],
	["Tricotin", "a tricoté la nappe"],
	["Ficelle", "était là en premier"],
	["Marron", "a fait le gâteau à l'oreille"],
	["Seraphin", "à l'orgue"]
]
var quoi := ""
var place := Vector3(0.2, 0, -12.6)  ## le milieu de la fête, entre la mairie et le kiosque
var _g: Generique
var _vol: MultiMeshInstance3D


func fete() -> void:
	## la fête, et ce qu'elle laisse derrière elle
	var h0 := mo.heure
	mo.vitesse_jour = 0.0
	await jouer("fete")
	if not is_inside_tree():
		return
	mo.heure = 0.06
	mo.vitesse_jour = 1.0
	var premiere: bool = not av.faits.has("fete")
	av.faits["fete"] = 1
	av._appliquer()
	av.journee.reprendre()
	av.sauver()
	if premiere:
		av.ui.dire_banniere("Les deux îles sont à toi", "Les habitants ont repris leur vie, et leur courrier", "sceau_or")
	av.ui.dire_rappel(
		"Va discuter avec les habitants des villages, des missions t'attendent.\nL'archipel a besoin de son facteur !", 15.0
	)
	assert(h0 >= 0.0)


func lampion(p: Vector3, e := 1.0) -> MeshInstance3D:
	var m := prop("LampionVol", p, e)
	m.material_override = mo._mat("lampion")
	return m


func _derriere(sauf: Array, r := 4.5) -> void:
	## les autres regardent danser, en demi-cercle au fond
	var L := TOUS.filter(func(k): return k not in sauf and k != "Seraphin")
	for i in L.size():
		var a := PI * 0.62 + PI * 0.76 * i / (L.size() - 1.0)
		_mettre(L[i], place + Vector3(sin(a) * r, 0, cos(a) * r * 0.72), place)
		joue(av.pnj[L[i]], ["applaudit"], "joie")


func _rond(k: int, n: int, r: float, t := 0.0) -> Vector3:
	var a := k * TAU / n + t
	return place + Vector3(sin(a), 0, cos(a)) * r


func _mettre(k: String, p: Vector3, vers: Vector3) -> Pnj:
	var q := scene(k)
	q.position = sol(Vector3(p.x, place.y + 0.6, p.z), 1.6)
	q._cap = atan2(vers.x - p.x, vers.z - p.z)
	q._lac = q._cap
	q.regarde = Vector3(vers.x, q.position.y, vers.z)
	q.visible = true
	return q


func _fusee(p: Vector3, c: String, e := 1.0) -> void:
	## une fusée de papier : elle monte, puis elle s'ouvre
	Sons.jouer("fusee", -9, randf_range(0.9, 1.2))
	var h := p + Vector3(randf_range(-2, 2), 15.0 * e, randf_range(-2, 2))
	anime(
		func(u):
			if u < 1.0:
				Effets.gerbe(p.lerp(h, u), 1, Color("fff0c0"), 0.4, 0.6, Vector3.DOWN, 20, 1.0, 0.35),
		0.62,
		Tween.TRANS_SINE,
		Tween.EASE_OUT
	)
	apres(
		0.64,
		func():
			if _passe:
				return
			Sons.jouer("bouquet", -8, randf_range(0.9, 1.15))
			Effets.gerbe(h, 46, Color(c), 1.7 * e, 11.0 * e, Vector3.UP, 180, 3.2, 1.7, "petale")
			Effets.gerbe(h, 22, Color("fff6d8"), 1.0 * e, 6.0 * e, Vector3.UP, 180, 2.4, 1.3)
			Effets.anneau(h, 5.0 * e, Color(c), 0.6, false)
	)


func _confettis(p: Vector3) -> void:
	for c in ["ff9fbe", "ffd34d", "5cc4cf", "ff7a5c", "a5d84e"]:
		Effets.gerbe(
			p + Vector3(randf_range(-2, 2), 0.6, randf_range(-1, 1)), 9, Color(c), 1.0, 7.5, Vector3.UP, 50, 3.0, 2.2, "petale"
		)


func _decor_de_fete() -> Dictionary:
	place.y = sol(place + Vector3(0, 2, 0)).y
	var D := {}
	var t := place + Vector3(-0.4, 0, -4.1)
	t = sol(t + Vector3(0, 2, 0))
	D.table = prop("TableFete", t)
	D.gateau = prop("Gateau", t + Vector3(0, 0.79, 0))
	D.flammes = prop("Flammes", t + Vector3(0, 0.79, 0))
	var o := Vector3(6.9, 0.0, -12.9)
	o = sol(o + Vector3(0, 2.4, 0), 0.0)
	D.orgue = av.courrier._poses.concert[0] if av.courrier._poses.has("concert") else prop("OrgueKiosque", o)
	if not av.courrier._poses.has("concert"):
		D.orgue.rotation.y = deg_to_rad(-25.0)
	D.lampes = []
	for q in [[-4.6, -4.6, "ffb765"], [4.2, -5.0, "ff9fbe"], [-4.8, 4.4, "8fe3ff"], [3.6, 4.8, "ffd86a"]]:
		D.lampes.append(_lampe(place + Vector3(q[0], 3.6, q[1]), q[2], 0.0, 11.0))
	return D


func _fete() -> void:
	# --- 1. les yeux fermés
	ui.voiler(1.0)
	await att(0.55)
	for k in TOUS:  # ils se frôlent : personne ne doit monter sur la tête d'un autre
		av.pnj[k].corps.collision_layer = 0
	cacher([av.tournees._kiosque] + av.tournees._bornes.values())
	var D := _decor_de_fete()
	mo.heure = 0.838
	mo.eclairer_net()
	var i := 0
	for k in TOUS:
		if k == "Seraphin":
			continue
		var p := _rond(i, 12, 3.5, 0.26) if i < 12 else place
		_mettre(k, p, place)
		i += 1
	var org: Node3D = D.orgue
	var bz: Vector3 = org.global_basis.z.normalized()
	var S := _mettre("Seraphin", org.global_position + bz * 0.95, org.global_position)
	S.position.y = org.global_position.y
	j.global_position = place
	j._cap = 0.0
	j.pli.cape.replacer()
	j.pli.jouer("repos", 0.0)
	pli_joue(["cache"], "dort")
	plan(func(t: float): return [place + Vector3(0.35, 1.0, 2.2 - 0.10 * t), place + Vector3(0, 0.80, 0), 40.0])
	ui.voiler(0.0)
	var d := dit(0, false)
	await att(d + 0.35)
	# --- 2. surprise !
	pli_joue(["sursaut"], "peur")
	for l: OmniLight3D in D.lampes:
		anime(func(x): l.light_energy = 1.9 * x, 0.35)
	for k in TOUS:
		joue(av.pnj[k], ["joie_saute", "joie_saute", "applaudit"], "joie")
	Sons.jouer("fanfare", -3, 1.0, 0.0)
	Sons.jouer("applaudit", -6)
	for q in 4:
		_confettis(_rond(q, 4, 3.0, 0.4))
	plan(
		func(t: float):
			return [place + Vector3(1.2 - 0.4 * t, 3.0 + 0.25 * t, 8.6 - 0.5 * t), place + Vector3(0, 0.9, -0.6), 54.0]
	)
	d = dit(1)
	for q in 3:
		_fusee(place + Vector3(-7 + 7 * q, 0, -13), ["ff9fbe", "ffd86a", "8fe3ff"][q], 1.1)
	await att(d + 1.1)
	pli_joue(["montre_objet", "joie"], "joie")
	plan(func(t: float): return [place + Vector3(-0.5, 0.95, 1.9 - 0.05 * t), place + Vector3(0, 0.80, 0), 42.0])
	d = dit(2)
	await att(d + 0.25)
	# --- 3. monsieur le maire a perdu son discours
	var B: Pnj = av.pnj.Bernique
	var C: Pnj = av.pnj.Cachet
	_mettre("Bernique", place + Vector3(1.9, 0, 1.9), place + Vector3(0.2, 0, 4.0))
	_mettre("Cachet", place + Vector3(0.75, 0, 1.75), place + Vector3(0.2, 0, 4.0))
	joue(B, ["ouvre", "compte"], "fier")
	joue(C, ["croise"], "normal")
	var m2 := (B.position + C.position) * 0.5
	plan(func(t: float): return [m2 + Vector3(-1.2 + 0.1 * t, 1.25, 3.4 - 0.1 * t), m2 + Vector3(0, 0.85, 0), 46.0])
	d = dit(3)
	await att(d + 0.1)
	joue(C, ["rit", "hausse"], "joie")
	B.regarde = C.position
	d = dit(4)
	joue(B, ["sursaut", "cache"], "mal")
	await att(d + 0.3)
	# --- 4. le gâteau
	var T: Vector3 = D.table.position
	_mettre("Zephyrine", T + Vector3(-1.5, 0, 1.0), T)
	_mettre("Puce", T + Vector3(1.05, 0, 0.95), T)
	_mettre("Marron", T + Vector3(1.6, 0, 1.1), T)
	j.global_position = sol(T + Vector3(0, 1, 1.05))
	j._cap = PI
	j.pli.gestes.actif = false
	j.pli.jouer("repos", 0.1)
	joue(av.pnj.Zephyrine, ["montre", "ouvre"], "joie")
	joue(av.pnj.Puce, ["joie_saute"], "joie")
	var gl := _lampe(T + Vector3(0, 1.75, 0.3), "ffc56a", 1.6, 4.5)
	plan(func(t: float): return [T + Vector3(-0.9 + 0.12 * t, 1.75, -2.4 + 0.08 * t), T + Vector3(0.05, 1.10, 0.35), 46.0])
	d = dit(5)
	await att(d - 0.1)
	j.pli.jouer("charge", 0.12)
	await att(0.65)
	j.pli.jouer("souffle", 0.05, 1.0, true)
	Sons.jouer("souffle", -4, 1.3)
	await att(0.12)
	D.flammes.visible = false
	gl.light_energy = 0.5
	Effets.gerbe(D.gateau.position + Vector3(0, 0.75, 0), 8, Color("f2ecff"), 0.4, 1.0, Vector3.UP, 30, -0.3, 1.0)
	Sons.jouer("applaudit", -7)
	for k in ["Zephyrine", "Puce", "Marron"]:
		joue(av.pnj[k], ["applaudit"], "joie")
	_confettis(T + Vector3(0, 0.5, 0.5))
	await att(1.3)
	# --- 5. musique !
	var fo: Vector3 = org.global_position
	j.global_position = place
	i = 0
	for k in TOUS:
		if k != "Seraphin":
			_mettre(k, _rond(i, 12, 3.5, 0.26), place)
			joue(av.pnj[k], ["applaudit"], "joie")
			i += 1
	joue(S, ["reverence"], "fier")
	S.regarde = fo + bz * 6.0
	S._lac = atan2(bz.x, bz.z)
	plan(
		func(t: float):
			return [
				fo + bz * (4.4 - 0.15 * t) + bz.cross(Vector3.UP) * 0.5 + Vector3(0, 1.5, 0),
				fo + bz * 0.6 + Vector3(0, 1.05, 0),
				46.0
			]
	)
	d = dit(6)
	await att(d + 0.15)
	S.regarde = fo
	joue(S, ["joue_orgue"], "joie")
	Sons.musique("musique_danse")
	Sons.baisser(false)
	await att(1.5)
	await _bal()
	# --- 6. les lampions
	await _lacher_lampions()
	# --- 7. le générique, en farandole sur le pont
	await _farandole()
	# --- 8. au matin
	await _au_matin()


func _bout() -> void:
	## une partie de la fête, pour l'atelier
	nom = "fete"
	for k in TOUS:
		av.pnj[k].corps.collision_layer = 0
	_decor_de_fete()
	if quoi == "farandole":
		await _farandole()
	else:
		await _lacher_lampions()


func _bal() -> void:
	## trois duos, puis la grande ronde
	j.global_position = place + Vector3(0, 0, -2.1)
	j._cap = 0.0
	j.pli.gestes.actif = false
	j.pli.jouer("applaudit", 0.1)
	var plans := [["Cachet", "Bernique"], ["Puce", "Ficelle"], ["Lichen", "Zephyrine"], ["Girolle", "Tricotin"]]
	for n in plans.size():
		if _passe:
			return
		_derriere(plans[n])
		var a := _mettre(plans[n][0], place + Vector3(-0.72, 0, 0.6), place + Vector3(0, 0, 0.6))
		var b := _mettre(plans[n][1], place + Vector3(0.72, 0, 0.6), place + Vector3(0, 0, 0.6))
		joue(a, [DANSES[plans[n][0]]], "joie")
		joue(b, [DANSES[plans[n][1]]], "joie")
		var s := 1.0 if n % 2 == 0 else -1.0
		var h: float = [1.0, 0.75, 1.3, 1.15][n]
		plan(
			func(t: float):
				var an := s * (0.55 - 0.22 * t)
				return [place + Vector3(sin(an) * 3.5, h, 0.6 + cos(an) * 3.5), place + Vector3(0, 0.72, 0.5), 44.0, s * 0.03]
		)
		await att(1.95)
	# tout le monde tourne, Pli au milieu
	var L: Array = TOUS.filter(func(k): return k != "Seraphin")
	for k in L:
		joue(_mettre(k, _rond(L.find(k), 12, 3.4), place), [DANSES[k]], "joie")
	j.global_position = place
	j.pli.jouer("groove", 0.15)
	var R := {"a": 0.0, "on": true}
	boucle(
		func(dt, _t):
			if not R.on:
				return
			R.a += dt * 0.62
			for n in L.size():
				var p: Pnj = av.pnj[L[n]]
				var q := _rond(n, L.size(), 3.4 + 0.25 * sin(R.a * 5.0), R.a)
				p.position = Vector3(q.x, lerpf(p.position.y, sol(q + Vector3(0, 1, 0), 1.0).y, 0.3), q.z)
				p.marche = 0.7
				p.regarde = place + Vector3(0, p.position.y - place.y, 0)
	)
	for q in 5:
		apres(
			0.6 + 1.05 * q,
			func():
				_fusee(
					place + Vector3(randf_range(-14, 14), 0, randf_range(-20, -12)),
					["ff9fbe", "ffd86a", "8fe3ff", "a5f07a", "ff9a5c"][q],
					1.2
				)
		)
	plan(
		func(t: float):
			var an := 0.5 + t * 0.20
			return [
				place + Vector3(sin(an) * (6.6 + 0.4 * t), 2.2 + 0.75 * t, cos(an) * (6.6 + 0.4 * t)),
				place + Vector3(0, 0.9 + 0.25 * t, 0),
				56.0
			]
	)
	await att(6.2)
	R.on = false
	for k in L:
		av.pnj[k].marche = 0.0


func _lacher_lampions() -> void:
	for i in TOUS.size():  # tous derrière Pli, en deux rangs, tournés vers nous
		var k: String = TOUS[i]
		var p := _mettre(
			k,
			place + Vector3(-4.2 + 1.4 * (i % 7) + (0.7 if i > 6 else 0.0), 0, -1.6 if i > 6 else -0.1),
			place + Vector3(0, 0, 9.0)
		)
		p.tenir("LampionVol")
		joue(p, ["porte_lampion"], "joie")
	var G: Pnj = av.pnj.Girolle
	_mettre("Girolle", place + Vector3(-0.9, 0, 1.5), place + Vector3(0, 0, 9))
	joue(G, ["porte_lampion"], "joie")
	Sons.musique("musique_berceuse")
	mo.heure = 0.87
	mo.eclairer_net()
	j.global_position = place + Vector3(0.1, 0, 1.9)
	j.pli.gestes.actif = false
	j._cap = 0.0
	var lp := lampion(place + Vector3(0.1, 0.27, 2.28), 0.58)
	j.pli.jouer("lache", 0.0, 0.0001)
	plan(func(t: float): return [place + Vector3(-0.4 + 0.1 * t, 1.25, 5.3 - 0.15 * t), place + Vector3(-0.35, 0.80, 1.4), 46.0])
	var d := dit(7)
	await att(d + 0.35)
	plan(func(t: float): return [place + Vector3(0.45, 0.85, 4.0 - 0.08 * t), place + Vector3(0.1, 0.66, 1.9), 40.0])
	d = dit(8)
	await att(d + 0.2)
	# --- et l'on lâche tout
	ui.bulles.fermer()
	j.pli.jouer("lache", 0.05, 1.0, true)
	for k in TOUS:
		var p: Pnj = av.pnj[k]
		joue(p, ["lache_lampion", "admire"], "joie")
		apres(0.55, func(): p.tenir(""))
	Sons.jouer("carillon", -4)
	var ciel := _ciel_de_lampions()
	var l0 := lp.position
	boucle(
		func(_d, _t):
			if is_instance_valid(lp) and ciel.t > 0.0:
				lp.position = (
					l0
					+ Vector3(
						0.3 * sin(ciel.t * 0.9), 0.4 * minf(ciel.t, 1.0) + 1.15 * maxf(ciel.t - 0.6, 0.0), 0.2 * sin(ciel.t * 0.7)
					)
				)
	)
	await att(0.5)
	ciel.on = true
	plan(
		func(t: float):
			var k := smoothstep(0.6, 5.5, t)
			return [place + Vector3(0.6, 1.1 + 1.4 * k, 6.6 + 1.6 * k), place + Vector3(0, 1.3 + 7.5 * k, 0), 52.0 + 8.0 * k]
	)
	await att(5.4)
	# les deux îles ferment les yeux
	var E := mo.oeil.global_position
	_lampe(E + Vector3(11, 5, 4), "ffd9b0", 2.4, 26.0)
	plan(func(t: float): return [E + Vector3(12.5 - 0.5 * t, 2.2 + 0.2 * t, 5.4), E + Vector3(0, 0.3, 0.2), 54.0])
	anime(func(k): av._oeil(1.0 - 0.60 * k), 2.6, Tween.TRANS_SINE, Tween.EASE_IN_OUT, 0.5)
	await att(3.3)
	var O := fl.oeil.global_position
	plan(func(t: float): return [O + Vector3(13.0 - 0.5 * t, 2.6 + 0.2 * t, -5.0), O + Vector3(0, 0.6, 0.2), 54.0])
	_lampe(O + Vector3(11, 5, 4), "ffd9b0", 2.4, 26.0)
	await att(2.2)
	plan(func(t: float): return [Vector3(-52.0 + 3.0 * t, 15.0 + 1.4 * t, 118.0), Vector3(6, 13.0 + 0.8 * t, 52), 58.0])
	await att(4.2)


func _ciel_de_lampions() -> Dictionary:
	## tous les lampions des deux îles : un seul semis, chacun à son pas
	var n := 420
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.mesh = mo.mailles["LampionVol"]
	m.instance_count = n
	var P: Array = []
	for i in n:
		var c := place if i < 150 else (Vector3(0, 0, 65) if i < 230 else (Vector3(0, 0, 140) if i < 330 else Vector3(30, 0, 20)))
		var r := (4.0 + 13.0 * sqrt(randf())) * (1.0 if i < 150 else 2.4)
		var a := randf() * TAU
		P.append(
			[
				c + Vector3(cos(a) * r, randf_range(0.5, 2.5) - (0.0 if i < 150 else 6.0), sin(a) * r),
				randf_range(0.75, 1.35),
				randf() * TAU,
				randf_range(0.0, 2.4),
				randf_range(1.0, 1.9)
			]
		)
		m.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.001), c))
	var s := MultiMeshInstance3D.new()
	s.multimesh = m
	s.material_override = mo._mat("lampion")
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.custom_aabb = AABB(Vector3(-400, -100, -400), Vector3(800, 400, 900))
	av.add_child(s)
	_restes.append(s)
	var E := {"t": 0.0, "on": false}
	boucle(
		func(d, _t):
			if not E.on or not is_instance_valid(s):
				return
			E.t += d
			for i in n:
				var q: Array = P[i]
				var t: float = maxf(0.0, E.t - q[3])
				var e: float = smoothstep(0.0, 0.8, t) * q[4]
				# ils ralentissent en montant, puis flottent
				var h: float = q[1] * 22.0 * (1.0 - exp(-t * 0.075))
				var p: Vector3 = q[0] + Vector3(0.9 * sin(t * 0.5 + q[2]) + 0.22 * t, h, 0.7 * cos(t * 0.43 + q[2]))
				m.set_instance_transform(
					i,
					Transform3D(
						Basis.from_euler(Vector3(0.08 * sin(t + q[2]), q[2], 0.08 * cos(t * 0.8 + q[2]))).scaled(
							Vector3.ONE * maxf(e, 0.001)
						),
						p
					)
				)
	)
	return E


func _farandole() -> void:
	## ils traversent le pont en file, lampion au poing, et chacun a son nom
	_g = Generique.new(ui.tx)
	av.add_child(_g)
	_restes.append(_g)
	ui.cine["generique"] = true
	Sons.musique("musique_danse")
	# leur route serpente avec le pont : le tracé vient du plan de Flanelle, donc du modèle lui-même
	var c := Curve3D.new()
	c.bake_interval = 0.4
	for q in [Vector2(0, 22), Vector2(0.5, 27)]:
		c.add_point(Vector3(q.x, 0, q.y), Vector3(0, 0, -2.0), Vector3(0, 0, 2.0))
	var axe: Array = av.flanelle.plan.PontAxe
	for k in range(axe.size() - 1, -1, -2):
		var q: Vector3 = av.flanelle.position + Vector3(axe[k][0], 0, axe[k][2])
		q.y = 0.0
		c.add_point(q)
	for z: float in [108.0, 128.0]:
		c.add_point(Vector3(0, 0, z), Vector3(0, 0, -3.5), Vector3(0, 0, 3.5))
	var F := {"s": 17.0}
	var file := ["Pli"] + ROLES.map(func(r): return r[0])
	for k in ROLES.map(func(r): return r[0]):
		var p := scene(k)
		if k in ["Cachet", "Zephyrine", "Lichen", "Aurore", "Tricotin", "Marron"]:
			p.tenir("LampionVol")
			joue(p, ["porte_lampion"], "joie")
			continue
		joue(
			p,
			(
				["danse_saute"]
				if k in ["Puce", "Ficelle"]
				else ["danse_bras" if k in ["Cachet", "Oscar", "Aurore"] else "danse_valse"]
			),
			"joie"
		)
	j.pli.gestes.actif = false
	j.pli.jouer("farandole", 0.1)
	var ou := func(n: int) -> Vector3:
		var s: float = F.s - n * 1.32
		var q := c.sample_baked(clampf(s, 0.0, c.get_baked_length()), true)
		return q + Vector3(0.22 * sin(s * 0.9), 0, 0)
	# la caméra tourne avec la route : elle reste au-dessus du pont, à la même place par rapport à la file
	var pres := func(n: int, v: Vector3) -> Vector3:
		var u: Vector3 = ou.call(n - 1) - ou.call(n + 1)
		return ou.call(n) + v.rotated(Vector3.UP, atan2(u.x, u.z))
	var ys := {}
	var rien: Array[RID] = []
	boucle(
		func(d, _t):
			F.s += d * 2.15
			for n in file.size():
				var p: Vector3 = ou.call(n)
				var v: Vector3 = ou.call(n - 1) - p
				var r := Fabrique.rayon(
					j, p + Vector3(0, ys.get(n, 4.0) + 1.4, 0), p + Vector3(0, ys.get(n, 0.0) - 6.0, 0), 1, rien
				)
				if r:
					ys[n] = lerpf(ys.get(n, r.position.y), r.position.y, 1.0 - exp(-12.0 * d))
				p.y = ys.get(n, 0.0)
				if n == 0:
					j.global_position = p
					j._cap = atan2(v.x, v.z)
				else:
					var h: Pnj = av.pnj[file[n]]
					h.position = p
					h.marche = 1.0
					h.regarde = p + v.normalized() * 6.0
	)
	mo.heure = 0.885
	mo.eclairer_net()
	var suivi := _lampe(Vector3.ZERO, "ffcb90", 2.6, 11.0)
	boucle(func(_d, _t): suivi.position = pres.call(5, Vector3(-2.5, ys.get(5, 0.0) + 3.0, 0)))
	# la file entière, puis chacun son tour
	plan(func(t: float): return [pres.call(2, Vector3(-11.0 + 0.6 * t, 3.2, 7.5)), pres.call(5, Vector3(0, 1.0, 0)), 50.0])
	_g.carton("Le Voyage de Pli", "", 0, 3.2)
	await att(3.4)
	for i in ROLES.size():
		if _passe:
			break
		var n := i + 1
		var k: String = ROLES[i][0]
		var s := -1.0 if i % 2 == 0 else 1.0
		var ht: float = av.pnj[k].hauteur()
		match i % 4:
			0:
				plan(
					func(t: float):
						return [
							pres.call(n, Vector3(-2.7, 0.9 + ys.get(n, 0.0), 1.5 - 0.35 * t)),
							pres.call(n, Vector3(0.0, ys.get(n, 0.0) + ht * 0.50, 0.5)),
							46.0,
							0.02
						]
				)
			1:
				plan(
					func(t: float):
						return [
							pres.call(n, Vector3(2.6, 1.25 + ys.get(n, 0.0), 1.5 - 0.2 * t)),
							pres.call(n, Vector3(0.0, ys.get(n, 0.0) + ht * 0.62, -0.4)),
							48.0,
							-0.03
						]
				)
			2:
				plan(
					func(t: float):
						return [
							pres.call(n, Vector3(-2.7 - 0.08 * t, 1.95 + ys.get(n, 0.0), 0.1)),
							pres.call(n, Vector3(0.0, ys.get(n, 0.0) + ht * 0.45, 0.25)),
							44.0
						]
				)
			3:
				plan(
					func(t: float):
						return [
							pres.call(n, Vector3(3.1, 1.3 + ys.get(n, 0.0) + 0.1 * t, 0.9)),
							pres.call(n, Vector3(0.0, ys.get(n, 0.0) + ht * 0.50, 0.3)),
							46.0
						]
				)
		_g.carton(Pnj.NOMS[k].get_slice(",", 0), ROLES[i][1], int(s), 2.05)
		await att(2.15)
	if _passe:
		return
	# le facteur, en tête
	plan(
		func(t: float):
			return [
				pres.call(0, Vector3(-0.9 + 0.2 * t, ys.get(0, 0.0) + 0.75, 2.7)),
				pres.call(0, Vector3(0, ys.get(0, 0.0) + 0.72, 0)),
				46.0
			]
	)
	_g.carton("Pli", "a livré tout le courrier", 0, 2.4)
	await att(2.5)
	# de très haut : les deux îles, les lampions, et ceux qui ont fait le jeu
	Sons.musique("musique_berceuse")
	plan(func(t: float): return [Vector3(-66.0 + 1.6 * t, 25.0 + 0.8 * t, 92.0 - 1.3 * t), Vector3(4, 5.0 + 0.5 * t, 58), 56.0])
	_g.carton(
		"Un jeu de Nohan",
		"Tu as fini l'histoire principale, mais il te reste encore beaucoup à découvrir.\nPlein de missions t'attendent encore !",
		0,
		6.4
	)
	await att(6.6)
	_g.carton("Fabriqué avec Godot et Blender", "deux outils libres, merci à ceux qui les font", 0, 3.2)
	await att(3.4)
	_g.titre()
	await att(5.6)
	_g.carton("Merci d'avoir joué", "", 0, 3.0)
	await att(3.0)


func _au_matin() -> void:
	ui.voiler(1.0)
	await att(0.5)
	if is_instance_valid(_g):
		_g.vider()
	_boucles = []
	for k in TOUS:
		var p: Pnj = av.pnj[k]
		p.corps.collision_layer = 1
		p.tenir("")
		p.marche = 0.0
		p.position = p.get_meta("p0")
		p._cap = p.get_meta("cap0")
		p._lac = p._cap
	for m: Node in _restes:
		if is_instance_valid(m) and m is MeshInstance3D:
			m.visible = false
		elif is_instance_valid(m) and m is OmniLight3D:
			m.light_energy = 0.0
	av._oeil(1.0)
	# Pli s'est endormi au pied du kiosque ; une lettre tombe du ciel
	var b: Vector3 = sol(Vector3(1.2, 2.5, -7.2))
	j.global_position = b
	j._cap = 0.5
	j.pli.cape.replacer()
	j.pli.gestes.actif = false
	j.pli.jouer("sieste", 0.0)
	j.pli.visage.pendant("dort", 4.4)
	mo.heure = 0.975
	mo.eclairer_net()
	Sons.musique("musique")
	var f := Vector3(sin(0.5), 0, cos(0.5))
	var r := f.cross(Vector3.UP)
	anime(func(x): mo.heure = fposmod(lerpf(0.975, 1.045, x), 1.0), 7.0)
	plan(func(t: float): return [b + f * (3.0 - 0.08 * t) + r * 1.1 + Vector3(0, 1.0, 0), b + Vector3(0, 0.50, 0), 46.0])
	ui.voiler(0.0)
	await att(1.4)
	var l := prop("Lettre", b + Vector3(0, 5, 0), 1.7)
	var v := rail(
		[
			b + f * 0.4 + Vector3(-1.6, 3.6, 0),
			b + f * 0.4 + Vector3(0.9, 2.6, 0.2),
			b + f * 0.4 + Vector3(-0.5, 1.7, 0),
			b + f * 0.28 + Vector3(0, 0.95, 0)
		]
	)
	Sons.jouer("carillon", -9, 1.3)
	anime(
		func(u):
			l.position = sur(v, u)
			l.rotation = Vector3(0.6 * sin(u * 11.0), 0.5 + u * 4.0, 0.5 * cos(u * 9.0)),
		2.3,
		Tween.TRANS_SINE,
		Tween.EASE_OUT
	)
	await att(2.2)
	Sons.jouer("lettre", -6)
	l.visible = false
	j.pli.jouer("lit", 0.25)
	j.pli.visage.pendant("joie", 3.0)
	plan(func(t: float): return [b + f * (2.1 - 0.05 * t) - r * 0.7 + Vector3(0, 1.0, 0), b + Vector3(0, 0.72, 0), 42.0])
	var d := dit(9)
	await att(d + 0.3)
	d = dit(10, false)
	await att(d + 0.5)
	plan(func(t: float): return [b + f * (1.55 - 0.03 * t) + r * 0.35 + Vector3(0, 0.88, 0), b + Vector3(0, 0.76, 0), 40.0])
	j.pli.visage.pendant("joie", 6.0)
	d = dit(11, false)
	await att(d + 0.8)
	ui.bulles.fermer()
	# un flocon, un seul : quelque part, il neige
	var fc := prop("Flocon", b + Vector3(0, 6, 0), 1.0)
	var bas := b + f * 0.42 + Vector3(0, 0.90, 0)
	var vf := rail([bas + Vector3(0.7, 2.6, 0), bas + Vector3(-0.4, 1.7, 0.1), bas + Vector3(0.25, 0.8, 0), bas])
	Sons.jouer("flocon", -5)
	anime(
		func(u):
			if is_instance_valid(fc):
				fc.position = sur(vf, u)
				fc.rotation.z = u * 5.0,
		3.0,
		Tween.TRANS_LINEAR
	)
	j.pli.jouer("curieux", 0.35)
	plan(
		func(t: float): return [b + f * 2.3 + r * 0.5 + Vector3(0, 0.95, 0), b + Vector3(0, 0.98 - 0.06 * minf(t, 3.0), 0), 50.0]
	)
	await att(3.1)
	if is_instance_valid(fc):
		fc.visible = false
	Effets.gerbe(bas, 7, Color("eaf8ff"), 0.25, 1.2, Vector3.UP, 90, 0.4, 0.7)
	j.pli.jouer("ebroue", 0.08, 1.0, true)
	await att(1.5)
	ui.voiler(1.0)
	await att(0.45)
	j.pli.jouer("repos", 0.0)
	cam.lacet = 0.5
	ui.voiler(0.0)


func _libre_de(p: Vector3, v: Vector3, h: float) -> Vector3:
	## le même recul, tourné jusqu'à ce que rien ne cache la scène : ni mur, ni arbre, ni lampadaire
	var gene := []
	for T: Terrain in [mo, fl]:
		var z := Flanelle.PLACE.z if T == fl else 0.0
		for q in [
			["Lampe", 0.7],
			["Lampion", 1.0],
			["Panneau", 0.7],
			["Boite", 0.7],
			["Arbre", 2.1],
			["Cerisier", 2.1],
			["Sapin", 1.7],
			["Erable", 2.1],
			["Buisson", 0.9]
		]:
			for a in T.plan.get(q[0], []):
				var c := Vector3(a[0] - p.x, 0, a[2] + z - p.z)
				if c.length() < 24.0 and c.length() > 1.0:
					gene.append([c, q[1]])
	var phare := quoi == "soleils"
	for a: float in [0.0, 0.35, -0.35, 0.7, -0.7, 1.1, -1.1, 1.6, -1.6, 2.2, -2.2, PI]:
		var u := v.rotated(Vector3.UP, a)
		var ok := true
		for c: Vector3 in [Vector3(0, h, 0), Vector3(0, 0.6, 0), Vector3(1.6, 1.0, 0), Vector3(-1.6, 1.0, 0)]:
			var o := p + c
			var w := (p + u - o).normalized()
			if not phare and Fabrique.rayon(j, o + w * 1.9, p + u, 3):
				ok = false
		for m in gene:
			var g: Vector3 = m[0]
			var plat := (u * Vector3(1, 0, 1)).normalized()
			var l := g.dot(plat)
			if l > 0.4 and l < u.length() + 1.0 and (g - plat * l).length() < float(m[1]) + (0.12 * l if phare else 0.0):
				ok = false
		if ok:
			return u
	return v


# --- une correspondance s'achève : ce qui change apparaît, et ceux qui l'ont voulu s'en réjouissent
func _change() -> void:
	var dep := j.global_position
	var cap := j._cap
	var h0 := mo.heure
	ui.voiler(1.0)
	await att(0.5)
	var id := quoi
	var p := sol(av.courrier.lieu(id) + Vector3(0, 2.0, 0), 0.0)
	if id == "concert":
		mo.heure = 0.775
	elif mo.nuit > 0.2 or mo.heure > 0.7:
		mo.heure = 0.3
	mo.eclairer_net()
	cacher([av.tournees._kiosque] + av.tournees._bornes.values())
	j.visible = false
	j.global_position = p + Vector3(0, 0.2, 0) if id != "soleils" else dep
	var V := (
		{
			"concert": [Vector3(-6.0, 1.7, 2.6), 1.1, 46.0],
			"club": [Vector3(6.2, 2.3, 3.4), 1.4, 52.0],
			"pont": [Vector3(-2.4, 2.3, -9.0), 2.0, 54.0],
			"tricot": [Vector3(3.4, 1.7, 2.6), 1.2, 50.0],
			"peche": [Vector3(-3.6, 2.4, 5.2), 0.9, 52.0],
			"echecs": [Vector3(4.2, 1.8, 1.4), 0.6, 48.0],
			"soleils": [Vector3(8.0, 3.6, 17.0), 1.8, 54.0]
		}[id]
		as Array
	)
	V[0] = _libre_de(p, V[0], float(V[1]))
	plan(
		func(t: float):
			return [p + (V[0] as Vector3) * (1.0 - 0.025 * t) + Vector3(0, 0.08 * t, 0), p + Vector3(0, V[1], 0), V[2]]
	)
	ui.voiler(0.0)
	await att(0.7)
	# les choses poussent l'une après l'autre
	var deja: bool = av.courrier._poses.has(id)
	var l: Array = av.courrier.poser(id)
	var n := 0
	for m: MeshInstance3D in l:
		if deja:
			break
		var e := m.scale
		m.scale = Vector3.ONE * 0.01
		var t := minf(n * 0.09, 1.6)
		anime(func(x): m.scale = e * maxf(0.01, x), 0.65, Tween.TRANS_BACK, Tween.EASE_OUT, t)
		apres(
			t + 0.12,
			func():
				Effets.gerbe(
					m.global_position + Vector3(0, 0.5, 0), 12, Color("ffe08a"), 1.0, 4.0, Vector3.UP, 120, 1.2, 0.8, "petale"
				)
		)
		n += 1
	Sons.jouer("enigme", -4, 1.0, 0.0)
	Sons.jouer("pouf", -8)
	await att(0.9)
	# et les deux amis arrivent
	var duo: Array = {
		"concert": [["Seraphin", 0.95, "joue_orgue"], ["Zephyrine", Vector3(-3.7, 0, -1.3), "danse_valse"]],
		"club": [["Puce", Vector3(2.0, 0, 1.4), "joie_saute"], ["Ficelle", Vector3(2.4, 0, -0.4), "danse_saute"]],
		"pont": [["Girolle", Vector3(-0.8, 0, -1.6), "applaudit"], ["Bernique", Vector3(0.8, 0, -1.6), "ouvre"]],
		"tricot": [["Tricotin", Vector3(-1.1, 0, 0.9), "admire"], ["Cachet", Vector3(0.3, 0, 1.3), "applaudit"]],
		"peche": [["Toufik", Vector3(-0.2, 0, 1.3), "etire"], ["Marron", Vector3(1.2, 0, 1.5), "applaudit"]],
		"echecs": [["Lichen", 0.92, "echecs"], ["Oscar", -0.92, "echecs"]],
		"soleils": [["Aurore", Vector3(1.6, 0, 9.4), "admire"], ["Marron", Vector3(3.2, 0, 9.2), "ecoute"]]
	}[id]
	for q in duo:
		# au phare, on se tient du côté de la caméra
		var ici: Vector3 = (
			q[1].rotated(Vector3.UP, atan2(V[0].x, V[0].z) - 0.44)
			if id == "soleils"
			else (q[1] if q[1] is Vector3 else Vector3.ZERO)
		)
		var o: Vector3 = p + (l[0].global_basis.z.normalized() * float(q[1]) if q[1] is float else ici)
		var w := _mettre(q[0], o, p if id != "pont" else o + Vector3(0, 0, -4))
		if q[1] is float:
			w.position = l[0].global_position + l[0].global_basis.z.normalized() * float(q[1])
			w.assis = 0.42 if id == "echecs" else 0.0
		else:
			w.position = sol(o + Vector3(0, 1.8, 0))
		joue(w, [q[2]], "joie")
		Effets.gerbe(w.position + Vector3(0, 0.6, 0), 10, Color("fff3d8"), 0.8, 3.0, Vector3.UP, 120, 1.0, 0.6)
	if id == "concert":
		Sons.musique("musique_danse")
	await att(4.0)
	ui.voiler(1.0)
	await att(0.45)
	j.visible = true
	j.global_position = dep
	j._cap = cap
	mo.heure = h0
	mo.eclairer_net()
	ui.voiler(0.0)
