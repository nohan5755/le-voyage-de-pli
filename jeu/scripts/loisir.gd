class_name Loisir extends Node
## Une petite chose à faire dans le monde : ce qu'elle propose à la touche E, à la touche X, et ce qu'elle montre sur la carte
var av: Aventure
var j: Joueur


func preparer(a: Aventure) -> void:
	av = a
	j = a.joueur


## l'histoire vient d'avancer, ou la partie d'être relue
func appliquer() -> void:
	pass


## ce que propose E, Pli debout et libre ; vide : rien
func invite() -> String:
	return ""


func agir() -> void:
	pass


## vrai quand cette invite passe avant « Parler »
func devant() -> bool:
	return false


## ce que propose E pendant que Pli est installé (assis, à la pêche, dans la nacelle)
func invite_place() -> String:
	return ""


func agir_place() -> void:
	pass


## ce que propose X
func tendre() -> String:
	return ""


func cajoler() -> void:
	pass


func quetes() -> Array:
	return []


func marqueurs() -> Array:
	return []


func att(t: float) -> void:
	await get_tree().create_timer(t).timeout


## s'installer quelque part : Pli y reste jusqu'à ce qu'il bouge ou saute
func prendre_place(p: Vector3, cap: float, posture: String, sortie := Vector3.INF) -> void:
	av.installe = self
	j.prendre_place(p, cap, posture, sortie)
