class_name Generique extends CanvasLayer
## Le générique : des noms sur les bandes de papier du jeu, qui se déplient d'un côté puis de l'autre, et le titre à la fin
const TONS := ["roux", "lagon", "papier"]
var tx: Dictionary
var _c := Control.new()
var _l: Array = []  # [titre, sous-titre, côté, ton, âge, durée]
var _n := 0
var logo: Enseigne


func _init(t: Dictionary) -> void:
	tx = t
	layer = 40
	_c.set_anchors_preset(Control.PRESET_FULL_RECT)
	_c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_c.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_c.draw.connect(_dessine)
	add_child(_c)


func carton(titre: String, sous := "", cote := 0, duree := 2.6) -> void:
	## cote : -1 à gauche, 1 à droite, 0 au milieu
	_l.append([titre.to_upper(), Jeu.phrase(sous), cote, TONS[_n % 3], 0.0, duree])
	_n += 1


func titre(e := 1.0) -> void:
	logo = Enseigne.new(tx.titre)
	logo.size = Vector2(648, 648.0 * Papier.pieces().titre.taille[1] / Papier.pieces().titre.taille[0]) * e
	add_child(logo)
	logo.position = Vector2((_c.size.x - logo.size.x) * 0.5, _c.size.y * 0.42 - logo.size.y * 0.5)


func vider() -> void:
	_l = []
	if logo:
		logo.queue_free()
		logo = null
	_c.queue_redraw()


func _process(d: float) -> void:
	for q in _l:
		q[4] += d
	_l = _l.filter(func(q): return q[4] < q[5])
	_c.queue_redraw()


func _dessine() -> void:
	var S := _c.size
	for q in _l:
		var corps := 40.0
		var lm := Papier.large(q[0], corps)
		var l := Papier.ajuster(lm + 130.0)
		var a := ease(clampf(q[4] / 0.42, 0.0, 1.0), 0.28)
		var z := ease(clampf((q[5] - q[4]) / 0.32, 0.0, 1.0), 0.4)
		var x: float = [S.x * 0.075, (S.x - l) * 0.5, S.x * 0.925 - l][int(q[2]) + 1]
		var y := S.y * (0.70 if q[2] != 0 else (0.62 if not logo else 0.74))
		var ou := a * z
		var m := Transform2D(
			-0.022 * (1.0 if q[2] <= 0 else -1.0),
			Vector2(maxf(ou, 0.01), 1.18),
			0.0,
			Vector2(x + (0.0 if q[2] < 0 else (l * 0.5 if q[2] == 0 else l)) * (1.0 - ou), y)
		)
		Papier.bande(_c, tx.rubans, q[3], m, l)
		if ou > 0.55:
			var t: float = q[4]
			var saut := func(k: int) -> Vector3:
				return Vector3(
					0,
					(
						-26.0 * exp(-maxf(0.0, t - 0.22 - k * 0.028) * 9.0) * cos((t - 0.22 - k * 0.028) * 15.0)
						if t > 0.22 + k * 0.028
						else -9000.0
					),
					0
				)
			Papier.ecrire(
				_c,
				q[0],
				m * Transform2D(0.0, Vector2(1.0, 1.0 / 1.18), 0.0, Vector2((l - lm) * 0.5, 17.0)),
				corps,
				"encre" if q[3] == "papier" else "clair",
				saut
			)
		if q[1] != "":
			var f := Papier.police("Gras")
			var al := clampf((q[4] - 0.5) * 4.0, 0.0, 1.0) * z
			var y0 := y + 84.0 - 10.0 * (1.0 - al)
			for s: String in q[1].split("\n"):
				var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
				var o := Vector2(x + (l - w) * 0.5, y0)
				if q[2] < 0:
					o.x = maxf(o.x, S.x * 0.05)
				elif q[2] > 0:
					o.x = minf(o.x, S.x * 0.95 - w)
				_c.draw_string_outline(f, o, s, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, 14, Color(ThemePli.ENCRE, al))
				_c.draw_string(f, o, s, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(ThemePli.PAPIER, al))
				y0 += 44.0
