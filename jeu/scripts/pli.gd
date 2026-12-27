class_name Pli extends Node3D
## Le renard : modèle, matières, ressorts, cape, visage (sans aucune règle de jeu)
var anim: AnimationPlayer
var sk: Skeleton3D
var cape: Cape
var visage: Visage
var modele: Node3D
var acteur := Acteur.new()
var gestes: GestesPli
var caresse := Caresse.new()


func _ready() -> void:
	modele = (load("res://modeles/renard.glb") as PackedScene).instantiate()
	add_child(modele)
	anim = modele.find_children("*", "AnimationPlayer", true, false)[0]
	sk = modele.find_children("*", "Skeleton3D", true, false)[0]
	for a in [
		"repos",
		"marche",
		"course",
		"chute",
		"plane",
		"tracte",
		"parler",
		"charge",
		"bouclier",
		"pique",
		"groove",
		"cosaque",
		"toupie",
		"sieste",
		"caresse",
		"glisse",
		"glisse_haut",
		"assis",
		"farandole",
		"applaudit",
		"lit",
		"essouffle"
	]:
		anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	visage = Visage.new()
	add_child(visage)
	visage.preparer(Palette.habiller(modele))
	gestes = GestesPli.new()
	gestes.a = acteur
	gestes.visage = visage
	sk.add_child(gestes)
	gestes.preparer(sk)
	sk.add_child(caresse)
	caresse.preparer(sk)
	var r := Ressorts.new()
	sk.add_child(r)
	r.ajouter(sk, ["tail1", "tail2", "tail3", "tail4", "tail5"], 260.0, 9.0, 3.0)
	for c in ["L", "R"]:
		var s: String = "." if sk.find_bone("ear1.L") >= 0 else "_"
		r.ajouter(sk, ["ear1" + s + c, "ear2" + s + c], 520.0, 13.0, 0.0)
	cape = Cape.new()
	add_child(cape)
	cape.preparer(sk, self)
	vetir()
	jouer("repos", 0.0)


var tenue := "facteur"
var drap := "facteur"


func vetir(t := "", c := "") -> void:
	## change de tenue ou de cape ; sans rien, garde les mêmes
	if t != "":
		tenue = t
	if c != "":
		drap = c
	GardeRobe.habiller(self, tenue, drap)


func jouer(n: String, fondu := 0.12, v := 1.0, force := false) -> void:
	if force:
		anim.stop(true)
	if anim.current_animation != n or force:
		anim.play(n, fondu, v)
	anim.speed_scale = 1.0 if n not in ["marche", "course"] else v


func _process(d: float) -> void:
	acteur.avancer(d)
	var k := gestes.poids
	position = basis.orthonormalized() * Vector3(0, 0, acteur.x[Acteur.AV] * k) + Vector3(0, acteur.h * k * 0.8, 0)


func pattes() -> Array[Vector3]:
	var l: Array[Vector3] = []
	for q in gestes.pattes:
		l.append(sk.global_transform * q)
	return l


## étirement demandé par le jeu d'acteur, à multiplier à l'échelle du corps
func souple() -> Vector3:
	var q := acteur.x[Acteur.SQ] * gestes.poids
	return Vector3(1.0 - q * 0.5, 1.0 + q, 1.0 - q * 0.5)


# fin de scène
func rendre() -> void:
	gestes.actif = false
	acteur.cesser()
	acteur.parle = false
	visage.humeur = "normal"
	visage.ouv = -1.0
	visage.regard = Vector2.ZERO
