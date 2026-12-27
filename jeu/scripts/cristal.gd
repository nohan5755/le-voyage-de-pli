class_name Cristal extends Node3D
## Un cristal à réveiller d'un coup de cape ; il se rendort si l'on traîne
signal change
var mort := false
var rayon := 0.1
var allume := false
var reste := 0.0
var fige := false
var _v: MeshInstance3D
var _m: ShaderMaterial
var _h: MeshInstance3D
var _t := randf() * 6.0


func preparer(monde: Monde) -> void:
	var s := MeshInstance3D.new()
	s.mesh = monde.mailles.Cristal
	s.material_override = monde.mat_decor
	add_child(s)
	_v = MeshInstance3D.new()
	_v.mesh = monde.mailles.CristalV
	_m = Palette.perso(Color("8a7fd0")).duplicate()
	_m.set_shader_parameter("eclat", Color("ffe27a"))
	_v.material_override = _m
	_v.position.y = 1.45
	add_child(_v)
	_h = Effets.halo(_v, Color("ffd86a"), 1.6, 0.0)
	Fabrique.corps(self, Fabrique.cylindre(0.5, 1.4), 2, Vector3(0, 0.7, 0))


func recevoir(_n: int, _d: Vector3) -> void:
	if fige:
		return
	allume = true
	reste = 11.0
	Sons.jouer("cristal", -3, 1.0, 0.0)
	Effets.anneau(global_position + Vector3(0, 1.4, 0), 1.8, Color("ffe27a"), 0.4, false)
	Effets.gerbe(global_position + Vector3(0, 1.5, 0), 12, Color("ffe27a"), 0.9, 4.0, Vector3.UP, 160, 1.0, 0.7, "petale")
	change.emit()


func _process(d: float) -> void:
	_t += d
	_v.rotation.y = _t * (2.6 if allume else 0.7)
	_v.position.y = 1.45 + 0.07 * sin(_t * 1.8)
	if allume and not fige:
		reste -= d
		if reste <= 0.0:
			allume = false
			Sons.jouer("vide", -6, 0.8)
	var f := 0.0
	if allume:
		f = 0.75 if fige or reste > 3.5 else 0.45 + 0.35 * sin(_t * 18.0)
	_m.set_shader_parameter("flash", f)
	(_h.material_override as ShaderMaterial).set_shader_parameter("force", f * 0.8)
