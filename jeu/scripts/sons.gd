class_name Sons extends Node
## Petite boîte à sons : variations de hauteur, voix limitées, musiques qui se fondent l'une dans l'autre
static var _i: Sons
static var _vm := 0.8
static var _bas := 0.0
var _bc := 0.0
var _b := {}
var _l: Array[AudioStreamPlayer] = []
var _k := 0
var plan: AudioStreamPlayer
var _boucles := {}  # les sons qui durent : glissade, pluie
var _m := {}
var _cour := ""
var _amb: AudioStreamPlayer


func _ready() -> void:
	_i = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	for f in DirAccess.get_files_at("res://sons"):
		f = f.trim_suffix(".import")
		if f.ends_with(".wav"):
			_b[f.get_basename()] = load("res://sons/" + f)
	for i in 18:
		var a := AudioStreamPlayer.new()
		add_child(a)
		_l.append(a)
	plan = _boucle("vent_plane")
	plan.play()
	for n in ["glisse", "pluie"]:
		_boucles[n] = _boucle(n)
	_amb = _boucle("ambiance")
	_amb.volume_db = -17.0
	_amb.play()
	for n: String in _b:
		if n.begins_with("musique"):
			_m[n] = _boucle(n)


func _boucle(n: String) -> AudioStreamPlayer:
	var a := AudioStreamPlayer.new()
	a.volume_db = -60.0
	add_child(a)
	if not _b.has(n):
		return a
	var s: AudioStreamWAV = _b[n]
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_end = int(s.get_length() * s.mix_rate)
	a.stream = s
	return a


static func musique(n: String) -> void:
	if _i:
		_i._cour = n


static func ambiance(v: float) -> void:
	if _i:
		_i._amb.volume_db = linear_to_db(maxf(v, 0.001)) - 17.0


static func regler(v: float) -> void:
	_vm = v


# la musique s'écarte quand on parle
static func baisser(b: bool) -> void:
	_bas = -7.0 if b else 0.0


func _process(d: float) -> void:
	_bc = move_toward(_bc, _bas, d * 14.0)
	for n in _m:
		var a: AudioStreamPlayer = _m[n]
		var but := linear_to_db(maxf(_vm, 0.001)) - 11.5 + _bc if n == _cour else -60.0
		if n == _cour and not a.playing:
			a.play()
		a.volume_db = move_toward(a.volume_db, but, d * (45.0 if n == _cour else 22.0))
		if a.playing and a.volume_db < -58.0 and n != _cour:
			a.stop()


static func jouer(n: String, db := 0.0, h := 1.0, var_h := 0.06) -> void:
	if not _i or not _i._b.has(n):
		return
	var a := _i._l[_i._k]
	_i._k = (_i._k + 1) % _i._l.size()
	a.stream = _i._b[n]
	a.volume_db = db
	a.pitch_scale = maxf(0.1, h * randf_range(1.0 - var_h, 1.0 + var_h))
	a.play()


static func tenir(n: String, v: float, h := 1.0) -> void:
	## un son qui dure, à cette force (0 : silence)
	if not _i:
		return
	var a: AudioStreamPlayer = _i._boucles[n]
	if v > 0.01 and not a.playing:
		a.play()
	elif v <= 0.01 and a.playing:
		a.stop()
	a.volume_db = linear_to_db(maxf(v, 0.001)) - 10.0
	a.pitch_scale = h


static func planer(v: float) -> void:
	if _i:
		_i.plan.volume_db = linear_to_db(maxf(v, 0.001)) - 9.0
