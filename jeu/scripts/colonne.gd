class_name Colonne extends Node3D
## Une colonne d'air qui porte Pli : un voile qui ondule, des rubans de vent en hélice, ce qu'elle arrache au sol, et ses remous en bas et en haut.
## Le dessin seulement : la montée se calcule dans joueur.gd, à partir de [base, rayon, hauteur]
const PRINTEMPS := ["ff9fbe", "ffd3e0", "fff6e2", "a8dc4a", "ffd34d"]
const AUTOMNE := ["ff8a2c", "ffc53d", "d9402e", "e86f8a", "f3d9a0"]
const SONGE := ["ffe08a", "8ff0e6", "ffffff", "c9a8ff", "ffd34d"]
static var _voile: Mesh
static var _rubans := {}
var _remous: MeshInstance3D


func _init(bruit: Texture2D, r: float, h: float, couleurs: Array, force := 1.0, sol := true, teinte := Color("dcfaff")) -> void:
	var p := {"rayon": r, "haut": h, "force": force, "teinte": teinte, "bruit": bruit}
	if not _voile:
		_voile = _fuseau()
	for k in 2:
		var v := Fabrique.poser(
			self,
			_voile,
			Fabrique.nuance("colonne", p.merged({"rayon": r * (1.0 if k == 0 else 0.66), "sens": 1.0 if k == 0 else -0.7}, true))
		)
		v.custom_aabb = AABB(Vector3(-r * 1.6, 0, -r * 1.6), Vector3(r * 3.2, h * 1.1, r * 3.2))
	var n := clampi(int(5 + r * h * 0.20), 6, 16)
	if not _rubans.has(n):
		_rubans[n] = _brins(n)
	Fabrique.poser(self, _rubans[n], Fabrique.nuance("ruban_air", p)).custom_aabb = AABB(
		Vector3(-r * 1.6, 0, -r * 1.6), Vector3(r * 3.2, h * 1.1, r * 3.2)
	)
	_envol(p, couleurs, int(8 + r * h * 0.55))
	if sol:
		_remous = Fabrique.poser(
			self, Fabrique.nappe(Vector2.ONE * r * 3.0), Fabrique.nuance("tourbillon", p), Vector3(0, 0.14, 0)
		)
		_remous.visibility_range_end = 70.0
	Fabrique.poser(
		self,
		Fabrique.nappe(Vector2.ONE * r * 4.6),
		Fabrique.nuance("tourbillon", p.merged({"cime": 1.0})),
		Vector3(0, h * 0.97, 0)
	)


static func du_monde(m: Monde, q: Array) -> Colonne:
	## q : [pied, rayon, hauteur, au sol ?] ; les couleurs suivent la saison de l'île
	var sud: bool = q[0].z > 70.0
	var c := Colonne.new(m.bruit, q[1], q[2], AUTOMNE if sud else PRINTEMPS, 1.0, sud or q[3])
	m.add_child(c)
	c.position = q[0]
	return c


func se_lever() -> void:
	scale = Vector3(0.35, 0.02, 0.35)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "scale:y", 1.0, 1.1)
	t.tween_property(self, "scale:x", 1.0, 0.7)
	t.tween_property(self, "scale:z", 1.0, 0.7)
	Sons.jouer("souffle", -9, 0.75, 0.1)


func retomber() -> void:
	var t := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	t.tween_property(self, "scale", Vector3(0.5, 0.02, 0.5), 0.8)
	t.tween_callback(queue_free)


func _envol(p: Dictionary, couleurs: Array, n: int) -> void:
	var g := RandomNumberGenerator.new()
	g.seed = n * 7
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.use_colors = true
	mm.mesh = Fabrique.feuille(Vector2(0.24, 0.15))
	mm.instance_count = n
	for i in n:
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * g.randf_range(0.7, 1.35)), Vector3.ZERO))
		mm.set_instance_custom_data(i, Color(g.randf(), g.randf(), g.randf(), g.randf()))
		mm.set_instance_color(i, Color(couleurs[i % couleurs.size()]).srgb_to_linear())
	var m := MultiMeshInstance3D.new()
	m.multimesh = mm
	m.material_override = Fabrique.nuance("envol", {"rayon": p.rayon, "haut": p.haut, "lueur": 0.6 if couleurs == SONGE else 0.0})
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.custom_aabb = AABB(Vector3(-p.rayon * 1.6, 0, -p.rayon * 1.6), Vector3(p.rayon * 3.2, p.haut * 1.1, p.rayon * 3.2))
	m.visibility_range_end = 85.0
	add_child(m)


static func _fuseau() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 21:
		for i in 33:
			st.set_uv(Vector2(i / 32.0, j / 20.0))
			st.set_normal(Vector3.RIGHT)
			st.add_vertex(Vector3(cos(i / 32.0 * TAU), j / 20.0, sin(i / 32.0 * TAU)))
	Fabrique.grille(st, 20, 0, 33)
	return st.commit()


static func _brins(n: int) -> ArrayMesh:
	var g := RandomNumberGenerator.new()
	g.seed = 5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in n:
		var c := Color(g.randf(), (k + 0.4 * g.randf()) / n, g.randf(), g.randf())
		for i in 37:
			for j in 2:
				st.set_color(c)
				st.set_uv(Vector2(i / 36.0, j))
				st.set_normal(Vector3.UP)
				st.add_vertex(Vector3(i / 36.0, j, k))
		Fabrique.grille(st, 36, k * 74, 2)
	return st.commit()
