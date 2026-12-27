class_name Bulles extends Control
## Les bulles : papier dessiné à la main, texte qui naît avec la voix, mots qui tremblent, qui grossissent ou qui chuchotent
const PAP := ThemePli.PAPIER
const ENC := ThemePli.ENCRE
const COR := ThemePli.CORAIL
const GRI := ThemePli.DISCRET
const TEINTE := {
	"Pli": "f07c2a",
	"Cachet": "4c9a55",
	"Bernique": "3f74c9",
	"Zephyrine": "c4476b",
	"Toufik": "8a5a3c",
	"Lichen": "6d7f3a",
	"Puce": "8a5fd0",
	"Oscar": "c98a1b",
	"Aurore": "2c8fc0",
	"Girolle": "d9782a",
	"Tricotin": "a0408a",
	"Ficelle": "1b8c9c",
	"Seraphin": "7a4a9a",
	"Marron": "7a5a44",
	"Edredon": "3f8f8a",
	"Flanelle": "b0569a"
}
var police: Font
var gras: Font
var cam: Camera3D
var _l: Array = []  ## bulles vivantes ; la dernière est celle qui parle
var bandeau := {}  ## récit ou voix hors champ, en bas de l'image
var _t := 0.0
var basse := 0.0


class Bulle:
	var nom := ""
	var qui := ""
	var hum := "normal"
	var gl: Array = []
	var taille := Vector2.ZERO
	var suit: Callable  ## la tête, sans ses sauts : la bulle se place d'après elle
	var bout: Callable  ## la vraie tête : seule la pointe la suit
	var ancre := Vector2.INF
	var autres: Array = []
	var n := 0.0
	var age := 0.0
	var fin := -1.0
	var pos := Vector2.INF
	var cote := Vector2.ZERO
	var prete := false
	var choix := -1
	var rang := 0
	var attente := 0.0
	var bouche := 0.0
	var graine := 0
	var total := 0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func composer(texte: String, style: String, hum: String, lmax: float, corps := 33.0) -> Array:
	## range chaque lettre : [lettre, x, y, taille, style, rang] ; renvoie [lettres, largeur et hauteur]
	var base := corps * (0.92 if hum in ["murmure", "dort"] else (1.08 if hum == "effort" else 1.0))
	var gl := []
	var x := 0.0
	var y := 0.0
	var larg := 0.0
	var i := 0
	var hl := base * 1.24
	while i < texte.length():
		var j := i
		while j < texte.length() and texte[j] != " ":
			j += 1
		var lm := 0.0
		var mot := []
		for k in range(i, j):
			var s := style[k] if k < style.length() else "0"
			var t := base * (1.20 if s == "1" else (0.86 if s == "3" else 1.0))
			var f := gras if s == "1" else police
			var w := f.get_char_size(texte.unicode_at(k), int(t)).x
			mot.append([texte[k], lm, 0.0, t, s, k, w])
			lm += w
		# les signes doubles restent collés au mot qui les précède
		var seul := j - i <= 1 and i < texte.length() and texte[i] in "!?:;»"
		if x + lm > lmax and x > 0.0 and not seul:
			x = 0.0
			y += hl
		for g in mot:
			g[1] += x
			g[2] = y
			gl.append(g)
		x += lm
		larg = maxf(larg, x)
		x += police.get_char_size(32, int(base)).x
		i = j + 1
	return [gl, Vector2(larg, y + base)]


func dire(qui: String, nom: String, texte: String, style: String, hum: String, suit: Callable, autres: Array) -> Bulle:
	fermer()
	var B := Bulle.new()
	var c := composer(texte, style, hum, clampf(size.x * 0.34, 380.0, 560.0))
	B.gl = c[0]
	B.taille = c[1]
	B.qui = qui
	B.nom = nom
	B.hum = hum
	B.suit = suit
	B.autres = autres
	B.total = texte.length()
	B.graine = randi() % 1000
	_l.append(B)
	return B


func proposer(textes: Array, styles: Array, suit: Callable, autres: Array) -> void:
	fermer()
	for i in textes.size():
		var B := Bulle.new()
		var c := composer(textes[i], styles[i], "normal", 420.0, 30.0)
		B.gl = c[0]
		B.taille = c[1]
		B.qui = "Pli"
		B.nom = "Pli" if i == 0 else ""
		B.suit = suit
		B.autres = autres
		B.total = 999
		B.n = 999.0
		B.choix = 0
		B.rang = i
		B.age = -0.09 * i
		B.graine = i * 77
		_l.append(B)


func choisir(k: int) -> void:
	for b in _l:
		if b.choix >= 0 and b.fin < 0.0:
			b.choix = 1 if b.rang == k else 0


func fermer() -> void:
	for b in _l:
		if b.fin < 0.0:
			b.fin = 0.0


func _process(d: float) -> void:
	_t += d
	for b: Bulle in _l.duplicate():
		b.age += d
		if b.fin >= 0.0:
			b.fin += d
			if b.fin > 0.16:
				_l.erase(b)
	if bandeau:
		bandeau.age = bandeau.get("age", 0.0) + d
	if _l or bandeau or basse > 0.0:
		queue_redraw()
		visible = true
	elif visible:
		queue_redraw()
		visible = false


func _ecran(p: Vector3) -> Array:
	## point à l'écran, et s'il est devant la caméra
	var loc := cam.global_transform.affine_inverse() * p
	var k := size.x / maxf(get_viewport().get_visible_rect().size.x, 1.0)
	if loc.z > -0.15:
		return [Vector2(size.x * (0.5 + 0.9 * signf(loc.x)), size.y * 0.55), false]
	return [cam.unproject_position(p) * k, true]


func _placer(b: Bulle, r: Vector2) -> Vector2:
	## cherche la place libre la plus proche de la tête, sans couvrir un visage
	var e: Array = _ecran(b.suit.call())
	# un hochement ne déplace pas la bulle : l'ancre ne bouge que si la tête s'éloigne vraiment
	if not b.ancre.is_finite() or b.ancre.distance_to(e[0]) > 160.0:
		b.ancre = e[0]
	var ecart: Vector2 = e[0] - b.ancre
	b.ancre += ecart.limit_length(maxf(0.0, ecart.length() - 14.0))
	var p: Vector2 = b.ancre
	var S := size
	var haut := 40.0 + 84.0 * basse
	var bas := S.y - 40.0 - 118.0 * basse
	var tete := _rayon(b.suit.call())
	var mieux := Vector2.ZERO
	var choisi := Vector2.ZERO
	var note := 1e9
	var decale := Vector2(0, b.rang * (r.y + 20.0)) if b.choix >= 0 else Vector2.ZERO
	for q: Vector2 in [
		Vector2(0, -1),
		Vector2(0.75, -0.8),
		Vector2(-0.75, -0.8),
		Vector2(1, -0.1),
		Vector2(-1, -0.1),
		Vector2(0.8, 0.9),
		Vector2(-0.8, 0.9)
	]:
		var c := p + q * (r * 0.5 + Vector2(tete, tete) * 1.15 + Vector2(26, 34))
		c.x = clampf(c.x, r.x * 0.5 + 36.0, S.x - r.x * 0.5 - 36.0)
		c.y = clampf(c.y, haut + r.y * 0.5 + 30.0, bas - r.y * 0.5)
		var z := Rect2(c - r * 0.5, r).grow(12.0)
		var n := c.distance_to(p) * 0.4 + (0.0 if q == b.cote or b.cote == Vector2.ZERO else 420.0)
		for a in [b.suit] + b.autres:
			var f: Array = _ecran(a.call())
			if not f[1]:
				continue
			var rt := _rayon(a.call())
			var pr: Vector2 = Vector2(clampf(f[0].x, z.position.x, z.end.x), clampf(f[0].y, z.position.y, z.end.y))
			n += maxf(0.0, rt * 1.05 - pr.distance_to(f[0])) * 9.0
		if n < note:
			note = n
			mieux = c
			choisi = q
	b.cote = choisi
	return mieux + decale


func _rayon(p: Vector3) -> float:
	var l := maxf(0.4, p.distance_to(cam.global_position))
	return clampf(0.40 / (l * tan(deg_to_rad(cam.fov) * 0.5)) * size.y * 0.5, 14.0, size.y * 0.34)


func _remplir(P: PackedVector2Array, c: Vector2, coul: Color) -> void:
	## éventail depuis le centre : le fond reste plein même quand le contour hérissé se croise
	var pts := PackedVector2Array(P)
	pts.append(c)
	var idx := PackedInt32Array()
	var n := P.size()
	for i in n:
		idx.append_array([i, (i + 1) % n, n])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), idx, pts, PackedColorArray([coul]))


func _contour(r: Rect2, b: Bulle, but: Vector2, pointe: float) -> PackedVector2Array:
	## contour vivant : rond et souple, hérissé quand ça crie, tremblant quand ça a peur ; la pointe vise la tête
	var P := PackedVector2Array()
	var c := r.get_center()
	var cri := b.hum == "effort"
	var n := 88
	var dir := but - c
	var at := atan2(dir.y / r.size.y, dir.x / r.size.x)
	for i in n:
		var a := TAU * i / n - PI
		var u := Vector2(cos(a), sin(a))
		var h := r.size * 0.5
		var ex := pow(pow(absf(u.x), 5.0) + pow(absf(u.y), 5.0), -0.2)
		var p := Vector2(u.x * ex * h.x, u.y * ex * h.y)
		var no := Vector2(p.x / (h.x * h.x), p.y / (h.y * h.y)).normalized()
		var w := sin(a * 3.0 + _t * 1.7 + b.graine) * 1.6
		if cri:
			w = (9.0 if i % 4 < 2 else -1.0) + sin(floorf(_t * 9.0) * 3.0 + i * 1.7) * 2.5
		elif b.hum == "peur":
			w = sin(i * 1.9 + _t * 26.0) * 2.6
		elif b.hum == "joie":
			w = sin(a * 4.0 - _t * 3.0) * 2.8
		var da := absf(wrapf(a - at, -PI, PI))
		var q := c + p + no * w
		if da < 0.17 and pointe > 0.0 and not r.has_point(but):
			q = q.lerp(but, (1.0 - da / 0.17) * pointe)
		P.append(q)
	return P


func _draw() -> void:
	if not cam:
		return
	if bandeau and bandeau.get("gl"):
		_bandeau()
	for b: Bulle in _l:
		if b.age < 0.0:
			continue
		var marge := Vector2(34, 26)
		var r := b.taille + marge * 2.0
		r.x = maxf(r.x, 104.0)
		var but := _placer(b, r)
		if not b.pos.is_finite():
			b.pos = but
		b.pos = b.pos.lerp(but, 0.22) if b.pos.distance_to(but) < 260.0 else but
		var k := 1.0 - exp(-b.age * 13.0) * cos(b.age * 21.0)
		if b.fin >= 0.0:
			k = maxf(0.0, 1.0 - b.fin / 0.16)
		if k <= 0.02:
			continue
		var elu := b.choix == 1
		if b.choix >= 0:
			k *= 1.04 + 0.015 * sin(_t * 6.0) if elu else 0.93
		var t: Array = _ecran((b.bout if b.bout.is_valid() else b.suit).call())
		var tete: Vector2 = t[0]
		var dir := (b.pos - tete).normalized()
		var vise := tete + dir * _rayon(b.suit.call()) * 0.95 if t[1] else tete
		var k2 := k * (1.0 + 0.012 * b.bouche)
		var z := Rect2(b.pos - r * 0.5 * k2, r * k2)
		var C := _contour(z, b, vise, (0.86 if b.rang == 0 else 0.0) * minf(k, 1.0))
		var omb := PackedVector2Array()
		for p in C:
			omb.append(p + Vector2(5, 8))
		_remplir(omb, z.get_center() + Vector2(5, 8), Color(0.10, 0.06, 0.16, 0.28 * minf(k, 1.0)))
		_remplir(C, z.get_center(), PAP if not elu else ThemePli.OR)
		C.append(C[0])
		draw_polyline(C, ENC if b.hum != "murmure" else GRI, 5.0 if b.hum != "murmure" else 3.5, true)
		var o := b.pos - b.taille * 0.5 * k2
		if b.nom != "" and k > 0.5:
			_etiquette(b, z, k2)
		for g in b.gl:
			var a: float = b.n - float(g[5])
			if a <= 0.0:
				continue
			_lettre(g, o, k2, a, 1.0 if b.fin < 0.0 else k, Color(TEINTE.get(b.qui, "16869a")))
		if b.prete and b.fin < 0.0 and b.choix < 0:
			var q := z.end - Vector2(18, 8 + 4.0 * absf(sin(_t * 5.0)))
			draw_circle(q, 21.0, ENC, true, -1.0, true)
			draw_circle(q, 17.0, PAP, true, -1.0, true)
			draw_string(
				gras,
				q + Vector2(-20, 8),
				Jeu.touche("E").left(1 if not Jeu._ps else 3),
				HORIZONTAL_ALIGNMENT_CENTER,
				40,
				22 if not Jeu._ps else 15,
				ENC
			)
			if b.attente > 0.0:
				draw_arc(q, 19.0, -PI / 2, -PI / 2 + TAU * b.attente, 24, COR, 4.0, true)
		if elu:
			draw_string_outline(
				gras,
				Vector2(z.position.x - 30, b.pos.y + 11),
				Jeu.touche("E").left(3),
				HORIZONTAL_ALIGNMENT_CENTER,
				40,
				26 if not Jeu._ps else 17,
				9,
				ENC
			)
			draw_string(
				gras,
				Vector2(z.position.x - 30, b.pos.y + 11),
				Jeu.touche("E").left(3),
				HORIZONTAL_ALIGNMENT_CENTER,
				40,
				26 if not Jeu._ps else 17,
				PAP
			)


func _etiquette(b: Bulle, z: Rect2, k: float) -> void:
	## le nom, sur un bout de bande à la couleur de l'habitant
	var w := ThemePli.large(b.nom, 24) + 48.0
	draw_set_transform(z.position + Vector2(16, -26) * k, -0.035, Vector2.ONE * minf(k, 1.0))
	ThemePli.ruban(self, Rect2(0, 0, w, 42), "papier", false, Color(TEINTE.get(b.qui, "16869a")))
	ThemePli.ecrit(self, Vector2(0, 29), b.nom, 24, PAP, "Gras", HORIZONTAL_ALIGNMENT_CENTER, w)
	draw_set_transform(Vector2.ZERO)


func _lettre(g: Array, o: Vector2, k: float, a: float, al: float, teinte: Color, clair := false) -> void:
	var s: String = g[4]
	var f := gras if s == "1" else police
	var po := 1.0 + 0.9 * exp(-a * 0.55)
	var p := Vector2(g[1] + g[6] * 0.5, g[2] + g[3] * 0.72)
	var rot := 0.0
	var c := ENC if not clair else PAP
	match s:
		"1":
			c = teinte.darkened(0.12) if not clair else ThemePli.OR
			p.y += -5.0 * exp(-a * 0.10) * absf(sin(a * 0.45)) - 1.5 * sin(_t * 5.0 - g[1] * 0.03)
		"2":
			p += Vector2(sin(_t * 47.0 + g[5] * 2.1), cos(_t * 53.0 + g[5] * 3.7)) * 2.0
			rot = sin(_t * 31.0 + g[5]) * 0.05
			c = Color("5b3f96") if not clair else Color("d9c4ff")
		"3":
			c = GRI if not clair else Color(PAP, 0.75)
			p.y += 1.5 * sin(_t * 2.5 + g[5] * 0.5)
	c.a *= clampf(a * 0.5, 0.0, 1.0) * al
	draw_set_transform(o + p * k, rot, Vector2.ONE * k * po)
	draw_char(f, Vector2(-g[6] * 0.5, g[3] * 0.18), g[0], int(g[3]), c)
	draw_set_transform(Vector2.ZERO)


func recit(texte: String, style: String, nom := "", qui := "") -> void:
	var c := composer(texte, style, "normal", size.x * (0.88 if basse > 0.5 else 0.72), 33.0)
	bandeau = {"gl": c[0], "taille": c[1], "n": 0.0, "nom": nom, "qui": qui, "age": 0.0}


func _bandeau() -> void:
	## récit : papier de nuit en bas de l'image, ou directement dans la bande noire des cinématiques
	var B := bandeau
	var T: Vector2 = B.taille
	var y := size.y - 59.0 - T.y * 0.5 if basse > 0.5 else size.y - 70.0 - T.y
	var o := Vector2((size.x - T.x) * 0.5, y)
	var al := clampf(B.age * 6.0, 0, 1)
	if basse < 0.5:
		var r := Rect2(o - Vector2(44, 24), T + Vector2(88, 48))
		draw_set_transform(Vector2(size.x * 0.5, 0), 0.0, Vector2(maxf(ease(al, 0.4), 0.02), 1.0))
		ThemePli.feuille(self, Rect2(r.position - Vector2(size.x * 0.5, 0), r.size), 24.0, "nuit")
		draw_set_transform(Vector2.ZERO)
	for g in B.gl:
		var a: float = B.n - g[5]
		if a > 0.0:
			_lettre(g, o, 1.0, a, al, ThemePli.OR, true)
