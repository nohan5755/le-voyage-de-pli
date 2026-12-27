class_name Fabrique
## Petites briques communes à tout le jeu : maillages, matières, collisions, rayons, étiquettes
static var _r := PhysicsRayQueryParameters3D.new()


static func nuance(nom: String, p := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % nom)
	for k in p:
		m.set_shader_parameter(k, p[k])
	return m


static func poser(parent: Node, forme: Mesh, matiere: Material, pos := Vector3.ZERO) -> MeshInstance3D:
	## un maillage sans ombre portée
	var m := MeshInstance3D.new()
	m.mesh = forme
	m.material_override = matiere
	m.position = pos
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(m)
	return m


static func nappe(taille: Vector2) -> PlaneMesh:
	var q := PlaneMesh.new()
	q.size = taille
	return q


static func feuille(taille: Vector2) -> ArrayMesh:
	## une petite feuille pointue, pliée sur sa nervure
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var x := taille.x * 0.5
	var y := taille.y * 0.5
	var bord := [Vector2(-1, 0), Vector2(-0.55, 0.75), Vector2(0.05, 1.0), Vector2(0.55, 0.62), Vector2(1, 0)]
	for cote: float in [1.0, -1.0]:
		for k in range(1, 4):
			for p: Vector2 in [bord[0], bord[k], bord[k + 1]]:
				st.set_normal(Vector3(0, 0.45 * cote, 1).normalized())
				st.add_vertex(Vector3(p.x * x, p.y * y * cote, p.y * y * 0.4))
	return st.commit()


static func carre(taille: Vector2) -> QuadMesh:
	var q := QuadMesh.new()
	q.size = taille
	return q


static func tube(haut: float, bas: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = haut
	c.bottom_radius = bas
	c.height = h
	c.cap_top = false
	c.cap_bottom = false
	return c


static func capsule(r: float, h: float) -> CapsuleShape3D:
	var s := CapsuleShape3D.new()
	s.radius = r
	s.height = h
	return s


static func cylindre(r: float, h: float) -> CylinderShape3D:
	var s := CylinderShape3D.new()
	s.radius = r
	s.height = h
	return s


static func corps(parent: Node, forme: Shape3D, couche: int, pos := Vector3.ZERO) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.collision_layer = couche
	b.collision_mask = 0
	loger(b, forme, pos)
	parent.add_child(b)
	return b


static func loger(b: Node, forme: Shape3D, pos := Vector3.ZERO) -> CollisionShape3D:
	var c := CollisionShape3D.new()
	c.shape = forme
	c.position = pos
	b.add_child(c)
	return c


static func etiquette(parent: Node, taille: int, contour: int, pixel: float) -> Label3D:
	var b := Label3D.new()
	b.font = Papier.police("Gras")
	b.font_size = taille
	b.outline_size = contour
	b.outline_modulate = Color("3a2433")
	b.pixel_size = pixel
	b.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	b.visible = false
	b.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# tout contre la caméra, une étiquette boucherait la vue : elle s'efface
	b.visibility_range_begin = 2.2
	b.visibility_range_begin_margin = 0.8
	b.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	parent.add_child(b)
	return b


static func rayon(n: Node3D, de: Vector3, a: Vector3, couches := 1, sauf: Array[RID] = []) -> Dictionary:
	## premier obstacle entre deux points ; une seule requête, réemployée
	_r.from = de
	_r.to = a
	_r.collision_mask = couches
	_r.exclude = sauf
	return n.get_world_3d().direct_space_state.intersect_ray(_r)


static func cauchemar(persos: Node, type: String) -> Node3D:
	return persos.find_child(type.capitalize(), true, false)


static func studio(n: Node, ambiance: Color, force: float, soleil: Color, energie: float, sol: float) -> MeshInstance3D:
	## décor des contrôles visuels : ciel uni, soleil, sol vert
	var w := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("9fd6ea")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = ambiance
	e.ambient_light_energy = force
	w.environment = e
	n.add_child(w)
	var l := DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-42, -38, 0)
	l.light_color = soleil
	l.light_energy = energie
	l.shadow_enabled = true
	n.add_child(l)
	return poser(
		n, nappe(Vector2(sol, sol)), Palette.perso(Color("8fd05a"), false, Palette.CREME, Palette.BRUN, Palette.ROSE, 0.0)
	)


static func semis(parent: Node, forme: Mesh, matiere: Material, places: Array, pos := Vector3.ZERO) -> MultiMeshInstance3D:
	## la même pièce posée partout en un seul dessin ; places : [Transform3D] autour de pos
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = forme
	mm.instance_count = places.size()
	for i in places.size():
		mm.set_instance_transform(i, Transform3D(places[i].basis, places[i].origin - pos))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = matiere
	n.position = pos
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n)
	return n


static func grille(st: SurfaceTool, rangs: int, debut := 0, large := 9) -> void:
	## triangles d'une nappe de « large » points de large
	for j in rangs:
		for i in large - 1:
			var q := debut + j * large + i
			for s in [q, q + 1, q + large, q + 1, q + large + 1, q + large]:
				st.add_index(s)


static func photo(n: Node, chemin: String) -> void:
	await RenderingServer.frame_post_draw
	var i := n.get_viewport().get_texture().get_image()
	i.save_jpg(chemin, 0.9) if chemin.ends_with("jpg") else i.save_png(chemin)
