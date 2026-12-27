class_name Cape extends MeshInstance3D
## Tissu simulé (verlet) attaché au col, qui prend aussi des formes voulues : voile, tourbillon, grappin
const NX := 10
const NY := 9
const LONG := 0.43
const PRISE := 0.5
# la peau dessinée : bien plus fine que le tissu calculé, courbée par le shader
const FX := 48
const FY := 40
var sk: Skeleton3D
var corps: Pli
var _prise: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _torse: int
var _hanche: int
var _tete: int
var _main: int
var _queue: Array[int] = []
var p := PackedVector3Array()
var q := PackedVector3Array()
var inv := PackedFloat32Array()
var forme := "libre"
var poids := 0.0
var cible_grappin := Vector3.ZERO
var tour := 0.0
var _mode := "libre"
var _t := 0.0
# liens : deux points, longueur, raideur
var _la := PackedInt32Array()
var _lb := PackedInt32Array()
var _ll := PackedFloat32Array()
var _lk := PackedFloat32Array()
# souffle imposé par une scène
var _forme0 := PackedVector3Array()
static var _peau: ArrayMesh
var _m: ShaderMaterial
var _acc := 0.0
var vent := Vector3.ZERO


func preparer(s: Skeleton3D, c: Pli) -> void:
	sk = s
	corps = c
	top_level = true
	global_transform = Transform3D.IDENTITY
	mesh = _tisser()
	_torse = sk.find_bone("chest")
	_hanche = sk.find_bone("hips")
	_tete = sk.find_bone("head")
	_main = sk.find_bone("hand.R") if sk.find_bone("hand.R") >= 0 else sk.find_bone("hand_R")
	for i in 4:
		_queue.append(sk.find_bone("tail%d" % (i + 1)))
	p.resize(NX * NY)
	q.resize(NX * NY)
	inv.resize(NX * NY)
	for j in NY:
		for i in NX:
			inv[j * NX + i] = 0.0 if j == 0 else 1.0
			_forme0.append(_repos(i, j))
	for j in NY:
		for i in NX:
			var a := j * NX + i
			# le premier rang est cousu au col : rien à y tendre
			if i + 1 < NX and j > 0:
				_lier(a, a + 1, 1.0)
			if j + 1 < NY:
				_lier(a, a + NX, 1.0)
			if i + 1 < NX and j + 1 < NY:
				_lier(a, a + NX + 1, 0.6)
				_lier(a + 1, a + NX, 0.6)
			if j + 2 < NY:
				_lier(a, a + 2 * NX, 0.25)
	_m = Fabrique.nuance("cape")
	material_override = _m
	replacer()


static func _tisser() -> ArrayMesh:
	## la grille fine, la même pour toutes les capes : le shader place chaque point
	if _peau:
		return _peau
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in FY + 1:
		for i in FX + 1:
			st.set_uv(Vector2(float(i) / FX, float(j) / FY))
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(i, j, 0) * 0.01)
	for j in FY:
		for i in FX:
			var a := j * (FX + 1) + i
			for k in [a, a + 1, a + FX + 1, a + 1, a + FX + 2, a + FX + 1]:
				st.add_index(k)
	_peau = st.commit()
	return _peau


func _lier(a: int, b: int, raideur: float) -> void:
	_la.append(a)
	_lb.append(b)
	_ll.append(_forme0[a].distance_to(_forme0[b]))
	_lk.append(raideur / (inv[a] + inv[b]))


func _repos(i: int, j: int) -> Vector3:
	## forme de repos dans le repère du personnage (avant = +Z)
	var u := float(i) / (NX - 1) * 2.0 - 1.0
	var v := float(j) / (NY - 1)
	var a := u * lerpf(1.55, 1.15, v)
	var r := lerpf(0.098, 0.30, pow(v, 0.8))
	return Vector3(-sin(a) * r, 0.585 - LONG * v, -cos(a) * r * lerpf(1.0, 0.85, v))


func replacer() -> void:
	p = corps.global_transform * _forme0
	q = p.duplicate()


func _forme(i: int, j: int) -> Vector3:
	var u := float(i) / (NX - 1) * 2.0 - 1.0
	var v := float(j) / (NY - 1)
	match _mode:
		"voile":
			# une arche dont chaque bord passe dans une patte, et remonte un peu devant et derrière elle
			var m := _prise[0 if u < 0.0 else 1]
			var a := absf(u) * PI * 0.5
			var g := v - PRISE
			var bat := sin(_t * 17.0 + v * 6.0 + u * 2.0) * 0.012 * (0.4 + v) * (1.0 - pow(absf(u), 4.0))
			var bord := m.y + 0.42 * g * g
			var z := lerpf(0.40, -0.42, v)
			z += (m.z - lerpf(0.40, -0.42, PRISE)) * u * u
			return Vector3(
				-signf(u) * (sin(a) * (absf(m.x) + 0.16 * absf(g)) + 0.11 * sin(2.0 * a) + bat),
				bord + cos(a) * (1.41 - 0.05 * v - 0.42 * g * g + bat - bord),
				z * (1.0 - 0.10 * u * u)
			)
		"tourbillon":
			var a := u * 1.45 - v * 0.95 * signf(tour)
			var r := 0.13 + v * 0.86
			var B := (
				sk.get_bone_global_pose(_hanche).basis.orthonormalized()
				* sk.get_bone_global_rest(_hanche).basis.orthonormalized().inverse()
			)
			var c := B * Vector3(-sin(a) * r, 0, -cos(a) * r)
			return (
				sk.transform * (sk.get_bone_global_pose(_hanche).origin + c)
				+ Vector3(0, 0.16 - v * 0.10 + sin(a * 5.0 + _t * 30.0) * 0.035 * v, 0)
			)
		"bouclier":
			# tendue devant lui comme une voile ronde
			var a := u * 1.30
			var c := cos(u * PI * 0.5)
			var y := lerpf(1.10 - 0.16 * u * u, 0.06 + 0.12 * u * u, v)
			var r := 0.50 + 0.13 * sin(v * PI) + 0.012 * sin(_t * 14.0 + v * 7.0 + u * 5.0)
			return Vector3(sin(a) * r, y, 0.02 + cos(a) * r + 0.02 * c)
		"luge":
			# posée sous lui, le bout relevé comme un toboggan, les bords un peu remontés, la traîne qui bat
			var fr := maxf(0.0, 1.0 - v / 0.26)
			var arr := maxf(0.0, (v - 0.6) / 0.4)
			return Vector3(
				-u * (0.34 - 0.05 * fr + 0.05 * arr),
				(
					0.035
					+ 0.27 * fr * fr
					+ 0.09 * absf(u * u * u) * (1.0 - fr)
					+ arr * (0.035 + 0.05 * sin(_t * 23.0 + u * 3.0 + v * 6.0))
				),
				0.44 - v * 1.12 - 0.10 * fr * fr
			)
		"charge":
			# gonflée d'air derrière lui, prête à claquer
			var a := u * 1.55
			var g := sin(v * PI * 0.62)
			var r := 0.11 + 0.52 * g + 0.018 * sin(_t * 26.0 + v * 9.0 + u * 4.0) * v
			return Vector3(-sin(a) * r, 0.585 - 0.40 * v + 0.30 * g * cos(a * 0.6), -cos(a) * r * 1.15 - 0.10 * g)
		"grappin":
			var I := corps.global_transform.affine_inverse()
			var m := sk.transform * sk.get_bone_global_pose(_main).origin
			var b := I * cible_grappin
			var s := b - m
			var d := s.normalized()
			var cx := d.cross(Vector3.UP).normalized()
			var w := lerpf(0.10, 0.045, v)
			var tw := v * 7.0 + _t * 9.0
			return m + s * v + (cx * cos(tw) + d.cross(cx) * sin(tw)) * u * w
	return _forme0[j * NX + i]


func _process(d: float) -> void:
	if not sk or d <= 0.0:
		return
	_t += d
	d = minf(d, 0.05)
	if forme != "libre":
		_mode = forme
	poids = move_toward(poids, 0.0 if forme == "libre" else 1.0, d * (9.0 if forme != "libre" else 5.0))
	var A := (
		sk.global_transform
		* corps.gestes.torse
		* sk.get_bone_global_rest(_torse).affine_inverse()
		* sk.transform.affine_inverse()
	)
	var n := clampi(int(ceil(d * 90.0)), 1, 4)
	var h := d / n
	var debut := p.slice(0, NX)
	if p[0].distance_squared_to(corps.global_position) > 9.0:
		replacer()
	var hs := sk.global_transform
	var bas := hs * sk.get_bone_global_pose(_hanche).origin
	var haut := hs * sk.get_bone_global_pose(_torse).origin
	var qu: Array[Vector3] = []
	for b in _queue:
		qu.append(hs * sk.get_bone_global_pose(b).origin)
	var ns := qu.size()
	var rayons := PackedFloat32Array()
	var ech := corps.global_transform.basis.get_scale().y
	var amort := exp(-2.6 * h)
	var ax := haut + (haut - bas) * 0.75 - bas
	var ax2 := ax.length_squared()
	var r := 0.142 * ech
	var r2 := r * r
	var L0 := PackedFloat32Array(_ll)
	var nl := L0.size()
	for k in nl:
		L0[k] *= ech
	for b in ns:
		rayons.append((0.075 + 0.028 * b) * ech)
	for s in n:
		var f := float(s + 1) / n
		for i in NX:
			p[i] = debut[i].lerp(A * _forme0[i], f)
		var tt := _t + s * h
		for i in range(NX, NX * NY):
			var x := p[i]
			var w := Vector3(sin(tt * 2.1 + x.x * 2.0) + 0.8, sin(tt * 3.3 + x.z * 3.0) * 0.5, cos(tt * 1.7 + x.y * 4.0)) * 1.5
			p[i] = (
				x + (x - q[i]) * amort + (Vector3(0, -8.5, 0) + w + vent * (1.0 + 0.35 * sin(tt * 19.0 + x.y * 9.0 + i))) * h * h
			)
			q[i] = x
		for it in 4:
			for k in nl:
				var a := _la[k]
				var b := _lb[k]
				var x := p[a]
				var y := p[b]
				var e := y - x
				var L := e.length()
				if L < 1e-5:
					continue
				e *= (L - L0[k]) / L * _lk[k]
				if a >= NX:
					p[a] = x + e
				p[b] = y - e
			for i in range(NX, NX * NY):
				var x := p[i]
				var k := clampf((x - bas).dot(ax) / ax2, -0.35, 1.0)
				var c := bas + ax * k
				var e := x - c
				if e.length_squared() < r2:
					x = c + e.normalized() * r
				for b in ns:
					e = x - qu[b]
					var rb := rayons[b]
					if e.length_squared() < rb * rb:
						x = qu[b] + e.normalized() * rb
				p[i] = x
	if poids > 0.0:
		if _mode == "voile":
			var I := corps.global_transform.affine_inverse()
			var P := corps.pattes()
			for i in 2:
				_prise[i] = I * P[i]
		var g := poids * poids * (3.0 - 2.0 * poids)
		var M := corps.global_transform
		for j in NY:
			for i in NX:
				var a := j * NX + i
				var x := p[a].lerp(M * _forme(i, j), g)
				if j > 0 and g > 0.5:
					q[a] += x - p[a]
					q[a] = q[a].lerp(x, 0.2)
				p[a] = x
	_dessiner()


func _dessiner() -> void:
	_m.set_shader_parameter("fils", p)
	_m.set_shader_parameter("deploye", poids if _mode in ["voile", "bouclier"] else 0.0)
	# où est la cape : le moteur ne peut pas le deviner, c'est le shader qui la plie
	var b := AABB(p[0], Vector3.ZERO)
	for i in [NX - 1, 4 * NX, 4 * NX + 4, 5 * NX - 1, NX * (NY - 1), NX * NY - 5, NX * NY - 1]:
		b = b.expand(p[i])
	custom_aabb = b.grow(0.9)
