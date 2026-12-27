class_name Ecume extends Node3D
## Le pied d'une cascade : nappe de mousse, bouillons, bulles qui montent et éclatent, gouttes, brume et arc-en-ciel
var _p: Array[Node3D] = []
var _t := 0.0


func _init(bruit: Texture2D, large := 2.2, arc := true) -> void:
	var m := func(n: String, p := {}) -> ShaderMaterial:
		var s := Fabrique.nuance(n, p)
		s.set_shader_parameter("bruit", bruit)
		return s
	# x : la largeur de la chute ; z : le large
	var f := Vector2(large * 1.55, large * 1.15)
	var nappe := Fabrique.poser(self, Fabrique.nappe(f * 2.0), m.call("ecume", {"forme": f}), Vector3(0, 0.025, large * 0.28))
	(nappe.material_override as ShaderMaterial).render_priority = 1
	var b := SphereMesh.new()
	b.radius = 0.5
	b.height = 1.0
	b.radial_segments = 14
	b.rings = 8
	var boite := Vector3(large * 0.78, 0.04, 0.32)
	# les bouillons : des boules de mousse qui gonflent et retombent, tout contre la chute
	var q := _gerbe(b, m.call("bulle", {"mousse": 1.0}), 34, 0.85, boite, Vector2(0.9, 2.1), Vector2(0.26, 0.62), 5.2)
	q.spread = 42
	q.direction = Vector3(0, 1, 0.45)
	q.scale_amount_curve = _courbe([0.35, 1.0, 0.85, 0.0])
	# les bulles : elles crèvent la surface, s'attardent, dérivent vers le large
	q = _gerbe(b, m.call("bulle"), 46, 3.0, boite + Vector3(0.9, 0, 1.2), Vector2(0.12, 0.50), Vector2(0.09, 0.34), -0.12)
	q.position.z = large * 0.35
	q.direction = Vector3(0, 0.75, 0.6)
	q.spread = 50
	q.scale_amount_curve = _courbe([0.0, 0.8, 1.0, 1.12])
	# les gouttes, projetées en cloche
	q = _gerbe(b, m.call("bulle", {"mousse": 1.0}), 40, 0.8, boite, Vector2(2.2, 4.4), Vector2(0.035, 0.085), 11.0)
	q.direction = Vector3(0, 1, 0.6)
	q.spread = 48
	# la brume, qui monte doucement
	q = _gerbe(
		Fabrique.carre(Vector2.ONE),
		m.call("brume", {"force": 0.34}),
		12,
		3.4,
		boite + Vector3(0.4, 0.2, 0.3),
		Vector2(0.15, 0.5),
		Vector2(1.6, 3.2),
		-0.12
	)
	q.position.y = 0.6
	q.color_ramp = _fondu()
	q.scale_amount_curve = _courbe([0.5, 0.8, 1.0, 1.15])
	if arc:
		var a := Fabrique.poser(self, _arche(2.9, 0.62), m.call("arc"), Vector3(0, -0.15, 1.9))
		_p.append(a)
	for n in _p:
		if n is GeometryInstance3D:
			n.visibility_range_end = 75.0


func _gerbe(
	forme: Mesh, mat: Material, n: int, vie: float, boite: Vector3, v: Vector2, e: Vector2, grav: float
) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.mesh = forme
	mat.render_priority = 2  # devant la chute et la nappe, qui sont transparentes elles aussi
	p.material_override = mat
	p.amount = n
	p.lifetime = vie
	p.preprocess = vie
	p.lifetime_randomness = 0.4
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = boite
	p.initial_velocity_min = v.x
	p.initial_velocity_max = v.y
	p.scale_amount_min = e.x
	p.scale_amount_max = e.y
	p.gravity = Vector3(0, -grav, 0)
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.color_ramp = _fondu(0.02, 0.9)
	add_child(p)
	_p.append(p)
	return p


static func _courbe(v: Array) -> Curve:
	var c := Curve.new()
	c.max_value = 1.2
	for i in v.size():
		c.add_point(Vector2(float(i) / (v.size() - 1), v[i]))
	return c


static func _fondu(a := 0.3, b := 0.55) -> Gradient:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, a, b, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	return g


static func _arche(r: float, e: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 2:
		for i in 33:
			var a := i / 32.0 * PI
			st.set_uv(Vector2(i / 32.0, j))
			st.add_vertex(Vector3(cos(a), sin(a), 0) * (r + e * j))
	Fabrique.grille(st, 1, 0, 33)
	return st.commit()


func _process(d: float) -> void:
	_t -= d
	if _t > 0.0:
		return
	# loin du regard, plus une particule n'est calculée
	_t = 0.4
	var c := get_viewport().get_camera_3d()
	var pres := c != null and c.global_position.distance_to(global_position) < 78.0
	for n in _p:
		if n is CPUParticles3D:
			n.visible = pres
