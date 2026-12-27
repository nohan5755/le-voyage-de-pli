class_name Portail extends MeshInstance3D
## Le tourbillon qui remplit la porte d'un temple : il tourne, il tire à lui des étincelles, et il éclaire le seuil
var ouvert := false
var _lueur := OmniLight3D.new()
var _aspire := CPUParticles3D.new()


## taille : celle de l'ouverture ; carre : 1 pour une porte droite, 0 pour une arche ; tons : nuit, bras, éclat, bord
func _init(bruit: Texture2D, taille: Vector2, carre: float, tons: Array, etincelle: Color) -> void:
	mesh = Fabrique.carre(taille)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	material_override = Fabrique.nuance(
		"portail",
		{
			"bruit": bruit,
			"taille": taille,
			"carre": carre,
			"nuit_": Color(tons[0]),
			"bras_": Color(tons[1]),
			"eclat_": Color(tons[2]),
			"bord_": Color(tons[3])
		}
	)
	_lueur.light_color = Color(tons[3])
	_lueur.omni_range = 9.0
	_lueur.light_energy = 0.0
	_lueur.position = Vector3(0, 0, 1.6)
	add_child(_lueur)
	_aspire.mesh = Fabrique.carre(Vector2(0.09, 0.09))
	var ma: StandardMaterial3D = Effets._mat(etincelle).duplicate()
	ma.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	ma.distance_fade_min_distance = 2.5
	ma.distance_fade_max_distance = 6.0
	_aspire.material_override = ma
	_aspire.amount = 34
	_aspire.lifetime = 2.2
	_aspire.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_aspire.emission_box_extents = Vector3(taille.x * 0.40, taille.y * 0.34, 0.6)
	_aspire.position = Vector3(0, 0, 5.4)
	_aspire.direction = Vector3(0, 0, -1)
	_aspire.spread = 6.0
	_aspire.gravity = Vector3.ZERO
	_aspire.initial_velocity_min = 1.8
	_aspire.initial_velocity_max = 2.6
	_aspire.radial_accel_min = -1.2
	_aspire.radial_accel_max = -0.6
	_aspire.scale_amount_min = 0.4
	_aspire.emitting = false
	add_child(_aspire)


func _process(d: float) -> void:
	_aspire.emitting = ouvert
	_lueur.light_energy = move_toward(
		_lueur.light_energy, 3.4 + 0.5 * sin(Time.get_ticks_msec() * 0.002) if ouvert else 0.0, d * 3.0
	)
