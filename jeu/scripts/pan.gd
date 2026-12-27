class_name Pan extends Button
## Un bouton seul, taillé dans la même bande que le menu : il se retourne quand on le vise
var tx: Texture2D
var mot := ""
var fond := "papier"
var corps := 27.0
var long := 200.0
var _f := 0.0
var _pousse := 0.0


static func creer(s: String, f: Callable, rubans: Texture2D, couleur := "papier", c := 27.0) -> Pan:
	var b := Pan.new()
	b.tx = rubans
	b.fond = couleur
	b.corps = c
	b.set_meta("fr", s)
	b.add_to_group("traduit")
	b.retraduire()
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	muet(b)
	sonner(b, f)
	b.pressed.connect(func(): b._pousse = 1.0)
	return b


func retraduire() -> void:
	text = Langue.t(get_meta("fr"))
	mot = Langue.capitales(get_meta("fr"))
	long = Papier.ajuster(maxf(Papier.large(mot, corps) + 84.0, 220.0))
	custom_minimum_size = Vector2(long + 34.0, Papier.HAUT + 12.0)


static func muet(b: Button) -> void:
	## le bouton garde son texte pour le clavier et la lecture d'écran, mais ne dessine rien lui-même
	for q in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(q, StyleBoxEmpty.new())
	for q in [
		"font_color",
		"font_hover_color",
		"font_pressed_color",
		"font_hover_pressed_color",
		"font_focus_color",
		"font_disabled_color"
	]:
		b.add_theme_color_override(q, Color.TRANSPARENT)
	b.add_theme_font_size_override("font_size", 8)


static func sonner(b: Button, f: Callable) -> void:
	b.pressed.connect(
		func():
			Sons.jouer("valide", -6)
			f.call()
	)
	b.mouse_entered.connect(func(): b.grab_focus())
	b.focus_entered.connect(func(): Sons.jouer("page", -18, 1.3))


func _process(d: float) -> void:
	if not is_visible_in_tree():
		return
	_f = move_toward(_f, 1.0 if has_focus() else 0.0, d * 5.5)
	_pousse = move_toward(_pousse, 0.0, d * 6.0)
	queue_redraw()


func _draw() -> void:
	var g := _f * _f * (3.0 - 2.0 * _f)
	var tour := absf(cos(PI * g))
	var n := "roux" if g > 0.5 else fond
	var e := 1.0 + 0.03 * g - 0.05 * _pousse
	var m := Transform2D(0.0, Vector2(e, maxf(tour, 0.03) * e), 0.0, size * 0.5) * Transform2D(0.0, Vector2(-long * 0.5, 0))
	Papier.bande(self, tx, n, m, long, false, Color.WHITE.darkened(0.35 * (1.0 - tour)))
	Papier.ecrire(
		self,
		mot,
		m * Transform2D(0.0, Vector2((long - Papier.large(mot, corps)) * 0.5, corps * 0.5)),
		corps,
		"encre" if n == "papier" else "clair"
	)
