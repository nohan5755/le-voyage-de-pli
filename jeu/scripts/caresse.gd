class_name Caresse extends SkeletonModifier3D
## Pose les deux pattes du renard exactement là où le jeu le demande (coude calculé), et tourne sa tête vers qui il cajole
# ce qu'il faudrait avancer pour que la main touche
var actif := false
var poids := 0.0
var buts: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var tourne := 0.0
var penche := 0.0
var manque := 0.0
var _os := {}


func preparer(sk: Skeleton3D) -> void:
	var s := "." if sk.find_bone("ear1.L") >= 0 else "_"
	_os.head = sk.find_bone("head")
	_os.neck = sk.find_bone("neck")
	for n in ["arm", "forearm", "hand"]:
		for c in ["L", "R"]:
			_os[n + c] = sk.find_bone(n + s + c)


func paume(sk: Skeleton3D, c: String) -> Vector3:
	return sk.get_bone_global_pose(_os["hand" + c]) * Vector3(0, 0.045, 0)


func _process_modification_with_delta(d: float) -> void:
	var sk := get_skeleton()
	if not sk:
		return
	poids = move_toward(poids, 1.0 if actif else 0.0, d * 3.4)
	if poids <= 0.0:
		return
	var k := poids * poids * (3.0 - 2.0 * poids)
	var I := sk.global_transform.affine_inverse()
	for n in ["neck", "head"]:
		var P := sk.get_bone_global_pose(_os[n])
		sk.set_bone_global_pose(
			_os[n], Transform3D(Basis.from_euler(Vector3(0.04, tourne * 0.5, penche * 0.5) * k) * P.basis, P.origin)
		)
	manque = 0.0
	for i in 2:
		var c: String = ["L", "R"][i]
		var a := sk.get_bone_global_pose(_os["arm" + c])
		var b := sk.get_bone_global_pose(_os["forearm" + c]).origin
		var h := paume(sk, c)
		var t := h.lerp(I * buts[i], k)
		var l1 := a.origin.distance_to(b)
		var l2 := b.distance_to(h)
		var v := t - a.origin
		if i == 1 and k > 0.6:
			manque = maxf(v.length() - (l1 + l2) * 0.97, -0.05)
		var D := clampf(v.length(), 0.06, (l1 + l2) * 0.995)
		var u := v.normalized()
		var ca := clampf((l1 * l1 + D * D - l2 * l2) / (2.0 * l1 * D), -1.0, 1.0)
		# le coude reste en bas et un peu écarté
		var pole := Vector3(0.55 if i == 0 else -0.55, -1.0, -0.25)
		var f := (pole - u * pole.dot(u)).normalized()
		var coude := a.origin + u * ca * l1 + f * sqrt(1.0 - ca * ca) * l1
		sk.set_bone_global_pose(
			_os["arm" + c],
			Transform3D(Basis(Quaternion((b - a.origin).normalized(), (coude - a.origin).normalized())) * a.basis, a.origin)
		)
		var B := sk.get_bone_global_pose(_os["forearm" + c])
		h = paume(sk, c)
		sk.set_bone_global_pose(
			_os["forearm" + c],
			Transform3D(
				Basis(Quaternion((h - B.origin).normalized(), (a.origin + u * D - B.origin).normalized())) * B.basis, B.origin
			)
		)
