class_name TeteIle extends Node3D
## La tête d'une île : endormie, elle est blottie contre ses terres ; éveillée, elle se tourne vers le large et regarde où elle va.
## Dès que Pli vient lui parler, elle revient vers lui. Le cou se courbe dans cou.gdshaderinc ; place() fait ici le même calcul
const LARGE := -0.92  ## l'angle de la route, en radians : le museau passe du sud à l'ouest
const PRES := 40.0  ## à cette distance de l'œil, elle s'occupe de Pli
var oeil: MeshInstance3D
var paupiere: MeshInstance3D
var corps: AnimatableBody3D
var mat: ShaderMaterial
var joueur: Node3D
var pose := NAN  ## une scène décide : 0, tournée vers l'île ; 1, vers le large
var vite := 1.0  ## une scène peut presser le mouvement
var voix: Visage  ## quand elle parle, sa tête accompagne
var calme := 0.0  ## 1 : plus aucun balancement
var suit: Array[ShaderMaterial] = []  ## ce qu'elle porte et qui plie avec son cou
var _attache := Node3D.new()
var _cligne := Node3D.new()
var _attache2 := Node3D.new()
var _cligne2 := Node3D.new()
var _lid2: MeshInstance3D
var _o: Vector3
var _base: Vector3
var _dir: Vector3
var _bornes: Vector2
var _pivot: Vector3
var _k := 0.0
var _vk := 0.0
var _t := randf() * 40.0
var _clin := 4.0
var _pli_vu := false
var _ouv := 0.0
var _re := Vector2.ZERO
var _oreille := Vector2.ZERO
var _attend_oreille := 5.0
var _tour := Vector3.ZERO
var _leve := Vector3.ZERO


func _init(T: Terrain, nom: String, lid: String, o: Vector3, cou: Array, teintes: Dictionary) -> void:
	## o : le centre de l'œil ; cou : [sa base, sa direction vers la tête, où il plie]
	_o = o
	_base = cou[0]
	_dir = (cou[1] as Vector3).normalized()
	_bornes = cou[2]
	_pivot = _base + _dir * (_bornes.x + _bornes.y) * 0.5
	mat = T._mat("tete_ile", teintes)
	accorder(mat)
	var m := MeshInstance3D.new()
	m.mesh = T.mailles[nom]
	m.material_override = mat
	m.extra_cull_margin = 30.0
	add_child(m)
	corps = AnimatableBody3D.new()
	corps.sync_to_physics = false
	corps.collision_layer = 1
	corps.collision_mask = 0
	Fabrique.loger(corps, m.mesh.create_trimesh_shape())
	add_child(corps)
	for q in [[_attache, _cligne, 1.0], [_attache2, _cligne2, -1.0]]:
		add_child(q[0])
		q[0].add_child(q[1])
		var e := MeshInstance3D.new()
		e.mesh = T.mailles["TeteOeil"]
		var l := MeshInstance3D.new()
		l.mesh = T.mailles[lid]
		l.material_override = T.mat_decor
		q[0].add_child(e)
		q[1].add_child(l)
		if q[2] > 0.0:
			oeil = e
			oeil.material_override = T._mat("oeilgeant")
			paupiere = l
		else:
			e.material_override = oeil.material_override
			_lid2 = l
	_placer()


func accorder(m: ShaderMaterial) -> void:
	## cette matière plie avec le cou
	m.set_shader_parameter("cou_base", _base)
	m.set_shader_parameter("cou_dir", _dir)
	m.set_shader_parameter("cou_bornes", _bornes)
	m.set_shader_parameter("cou_pivot", _pivot)
	suit.append(m)


func place(v: Vector3) -> Vector3:
	## où se trouve maintenant un point de la tête au repos
	var w := smoothstep(_bornes.x, _bornes.y, (v - _base).dot(_dir))
	var a := _tour.length() * w
	return _pivot + ((v - _pivot).rotated(_tour.normalized(), a) if a > 1e-5 else v - _pivot) + _leve * w


func oeil_repos() -> Vector3:
	## l'œil quand elle est tournée vers son île : c'est là qu'on vient lui parler, où qu'elle regarde en ce moment
	return global_transform * _o


func poser_net(k: float) -> void:
	## sans transition : au changement de plan d'une scène
	pose = k
	_k = k
	_vk = 0.0
	_tourner(0.0, 0.0)


func _placer() -> void:
	var a := _tour.length()
	var B := Basis(_tour / a, a) if a > 1e-5 else Basis.IDENTITY
	var T := Transform3D(B, _pivot - B * _pivot + _leve)
	corps.transform = T
	_attache.transform = T * Transform3D(Basis.IDENTITY, _o)
	_attache2.transform = T * Transform3D(Basis.from_scale(Vector3(-1, 1, 1)), Vector3(-_o.x, _o.y, _o.z))
	for m in suit:
		m.set_shader_parameter("cou_tour", _tour)
		m.set_shader_parameter("cou_leve", _leve)


func _process(d: float) -> void:
	if not is_visible_in_tree():
		return
	d = minf(d, 0.05)
	_t += d
	var ouvert := clampf(paupiere.rotation.z / 1.45, 0.0, 1.2)
	var eveil := smoothstep(0.35, 0.75, ouvert)
	var q := global_transform * _o
	var l := joueur.global_position.distance_to(q) if joueur else 999.0
	_pli_vu = l < PRES * (1.15 if _pli_vu else 1.0)
	var but := pose if not is_nan(pose) else (0.0 if _pli_vu else eveil)
	# un ressort lent, sans rebond : une tête de cette taille ne se presse pas
	var w := 0.95 * vite
	_vk += (w * w * (but - _k) - 2.0 * w * _vk) * d
	_k += _vk * d
	var vie := eveil * (0.30 + 0.70 * _k) * (1.0 - calme)
	if l < 22.0 and is_nan(pose):
		vie *= 0.35
	_ouv = lerpf(_ouv, maxf(voix.ouv, 0.0) if voix else 0.0, 1.0 - exp(-6.0 * d))
	_tourner(vie, eveil)
	_regarder(d, eveil, l, q)
	_cligner(d, eveil)
	_lid2.rotation = paupiere.rotation


func _tourner(vie: float, eveil: float) -> void:
	# elle balance doucement, hume l'air, penche la tête ; un hochement quand elle parle
	var lacet := LARGE * _k + vie * (0.075 * sin(_t * 0.23) + 0.035 * sin(_t * 0.57 + 1.0))
	var tangage := vie * (0.040 * sin(_t * 0.31 + 2.0) + 0.020 * sin(_t * 0.83)) - 0.050 * _k + 0.030 * _ouv - 0.05 * absf(_vk)
	var roulis := vie * 0.030 * sin(_t * 0.19 + 4.0) + 0.10 * _vk
	var cap := Basis(Vector3.UP, lacet)
	var K := (Basis(Vector3.UP, lacet) * Basis(Vector3.RIGHT, tangage) * Basis(Vector3.BACK, roulis)).get_rotation_quaternion()
	_tour = K.get_axis() * K.get_angle() if K.get_angle() > 1e-4 else Vector3.ZERO
	_leve = Vector3(0, 0.20 * sin(_t * 1.05) + 1.5 * _k * eveil + 0.35 * vie * sin(_t * 0.31), 0) + cap * Vector3(0, 0, 0.8 * _k)
	_placer()


func _regarder(d: float, eveil: float, l: float, q: Vector3) -> void:
	if not is_nan(pose) or eveil < 0.1:  # dans une scène, c'est elle qui dirige les yeux
		return
	var but := Vector2(0.30 * sin(_t * 0.37) + 0.22 * sin(_t * 0.9 + 2.0), 0.14 * sin(_t * 0.43 + 1.0))
	if _pli_vu and l < PRES:
		var v := oeil.global_transform.basis.inverse() * (joueur.global_position + Vector3(0, 0.6, 0) - q)
		v = v.normalized()
		but = Vector2(clampf(v.z * 1.5, -0.95, 0.95), clampf(v.y * 1.5, -0.8, 0.6))
	_re = _re.lerp(but, 1.0 - exp(-2.6 * d))
	(oeil.material_override as ShaderMaterial).set_shader_parameter("regard", _re)


func _cligner(d: float, eveil: float) -> void:
	_clin -= d
	if _clin < -0.42:
		_clin = randf_range(3.5, 8.0)
	var f := sin(clampf(-_clin / 0.42, 0.0, 1.0) * PI) if is_nan(pose) and eveil > 0.6 else 0.0
	_cligne.rotation.z = -paupiere.rotation.z * f + 0.20 * _k * eveil * (1.0 - f)  # au large, elle ouvre grand les yeux
	_cligne2.rotation.z = _cligne.rotation.z
	# les oreilles frémissent l'une après l'autre
	_attend_oreille -= d
	if _attend_oreille < 0.0:
		_attend_oreille = randf_range(2.5, 7.0)
		if randf() < 0.5:
			_oreille.x = 1.0
		else:
			_oreille.y = 1.0
	_oreille = _oreille.move_toward(Vector2.ZERO, d * 1.3)
	var g := func(x: float) -> float: return 1.5 * sin((1.0 - x) * 19.0) * x * x + 0.25 * sin(_t * 0.7) * eveil
	mat.set_shader_parameter("oreilles", Vector2(g.call(_oreille.x), g.call(_oreille.y)))
