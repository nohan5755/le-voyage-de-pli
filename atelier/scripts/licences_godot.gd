extends SceneTree
# licences_godot.gd : écrit la licence de Godot et de ses composants, telle que le moteur la donne lui-même
# ../Godot.app/Contents/MacOS/Godot --headless --script atelier/scripts/licences_godot.gd -- <fichier>


func _init() -> void:
	var t := "Le Voyage de Pli utilise le moteur Godot (https://godotengine.org/license), sous la licence que voici.\nThis game uses Godot Engine, available under the following license:\n\n"
	t += Engine.get_license_text().strip_edges() + "\n\n\nCOMPOSANTS DU MOTEUR / THIRD-PARTY COMPONENTS\n"
	for c: Dictionary in Engine.get_copyright_info():
		t += "\n" + c["name"] + "\n"
		for p: Dictionary in c["parts"]:
			for q: String in p["copyright"]:
				t += "  (c) " + q + "\n"
			t += "  Licence : " + p["license"] + "\n"
	t += "\n\nTEXTES DES LICENCES / LICENSE TEXTS\n"
	var l := Engine.get_license_info()
	for n: String in l:
		t += "\n--- " + n + " ---\n\n" + l[n].strip_edges() + "\n"
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	f.store_string(t)
	f.close()
	quit()
