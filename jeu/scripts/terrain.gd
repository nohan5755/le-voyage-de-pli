class_name Terrain extends Node3D
## Ce que les deux îles ont en commun : poser une pièce, semer l'herbe et les arbres, faire couler l'eau
# chaque pièce posée, par nom
var plan: Dictionary
var mat_decor: ShaderMaterial
var bruit: Texture2D
var mailles := {}
var poses := {}
# où brûlent les lanternes de chaque pièce (les repères « Nom_feu0 » des modèles), et les lumières posées
var feux := {}
var _lampes: Array[OmniLight3D] = []
var _soir := 0.0


func _mat(s: String, p := {}) -> ShaderMaterial:
	var m := Fabrique.nuance(s, p)
	m.set_shader_parameter("bruit", bruit)
	return m


static var _cartes := {}


func _mat_sol(carte := "") -> ShaderMaterial:
	## le sol lit sa carte (chemins, sable, pavés), tirée du même calcul que le terrain par sols.py
	var m := _mat("sol", {"bascule": 0.12, "lisere": 0.0})
	if carte == "":
		return m
	var f: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://modeles/sols.json"))[carte]
	if not carte in _cartes:
		var i := Image.create_from_data(
			int(f.l), int(f.h), false, Image.FORMAT_RGBA8, FileAccess.get_file_as_bytes("res://modeles/%s.bin" % carte)
		)
		i.generate_mipmaps()
		_cartes[carte] = ImageTexture.create_from_image(i)
	m.set_shader_parameter("sols", _cartes[carte])
	m.set_shader_parameter("cadre", Vector4(f.x, f.z, f.dx, f.dz))
	return m


## maille : une variante du même objet (chaque panneau a ses mots), rangée avec les autres sous le nom n
func piece(n: String, pos: Vector3, cap := 0.0, e := 1.0, col := "", maille := "") -> MeshInstance3D:
	var m := MeshInstance3D.new()
	maille = n if maille == "" else maille
	m.mesh = mailles[maille]
	m.add_to_group("decor")
	m.lod_bias = 2.5  # les petits détails (cordes, tiges, ferrures) tiennent plus loin
	m.material_override = mat_decor
	m.position = pos
	m.rotation.y = deg_to_rad(cap)
	m.scale = Vector3.ONE * e
	add_child(m)
	poses.get_or_add(n, []).append(m)
	for f: Vector3 in feux.get(maille, []):
		var l := OmniLight3D.new()
		l.position = f
		l.light_color = Color("ffb964")
		l.omni_range = 7.5
		l.omni_attenuation = 1.3
		l.light_specular = 0.0
		l.shadow_enabled = false
		l.distance_fade_enabled = true
		l.distance_fade_begin = 45.0
		l.distance_fade_length = 20.0
		l.visible = false
		m.add_child(l)
		_lampes.append(l)
	if col != "":
		Fabrique.corps(m, dure(maille, col == "convexe"), 1)
	return m


func allumer(soir: float) -> void:
	## les lanternes s'allument une à une à la tombée du jour
	if is_equal_approx(soir, _soir):
		return
	_soir = soir
	for i in _lampes.size():
		var l := _lampes[i]
		var f := clampf(soir * 1.6 - 0.6 * fposmod(i * 0.618, 1.0), 0.0, 1.0)
		l.visible = f > 0.01
		l.light_energy = 1.5 * f


var _dures := {}


func dure(n: String, convexe := false) -> Shape3D:
	## la forme que touchent les personnages : celle de « Nom_dur » s'il y en a une, partagée entre tous les exemplaires
	if not _dures.has(n):
		var q: Mesh = mailles.get(n + "_dur", mailles[n])
		_dures[n] = q.create_convex_shape() if convexe else q.create_trimesh_shape()
	return _dures[n]


func _touffe(brins := 7, larg := 1.0) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var g := RandomNumberGenerator.new()
	g.seed = 4
	var n := 0
	for i in brins:
		var a := g.randf() * TAU
		var o := Vector3(cos(a + 2.0), 0, sin(a + 2.0)) * g.randf_range(0.0, 0.17)
		var h := g.randf_range(0.20, 0.36)
		var w := g.randf_range(0.020, 0.032) * larg
		var c := Vector3(cos(a), 0, sin(a))
		var p := Vector3(-c.z, 0, c.x) * g.randf_range(0.04, 0.15)
		for j in 3:
			var t := j / 3.0
			for s: float in [-1.0, 1.0]:
				st.set_uv(Vector2(s, t))
				st.set_normal(Vector3.UP)
				st.add_vertex(o + c * s * w * (1.0 - t * 0.45) + p * t * t + Vector3.UP * h * t)
		st.set_uv(Vector2(0, 1))
		st.set_normal(Vector3.UP)
		st.add_vertex(o + p + Vector3.UP * h)
		for q in [0, 1, 2, 1, 3, 2, 2, 3, 4, 3, 5, 4, 4, 5, 6]:
			st.add_index(n + q)
		n += 7
	return st.commit()


func _semer(mesh: Mesh, mat: Material, pts: Array, ombre := false, portee := 0.0, debut := 0.0, cote := 12.0, herbe := false) -> void:
	## pts : [Transform3D] ; découpe en carreaux pour que la carte graphique ignore ce qui est hors champ
	var cases := {}
	for t: Transform3D in pts:
		var k := Vector2i(floori(t.origin.x / cote), floori(t.origin.z / cote))
		cases.get_or_add(k, []).append(t)
	for k in cases:
		var l: Array = cases[k]
		var c := Vector3.ZERO
		for t in l:
			c += t.origin
		c /= l.size()
		if herbe:  # mélangés, pour pouvoir n'en montrer qu'une partie sans trou ; voir Allure
			var g := RandomNumberGenerator.new()
			g.seed = hash(k)
			for i in range(l.size() - 1, 0, -1):
				var j := g.randi_range(0, i)
				var t: Transform3D = l[i]
				l[i] = l[j]
				l[j] = t
		var n := Fabrique.semis(self, mesh, mat, l, c)
		if herbe:
			n.add_to_group("herbe")
			n.set_meta("portee", portee)
			n.set_meta("debut", debut)
		n.extra_cull_margin = 1.0
		if ombre:
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if portee > 0.0:
			n.visibility_range_end = portee
			n.visibility_range_begin = debut


func _herbe(fichier: String, cols: Array, fleurs: Array = plan.Fleurs) -> void:
	var f := FileAccess.get_file_as_bytes(fichier).to_float32_array()
	var pts := []
	var g := RandomNumberGenerator.new()
	g.seed = 1
	for i in f.size() / 4:
		pts.append(
			Transform3D(
				Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3(1.15, f[i * 4 + 3], 1.15)),
				Vector3(f[i * 4], f[i * 4 + 1] - 0.03, f[i * 4 + 2])
			)
		)
	var mh := _mat("herbe")
	_semer(_touffe(), mh, pts, false, 36.0, 0.0, 12.0, true)
	_semer(_touffe(3, 2.1), mh, pts, false, 92.0, 36.0, 12.0, true)
	# fleurs : cinq pétales sur une tige, trois couleurs
	for c in 3:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var col: Color = cols[c]
		for i in 5:
			var a := i * TAU / 5.0
			var u := Vector3(cos(a), 0.25, sin(a))
			var w := Vector3(-sin(a), 0, cos(a))
			var o := Vector3(0, 0.30, 0)
			for q in [o, o + u * 0.07 - w * 0.045, o + u * 0.12, o, o + u * 0.12, o + u * 0.07 + w * 0.045]:
				st.set_color(col)
				st.set_normal(Vector3.UP)
				st.add_vertex(q)
		for q in [Vector3(-0.03, 0.315, -0.02), Vector3(0.0, 0.33, 0.035), Vector3(0.03, 0.315, -0.02)]:
			st.set_color(Color("f29a2e"))
			st.set_normal(Vector3.UP)
			st.add_vertex(q)
		for q in [Vector3(-0.01, 0, 0), Vector3(0, 0.3, 0), Vector3(0.01, 0, 0)]:
			st.set_color(Color("3f9a3c"))
			st.set_normal(Vector3.UP)
			st.add_vertex(q)
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = 1.0
		m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
		var l := []
		for i in fleurs.size():
			if i % 3 != c:
				continue
			for k in 5:
				var v: Array = fleurs[i]
				var a := g.randf() * TAU
				var r := g.randf_range(0.0, 0.7)
				l.append(
					Transform3D(
						Basis(Vector3.UP, a).scaled(Vector3.ONE * g.randf_range(0.8, 1.35)),
						Vector3(v[0] + cos(a) * r, v[1], v[2] + sin(a) * r)
					)
				)
		_semer(st.commit(), m, l, false, 60.0)


func feuillage(boules: Array, g: RandomNumberGenerator, dens := 34.0, taille := 1.0) -> ArrayMesh:
	var P := PackedVector3Array()
	var N := PackedVector3Array()
	var U := PackedVector2Array()
	var U2 := PackedVector2Array()
	var C := PackedColorArray()
	var I := PackedInt32Array()
	var lo := 1e9
	var hi := -1e9
	for b in boules:
		lo = minf(lo, b[0].y - b[1])
		hi = maxf(hi, b[0].y + b[1])
	for b in boules:
		var n := int(dens * b[1] * b[1]) + int(14 / taille)
		for i in n:
			var y := 1.0 - 2.0 * (i + 0.5) / n
			var a := i * 2.39996
			var r := sqrt(1.0 - y * y)
			var d := Vector3(cos(a) * r, y, sin(a) * r)
			var p: Vector3 = b[0] + d * b[1] * g.randf_range(0.80, 0.98)
			var ok := true
			for q in boules:
				if q != b and p.distance_to(q[0]) < q[1] * 0.72:
					ok = false
					break
			if not ok:
				continue
			var k := P.size()
			var e: float = taille * g.randf_range(0.42, 0.62) * (0.6 + 0.35 * b[1])
			var ro := g.randf() * TAU
			var h := clampf((p.y - lo) / (hi - lo) + g.randf_range(-0.12, 0.12) + d.y * 0.18, 0, 1)
			for u in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
				P.append(p)
				N.append((d + Vector3(0, 0.15, 0)).normalized())
				U.append(u)
				U2.append(Vector2(e, ro))
				C.append(Color(h, 0, 0))
			I.append_array([k, k + 1, k + 2, k, k + 2, k + 3])
	var t := []
	t.resize(Mesh.ARRAY_MAX)
	t[Mesh.ARRAY_VERTEX] = P
	t[Mesh.ARRAY_NORMAL] = N
	t[Mesh.ARRAY_TEX_UV] = U
	t[Mesh.ARRAY_TEX_UV2] = U2
	t[Mesh.ARRAY_COLOR] = C
	t[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, t)
	return m


func _bois(st: SurfaceTool, k: int, P: Array, R: Array, n: int, col: Color, ecorce := 0.0, mousse := 0.0, ph := 0.0) -> int:
	## une branche ou un tronc le long de P. ecorce : le relief des côtes ; mousse : jusqu'où elle grimpe. L'alpha dit « bois » (decor.gdshader)
	var X := Vector3.RIGHT
	var long := 0.0
	for j in P.size():
		var d: Vector3 = (P[mini(j + 1, P.size() - 1)] - P[maxi(j - 1, 0)]).normalized()
		X = (X - d * X.dot(d)).normalized()
		var Y := d.cross(X)
		var t := j / (P.size() - 1.0)
		if j:
			long += P[j].distance_to(P[j - 1])
		for i in n + 1:
			var a := i * TAU / n
			var u := X * cos(a) + Y * sin(a)
			# des côtes qui vrillent un peu, et cinq pieds qui s'écartent en bas
			var cote := sin(a * 5.0 + t * 2.4 + ph)
			var pied := pow(1.0 - t, 9.0) if ecorce > 0.0 else 0.0
			var r: float = R[j] * (1.0 + ecorce * cote * (0.55 + 0.45 * sin(t * 9.0 + a)) + pied * (0.55 + 0.75 * cote))
			var c := col * (0.88 + 0.16 * t) * (1.0 + 0.13 * cote * minf(ecorce * 14.0, 1.0))
			var vert := clampf((mousse - t) * 5.0, 0.0, 1.0) * smoothstep(-0.2, 0.5, sin(a + ph)) if mousse > 0.0 else 0.0
			c = c.lerp(Color("7fae4a") if cote > 0.0 else Color("5f9440"), vert * 0.85)
			c.a = 0.9 if vert < 0.4 else 1.0
			st.set_color(c)
			st.set_normal((u - d * (R[mini(j + 1, P.size() - 1)] - R[maxi(j - 1, 0)]) * 0.6).normalized())
			st.set_uv(Vector2(long * 1.6, a * 0.36 + ph))
			st.set_uv2(Vector2(0.0, 0.55 + 0.45 * smoothstep(0.0, 0.10, t) if ecorce > 0.0 else 0.9))
			st.add_vertex(P[j] + u * r)
	Fabrique.grille(st, P.size() - 1, k, n + 1)
	return k + P.size() * (n + 1)


func _rond(st: SurfaceTool, k: int, c: Vector3, u: Vector3, r: Vector2, col: Color, bombe := 0.0, demi := false) -> int:
	## un petit disque bombé posé sur l'écorce : un nœud, un creux, le chapeau d'un champignon
	var x := Vector3.UP.cross(u).normalized()
	var y := u.cross(x)
	st.set_uv(Vector2.ZERO)
	st.set_uv2(Vector2(0, 1))
	st.set_color(col)
	st.set_normal(u)
	st.add_vertex(c + u * bombe)
	for i in 13:
		var a := (PI * i / 12.0) if demi else (TAU * i / 12.0)
		st.set_color(col * 0.86)
		st.set_normal((u + (x * cos(a) + y * sin(a)) * 0.6).normalized())
		st.add_vertex(c + x * cos(a) * r.x + y * sin(a) * r.y)
	for i in 12:
		for q in [k, k + 2 + i, k + 1 + i]:
			st.add_index(q)
	return k + 14


func _tronc(h: float, r: float, branches: Array, col: Color, sorte := 0) -> ArrayMesh:
	## un tronc à côtes, courbé, avec ses racines, ses branches qui fourchent, un nœud et, selon l'arbre, des champignons ou une souche de branche
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ph := sorte * 1.9
	var P := []
	var R := []
	var axe := func(t: float) -> Vector3:
		return Vector3(0.10 * t + 0.11 * sin(t * 4.2 + ph) * t, -0.4 + (h + 0.4) * t, 0.05 * t + 0.09 * sin(t * 3.3 + ph * 1.7) * t)
	for j in 12:
		var t := pow(j / 11.0, 1.35)
		P.append(axe.call(t))
		R.append(lerpf(r, r * 0.48, pow(t, 0.75)) * (1.0 + 0.55 * pow(1.0 - t, 7.0)))
	var k := _bois(st, 0, P, R, 15, col, 0.075, 0.26 + 0.08 * (sorte % 2), ph)
	# les racines : elles sortent du pied, ondulent et rentrent sous l'herbe
	for i in 5:
		var a := i * TAU / 5.0 + 0.5 * sin(i * 2.3 + ph) + ph
		var u := Vector3(cos(a), 0, sin(a))
		var v := Vector3(-u.z, 0, u.x) * 0.10 * sin(i * 3.1 + ph)
		var l := r * (2.6 + 0.7 * sin(i * 1.7 + ph))
		k = _bois(
			st,
			k,
			[u * r * 0.55 + Vector3(0, 0.42, 0), u * r * 1.25 + Vector3(0, 0.16, 0) + v * 0.4, u * l * 0.75 + Vector3(0, 0.04, 0) + v, u * l + Vector3(0, -0.12, 0)],
			[r * 0.44, r * 0.36, r * 0.24, r * 0.10],
			7,
			col * 0.92
		)
	# les branches : elles partent du tronc en s'évasant, montent en courbe et fourchent dans le feuillage
	for i in branches.size():
		var b: Array = branches[i]
		var t0: float = (b[0].y + 0.4) / (h + 0.4)
		var A: Vector3 = axe.call(t0)
		var B: Vector3 = b[1]
		var plat := Vector3(B.x - A.x, 0, B.z - A.z)
		var m := A + plat * 0.45 + Vector3(0, (B.y - A.y) * 0.25, 0)
		var n := A + plat * 0.85 + Vector3(0, (B.y - A.y) * 0.62, 0)
		k = _bois(st, k, [A - plat * 0.04 + Vector3(0, -0.10, 0), A + plat * 0.16 + Vector3(0, 0.02, 0), m, n, B], [b[2] * 1.35, b[2] * 1.05, b[2] * 0.85, lerpf(b[2], b[3], 0.6), b[3]], 8, col * 0.98)
		var w := Vector3(-plat.z, 0, plat.x).normalized() * (1.0 if i % 2 else -1.0)
		k = _bois(st, k, [m - plat * 0.03, m + w * 0.24 + Vector3(0, 0.22, 0), m + w * 0.42 + plat * 0.18 + Vector3(0, 0.62, 0)], [b[3] * 1.1, b[3] * 0.85, b[3] * 0.45], 6, col)
	# un nœud dans le bois : un bourrelet, un creux sombre
	var face := func(t: float, a: float, d := 1.0) -> Array:
		var u := Vector3(cos(a), 0, sin(a))
		return [axe.call(t) + u * lerpf(r, r * 0.48, pow(t, 0.75)) * d, u]
	var q: Array = face.call(0.42 + 0.05 * sorte, 0.9 + ph, 0.98)
	k = _rond(st, k, q[0], q[1], Vector2(r * 0.50, r * 0.66), Color(col * 1.16, 1.0), r * 0.16)
	k = _rond(st, k, q[0] + q[1] * r * 0.10, q[1], Vector2(r * 0.27, r * 0.40), Color(Color("4a2a30"), 1.0), r * 0.10)
	match sorte % 3:
		0:  # deux champignons en étagère
			for i in 3:
				q = face.call(0.24 + 0.06 * i, 3.6 + ph + 0.35 * i, 0.95)
				k = _rond(st, k, q[0], (Vector3.UP + q[1] * 0.25).normalized(), Vector2(r * 0.62, r * 0.55) * (1.0 - 0.18 * i), Color(Color("ffd9a0") if i % 2 else Color("f59a5c"), 1.0), 0.085)
		1:  # une branche coupée, son cœur clair
			q = face.call(0.50, 4.2 + ph, 0.8)
			var d: Vector3 = (q[1] + Vector3(0, 0.55, 0)).normalized()
			k = _bois(st, k, [q[0], q[0] + d * 0.16, q[0] + d * 0.30], [r * 0.42, r * 0.32, r * 0.30], 8, col)
			k = _rond(st, k, q[0] + d * 0.30, d, Vector2(r * 0.30, r * 0.30), Color(Color("e8b98a"), 1.0), 0.01)
	return st.commit()


func _modeles_arbres(g: RandomNumberGenerator, d := 34.0, taille := 1.0) -> Array:
	var arbres := []
	for i in 3:
		var bl := [[Vector3(0.1, 4.0, 0), 1.45]]
		for k in 6:
			var a := k * TAU / 6.0 + g.randf_range(-0.3, 0.3) + i
			bl.append(
				[
					Vector3(cos(a) * g.randf_range(1.1, 1.5), g.randf_range(3.0, 3.9), sin(a) * g.randf_range(1.1, 1.5)),
					g.randf_range(0.85, 1.2)
				]
			)
		arbres.append(
			[
				_tronc(
					3.4,
					0.27,
					[
						[Vector3(0, 1.75, 0), Vector3(1.1, 3.1, 0.3), 0.14, 0.07],
						[Vector3(0, 2.0, 0), Vector3(-1.0, 3.2, -0.5), 0.13, 0.07],
						[Vector3(0, 2.3, 0), Vector3(0.2, 3.5, -1.0 if i % 2 else 1.0), 0.11, 0.06]
					],
					Color("8f5f49"),
					i
				),
				feuillage(bl, g, d, taille)
			]
		)
	for i in 2:
		var bl := []
		for k in 5:
			var t := k / 4.0
			bl.append([Vector3(0, 1.5 + t * 3.6, 0), lerpf(1.25, 0.34, pow(t, 0.85))])
			if k < 3:
				for q in 4:
					var a := q * TAU / 4.0 + k * 0.8 + i
					bl.append(
						[Vector3(cos(a), 0, sin(a)) * lerpf(0.75, 0.35, t) + Vector3(0, 1.15 + t * 3.6, 0), lerpf(0.72, 0.42, t)]
					)
		arbres.append([_tronc(3.6, 0.22, [], Color("80504a"), i + 1), feuillage(bl, g, d * 0.88, taille)])
	return arbres


func _plan_eau(y: float, m: Material) -> void:
	## l'eau épouse le contour du bassin, dessiné par le même calcul que le terrain ; un ruisseau y ajoute sa hauteur et son courant
	var F: Dictionary = plan.EauForme
	var t := []
	t.resize(Mesh.ARRAY_MAX)
	t[Mesh.ARRAY_VERTEX] = PackedVector3Array(F.v.map(func(q): return Vector3(q[0], q[2] - y if q.size() > 2 else 0.0, q[1])))
	t[Mesh.ARRAY_COLOR] = PackedColorArray(
		F.v.map(func(q): return Color(q[3], q[4], q[5], q[6]) if q.size() > 2 else Color(0, 1, 0, 0))
	)
	var no := PackedVector3Array()
	no.resize(F.v.size())
	no.fill(Vector3.UP)
	t[Mesh.ARRAY_NORMAL] = no
	var I := PackedInt32Array(F.i)
	I.reverse()
	t[Mesh.ARRAY_INDEX] = I
	var s := ArrayMesh.new()
	s.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, t)
	Fabrique.poser(self, s, m, Vector3(0, y, 0))


func _bord_de_l_eau() -> void:
	## roseaux, nénuphars et planches : semés d'un coup, animés par leur matière
	for q in [["Roseau", 2, {"plie": 1.0}], ["Nenuphar", 2, {"flotte": 1.0}], ["Planche", 3, {}]]:
		var mt := _mat("vivant", q[2].merged({"lisere": 0.0})) if q[2] else mat_decor
		for k in int(q[1]):
			var L := []
			var src: Array = plan.get(q[0] + str(k), []) if q[0] != "Planche" else plan.get("Planche", [])
			for i in src.size():
				if q[0] == "Planche" and i % 3 != k:
					continue
				var v: Array = src[i]
				L.append(Transform3D(Basis(Vector3.UP, deg_to_rad(v[3])).scaled(Vector3.ONE * v[4]), Vector3(v[0], v[1], v[2])))
			if L:
				_semer(mailles[q[0] + str(k)], mt, L, q[0] != "Nenuphar", 90.0, 0.0, 40.0)


func _nappe(t: Vector2, p: Vector3, m: Material) -> MeshInstance3D:
	return Fabrique.poser(self, Fabrique.nappe(t), m, p)


func _cascade(o: Vector3, h: float, av: float, l: float, pleine := false) -> MeshInstance3D:
	## une nappe qui passe le bord et tombe ; pleine : elle garde son corps jusqu'à l'eau d'en bas, sinon elle se perd dans le vide
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 15:
		var t := j / 14.0
		var x := o.x + av * (1.0 - pow(1.0 - minf(t * 2.2, 1.0), 2.0))
		var y: float = o.y - h * pow(maxf(t - 0.06, 0.0), 1.5)
		for i in 9:
			var u := i / 8.0
			st.set_uv(Vector2(u, t))
			st.set_normal(Vector3.RIGHT)
			st.add_vertex(Vector3(x + 0.25 * sin(u * PI), y, o.z + (u - 0.5) * l * (1.0 + t * 0.5)))
	Fabrique.grille(st, 14)
	return Fabrique.poser(self, st.commit(), _mat("eau", {"chute": 1.0 if h > 5.0 and not pleine else 0.8}))
