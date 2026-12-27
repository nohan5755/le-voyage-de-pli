class_name Visage extends Node
## Clignements, humeurs, regard et bouche ; tout glisse d'un état à l'autre
var yeux: Array = []
var bouche: ShaderMaterial
var humeur := "normal"
var parle := false
var ouv := -1.0  ## ouverture dictée par la voix, −1 : la bouche vit seule
var regard := Vector2.ZERO  ## où vont les yeux, de −1 à 1
const HUM := {
	"normal": [0, 0, 0, 0, 0],
	"joie": [0, 1, 0, 0, 0],
	"fier": [0.30, 0, 0, 0, 0],
	"effort": [0, 0, 1, 0, 0],
	"mal": [1, 0, 0, 0, 0],
	"dort": [1, 0, 0, 0, 0],
	"triste": [0.12, 0, 0, 1, 0],
	"peur": [0, 0, 0, 0.25, 1],
	"murmure": [0.10, 0, 0, 0, 0]
}
var _t := 2.0
var _e := [0.0, 0.0, 0.0, 0.0, 0.0]
var _o := 0.0
var _h := 0.0
var _r := Vector2.ZERO
var _rt := 0.0
var _rd := Vector2.ZERO


func preparer(v: Dictionary) -> void:
	yeux = v.yeux
	bouche = v.get("bouche")


func pendant(h: String, d: float) -> void:
	humeur = h
	_h = d


func _process(d: float) -> void:
	_t -= d
	_rt -= d
	if _h > 0.0:
		_h -= d
		if _h <= 0.0:
			humeur = "normal"
	var cl := 0.0
	if _t < 0.13:
		cl = 1.0 - absf(_t / 0.065 - 1.0)
	if _t <= 0.0:
		_t = randf_range(1.6, 4.6) if randf() > 0.2 else 0.24
	# petites saccades
	if _rt < 0.0:
		_rt = randf_range(0.7, 2.4)
		_rd = Vector2(randf_range(-0.22, 0.22), randf_range(-0.14, 0.14))
	var H: Array = HUM.get(humeur, HUM.normal)
	for i in 5:
		_e[i] = lerpf(_e[i], H[i], 1.0 - exp(-13.0 * d))
	_r = _r.lerp(regard + _rd, 1.0 - exp(-20.0 * d))
	var f := maxf(cl, _e[0])
	for y: ShaderMaterial in yeux:
		y.set_shader_parameter("ferme", f)
		y.set_shader_parameter("joie", smoothstep(0.35, 0.65, _e[1]))
		y.set_shader_parameter("colere", _e[2])
		y.set_shader_parameter("triste", _e[3])
		y.set_shader_parameter("peur", _e[4])
		y.set_shader_parameter("regard", _r)
	var but := 0.0
	if ouv >= 0.0:
		but = ouv
	elif parle:
		but = 0.25 + 0.75 * absf(sin(Time.get_ticks_msec() * 0.017) * sin(Time.get_ticks_msec() * 0.0071))
	elif humeur in ["joie", "effort", "mal", "peur"]:
		but = 0.75 if humeur != "peur" else 0.45
	_o = lerpf(_o, but, 1.0 - exp(-30.0 * d))
	if bouche:
		bouche.set_shader_parameter("ouverte", _o)
