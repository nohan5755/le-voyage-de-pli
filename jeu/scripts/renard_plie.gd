class_name RenardPlie
## Pli en papier plié, pour l'écran titre : des facettes en trois dimensions, posées à plat sur l'écran, avec le même contour que les lettres.
## Une unité vaut une demi-tête ; l'origine est entre ses pieds. poses() dit où va chaque membre, dessiner() le montre
const ROUX := Color("f4702c")
const CLAIR := Color("ff8d42")
const CREME := Color("fff6e6")
const PRUNE := Color("3a2433")
const NOIR := Color("2c1a28")
const TEAL := Color("1f95ab")
const TEALC := Color("56c3cf")
const OR := Color("ffc53d")
const ROSE := Color("ff9f8a")
const JOUR := Vector3(-0.50, 0.66, 0.56)  # la lumière des lettres : en haut à gauche
const PETIT := Transform2D(Vector2(1.0 / 260.0, 0), Vector2(0, 1.0 / 260.0), Vector2.ZERO)  # du dessin au grain du papier
## membre : [parent, point d'attache]
const MEMBRES := {
	"corps": ["", Vector3(0, 0.62, 0)],
	"tete": ["corps", Vector3(0, 1.10, 0.05)],
	"oreilleG": ["tete", Vector3(-0.60, 1.32, 0)],
	"oreilleD": ["tete", Vector3(0.60, 1.32, 0)],
	"brasG": ["corps", Vector3(-0.44, 0.92, 0.04)],
	"mainG": ["brasG", Vector3(0, -0.40, 0)],
	"brasD": ["corps", Vector3(0.44, 0.92, 0.04)],
	"mainD": ["brasD", Vector3(0, -0.40, 0)],
	"jambeG": ["corps", Vector3(-0.27, 0.06, 0.02)],
	"piedG": ["jambeG", Vector3(0, -0.32, 0)],
	"jambeD": ["corps", Vector3(0.27, 0.06, 0.02)],
	"piedD": ["jambeD", Vector3(0, -0.32, 0)],
	"cape": ["corps", Vector3(0, 1.08, -0.10)]
}
## chaque pose : la hauteur du corps, son inclinaison, puis les angles des membres (x, y, z) en radians
const POSES := {
	"debout": {},
	"fier":
	{
		"corps": Vector3(-0.10, 0, 0),
		"tete": Vector3(-0.10, 0, 0.05),
		"brasG": Vector3(0.10, 0, -0.95),
		"mainG": Vector3(-0.35, 0, 1.75),
		"brasD": Vector3(0.10, 0, 0.95),
		"mainD": Vector3(-0.35, 0, -1.75),
		"jambeG": Vector3(0, 0, -0.16),
		"piedG": Vector3(0, 0, 0.16),
		"jambeD": Vector3(0, 0, 0.16),
		"piedD": Vector3(0, 0, -0.16)
	},
	"accroupi":
	{
		"y": -0.36,
		"corps": Vector3(0.22, 0, 0),
		"tete": Vector3(-0.20, 0, 0),
		"brasG": Vector3(-0.55, 0, -0.18),
		"mainG": Vector3(-0.2, 0, 0.25),
		"brasD": Vector3(-0.55, 0, 0.18),
		"mainD": Vector3(-0.2, 0, -0.25),
		"jambeG": Vector3(-0.2, 0, -1.15),
		"piedG": Vector3(0.2, 0, 1.75),
		"jambeD": Vector3(-0.2, 0, 1.15),
		"piedD": Vector3(0.2, 0, -1.75)
	},
	"saut":
	{
		"corps": Vector3(0.05, 0, 0),
		"tete": Vector3(-0.15, 0, 0),
		"brasG": Vector3(0.2, 0, -2.35),
		"mainG": Vector3(0, 0, -0.35),
		"brasD": Vector3(0.2, 0, 2.35),
		"mainD": Vector3(0, 0, 0.35),
		"jambeG": Vector3(0.75, 0, -0.18),
		"piedG": Vector3(0.7, 0, 0),
		"jambeD": Vector3(-0.35, 0, 0.18),
		"piedD": Vector3(1.0, 0, 0)
	},
	"boule":
	{
		"corps": Vector3(0.55, 0, 0),
		"tete": Vector3(0.40, 0, 0),
		"brasG": Vector3(-1.2, 0, -0.35),
		"mainG": Vector3(-0.9, 0, 0.5),
		"brasD": Vector3(-1.2, 0, 0.35),
		"mainD": Vector3(-0.9, 0, -0.5),
		"jambeG": Vector3(-1.9, 0, -0.25),
		"piedG": Vector3(2.1, 0, 0),
		"jambeD": Vector3(-1.9, 0, 0.25),
		"piedD": Vector3(2.1, 0, 0)
	},
	"coucou":
	{
		"tete": Vector3(-0.05, 0, 0.14),
		"brasG": Vector3(0.1, 0, -0.95),
		"mainG": Vector3(-0.35, 0, 1.75),
		"brasD": Vector3(0.0, 0, 2.30),
		"mainD": Vector3(0, 0, 0.45),
		"jambeG": Vector3(0, 0, -0.16),
		"piedG": Vector3(0, 0, 0.16),
		"jambeD": Vector3(0, 0, 0.16),
		"piedD": Vector3(0, 0, -0.16)
	}
}
static var _pans: Array = []  # [membre, points, couleur, devant ?]
static var _papier: ImageTexture
var angles := {}
var y := 0.0
var regard := Vector2.ZERO
var ferme := false
var sourire := 0.0
var t := 0.0
var elan := Vector2.ZERO  # vitesse à l'écran, en unités : la cape et les oreilles la sentent


func _init() -> void:
	if _pans.is_empty():
		_plier()
	for m in MEMBRES:
		angles[m] = Vector3.ZERO


# --- le patron
static func _pan(m: String, P: Array, c: Color, dehors := Vector3.ZERO, devant := 0.0) -> void:
	## une facette ; dehors : un point à l'intérieur du volume, pour savoir de quel côté elle regarde
	var n := Vector3.ZERO
	var g := Vector3.ZERO
	for i in P.size():
		n += (P[i] as Vector3).cross(P[(i + 1) % P.size()])
		g += P[i]
	g /= P.size()
	if n.dot(g - dehors) < 0.0:
		P.reverse()
	_pans.append([m, PackedVector3Array(P), c, devant])


static func _miroir(P: Array) -> Array:
	return P.map(func(v): return Vector3(-v.x, v.y, v.z))


static func _deux(
	m: String, P: Array, c: Color, dehors := Vector3.ZERO, devant := 0.0, m2 := "", c2 := Color.TRANSPARENT
) -> void:
	## la même facette à gauche et à droite
	_pan(m, P.duplicate(), c, dehors, devant)
	_pan(m2 if m2 else m, _miroir(P), c if c2.a == 0.0 else c2, dehors * Vector3(-1, 1, 1), devant)


static func _rond(c: Vector3, r: Vector2, n := 14) -> Array:
	var P := []
	for i in n:
		P.append(c + Vector3(cos(TAU * i / n) * r.x, sin(TAU * i / n) * r.y, 0))
	return P


static func _baton(m: String, bouts: Array) -> void:
	## un membre : une bande pliée en losange ; bouts : [hauteur, demi-largeur, demi-épaisseur, couleur jusqu'au suivant]
	for i in bouts.size() - 1:
		var a: Array = bouts[i]
		var b: Array = bouts[i + 1]
		for q in [[1, 0, 0, 1], [0, 1, -1, 0], [-1, 0, 0, -1], [0, -1, 1, 0]]:
			_pan(
				m,
				[
					Vector3(a[1] * q[0], a[0], a[2] * q[1]),
					Vector3(a[1] * q[2], a[0], a[2] * q[3]),
					Vector3(b[1] * q[2], b[0], b[2] * q[3]),
					Vector3(b[1] * q[0], b[0], b[2] * q[1])
				],
				a[3],
				Vector3(0, (a[0] + b[0]) * 0.5, 0)
			)
	var z: Array = bouts[-1]
	_pan(
		m,
		[Vector3(z[1], z[0], 0), Vector3(0, z[0], z[2]), Vector3(-z[1], z[0], 0), Vector3(0, z[0], -z[2])],
		bouts[-2][3],
		Vector3(0, bouts[0][0], 0)
	)


static func _plier() -> void:
	# le torse, le ventre clair
	var o := Vector3(0, 0.5, 0)
	_deux(
		"corps",
		[Vector3(0, 1.10, 0.24), Vector3(-0.24, 0.98, 0.20), Vector3(-0.34, 0.36, 0.36), Vector3(0, 0.28, 0.46)],
		CREME,
		o
	)
	_deux(
		"corps",
		[Vector3(0, 0.28, 0.46), Vector3(-0.34, 0.36, 0.36), Vector3(-0.20, -0.08, 0.22), Vector3(0, -0.12, 0.26)],
		CREME,
		o
	)
	_deux(
		"corps",
		[Vector3(-0.24, 0.98, 0.20), Vector3(-0.42, 1.10, 0.10), Vector3(-0.58, 0.32, 0.14), Vector3(-0.34, 0.36, 0.36)],
		ROUX,
		o
	)
	_deux(
		"corps",
		[Vector3(-0.34, 0.36, 0.36), Vector3(-0.58, 0.32, 0.14), Vector3(-0.44, -0.10, 0.06), Vector3(-0.20, -0.08, 0.22)],
		ROUX,
		o
	)
	_deux(
		"corps",
		[Vector3(0, 1.10, -0.24), Vector3(-0.42, 1.10, 0.10), Vector3(-0.58, 0.32, 0.14), Vector3(0, 0.28, -0.40)],
		ROUX,
		o
	)
	_deux(
		"corps",
		[Vector3(0, 0.28, -0.40), Vector3(-0.58, 0.32, 0.14), Vector3(-0.44, -0.10, 0.06), Vector3(0, -0.12, -0.24)],
		ROUX,
		o
	)
	# le col de la cape et son bouton
	_deux(
		"corps",
		[Vector3(0, 1.20, 0.34), Vector3(-0.48, 1.18, 0.16), Vector3(-0.38, 0.98, 0.30), Vector3(0, 0.86, 0.44)],
		TEALC,
		o,
		0.10
	)
	_deux(
		"corps",
		[Vector3(-0.48, 1.18, 0.16), Vector3(0, 1.20, -0.32), Vector3(0, 0.98, -0.38), Vector3(-0.48, 0.98, 0.06)],
		TEAL,
		o,
		0.02
	)
	_pan("corps", _rond(Vector3(0, 1.00, 0.46), Vector2(0.085, 0.085), 10), OR, o, 0.14)
	# les bras et les jambes : gants et bottes sombres
	for c in ["G", "D"]:
		_baton("bras" + c, [[0.10, 0.15, 0.14, ROUX], [-0.40, 0.14, 0.13, ROUX], [-0.47, 0.07, 0.06, ROUX]])
		_baton(
			"main" + c,
			[[0.06, 0.11, 0.10, ROUX], [-0.16, 0.14, 0.13, PRUNE], [-0.42, 0.17, 0.15, PRUNE], [-0.51, 0.08, 0.08, PRUNE]]
		)
		_baton("jambe" + c, [[0.10, 0.19, 0.18, ROUX], [-0.32, 0.15, 0.14, ROUX], [-0.38, 0.07, 0.07, ROUX]])
		_baton("pied" + c, [[0.07, 0.11, 0.11, ROUX], [-0.10, 0.15, 0.14, PRUNE], [-0.36, 0.17, 0.16, PRUNE]])
		var m: String = "pied" + c
		var q := Vector3(0, -0.28, 0.1)
		_deux(
			m,
			[Vector3(0, -0.14, 0.13), Vector3(-0.17, -0.22, 0.05), Vector3(-0.15, -0.24, 0.32), Vector3(0, -0.20, 0.38)],
			PRUNE,
			q,
			0.02
		)
		_deux(
			m,
			[Vector3(0, -0.20, 0.38), Vector3(-0.15, -0.24, 0.32), Vector3(-0.15, -0.36, 0.32), Vector3(0, -0.36, 0.38)],
			PRUNE,
			q,
			0.02
		)
	# la tête : une enveloppe, son rabat roux fait le museau
	var h := Vector3(0, 0.66, 0)
	var e := func(x: float, y_: float, z: float) -> Vector3: return Vector3(x, y_ + 0.66, z)
	_deux("tete", [e.call(-1, 0.70, 0.47), e.call(-1, -0.70, 0.47), e.call(-0.06, -0.02, 0.57)], CREME, h)
	_deux(
		"tete",
		[e.call(-1, -0.70, 0.47), e.call(0, -0.70, 0.54), e.call(0, 0.02, 0.62), e.call(-0.16, 0.02, 0.60)],
		CREME,
		h,
		0.05
	)
	_deux(
		"tete",
		[e.call(-1, 0.70, 0.49), e.call(-0.08, -0.33, 0.66), e.call(0, -0.33, 0.72), e.call(0, 0.70, 0.62)],
		CLAIR,
		h,
		0.30,
		"",
		ROUX
	)
	_deux("tete", [e.call(-1, 0.70, 0.47), e.call(-1, 0.70, -0.45), e.call(-1, -0.70, -0.45), e.call(-1, -0.70, 0.47)], ROUX, h)
	_deux("tete", [e.call(-1, 0.70, 0.47), e.call(-1, 0.70, -0.45), e.call(0, 0.70, -0.45), e.call(0, 0.70, 0.62)], ROUX, h)
	_deux("tete", [e.call(-1, -0.70, 0.47), e.call(-1, -0.70, -0.45), e.call(0, -0.70, -0.45), e.call(0, -0.70, 0.54)], CREME, h)
	_deux("tete", [e.call(-1, 0.70, -0.45), e.call(0, 0.0, -0.60), e.call(-1, -0.70, -0.45)], ROUX, h)
	_deux("tete", [e.call(-1, 0.70, -0.45), e.call(0, 0.70, -0.45), e.call(0, 0.0, -0.60)], CLAIR, h)
	_deux("tete", [e.call(-1, -0.70, -0.45), e.call(0, -0.70, -0.45), e.call(0, 0.0, -0.60)], ROUX, h)
	_deux("tete", _rond(e.call(-0.68, 0.04, 0.58), Vector2(0.115, 0.07)), ROSE, h, 0.36)
	_pan("tete", _rond(e.call(0, -0.34, 0.80), Vector2(0.20, 0.155), 16), NOIR, h, 0.52)
	_pan("tete", _rond(e.call(-0.065, -0.285, 0.82), Vector2(0.05, 0.032), 10), CREME, h, 0.56)
	# les oreilles, pliées dans leur hauteur ; la pointe de droite retombe
	var b := Vector3(0, 0.3, -0.2)
	_pan("oreilleG", [Vector3(-0.38, 0, 0.14), Vector3(0.0, -0.02, 0.26), Vector3(-0.33, 0.84, 0.0)], CLAIR, b)
	_pan("oreilleG", [Vector3(0.0, -0.02, 0.26), Vector3(0.38, 0, 0.14), Vector3(-0.33, 0.84, 0.0)], ROUX, b)
	_pan("oreilleG", [Vector3(-0.28, 0.06, 0.18), Vector3(-0.04, 0.05, 0.27), Vector3(-0.285, 0.62, 0.08)], PRUNE, b, 0.05)
	_pan("oreilleG", [Vector3(-0.04, 0.05, 0.27), Vector3(0.14, 0.07, 0.22), Vector3(-0.285, 0.62, 0.08)], NOIR, b, 0.05)
	_pan("oreilleG", [Vector3(-0.38, 0, -0.06), Vector3(0.38, 0, -0.06), Vector3(-0.33, 0.84, 0.0)], ROUX, Vector3(0, 0.3, 0.2))
	_pan(
		"oreilleD",
		[Vector3(0.38, 0, 0.14), Vector3(0.0, -0.02, 0.26), Vector3(0.10, 0.47, 0.10), Vector3(0.38, 0.51, 0.04)],
		ROUX,
		b
	)
	_pan("oreilleD", [Vector3(0.0, -0.02, 0.26), Vector3(-0.38, 0, 0.14), Vector3(0.10, 0.47, 0.10)], CLAIR, b)
	_pan(
		"oreilleD",
		[Vector3(0.28, 0.06, 0.18), Vector3(0.02, 0.05, 0.27), Vector3(0.12, 0.38, 0.15), Vector3(0.29, 0.40, 0.12)],
		PRUNE,
		b,
		0.05
	)
	_pan("oreilleD", [Vector3(0.40, 0.515, 0.10), Vector3(0.07, 0.47, 0.14), Vector3(0.02, 0.20, 0.30)], CREME, b, 0.09)
	_pan(
		"oreilleD",
		[Vector3(0.38, 0, -0.06), Vector3(-0.38, 0, -0.06), Vector3(0.10, 0.47, 0.0), Vector3(0.38, 0.51, 0.0)],
		ROUX,
		Vector3(0, 0.3, 0.2)
	)
	# la casquette de facteur, pliée comme un bateau
	var k := Vector3(0, 1.45, 0)
	_deux(
		"tete",
		[Vector3(-0.44, 1.34, 0.50), Vector3(0, 1.34, 0.64), Vector3(0, 1.72, 0.50), Vector3(-0.38, 1.66, 0.38)],
		TEALC,
		k,
		0.44,
		"",
		TEAL
	)
	_deux(
		"tete",
		[Vector3(-0.38, 1.66, 0.38), Vector3(0, 1.72, 0.50), Vector3(0, 1.74, -0.20), Vector3(-0.32, 1.66, -0.12)],
		TEAL,
		k,
		0.10
	)
	_deux(
		"tete",
		[Vector3(-0.44, 1.34, 0.50), Vector3(-0.38, 1.66, 0.38), Vector3(-0.32, 1.66, -0.12), Vector3(-0.38, 1.34, -0.20)],
		TEAL,
		k,
		0.10
	)
	_deux(
		"tete",
		[Vector3(-0.38, 1.34, -0.20), Vector3(-0.32, 1.66, -0.12), Vector3(0, 1.74, -0.20), Vector3(0, 1.34, -0.30)],
		TEAL,
		k,
		0.10
	)
	_deux(
		"tete",
		[Vector3(-0.46, 1.36, 0.52), Vector3(0, 1.36, 0.66), Vector3(0, 1.22, 0.92), Vector3(-0.36, 1.25, 0.78)],
		PRUNE,
		Vector3(0, 1.0, 0.5),
		0.54
	)
	_pan(
		"tete",
		[Vector3(-0.14, 1.45, 0.62), Vector3(0.14, 1.45, 0.62), Vector3(0.14, 1.63, 0.56), Vector3(-0.14, 1.63, 0.56)],
		OR,
		k,
		0.60
	)
	_pan("tete", [Vector3(-0.14, 1.63, 0.57), Vector3(0.14, 1.63, 0.57), Vector3(0, 1.52, 0.61)], CREME, k, 0.63)


# --- les poses
func poser(a: String, b := "", m := 0.0) -> void:
	## la pose a, ou un point entre a et b
	var A: Dictionary = POSES[a]
	var B: Dictionary = POSES[b if b else a]
	y = lerpf(A.get("y", 0.0), B.get("y", 0.0), m)
	for n in MEMBRES:
		angles[n] = (A.get(n, Vector3.ZERO) as Vector3).lerp(B.get(n, Vector3.ZERO), m)


func reperes(base: Transform3D) -> Dictionary:
	## où se trouve chaque membre
	var R := {}
	for n in MEMBRES:
		var a: Vector3 = angles[n]
		var l := Transform3D(Basis.from_euler(a), MEMBRES[n][1])
		if n == "corps":
			l.origin.y += y
		R[n] = (base if MEMBRES[n][0] == "" else R[MEMBRES[n][0]]) * l
	return R


# --- le dessin
static func grain() -> ImageTexture:
	## un papier à peine moucheté, à multiplier
	if not _papier:
		var g := RandomNumberGenerator.new()
		g.seed = 4
		var im := Image.create(96, 96, false, Image.FORMAT_L8)
		for i in 96 * 96:
			im.set_pixel(i % 96, i / 96, Color.WHITE * g.randf_range(0.965, 1.0))
		im.resize(192, 192, Image.INTERPOLATE_CUBIC)
		_papier = ImageTexture.create_from_image(im)
	return _papier


static func ton(c: Color, n: Vector3) -> Color:
	## la facette prend le jour selon son inclinaison ; l'ombre tire vers le prune
	var l := clampf(n.dot(JOUR.normalized()) * 0.80 + 0.47, 0.0, 1.0)
	return c.lerp(c * Color(0.62, 0.50, 0.66), 0.62 * (1.0 - l)).lerp(Color.WHITE, 0.10 * smoothstep(0.75, 1.0, l))


static var _p := PackedVector2Array()
static var _c := PackedColorArray()
static var _u := PackedVector2Array()
static var _i := PackedInt32Array()


static func papier(P: PackedVector2Array, c: Color) -> void:
	## une facette convexe, ajoutée au lot
	var n := _p.size()
	var m := P.size()
	_p.append_array(P)
	_u.append_array(PETIT * P)
	_c.resize(n + m)
	for k in m:
		_c[n + k] = c
	for k in range(n + 2, n + m):
		_i.append(n)
		_i.append(k - 1)
		_i.append(k)


static func envoyer(ci: CanvasItem) -> void:
	## tout le lot part d'un coup à la carte graphique
	if _i:
		RenderingServer.canvas_item_add_triangle_array(
			ci.get_canvas_item(), _i, _p, _c, _u, PackedInt32Array(), PackedFloat32Array(), grain().get_rid()
		)
	_p = PackedVector2Array()
	_c = PackedColorArray()
	_u = PackedVector2Array()
	_i = PackedInt32Array()


static func contour(L: Array, r: float, bas: float) -> void:
	## la silhouette grossie d'une plume ronde, étirée vers le bas : l'épaisseur du carton, comme sous les lettres
	var plume := PackedVector2Array()
	for k in 14:
		var a := TAU * (k + 0.5) / 14.0
		plume.append(Vector2(cos(a), sin(a)) * r + Vector2(0, bas if sin(a) > 0.0 else 0.0))
	for P: PackedVector2Array in L:
		var q := PackedVector2Array()
		for v in P:
			q.append_array(Transform2D(0.0, v) * plume)
		papier(Geometry2D.convex_hull(q), PRUNE)


func facettes(base: Transform3D, seul := "") -> Array:
	## [profondeur, points à l'écran, couleur], du plus loin au plus près ; seul : la tête et ce qu'elle porte
	var R := reperes(base)
	var L := []
	for q in _pans:
		if seul and q[0] != seul and MEMBRES[q[0]][0] != seul:
			continue
		var m: Transform3D = R[q[0]]
		var P := PackedVector2Array()
		var z := 0.0
		for v: Vector3 in q[1]:
			var w := m * v
			P.append(Vector2(w.x, -w.y))
			z += w.z
		var a: Vector3 = m.basis * ((q[1][1] - q[1][0]) as Vector3).cross(q[1][2] - q[1][0])
		if a.z <= 0.001:
			continue
		L.append([z / P.size() + q[3], P, ton(q[2], a.normalized())])
	if not seul:
		_cape(R["cape"], L)
	_yeux(R["tete"], L)
	L.sort_custom(func(a, b): return a[0] < b[0])
	return L


func _cape(m: Transform3D, L: Array) -> void:
	## quatre rangs de plis, soulevés par le vent et par l'élan
	var G := []
	var e := clampf(elan.length() * 0.16, 0.0, 1.0)
	for j in 5:
		for i in 5:
			var u := i / 2.0 - 1.0
			var v := j / 4.0
			var o := sin(t * 3.1 - j * 0.9 + u * 1.6) * 0.10 * v + sin(t * 9.0 - j * 1.4) * 0.07 * v * e
			G.append(
				(
					m
					* Vector3(
						u * (0.40 + 0.42 * v) + 0.14 * v * sin(t * 1.3) - elan.x * 0.055 * v * v,
						0.02 - 1.22 * v * (1.0 - 0.45 * e) + elan.y * 0.05 * v,
						-0.16 - 0.34 * v - 0.5 * e * v + (0.10 if i % 2 else -0.06) * v + o
					)
				)
			)
	for j in 4:
		for i in 4:
			var a := j * 5 + i
			var q := [G[a], G[a + 1], G[a + 6], G[a + 5]]
			var n: Vector3 = ((q[1] - q[0]) as Vector3).cross(q[2] - q[0]).normalized()
			var dos := n.z > 0.0
			var P := PackedVector2Array()
			var z := 0.0
			for v: Vector3 in q:
				P.append(Vector2(v.x, -v.y))
				z += v.z
			L.append([z / 4.0 - 0.05, P, ton(TEAL if dos else TEALC, n if n.z > 0.0 else -n)])


func _yeux(m: Transform3D, L: Array) -> void:
	if (m.basis * Vector3.BACK).z < 0.15:
		return
	for s: float in [-1.0, 1.0]:
		var c := Vector3(s * 0.385 + regard.x * 0.055, 0.90 - regard.y * 0.045, 0.66)
		var P := PackedVector2Array()
		var ici := func(v: Vector3) -> Vector2:
			var w := m * v
			return Vector2(w.x, -w.y)
		var z := (m * c).z + 0.46
		if ferme:
			for i in 10:
				var q := PackedVector2Array()
				for w: Vector2 in [Vector2(i, 1.0), Vector2(i + 1, 1.0), Vector2(i + 1, 0.0), Vector2(i, 0.0)]:
					var a := lerpf(0.12, 0.88, w.x / 10.0) * PI
					var e := Vector2(0.105, 0.075).lerp(Vector2(0.135, 0.13), w.y)
					q.append(ici.call(c + Vector3(cos(a) * e.x, sin(a) * e.y - 0.07, 0)))
				L.append([z, q, NOIR])
			continue
		for v: Vector3 in _rond(c, Vector2(0.092, 0.135), 16):
			P.append(ici.call(v))
		L.append([z, P, NOIR])
		P = PackedVector2Array()
		for v: Vector3 in _rond(c + Vector3(-0.028, 0.055, 0.02), Vector2(0.032, 0.040), 10):
			P.append(ici.call(v))
		L.append([z + 0.02, P, CREME])


func dessiner(ci: CanvasItem, ou: Transform2D, base: Transform3D, r: float, bas: float, seul := "") -> void:
	## ou : du monde du renard à l'écran ; r : largeur du contour
	var L := facettes(base, seul)
	var F := []
	for q in L:
		F.append(ou * (q[1] as PackedVector2Array))
	contour(F, r, bas)
	for i in L.size():
		papier(F[i], L[i][2])
	envoyer(ci)


# --- la queue : une bande de facettes autour d'une arête, le bout blanc. Elle suit une courbe donnée à l'écran
static func queue(ci: CanvasItem, S: PackedVector2Array, l: PackedFloat32Array, r: float, bas: float) -> void:
	var n := S.size()
	var g := PackedVector2Array()
	var d := PackedVector2Array()
	for i in n:
		var u := (S[mini(i + 1, n - 1)] - S[maxi(i - 1, 0)]).normalized()
		var v := Vector2(u.y, -u.x)
		g.append(S[i] + v * l[i])
		d.append(S[i] - v * l[i])
	var F := []
	var C := []
	var blanc := roundi(n * 0.62)
	for i in n - 1:
		for k in 2:
			var c := g if k == 0 else d
			var P := PackedVector2Array([S[i], S[i + 1], c[i + 1], c[i]])
			var u := (S[i + 1] - S[i]).normalized()
			var v := Vector2(u.y, -u.x) * (1.0 if k == 0 else -1.0)
			var base := CREME if i >= blanc else (CLAIR if (i + k) % 2 == 0 else ROUX)
			F.append(P)
			C.append(ton(base, Vector3(v.x * 0.62 + u.x * 0.12, -v.y * 0.62 - u.y * 0.12, 0.75).normalized()))
	contour(F, r, bas)
	for i in F.size():
		papier(F[i], C[i])
	# la limite du blanc fait une dent de chaque côté
	for c: PackedVector2Array in [g, d]:
		var a := S[blanc].lerp(c[blanc], 0.5).lerp(S[blanc - 1].lerp(c[blanc - 1], 0.5), 0.62)
		papier(PackedVector2Array([S[blanc], c[blanc], a]), ton(CREME, Vector3(-0.2 if c == g else 0.3, 0.3, 0.8).normalized()))
	envoyer(ci)
