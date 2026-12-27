class_name Enseigne extends Control
## Le titre du jeu. Les lettres de papier se déplient, puis Pli surgit sur le I, saute par-dessus le mot, file derrière les lettres
## et vient poser fièrement sur la barre du L, où sa queue se déploie derrière le I. Un clic sur lui, et il refait son tour
const ARRIVEES := {"P": 0.10, "L": 0.26, "I": 0.44, "ruban": 0.80}
const DEBUT := 0.95  # quand le renard entre en scène
const UNITE := 128.0  # taille de Pli sur la barre du L, en points du titre
# les temps de son numéro
const SURGIT := 0.42
const GUETTE := 1.30
const BOND := 2.02
const FILE := 2.14
const DERRIERE := 2.92
const POSE := 3.58
const QUEUE := [
	Vector2(1.40, 0.42),
	Vector2(1.62, 0.32),
	Vector2(1.88, 0.29),
	Vector2(2.13, 0.32),
	Vector2(2.34, 0.43),
	Vector2(2.46, 0.60),
	Vector2(2.47, 0.78),
	Vector2(2.40, 0.93),
	Vector2(2.28, 1.03)
]
const LARGEURS := [0.05, 0.095, 0.14, 0.165, 0.178, 0.165, 0.13, 0.078, 0.0]
var tx: Texture2D
var seul := false  # rien que la tête du renard, pour regarder par-dessus un carton
var _t := 0.0
var _a := -9.0  # temps du numéro
var _r := RenardPlie.new()
var _regard := Vector2.ZERO
var _cligne := 2.4
var _joie := 0.0
var _saut := 9.0
var _geste := 5.0  # avant le prochain petit signe
var _signe := 0.0
var _ou := Vector2.ZERO  # ses pieds
var _u := UNITE
var _base := Basis.IDENTITY
var _tasse := Vector2.ONE
var _devant := false
var _queue_devant := false
var _chaine := PackedVector2Array()
var _deploie := 0.0
var _choc := {}  # lettre : [écart, vitesse]
var _bouts: Array = []  # les confettis de papier
var _faits := {}
var _fond: Control
var _face: Control
var J: Dictionary
var cout := 0  # microsecondes passées à dessiner le renard, pour la galerie


func _init(t: Texture2D) -> void:
	tx = t
	J = Papier.pieces()[_cle()]
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# deux calques pour le renard : derrière les lettres, et devant
	_fond = _calque(_chronometrer.bind(false))
	_fond.show_behind_parent = true
	_face = _calque(_chronometrer.bind(true))


static func _cle() -> String:
	return "titre" if Langue.code == "fr" else "titre_" + Langue.code


static func image() -> Texture2D:
	return load("res://interface/" + ("titre.png" if Langue.code == "fr" else "titres/%s.png" % _cle()))


func format() -> Vector2:
	## sa taille à l'écran : « PLI » a la même dans toutes les langues, 648 points pour le titre français
	return Vector2(J.taille[0], J.taille[1]) * 648.0 / float(Papier.pieces().titre.taille[0])


func decalage() -> Vector2:
	## de quoi garder le P à la même place d'une langue à l'autre
	return (Vector2(Papier.pieces().titre.pied[0], Papier.pieces().titre.pied[1]) - _pt("pied")) * _ech()


func parler() -> void:
	## le titre change de langue : ses lettres se déplient de nouveau, et le renard refait son numéro
	tx = image()
	J = Papier.pieces()[_cle()]
	size = format()
	_choc = {}
	_bouts = []
	rejouer()


func _notification(q: int) -> void:
	# le renard est fait de facettes : on lisse leurs bords, le temps qu'il est à l'écran
	if q == NOTIFICATION_VISIBILITY_CHANGED and is_inside_tree():
		get_viewport().msaa_2d = Viewport.MSAA_4X if is_visible_in_tree() else Viewport.MSAA_DISABLED


func _calque(f: Callable) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	c.draw.connect(f)
	return c


func rejouer() -> void:
	_t = 0.0
	_a = -9.0


func tour() -> void:
	## il remonte sur le I d'un bond, et c'est reparti
	if _a > POSE + 1.0:
		_a = 0.0
		_faits = {}
		_deploie = 0.0


func _input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and is_visible_in_tree() and not seul:
		if (get_local_mouse_position() - _centre()).length() < size.x * 0.15:
			tour()


func _ech() -> float:
	return size.x / float(J.taille[0])


func _pt(k: String) -> Vector2:
	return Vector2(J[k][0], J[k][1])


func _centre() -> Vector2:
	## le milieu de sa tête, à l'écran
	if seul:
		return Vector2(0, -0.66 * _u)
	return (_ou + _base_2d() * Vector2(0, -2.5) * _u) * _ech()


func _base_2d() -> Transform2D:
	return Transform2D(0.0, _tasse, 0.0, Vector2.ZERO)


static func guetteur(t: Texture2D, haut_de: Control, ou: float, apres := 0.0, u := 47.0) -> void:
	## le renard passe la tête derrière le bord haut d'un carton ; ou : à quelle fraction de sa largeur ; apres : jamais avant ce point
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.show_behind_parent = true
	haut_de.add_child(c)
	var r := Enseigne.new(t)
	r.seul = true
	r._u = u
	c.add_child(r)
	c.resized.connect(func(): r.position = Vector2(minf(maxf(c.size.x * ou, apres), c.size.x - 130.0), -72.0))


static func ressort(x: float) -> float:
	## arrive en dépassant un peu
	if x <= 0.0:
		return 0.0
	if x >= 1.0:
		return 1.0
	var u := x - 1.0
	return 1.0 + 2.6 * u * u * u + 1.6 * u * u


func _process(d: float) -> void:
	if not is_visible_in_tree():
		return
	d = minf(d, 0.05)
	_t += d
	_saut += d
	_cligne -= d
	if _cligne < -0.13:
		_cligne = randf_range(1.6, 4.6)
	var s := get_local_mouse_position() - _centre()
	var la := seul or _a > POSE + 1.0
	var pres := la and s.length() < (_u * 1.5 if seul else size.x * 0.13) and _t > 0.6
	if pres and _joie < 0.05 and _saut > 0.9:  # la souris passe sur lui : il ferme les yeux de contentement et saute
		_saut = 0.0
		Sons.jouer("page", -14, 1.6)
	_joie = move_toward(_joie, 1.0 if pres else 0.0, d * 5.0)
	_regard = _regard.lerp(s.limit_length(420.0) / 420.0, 1.0 - exp(-6.0 * d))
	_r.t = _t
	_r.regard = _regard
	_r.ferme = _cligne < 0.0 or _joie > 0.5
	if not seul:
		if _t >= DEBUT and _a < -1.0:
			_a = 0.0
			_faits = {}
			_deploie = 0.0
			_chaine = PackedVector2Array()
			_ou = _pt("i") + Vector2(-20, 430)
		_a += d
		_numero(d)
		for n in _choc:
			var c: Array = _choc[n]
			c[1] += (-c[0] * 260.0 - c[1] * 13.0) * d
			c[0] += c[1] * d
		for b in _bouts:
			b[1].y += 900.0 * d
			b[1] *= 1.0 - 1.6 * d
			b[0] += b[1] * d
			b[2] += b[3] * d
			b[5] -= d
		_bouts = _bouts.filter(func(b): return b[5] > 0.0)
	queue_redraw()
	_fond.queue_redraw()
	_face.queue_redraw()


# --- le numéro du renard
func _une_fois(k: String) -> bool:
	if _faits.has(k):
		return false
	_faits[k] = true
	return true


func _heurt(n: String, v: float) -> void:
	_choc[n] = [_choc.get(n, [0.0, 0.0])[0], v]


func _confettis(p: Vector2, n: int) -> void:
	for i in n:
		var a := randf_range(-PI * 0.95, -PI * 0.05)
		_bouts.append(
			[
				p + Vector2(randf_range(-60, 60), 0),
				Vector2(cos(a), sin(a)) * randf_range(180, 520),
				randf() * TAU,
				randf_range(-9, 9),
				[RenardPlie.CREME, RenardPlie.TEALC, RenardPlie.CLAIR, RenardPlie.OR].pick_random(),
				randf_range(0.6, 1.1),
				randf_range(11, 22)
			]
		)


static func _entre(a: float, b: float, x: float) -> float:
	return clampf((x - a) / (b - a), 0.0, 1.0)


static func _arc(a: Vector2, b: Vector2, h: float, k: float) -> Vector2:
	## un saut de a vers b qui monte de h au-dessus du plus haut des deux
	var top := minf(a.y, b.y) - h
	var ya := a.y - top
	var yb := b.y - top
	var m := sqrt(ya) / (sqrt(ya) + sqrt(yb))  # l'instant du sommet
	var y := top + (ya * pow(1.0 - k / m, 2.0) if k < m else yb * pow((k - m) / (1.0 - m), 2.0))
	return Vector2(lerpf(a.x, b.x, k), y)


func _numero(d: float) -> void:
	var avant := _ou
	var I := _pt("i")
	var barre := _pt("barre")
	var pied := _pt("pied")
	var gauche := pied + Vector2(-70, 6)
	var cache := Vector2(barre.x - 0.16 * float(J.e), pied.y - 30.0)
	var a := _a
	var yaw := 0.0
	var tangage := 0.0
	var roulis := 0.0
	_tasse = Vector2.ONE
	if a < 0.0:
		return
	if a < SURGIT:  # il jaillit de derrière le I et se pose dessus
		var k := a / SURGIT
		_devant = k > 0.5
		_queue_devant = false
		_u = UNITE * 0.66
		_ou = _arc(I + Vector2(-20, 430), I + Vector2(0, 26), 150.0, k)
		_r.poser("saut", "accroupi", smoothstep(0.55, 1.0, k))
		if k > 0.5 and _une_fois("saute"):
			Sons.jouer("saut", -16, 1.25)
	elif a < GUETTE:  # accroupi, il guette à gauche, à droite, puis se ramasse
		if _une_fois("i"):
			_heurt("I", 190.0)
			_heurt("t%d" % (J.pieces.size() - 5), -260.0)  # les deux dernières petites lettres, au-dessus de lui
			_heurt("t%d" % (J.pieces.size() - 6), -200.0)
			_confettis(I, 5)
			Sons.jouer("page", -13, 1.4)
		var k := a - SURGIT
		_devant = true
		_queue_devant = false
		_ou = I + Vector2(0, 26 + _choc.get("I", [0.0])[0])
		_r.poser("accroupi")
		var ecrase := 0.16 * exp(-k * 9.0) * cos(k * 26.0) + 0.17 * smoothstep(0.62, 0.86, k)
		_tasse = Vector2(1.0 + ecrase * 0.7, 1.0 - ecrase)
		yaw = -0.62 * smoothstep(0.12, 0.24, k) * (1.0 - smoothstep(0.40, 0.50, k)) + 0.55 * smoothstep(0.40, 0.50, k)
		yaw *= 1.0 - smoothstep(0.62, 0.74, k)
		yaw -= 0.5 * smoothstep(0.66, 0.80, k)
	elif a < BOND:  # le grand saut, par-dessus L et P, en salto
		if _une_fois("bond"):
			_heurt("I", 330.0)
			Sons.jouer("saut", -13, 1.05)
		var k := _entre(GUETTE, BOND, a)
		_devant = true
		_queue_devant = true
		_u = UNITE * lerpf(0.66, 0.74, k)
		_ou = _arc(I + Vector2(0, 26), gauche, 150.0, k)
		_r.poser("saut", "boule", smoothstep(0.06, 0.26, k) * (1.0 - smoothstep(0.70, 0.90, k)))
		roulis = TAU * smoothstep(0.08, 0.86, k)
		yaw = -0.6
		_tasse = Vector2(0.93, 1.10) if k < 0.12 else Vector2.ONE
	elif a < FILE:  # il touche terre à gauche du P
		if _une_fois("terre"):
			_heurt("P", -240.0)
			_confettis(gauche, 6)
			Sons.jouer("reception", -20, 1.3)
		var k := _entre(BOND, FILE, a)
		_ou = gauche
		_r.poser("accroupi")
		_tasse = Vector2(1.0 + 0.22 * sin(k * PI), 1.0 - 0.26 * sin(k * PI))
		yaw = lerpf(-0.6, 1.1, k)
	elif a < DERRIERE:  # il file derrière les lettres, en bonds rapides
		var k := _entre(FILE, DERRIERE, a)
		_devant = false
		_queue_devant = false
		_u = UNITE * lerpf(0.74, 0.86, k)
		var h := fmod(k * 3.0, 1.0)
		_ou = gauche.lerp(cache, k) - Vector2(0, 150.0 * 4.0 * h * (1.0 - h))
		_r.poser("saut" if int(k * 3.0) % 2 == 0 else "boule", "saut", 0.5)
		yaw = 1.15
		tangage = -0.25 + 0.5 * h
		if k > 0.30 and _une_fois("p"):
			_heurt("P", -200.0)
		if k > 0.72 and _une_fois("l"):
			_heurt("L", -200.0)
	elif a < POSE:  # il ressort par en dessous, tourne sur lui-même et retombe sur la barre du L
		if _une_fois("ressort"):
			Sons.jouer("saut", -13, 1.2)
		var k := _entre(DERRIERE, POSE, a)
		_devant = k > 0.42
		_queue_devant = _devant and k < 0.80
		_u = UNITE * lerpf(0.86, 1.0, k)
		_ou = _arc(cache, barre, 330.0, k)
		_r.poser("boule", "saut", smoothstep(0.35, 0.60, k))
		yaw = 1.15 + (TAU - 1.15) * smoothstep(0.0, 0.92, k)
	else:  # fier, sur sa barre
		if _une_fois("pose"):
			_heurt("L", 300.0)
			_heurt("I", 120.0)
			_confettis(barre, 16)
			Sons.jouer("reception", -15, 1.15)
			Sons.jouer("cristal", -16, 1.3)
			_geste = randf_range(5.0, 8.0)
		var k := a - POSE
		_devant = true
		_queue_devant = false
		_u = UNITE
		_ou = barre + Vector2(0, 6 + _choc.get("L", [0.0])[0])
		_r.poser("accroupi", "fier", ressort((k - 0.10) / 0.42))
		var ecrase := 0.20 * exp(-k * 7.5) * cos(k * 22.0)
		var souffle := 0.010 * sin(_t * 2.1)
		_tasse = Vector2(1.0 + ecrase * 0.7 - souffle * 0.5, 1.0 - ecrase + souffle)
		_vivre(d, k)
		yaw = _regard.x * 0.20 * smoothstep(0.5, 1.2, k)
		if k > 0.45 and k < 1.5:
			_r.ferme = true  # satisfait
		if k > 0.16 and _une_fois("queue"):
			Sons.jouer("voile", -17, 1.25)
	_deploie = move_toward(_deploie, 1.0, d / 0.95) if a > POSE + 0.16 else 0.0
	_base = Basis.from_euler(Vector3(tangage, yaw, roulis), EULER_ORDER_ZYX)
	var v := (_ou - avant) / maxf(d, 0.001) / _u * Vector2(1, -1)
	_r.elan = _r.elan.lerp(v.limit_length(11.0), 1.0 - exp(-14.0 * d))
	_suivre(d)


func _vivre(d: float, k: float) -> void:
	## les petites choses qu'il fait quand on ne lui demande rien
	var P: Dictionary = _r.angles
	P["tete"] += Vector3(_regard.y * 0.10, _regard.x * 0.16, 0.05 * sin(_t * 0.9)) * smoothstep(0.6, 1.4, k)
	P["oreilleG"] = Vector3(0, 0, 0.05 * sin(_t * 1.7) + 0.16 * maxf(0.0, sin(_t * 0.7) - 0.9) * 10.0 * sin(_t * 26.0))
	P["oreilleD"] = Vector3(0, 0, -0.05 * sin(_t * 1.5 + 1.0))
	_geste -= d
	if _geste < 0.0:
		_geste = randf_range(7.0, 13.0)
		_signe = 1.7
	_signe = maxf(0.0, _signe - d)
	var s := smoothstep(0.0, 0.25, _signe) * (1.0 - smoothstep(1.45, 1.7, _signe))
	if s > 0.0:  # un signe de la patte
		var C: Dictionary = RenardPlie.POSES.coucou
		for m in ["brasD", "mainD"]:
			P[m] = (P[m] as Vector3).lerp(C[m] + Vector3(0, 0, 0.35 * sin(_t * 13.0) if m == "mainD" else 0.0), s)
	var h := absf(sin(minf(_saut, 0.62) / 0.62 * PI))
	if _saut < 0.62:
		_ou.y -= h * 62.0
		_r.poser("fier", "saut", h * 0.55)


func _suivre(d: float) -> void:
	## la queue : une chaîne qui traîne derrière lui, puis qui se déploie en grand derrière le I
	var n := QUEUE.size()
	var o := _racine()
	if _chaine.size() != n:
		_chaine = PackedVector2Array()
		for i in n:
			_chaine.append(o + Vector2(i * 8.0, -i * 6.0))
	_chaine[0] = o
	var cote := 1.0 if _base.z.x <= 0.05 or _a > POSE else -1.0
	var pas := 0.40 * _u
	for i in range(1, n):
		var a := lerpf(0.15, -0.70 if _a > POSE else -1.85, float(i) / n) + 0.12 * sin(_t * 3.0 - i * 0.7)  # posé, elle part au large : le I reste un I
		var but := _chaine[i - 1] + Vector2(cos(a) * cote, sin(a)) * pas
		var p := _chaine[i].lerp(but, 1.0 - exp(-(20.0 - i * 1.4) * d))
		_chaine[i] = _chaine[i - 1] + (p - _chaine[i - 1]).limit_length(pas * 1.1)


func _racine() -> Vector2:
	## où la queue s'attache, dans le bas du dos
	var v := _base * Vector3(0, 0.75 - 1.6, -0.34) + Vector3(0, 1.6, 0)
	return _ou + Vector2(v.x * _tasse.x, -v.y * _tasse.y) * _u


func _courbe() -> PackedVector2Array:
	## la queue telle qu'on la voit : la chaîne, ou son grand déploiement, qui balance
	if _deploie <= 0.0:
		return _chaine
	var P := PackedVector2Array()
	var e := float(J.e)
	var o := _racine()
	var pied := _pt("pied")
	var n := QUEUE.size()
	for i in n:
		var q: Vector2 = pied + Vector2(QUEUE[i].x, -QUEUE[i].y) * e
		if i == 0:
			q = o
		var v := q - o
		var w := float(i) / n
		q = o + v.rotated(w * (0.050 * sin(_t * 1.7) + 0.022 * sin(_t * 2.9 + 1.0) + 0.06 * _joie * sin(_t * 9.0)))
		P.append(_chaine[i].lerp(q, ressort(clampf(_deploie * 1.3 - w * 0.3, 0.0, 1.0))))
	return P


# --- le dessin
func _chronometrer(devant: bool) -> void:
	var t0 := Time.get_ticks_usec()
	_peindre(devant)
	cout += Time.get_ticks_usec() - t0


func _peindre(devant: bool) -> void:
	var c := _face if devant else _fond
	if seul:
		if not devant:
			return
		var h := 0.16 * _u * absf(sin(minf(_saut, 0.6) / 0.6 * PI))
		_r.y = -1.72
		_r.angles["oreilleG"] = Vector3(0, 0, 0.05 * sin(_t * 1.7))
		var b := Basis.from_euler(Vector3(_regard.y * 0.10, _regard.x * 0.28, 0.035 * sin(_t * 0.9) - 0.04))
		var k := ressort((_t - 0.10) / 0.4)
		_r.dessiner(
			c,
			Transform2D(0.0, Vector2.ONE * _u, 0.0, Vector2(0, -h + (1.0 - k) * _u * 2.4)),
			Transform3D(b, Vector3.ZERO),
			5.5,
			4.0,
			"tete"
		)
		return
	if _a < 0.0:
		return
	var e := _ech()
	c.draw_set_transform_matrix(Transform2D(0.0, Vector2.ONE * e, 0.0, Vector2.ZERO))
	if _queue_devant == devant and _chaine:
		var l := PackedFloat32Array()
		for i in LARGEURS.size():
			var fin: float = LARGEURS[i] * float(J.e)
			var petite: float = LARGEURS[i] * 2.1 * _u
			l.append(lerpf(petite, fin, ressort(_deploie)))
		RenardPlie.queue(c, _courbe(), l, 13.0, 9.0)
	if _devant == devant:
		# il tourne autour de son ventre, pas de ses pieds
		var v := Vector3(0, 1.6, 0)
		var b := Transform3D(_base, v - _base * v)
		_r.dessiner(c, Transform2D(0.0, _tasse * _u, 0.0, _ou), b, 13.0, 9.0)
	if devant:
		for b in _bouts:
			var q := Transform2D(b[2], Vector2(1.0, cos(b[2] * 1.7)), 0.0, b[0])
			var f: float = b[6]
			var P := q * PackedVector2Array([Vector2(-f, -f * 0.5), Vector2(f, -f * 0.7), Vector2(f * 0.6, f * 0.7)])
			if Geometry2D.triangulate_polygon(P).size() > 0:
				c.draw_colored_polygon(P, Color(b[4], clampf(b[5] * 3.0, 0.0, 1.0)))


func _draw() -> void:
	if seul:
		return
	var e := Transform2D(0.0, Vector2.ONE * _ech(), 0.0, Vector2.ZERO)
	for q in J.pieces:
		var n: String = q.nom
		var t := Vector2(q.face[2], q.face[3])
		var piv := t * 0.5
		var ec := Vector2.ONE
		var dep := Vector2(0, _choc.get(n, [0.0])[0])
		var rot := 0.0
		if n.begins_with("t"):
			var i := n.substr(1).to_int()
			var p := (_t - 0.30 - i * 0.050) / 0.42
			ec = Vector2(maxf(ressort(p), 0.001), 1.0)  # chaque lettre s'ouvre comme un volet
			dep.y += -70.0 * (1.0 - clampf(p, 0.0, 1.0)) ** 2 + 5.0 * sin(_t * 1.7 - i * 0.55)
			rot = 0.018 * sin(_t * 1.3 - i * 0.7)
		elif n == "ruban":
			ec.x = maxf(ressort((_t - ARRIVEES.ruban) / 0.5), 0.001)
			dep.y += 3.0 * sin(_t * 1.1)
		elif n == "I":
			piv = Vector2(t.x * 0.5, t.y * 0.96)
			ec.y = maxf(ressort((_t - ARRIVEES.I) / 0.4), 0.001)
			rot = 0.00035 * _choc.get(n, [0.0, 0.0])[1]
		else:
			piv = Vector2(t.x * 0.05, t.y * 0.96)
			ec.x = maxf(ressort((_t - ARRIVEES[n]) / 0.5), 0.001)
			rot = 0.00016 * _choc.get(n, [0.0, 0.0])[1]
		if ec.x < 0.01 or ec.y < 0.01:
			continue
		draw_set_transform_matrix(e * Transform2D(rot, ec, 0.0, Vector2(q.x, q.y) + piv + dep) * Transform2D(0.0, -piv))
		draw_texture_rect_region(tx, Rect2(Vector2.ZERO, t), Papier.rect(q.fond))
		draw_texture_rect_region(tx, Rect2(Vector2.ZERO, t), Papier.rect(q.face))
	draw_set_transform_matrix(Transform2D.IDENTITY)
