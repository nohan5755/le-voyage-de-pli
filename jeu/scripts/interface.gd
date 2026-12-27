class_name Interface extends CanvasLayer
## Le Grand Pli : l'affichage en jeu et le carnet, une lettre pliée en quatre. Couleurs, tailles et formes viennent de theme_pli.gd
signal nouvelle
signal continuer
signal retour_titre
const PAP := ThemePli.PAPIER
const ENC := ThemePli.ENCRE
const LAG := ThemePli.LAGON_ENCRE
const ORR := ThemePli.OR
const GRI := ThemePli.DISCRET
const ONGLETS := ["Carte", "Tournée", "Timbres", "Garde-robe", "Réglages"]
var police: FontVariation
var gras: FontVariation
var hud: Control
var bulles: Bulles
var joueur: Joueur
var cam: Camera3D
var source: Node
var tx := {}
var timbres := 0
var total := 0
var objectif := ""
var astuce := ""
var invite := ""
var invite2 := ""  ## ce que propose X, au-dessus de E
var dialogue := {}
var cine := {}
var marqueurs: Array = []
var minuteur := -1.0
var boss_vie := -1.0
var boss_nom := "Le Grand Cauchemar"
var boss_image := "p_cauchemar"
var _bv := 0.0
var cible_ecran := Vector2.INF
var _obj_t := 9.0
var _ast_t := 0.0
var _timb_t := 9.0
var _vie_t := 9.0
var _vie_vue := -1  # les cœurs affichés à l'image d'avant : un de moins, et il se brise
var _brises: Array = []  # [rang du cœur, son âge]
var _rappel: PackedStringArray = []
var _rap_t := 0.0
var _rap_d := 0.0
var _voile := 0.0
var _voile_but := 0.0
var _bans: Array = []
var _ban_t := 0.0
var _t := 0.0
var _aff := 0.0
var _cin := 0.0
var _hud := 0.0
var menu: Control  ## visible quand le carnet est ouvert ; la lettre, elle, finit de se replier après
var _pupitre: Control
var _ouv := 0.0  # la lettre dépliée, de 0 à 1
var _volet := 0.0  # la page qui tourne, de 1 à 0
var _ciel := {}
var _tb := {}  # les timbres : leur image, et la place de chacun
var livre: Control
var _lettre: Control
var _rabat: Control
var page: Control
var reglages: Control
var onglet := 0
var _onglets: Array[Button] = []
var accueil: Control
var logo: Enseigne
var drapeaux: Drapeaux
var _acc := 1.0
var _boutons: Ruban
var b_continuer: Button
var _cartons: Control
var _bs := {}
var titre_on := true
var _pied: HBoxContainer


func _ready() -> void:
	Jeu.commandes_changees.connect(_commandes)
	police = Papier.police("Texte")
	gras = Papier.police("Gras")
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS
	for d in ["res://interface", "res://interface/icones"]:
		for n in DirAccess.get_files_at(d):
			n = n.trim_suffix(".import")
			if n.ends_with(".png"):
				tx[n.get_basename()] = load(d + "/" + n)
	hud = _plein(Control.new())
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud)
	hud.draw.connect(_dessiner)
	bulles = Bulles.new()
	bulles.police = police
	bulles.gras = gras
	add_child(bulles)
	_carnet()
	_accueil()


func _plein(c: Control) -> Control:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	return c


func boite(n: String) -> StyleBoxTexture:
	## une feuille au coin rabattu, découpée en neuf
	if _bs.has(n):
		return _bs[n]
	var s := StyleBoxTexture.new()
	s.texture = tx[n]
	if n == "enveloppe":
		s.set_texture_margin_all(110)
		s.set_expand_margin_all(16)
	elif n == "timbre_filet":
		s.set_texture_margin_all(42)
		s.set_expand_margin_all(10)
	elif n == "touche":
		s.set_texture_margin_all(20)
		s.set_expand_margin_all(8)
	else:
		s.set_texture_margin_all(32)
		s.set_expand_margin_all(10)
		s.set_content_margin_all(8)
	_bs[n] = s
	return s


# --- ce que l'histoire demande d'afficher
func dire_objectif(s: String) -> void:
	if s != objectif:
		objectif = s
		_obj_t = 0.0


func dire_astuce(s: String) -> void:
	s = Jeu.sans_pave(s)
	if s != astuce:
		astuce = s
		_ast_t = 0.0


func dire_banniere(s: String, sous := "", sceau := "sceau") -> void:
	# deux fois la même annonce en attente : la plus récente suffit
	if _bans.size() > 1 and _bans[-1][0] == s:
		_bans[-1][1] = sous
		return
	_bans.append([s, Jeu.phrase(sous), sceau])
	if _bans.size() == 1:
		_ban_t = 0.0


var cible_touche := "clic droit"
var _chasse := [0, 0]
var _ch_t := 9.0


func montrer_chasse(n: int, but: int) -> void:
	_chasse = [n, but]
	_ch_t = 0.0


func gagner_timbre(n: int) -> void:
	timbres = n
	_timb_t = 0.0


func dire_rappel(s: String, duree: float) -> void:
	## un mot en bas de l'écran, qui reste un moment sans rien demander
	_rappel = Langue.t(s).split("\n")
	_rap_t = 0.0
	_rap_d = duree


func _coeur_brise(c: CanvasItem, i: int, t: float, dy: float) -> void:
	## le cœur perdu se fend, puis ses deux moitiés tombent jusqu'en bas de l'écran
	const FENTE := [
		Vector2(0.50, 0.0), Vector2(0.50, 0.30), Vector2(0.43, 0.43), Vector2(0.57, 0.56), Vector2(0.45, 0.69), Vector2(0.50, 0.82), Vector2(0.50, 1.0)
	]
	var o := Vector2(178 + i * 50, 54 + dy)
	var u := maxf(t - 0.24, 0.0)
	var h := c.get_viewport_rect().size.y
	var gros := 50.0 * (1.0 + 0.75 * sin(clampf(t / 0.30, 0.0, 1.0) * PI * 0.5))
	for s: float in [-1.0, 1.0]:
		var P := PackedVector2Array([Vector2(0.5 + 0.5 * s, 0.0)])
		for f: Vector2 in FENTE:
			P.append(f)
		P.append(Vector2(0.5 + 0.5 * s, 1.0))
		var ecart := 5.0 * minf(t / 0.16, 1.0) + 95.0 * u
		var p := o + Vector2(s * ecart, -110.0 * u + h * 1.9 * u * u)
		var Q := PackedVector2Array()
		for q in P:
			Q.append((q - Vector2(0.5, 0.5)) * gros)
		c.draw_set_transform(p, s * (0.10 * minf(t / 0.16, 1.0) + 2.4 * u))
		c.draw_colored_polygon(Q, Color.WHITE, P, tx["coeur"])
		c.draw_polyline(PackedVector2Array(Array(Q).slice(2, 7)), ENC, 3.0, true)
	c.draw_set_transform(Vector2.ZERO)


func voiler(b: float) -> void:
	_voile_but = b


func _process(d: float) -> void:
	_t += d
	_obj_t += d
	_ast_t += d
	_timb_t += d
	_ch_t += d
	_vie_t += d
	for q in _brises:
		q[1] += d
	_brises = _brises.filter(func(q): return q[1] < 1.2)
	if joueur:
		for i in range(joueur.vie, _vie_vue):
			_brises.append([i, 0.0])
		_vie_vue = joueur.vie
	if _rappel and _hud > 0.5:
		_rap_t += d
		if _rap_t > _rap_d:
			_rappel = []
	_ban_t += 0.0 if cine or dialogue or menu.visible else d
	_voile = move_toward(_voile, _voile_but, d * 3.2)
	_aff = move_toward(_aff, 1.0 if dialogue else 0.0, d * 5.0)
	_cin = move_toward(_cin, 1.0 if cine else 0.0, d * 2.4)
	_hud = move_toward(_hud, 0.0 if titre_on or cine or dialogue or menu.visible else 1.0, d * 4.0)
	_ouv = move_toward(_ouv, 1.0 if menu.visible else 0.0, d / (ThemePli.AMPLE if menu.visible else ThemePli.NET))
	_volet = move_toward(_volet, 0.0, d / ThemePli.PAGE)
	_bv = move_toward(_bv, boss_vie, d * 0.5)
	bulles.basse = _cin
	bulles.cam = cam
	if _bans and _ban_t > 3.8:
		_bans.pop_front()
		_ban_t = 0.0
	_acc = move_toward(_acc, 1.0 if titre_on else 0.0, d * 2.4)
	accueil.visible = _acc > 0.0
	accueil.modulate.a = _acc
	if accueil.visible:
		# à la sortie, le titre s'envole et la bande repart d'où elle vient
		var s := (1.0 - _acc) ** 2
		logo.position = Vector2(accueil.size.x * 0.04, accueil.size.y * 0.5 - 420.0 - s * 160.0) + logo.decalage()
		drapeaux.position = Vector2(accueil.size.x - drapeaux.size.x - 32.0, 26.0 - s * 160.0)
		_boutons.position = Vector2(accueil.size.x * 0.04 + 112.0 - s * 260.0, accueil.size.y * 0.5 + 96.0)
	_pupitre.visible = _ouv > 0.0
	if _pupitre.visible:
		page.queue_redraw()
		_lettre.queue_redraw()
		_rabat.queue_redraw()
		var k := minf(menu.size.x / 1560.0, menu.size.y / 1030.0)
		# la lettre s'ouvre depuis son pli du milieu
		var o := maxf(0.02, Enseigne.ressort(_ouv) if menu.visible else ease(_ouv, 2.0))
		livre.scale = Vector2(k * o, k)
		livre.position = (menu.size - Vector2(1500 * o, 1010) * k) * 0.5
	hud.queue_redraw()


# --- outils de dessin
func _tex(c: CanvasItem, n: String, p: Vector2, t: float, m := Color.WHITE, rot := 0.0, e := 1.0) -> void:
	c.draw_set_transform(p, rot, Vector2.ONE * e)
	c.draw_texture_rect(tx[n], Rect2(-t / 2, -t / 2, t, t), false, m)
	c.draw_set_transform(Vector2.ZERO)


func _box(c: CanvasItem, n: String, r: Rect2) -> void:
	c.draw_style_box(boite(n), r)


func _txt(
	c: CanvasItem, p: Vector2, s: String, t: int, col: Color, f: Font = null, al := HORIZONTAL_ALIGNMENT_LEFT, l := -1.0, ct := 0
) -> void:
	s = Langue.t(s)
	if f == null:
		f = police
	if ct > 0:
		c.draw_string_outline(f, p, s, al, l, t, ct, Color(ENC, col.a))
	c.draw_string(f, p, s, al, l, t, col)


func _plie(
	c: CanvasItem, p: Vector2, s: String, t: int, encre := "encre", al := HORIZONTAL_ALIGNMENT_LEFT, l := -1.0, ct := 0
) -> void:
	## un titre, en capitales de papier plié : la lettre, puis ses plis d'un autre ton
	s = Langue.t(s)
	var f := Papier.police("Titre")
	if ct > 0:
		c.draw_string_outline(f, p, s, al, l, t, ct, ENC)
	c.draw_string(f, p, s, al, l, t, Color(Papier.ENCRES[encre][0]))
	c.draw_string(Papier.police("Rabats"), p, s, al, l, t, Color(Papier.ENCRES[encre][1]))


func _bande(c: CanvasItem, ton: String, base: Vector2, mot: String, corps: float, l: float, fin := false, e := 1.0) -> void:
	## un mot en capitales sur la bande du menu ; base : le milieu du bout gauche
	var m := Transform2D(0.0, Vector2(e, e), 0.0, base)
	Papier.bande(c, tx.rubans, ton, m, l, fin)
	Papier.ecrire(
		c,
		mot,
		m * Transform2D(0.0, Vector2((l - (24.0 if fin else 0.0) - Papier.large(mot, corps)) * 0.5, corps * 0.5)),
		corps,
		"encre" if ton == "papier" else "clair"
	)


func _place(c: CanvasItem, p: Vector2, s: String, t: int, coul: Color, l: float, f := "Texte") -> void:
	## une ligne qui doit tenir dans l : trop longue, elle se serre un peu
	var w := ThemePli.large(s, t, f)
	if w > l:
		c.draw_set_transform(p, 0.0, Vector2(l / w, 1.0))
		ThemePli.ecrit(c, Vector2.ZERO, s, t, coul, f)
		c.draw_set_transform(Vector2.ZERO)
	else:
		ThemePli.ecrit(c, p, s, t, coul, f)


func _large(s: String, t: int, f: Font = null) -> float:
	return (f if f else police).get_string_size(Langue.t(s), HORIZONTAL_ALIGNMENT_LEFT, -1, t).x


func _touche(c: CanvasItem, p: Vector2, s: String) -> float:
	s = Jeu.touche(s)
	var w := maxf(38.0, _large(s, 20, gras) + 24.0)
	_box(c, "touche", Rect2(p, Vector2(w, 38)))
	_txt(c, p + Vector2(0, 26), s, 20, ENC, gras, HORIZONTAL_ALIGNMENT_CENTER, w)
	return w


func _dessiner() -> void:
	var S := hud.size
	var c := hud
	if _hud > 0.0 and joueur:
		c.draw_set_transform(Vector2.ZERO)
		var dy := -(1.0 - ease(_hud, 0.4)) * 190.0
		# Pli sur sa feuille, ses cœurs, et ce qu'il doit faire
		_box(c, "timbre_filet", Rect2(34, 28 + dy, 104, 112))
		c.draw_colored_polygon(
			PackedVector2Array(
				[
					Vector2(44, 38 + dy),
					Vector2(104, 38 + dy),
					Vector2(128, 62 + dy),
					Vector2(128, 130 + dy),
					Vector2(44, 130 + dy)
				]
			),
			ThemePli.CIEL
		)
		c.draw_texture_rect_region(tx.p_pli, Rect2(44, 44 + dy, 84, 86), Rect2(8, 0, 180, 184))
		for i in joueur.vie_max:
			var b := (
				1.0
				+ (0.45 * exp(-_vie_t * 6.0) if i == joueur.vie else 0.0)
				+ (0.09 * sin(_t * 7.0) if joueur.vie == 1 and i == 0 else 0.0)
			)
			_tex(c, "coeur" if i < joueur.vie else "coeur_vide", Vector2(178 + i * 50, 54 + dy), 50, Color.WHITE, 0, b)
		if objectif != "":
			var w := ThemePli.large(objectif, ThemePli.FORT) + 128
			var g := ease(clampf(_obj_t / ThemePli.AMPLE, 0, 1), 0.3)
			var r := Rect2(150, 88 + dy, maxf(w * g, 50.0), 56)
			ThemePli.ruban(c, r)
			_tex(c, "sceau", r.position + Vector2(46, 28), 50, Color.WHITE, 0, 1.0 + 0.5 * exp(-_obj_t * 5.0))
			if g > 0.96:
				ThemePli.ecrit(c, r.position + Vector2(82, 37), objectif, ThemePli.FORT)
		for q in _brises:
			_coeur_brise(c, q[0], q[1], dy)
		# les timbres
		var e := 1.0 + 0.45 * exp(-_timb_t * 7.0)
		var n := "%d / %d" % [timbres, total]
		var ln := ThemePli.large(n, 30) + 118
		_box(c, "etiq_papier", Rect2(S.x - 34 - ln, 32 + dy, ln, 70))
		_tex(c, "i_timbre", Vector2(S.x - ln + 8, 66 + dy), 74, Color.WHITE, -0.12, e)
		ThemePli.ecrit(c, Vector2(S.x - ln + 48, 78 + dy), n, 30)
		if _ch_t < 3.2:  # la chasse : où l'on en est du prochain timbre
			var a := ease(clampf(minf(_ch_t * 5.0, (3.2 - _ch_t) * 3.0), 0, 1), 0.4)
			var r := Rect2(S.x - 214 + (1 - a) * 240, 122 + dy, 180, 52)
			ThemePli.ruban(c, r, "nuit")
			_tex(c, "p_grognon", r.position + Vector2(38, 22), 56, Color.WHITE, 0.0, 1.0 + 0.4 * exp(-_ch_t * 8.0))
			ThemePli.ecrit(
				c, r.position + Vector2(70, 35), ("%d / %d" % _chasse) if _chasse[1] > 0 else str(_chasse[0]), ThemePli.FORT, PAP
			)
		_reperes(S)
		if minuteur >= 0.0:
			var ro := minuteur < 10.0
			var r := Rect2(S.x / 2 - 105, 32, 210, 66)
			ThemePli.ruban(c, r, "corail" if ro else "papier")
			var ve: bool = source.veillee.en
			if ve:
				# à la veillée, trois lunes à garder
				for k in 3:
					_lune(c, r.position + Vector2(55 + 50 * k, 92), 19.0, k < source.veillee.lunes(source.veillee.temps))
			else:
				_tex(
					c,
					"i_galette" if source._chrono >= 0.0 else ("i_anneau" if source.courses.en != "" else "i_colis"),
					r.position + Vector2(32, 30),
					84,
					Color.WHITE,
					0.05 * sin(_t * 9.0)
				)
			ThemePli.ecrit(
				c,
				r.position + Vector2(16 if ve else 66, 45),
				"%d s" % ceili(minuteur),
				36,
				PAP if ro else ENC,
				"Gras",
				HORIZONTAL_ALIGNMENT_CENTER,
				178 if ve else 128
			)
		if boss_vie >= 0.0:
			var w := 640.0
			var r := Rect2((S.x - w) / 2, S.y - 84, w, 46)
			_plie(c, r.position + Vector2(40, -14), boss_nom, 34, "clair", HORIZONTAL_ALIGNMENT_CENTER, w - 40, 9)
			ThemePli.jauge(c, r, _bv)
			var q := Rect2(r.position + Vector2(-84, -62), Vector2(108, 112))
			_box(c, "timbre_filet", q)
			c.draw_colored_polygon(
				PackedVector2Array(
					[
						q.position + Vector2(10, 10),
						q.position + Vector2(70, 10),
						q.position + Vector2(98, 38),
						q.end - Vector2(10, 10),
						q.position + Vector2(10, 102)
					]
				),
				Color("d9c4f0")
			)
			c.draw_texture_rect(tx[boss_image], Rect2(q.position + Vector2(9, 12), Vector2(90, 90)), false)
		if astuce != "":
			var al := ease(clampf(_ast_t / ThemePli.AMPLE, 0, 1), 0.3)
			var parts := astuce.split("|")
			var w := 72.0
			var bas := 92.0 if boss_vie < 0.0 else 226.0
			for k in parts.size():
				w += (maxf(38.0, _large(Jeu.touche(parts[k]), 20, gras) + 24.0) if k % 2 == 0 else _large(parts[k], 24)) + 14
			var r := Rect2((S.x - w) * 0.5, S.y - bas + (1 - al) * 120, w, 62)
			ThemePli.ruban(c, r, "nuit")
			var x := r.position.x + 42
			for k in parts.size():
				if k % 2 == 0:
					x += _touche(c, Vector2(x, r.position.y + 12), parts[k]) + 14
				else:
					_txt(c, Vector2(x, r.position.y + 40), parts[k], 24, PAP)
					x += _large(parts[k], 24) + 14
		if _rappel:
			var a := ease(clampf(minf(_rap_t / ThemePli.AMPLE, (_rap_d - _rap_t) / ThemePli.NET), 0, 1), 0.3)
			var w := 0.0
			for s in _rappel:
				w = maxf(w, ThemePli.large(s, ThemePli.FORT))
			var h := 40.0 + 36.0 * _rappel.size()
			var r := Rect2((S.x - w) * 0.5 - 40, S.y - 32 - h - (78.0 if astuce != "" else 0.0) + (1 - a) * (h + 60), w + 80, h)
			ThemePli.feuille(c, r, 18.0, "nuit")
			for k in _rappel.size():
				ThemePli.ecrit(
					c, r.position + Vector2(0, 46 + 36 * k), _rappel[k], ThemePli.FORT, PAP, "Gras", HORIZONTAL_ALIGNMENT_CENTER, r.size.x
				)
		if invite2 != "":
			var lt := maxf(38.0, _large(Jeu.touche("X"), 20, gras) + 24.0)
			var w := _large(invite2, ThemePli.FORT, gras) + 92 + lt
			var r := Rect2((S.x - w) * 0.5, S.y * 0.68 + 3 * sin(_t * 4.0 + 0.6) + (74.0 if invite != "" else 0.0), w, 62)
			ThemePli.ruban(c, r)
			_touche(c, r.position + Vector2(32, 12), "X")
			ThemePli.ecrit(c, r.position + Vector2(46 + lt, 40), invite2, ThemePli.FORT)
		if invite != "":
			var lt := maxf(38.0, _large(Jeu.touche("E"), 20, gras) + 24.0)
			var w := _large(invite, ThemePli.FORT, gras) + 92 + lt
			var r := Rect2((S.x - w) * 0.5, S.y * 0.68 + 3 * sin(_t * 4.0), w, 62)
			ThemePli.ruban(c, r, "lagon")
			_touche(c, r.position + Vector2(32, 12), "E")
			ThemePli.ecrit(c, r.position + Vector2(46 + lt, 40), invite, ThemePli.FORT, PAP)
		if cible_ecran.is_finite():
			var p := cible_ecran
			var k := 27.0 + 3.0 * sin(_t * 6.0)
			for i in 4:
				var a := i * PI / 2 + _t * 1.2
				c.draw_arc(p, k, a, a + 0.95, 10, ENC, 9.0, true)
				c.draw_arc(p, k, a, a + 0.95, 10, ORR, 5.0, true)
			var m := Jeu.touche(cible_touche)
			var lm := maxf(_large(m, 22, gras) + 52.0, 76.0)
			ThemePli.ruban(c, Rect2(p + Vector2(-lm * 0.5, 42), Vector2(lm, 42)), "nuit")
			ThemePli.ecrit(c, p + Vector2(-lm * 0.5, 71), m, 22, PAP, "Gras", HORIZONTAL_ALIGNMENT_CENTER, lm)
	if _bans and not cine and not dialogue and not menu.visible:
		var B: Array = _bans[0]
		var ou := ease(clampf(_ban_t / ThemePli.AMPLE, 0, 1), 0.25)
		var s := clampf((3.8 - _ban_t) / ThemePli.NET, 0, 1)
		var lt := _large(B[0], ThemePli.BANNIERE, Papier.police("Titre"))
		var w := lt + 250.0
		var y := S.y * 0.18
		var o := maxf(ou * ease(s, 0.5), 0.01)
		# la bande se déplie depuis son milieu, et se replie pareil
		c.draw_set_transform(Vector2(S.x / 2, y), 0, Vector2(o, 1))
		if B[1] != "":
			var ls := ThemePli.large(B[1], ThemePli.FORT) + 90.0
			ThemePli.ruban(c, Rect2(-ls * 0.5 + 40, 82, ls, 52), "nuit")
			ThemePli.ecrit(c, Vector2(-ls * 0.5 + 40, 117), B[1], ThemePli.FORT, PAP, "Gras", HORIZONTAL_ALIGNMENT_CENTER, ls)
		ThemePli.ruban(c, Rect2(-w * 0.5, 0, w, 92))
		_plie(c, Vector2(-w * 0.5 + 160, 63), B[0], ThemePli.BANNIERE)
		c.draw_set_transform(Vector2.ZERO)
		if _ban_t > 0.3 and s > 0.0:
			var z := (1.0 + 2.2 * exp(-(_ban_t - 0.3) * 14.0)) * ease(s, 0.5)
			_tex(
				c,
				String(B[2]).replace("sceau", "cire"),  # les grandes annonces gardent leur cachet de cire
				Vector2(S.x * 0.5 - (w * 0.5 - 92.0) * o, y + 44),
				112,
				Color(1, 1, 1, clampf((_ban_t - 0.3) * 8.0, 0, 1)),
				-0.12,
				z
			)
	if _cin > 0.0:
		var h := 118.0 * ease(_cin, 0.4)
		c.draw_rect(Rect2(0, 0, S.x, h * 0.72), ThemePli.TONS.nuit[1].darkened(0.35))
		c.draw_rect(Rect2(0, S.y - h, S.x, h), ThemePli.TONS.nuit[1].darkened(0.35))
		if cine.has("tenue"):
			_garder_pour_passer(c, S)
		elif cine.get("passe", 0.0) > 0.0:
			var al := clampf(cine.passe * 3.0, 0, 1)
			var w := _large("passer", 24, gras) + 28 + maxf(38.0, _large(Jeu.touche("E"), 20, gras) + 24.0)
			_txt(c, Vector2(S.x - 58 - _large("passer", 24, gras) + 18, S.y - 38), "passer", 24, Color(PAP, al), gras)
			_touche(c, Vector2(S.x - 40 - w, S.y - 65), "E") if al > 0.5 else null
	if _voile > 0.0:
		var R := S.length() * 0.56
		c.draw_arc(S * 0.5, R - R * _voile * 0.5, 0, TAU, 96, Color("fff3dc"), R * _voile + 1.0, true)
		(
			_tex(c, "cire", S * 0.5, 190, Color(1, 1, 1, clampf(_voile * 6 - 5, 0, 1)), 0.2 * sin(_t * 3.0))
			if _voile > 0.83
			else null
		)


func _garder_pour_passer(c: CanvasItem, S: Vector2) -> void:
	## la fête finale : la touche, ce qu'elle fait, et le temps qu'il reste à la garder
	var t: float = cine.tenue
	var al := maxf(clampf(cine.get("passe", 0.0) * 3.0, 0, 1), 1.0 if t > 0.0 else 0.0)
	if al < 0.5:
		return
	var mot := "Cinématique finale. Voulez-vous vraiment la passer ?" if cine.get("sur", false) else "garder pour passer"
	var lt := maxf(38.0, _large(Jeu.touche("E"), 20, gras) + 24.0)
	var w := _large(mot, 24, gras) + lt + 92.0
	var r := Rect2(S.x - 32 - w, 118.0 * 0.72 + 24.0, w, 62)
	ThemePli.ruban(c, r, "nuit")
	_touche(c, r.position + Vector2(32, 12), "E")
	_txt(c, r.position + Vector2(46 + lt, 40), mot, 24, PAP, gras)
	if t > 0.0:
		ThemePli.jauge(c, Rect2(r.position + Vector2(10, 70), Vector2(w - 10, 34)), t, 5)


func _reperes(S: Vector2) -> void:
	if not cam:
		return
	for m in marqueurs:
		var p: Vector3 = m.p
		var dist := p.distance_to(joueur.global_position)
		if dist < 5.0:
			continue
		var loc := cam.global_transform.affine_inverse() * p
		var e := cam.unproject_position(p) if loc.z < -0.1 else Vector2(S.x / 2 + loc.x * 900.0, S.y + 200.0)
		var z := Rect2(70, 170, S.x - 140, S.y - 330)
		var dedans := loc.z < -0.1 and z.has_point(e)
		var q := e
		if not dedans:
			var o := z.get_center()
			var v := e - o
			var k := minf(z.size.x / 2 / maxf(absf(v.x), 1), z.size.y / 2 / maxf(absf(v.y), 1))
			q = o + v * minf(k, 1.0)
			_tex(hud, "fleche", q + v.normalized() * 38, 30, Color.WHITE, v.angle() + PI / 2)
		_tex(
			hud,
			m.get("icone", "sceau"),
			q,
			52 if m.get("icone", "sceau").begins_with("sceau") else 60,
			Color(1, 1, 1, clampf((dist - 5.0) * 0.25, 0.0, 0.95))
		)
		ThemePli.ecrit(hud, q + Vector2(-50, 48), "%d m" % dist, ThemePli.MENU, PAP, "Gras", HORIZONTAL_ALIGNMENT_CENTER, 100)


# --- textes et réglages
func _etiquette(s: String, t: int, c: Color, f: Font = null) -> Label:
	var l := Label.new()
	Langue.poser(l, s)
	l.add_theme_font_override("font", f if f else police)
	l.add_theme_font_size_override("font_size", t)
	l.add_theme_color_override("font_color", c)
	return l


func _ligne(v: VBoxContainer, s: String, c: Control) -> void:
	var h := HBoxContainer.new()
	var l := _etiquette(s, ThemePli.FORT, ENC)
	l.custom_minimum_size = Vector2(340, 46)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(l)
	c.focus_mode = Control.FOCUS_ALL if Jeu.manette else Control.FOCUS_NONE
	c.add_to_group("reglable")
	c.focus_entered.connect(func(): l.add_theme_color_override("font_color", ThemePli.TONS.corail[1]))
	c.focus_exited.connect(func(): l.add_theme_color_override("font_color", ENC))
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(c)
	v.add_child(h)


func _curseur(a: float, b: float, v: float, f: Callable) -> HSlider:
	var s := HSlider.new()
	s.min_value = a
	s.max_value = b
	s.step = 0.05
	s.value = v
	s.value_changed.connect(f)
	s.add_theme_stylebox_override("focus", _cadre())
	s.custom_minimum_size = Vector2(270, 44)
	for n in ["grabber", "grabber_highlight", "grabber_disabled"]:
		s.add_theme_icon_override(n, tx.poignee)
	for q in [["slider", ThemePli.KRAFT], ["grabber_area", ThemePli.LAGON], ["grabber_area_highlight", ThemePli.LAGON]]:
		var x := StyleBoxFlat.new()
		x.bg_color = q[1]
		x.skew = Vector2(-0.25, 0)
		x.border_color = ENC
		x.set_border_width_all(3)
		x.content_margin_top = 9
		x.content_margin_bottom = 9
		s.add_theme_stylebox_override(q[0], x)
	return s


func _cadre() -> StyleBoxFlat:
	## ce que vise la manette, ou la touche Tab
	var s := StyleBoxFlat.new()
	s.draw_center = false
	s.border_color = ThemePli.CORAIL
	s.set_border_width_all(4)
	s.set_expand_margin_all(4)
	return s


func _coche(v: bool, f: Callable) -> Button:
	## un volet de papier qui glisse, et montre une coche quand c'est oui
	var b := Button.new()
	b.toggle_mode = true
	b.button_pressed = v
	b.custom_minimum_size = Vector2(98, 54)
	for q in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		b.add_theme_stylebox_override(q, StyleBoxEmpty.new())
	b.add_theme_stylebox_override("focus", _cadre())
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.set_meta("x", 1.0 if v else 0.0)
	b.draw.connect(
		func():
			var x: float = b.get_meta("x")
			var o := Vector2(3, 5)
			var P := func(a: float, l: float) -> PackedVector2Array:
				return PackedVector2Array(
					[o + Vector2(a, 0), o + Vector2(a + l, 0), o + Vector2(a + l + 10, 40), o + Vector2(a + 10, 40)]
				)
			ThemePli.forme(b, P.call(0.0, 80.0), ThemePli.KRAFT.lerp(ThemePli.LAGON, x), 0.0)
			ThemePli.forme(b, P.call(44.0 * x, 36.0), Color.WHITE if b.is_hovered() else PAP, 0.0)
			if x > 0.5:
				b.draw_polyline(
					PackedVector2Array(
						[o + Vector2(44 * x + 14, 20), o + Vector2(44 * x + 21, 28), o + Vector2(44 * x + 31, 12)]
					),
					ENC,
					5.0,
					true
				)
	)
	b.toggled.connect(
		func(x: bool):
			var t := b.create_tween()
			t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			t.tween_method(
				func(q: float):
					b.set_meta("x", q)
					b.queue_redraw(),
				float(b.get_meta("x")),
				1.0 if x else 0.0,
				ThemePli.NET
			)
			Sons.jouer("valide", -8)
			f.call(x)
	)
	return b


func _reglages(l := 640) -> Control:
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = l
	v.add_theme_constant_override("separation", 3)
	# chaque réglage porte le nom de sa variable dans jeu.gd
	for q in [
		["Volume général", "volume", 0.0, 1.0],
		["Musique", "musique", 0.0, 1.0],
		["Voix des habitants", "voix", 0.0, 1.0],
		["Sensibilité de la caméra", "sensibilite", 0.2, 3.0]
	]:
		_ligne(v, q[0], _curseur(q[2], q[3], Jeu.get(q[1]), _regler.bind(q[1])))
	for q in [
		["Dialogues qui s'enchaînent", "auto"],
		["Inverser haut et bas", "inverser"],
		["Plein écran", "plein"],
		["Mode performance", "leger"]
	]:
		_ligne(v, q[0], _coche(Jeu.get(q[1]), _regler.bind(q[1])))
	_ligne(v, "Touches de déplacement", _lettres())
	return v


func _lettres() -> Button:
	## les lettres qui font bouger Pli, telles qu'elles sont écrites sur le clavier du joueur ; un clic passe de l'un à l'autre
	var b := Button.new()
	b.custom_minimum_size = Vector2(206, 54)
	for q in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(q, StyleBoxEmpty.new())
	b.add_theme_stylebox_override("focus", _cadre())
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.draw.connect(
		func():
			var L := ["Z", "Q", "S", "D"] if Jeu.clavier == "azerty" else ["W", "A", "S", "D"]
			for i in 4:
				var r := Rect2(3 + i * 50, 7 + (2 if b.button_pressed or b.is_pressed() else 0), 42, 38)
				_box(b, "touche", r)
				_txt(b, r.position + Vector2(0, 26), L[i], 20, ENC, gras, HORIZONTAL_ALIGNMENT_CENTER, 42)
	)
	b.pressed.connect(
		func():
			_regler("qwerty" if Jeu.clavier == "azerty" else "azerty", "clavier")
			Sons.jouer("valide", -8)
			b.queue_redraw()
	)
	Jeu.langue_changee.connect(b.queue_redraw)
	return b


func _regler(valeur: Variant, nom: String) -> void:
	Jeu.set(nom, valeur)
	Jeu.enregistrer()


# --- écran d'accueil
func _accueil() -> void:
	accueil = _plein(Control.new())
	add_child(accueil)
	logo = Enseigne.new(Enseigne.image())
	logo.size = logo.format()
	Jeu.langue_changee.connect(logo.parler)
	accueil.add_child(logo)
	_boutons = Ruban.new(tx.rubans)
	accueil.add_child(_boutons)
	b_continuer = _boutons.ajouter("Continuer", func(): continuer.emit())
	_boutons.ajouter("Nouvelle partie", _nouvelle)
	_boutons.ajouter("Réglages", func(): _carton(true))
	_boutons.ajouter("Quitter", func(): get_tree().quit())
	_boutons.rejouer(0.95)
	drapeaux = Drapeaux.new(tx)
	accueil.add_child(drapeaux)
	_cartons = _plein(CenterContainer.new())
	_cartons.visible = false
	accueil.add_child(_cartons)


func _vider(n: Node) -> void:
	for x in n.get_children():
		n.remove_child(x)
		x.queue_free()


func pan(s: String, f: Callable, couleur := "papier") -> Pan:
	return Pan.creer(s, f, tx.rubans, couleur)


func _panneau(t: String, ou: Control = null) -> VBoxContainer:
	## ou : le support ; sans rien, celui de l'écran titre, dont le logo et le menu s'effacent
	var titre := ou == null
	ou = _cartons if titre else ou
	_vider(ou)
	var p := PanelContainer.new()
	var s := boite("enveloppe").duplicate()
	s.set_content_margin_all(60)
	s.content_margin_top = 92
	p.add_theme_stylebox_override("panel", s)
	ou.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	p.add_child(v)
	# le titre est écrit sur une bande qui déborde de l'enveloppe, le renard regarde par-dessus
	var e := Control.new()
	e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	e.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	p.add_child(e)
	var mot := Langue.capitales(t)
	var l := Papier.ajuster(Papier.large(mot, 30.0) + 120.0)
	Enseigne.guetteur(tx.titre, p, 0.66, l + 36.0)
	e.draw.connect(
		func():
			var o := Vector2(-28.0, -92.0)
			Papier.bande(e, tx.rubans, "roux", Transform2D(-0.02, o + Vector2(0, l * 0.01)), l)
			Papier.ecrire(
				e, mot, Transform2D(-0.02, o + Vector2((l - Papier.large(mot, 30.0)) * 0.5, 15.0 + l * 0.005)), 30.0, "clair"
			)
	)
	# la feuille se déplie
	p.resized.connect(func(): p.pivot_offset = p.size * 0.5)
	p.scale = Vector2(0.05, 1.0)
	p.create_tween().tween_property(p, "scale", Vector2.ONE, ThemePli.AMPLE).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	ou.visible = true
	if titre:
		_boutons.visible = false
		logo.visible = false
		drapeaux.visible = false
	return v


# --- pendant la partie : une lettre à lire, un nom à écrire
var _pli: Control  ## le voile et la feuille du moment


func _deplier(t: String) -> VBoxContainer:
	_pli = _plein(Control.new())
	add_child(_pli)
	var f := ColorRect.new()
	f.color = Color(ThemePli.TONS.nuit[1], 0.45)
	_plein(f)
	_pli.add_child(f)
	var c := _plein(CenterContainer.new())
	_pli.add_child(c)
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Sons.jouer("carnet", -6, 1.1)
	return _panneau(t, c)


func _replier() -> void:
	_pli.queue_free()
	_pli = null
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Sons.jouer("page", -7)


signal _repondu(s: String)


func lire_mot(titre: String, texte: String, de: String, portrait: String) -> void:
	var v := _deplier(titre)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 40)
	v.add_child(h)
	var l := _etiquette(texte, ThemePli.FORT, ENC, police)
	l.add_theme_constant_override("line_spacing", 12)
	h.add_child(l)
	var d := VBoxContainer.new()
	d.alignment = BoxContainer.ALIGNMENT_END
	h.add_child(d)
	var i := TextureRect.new()
	i.texture = tx[portrait]
	i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	i.custom_minimum_size = Vector2(150, 150)
	i.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	d.add_child(i)
	var n := _etiquette(de, ThemePli.TEXTE, LAG, gras)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.add_child(n)
	var b := pan("D'accord !", func(): _repondu.emit(""), "lagon")
	v.add_child(b)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.grab_focus()
	await _repondu
	_replier()


func demander_nom(titre: String, idees: Array) -> String:
	## un nom, douze lettres au plus ; vide si on renonce
	var v := _deplier(titre)
	var e := LineEdit.new()
	e.max_length = 12
	e.placeholder_text = Langue.t("Écris son nom")
	e.alignment = HORIZONTAL_ALIGNMENT_CENTER
	e.custom_minimum_size = Vector2(560, 74)
	e.add_theme_font_override("font", gras)
	e.add_theme_font_size_override("font_size", ThemePli.MENU + 14)
	e.add_theme_color_override("font_color", ENC)
	e.add_theme_color_override("font_placeholder_color", Color(GRI, 0.75))
	e.add_theme_color_override("caret_color", ThemePli.CORAIL)
	e.add_theme_color_override("selection_color", Color(ThemePli.OR, 0.6))
	e.add_theme_constant_override("caret_width", 4)
	for k in ["normal", "focus"]:
		var s := StyleBoxFlat.new()
		s.bg_color = Color.WHITE
		s.border_color = ENC if k == "normal" else ThemePli.LAGON
		s.set_border_width_all(4)
		s.set_content_margin_all(12)
		e.add_theme_stylebox_override(k, s)
	v.add_child(e)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 34)
	v.add_child(h)
	var idee := func():
		e.text = idees.map(func(x): return Langue.t(x)).filter(func(x): return x != e.text).pick_random()
		e.caret_column = e.text.length()
	h.add_child(pan("Une idée", idee))
	var ok := func():
		if e.text.strip_edges() != "":
			_repondu.emit(e.text.strip_edges())
		else:
			e.grab_focus()
	h.add_child(pan("C'est lui !", ok, "lagon"))
	h.add_child(pan("Plus tard", func(): _repondu.emit("")))
	e.text_submitted.connect(func(_s): ok.call())
	e.grab_focus()
	var r: String = await _repondu
	_replier()
	return r


func _carton(_b: bool) -> void:
	var v := _panneau("Réglages")
	v.add_child(_reglages())
	var b := pan("Retour", _fermer_carton, "lagon")
	v.add_child(b)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.grab_focus()


func _fermer_carton() -> void:
	_cartons.visible = false
	_boutons.visible = true
	logo.visible = true
	drapeaux.visible = true
	_boutons.rejouer()
	premier_bouton()


func premier_bouton() -> void:
	(b_continuer if b_continuer.visible else _boutons.get_child(1)).grab_focus()


func _nouvelle() -> void:
	if not b_continuer.visible:
		nouvelle.emit()
		return
	var v := _panneau("Tout recommencer ?")
	v.add_child(_etiquette("Ta partie enregistrée sera remplacée par une nouvelle.", ThemePli.FORT, ENC))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 26)
	v.add_child(h)
	var b := pan("Garder ma partie", _fermer_carton, "lagon")
	h.add_child(b)
	h.add_child(
		pan(
			"Recommencer",
			func():
				_fermer_carton()
				nouvelle.emit(),
			"papier"
		)
	)
	b.grab_focus()


# --- le carnet : carte, tournée, timbres, réglages
func _carnet() -> void:
	menu = _plein(Control.new())
	menu.visible = false
	add_child(menu)
	var f := ColorRect.new()
	f.color = Color(ThemePli.TONS.nuit[1], 0.62)
	_plein(f)
	menu.add_child(f)
	for k in 2:
		_ciel[k + 1] = tx["ciel%d" % (k + 1)]
	_tb = JSON.parse_string(FileAccess.get_file_as_string("res://interface/timbres.json"))
	_pupitre = _plein(Control.new())
	_pupitre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pupitre.visible = false
	add_child(_pupitre)
	livre = Control.new()
	livre.size = Vector2(1500, 1010)
	livre.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_pupitre.add_child(livre)
	for i in 5:
		var b := Button.new()
		Langue.poser(b, ONGLETS[i])
		b.position = Vector2(34 + i * 246, 0)
		b.size = Vector2(240, 74)
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		Pan.muet(b)
		b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		b.set_meta("leve", 0.0)
		b.draw.connect(
			func():
				var h: float = b.get_meta("leve")
				_bande(
					b,
					"roux" if onglet == i else "papier",
					Vector2(0, 33.0 - 11.0 * h),
					Langue.capitales(ONGLETS[i]),
					19.5,
					Papier.ajuster(232.0)
				)
		)
		b.mouse_entered.connect(_lever.bind(b, i, 0.5))
		b.mouse_exited.connect(_lever.bind(b, i, 0.0))
		b.pressed.connect(
			func():
				ouvrir_onglet(i)
				Sons.jouer("page", -8)
		)
		livre.add_child(b)
		_onglets.append(b)
	_lettre = Control.new()
	_lettre.position = Vector2(0, 52)
	_lettre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lettre.draw.connect(_plier_lettre)
	livre.add_child(_lettre)
	page = Control.new()
	page.position = Vector2(0, 52)
	page.size = Vector2(1500, 900)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	livre.add_child(page)
	page.draw.connect(_page)
	reglages = _reglages(600)
	reglages.position = Vector2(80, 210)
	livre.add_child(reglages)
	_garde_robe()
	_rabat = Control.new()
	_rabat.position = Vector2(0, 52)
	_rabat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/page.gdshader")
	m.set_shader_parameter("encre", ENC)
	_rabat.material = m
	_rabat.draw.connect(_dessiner_page)
	livre.add_child(_rabat)
	_pied = HBoxContainer.new()
	_pied.add_theme_constant_override("separation", 8)
	livre.add_child(_pied)
	_pied.add_child(pan("Reprendre", func(): pause(false), "lagon"))
	_pied.add_child(
		pan(
			"Menu principal",
			func():
				pause(false)
				retour_titre.emit(),
			"papier"
		)
	)
	_pied.resized.connect(func(): _pied.position = Vector2(1484 - _pied.size.x, 936))


func _lever(b: Button, i: int, h: float) -> void:
	## l'onglet visé se soulève ; l'onglet ouvert reste levé
	var t := b.create_tween()
	t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	t.tween_method(
		func(q: float):
			b.set_meta("leve", q)
			b.queue_redraw(),
		float(b.get_meta("leve")),
		1.0 if onglet == i else h,
		ThemePli.NET
	)


func _bord(x: float, bas := false) -> float:
	## la hauteur du bord de la lettre : elle zigzague d'un pli à l'autre, plus fort quand elle est refermée
	var u := fmod(x / 375.0, 2.0)
	var z := (20.0 + 90.0 * (1.0 - _ouv)) * (u if u < 1.0 else 2.0 - u)
	return z if not bas else 880.0 + z


func _plier_lettre() -> void:
	var c := _lettre
	var P := PackedVector2Array()
	for k in 5:
		P.append(Vector2(k * 375.0, _bord(k * 375.0 - (0.01 if k == 4 else 0.0))))
	for k in range(4, -1, -1):
		P.append(Vector2(k * 375.0, _bord(k * 375.0 - (0.01 if k == 4 else 0.0), true)))
	var B := PackedVector2Array()
	for p in P:
		B.append(p + Vector2(0, 12))
	c.draw_colored_polygon(B, ThemePli.OMBRE)
	c.draw_colored_polygon(P, PAP)
	for k in 4:
		# chaque volet prend la lumière d'un côté du pli
		var a := P[k]
		var b := P[k + 1]
		var q := [a, a.lerp(b, 0.16), P[8 - k].lerp(P[9 - k], 0.84), P[9 - k]]
		var o := Color(0.47, 0.31, 0.24, (0.06 if k == 3 else 0.17) + 0.3 * (1.0 - _ouv)) if k % 2 else Color(1, 1, 1, 0.5)
		c.draw_polygon(PackedVector2Array(q), PackedColorArray([o, Color(o, 0), Color(o, 0), o]))
		if k > 0:
			c.draw_line(a, P[9 - k], Color(0.47, 0.27, 0.24, 0.10 if k == 3 else 0.28), 3.0, true)
	ThemePli.contour(c, P, ENC, 6.0)


func _tourner_page(sens: float) -> void:
	## garde une photo de la page qu'on quitte ; page.gdshader la fait tourner et montre la nouvelle au verso
	_volet = 1.0
	var m := _rabat.material as ShaderMaterial
	m.set_shader_parameter("avant", ImageTexture.create_from_image(get_viewport().get_texture().get_image()))
	m.set_shader_parameter("sens", sens)
	m.set_shader_parameter("u", 0.0)


func _dessiner_page() -> void:
	if _volet <= 0.0:
		return
	var S := get_viewport().get_visible_rect().size
	var m := _rabat.material as ShaderMaterial
	var T := livre.get_global_transform()
	var a := T * Vector2(0, 52)
	var b := T * Vector2(1500, 958)
	m.set_shader_parameter("lettre", Vector4((a.x + b.x) * 0.5 / S.x, (b.x - a.x) * 0.5 / S.x, a.y / S.y, b.y / S.y))
	m.set_shader_parameter("u", smoothstep(0.0, 1.0, 1.0 - _volet))
	_rabat.draw_rect(Rect2(-20, -60, 1540, 1040), Color.WHITE)


func ouvrir_onglet(i: int, sens := 0) -> void:
	## la page tourne vers la droite pour un onglet plus à droite, et inversement ; sens l'impose quand on fait le tour
	if menu.visible and _ouv > 0.5 and i != onglet:
		_tourner_page(signf(sens if sens else i - onglet))
	onglet = i
	reglages.visible = i == 4
	_ouvrir_garde(i == 3)
	_viser()
	for k in 5:
		_lever(_onglets[k], k, 0.0)


func _commandes() -> void:
	## clavier et souris : on clique ; manette : tout ce qui se règle peut être visé
	var f := Control.FOCUS_ALL if Jeu.manette else Control.FOCUS_NONE
	for c: Control in get_tree().get_nodes_in_group("reglable"):
		c.focus_mode = f
	if menu.visible:
		page.queue_redraw()
		_viser()


func _viser() -> void:
	## à la manette, chaque page a tout de suite un bouton choisi
	if not Jeu.manette or not menu.visible:
		return
	var b: Control = _pied.get_child(0)
	if onglet == 3:
		for q in _cartes:
			if q[0] == "tenue:" + joueur.pli.tenue:
				b = q[1]
	elif onglet == 4:
		b = reglages.find_children("*", "HSlider", true, false)[0]
	b.grab_focus.call_deferred()


func pause(b: bool, o := 0) -> void:
	get_tree().paused = b
	menu.visible = b
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if b else Input.MOUSE_MODE_CAPTURED
	Sons.jouer("carnet", -4, 1.0 if b else 0.85)
	_ouvrir_garde(false) if not b and onglet == 3 else null
	if b:
		ouvrir_onglet(o)


func _unhandled_input(e: InputEvent) -> void:
	if titre_on:
		return
	if _pli:
		if e.is_action_pressed("pause") or e.is_action_pressed("parler"):
			_repondu.emit("")
		get_viewport().set_input_as_handled()
		return
	if e.is_action_pressed("pause"):
		pause(not menu.visible, 4 if not menu.visible else onglet)
		get_viewport().set_input_as_handled()
	elif e.is_action_pressed("carnet") and not cine and not dialogue:
		pause(not menu.visible, 0)
		get_viewport().set_input_as_handled()
	elif menu.visible and e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_B:
		pause(false)
		get_viewport().set_input_as_handled()
	elif menu.visible and (e.is_action_pressed("souffler") or e.is_action_pressed("ecraser")) and Jeu.manette:
		ouvrir_onglet(
			posmod(onglet + (1 if e.is_action_pressed("souffler") else -1), 5), 1 if e.is_action_pressed("souffler") else -1
		)
		Sons.jouer("page", -8)
	elif menu.visible and not Jeu.manette and (e.is_action_pressed("gauche") or e.is_action_pressed("droite")):
		ouvrir_onglet(
			posmod(onglet + (1 if e.is_action_pressed("droite") else -1), 5), 1 if e.is_action_pressed("droite") else -1
		)
		Sons.jouer("page", -8)


func sur_carte(p: Vector3, r: Rect2) -> Vector2:
	## la même vue penchée que la photo de l'archipel, faite par icones.gd ; r : l'image entière
	var q: Array = Icones.CIEL["ciel2" if source.connait_flanelle() else "ciel1"]
	var v: Vector3 = p - q[0]
	var a := deg_to_rad(42.0)
	return r.get_center() + Vector2(v.x, v.z * sin(a) - v.y * cos(a)) / q[1] * r.size.y


func _titre_page(x: float, s: String) -> void:
	## le titre d'une page est écrit sur un bout de la bande du menu
	var mot := Langue.capitales(s)
	var l := Papier.ajuster(maxf(Papier.large(mot, 24.0) + 124.0, 230.0))
	Papier.bande(page, tx.rubans, "lagon", Transform2D(-0.014, Vector2(x - 6.0, 84.0)), l, true)
	Papier.ecrire(page, mot, Transform2D(-0.014, Vector2(x + 28.0, 95.5)), 24.0, "clair")


func _page() -> void:
	if not source:
		return
	var c := page
	match onglet:
		0:
			_page_carte(c)
		1:
			_titre_page(80, "La tournée")
			var y := 190.0
			var M: Array = source.liste_missions()
			var pas_m := minf(112.0, 660.0 / M.size())
			for m in M:
				_tex(c, ["sceau_vide", "sceau", "sceau_ok"][m[1]], Vector2(112, y), 64)
				_txt(c, Vector2(158, y - 2), m[0], ThemePli.FORT, ENC if m[1] else GRI, gras)
				(
					c.draw_multiline_string(
						police, Vector2(158, y + 27), Langue.t(m[2]), HORIZONTAL_ALIGNMENT_LEFT, 540, ThemePli.MENU, 2, GRI
					)
					if m[1]
					else null
				)
				y += pas_m
			_titre_page(800, "Livraisons")
			y = 190.0
			var pas_l := minf(104.0, 640.0 / source.liste_livraisons().size())
			var dit := false
			for l in source.liste_livraisons():
				if l[2] == "":
					_tex(c, "sceau_vide", Vector2(832, y), 64)
					if dit:
						y += pas_l
						continue
					dit = true
					_txt(c, Vector2(878, y + 9), "Personne ne t'a encore rien demandé", ThemePli.TEXTE, GRI)
				else:
					_tex(c, l[3], Vector2(832, y), minf(88.0, pas_l + 6.0), Color(1, 1, 1, 1.0 if l[1] < 2 else 0.65))
					_tex(c, "sceau_ok", Vector2(860, y + 20), 40) if l[1] == 2 else null
					_txt(c, Vector2(886, y - 4), l[0], ThemePli.FORT, ENC, gras)
					_place(c, Vector2(886, y + 24), l[2], ThemePli.MENU, GRI, 560)
				y += pas_l
		2:
			_collections(c)
		3:
			_page_garde(c)
		4:
			_titre_page(80, "Réglages")
			_titre_page(800, "Commandes")
			var y := 190.0
			var reste := false
			for q in [
				["Z Q S D", "bouger"],
				["Souris", "regarder" if Jeu.manette else "regarder, molette pour reculer"],
				["Espace", "sauter"],
				["Espace gardé", "planer"],
				["Clic gauche", "frapper, trois fois de suite"],
				["F", "bourrasque"],
				["F en l'air", "écraser, bondir ou piquer"],
				["Clic droit", "s'accrocher à un anneau"],
				["Clic droit ", "bouclier : juste à temps, il renvoie"],
				["Maj", "esquiver"],
				["C", "glisser sur la cape, se relever"],
				["1 à 8", "danser, saluer"],
				["E", "parler, agir"],
				["Tab", "carnet"]
			]:
				var pas: bool = (
					(q[0] == "Espace gardé" and not joueur.peut_planer)
					or (q[0] == "Clic droit" and not joueur.peut_accrocher)
					or (q[0] == "F" and not joueur.peut_souffler)
					or (q[0] == "C" and not joueur.peut_glisser)
					or (q[0] == "Clic droit " and not joueur.peut_parer)
				)
				if pas:
					reste = true
					continue
				var w := _touche(c, Vector2(800, y - 26), q[0])
				_txt(c, Vector2(800 + maxf(w, 170) + 20, y), q[1], ThemePli.FORT, ENC)
				y += 48
			if reste:
				_txt(c, Vector2(800, y + 6), "D'autres gestes t'attendent en route.", ThemePli.TEXTE, GRI)


# --- la carte : l'histoire en rouge, les quêtes d'à côté numérotées, les mêmes numéros dans la liste
func _page_carte(c: Control) -> void:
	var fl: bool = source.connait_flanelle()
	c.draw_colored_polygon(
		PackedVector2Array(
			[
				Vector2(26, 28),
				Vector2(375, 46),
				Vector2(750, 27),
				Vector2(806, 31),
				Vector2(806, 855),
				Vector2(750, 852),
				Vector2(375, 872),
				Vector2(26, 854)
			]
		),
		ThemePli.CIEL
	)
	for x: float in [375.0, 750.0]:
		c.draw_line(Vector2(x, _bord(x) + 26), Vector2(x, _bord(x) + 852), Color(0.47, 0.27, 0.24, 0.20), 3.0, true)
	# l'image entière déborde du volet : seules les îles sont peintes, le reste est vide
	var u := Rect2(289, 57, 1260, 1227) if fl else Rect2(66, 150, 1600, 860)
	var e := minf(750.0 / u.size.x, 740.0 / u.size.y)
	var o := Vector2(416, 430) - u.get_center() * e
	var r := Rect2(o, Vector2(1800, 1350) * e)
	c.draw_texture_rect_region(_ciel[2 if fl else 1], Rect2(o + u.position * e, u.size * e), u)
	var quetes: Array = Quetes.regrouper(Quetes.liste(source))
	# les activités qui reviennent toujours se rangent en bas, l'histoire et les habitants passent devant
	var libres := quetes.filter(func(q): return q.titre in LIBRES)
	quetes = quetes.filter(func(q): return q.titre not in LIBRES) + libres
	var pris: Array[Rect2] = []
	var posees := []
	# Pli et l'histoire gardent leur place, le reste se range autour
	for m in marqueurs:
		if not m.has("icone"):
			pris.append(Rect2(sur_carte(m.p, r) + Vector2(-21, -41), Vector2(42, 42)))
	if source.sur_ile():
		pris.append(Rect2(sur_carte(joueur.global_position, r) - Vector2(14, 18), Vector2(28, 36)))
	for i in quetes.size():
		for p in quetes[i].ou:
			# au village, on se serre sans se cacher
			var z := _libre(sur_carte(p, r) + Vector2(0, -10), Vector2(36, 36), pris, 70.0)
			var q := z.get_center()
			pris.append(z)
			posees.append([q, i])
	for l in source.lieux():
		# un nom de lieu cherche la place libre la plus proche ; s'il n'y en a pas, il se tait
		var w := ThemePli.large(l[0], 20, "Texte") + 20.0
		var mieux := _libre(sur_carte(l[1], r) + Vector2(0, -38 if l[0] == "Île de Puce" else 26), Vector2(w, 30), pris, 110.0)
		if pris.any(func(a): return a.intersects(mieux)):
			continue
		pris.append(mieux)
		c.draw_rect(mieux, Color(PAP, 0.94))
		ThemePli.ecrit(c, mieux.position + Vector2(10, 22), l[0], 20, ENC, "Texte")
	for q in posees:
		ThemePli.losange(c, q[0], 20.0 + 1.0 * sin(_t * 4.0 + q[1]), "or" if quetes[q[1]].lancee else "lagon", str(q[1] + 1))
	for m in marqueurs:
		if not m.has("icone"):
			_tex(c, "sceau", sur_carte(m.p, r) + Vector2(0, -20), 46, Color.WHITE, 0, 1.0 + 0.1 * sin(_t * 5.0))
	if source.sur_ile():
		_tex(c, "fleche", sur_carte(joueur.global_position, r), 42, Color.WHITE, PI - joueur._cap)
	# la légende, au bas du ciel
	var x := 48.0
	for q in [["fleche", "Toi"], ["sceau", "Histoire"], ["or", "En cours"], ["lagon", "À prendre"]]:
		if q[0] in ["or", "lagon"]:
			ThemePli.losange(c, Vector2(x + 12, 828), 13.0, q[0])
		else:
			_tex(c, q[0], Vector2(x + 12, 828), 32)
		ThemePli.ecrit(c, Vector2(x + 34, 836), q[1], 20, ENC, "Texte")
		x += 66.0 + ThemePli.large(q[1], 20, "Texte")
	_titre_page(846, "Où aller ?")
	_txt(c, Vector2(1452 - _large(source.moment(), ThemePli.MENU), 94), source.moment(), ThemePli.MENU, GRI)
	_tex(c, "sceau", Vector2(872, 164), 54)
	c.draw_multiline_string(
		gras,
		Vector2(914, 160 if _large(_but(), ThemePli.FORT, gras) > 530.0 else 173),
		Langue.t(_but()),
		HORIZONTAL_ALIGNMENT_LEFT,
		540,
		ThemePli.FORT,
		2,
		ENC
	)
	var y := 240.0
	if quetes.is_empty():
		_txt(c, Vector2(846, y + 8), "Personne n'a besoin de toi pour l'instant.", ThemePli.TEXTE, GRI)
	var bas := libres.size()
	var place := 850.0 - 236.0 - (24.0 + 58.0 * ceilf(bas / 2.0) if bas else 0.0)
	var pas := minf(70.0, place / maxf(1.0, quetes.size() - bas))
	for i in quetes.size():
		var q: Dictionary = quetes[i]
		if i == quetes.size() - bas:
			y = 850.0 - 58.0 * ceilf(bas / 2.0) + 10.0
			c.draw_line(Vector2(846, y - 36), Vector2(1452, y - 36), ThemePli.KRAFT, 3.0)
		if i < quetes.size() - bas:
			ThemePli.losange(c, Vector2(868, y), 21.0, "or" if q.lancee else "lagon", str(i + 1))
			_tex(c, q.icone, Vector2(918, y), 48)
			_place(c, Vector2(954, y - 3), q.titre, ThemePli.FORT, ENC, 498, "Gras")
			_place(c, Vector2(954, y + 21), q.quoi, 20, GRI, 498)
			y += pas
		else:
			var k := i - (quetes.size() - bas)
			var z := Vector2(868 + 306 * (k % 2), y + 58 * (k / 2))
			ThemePli.losange(c, z, 21.0, "or" if q.lancee else "lagon", str(i + 1))
			_tex(c, q.icone, z + Vector2(46, 0), 44)
			_place(c, z + Vector2(74, 8), q.titre, ThemePli.TEXTE, ENC, 200, "Gras")


func _libre(p: Vector2, t: Vector2, pris: Array[Rect2], loin: float) -> Rect2:
	## la place libre la plus proche de p, en tournant autour, sans sortir du ciel
	for d in range(0, int(loin), 6):
		for k in 1 if d == 0 else 16:
			var q := p + Vector2.from_angle(PI * 0.5 + k * TAU / 16.0) * d
			var z := Rect2(q - t * 0.5, t)
			if z.position.x > 32.0 and z.end.x < 800.0 and not pris.any(func(a): return a.intersects(z)):
				return z
	return Rect2(p - t * 0.5, t)


const LIBRES := ["La tournée du jour", "Les veillées", "Les courses libres", "Les glissades"]


func _but() -> String:
	return (
		"Tu es dans un temple."
		if source.temple.actif
		else (objectif if objectif != "" else "L'histoire se repose. À toi de choisir.")
	)


func _lune(c: Control, p: Vector2, r: float, ok: bool) -> void:
	## un croissant de papier, doré si elle est encore à prendre
	var L := PackedVector2Array()
	for i in 17:
		var a := lerpf(-2.2, 2.2, i / 16.0) + PI * 0.92
		L.append(p + Vector2(cos(a), sin(a)) * r)
	for i in 17:
		var a := lerpf(1.62, -1.62, i / 16.0) + PI * 0.92
		L.append(p + Vector2(cos(PI * 0.92), sin(PI * 0.92)) * r * -0.52 + Vector2(cos(a), sin(a)) * r * 0.80)
	var B := PackedVector2Array()
	for q in L:
		B.append(q + Vector2(0, 2.5))
	c.draw_colored_polygon(B, Color(0.16, 0.08, 0.20, 0.35))
	c.draw_colored_polygon(L, Color("ffcf4a") if ok else Color(0.45, 0.36, 0.52, 0.65))
	L.append(L[0])
	c.draw_polyline(L, ENC if ok else Color(0.3, 0.22, 0.36, 0.7), 2.5, true)


# --- timbres : les collections et leurs cadeaux
func _collections(c: Control) -> void:
	var pris: Array = source.timbres_pris
	var acquis: Array = source.acquis
	_titre_page(80, "Édredon")
	_titre_page(800, "Flanelle" if source.connait_flanelle() else "Ailleurs…")
	var Y := [160.0, 160.0]
	# les rangées se serrent pour que la plus longue colonne tienne dans la page
	var H := minf(84.0, 676.0 / maxi(9, GardeRobe.COLLECTIONS.values().filter(func(q): return q[4] == 1).size()))
	for k: String in GardeRobe.COLLECTIONS:
		var C: Array = GardeRobe.COLLECTIONS[k]
		var g: int = C[4] - 1
		var x := 80.0 + 720.0 * g
		var y: float = Y[g]
		Y[g] += H
		if g == 1 and k != "monstres" and not (k == "courses" and source.mission > 1) and not source.connait_flanelle():
			_txt(c, Vector2(x, y + 20), "D'autres timbres t'attendent plus loin.", ThemePli.TEXTE, GRI) if k == "bourg" else null
			continue
		if k == "veillees" and source.mission < 5:
			continue
		var n := GardeRobe.timbres_de(k, source.livr, pris)
		var fini: bool = n[0] >= n[1]
		var cad := "%s:%s" % [C[2], C[3]]
		_txt(c, Vector2(x, y), C[0], ThemePli.FORT, ENC, gras)
		_txt(
			c,
			Vector2(x + _large(C[0], ThemePli.FORT, gras) + 14, y),
			"%d / %d" % n + (", %d vaincus" % int(source.faits.get("chasse", 0)) if k == "monstres" else ""),
			ThemePli.MENU,
			LAG if fini else GRI,
			gras
		)
		var ht := minf(56.0, H - 26.0)
		var lt := ht * 0.8
		var pas := minf(lt + 6.0, (392.0 - lt) / maxf(1.0, n[1] - 1))
		for i in n[1]:
			var ok: bool = (C[1][i] in pris) if C[1] else (source.livr.values()[i] == 2)
			var ou := Vector2(x + lt * 0.5 + i * pas, y + 9 + ht * 0.5)
			if C[1]:
				_timbre(c, C[1][i] if ok else -1, ou, ht, 0.05 * sin(i * 2.4))
			else:
				_timbre(c, -1, ou, ht, 0.0)
				_tex(c, source.LIVR[source.livr.keys()[i]][1], ou, ht * 0.9) if ok else null
		var r := Rect2(x + 420, y - 20, 206, H - 8.0)
		_box(c, "etiq_or" if fini else "etiq_gris", r)
		# un cadeau pas encore gagné reste emballé
		_tex(c, icone(cad) if fini else "i_colis", r.position + Vector2(36, r.size.y * 0.5), r.size.y * (0.95 if fini else 0.8))
		_place(
			c,
			r.position + Vector2(74, r.size.y * 0.5 - 4),
			{"tenue": "Tenue", "cape": "Cape", "emote": "Emote"}[C[2]],
			20,
			ENC,
			110
		)
		_place(
			c,
			r.position + Vector2(74, r.size.y * 0.5 + 19),
			GardeRobe.nom(cad) if fini else "à découvrir",
			20,
			ENC if fini else GRI,
			122,
			"Gras"
		)
	_txt(
		c,
		Vector2(80, 852),
		"%d timbres sur %d. Chaque collection finie t'offre un cadeau." % [pris.size(), source.timbres_total],
		ThemePli.MENU,
		GRI
	)
	if acquis.size() > 4:
		_txt(c, Vector2(800, 852), "Tes cadeaux t'attendent dans la garde-robe.", ThemePli.MENU, GRI)


func _timbre(c: CanvasItem, n: int, p: Vector2, h: float, rot: float) -> void:
	## le timbre numéro n, ou sa place vide
	var k := int(_tb.timbres.get(str(n), _tb.vide))
	var t := Vector2(_tb.taille[0], _tb.taille[1])
	var l := int(_tb.colonnes)
	c.draw_set_transform(p, rot, Vector2.ONE * h / t.y)
	c.draw_texture_rect_region(tx.timbres, Rect2(-t * 0.5, t), Rect2(Vector2(k % l, k / l) * t, t))
	c.draw_set_transform(Vector2.ZERO)


func icone(cad: String) -> String:
	var q := cad.split(":")
	return {"tenue": "t_", "cape": "c_", "emote": "e_"}[q[0]] + q[1]


# --- garde-robe : on clique, Pli s'habille et prend la pose
var _garde: Control
var _cartes: Array = []
var _vp: SubViewport
var _miroir: Pli
var _choisi := "tenue:facteur"
var _tourne := 0.0
var _pose_t := 0.0


func _garde_robe() -> void:
	_garde = Control.new()
	_garde.position = Vector2(0, 52)
	_garde.visible = false
	livre.add_child(_garde)
	var L := [
		["tenue", GardeRobe.TENUES.keys(), 156.0, 4],
		["cape", GardeRobe.CAPES.keys(), 396.0, 5],
		["emote", GardeRobe.EMOTES.keys(), 636.0, 4]
	]
	for q in L:
		for i in q[1].size():
			var cad := "%s:%s" % [q[0], q[1][i]]
			var e: bool = q[0] == "emote"
			var b := Button.new()
			b.focus_mode = Control.FOCUS_NONE
			b.add_to_group("reglable")
			b.expand_icon = true
			b.icon = tx.get(icone(cad))
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.size = Vector2(144 if q[3] == 4 else 113, 90)
			b.position = Vector2(80 + (i % q[3]) * (156.0 if q[3] == 4 else 124.75), q[2] + (i / q[3]) * 100)
			b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			_garde.add_child(b)
			_cartes.append([cad, b])
			if e:
				var n := _etiquette(str(i + 1), ThemePli.MENU, ENC, gras)
				n.position = Vector2(12, 4)
				b.add_child(n)
			b.pressed.connect(func(): _choisir(cad))
			b.mouse_entered.connect(func(): _choisi = cad)
			b.focus_entered.connect(func(): _choisi = cad)
			b.add_theme_stylebox_override("focus", _cadre())
	_vp = SubViewport.new()
	_vp.size = Vector2i(560, 600)
	_vp.transparent_bg = true
	_vp.own_world_3d = true
	_vp.msaa_3d = Viewport.MSAA_4X
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_garde.add_child(_vp)
	var w := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("c9c6f2")
	e.ambient_light_energy = 0.85
	w.environment = e
	_vp.add_child(w)
	var l := DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-38, 24, 0)
	l.light_color = Color("fff0d8")
	l.light_energy = 0.92
	l.shadow_enabled = true
	_vp.add_child(l)
	var c := Camera3D.new()
	c.fov = 26
	_vp.add_child(c)
	c.position = Vector3(0, 0.95, 3.55)
	c.rotation_degrees.x = -4.0
	var t := TextureRect.new()
	t.texture = _vp.get_texture()
	t.position = Vector2(844, 120)
	t.size = Vector2(560, 600)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_garde.add_child(t)


func _ouvrir_garde(b: bool) -> void:
	_garde.visible = b
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if b else SubViewport.UPDATE_DISABLED
	if b and not _miroir:
		_miroir = Pli.new()
		_vp.add_child(_miroir)
	if _miroir:
		_miroir.process_mode = Node.PROCESS_MODE_ALWAYS if b else Node.PROCESS_MODE_DISABLED
		if b:
			_miroir.vetir(joueur.pli.tenue, joueur.pli.drap)
			_miroir.jouer("repos", 0.0)
			_miroir.cape.replacer()
			_choisi = "tenue:" + joueur.pli.tenue
			_habiller_cartes()


func _habiller_cartes() -> void:
	for q in _cartes:
		var ok: bool = q[0] in source.acquis
		var porte: bool = q[0] in ["tenue:" + joueur.pli.tenue, "cape:" + joueur.pli.drap]
		var b: Button = q[1]
		b.disabled = not ok
		b.modulate = Color.WHITE
		for x in [
			["normal", "etiq_or" if porte else "etiq_papier"],
			["hover", "etiq_or" if porte else "etiq_corail"],
			["pressed", "etiq_corail"],
			["disabled", "etiq_gris"]
		]:
			b.add_theme_stylebox_override(x[0], boite(x[1]))
		b.add_theme_color_override("icon_disabled_color", Color(0.30, 0.20, 0.16, 0.28))


func _choisir(cad: String) -> void:
	var q := cad.split(":")
	_choisi = cad
	Sons.jouer("valide", -8)
	if q[0] == "emote":
		var E: Array = GardeRobe.EMOTES[q[1]]
		_miroir.jouer(E[1], 0.15, 1.0, true)
		_miroir.visage.humeur = E[2]
		_pose_t = 4.0
		_tourne = 0.0
		return
	joueur.pli.vetir(q[1] if q[0] == "tenue" else "", q[1] if q[0] == "cape" else "")
	_miroir.vetir(joueur.pli.tenue, joueur.pli.drap)
	_tourne = 0.0 if q[0] == "tenue" else PI
	_miroir.jouer("saut", 0.05, 1.0, true)
	_pose_t = 0.45
	_habiller_cartes()


func _page_garde(c: Control) -> void:
	_txt(c, Vector2(80, 144), "Tenues", ThemePli.TEXTE, GRI, gras)
	_txt(c, Vector2(80, 384), "Capes", ThemePli.TEXTE, GRI, gras)
	_txt(
		c,
		Vector2(80, 624),
		(
			"Emotes, avec la croix directionnelle (et %s)" % ("L1" if Jeu._ps else "LB")
			if Jeu.manette
			else "Emotes, avec les chiffres du clavier"
		),
		23,
		GRI,
		gras
	)
	var d := get_process_delta_time()
	var s := _miroir.global_position if _miroir else Vector3.ZERO
	if _miroir:
		_miroir.rotation.y = lerp_angle(_miroir.rotation.y, _tourne + 0.35 * sin(_t * 0.6) + s.x, 1.0 - exp(-6.0 * d))
		_pose_t -= d
		if _pose_t < 0.0 and _miroir.anim.current_animation != "repos":
			_miroir.jouer("repos", 0.25)
			_miroir.visage.humeur = "normal"
	var ok: bool = _choisi in source.acquis
	_txt(
		c,
		Vector2(844, 762),
		GardeRobe.nom(_choisi) if ok else "Pas encore à toi",
		32,
		LAG,
		gras,
		HORIZONTAL_ALIGNMENT_CENTER,
		560
	)
	_txt(c, Vector2(844, 796), GardeRobe.provenance(_choisi), 23, GRI, police, HORIZONTAL_ALIGNMENT_CENTER, 560)
