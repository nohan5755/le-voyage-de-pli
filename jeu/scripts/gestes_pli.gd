class_name GestesPli extends SkeletonModifier3D
## Pose les gestes d'acteur sur le squelette du renard, par-dessus l'animation en cours
var a: Acteur
var poids := 0.0
var actif := false
var _os := {}
var _or := 0.0
var visage: Visage
var _tq := 0.0
## pose réellement affichée : hors d'ici, le squelette ne rend que l'animation, sans les gestes
var pattes: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var torse := Transform3D.IDENTITY


func _capter(sk: Skeleton3D) -> void:
	for i in 2:
		var P := sk.get_bone_global_pose(_os[["handL", "handR"][i]])
		pattes[i] = P * Vector3(0, 0.035, 0)
	torse = sk.get_bone_global_pose(_os.chest)


func preparer(sk: Skeleton3D) -> void:
	var s := "." if sk.find_bone("ear1.L") >= 0 else "_"
	for n in ["spine", "chest", "head", "tail1", "tail3"]:
		_os[n] = sk.find_bone(n)
	for n in ["arm", "forearm", "hand", "ear1"]:
		for c in ["L", "R"]:
			_os[n + c] = sk.find_bone(n + s + c)


func _tourne(sk: Skeleton3D, n: String, r: Basis) -> void:
	var P := sk.get_bone_global_pose(_os[n])
	sk.set_bone_global_pose(_os[n], Transform3D(r * P.basis, P.origin))


func _process_modification_with_delta(d: float) -> void:
	var sk := get_skeleton()
	if not sk or not a:
		return
	poids = move_toward(poids, 1.0 if actif else 0.0, d * 3.6)
	if poids <= 0.0:
		_capter(sk)
		return
	var k := poids * poids * (3.0 - 2.0 * poids)
	var x := a.x
	_tq += d * (5.0 + 4.0 * clampf(x[Acteur.QU], -0.8, 2.0))
	var hu := (
		{"joie": 0.25, "peur": -0.75, "triste": -0.85, "effort": -0.45, "mal": -0.8, "fier": 0.2}.get(visage.humeur, 0.0) as float
	)
	_or = lerpf(_or, hu, 1.0 - exp(-9.0 * d))
	_tourne(sk, "spine", Basis.from_euler(Vector3(x[Acteur.CX] * 0.55, x[Acteur.CY] * 0.5, x[Acteur.CZ] * 0.6) * k))
	_tourne(sk, "chest", Basis.from_euler(Vector3(x[Acteur.CX] * 0.55, x[Acteur.CY] * 0.5, x[Acteur.CZ] * 0.5) * k))
	_tourne(sk, "head", Basis.from_euler(Vector3(x[Acteur.TX] - x[Acteur.CX] * 0.7, x[Acteur.TY], x[Acteur.TZ]) * k))
	for c in ["L", "R"]:
		var s := 1.0 if c == "L" else -1.0
		var lx := x[Acteur.LX if c == "L" else Acteur.RX]
		var lz := x[Acteur.LZ if c == "L" else Acteur.RZ]
		_tourne(sk, "arm" + c, Basis.from_euler(Vector3(-lx * 0.86, 0, s * lz * 0.8) * k))
		_tourne(
			sk,
			"forearm" + c,
			Basis.from_euler(Vector3(-0.34 * clampf(lx, 0.0, 2.0) - 0.5 * maxf(-lz, 0.0), -s * 1.6 * maxf(-lz, 0.0), 0) * k)
		)
		_tourne(
			sk,
			"ear1" + c,
			Basis.from_euler(Vector3(minf(_or, 0.0) * 0.75, 0, s * (minf(_or, 0.0) * -0.55 - maxf(_or, 0.0) * 0.4)) * k)
		)
	var w := (0.16 + 0.22 * clampf(x[Acteur.QU], -0.6, 2.0)) * sin(_tq) * k
	_tourne(sk, "tail1", Basis(Vector3.UP, w))
	_tourne(sk, "tail3", Basis(Vector3.UP, w * 0.8))
	_capter(sk)
