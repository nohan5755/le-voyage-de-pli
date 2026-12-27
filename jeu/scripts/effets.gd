class_name Effets extends Node3D
## Poussière, plumes, éclats, anneaux
static var _i: Effets
var plume: Mesh
var _boule: SphereMesh
var _petale: ArrayMesh
var _pousse := Curve.new()
var _arc: ArrayMesh


func _init(p: Mesh) -> void:
	plume = p
	_i = self


func _ready() -> void:
	_boule = SphereMesh.new()
	_boule.radius = 0.5
	_boule.height = 1.0
	_boule.radial_segments = 10
	_boule.rings = 6
	_petale = Fabrique.feuille(Vector2(0.11, 0.065))
	_pousse.add_point(Vector2(0, 0.45))
	_pousse.add_point(Vector2(0.2, 1.0))
	_pousse.add_point(Vector2(1, 0.0))


static var _matieres := {}


static func _mat(c: Color, feuille := false) -> StandardMaterial3D:
	## une seule matière par couleur, partagée par toutes les gerbes : ne pas la modifier, la dupliquer
	var cle := [c, feuille]
	if _matieres.has(cle):
		return _matieres[cle]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	if feuille:
		# le soleil passe au travers, et elle s'efface contre la caméra
		m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
		m.backlight_enabled = true
		m.backlight = Color(0.55, 0.5, 0.45)
		m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
		m.distance_fade_min_distance = 0.8
		m.distance_fade_max_distance = 2.0
	_matieres[cle] = m
	return m


static func gerbe(
	pos: Vector3,
	n: int,
	col: Color,
	taille := 0.2,
	vit := 2.5,
	dir := Vector3.UP,
	ouv := 70.0,
	grav := 1.5,
	vie := 0.5,
	forme := "boule"
) -> void:
	if not _i:
		return
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = n
	p.lifetime = vie
	p.mesh = _i.plume if forme == "plume" else (_i._boule if forme == "boule" else _i._petale)
	p.material_override = _mat(col, forme == "petale")
	p.direction = dir
	p.spread = ouv
	p.initial_velocity_min = vit * 0.4
	p.initial_velocity_max = vit
	p.gravity = Vector3(0, -grav, 0)
	p.damping_min = vit * 0.8
	p.damping_max = vit * 1.4
	if forme != "boule":
		p.particle_flag_rotate_y = false
		p.angular_velocity_min = -260
		p.angular_velocity_max = 260
		p.angle_min = -180
		p.angle_max = 180
	p.scale_amount_min = taille * 0.6
	p.scale_amount_max = taille * 1.2
	p.scale_amount_curve = _i._pousse
	_i.add_child(p)
	p.global_position = pos
	p.emitting = true
	p.finished.connect(p.queue_free)


static func anneau(pos: Vector3, r: float, col: Color, d := 0.35, plat := true) -> void:
	if not _i:
		return
	var s := Fabrique.nuance("halo", {"anneau": 1.0, "face": 0.0 if plat else 1.0, "teinte": col})
	var t2 := Vector2(2, 2)
	var m := Fabrique.poser(_i, Fabrique.nappe(t2) if plat else Fabrique.carre(t2), s)
	m.global_position = pos
	m.scale = Vector3.ONE * r * 0.3
	var t := m.create_tween().set_parallel()
	t.tween_property(m, "scale", Vector3.ONE * r, d).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_method(func(v: float): s.set_shader_parameter("force", v), 0.9, 0.0, d)
	t.chain().tween_callback(m.queue_free)


static func halo(p: Node3D, col: Color, r: float, force := 0.5) -> MeshInstance3D:
	return Fabrique.poser(p, Fabrique.carre(Vector2(r, r) * 2.0), Fabrique.nuance("halo", {"teinte": col, "force": force}))


static func vague(pos: Vector3, dir: Vector3, force: float) -> void:
	## la bourrasque : trois lames d'air en éventail qui s'ouvrent en filant devant
	if not _i:
		return
	if not _i._arc:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in 4:
			for i in 9:
				var a := (i / 8.0 - 0.5) * 1.45
				var y := j / 3.0
				st.set_uv(Vector2(i / 8.0, y))
				st.add_vertex(Vector3(sin(a) * (1.0 - 0.18 * y), y * 0.42, cos(a) * (1.0 - 0.18 * y)))
		Fabrique.grille(st, 3)
		_i._arc = st.commit()
	for k in 3:
		var s := Fabrique.nuance("vague")
		var m := Fabrique.poser(_i, _i._arc, s)
		m.global_transform = Transform3D(
			Basis(Vector3.UP, atan2(dir.x, dir.z)).scaled(Vector3.ONE * 0.6), pos + Vector3(0, -0.25 + 0.12 * k, 0)
		)
		var g: float = (8.5 - k * 1.6) * force
		var t := m.create_tween().set_parallel()
		var o := m.scale
		(
			t
			. tween_property(m, "scale", Vector3(g, g * 0.62, g), 0.55)
			. from(o)
			. set_ease(Tween.EASE_OUT)
			. set_trans(Tween.TRANS_QUART)
			. set_delay(k * 0.055)
		)
		t.tween_method(func(v: float): s.set_shader_parameter("age", v), 0.0, 1.0, 0.60).set_delay(k * 0.055)
		t.chain().tween_callback(m.queue_free)
	gerbe(pos + dir * 0.6, int(16 * force), Color("e8fbff"), 0.55, 15.0 * force, dir, 26, -0.4, 0.6)
	gerbe(pos + dir * 0.6, int(14 * force), Color("cfe86a"), 1.0, 13.0 * force, dir + Vector3(0, 0.12, 0), 30, 0.6, 0.9, "petale")
