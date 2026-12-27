class_name Meteo extends Node3D
## Le temps qu'il fait : de courts épisodes entre deux longues éclaircies. Jamais plus d'une minute de pluie, et toujours un arc-en-ciel après
const DUREES := {"averse": [48.0, 66.0], "arc": [42.0, 42.0], "brume": [55.0, 75.0], "vent": [45.0, 65.0], "beau": [120.0, 185.0]}
const NOMS := {"averse": "Averse", "arc": "Arc-en-ciel", "brume": "Brume du matin", "vent": "Grand vent", "beau": "Beau temps"}
const REPOS := 330.0  ## entre deux averses, au moins

signal change(temps: String)

var av: Node
var monde: Monde
var temps := "beau"
var reste := 140.0
var gris := 0.0  ## le ciel couvert
var pluie := 0.0
var mouille := 0.0  ## le sol : il se mouille vite et sèche doucement
var arc := 0.0
var brume := 0.0
var rafale := 0.0
var fige := false  ## les essais et les cinématiques choisissent leur temps
var _depuis := 200.0
var _gouttes: MultiMeshInstance3D
var _ronds: MultiMeshInstance3D
var _ages := PackedFloat32Array()
var _souffle := 0.0
var _feuille := 0.0
var _trempe := 0.0
var _suite := 0


func preparer(a: Node) -> void:
	av = a
	monde = a.monde
	var q := Fabrique.carre(Vector2.ONE)
	_gouttes = _semis(q, "pluie", 2600)
	_gouttes.custom_aabb = AABB(Vector3.ONE * -4000.0, Vector3.ONE * 8000.0)
	_ronds = _semis(Fabrique.nappe(Vector2(0.42, 0.42)), "rond", 46)
	_ronds.custom_aabb = _gouttes.custom_aabb
	_ages.resize(46)
	for i in 46:
		_ages[i] = randf()


func _semis(forme: Mesh, matiere: String, n: int) -> MultiMeshInstance3D:
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.use_custom_data = true
	m.mesh = forme
	m.instance_count = n
	for i in n:
		m.set_instance_transform(i, Transform3D(Basis(), Vector3(0, -500, 0)))
	var s := MultiMeshInstance3D.new()
	s.multimesh = m
	s.material_override = monde._mat(matiere)
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.visible = false
	add_child(s)
	return s


func pleut() -> bool:
	return pluie > 0.25


func mettre(t: String, duree := -1.0, net := false) -> void:
	## change de temps ; net : sans fondu, pour une coupe
	temps = t
	reste = duree if duree > 0.0 else randf_range(DUREES[t][0], DUREES[t][1])
	if t == "averse":
		_depuis = 0.0
	if net:
		_viser(1000.0)
	change.emit(t)


func _suivant() -> void:
	var h := monde.heure
	if temps == "averse":
		mettre("arc")
		return
	if temps != "beau":
		mettre("beau")
		return
	# la pluie seulement en plein jour : l'arc-en-ciel a besoin du soleil
	_suite += 1
	if _depuis > REPOS and h > 0.06 and h < 0.60 and _suite % 2 == 0:
		mettre("averse")
	else:
		mettre("vent")


func _process(d: float) -> void:
	if not av.commence or monde.dedans:
		if monde.dedans and (gris + pluie + brume + rafale + arc + mouille) > 0.0:
			_calmer()
		return
	if not fige and av.mission >= 2:
		_horloge(d)
	_viser(d * (3.0 if av.cinema.actif else 1.0))
	_pleuvoir(d)
	_venter(d)
	_pli(d)


func _horloge(d: float) -> void:
	_depuis += d
	reste -= d
	if av.occupe or av.cinema.actif:
		if temps != "beau":
			mettre("beau", 40.0)
	elif reste < 0.0:
		_suivant()
	elif temps == "beau" and monde.heure > 0.985 and monde.heure < 0.99:
		mettre("brume")


func _calmer() -> void:
	gris = 0.0
	pluie = 0.0
	brume = 0.0
	rafale = 0.0
	arc = 0.0
	mouille = 0.0
	_gouttes.visible = false
	_ronds.visible = false
	Sons.tenir("pluie", 0.0)
	_dire()


func _viser(d: float) -> void:
	var a := temps == "averse"
	gris = move_toward(gris, 1.0 if a else 0.0, d / (6.0 if a else 9.0))
	# le ciel se couvre d'abord, la pluie vient ensuite ; elle cesse avant que le ciel ne s'ouvre
	pluie = move_toward(pluie, 1.0 if a and gris > 0.55 and reste > 3.0 else 0.0, d / 4.0)
	mouille = move_toward(mouille, 1.0 if pluie > 0.3 else 0.0, d / (14.0 if pluie > 0.3 else 75.0))
	arc = move_toward(arc, 1.0 if temps == "arc" and reste > 8.0 else 0.0, d / 7.0)
	brume = move_toward(brume, 1.0 if temps == "brume" and reste > 12.0 else 0.0, d / 12.0)
	rafale = move_toward(rafale, 1.0 if temps == "vent" else 0.0, d / 5.0)
	_dire()


func _dire() -> void:
	monde.couvert = smoothstep(0.0, 1.0, gris)
	monde.brume = smoothstep(0.0, 1.0, brume)
	monde.arc = arc * (1.0 - monde.nuit)
	RenderingServer.global_shader_parameter_set("mouille", mouille)
	RenderingServer.global_shader_parameter_set("pluie", pluie)
	RenderingServer.global_shader_parameter_set("rafale", rafale * (0.75 + 0.25 * sin(_souffle * 0.7)))
	av.joueur.rafale = rafale


func _pleuvoir(d: float) -> void:
	_gouttes.visible = pluie > 0.01
	_ronds.visible = _gouttes.visible
	Sons.tenir("pluie", pluie * (0.75 if not av.ui.dialogue else 0.4))
	if not _gouttes.visible:
		return
	(_gouttes.material_override as ShaderMaterial).set_shader_parameter("force", pluie)
	var c := get_viewport().get_camera_3d()
	if not c:
		return
	var m := _ronds.multimesh
	var tirs := 0
	for i in _ages.size():
		_ages[i] += d * 2.6
		if _ages[i] >= 1.0 and tirs < 5 and randf() < pluie:
			# la goutte suivante tombe ailleurs, devant la caméra
			tirs += 1
			var a := c.global_rotation.y + PI + randf_range(-0.85, 0.85)
			var p := c.global_position + Vector3(sin(a), 0, cos(a)) * randf_range(2.5, 13.0)
			var r := Fabrique.rayon(av.joueur, p + Vector3(0, 7, 0), p - Vector3(0, 14, 0), 1)
			if r and r.normal.y > 0.7:
				_ages[i] = 0.0
				m.set_instance_transform(
					i,
					Transform3D(
						Basis(Quaternion(Vector3.UP, r.normal)).scaled(Vector3.ONE * randf_range(0.6, 1.1)),
						r.position + r.normal * 0.03
					)
				)
		m.set_instance_custom_data(i, Color(minf(_ages[i], 1.0), 0, 0))


func _venter(d: float) -> void:
	_souffle += d
	if rafale < 0.2:
		return
	_feuille -= d
	if _feuille < 0.0:
		# des feuilles et des pétales traversent la vue
		_feuille = randf_range(0.10, 0.26) / rafale
		var c := get_viewport().get_camera_3d()
		if c:
			var u := Vector3(1, 0, 0.35).normalized()
			var p := c.global_position - c.global_basis.z * randf_range(5.0, 13.0) - u * randf_range(3.0, 9.0)
			p.y = av.joueur.global_position.y + randf_range(0.3, 3.6)
			var au: bool = p.z > 74.0
			var cols := ["e8963a", "d9562e", "f0c04a"] if au else ["a5d84e", "ffb3cd", "7fc24a"]
			Effets.gerbe(p, 1, Color(cols.pick_random()), 1.5, 8.5, (u + Vector3(0, 0.12, 0)).normalized(), 9, 1.3, 1.7, "petale")
	if fmod(_souffle, 9.0) < d:
		Sons.jouer("rafale", -13 + 4 * rafale, randf_range(0.85, 1.1))


func _pli(d: float) -> void:
	## trempé, il s'ébroue dès que la pluie s'arrête
	var j: Joueur = av.joueur
	if pluie > 0.5:
		_trempe = minf(_trempe + d, 6.0)
	elif pluie < 0.05 and _trempe > 4.0 and av._libre() and j.velocity.length() < 0.3 and not av.ui.dialogue:
		_trempe = 0.0
		j.ebrouer()
