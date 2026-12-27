class_name Allure
## Le mode performance : ce qu'on allège pour un petit Mac, sans toucher aux couleurs, aux animations ni à la netteté de l'interface.
## Chaque levier se coupe et se remet sans relancer le jeu ; « perf » dans essai.gd mesure ce que chacun fait gagner
const LEVIERS := ["definition", "ombres", "contact", "herbe", "details"]
static var _actifs: Array = []


static func choisir(leger: bool) -> void:
	_actifs = LEVIERS.duplicate() if leger else []


static func a(n: String) -> bool:
	return n in _actifs


static func image(v: Viewport, h: float) -> void:
	## l'image 3D est plafonnée en hauteur, l'interface reste à la définition de l'écran.
	## Allégée, elle est calculée plus petite puis agrandie en gardant ses bords nets, au lieu d'être étirée
	var e := clampf((900.0 if a("definition") else 1250.0) / maxf(h, 1.0), 0.4, 1.0)
	v.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if a("definition") and e < 0.99 else Viewport.SCALING_3D_MODE_BILINEAR
	v.fsr_sharpness = 1.4  # plus bas, l'accentuation fait ressortir le grain des ombres
	v.scaling_3d_scale = e
	v.mesh_lod_threshold = 2.0 if a("details") else 1.0
	var o := a("ombres")
	RenderingServer.directional_shadow_atlas_set_size(2048 if o else 4096, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(
		RenderingServer.SHADOW_QUALITY_SOFT_LOW if o else RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM  # le second est celui de project.godot
	)


static func monde(m: Monde) -> void:
	var s := m.soleil
	s.directional_shadow_max_distance = 46.0 if a("ombres") else 72.0
	s.directional_shadow_blend_splits = not a("ombres")
	s.shadow_blur = 0.7 if a("ombres") else 1.3  # un bord plus franc : le filtre léger y laisserait du grain
	m.env.ssao_enabled = not a("contact")
	for n: MultiMeshInstance3D in m.get_tree().get_nodes_in_group("herbe"):
		# un brin sur trois en moins, tirés au hasard : la prairie garde sa forme ; au loin, elle rejoint plus tôt la couleur du sol
		var t: int = n.multimesh.instance_count
		n.multimesh.visible_instance_count = ceili(t * 0.66) if a("herbe") else -1
		n.visibility_range_begin = float(n.get_meta("debut")) * (0.72 if a("herbe") else 1.0)
		n.visibility_range_end = float(n.get_meta("portee")) * (0.72 if a("herbe") else 1.0)
		(n.material_override as ShaderMaterial).set_shader_parameter("loin_", 0.72 if a("herbe") else 1.0)
	for n: MeshInstance3D in m.get_tree().get_nodes_in_group("decor"):
		n.lod_bias = 1.2 if a("details") else 2.5
