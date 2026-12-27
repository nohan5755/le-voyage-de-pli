class_name Hibou extends Node3D
## Une statue insomniaque : ses yeux s'allument, elle crache une lueur. Lui renvoyer sa lueur l'endort
signal change
var mort := false
var rayon := 0.55
var endormi := false
var joueur: Joueur
var _t := 0.0
var _yeux: MeshInstance3D
var _m: ShaderMaterial
var _corps: Node3D
var _halo: MeshInstance3D
var _z: Label3D
var _cap := 0.0
var _ech := 0.0
var _tir := false


func preparer(monde: Monde, j: Joueur, retard: float) -> void:
	joueur = j
	_t = -retard
	_corps = Node3D.new()
	add_child(_corps)
	Fabrique.poser(_corps, monde.mailles.Hibou, monde.mat_decor).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_m = Palette.perso(Color("fff0b0")).duplicate()
	_m.set_shader_parameter("eclat", Color("fff6c8"))
	_yeux = Fabrique.poser(_corps, monde.mailles.HibouYeux, _m)
	_halo = Effets.halo(_corps, Color("ffd86a"), 1.5, 0.0)
	_halo.position = Vector3(0, 1.78, 0.5)
	Fabrique.corps(self, Fabrique.cylindre(0.6, 2.2), 2, Vector3(0, 1.1, 0))
	_z = Fabrique.etiquette(self, 110, 30, 0.004)
	_z.text = "z"
	_z.modulate = Color("dff3ff")
	_z.visible = false
	set_meta("milieu", 1.6)


func dormir(b: bool) -> void:
	endormi = b
	_z.visible = b
	_yeux.scale = Vector3(1, 0.10 if b else 1.0, 1)
	_yeux.position.y = 1.60 if b else 0.0
	_t = minf(_t, 0.0)


func recevoir(_n: int, d: Vector3) -> void:
	Sons.jouer("matelas", -6, 1.3)
	_ech = 0.25
	joueur.velocity = -d * 4.0


func renvoi(_n: int, _d: Vector3) -> void:
	if endormi:
		return
	dormir(true)
	_ech = 0.5
	Sons.jouer("cristal", -3, 0.9, 0.0)
	Effets.anneau(global_position + Vector3(0, 1.7, 0), 2.2, Color("ffe27a"), 0.45, false)
	Effets.gerbe(global_position + Vector3(0, 1.8, 0), 18, Color("ffe27a"), 0.9, 4.0, Vector3.UP, 160, 1.0, 0.8, "petale")
	change.emit()


func _process(d: float) -> void:
	_t += d
	_ech = lerpf(_ech, 0.0, 1.0 - exp(-7.0 * d))
	_corps.scale = (
		Vector3(1.0 + _ech * 0.4, 1.0 - _ech * 0.5, 1.0 + _ech * 0.4)
		* Vector3(1, 1.0 + (0.025 * sin(_t * 1.8) if endormi else 0.0), 1)
	)
	var v := joueur.global_position - global_position
	var y := v.y
	v.y = 0
	var l := v.length()
	var c := 0.0
	if endormi:
		_z.position = Vector3(0.4 + 0.2 * sin(_t * 1.3), 2.6 + fmod(_t * 0.4, 1.0) * 0.8, 0)
		_z.modulate.a = 1.0 - fmod(_t * 0.4, 1.0)
		_corps.rotation.x = lerpf(_corps.rotation.x, 0.16, 0.05)
		_m.set_shader_parameter("flash", 0.0)
		(_halo.material_override as ShaderMaterial).set_shader_parameter("force", 0.0)
		return
	var vu := l < 17.0 and absf(y) < 3.5 and not joueur.bloque
	_corps.rotation.x = lerpf(_corps.rotation.x, 0.0, 0.1)
	if vu:
		_cap = lerp_angle(_cap, atan2(v.x, v.z), 1.0 - exp(-5.0 * d))
		_corps.rotation.y = _cap
	else:
		_t = minf(_t, 0.6)
	if _t > 2.0:
		c = clampf((_t - 2.0) / 0.9, 0.0, 1.0)
	if _t > 2.0 and not _tir:
		_tir = true
		Sons.jouer("tic", -5, 0.8)
	if _t > 2.95:
		_t = 0.0
		_tir = false
		_ech = 0.35
		var o := global_position + Vector3(0, 1.75, 0) + v.normalized() * 0.9
		var but := joueur.global_position + Vector3(0, 0.55, 0) - o
		Sons.jouer("crache", -4, 1.3)
		Tir.lancer(get_parent(), _bille(), _lueur(), o, but.normalized() * 9.5, joueur, self, 0.95, Color("ffd86a"))
	_m.set_shader_parameter("flash", 0.15 + 0.6 * c)
	(_halo.material_override as ShaderMaterial).set_shader_parameter("force", 0.15 + 0.7 * c)
	_corps.scale *= 1.0 + 0.07 * c


static var _b: SphereMesh
static var _l: ShaderMaterial


static func _bille() -> Mesh:
	if not _b:
		_b = SphereMesh.new()
		_b.radius = 0.30
		_b.height = 0.60
		_b.radial_segments = 20
		_b.rings = 10
	return _b


static func _lueur() -> Material:
	if not _l:
		_l = Palette.perso(Color("ffd86a")).duplicate()
		_l.set_shader_parameter("eclat", Color("fff6c8"))
		_l.set_shader_parameter("flash", 0.55)
	return _l
