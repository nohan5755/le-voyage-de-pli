class_name Palette
## Couleurs du jeu et fabrique de matières
const ROUX := Color("f07c2a")
const CREME := Color("fff0da")
const BRUN := Color("4b2c36")
const ROSE := Color("f6b9a0")
const LAGON := Color("16869a")
const OR := Color("ffc53d")
const NUIT := Color("23324f")
const PAPIER := Color("fff6e2")
const CUIR := Color("a8612f")
static var _cache := {}


static func perso(base: Color, champs := false, c1 := CREME, c2 := BRUN, c3 := ROSE, contour := 1.0) -> ShaderMaterial:
	var k := "%s%s%s%s%s%s" % [base, champs, c1, c2, c3, contour]
	if _cache.has(k):
		return _cache[k]
	var m := Fabrique.nuance("perso", {"base": base, "c1": c1, "c2": c2, "c3": c3, "champs": champs})
	if contour > 0.0:
		m.next_pass = Fabrique.nuance("contour", {"epais": contour})
	_cache[k] = m
	return m


static func matiere(nom: String) -> Material:
	match nom:
		"peau":
			return perso(ROUX, true)
		"casquette":
			return perso(LAGON, true, OR, NUIT, LAGON)
		"cuir_sac":
			return perso(CUIR, true, Color("8a4b26"), CUIR, CUIR)
		"cuir":
			return perso(Color("7e4526"), false, CREME, BRUN, ROSE, 0.0)
		"cape":
			return perso(LAGON)
		"or":
			return perso(OR, false, CREME, BRUN, ROSE, 0.6)
		"papier":
			return perso(PAPIER)
		"nez":
			return perso(Color("2e1c28"), false, CREME, BRUN, ROSE, 0.0)
	return null


static func habiller(racine: Node) -> Dictionary:
	## remplace les matières importées ; renvoie les yeux et la bouche, propres à ce personnage
	var vis := {"yeux": []}
	for m: MeshInstance3D in racine.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var n: String = m.mesh.surface_get_material(i).resource_name if m.mesh.surface_get_material(i) else ""
			if n.begins_with("oeil"):
				var o := Fabrique.nuance("oeil")
				o.render_priority = 1
				o.set_shader_parameter("cote", 1.0 if n.ends_with("L") else -1.0)
				m.set_surface_override_material(i, o)
				vis.yeux.append(o)
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			elif n.begins_with("k:"):
				var h := n.substr(2).get_slice(".", 0).split(",")
				while h.size() < 4:
					h.append(h[0])
				m.set_surface_override_material(i, perso(Color(h[0]), true, Color(h[1]), Color(h[2]), Color(h[3])))
			elif n == "bouche" or n == "gueule":
				var b := Fabrique.nuance(n)
				b.render_priority = 1
				m.set_surface_override_material(i, b)
				vis.bouche = b
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			else:
				var x := matiere(n)
				if x:
					m.set_surface_override_material(i, x)
	return vis


static func incarner(p: Node3D, source: Node3D, reglages: Dictionary) -> Array:
	## copie le modèle sous ce personnage, l'habille et lui donne un visage ; rend [modèle, visage]
	var m: Node3D = source.duplicate()
	p.add_child(m)
	m.position = Vector3.ZERO
	var vis := Visage.new()
	p.add_child(vis)
	var v := habiller(m)
	vis.preparer(v)
	for y: ShaderMaterial in v.yeux:
		for k in reglages:
			y.set_shader_parameter(k, reglages[k])
	return [m, vis]


static func propre(x: MeshInstance3D) -> ShaderMaterial:
	## détache la matière de ce maillage pour qu'il puisse luire seul ; rien si elle n'est pas de ce type
	var q := x.get_surface_override_material(0) as ShaderMaterial
	if not q or not q.shader.resource_path.ends_with("perso.gdshader"):
		return null
	q = q.duplicate()
	x.set_surface_override_material(0, q)
	return q
