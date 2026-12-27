class_name Ressorts extends SkeletonModifier3D


## Queue et oreilles : chaque os suit l'animation avec du retard et du rebond
class Maillon:
	var os: int
	var l: float
	var p := Vector3.INF
	var v := Vector3.ZERO
	var k: float
	var a: float
	var g: float


var maillons: Array[Maillon] = []


func ajouter(sk: Skeleton3D, noms: Array, k: float, a: float, g: float) -> void:
	for i in noms.size():
		var m := Maillon.new()
		m.os = sk.find_bone(noms[i])
		m.k = k * (1.0 - 0.09 * i)
		m.a = a
		m.g = g
		m.l = sk.get_bone_rest(sk.find_bone(noms[i + 1])).origin.length() if i + 1 < noms.size() else 0.14
		maillons.append(m)


func _process_modification_with_delta(d: float) -> void:
	var sk := get_skeleton()
	if not sk:
		return
	d = minf(d, 0.033)
	var G := sk.global_transform
	var I := G.affine_inverse()
	for m in maillons:
		var P := sk.get_bone_global_pose(m.os)
		var but := G * (P * Vector3(0, m.l, 0))
		if not m.p.is_finite() or m.p.distance_squared_to(but) > 4.0:
			m.p = but
			m.v = Vector3.ZERO
		m.v += ((but - m.p) * m.k + Vector3(0, -m.g, 0)) * d
		m.v *= exp(-m.a * d)
		m.p += m.v * d
		var o := P.origin
		var a := (P * Vector3(0, m.l, 0) - o).normalized()
		var b := (I * m.p - o).normalized()
		if a.dot(b) < 0.15:
			b = a.slerp(b, 0.5).normalized()
		m.p = G * (o + b * m.l)
		var q := Quaternion(a, b) if a.dot(b) < 0.99999 else Quaternion.IDENTITY
		sk.set_bone_global_pose(m.os, Transform3D(Basis(q) * P.basis, o))
