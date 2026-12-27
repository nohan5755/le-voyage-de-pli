class_name Drapeaux extends Control
## Le choix de la langue, en haut à droite de l'accueil : quatre petits drapeaux de papier. Celui de la langue du jeu est levé, son nom écrit dessous
const TAILLE := Vector2(104, 76)  # l'image, contour et ombre compris
const PAS := 100.0
var tx: Dictionary
var _b: Array[Button] = []
var _f := {}  # levé ou pas, de 0 à 1
var _pousse := {}
var _ou := -1.0  # où est la bande du nom


func _init(t: Dictionary) -> void:
	tx = t
	size = Vector2(PAS * Langue.TOUTES.size(), 136)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for i in Langue.TOUTES.size():
		var c: String = Langue.TOUTES[i]
		var b := Button.new()
		b.text = Langue.NOMS[c]
		b.position = Vector2(i * PAS, 0)
		b.size = Vector2(PAS, 84)
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		Pan.muet(b)
		b.pressed.connect(_choisir.bind(b, c))
		b.focus_entered.connect(func(): Sons.jouer("page", -18, 1.3))
		add_child(b)
		_b.append(b)


func _choisir(b: Button, c: String) -> void:
	_pousse[b] = 1.0
	Sons.jouer("valide", -6)
	if c != Langue.code:
		Jeu.parler(c)


func _vise() -> int:
	## le drapeau sous la souris, sinon celui du clavier, sinon la langue du jeu
	for i in _b.size():
		if _b[i].is_hovered():
			return i
	for i in _b.size():
		if _b[i].has_focus():
			return i
	return Langue.TOUTES.find(Langue.code)


func _process(d: float) -> void:
	if not is_visible_in_tree():
		return
	d = minf(d, 0.05)
	var v := _vise()
	for i in _b.size():
		var b := _b[i]
		var but := 1.0 if Langue.TOUTES[i] == Langue.code else (0.55 if i == v else 0.0)
		_f[b] = move_toward(_f.get(b, but), but, d / ThemePli.NET)
		_pousse[b] = move_toward(_pousse.get(b, 0.0), 0.0, d * 6.0)
	_ou = lerpf(_ou, v, 1.0 - exp(-18.0 * d)) if _ou >= 0.0 else float(v)
	queue_redraw()


func _draw() -> void:
	for i in _b.size():
		var b := _b[i]
		var f: float = _f.get(b, 0.0)
		var e: float = 0.84 + 0.16 * f - 0.05 * _pousse.get(b, 0.0)
		draw_set_transform(Vector2((i + 0.5) * PAS, 44.0 - 5.0 * f), -0.03 * f, Vector2(e, e))
		draw_texture_rect(tx["drapeau_" + Langue.TOUTES[i]], Rect2(-TAILLE * 0.5, TAILLE), false)
	draw_set_transform(Vector2.ZERO)
	var c: String = Langue.TOUTES[_vise()]
	var w := ThemePli.large(Langue.NOMS[c], 24) + 48.0
	var x := minf((_ou + 0.5) * PAS - w * 0.5, size.x - w)
	ThemePli.ruban(self, Rect2(x, 86, w, 42), "roux" if c == Langue.code else "nuit")
	ThemePli.ecrit(self, Vector2(x, 115), Langue.NOMS[c], 24, ThemePli.PAPIER, "Gras", HORIZONTAL_ALIGNMENT_CENTER, w)
