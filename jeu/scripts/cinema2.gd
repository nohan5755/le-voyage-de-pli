class_name Cinema2 extends Cinema
## Les cinématiques de Flanelle : la traversée, le col, l'écharpe, les Orgues, l'Insomnie, la berceuse
var _v: Array = []


func preparer(a: Aventure) -> void:
	super(a)
	for k in ["Edredon", "Flanelle"]:
		var v := Visage.new()
		_v.append(v)
		geants[k] = [
			Acteur.new(),
			v,
			(
				(func(): return mo.oeil.global_position + Vector3(3.5, 2.0, 0))
				if k == "Edredon"
				else (func(): return fl.oeil.global_position + Vector3(3.5, 2.0, 0))
			)
		]


func tetes() -> void:
	## quand les îles parlent, leur tête accompagne
	mo.tete.voix = geants.Edredon[1]
	fl.tete.voix = geants.Flanelle[1]


func _exit_tree() -> void:
	for v in _v:
		v.free()


func berge(o: Vector3, pas := Vector3(1, 0, 0)) -> Vector3:
	## en partant du vide, le premier endroit où Pli peut se tenir, un pas en retrait du bord
	for k in 40:
		var q := Fabrique.rayon(j, o + pas * k + Vector3(0, 14, 0), o + pas * k + Vector3(0, -14, 0))
		if q and q.normal.y > 0.75:
			return sol(o + pas * (k + 1.4) + Vector3(0, 12, 0), 0.0)
	return o


func _regard(o: MeshInstance3D, v: Vector2) -> void:
	(o.material_override as ShaderMaterial).set_shader_parameter("regard", v)


func _lampe(p: Vector3, c: String, e: float, r: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = Color(c)
	l.light_energy = e
	l.omni_range = r
	l.omni_attenuation = 0.7
	av.add_child(l)
	l.global_position = p
	_restes.append(l)
	return l


func _feuilles(p: Vector3, b: Vector3, n: int, vie := 4.0) -> void:
	for c in ["ff9a3c", "ffd45a", "e8503a"]:
		var q := pluie(Fabrique.feuille(Vector2(0.30, 0.20)), p, b, n / 3, vie)
		q.material_override = Effets._mat(Color(c), true)
		q.direction = Vector3(-0.4, 0.1, -1)
		q.initial_velocity_min = 5.0
		q.initial_velocity_max = 12.0


# --- 7. La traversée : Édredon répond, Flanelle arrive, les pattes se joignent
func _traversee() -> void:
	var O := mo.oeil.global_position
	var dep := berge(O + Vector3(12.0, 0, 1.5))
	mo.vitesse_jour = 0.0
	var h0 := mo.heure
	if mo.est_nuit() or h0 > 0.55:
		anime(func(x): mo.heure = lerpf(h0, 1.34, x), 1.4)
	j.global_position = dep
	j._cap = -PI / 2
	j.pli.cape.replacer()
	j.pli.cape.vent = Vector3(7, 0, 3)
	av._oeil(0.62)
	pli_joue(["brave", "montre_haut"], "effort")
	plan(
		func(t: float): return [dep + Vector3(2.6 - 0.3 * t, 1.15 + 0.06 * t, 1.5), dep.lerp(O, 0.28) + Vector3(0, 0.9, 0), 58.0]
	)
	await att(0.35)
	var d := dit(0)
	await att(d + 0.25)
	# l'œil s'ouvre, cherche, trouve
	Sons.jouer("seisme", -7, 0.7, 0.0)
	anime(func(k): av._oeil(0.62 + 0.45 * k), 0.9, Tween.TRANS_BACK, Tween.EASE_OUT)
	anime(func(k): _regard(mo.oeil, Vector2(0.9 * sin(k * TAU * 0.75), 0.25 * k)), 1.4)
	plan(
		func(t: float):
			return [O + Vector3(12.0 - 0.7 * t, 0.9 + 0.2 * t, 5.4 - 0.4 * t), O + Vector3(0, 0.2, 0.6), 52.0, 0.03 * t]
	)
	await att(0.5)
	d = dit(1)
	await att(d + 0.2)
	var fe := prop("FeuilleL", dep + Vector3(-0.45, 0.95, 0.35), 0.5)
	Effets.halo(fe, Color("ffb35a"), 1.0, 0.5)
	var vol := rail(
		[dep + Vector3(-0.45, 0.95, 0.35), dep + Vector3(-3, 3.0, 1.5), O + Vector3(6.5, 1.4, -2.5), O + Vector3(4.6, -1.7, -1.9)]
	)
	pli_joue(["montre_objet", "joie_saute"], "joie")
	boucle(
		func(_d, t):
			if is_instance_valid(fe):
				fe.rotation = Vector3(0.5 * sin(t * 3.0), t * 2.4, 0.5 * cos(t * 2.3))
	)
	# vu depuis le vide, le garde-corps du belvédère cacherait Pli : il s'efface le temps de ces plans
	var haies := pres(["Barriere"], dep, 8.0)
	var barrer := func(b: bool): haies.map(func(n): n.visible = b)
	barrer.call(false)
	plan(func(t: float): return [dep + Vector3(-2.3 + 0.2 * t, 0.75, 1.5), dep + Vector3(0, 0.85, 0), 46.0])
	d = dit(2)
	await att(d * 0.7)
	Sons.jouer("lettre", -3)
	anime(func(u): fe.global_position = sur(vol, u), 2.2, Tween.TRANS_SINE)
	await att(d * 0.3)
	barrer.call(true)
	plan(func(t: float): return [O + Vector3(9.4 - 0.4 * t, 0.2, -3.4 + 0.5 * t), O + Vector3(1.0, 0.1, 0.1), 50.0])
	anime(
		func(k):
			av._oeil(lerpf(1.07, 0.92, k))
			_regard(mo.oeil, Vector2(0.15, -0.1).lerp(Vector2(-0.1, 0.35), k)),
		1.8
	)
	await att(0.4)
	d = dit(3)
	await att(d + 0.2)
	plan(
		func(t: float):
			return [O + Vector3(19.0 + 0.3 * t, 4.5 + 0.3 * t, 10.5), O.lerp(dep, 0.42) + Vector3(0, 0.6, 0), 50.0, -0.03]
	)
	apres(
		3.0,
		func():
			fe.visible = false
			plan(func(t: float): return [dep + Vector3(1.7, 1.5, 1.9 - 0.15 * t), O + Vector3(0, 0.4, 0), 40.0])
	)
	anime(func(k): av._oeil(0.92 + 0.10 * sin(k * PI * 2.0)), 3.0)
	d = dit(4)
	await att(d + 0.15)
	pli_joue(["brave", "curieux"], "fier")
	barrer.call(false)
	plan(func(t: float): return [dep + Vector3(-1.7, 0.7, -1.0 + 0.2 * t), dep + Vector3(0, 0.82, 0), 44.0])
	d = dit(5)
	await att(d + 0.1)
	barrer.call(true)
	anime(func(k): av._oeil(lerpf(0.92, 1.25, k)), 0.5, Tween.TRANS_BACK, Tween.EASE_OUT)
	plan(func(t: float): return [O + Vector3(8.0 - 0.9 * t, 0.6, 1.6), O, 54.0, 0.05 * sin(t * 9.0)])
	d = dit(6)
	await att(d * 0.75)
	# l'île accélère
	Sons.jouer("seisme", 1, 0.7, 0.0)
	Sons.musique("musique_course")
	anime(func(k): mo.derive = 40.0 * k, 1.0)
	boucle(
		func(_d, _t2):
			if nom == "traversee" and mo.derive > 1.0:
				cam.secouer(0.25)
	)
	pluie(mo.mailles.Lettre, dep + Vector3(8, 6, 0), Vector3(14, 4, 10), 20, 4.0, 1.2)
	var bo := berge(Vector3(5.5, 0, 52.0), Vector3(0, 0, -1))
	j.global_position = bo
	j._cap = 0.0
	j.pli.cape.replacer()
	j.pli.cape.vent = Vector3(5, 2, -22)
	pli_joue(["vent", "montre"], "peur")
	# Flanelle sort des nuages
	mo.cacher_iles_sud()
	var P := Flanelle.PLACE
	mo._m_nuage.set_shader_parameter("trou", 1.0)
	fl.visible = true
	var loin := P + Vector3(-34, -62, 250)
	fl.position = loin
	fl.patte.visible = true
	fl.patte.position = P + Vector3(0, -52, -14)
	fl.echarpe(0.0)
	fl.paupiere.rotation.z = 1.1
	_feuilles(bo + Vector3(0, 5, 26), Vector3(26, 7, 6), 120)
	Sons.jouer("eveil", 2, 0.8, 0.0)
	anime(
		func(k): fl.position = loin.lerp(P + Vector3(0, -3, 26), k) + Vector3(0, 16.0 * sin(k * PI), 0),
		6.2,
		Tween.TRANS_CUBIC,
		Tween.EASE_OUT
	)
	plan(
		func(t: float):
			return [
				bo + Vector3(1.9 - 0.12 * t, 1.5 + 0.10 * t, -4.6 - 0.25 * t),
				bo + Vector3(-1.5, 1.6 + 0.2 * t, 12.0),
				64.0,
				0.03 * sin(t * 2.0)
			]
	)
	await att(2.5)
	d = dit(7)
	await att(d + 0.5)
	# son œil fatigué s'éclaire
	Sons.musique("musique_automne")
	var F := func(): return fl.oeil.global_position
	anime(func(k): fl.paupiere.rotation.z = 1.1 + 0.55 * k, 1.6)
	_regard(fl.oeil, Vector2(0.0, 0.1))
	_lampe(P + fl.to_local(fl.oeil.global_position) + Vector3(12, 6, 4), "ffe0b0", 2.4, 26.0)
	plan(
		func(t: float):
			var q: Vector3 = F.call()
			return [q + Vector3(11.5 - 0.5 * t, 1.6 - 0.2 * t, -5.0 + 0.6 * t), q + Vector3(0, 0.1, 0.3), 52.0, -0.03]
	)
	await att(0.3)
	d = dit(8)
	await att(d + 0.2)
	# les deux pattes
	var va := func(t: float):
		return [Vector3(31.0 - 1.4 * t, 8.0 - 0.3 * t, 52.0 + 1.5 * t), Vector3(0, -1.0 + 0.25 * t, 66.0), 58.0]
	plan(va)
	anime(
		func(k):
			fl.patte.position = P + Vector3(0, -52.0 * (1.0 - k), -14.0 * (1.0 - k))
			fl.patte.rotation.x = -0.35 * (1.0 - k),
		2.6,
		Tween.TRANS_BACK,
		Tween.EASE_OUT
	)
	anime(func(k): fl.position = P + Vector3(0, -3.0 * (1.0 - k), 26.0 * (1.0 - k)), 3.2, Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
	d = dit(9)
	await att(3.05)
	Sons.jouer("matelas", 3, 0.5)
	Sons.jouer("fanfare", -3, 1.0, 0.0)
	cam.secouer(1.8)
	anime(func(k): mo.derive = 40.0 * (1.0 - k), 1.2)
	for k in 4:
		apres(
			0.13 * k,
			func():
				Effets.anneau(
					Vector3(0, 1.5, 65.0), 8.0 + 5.0 * k, Color(["ffd86a", "ff9a5a", "ffb3d0", "8fe3ff"][k]), 0.9, false
				)
		)
	for k in 6:
		Effets.gerbe(
			Vector3(randf_range(-5, 5), 2.0, 65.0),
			16,
			Color(["ff9a3c", "ffd3e0", "ffd45a"][k % 3]),
			2.0,
			9.0,
			Vector3.UP,
			60,
			2.0,
			2.4,
			"petale"
		)
	await att(1.3)
	pli_joue(["joie_saute", "salue"], "joie")
	j.pli.cape.vent = Vector3(3, 0, -4)
	# on s'envole au-dessus des deux îles ; les deux têtes se tournent ensemble vers le large
	fl.tete.process_mode = Node.PROCESS_MODE_PAUSABLE
	mo.tete.pose = 1.0
	fl.tete.pose = 1.0
	plan(
		func(t: float):
			var k := smoothstep(0.0, 8.0, t)
			return [
				Vector3(6.0 + 74.0 * k, 5.0 + 58.0 * k, 34.0 + 22.0 * k),
				Vector3(0, 0, 62.0).lerp(Vector3(-6, 0, 92.0), k),
				lerpf(56.0, 62.0, k)
			]
	)
	await att(0.8)
	d = dit(10, false)
	await att(d + 1.2)
	ui.voiler(1.0)
	await att(0.45)
	mo.ranger_iles()
	fl.position = P
	fl.patte.position = P
	fl.patte.rotation = Vector3.ZERO
	fl.tete.process_mode = Node.PROCESS_MODE_INHERIT
	av._oeil(1.0)
	j.global_position = av.pt("Pli") + Vector3(0, 0.1, 0)
	j._cap = 0.0
	j.pli.cape.vent = Vector3.ZERO
	j.pli.cape.replacer()
	cam.lacet = PI
	mo.heure = 0.34
	mo.vitesse_jour = 1.0
	ui.voiler(0.0)


# --- 8. Les moulinets tournent, le mur de vent retombe
func _col() -> void:
	var G := scene("Girolle")
	Sons.jouer("bourrasque", 0, 0.8)
	var dep := j.global_position
	var h := j._cap
	for i in 3:
		var M := fl.pt("Moulinet", i) + Vector3(0, 6.4, 0)
		var a := fl.cap("Moulinet", i)
		var f := Vector3(cos(a), 0, -sin(a))
		fl.elan[i] = 9.0 + 3.0 * i
		Effets.gerbe(M + f, 14, Color("ffb04a"), 1.0, 8.0, f, 40, 0.3, 1.4, "petale")
		Sons.jouer("voile", -2, 0.8 + 0.2 * i)
		plan(
			func(t: float):
				return [
					M + f * (7.0 - t) + f.cross(Vector3.UP) * (2.6 - 0.6 * i) + Vector3(0, -2.0 + 0.8 * t, 0),
					M + Vector3(0, 0.3 * t, 0),
					58.0,
					0.10 - 0.08 * i + 0.05 * t
				]
		)
		await att(0.95)
	joue(G, ["joie_saute", "ouvre"], "joie")
	var fr := Vector3(sin(G._cap), 0, cos(G._cap))
	G.regarde = G.global_position + fr * 5.0
	plan(
		func(t: float):
			return [
				G.global_position + fr * (2.7 - 0.2 * t) + fr.cross(Vector3.UP) * 0.8 + Vector3(0, 0.95, 0),
				G.tete() - Vector3(0, 0.2, 0),
				46.0
			]
	)
	var d := dit(0)
	await att(d + 0.15)
	ui.bulles.fermer()
	# le mur s'effiloche et part en tourbillon de feuilles
	var W := fl.mur.global_position
	var y0 := fl.mur.position.y
	Sons.jouer("souffle", 2, 0.5)
	plan(
		func(t: float):
			return [
				W + Vector3(-5.5 + 0.8 * t, 1.9 + 0.5 * t, -14.0 + 1.6 * t),
				W + Vector3(0, 3.4 + 0.3 * t, 0),
				60.0,
				0.05 * sin(t * 3.0)
			]
	)
	await att(0.7)
	anime(
		func(k):
			fl.mur.scale = Vector3(1.0 + 0.6 * k, maxf(1.0 - k, 0.02), 1.0)
			fl.mur.position.y = y0 + 3.0 * k,
		1.5,
		Tween.TRANS_QUAD,
		Tween.EASE_IN
	)
	for k in 6:
		apres(
			0.24 * k,
			func():
				Effets.gerbe(
					W + Vector3(randf_range(-4, 4), randf_range(1, 6), 0),
					18,
					Color(["ff9a3c", "ffd45a", "e8503a"][k % 3]),
					1.4,
					7.0,
					Vector3.UP,
					120,
					-0.5,
					2.0,
					"petale"
				)
				cam.secouer(0.4)
		)
	await att(1.6)
	fl.vent_leve = false
	fl.mur.visible = false
	fl.mur.scale = Vector3.ONE
	fl.mur.position.y = y0
	Sons.jouer("enigme", -1, 1.0, 0.0)
	# le chemin est libre : on franchit la crête d'un trait, jusqu'aux Orgues
	var c := rail(
		[
			W + Vector3(0, 4.0, -13),
			W + Vector3(0.5, 4.2, -2),
			W + Vector3(0.5, 6.0, 7),
			W + Vector3(2, 12.0, 17),
			fl.pt("Orgues") + Vector3(9, 13.0, -28)
		]
	)
	plan(
		func(t: float):
			var x := smoothstep(0.0, 1.0, t / 3.6)
			return [
				sur(c, x),
				(W + Vector3(0, 4.4, 14)).lerp(fl.pt("Orgues") + Vector3(0, 9, 0), smoothstep(0.15, 0.85, x)),
				62.0,
				0.06 * sin(x * PI)
			]
	)
	await att(0.8)
	d = dit(1)
	await att(3.1)
	j.global_position = dep
	j._cap = h


# --- 9. Pli déroule l'écharpe autour du cou de l'île
func _echarpe() -> void:
	var T := scene("Tricotin")
	var dep := j.global_position
	var h := j._cap
	var F := fl.position
	var C := fl.cou()
	fl.echarpe(0.0)
	joue(T, ["compte", "ouvre"], "fier")
	var ru := MeshInstance3D.new()
	ru.material_override = fl.ruban_libre()
	ru.extra_cull_margin = 200.0
	ru.top_level = true
	av.add_child(ru)
	_restes.append(ru)
	var tr: Array = []
	var fin := [false]
	ru.global_transform = Transform3D.IDENTITY
	boucle(
		func(_d, _t2):
			if nom != "echarpe" or fin[0]:
				return
			if tr.is_empty() or (tr.back() as Vector3).distance_to(j.global_position + Vector3(0, 0.6, 0)) > 0.55:
				tr.append(j.global_position + Vector3(0, 0.6, 0) - Vector3(sin(j._cap), 0, cos(j._cap)) * 0.4)
			if tr.size() > 90:
				tr = tr.slice(tr.size() - 90)
			if tr.size() > 3:
				var P := []
				for i in tr.size():
					var x: float = float(tr.size() - i)
					P.append(
						[
							(
								tr[i]
								+ Vector3(
									0,
									0.35 * sin(_t * 5.0 - x * 0.45) * minf(x * 0.08, 1.0),
									0.25 * sin(_t * 3.7 - x * 0.3) * minf(x * 0.08, 1.0)
								)
							),
							Vector3.UP
						]
					)
				ru.mesh = Flanelle.ruban(P, 0.5, 0.5)
	)
	# il part en courant de la bergerie…
	var A := fl.pt("PNJ_Tricotin")
	var co := rail([A + Vector3(0.5, 0, 1.8), A + Vector3(2.5, 0, 5), A + Vector3(4.5, 0, 9), A + Vector3(5.5, 0, 13)])
	pli_joue([], "effort", false)
	suit_pli(co, 2.7, "course")
	plan(
		func(t: float):
			return [
				j.global_position + Vector3(2.6 - 0.4 * t, 0.9 + 0.35 * t, 2.9), j.global_position + Vector3(-0.3, 0.7, 0), 58.0
			]
	)
	await att(0.3)
	var d := dit(0)
	await att(2.3)
	Sons.jouer("voile", 0)
	# … s'envole au-dessus du bourg…
	var v1 := rail(
		[
			F + Vector3(18, 7, -24),
			F + Vector3(4, 12, -34),
			F + Vector3(-22, 15, -30),
			F + Vector3(-48, 15, -18),
			F + Vector3(-66, 10, 2)
		]
	)
	j.pli.cape.forme = "voile"
	tr.clear()
	anime(
		func(u):
			var p := sur(v1, u)
			var q := sur(v1, u + 0.02) - sur(v1, u - 0.02)
			j.global_position = p
			j._cap = atan2(q.x, q.z),
		4.2,
		Tween.TRANS_LINEAR
	)
	j.pli.jouer("plane", 0.1)
	j.pli.cape.vent = Vector3(6, 3, 0)
	var suivi := [F + Vector3(23, 9.0, -21)]
	plan(
		func(_x):
			var p := j.global_position
			var e: Vector3 = p + (suivi[0] - p).limit_length(7.0)
			suivi[0] = suivi[0].lerp(e + Vector3(0.6, 0.9, 1.6), 0.12)
			return [suivi[0], p + Vector3(0, 0.3, 0), 62.0, 0.10 * sin(_t * 1.2)]
	)
	await att(4.1)
	# … et tourne autour du cou
	fin[0] = true
	ru.visible = false
	var K := C.size() - 1
	var x0: Vector3 = C[0][0]
	Sons.jouer("ressource", 0)
	anime(
		func(u):
			fl.echarpe(clampf(u, 0.02, 0.97))
			var i := int(K * 2.2 * u + 8) % K
			var c: Array = C[i]
			var q: Vector3 = C[(i + 1) % K][0] - c[0]
			j.global_position = F + c[0] + c[1] * 1.5 + Vector3(lerpf(-1.5, 1.7, u), -0.5, 0)
			j._cap = atan2(q.x, q.z),
		3.0,
		Tween.TRANS_LINEAR
	)
	for k in 6:
		apres(0.5 * k, func(): Sons.jouer("coup", -6, 0.9 + 0.08 * k))
	plan(
		func(t: float):
			var a := 0.5 + 0.35 * t
			return [
				F + Vector3(x0.x + 15.0 * cos(a) + 2.0, 7.0 + t, x0.z - 6.0 - 17.0 * sin(a)), F + Vector3(x0.x, 0.5, x0.z), 58.0
			]
	)
	await att(3.05)
	fl.echarpe(1.0)
	Sons.jouer("matelas", -1, 0.7)
	cam.secouer(0.6)
	for k in 3:
		Effets.gerbe(
			F + x0 + Vector3(0, 6, 0), 14, Color(["c08af0", "f0608a", "ffc55a"][k]), 1.4, 6.0, Vector3.UP, 120, 1.0, 1.6, "petale"
		)
	# elle ferme les yeux, une seconde, de bien-être
	var O := fl.oeil.global_position
	j.global_position = berge(O + Vector3(11.5, 0, -3.0))
	j._cap = -PI / 2
	j.pli.cape.forme = "libre"
	j.pli.cape.vent = Vector3.ZERO
	j.pli.cape.replacer()
	pli_joue(["joie_saute", "salue"], "joie")
	anime(func(k): fl.paupiere.rotation.z = lerpf(1.62, 0.55, k), 1.6)
	plan(func(t: float): return [O + Vector3(15.0 - 0.8 * t, 2.8, -7.5 + 0.5 * t), O + Vector3(1.5, -0.3, 0.8), 54.0])
	await att(0.3)
	d = dit(1)
	await att(d + 0.5)
	anime(func(k): fl.paupiere.rotation.z = lerpf(0.55, 1.62, k), 0.7)
	await att(0.5)
	j.global_position = dep
	j._cap = h
	j.pli.cape.replacer()


# --- 10. Do dièse : les portes des Orgues s'ouvrent
func _orgues() -> void:
	var S := scene("Seraphin")
	var P := fl.pt("PorteO")
	var O := fl.pt("Orgues")
	joue(S, ["montre_haut", "ouvre"], "fier")
	S.regarde = S.global_position + Vector3(-1.0, 0, 5)
	var s := S.global_position
	var u := (j.global_position - s) * Vector3(1, 0, 1)
	u = u.normalized()
	plan(func(t: float): return [s + Vector3(-0.5, 0.85, 2.7 - 0.2 * t), S.tete() - Vector3(0, 0.15, 0), 46.0, 0.02 * t])
	var d := dit(0)
	await att(d * 0.8)
	Sons.jouer("orgue", 2, 1.0, 0.0)
	# les tuyaux s'illuminent de bas en haut et crachent leur poussière
	plan(
		func(t: float):
			return [P + Vector3(-3.5 + 0.8 * t, 1.4 + 2.2 * t, -9.0 - 0.9 * t), O + Vector3(0, 4.0 + 4.0 * t, 0), 62.0, -0.04]
	)
	boucle(
		func(_d, _t2):
			if nom == "orgues" and _t < 7.0:
				cam.secouer(0.3)
	)
	for k in 9:
		apres(
			0.16 * k,
			func():
				var p := O + Vector3(randf_range(-7, 7), 6.0 + 1.3 * k, randf_range(-5, 0))
				Effets.gerbe(p, 16, Color("fff3d8"), 1.6, 6.0, Vector3.UP, 25, -0.6, 1.6)
				Effets.anneau(p, 3.5, Color("ffd86a"), 0.6)
				Sons.jouer("orgue", -9, [1.0, 1.122, 1.26, 1.335, 1.5, 1.68, 1.89, 2.0, 2.24][k], 0.0)
		)
	await att(1.7)
	var L := _lampe(P + Vector3(0, 2.4, 1.5), "b070ff", 0.0, 12.0)
	anime(func(k): L.light_energy = 5.0 * k, 1.8)
	Sons.jouer("pierre", 0, 0.8)
	anime(func(k): fl.poser_battants(k), 2.0, Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
	var dep := sol(P + Vector3(0.9, 1, -4.2))
	j.global_position = dep
	j._cap = 0.0
	j.pli.cape.replacer()
	j.pli.cape.vent = Vector3(0, 0, -7)
	pli_joue(["vent", "penche"], "peur")
	plan(func(t: float): return [P + Vector3(0.0, 2.3 - 0.2 * t, -12.5 + 1.7 * t), P + Vector3(0, 1.9, 2.0), 56.0])
	await att(2.0)
	Sons.jouer("hulule", -6, 0.6, 0.0)
	plan(func(t: float): return [P + Vector3(-0.5, 1.3, -0.9 - 0.15 * t), dep + Vector3(0, 0.8, 0), 52.0, 0.04 * sin(t * 4.0)])
	await att(0.3)
	d = dit(1)
	await att(d + 0.5)
	j.pli.cape.vent = Vector3.ZERO


# --- 11. L'Insomnie ouvre ses ailes
func _insomnie() -> void:
	var T: Orgues = av.orgues
	var B: Insomnie = T.boss
	var C := T.g(T.plan.arene)
	var dep := C + Vector3(0, 0.1, 11.5)
	j.global_position = dep + Vector3(0, 0, 2.5)
	j._cap = PI
	B.visible = false
	var S: DirectionalLight3D = mo.soleil
	var e0 := S.light_energy
	var a0 := mo.env.ambient_light_energy
	Sons.musique("musique_nuit")
	anime(
		func(k):
			S.light_energy = lerpf(e0, 0.10, k)
			mo.env.ambient_light_energy = lerpf(a0, 0.22, k),
		1.2
	)
	suit_pli(rail([dep + Vector3(0, 0, 2.5), dep]), 1.6, "marche", false)
	plan(func(t: float): return [dep + Vector3(2.2 - 0.3 * t, 1.3, 3.6 - 0.3 * t), dep + Vector3(-0.3, 1.3, -5.0), 58.0])
	await att(1.2)
	j.pli.jouer("repos", 0.2)
	pli_joue(["curieux"], "normal")
	var d := dit(0)
	await att(d + 0.1)
	# deux yeux s'allument, puis le tic-tac
	B.visible = true
	B.process_mode = Node.PROCESS_MODE_INHERIT
	B.global_position = C + Vector3(0, 0, -4)
	B._cap = 0.0
	B._e = "dort"
	B.visage.humeur = "dort"
	var L := _lampe(C + Vector3(0, 3.2, 0.5), "ffb52e", 0.0, 9.0)
	for k in 4:
		apres(0.42 * k, func(): Sons.jouer("tic", 2, 0.7, 0.0))
	plan(func(t: float): return [C + Vector3(0.9, 1.2 + 0.2 * t, 5.4 - 0.5 * t), C + Vector3(0, 2.9, -4), 50.0, 0.05 * t])
	await att(1.7)
	B.visage.humeur = "effort"
	anime(func(k): L.light_energy = 4.0 * k, 0.3)
	Sons.jouer("cristal", 2, 0.5, 0.0)
	cam.secouer(0.6)
	await att(0.75)
	# les ailes s'ouvrent, la lumière revient d'un coup
	B._e = "scene"
	anime(
		func(k):
			B._aile = k
			B._incl = -0.2 * k,
		0.8,
		Tween.TRANS_BACK,
		Tween.EASE_OUT
	)
	boucle(
		func(dd, _t2):
			if nom == "insomnie" and B._e == "scene":
				B._aile = lerpf(B._aile, 1.0, dd * 3.0)
				B._bouche = 1.0
	)
	Sons.jouer("hulule", 3, 0.8, 0.0)
	Sons.musique("musique_insomnie")
	anime(
		func(k):
			S.light_energy = lerpf(0.10, e0, k)
			mo.env.ambient_light_energy = lerpf(0.22, a0, k),
		0.5
	)
	for k in 5:
		apres(
			0.16 * k,
			func():
				Effets.anneau(C + Vector3(0, 2.6, -2.5), 5.0 + 2.4 * k, Color("ffb35a"), 0.6, false)
				cam.secouer(1.2)
		)
	Effets.gerbe(C + Vector3(0, 3, -4), 60, Color("8f6fc0"), 1.8, 10.0, Vector3.UP, 180, 1.0, 2.0, "plume")
	plan(
		func(t: float): return [C + Vector3(-3.0 + 0.7 * t, 0.7, 8.6 - 0.5 * t), C + Vector3(0, 2.9, -4), 66.0, -0.05 + 0.03 * t]
	)
	await att(1.7)
	j.pli.cape.vent = Vector3(0, 0, 24)
	pli_joue(["vent"], "peur")
	anime(func(x): j.global_position = dep + Vector3(0, 0, 1.2 * x), 1.0, Tween.TRANS_QUAD, Tween.EASE_OUT)
	plan(
		func(t: float): return [dep + Vector3(1.3, 0.8, -1.6 + 0.15 * t), dep + Vector3(0, 0.75, 1.0), 48.0, 0.04 * sin(t * 6.0)]
	)
	await att(0.35)
	d = dit(1)
	await att(d + 0.15)
	j.pli.cape.vent = Vector3(0, 0, 5)
	pli_joue(["non", "brave"], "effort")
	plan(
		func(t: float):
			return [j.global_position + Vector3(-0.8, 0.45, -1.7 + 0.12 * t), j.global_position + Vector3(0, 0.78, 0), 42.0]
	)
	d = dit(2)
	await att(d + 0.3)
	S.light_energy = e0
	mo.env.ambient_light_energy = a0
	B.visible = true
	B.visage.humeur = "normal"
	B.visage._h = 0.0
	j.global_position = dep
	j.pli.cape.vent = Vector3.ZERO
	cam.lacet = 0.0


# --- 12. La berceuse à deux voix
func _berceuse() -> void:
	var O := fl.oeil.global_position
	var E := mo.oeil.global_position
	var dep: Vector3 = av.ch2.promontoire()
	var h0 := mo.heure
	j.global_position = dep
	j._cap = -PI / 2
	j.pli.cape.replacer()
	anime(func(x): mo.heure = lerpf(h0, 0.80 if h0 < 0.8 else 0.9, x), 2.2)
	_regard(fl.oeil, Vector2(0.1, 0.0))
	var no := prop("NoteLa", dep + Vector3(-0.5, 1.0, 0), 0.7)
	Effets.halo(no, Color("ffd86a"), 1.6, 0.8)
	boucle(
		func(_d, t):
			if is_instance_valid(no):
				no.rotation.y = 0.6 * sin(t * 2.0)
	)
	pli_joue(["montre_objet", "montre_haut"], "fier")
	plan(func(t: float): return [dep + Vector3(1.9 - 0.2 * t, 1.1, 2.1), dep.lerp(O, 0.35) + Vector3(0, 1.0, 0), 56.0])
	await att(0.4)
	var d := dit(0)
	await att(d + 0.1)
	# la note s'envole vers les Orgues, qui s'éveillent
	var Q := fl.pt("Orgues") + Vector3(0, 15, 0)
	var vol := rail([dep + Vector3(-0.5, 1.0, 0), dep + Vector3(3, 6, 8), O + Vector3(40, 24, 24), Q])
	Sons.jouer("etoile", -2)
	anime(
		func(u):
			no.global_position = sur(vol, u)
			no.scale = Vector3.ONE * (0.7 + 1.6 * u)
			if u < 1.0 and randf() < 0.5:
				Effets.gerbe(no.global_position, 2, Color("ffd86a"), 0.6, 1.0, Vector3.DOWN, 60, 1.0, 0.9, "petale"),
		2.6,
		Tween.TRANS_SINE
	)
	var su := [dep + Vector3(4, 2, 1)]
	plan(
		func(_x):
			var p := no.global_position
			var e: Vector3 = p + (su[0] - p).limit_length(8.0)
			su[0] = su[0].lerp(e, 0.10)
			return [su[0], p, 60.0]
	)
	await att(2.6)
	no.visible = false
	Sons.jouer("orgue", 2, 1.0, 0.0)
	Sons.musique("musique_berceuse")
	var S := scene("Seraphin")
	joue(S, ["ouvre", "montre_haut", "ouvre"], "joie")
	var LO := _lampe(Q + Vector3(0, -4, -8), "ffc56a", 0.0, 34.0)
	anime(func(k): LO.light_energy = 5.0 * k, 1.2)
	for k in 8:
		apres(
			0.3 * k,
			func():
				Effets.anneau(Q + Vector3(randf_range(-6, 6), randf_range(-7, 1), 0), 3.0, Color("ffe08a"), 0.8)
				Effets.gerbe(
					Q + Vector3(randf_range(-6, 6), 0, 0), 6, Color("ffd86a"), 1.2, 3.0, Vector3.UP, 40, -0.4, 2.2, "petale"
				)
		)
	plan(
		func(t: float):
			return [Q + Vector3(11.0 - 1.2 * t, -9.5 + 0.7 * t, -27.0 + 1.2 * t), Q + Vector3(0, -5.0 + 0.8 * t, 0), 56.0]
	)
	await att(2.4)
	# Édredon fredonne à son tour
	av._oeil(0.98)
	_lampe(E + Vector3(11, 5, 4), "bcd4ff", 2.6, 26.0)
	plan(func(t: float): return [E + Vector3(12.0 - 0.6 * t, 1.6, 5.0 - 0.4 * t), E + Vector3(0, 0.1, 0.4), 52.0])
	anime(func(k): av._oeil(0.98 + 0.10 * sin(k * TAU)), 3.4)
	await att(0.3)
	d = dit(1)
	await att(d + 0.2)
	_lampe(O + Vector3(11, 5, 4), "ffd9b0", 2.6, 26.0)
	plan(func(t: float): return [O + Vector3(11.0 - 0.6 * t, 1.0, -4.4 + 0.5 * t), O + Vector3(0, 0.1, 0.3), 50.0, 0.02 * t])
	anime(func(k): fl.paupiere.rotation.z = lerpf(1.62, 1.34, k), 2.6)
	d = dit(2)
	await att(d + 0.1)
	pli_joue(["non", "salue"], "joie")
	var fp := vue_libre(dep, Vector3(-0.88, 0, 0.47), 2.1, 0.75, [dep + Vector3(0, 0.95, 0), dep + Vector3(0, 0.4, 0)])
	plan(func(t: float): return [dep + fp * (2.15 - 0.04 * t) + Vector3(0, 0.75, 0), dep + Vector3(0, 0.84, 0), 44.0])
	d = dit(3)
	await att(d + 0.1)
	# les deux pattes se serrent un peu plus
	mo.heure = 0.88
	plan(func(t: float): return [Vector3(27.0 - 1.2 * t, 5.0, 58.0 + 0.7 * t), Vector3(0, -1.0, 66.0), 54.0])
	d = dit(4, true)
	ui.bulles.fermer()
	await att(0.6)
	Effets.anneau(Vector3(0, 1.5, 65.0), 7.0, Color("ffe08a"), 1.0, false)
	await att(d - 0.3)
	# tout le monde s'endort, l'un après l'autre
	for q in [
		["Girolle", ["vacille", "dort"], 1.0],
		["Tricotin", ["compte", "dort"], 1.15],
		["Marron", ["ecoute", "dort"], 1.0],
		["Ficelle", ["dort"], 0.95]
	]:
		var p := scene(q[0])
		joue(p, q[1], "dort")
		var fr := vue_libre(p.global_position, Vector3(sin(p._cap), 0, cos(p._cap)), 2.7, 1.35, [p.tete()])
		p.regarde = p.global_position + fr * 5.0
		plan(
			func(t: float):
				return [
					p.global_position + fr * (2.7 - 0.25 * t) * float(q[2]) + Vector3(0, 1.45, 0),
					p.tete() - Vector3(0, 0.2, 0),
					46.0,
					0.02 * t
				]
		)
		await att(1.35)
	# et Flanelle
	plan(func(t: float): return [O + Vector3(10.0 + 0.9 * t, 0.8 + 0.25 * t, 2.4 + 0.5 * t), O + Vector3(0, 0.1, 0.1), 52.0])
	d = dit(5)
	anime(func(k): fl.paupiere.rotation.z = lerpf(1.34, 0.95, k) + 0.12 * sin(k * PI * 3.0) * (1.0 - k), d * 0.7)
	await att(d * 0.75)
	anime(func(k): fl.paupiere.rotation.z = 0.95 * (1.0 - k), 1.7)
	fl.calme = 1.0
	await att(1.9)
	ui.bulles.fermer()
	anime(func(k): av._oeil(0.98 - 0.55 * k), 1.6)
	# la nuit sur les deux îles, puis le matin
	plan(
		func(t: float):
			var k := smoothstep(0.0, 13.0, t)
			return [
				Vector3(-46.0 + 92.0 * k, 16.0 + 44.0 * k, 196.0 - 70.0 * k),
				Vector3(-30, 2, 120).lerp(Vector3(0, 0, 70), k),
				60.0
			]
	)
	await att(0.9)
	d = dit(6, false)
	await att(d + 0.7)
	anime(func(x): mo.heure = lerpf(0.88, 1.15, x), 3.4)
	d = dit(7, false)
	await att(maxf(d + 1.4, 3.6))
	ui.voiler(1.0)
	await att(0.45)
	fl.paupiere.rotation.z = 0.0
	av._oeil(1.0)
	j.global_position = dep
	j._cap = PI / 2
	j.pli.cape.replacer()
	cam.lacet = -PI / 2
	ui.voiler(0.0)
