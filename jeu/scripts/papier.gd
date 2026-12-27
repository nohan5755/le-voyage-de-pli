class_name Papier
## L'identité écrite du jeu : la police Pliure, dessinée comme une bande de papier, et les bandes de courrier du menu.
## Les bandes viennent de rubans.png, découpées par enseigne.json ; les polices, de atelier/blender/police.py
const HAUT := 62.0  # hauteur d'une bande à l'écran
const PENTE := 0.2493  # biais des bouts : tangente de 14 degrés
const _DEB := 18.5  # du bord de l'image au bout de la bande
const _LONG := 645.0  # longueur de la bande peinte
const _PAS := 59.05  # un rouge et un bleu du liseré : une bande se raccourcit de ce pas
const CAPITALE := 0.7  # hauteur d'une capitale pour un corps de 1
## encre : [la lettre, ses petits triangles aux plis]
const ENCRES := {
	"encre": ["3a2433", "8d5a7c"],
	"clair": ["fff6e2", "ffd08a"],
	"lagon": ["16869a", "5cc4cf"],
	"corail": ["e2503f", "ff9a78"],
	"terre": ["8a5c3c", "c39567"]
}
static var d := {}
static var _polices := {}


static func pieces() -> Dictionary:
	if d.is_empty():
		d = JSON.parse_string(FileAccess.get_file_as_string("res://interface/enseigne.json"))
	return d


static func rect(a: Array) -> Rect2:
	return Rect2(a[0], a[1], a[2], a[3])


# --- les lettres
static func police(nom: String) -> FontVariation:
	## Titre (capitales pliées), Rabats (leurs plis), Gras ou Texte ; un signe absent est emprunté à Baloo
	if not _polices.has(nom):
		var f := FontVariation.new()
		f.base_font = load("res://polices/Pliure-%s.ttf" % nom)
		f.fallbacks = [load("res://polices/Baloo2.ttf")]
		_polices[nom] = f
	return _polices[nom]


static func large(s: String, corps: float) -> float:
	## corps : hauteur d'une capitale, à l'écran
	return police("Titre").get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(corps / CAPITALE)).x


static func ecrire(c: CanvasItem, s: String, base: Transform2D, corps: float, encre := "encre", saut := Callable()) -> void:
	## base : le pied de la première lettre ; saut(i) rend le déplacement et l'angle d'une lettre (Vector3)
	var t := roundi(corps / CAPITALE)
	var f := police("Titre")
	var r := police("Rabats")
	var a := Color(ENCRES[encre][0])
	var b := Color(ENCRES[encre][1])
	var bord := roundi(t * 0.20) if encre == "clair" else 0  # un texte clair porte toujours un contour d'encre
	if not saut.is_valid():
		c.draw_set_transform_matrix(base)
		if bord:
			c.draw_string_outline(f, Vector2.ZERO, s, HORIZONTAL_ALIGNMENT_LEFT, -1, t, bord, ThemePli.ENCRE)
		c.draw_string(f, Vector2.ZERO, s, HORIZONTAL_ALIGNMENT_LEFT, -1, t, a)
		c.draw_string(r, Vector2.ZERO, s, HORIZONTAL_ALIGNMENT_LEFT, -1, t, b)
		c.draw_set_transform_matrix(Transform2D.IDENTITY)
		return
	for i in s.length():
		var x := large(s.left(i + 1), corps) - large(s[i], corps)
		var v: Vector3 = saut.call(i)
		var m := Vector2(x + large(s[i], corps) * 0.5, -corps * 0.5)
		c.draw_set_transform_matrix(base * Transform2D(v.z, m + Vector2(v.x, v.y)) * Transform2D(0.0, -m))
		if bord:
			c.draw_char_outline(f, Vector2(x, 0), s[i], t, bord, ThemePli.ENCRE)
		c.draw_char(f, Vector2(x, 0), s[i], t, a)
		c.draw_char(r, Vector2(x, 0), s[i], t, b)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)


# --- les bandes
static func ajuster(l: float) -> float:
	## la longueur de bande la plus proche où le liseré tombe juste
	return _LONG - _PAS * roundf((_LONG - l) / _PAS)


static func bande(
	c: CanvasItem, tx: Texture2D, nom: String, base: Transform2D, l: float, fin := false, teinte := Color.WHITE
) -> void:
	## base : le milieu du bout gauche ; fin : bout droit en queue d'aronde
	var r := rect(pieces().rubans[nom])
	var b := rect(pieces().rubans[nom + "_fin"])
	var o := Vector2(-_DEB, -_DEB - HAUT * 0.5)
	var tot := l * 2.0 + _DEB * 4.0
	c.draw_set_transform_matrix(base)
	# plus long que la bande peinte : son milieu se répète, liseré compris
	var pas := _PAS * 2.0
	var debut := pas * 2.0
	var x := 0.0
	var trop := ceilf((l - _LONG) / _PAS - 0.001) if l > _LONG else 0.0
	while trop > 0.0:
		var k := minf(trop, 4.0)
		var morceau := debut + k * pas if x == 0.0 else k * pas
		var ici := 0.0 if x == 0.0 else debut
		c.draw_texture_rect_region(
			tx, Rect2(o + Vector2(x * 0.5, 0), Vector2(morceau, r.size.y) * 0.5), Rect2(r.position + Vector2(ici, 0), Vector2(morceau, r.size.y)), teinte
		)
		x += morceau
		trop -= k
	var de := debut if x > 0.0 else 0.0
	var g := tot - b.size.x
	c.draw_texture_rect_region(
		tx, Rect2(o + Vector2(x * 0.5, 0), Vector2(g - x, r.size.y) * 0.5), Rect2(r.position + Vector2(de, 0), Vector2(g - x, r.size.y)), teinte
	)
	var q := b if fin else Rect2(r.end.x - b.size.x, r.position.y, b.size.x, r.size.y)
	c.draw_texture_rect_region(tx, Rect2(o + Vector2(g * 0.5, 0), b.size * 0.5), q, teinte)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)


static func dos(c: CanvasItem, tx: Texture2D, a: Vector2, b: Vector2, teinte: Color) -> void:
	## l'envers de la bande, tendu entre deux plis : de a (bout gauche) à b (bout droit)
	var v := (b - a) / _LONG
	bande(c, tx, "roux", Transform2D(v, Vector2(PENTE * (1.0 - v.x), 1.0), a), _LONG, false, teinte)
