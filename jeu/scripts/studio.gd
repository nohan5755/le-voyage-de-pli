extends Node3D


## Contrôle visuel du renard : prend des vues d'une animation. Arguments : anim=course forme=voile
func _ready() -> void:
	var s := Fabrique.studio(self, Color("a9b8f2"), 0.62, Color("fff1d6"), 0.95, 20)
	var c := Camera3D.new()
	c.fov = 26
	add_child(c)
	var k := 0
	for bloc in Jeu.arg("essai", "repos:libre").split(","):
		var b := bloc.split(":")
		var r := Pli.new()
		add_child(r)
		r.jouer(b[0], 0.0)
		r.cape.forme = b[1]
		r.cape.tour = 1.0
		r.cape.cible_grappin = Vector3(0.4, 2.2, 1.6)
		if b.size() > 2:
			r.visage.humeur = b[2]
		if b.size() > 3:
			r.vetir(b[3], b[4] if b.size() > 4 else "")
		if b[0] in ["plane", "chute", "saut", "tracte"]:
			r.position.y = 0.5
		var av := b[0] in ["course", "plane"]
		var T := r.anim.get_animation(b[0]).length
		var tt := 0.0
		for v in [25.0, 100.0, 160.0, 205.0] if Jeu.arg("pres") == "" else [0.0, 32.0, -25.0, 70.0]:
			for i in 26 if Jeu.arg("pas") == "" else int(Jeu.arg("pas")):
				await get_tree().process_frame
				if av:
					r.position.z += 6.5 / 60.0
				tt += 1.0 / 60.0
				if r.anim.get_animation(b[0]).loop_mode == 0 and not r.anim.is_playing():
					r.jouer(b[0], 0.0, 1.0, true)
			var a := deg_to_rad(v)
			var o := r.position + Vector3(0, 0.68, 0)
			c.position = o + Vector3(sin(a), 0.22, cos(a)) * (4.2 if Jeu.arg("pres") == "" else 1.7)
			if Jeu.arg("pres") != "":
				o.y += 0.16
				c.position.y += 0.05
			c.look_at(o)
			s.position.z = r.position.z
			await Fabrique.photo(self, "res://../captures/s_%03d.png" % k)
			k += 1
		r.queue_free()
	get_tree().quit()
