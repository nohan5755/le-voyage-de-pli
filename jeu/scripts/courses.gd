class_name Courses extends Node
## Des cerceaux dans l'ordre et un chrono qui part au premier. On rate ? Ils reviennent, on recommence
signal finie(k: String, t: float)
signal ratee(k: String)
## clé : [nom, île, temps donné, cerceaux]. Hauteur négative : au-dessus du sol ; positive : exacte
const TRACES := {
	"village":
	[
		"Le tour du village",
		1,
		18.0,
		[
			[0, -1.7, -9],
			[1.2, -1.7, -17],
			[2, -3.4, -25],
			[-4, -1.7, -30.8],
			[-12, -1.7, -33],
			[-13.2, -3.4, -24.5],
			[-14.6, -1.7, -14],
			[-15.6, -1.7, -4.5],
			[-10.5, -3.4, 1.6],
			[0.5, -1.7, 1]
		],
		[-0.5, 0, -1]
	],
	"ficelle":
	[
		"La course de Ficelle",
		2,
		45.0,
		[
			[-16, 6.5, 37],
			[-16, 13.2, 37],
			[-25, 12, 33.5],
			[-33, 10.4, 38.5],
			[-37, 6.8, 32],
			[-37, 14.6, 32],
			[-47, 13, 30.5],
			[-52.5, 12.2, 36.5],
			[-50, 11.2, 45],
			[-41.5, 10, 48.5],
			[-34, 8.8, 48],
			[-27, 3.6, 41.5],
			[-23, 7.0, 40],
			[-16, 12.6, 37],
			[-8.5, 8.5, 27.5],
			[-18, 3.6, 31.5]
		],
		[-14.0, 1.6, 34.5]
	],
	"moulin":
	[
		"La descente du moulin",
		1,
		12.0,
		[[-50.5, 13.0, -27.5], [-42, 12.2, -20], [-33, 11, -13], [-23, 9.5, -8], [-14, 8, -1], [-6, 6.5, 7], [0, 4.5, 16]],
		[-56, 9.4, -29]
	],
	"temple":
	[
		"Du temple au village",
		1,
		15.0,
		[
			[6, 17.2, -81],
			[12, 16.2, -73],
			[19, 14.6, -63],
			[21, 12.8, -51],
			[16, 11, -40],
			[8, 9.3, -30],
			[1, 5.4, -20],
			[0, 3.4, -9]
		],
		[3.2, 15.8, -86.0]
	],
	"iles":
	[
		"D'île en île",
		1,
		13.0,
		[
			[115, 12.4, 41],
			[108, 11.2, 34],
			[102, 9.8, 25],
			[101.5, 8.4, 15],
			[103, 10.5, 7],
			[94, 9.6, 4],
			[84, 8, 1],
			[73, 6.4, -2],
			[64, 5, 0]
		],
		[120, 11.2, 41.5]
	],
	"cretes":
	[
		"Les crêtes rousses",
		2,
		15.0,
		[
			[-41, 11.2, -23],
			[-33, 9.8, -16],
			[-26, 13.5, -6],
			[-15, 12, -5],
			[-4, 10.4, -8],
			[7, 8.6, -13],
			[18, 6.8, -19],
			[28, 5.2, -25]
		],
		[-46, 9.4, -27]
	],
	"ronde":
	[
		"La grande ronde",
		2,
		18.0,
		[
			[59, 11.4, 13],
			[50, 10.4, 18.5],
			[41, 11.7, 24.5],
			[32.5, 10.9, 30],
			[23, 9.9, 36],
			[14, 11.5, 42],
			[4, 10.5, 40],
			[-6, 9.5, 38.5],
			[-16, 12.5, 37],
			[-26, 11.4, 36],
			[-37, 13.2, 32.5]
		],
		[56, 0.2, 11]
	],
	# --- les glissades : des portes posées au sol, à passer assis sur la cape
	"luge_moulin":
	[
		"La rampe du moulin",
		1,
		26.0,
		[
			[-66.7, 0, -20.5],
			[-57.9, 0, -17.7],
			[-48.4, 0, -18.3],
			[-39.2, 0, -16.7],
			[-33.0, 0, -9.7],
			[-27.4, 0, -2.0],
			[-18.6, 0, 1.1],
			[-10.6, 0, 0.9],
			[-3.0, 0, -1.2],
			[0.2, 0, -9.5],
			[0.0, 0, -19],
			[0.6, 0, -29],
			[1.8, 0, -39],
			[4.2, 0, -48.5],
			[5, 0, -57]
		],
		[-64.4, 9.6, -29.6]
	],
	"luge_colline":
	[
		"Le slalom de la colline",
		1,
		17.0,
		[[11.5, 0, -92], [17.5, 0, -91.4], [23.5, 0, -88.5], [29.5, 0, -94.5], [35.6, 0, -89.5], [42, 0, -91], [49, 0, -88]],
		[5.0, 16.0, -92.0]
	],
	"luge_flanelle":
	[
		"Le grand toboggan roux",
		2,
		21.0,
		[
			[-51.9, 0, -22.4],
			[-46.5, 0, -16.1],
			[-38.2, 0, -14.4],
			[-30.4, 0, -17.5],
			[-23.6, 0, -22.5],
			[-15.9, 0, -26],
			[-9.2, 0, -29.8],
			[-5.8, 0, -36.8],
			[-0.8, 0, -40.0],
			[0, 0, -49],
			[0.2, 0, -58],
			[0, 0, -67]
		],
		[-49.2, 9.6, -28.6]
	]
}
const LUGES := ["luge_moulin", "luge_colline", "luge_flanelle"]
## Les courses de l'histoire. clé : [mission, étape, secondes]. Temps réglés par Nohan ; on recommence tant qu'on veut
const HISTOIRE := {
	"village": [1, 3, 18.0],
	"moulin": [2, 5, 12.0],
	"iles": [3, 3, 13.0],
	"temple": [4, 4, 15.0],
	"cretes": [7, 3, 15.0],
	"ficelle": [9, 3, 45.0],
	"ronde": [11, 1, 18.0]
}
## En course libre, une fois les gestes appris, certains cerceaux deviennent autre chose. [rang, geste, x, y, z], hauteur comme plus haut
const GESTES := {
	"village": [[5, "accroche", -13.2, -6.2, -24.5], [8, "tambour", -10.5, -0.05, 1.6]],
	"moulin": [[3, "accroche", -23, 11.6, -8], [5, "tambour", -6, 2.6, 7]],
	"temple": [[2, "accroche", 19, 17.2, -63], [5, "tambour", 8, 5.0, -30]],
	"iles": [[2, "accroche", 102, 12.2, 25], [6, "tambour", 84, 4.4, 1]],
	"cretes": [[4, "accroche", -4, 12.8, -8], [6, "tambour", 18, 3.0, -19]],
	"ronde": [[3, "accroche", 32.5, 12.6, 30], [9, "accroche", -26, 13.6, 36]],
	"ficelle": [[8, "accroche", -50, 13.8, 45]]
}
# _recit : les cerceaux affichés sont ceux de l'histoire ; _lettre : celle que Pli poursuit depuis le temple
var _recit := false
var _lettre: Node3D
var av: Aventure
var en := ""
var i := 0
var t := 0.0
var lancee := false
var noeuds: Array = []
var _ph := 0.0


## la course que l'histoire attend maintenant, ou rien
func du_moment() -> String:
	for k in HISTOIRE:
		if HISTOIRE[k][0] == av.mission and HISTOIRE[k][1] == av.etape:
			return k
	return ""


func histoire() -> bool:
	return en != "" and en == du_moment()


func duree(k: String) -> float:
	return HISTOIRE[k][2] if k == du_moment() else TRACES[k][2]


## pose ou retire les cerceaux de l'histoire, sans déranger une course en cours
func accorder() -> void:
	var k := du_moment()
	if k != "" and en != k:
		tracer(k)
	elif k == "" and _recit:
		effacer()


## où aller : la ligne de départ tant qu'on en est loin, puis le prochain cerceau
func reperes() -> Array:
	if en == "":
		return []
	var c := cible()
	return [depart(en) if not lancee and av.joueur.global_position.distance_to(depart(en)) > 14.0 else c - Vector3(0, 2.4, 0)]


func points(k: String) -> Array:
	var T: Array = TRACES[k]
	var o := av.flanelle.position if T[1] == 2 else Vector3.ZERO
	if k in LUGES:
		return T[3].map(func(a): return _terre(o + Vector3(a[0], 0, a[2])))
	return T[3].map(
		func(a):
			var p := o + Vector3(a[0], a[1], a[2])
			return p if a[1] >= 0.0 else av.cinema.sol(Vector3(p.x, 5.0, p.z), 0.0) + Vector3(0, -a[1], 0)
	)


func _terre(p: Vector3) -> Vector3:
	## le sol vu de haut : une piste passe aussi au sommet des collines
	var r := Fabrique.rayon(av.joueur, Vector3(p.x, 40.0, p.z), Vector3(p.x, -12.0, p.z))
	return r.position if r else p


func gestes(k: String) -> Dictionary:
	## rang : [geste, place], selon ce que Pli sait faire ; rien dans les courses de l'histoire
	var G := {}
	if k == du_moment():
		return G
	var o := av.flanelle.position if TRACES[k][1] == 2 else Vector3.ZERO
	for a in GESTES.get(k, []):
		if av.joueur.peut_accrocher if a[1] == "accroche" else av.joueur.peut_piquer:
			var p := o + Vector3(a[2], a[3], a[4])
			G[a[0]] = [a[1], p if a[3] >= 0.0 else av.cinema.sol(Vector3(p.x, 5.0, p.z), 0.0) + Vector3(0, -a[3], 0)]
	return G


func geste() -> String:
	## ce que demande la prochaine étape : "" pour un simple cerceau
	return noeuds[i].get_meta("geste", "") if en != "" and i < noeuds.size() else ""


func depart(k: String) -> Vector3:
	var a: Array = TRACES[k][4]
	return Vector3(a[0], a[1], a[2]) + (av.flanelle.position if TRACES[k][1] == 2 else Vector3.ZERO)


func au_depart(k: String) -> void:
	## un voile, et Pli est de nouveau sur la ligne
	av.ui.voiler(1.0)
	av._tenir(true)
	await get_tree().create_timer(0.35).timeout
	var p := depart(k)
	var j := av.joueur
	var v: Vector3 = points(k)[0] - p
	j.global_position = av.cinema.sol(p + Vector3(0, 1.5, 0), 0.0) + Vector3(0, 0.1, 0)
	j.velocity = Vector3.ZERO
	j._cap = atan2(v.x, v.z)
	j.cam.lacet = atan2(-v.x, -v.z)
	j.cam._pos = j.global_position
	j.pli.cape.replacer()
	j.soigner()
	av.ui.voiler(0.0)
	av._tenir(false)


func tracer(k: String) -> void:
	effacer()
	en = k
	i = 0
	t = 0.0
	lancee = false
	_recit = histoire()
	var P := points(k)
	var G := gestes(k)
	for n in G:
		P[n] = G[n][1]
	if k in LUGES:
		_planter(P)
		_teinter()
		return
	for n in P.size():
		var g: String = G[n][0] if G.has(n) else ""
		var m := av.monde.piece(
			"Tambour" if g == "tambour" else "Anneau", P[n], 0, 1.35 if g == "accroche" else (1.15 if g != "" else 3.2)
		)
		var u: Vector3 = P[mini(n + 1, P.size() - 1)] - P[maxi(n - 1, 0)]
		m.rotation.y = atan2(u.x, u.z)
		m.set_meta("h", Effets.halo(m, Color("8fe3ff"), 3.0 if g == "tambour" else 1.4, 0.4))
		m.set_meta("geste", g)
		match g:
			"tambour":
				# un tambour posé sur son nuage
				var x := Fabrique.poser(m, av.monde.mailles.Nuage0, av.monde._m_nuage, Vector3(0, -0.75, 0))
				var b := x.get_aabb()
				x.scale = Vector3(4.4 / b.size.x, 1.7 / b.size.y, 3.8 / b.size.z)
				x.position = Vector3(0, -0.35, 0) - b.get_center() * x.scale
				x.visible = Fabrique.rayon(av.joueur, P[n] + Vector3(0, 0.5, 0), P[n] - Vector3(0, 1.2, 0)).is_empty()
				m.add_to_group("choc")
				m.set_meta("choc", _boum.bind(m, n))
			"accroche":
				av.joueur.anneaux.append(m)
				m.set_meta("arrivee", func(): _franchir() if en != "" and i == n else null)
		noeuds.append(m)
	if k == "temple" and _recit:
		_lettre = av.monde.piece("Lettre", P[0], 0, 1.8)
		Effets.halo(_lettre, Color("ffd86a"), 2.0, 0.7)
	_teinter()
	av._courants_monde.call_deferred()


func _planter(P: Array) -> void:
	## les portes d'une piste, chacune en travers de la descente ; la dernière est l'arrivée
	for n in P.size():
		var m := av.monde.piece("ArriveeLuge" if n == P.size() - 1 else "PorteLuge", P[n])
		var u: Vector3 = P[mini(n + 1, P.size() - 1)] - P[maxi(n - 1, 0)]
		m.rotation.y = atan2(u.x, u.z)
		m.set_meta("h", Effets.halo(m, Color("8fe3ff"), 1.5, 0.3))
		m.set_meta("geste", "porte")
		noeuds.append(m)


func effacer() -> void:
	for m in noeuds:
		if is_instance_valid(m):
			av.joueur.anneaux.erase(m)
			m.remove_from_group("choc")
			m.queue_free()
	noeuds = []
	if en != "":
		av.ui.minuteur = -1.0
	if is_instance_valid(_lettre):
		_lettre.queue_free()
	_lettre = null
	if en != "":  # une fois l'image finie : si la course recommence aussitôt, ses colonnes d'air n'ont pas bougé
		av._courants_monde.call_deferred()
	en = ""
	lancee = false
	_recit = false


func _teinter() -> void:
	for n in noeuds.size():
		var m: Node3D = noeuds[n]
		m.visible = n >= i and n < i + 3
		var h: ShaderMaterial = (m.get_meta("h") as MeshInstance3D).material_override
		h.set_shader_parameter("teinte", Color("ffc53d") if n == i else Color("8fe3ff"))
		h.set_shader_parameter("force", 0.85 if n == i else 0.25)


func cible() -> Vector3:
	return noeuds[i].global_position if en != "" and i < noeuds.size() else Vector3.INF


func _process(d: float) -> void:
	if en == "":
		return
	_ph += d
	if not is_instance_valid(noeuds[mini(i, noeuds.size() - 1)]):
		en = ""
		return
	for n in range(i, mini(i + 3, noeuds.size())):
		var m: Node3D = noeuds[n]
		if m.get_meta("geste") == "":
			m.scale = Vector3.ONE * (3.2 + (0.25 * sin(_ph * 5.0) if n == i else -0.5))
		elif m.get_meta("geste") == "porte":
			m.scale = Vector3.ONE * (1.0 + (0.05 * sin(_ph * 6.0) if n == i else 0.0))
		elif m.get_meta("geste") == "accroche":
			m.scale = Vector3.ONE * (1.35 + (0.12 * sin(_ph * 5.0) if n == i else 0.0))
		else:
			m.scale = m.scale.lerp(Vector3.ONE * 1.15, 1.0 - exp(-7.0 * d))
	if is_instance_valid(_lettre):  # la lettre volette toujours un cerceau plus loin
		var but: Vector3 = noeuds[mini(i + 1, noeuds.size() - 1)].global_position
		_lettre.global_position = _lettre.global_position.lerp(but + Vector3(0, 0.5 * sin(_ph * 3.0), 0), 1.0 - exp(-2.2 * d))
		_lettre.rotation = Vector3(0.4 * sin(_ph * 4.0), _ph * 2.0, 0.5 * sin(_ph * 2.6))
	if av.occupe:
		return
	# on est parti faire autre chose
	if not histoire() and not lancee and av.joueur.global_position.distance_to(noeuds[0].global_position) > 45.0:
		effacer()
		return
	if lancee and av.joueur._retour:  # tombé dans les nuages : on reprend au départ
		var k := en
		tracer(k)
		while av.joueur._retour:
			await get_tree().process_frame
		au_depart(k)
		return
	if lancee:
		t += d
		av.ui.minuteur = maxf(duree(en) - t, 0.0)
		if t > duree(en):
			var k := en
			Sons.jouer("vide", -2, 0.8)
			tracer(k)
			ratee.emit(k)
			au_depart(k)
			return
	var p := av.joueur.global_position + Vector3(0, 0.6, 0)
	if geste() == "" and p.distance_to(noeuds[i].global_position) < 2.5:
		_franchir()
	elif geste() == "porte":
		var w: Vector3 = p - noeuds[i].global_position
		if absf(w.y) < 4.5 and Vector2(w.x, w.z).length() < 2.6:
			if av.joueur.etat == "glisse":
				_franchir()
			else:
				av.ui.dire_astuce("C|assis sur la cape, c'est la règle !")


func _boum(m: Node3D, n: int) -> void:
	m.scale = Vector3(1.45, 0.65, 1.45)
	Sons.jouer("tambour", 0, 1.0, 0.0)
	Effets.anneau(m.global_position + Vector3(0, 1.1, 0), 4.5, Color("8fe3ff"), 0.6)
	if en != "" and i == n:
		_franchir()


func _franchir() -> void:
	## une étape de plus, quel que soit le geste
	var m: Node3D = noeuds[i]
	Effets.anneau(m.global_position, 3.8, Color("ffe08a"), 0.5, false)
	Effets.gerbe(m.global_position, 16, Color("ffd86a"), 1.0, 5.0, Vector3.UP, 180, 1.0, 0.8, "petale")
	Sons.jouer("cristal", -3, 0.9 + 0.09 * i, 0.0)
	av.joueur.porte = maxf(av.joueur.porte, 3.5)
	if geste() == "porte":  # chaque porte relance la luge : une piste traverse aussi le plat
		av.joueur.relancer(3.4)
	lancee = true
	i += 1
	_teinter()
	match geste():
		"accroche":
			av.ui.dire_astuce("Clic droit|t'accrocher à l'anneau " + Jeu.PAVE)
		"tambour":
			av.ui.dire_astuce("F|fondre sur le tambour et rebondir")
		_:
			if av.ui.astuce.contains("t'accrocher à l'anneau") or av.ui.astuce.contains("fondre sur le tambour"):
				av.ui.dire_astuce("")
	if i >= noeuds.size():
		var k := en
		var x := t
		av.joueur.arriver()
		effacer()
		av.ui.dire_astuce("")
		finie.emit(k, x)
