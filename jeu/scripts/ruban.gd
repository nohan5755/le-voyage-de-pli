class_name Ruban extends Control
## Le menu de l'accueil : une seule bande de courrier par avion, pliée en accordéon, un choix par pli.
## Elle se déplie à l'arrivée ; le choix visé se retourne sur son envers roux et l'avion de papier vient s'y poser
const PAS := 81.0
const CORPS := 30.0
const PENCHE := -0.028
var tx: Texture2D
var _t := 0.0
var _u := 0.0  # nombre de plis ouverts
var _f := {}  # retournement de chaque choix, 0 à 1
var _pousse := {}
var _avion := Vector2(-260, 40)
var _va := Vector2.ZERO


func _init(rubans: Texture2D) -> void:
	tx = rubans
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_to_group("traduit")


func ajouter(s: String, f: Callable) -> Button:
	var b := Button.new()
	b.set_meta("fr", s)
	_ecrire(b)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	Pan.muet(b)
	Pan.sonner(b, f)
	b.pressed.connect(func(): _pousse[b] = 1.0)
	add_child(b)
	return b


func _ecrire(b: Button) -> void:
	var s: String = b.get_meta("fr")
	b.text = Langue.t(s)
	b.set_meta("mot", Langue.capitales(s))
	b.set_meta("long", Papier.ajuster(maxf(Papier.large(b.get_meta("mot"), CORPS) + 118.0, 300.0)))


func retraduire() -> void:
	for b in get_children():
		_ecrire(b)


func rejouer(retard := 0.0) -> void:
	_u = -retard * 10.0
	_avion = Vector2(-300, 60)
	_va = Vector2.ZERO


func _choix() -> Array:
	return get_children().filter(func(b): return b.visible)


func _place(i: int, b: Button) -> Vector2:
	## milieu du bout gauche de la bande
	return Vector2([0.0, 26.0, 6.0, 34.0][i % 4] + 14.0 * _f.get(b, 0.0), 40.0 + i * PAS)


func _process(d: float) -> void:
	if not is_visible_in_tree():
		return
	d = minf(d, 0.05)
	_t += d
	_u += d * 10.0
	var l := _choix()
	var vise := -1
	for i in l.size():
		var b: Button = l[i]
		var p := _place(i, b)
		b.position = p + Vector2(0, -Papier.HAUT * 0.5 - 8.0)
		b.size = Vector2(b.get_meta("long") + 10.0, Papier.HAUT + 8.0)
		if b.has_focus():
			vise = i
		_f[b] = move_toward(_f.get(b, 0.0), 1.0 if b.has_focus() else 0.0, d * 5.5)
		_pousse[b] = move_toward(_pousse.get(b, 0.0), 0.0, d * 6.0)
	if vise >= 0 and _u > 2.0 * vise + 1.0:
		var but := _place(vise, l[vise]) + Vector2(-58.0 + 5.0 * sin(_t * 2.6), 3.0 + 4.0 * sin(_t * 1.9))
		_va = _va.lerp((but - _avion) * 9.0, 1.0 - exp(-12.0 * d))
		_avion += _va * d
	queue_redraw()


func _draw() -> void:
	var l := _choix()
	# l'envers, d'abord : il passe derrière, d'un pli à l'autre
	for i in l.size() - 1:
		var p := clampf(_u - (2.0 * i + 1.0), 0.0, 1.0)
		if p <= 0.02:
			continue
		var de: Vector2 = _bout(i, l[i])
		var a := _place(i + 1, l[i + 1])
		Papier.dos(self, tx, de.lerp(a, p), de, Color(0.80, 0.72, 0.76))
	for i in l.size():
		_pli(l[i], i, i == l.size() - 1)
	if _avion.x > -250:
		_dessiner_avion()


func _bout(i: int, b: Button) -> Vector2:
	return _place(i, b) + Vector2(b.get_meta("long"), 0).rotated(PENCHE)


func _pli(b: Button, i: int, fin: bool) -> void:
	var p := Enseigne.ressort(clampf(_u - 2.0 * i, 0.0, 1.0))
	if p <= 0.02:
		return
	var f: float = _f.get(b, 0.0)
	var g := f * f * (3.0 - 2.0 * f)
	var tour := absf(cos(PI * g))
	var roux := g > 0.5
	var e: float = 1.0 + 0.035 * g - 0.05 * _pousse.get(b, 0.0)
	var long: float = b.get_meta("long")
	var m := Transform2D(PENCHE, Vector2(p * e, maxf(tour, 0.03) * e), 0.0, _place(i, b))
	Papier.bande(self, tx, "roux" if roux else "papier", m, long, fin, Color.WHITE.darkened(0.35 * (1.0 - tour)))
	var mot: String = b.get_meta("mot")
	var x := (long - (30.0 if fin else 0.0) - Papier.large(mot, CORPS)) * 0.5
	var onde := func(k: int) -> Vector3: return Vector3(0, -3.2 * g * maxf(0.0, sin(_t * 5.0 - k * 0.55)), 0.0)
	Papier.ecrire(self, mot, m * Transform2D(0.0, Vector2(x, CORPS * 0.5)), CORPS, "clair" if roux else "encre", onde)


func _dessiner_avion() -> void:
	var r := Papier.rect(Papier.pieces().rubans.avion)
	var a := clampf(_va.y * 0.0011, -0.7, 0.7) + 0.06 * sin(_t * 2.6)
	var e := Vector2(0.44, 0.44)
	# trois traits de vent derrière lui
	for k in 3:
		var x := -52.0 - 15.0 * k - fmod(_t * 26.0, 15.0)
		var c := Color(1, 1, 1, 0.75 * (1.0 - (k * 15.0 + fmod(_t * 26.0, 15.0)) / 45.0))
		draw_set_transform(_avion, a)
		draw_line(
			Vector2(x, 5.0 + 3.0 * sin(x * 0.09 + _t * 3.0)),
			Vector2(x + 8.0, 5.0 + 3.0 * sin((x + 8.0) * 0.09 + _t * 3.0)),
			c,
			3.0,
			true
		)
	draw_set_transform(_avion, a, e)
	draw_texture_rect_region(tx, Rect2(-r.size * 0.5, r.size), r)
	draw_set_transform(Vector2.ZERO)
