class_name Vie extends Node3D
## Les petites vies de l'archipel : papillons, lucioles, fumées, mouettes, canards, traits de vent. Rien d'utile, tout ce qui respire
## d'où sort la fumée, dans le repère de chaque maison
const CHEMINEES := {
	"Relais": Vector3(-1.3, 5.3, -1.0),
	"Maison": Vector3(-0.9, 4.6, 0.8),
	"Maison2": Vector3(-0.9, 4.6, 0.8),
	"Maison3": Vector3(-0.9, 6.5, 0.8),
	"Maison4": Vector3(-0.9, 4.55, 0.8),
	"Maison5": Vector3(-0.9, 4.75, 0.8),
	"MaisonPli": Vector3(-1.42, 4.72, -0.91),
	"Citrouillette": Vector3(-1.15, 3.95, -0.55),
	"Bolet": Vector3(-1.25, 5.75, 0.95)
}
var ile: Terrain
var _oiseaux: Array = []
var _bande: Array = []
var _ronde: Curve3D
var _traits: Array = []
var _t := 0.0
var _g := RandomNumberGenerator.new()


func _init(t: Terrain, graine := 3) -> void:
	ile = t
	_g.seed = graine


func _semis(forme: Mesh, matiere: Material, places: Array, couleurs := [], portee := 90.0) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.use_colors = not couleurs.is_empty()
	mm.mesh = forme
	mm.instance_count = places.size()
	for i in places.size():
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, places[i]))
		mm.set_instance_custom_data(i, Color(_g.randf(), _g.randf(), _g.randf(), _g.randf()))
		if couleurs:
			mm.set_instance_color(i, Color(couleurs[(i + places.size()) % couleurs.size()]).srgb_to_linear())
	var m := MultiMeshInstance3D.new()
	m.multimesh = mm
	m.material_override = matiere
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.extra_cull_margin = 6.0
	add_child(m)
	return m


func papillons(n: int, couleurs: Array) -> void:
	## chacun a sa fleur ; par paquets voisins, pour que la carte graphique ignore ceux qu'on ne voit pas
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s: float in [-1.0, 1.0]:
		for q in [
			[Vector3(0, 0, 0.05), Vector3(s * 0.15, 0, 0.13), Vector3(s * 0.12, 0, 0.0)],
			[Vector3(0, 0, 0.05), Vector3(s * 0.12, 0, 0.0), Vector3(0, 0, -0.02)],
			[Vector3(0, 0, 0.0), Vector3(s * 0.11, 0, -0.01), Vector3(s * 0.08, 0, -0.10)],
			[Vector3(0, 0, 0.0), Vector3(s * 0.08, 0, -0.10), Vector3(0, 0, -0.05)]
		]:
			for v: Vector3 in q:
				st.set_uv(Vector2(1.0 if absf(v.x) < 0.01 else (0.55 if absf(v.x) > 0.14 else 0.0), 0))
				st.set_normal(Vector3.UP)
				st.add_vertex(v)
	var forme := st.commit()
	var cases := {}
	var F: Array = ile.plan.Fleurs
	for i in n:
		var f: Array = F[_g.randi() % F.size()]
		cases.get_or_add(Vector2i(floori(f[0] / 40.0), floori(f[2] / 40.0)), []).append(Vector3(f[0], f[1], f[2]))
	var mt := ile._mat("papillon")
	for k in cases:
		_semis(forme, mt, cases[k], couleurs).visibility_range_end = 95.0


func lucioles(noms: Array, n: int) -> void:
	var L := []
	for k in noms:
		L.append_array(ile.plan.get(k, []))
	var P := []
	for i in n:
		var v: Array = L[_g.randi() % L.size()]
		var a := _g.randf() * TAU
		P.append(Vector3(v[0] + cos(a) * 1.6, v[1] + 0.2, v[2] + sin(a) * 1.6))
	_semis(Fabrique.carre(Vector2.ONE), ile._mat("luciole"), P)


func fumees() -> void:
	## un panache par cheminée ; le premier du village n'a pas la même allure que le dernier
	var q := Fabrique.carre(Vector2(2, 2))
	var mt := ile._mat("fumee")
	for n in CHEMINEES:
		for v in ile.plan.get(n, []):
			var p: Vector3 = Vector3(v[0], v[1] + 0.12, v[2]) + Basis(Vector3.UP, deg_to_rad(v[3])) * CHEMINEES[n] * float(v[4])
			var m := Fabrique.poser(self, q, mt, p)
			m.custom_aabb = AABB(Vector3(-5, -1.5, -5), Vector3(10, 9, 10))
			m.set_instance_shader_parameter("graine", _g.randf())
			m.set_instance_shader_parameter("ampleur", _g.randf_range(0.82, 1.08) * float(v[4]))


func mouettes(centres: Array) -> void:
	## centres : [position, rayon, combien]
	var mt := ile._mat("vivant", {"aile": 1.0, "lisere": 0.0})
	for c in centres:
		for i in int(c[2]):
			var p := Node3D.new()
			add_child(p)
			p.position = c[0] + Vector3(0, _g.randf_range(-2.5, 3.5), 0)
			var m := Fabrique.poser(p, ile.mailles["Mouette"], mt, Vector3(0, 0, c[1] * _g.randf_range(0.7, 1.2)))
			m.scale = Vector3.ONE * _g.randf_range(0.9, 1.25)
			m.rotation.x = 0.30
			_oiseaux.append([p, _g.randf_range(0.16, 0.26), _g.randf() * TAU])


func canards(points: Array, y: float) -> void:
	## la cane mène la ronde, les petits suivent à la queue leu leu, le colvert ferme la marche
	_ronde = Curve3D.new()
	var n := points.size()
	for i in n + 1:
		var t: Vector2 = (points[(i + 1) % n] - points[(i - 1 + n) % n]) * 0.17
		var p: Vector2 = points[i % n]
		_ronde.add_point(Vector3(p.x, y, p.y), -Vector3(t.x, 0, t.y), Vector3(t.x, 0, t.y))
	for q in [["Cane", 0.0], ["Caneton", 0.75], ["Caneton", 1.2], ["Caneton", 1.62], ["Caneton", 2.1], ["Colvert", 3.1]]:
		var m := Fabrique.poser(self, ile.mailles[q[0]], ile.mat_decor)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		m.visibility_range_end = 80.0
		_bande.append([m, q[1], _g.randf() * 9.0])


func feu(p: Vector3) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 9:
		var h := j / 8.0
		var r := 0.30 * sin(minf(h * 1.25 + 0.28, 1.0) * PI) * (1.0 - h * 0.35) + 0.01
		for i in 13:
			var a := i / 12.0 * TAU
			st.set_uv(Vector2(i / 12.0, h))
			st.set_normal(Vector3(cos(a), 0.35, sin(a)).normalized())
			st.add_vertex(Vector3(cos(a) * r, h * 0.95, sin(a) * r))
	Fabrique.grille(st, 8, 0, 13)
	Fabrique.poser(self, st.commit(), ile._mat("flamme"), p).visibility_range_end = 70.0
	var o := Node3D.new()
	add_child(o)
	o.position = p + Vector3(0, 0.45, 0)
	Effets.halo(o, Color("ff9a3c"), 1.5, 0.32).visibility_range_end = 70.0


func traits_de_vent(n: int) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 49:
		for j in 2:
			st.set_uv(Vector2(i / 48.0, j))
			st.add_vertex(Vector3(i / 4.0, j, 0))
	Fabrique.grille(st, 48, 0, 2)
	var f := st.commit()
	for i in n:
		var m := Fabrique.poser(self, f, ile._mat("trait_vent"))
		m.extra_cull_margin = 8.0
		m.visible = false
		_traits.append([m, -1.5 - 1.7 * i])


func _process(d: float) -> void:
	_t += d
	for o in _oiseaux:
		o[0].rotation.y = o[2] - _t * o[1]
	if _ronde:
		var L := _ronde.get_baked_length()
		var tete := _t * 0.42
		for q in _bande:
			var u: float = fposmod(tete - q[1] - 0.12 * sin(_t * 0.5 + q[2]), L)
			var a := _ronde.sample_baked(u, true)
			var b := _ronde.sample_baked(fposmod(u + 0.25, L), true) - a
			var m: MeshInstance3D = q[0]
			m.position = a + Vector3(0, 0.012 * sin(_t * 2.1 + q[2]), 0)
			if b.length_squared() > 0.0001:
				m.rotation = Vector3(0.05 * sin(_t * 3.4 + q[2]), atan2(-b.z, b.x), 0.03 * sin(_t * 1.7 + q[2]))
	var c := get_viewport().get_camera_3d()
	for q in _traits:
		q[1] += d * 0.42
		var m: MeshInstance3D = q[0]
		if q[1] >= 1.0 and c:
			# il renaît devant la caméra, un peu en amont du vent
			q[1] = -_g.randf_range(0.2, 1.6)
			var v := c.global_position - c.global_basis.z * _g.randf_range(9.0, 22.0)
			m.global_position = (
				Vector3(v.x, c.global_position.y, v.z)
				+ Vector3(_g.randf_range(-9, 1), _g.randf_range(-0.4, 4.5), _g.randf_range(-6, 6))
			)
			m.rotation.y = -atan2(0.35, 1.0) + _g.randf_range(-0.25, 0.25)
			(m.material_override as ShaderMaterial).set_shader_parameter("boucle", 1.0 if _g.randf() < 0.55 else 0.0)
		m.visible = q[1] > 0.0
		if m.visible:
			(m.material_override as ShaderMaterial).set_shader_parameter("age", q[1])
