class_name CapeMouton extends MeshInstance3D
## La petite cape que le mouton adopté sort de sa laine pour voler : le même tissu que celle de Pli, mais une ondulation dessinée au lieu d'une simulation
const LONG := 1.18
var sortie := 0.0  ## 0 : pliée sous la laine ; 1 : déployée ; un peu plus : elle claque
var allure := 0.0  ## vitesse, de 0 à 1 : elle se tend
var _t := 0.0
var _fils := PackedVector3Array()


func _init() -> void:
	mesh = Cape._tisser()
	material_override = Fabrique.nuance("cape", {"deploye": 0.0})
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	custom_aabb = AABB(Vector3(-1.6, 0.2, -1.0), Vector3(2.4, 2.0, 2.0))
	_fils.resize(Cape.NX * Cape.NY)
	visible = false


## la même que celle de Pli
func vetir(drap: String) -> void:
	var c: Array = GardeRobe.CAPES[drap]
	var noms := ["dehors", "dedans", "bande", "ourlet"]
	for i in 4:
		material_override.set_shader_parameter(noms[i], Color(c[i + 1]))
	material_override.set_shader_parameter("motif", c[5])


func animer(d: float) -> void:
	visible = sortie > 0.02
	if not visible:
		return
	_t += d * lerpf(1.0, 1.7, allure)
	for j in Cape.NY:
		var s := float(j) / (Cape.NY - 1)
		var l := s * LONG * sortie
		# du cou, elle passe par-dessus le dos rond, puis flotte derrière
		var dos := 0.31 * smoothstep(-0.06, 0.27, l) - 0.10 * smoothstep(0.55, 1.2, l)
		var onde := (0.105 * sin(_t * 8.5 - s * 5.2) + 0.04 * sin(_t * 14.0 - s * 9.0)) * s * s
		for i in Cape.NX:
			var u := float(i) / (Cape.NX - 1) * 2.0 - 1.0
			var large := lerpf(0.17, 0.44, sqrt(s)) * minf(sortie, 1.0)
			_fils[j * Cape.NX + i] = Vector3(
				0.40 - l,
				1.06 + dos + onde + 0.035 * s * sin(_t * 6.0 + u * 3.0) - u * u * lerpf(0.05, 0.13, s) + 0.16 * s * (1.0 - allure),
				u * large
			)
	material_override.set_shader_parameter("fils", _fils)
