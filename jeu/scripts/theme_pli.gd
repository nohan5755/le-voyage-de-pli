class_name ThemePli
## Le Grand Pli : couleurs, tailles, durées et formes de toute l'interface. Les règles sont dans ART_DIRECTION.md ; une valeur se change ici et là-bas
const PAPIER := Color("fff6e2")
const CREUX := Color("f3e2c0")
const KRAFT := Color("dcc7a4")
const ENCRE := Color("3a2433")
const DISCRET := Color("6f5a50")
const ROUX := Color("fb752c")
const LAGON := Color("2cb2c7")
const LAGON_ENCRE := Color("0f6d7e")  # le lagon, quand il écrit sur du papier
const NUIT := Color("2f4468")
const CORAIL := Color("e85a45")
const OR := Color("ffc53d")
const CIEL := Color("bfe6f3")
const OMBRE := Color(0.16, 0.06, 0.19, 0.25)
# tailles de texte, pour un écran de 1600 sur 900
const BANNIERE := 48
const BOUTON := 41
const RUBRIQUE := 34
const FORT := 26
const TEXTE := 23
const MENU := 22
# durées
const VIF := 0.09
const NET := 0.18
const AMPLE := 0.36
const PAGE := 0.5
const TRAIT := 5.0
## une bande : [papier, son revers]
const TONS := {
	"papier": [PAPIER, CREUX],
	"roux": [ROUX, Color("d9631b")],
	"lagon": [LAGON, Color("1b8ea3")],
	"nuit": [NUIT, Color("23324f")],
	"corail": [CORAIL, Color("c9432f")],
	"or": [OR, Color("eda51f")]
}


static func biais(h: float) -> float:
	return h * Papier.PENTE


static func contour(c: CanvasItem, P: PackedVector2Array, coul := ENCRE, ep := TRAIT) -> void:
	var L := PackedVector2Array(P)
	L.append(P[0])
	c.draw_polyline(L, coul, ep, true)
	for p in P:  # les coins, que le trait laisse ouverts
		c.draw_circle(p, ep * 0.5, coul, true, -1.0, true)


static func forme(c: CanvasItem, P: PackedVector2Array, coul: Color, ombre := 6.0) -> void:
	if ombre > 0.0:
		var B := PackedVector2Array()
		for p in P:
			B.append(p + Vector2(0, ombre))
		c.draw_colored_polygon(B, OMBRE)
	c.draw_colored_polygon(P, coul)
	contour(c, P)


static func ruban(c: CanvasItem, r: Rect2, ton := "papier", fin := false, teinte := Color.TRANSPARENT) -> void:
	## une bande aux bouts penchés ; fin : bout droit en queue d'aronde ; teinte : une couleur propre à un personnage
	if r.size.x < r.size.y * 0.8:
		return
	var p := biais(r.size.y)
	var o := r.position
	var w := r.size.x
	var h := r.size.y
	var P := PackedVector2Array([o, o + Vector2(w - p, 0), o + Vector2(w, h), o + Vector2(p, h)])
	if fin:
		P = PackedVector2Array([o, o + Vector2(w, 0), o + Vector2(w - h * 0.42, h * 0.5), o + Vector2(w, h), o + Vector2(p, h)])
	var B := PackedVector2Array()
	for q in P:
		B.append(q + Vector2(0, 6))
	c.draw_colored_polygon(B, OMBRE)
	c.draw_colored_polygon(P, teinte if teinte.a > 0.0 else TONS[ton][0])
	var e := maxf(7.0, h * 0.13)
	if ton == "papier" and teinte.a == 0.0:
		# le liseré du courrier par avion, un rouge, un bleu
		var n := int((w - p * 2.0 - 16.0) / 24.0)
		var pas := (w - p * 2.0 - 16.0) / maxi(n, 1)
		for i in n:
			for bas in 2:
				var x := o.x + 9.0 + i * pas + (p - biais(e) if bas else 0.0)
				var y := o.y + (h - e if bas else 0.0)
				c.draw_colored_polygon(
					PackedVector2Array(
						[Vector2(x, y), Vector2(x + 12, y), Vector2(x + 12 + biais(e), y + e), Vector2(x + biais(e), y + e)]
					),
					CORAIL if (i + bas) % 2 == 0 else Color("1f7fa8")
				)
	else:
		for y: float in [e, h - e]:
			c.draw_line(
				o + Vector2(y * Papier.PENTE, y),
				o + Vector2(w - (h - y) * Papier.PENTE if not fin else w - 8, y),
				Color(1, 0.88, 0.70, 0.75),
				2.5,
				true
			)
	contour(c, P)


static func feuille(c: CanvasItem, r: Rect2, coin := 26.0, ton := "papier") -> void:
	## une feuille, son coin droit rabattu
	var o := r.position
	var w := r.size.x
	var a := o + Vector2(w - coin, 0)
	var b := o + Vector2(w, coin)
	forme(c, PackedVector2Array([o, a, b, r.end, o + Vector2(0, r.size.y)]), TONS[ton][0])
	var T := PackedVector2Array([a, b, a + Vector2(0, coin)])
	c.draw_colored_polygon(T, TONS[ton][1])
	contour(c, T, ENCRE, 4.0)


static func ecrit(
	c: CanvasItem, p: Vector2, s: String, t: int, coul := ENCRE, f := "Gras", al := HORIZONTAL_ALIGNMENT_LEFT, l := -1.0
) -> void:
	## un texte clair porte toujours un contour d'encre
	s = Langue.t(s)
	var q := Papier.police(f)
	if coul.get_luminance() > 0.6:
		c.draw_string_outline(q, p, s, al, l, t, maxi(6, t / 4), Color(ENCRE, coul.a))
	c.draw_string(q, p, s, al, l, t, coul)


static func large(s: String, t: int, f := "Gras") -> float:
	return Papier.police(f).get_string_size(Langue.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, t).x


static func losange(c: CanvasItem, p: Vector2, r: float, ton: String, mot := "") -> void:
	## le repère d'une quête : or quand elle est en cours, lagon quand elle attend
	var P := PackedVector2Array([p + Vector2(0, -r), p + Vector2(r, 0), p + Vector2(0, r), p + Vector2(-r, 0)])
	c.draw_colored_polygon(P, TONS[ton][0])
	c.draw_colored_polygon(PackedVector2Array([P[0], P[1], P[2]]), Color(TONS[ton][1], 0.45))
	contour(c, P, ENCRE, 3.5)
	if mot != "":
		var t := 22 if mot.length() < 2 else 20
		ecrit(
			c, p + Vector2(-r, t * 0.36), mot, t, ENCRE if ton == "or" else PAPIER, "Gras", HORIZONTAL_ALIGNMENT_CENTER, r * 2.0
		)


static func jauge(c: CanvasItem, r: Rect2, v: float, crans := 3) -> void:
	ruban(c, r, "nuit")
	var h := r.size.y - 20.0
	var o := r.position + Vector2(10.0 + biais(10.0), 10.0)
	var w := r.size.x - 20.0 - biais(r.size.y) - biais(10.0)
	if v > 0.01:
		var l := w * v
		var P := PackedVector2Array([o, o + Vector2(l, 0), o + Vector2(l + biais(h), h), o + Vector2(biais(h), h)])
		c.draw_colored_polygon(P, CORAIL)
		c.draw_colored_polygon(
			PackedVector2Array(
				[o, o + Vector2(l, 0), o + Vector2(l + biais(h * 0.3), h * 0.3), o + Vector2(biais(h * 0.3), h * 0.3)]
			),
			Color("ff9a78")
		)
	for k in range(1, crans):
		var x := w * k / crans
		c.draw_line(o + Vector2(x, 0), o + Vector2(x + biais(h), h), ENCRE, 4.0, true)
