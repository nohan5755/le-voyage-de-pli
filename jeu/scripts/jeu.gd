extends Node
## Commandes, réglages et petites aides globales
const T := {
	"avant": [KEY_W, KEY_UP],
	"arriere": [KEY_S, KEY_DOWN],
	"gauche": [KEY_A, KEY_LEFT],
	"droite": [KEY_D, KEY_RIGHT],
	"saut": [KEY_SPACE],
	"esquive": [KEY_SHIFT],
	"ecraser": [KEY_CTRL],
	"parler": [KEY_E],
	"tendre": [KEY_X],
	"souffler": [KEY_F],
	"glisser": [KEY_C],
	"pause": [KEY_ESCAPE],
	"carnet": [KEY_TAB],
	"emote1": [KEY_1],
	"emote2": [KEY_2],
	"emote3": [KEY_3],
	"emote4": [KEY_4],
	"emote5": [KEY_5],
	"emote6": [KEY_6],
	"emote7": [KEY_7],
	"emote8": [KEY_8]
}
# la manette, aux noms d'une Xbox ; une PlayStation a les mêmes boutons aux mêmes places
const M := {
	"saut": JOY_BUTTON_A,
	"esquive": JOY_BUTTON_B,
	"frapper": JOY_BUTTON_X,
	"parler": JOY_BUTTON_Y,
	"tendre": JOY_BUTTON_LEFT_STICK,
	"souffler": JOY_BUTTON_RIGHT_SHOULDER,
	"ecraser": JOY_BUTTON_LEFT_SHOULDER,
	"pause": JOY_BUTTON_START,
	"carnet": JOY_BUTTON_BACK
}
const AXES := {
	"avant": [JOY_AXIS_LEFT_Y, -1.0],
	"arriere": [JOY_AXIS_LEFT_Y, 1.0],
	"gauche": [JOY_AXIS_LEFT_X, -1.0],
	"droite": [JOY_AXIS_LEFT_X, 1.0],
	"cam_haut": [JOY_AXIS_RIGHT_Y, -1.0],
	"cam_bas": [JOY_AXIS_RIGHT_Y, 1.0],
	"cam_gauche": [JOY_AXIS_RIGHT_X, -1.0],
	"cam_droite": [JOY_AXIS_RIGHT_X, 1.0]
}
## ce qu'une touche du clavier devient dans les aides à l'écran : [Xbox, PlayStation]
const NOMS := {
	"E": ["Y", "Triangle"],
	"X": ["L3", "L3"],
	"F": ["RB", "R1"],
	"Espace": ["A", "Croix"],
	"Espace gardé": ["A gardé", "Croix gardé"],
	"Clic gauche": ["X", "Carré"],
	"Clic droit": ["RT", "R2"],
	"Clic droit ": ["RT ", "R2 "],
	"clic droit": ["RT", "R2"],
	"Maj": ["B", "Rond"],
	"Tab": ["Select", "Select"],
	"F en l'air": ["RB en l'air", "R1 en l'air"],
	"Z Q S D": ["Stick gauche", "Stick gauche"],
	"Souris": ["Stick droit", "Stick droit"],
	"1 à 8": ["Croix directionnelle", "Flèches"],
	"1": ["Haut", "Haut"],
	"2": ["Droite", "Droite"],
	"3": ["Bas", "Bas"],
	"4": ["Gauche", "Gauche"],
	"5": ["LB + haut", "L1 + haut"],
	"6": ["LB + droite", "L1 + droite"],
	"7": ["LB + bas", "L1 + bas"],
	"8": ["LB + gauche", "L1 + gauche"]
}
const CROIX := [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT]
signal commandes_changees
signal langue_changee
signal allure_changee
var manette := false  ## la dernière commande reçue vient d'une manette
var _ps := false
var _tenus := {}
var sensibilite := 1.0
var inverser := false
var volume := 0.8
var musique := 0.8
var voix := 0.9
var auto := true
var plein := false
var leger := false
var langue := "fr"
var clavier := "azerty"  ## les lettres montrées à l'écran ; les touches, elles, ne dépendent que de leur place


func _enter_tree() -> void:
	for a in T:
		InputMap.add_action(a)
		for k in T[a]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(a, e)
	for b in [["frapper", MOUSE_BUTTON_LEFT], ["crochet", MOUSE_BUTTON_RIGHT]]:
		InputMap.add_action(b[0])
		var e := InputEventMouseButton.new()
		e.button_index = b[1]
		InputMap.action_add_event(b[0], e)
	for a in M:
		var e := InputEventJoypadButton.new()
		e.device = -1
		e.button_index = M[a]
		InputMap.action_add_event(a, e)
	for a in AXES:
		if not InputMap.has_action(a):
			InputMap.add_action(a)
		InputMap.action_set_deadzone(a, 0.2)
		_axe(a, AXES[a][0], AXES[a][1])
	_axe("crochet", JOY_AXIS_TRIGGER_RIGHT, 1.0)
	_axe("crochet", JOY_AXIS_TRIGGER_LEFT, 1.0)
	charger()


func _axe(a: String, x: JoyAxis, v: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.device = -1
	e.axis = x
	e.axis_value = v
	InputMap.action_add_event(a, e)


func _input(e: InputEvent) -> void:
	if e is InputEventJoypadMotion:
		# un stick envoie sans cesse : seul le moment où il franchit la moitié compte comme un appui
		if absf(e.axis_value) > 0.5:
			_basculer(true, e.device)
		var k: int = e.axis + 10 * e.device
		var t: float = _tenus.get(k, 0.0)
		var v := signf(e.axis_value) if absf(e.axis_value) > (0.5 if t == 0.0 else 0.35) else 0.0
		_tenus[k] = v
		if v == t or v == 0.0 or e.axis in [JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y]:
			get_viewport().set_input_as_handled()
	elif e is InputEventJoypadButton:
		_basculer(true, e.device)
	elif e is InputEventKey or e is InputEventMouseButton or e is InputEventMouseMotion and e.relative.length() > 4.0:
		_basculer(false, 0)


func _basculer(b: bool, n: int) -> void:
	if b == manette:
		return
	manette = b
	var s := Input.get_joy_name(n).to_lower()
	_ps = b and ["ps4", "ps5", "playstation", "dualsense", "dualshock", "sony"].any(func(x): return x in s)
	commandes_changees.emit()


func touche(s: String) -> String:
	## le nom de la commande, tel qu'il est écrit sur ce que le joueur a en main
	if manette and NOMS.has(s):
		return Langue.t(NOMS[s][1 if _ps else 0])
	if s == "Z Q S D":
		return s if clavier == "azerty" else "W A S D"
	return Langue.t(s)


func parler(c: String) -> void:
	## changer de langue change aussi le clavier : c'est celui qu'on a le plus souvent dans cette langue
	langue = c
	Langue.choisir(c)
	clavier = Langue.clavier()
	enregistrer()
	Langue.reposer(get_tree())
	langue_changee.emit()


## tout le monde ne sait pas faire un clic droit sur un Mac : on le dit à chaque nouvelle mécanique qui en a besoin
const PAVE := "(un clic à deux doigts sur le pavé tactile)"


func sans_pave(s: String) -> String:
	return s.replace(" " + PAVE, "") if manette else s


func phrase(s: String) -> String:
	s = Langue.t(s)
	if manette:
		s = s.replace(" " + Langue.t(PAVE), "")
		for k: String in ["Clic droit", "Clic gauche"]:
			s = s.replace(Langue.t(k), touche(k))
		if s.begins_with("F "):
			s = touche("F") + s.substr(1)
	return s


func croix(e: InputEvent) -> int:
	## la direction pressée sur la croix : 0 haut, 1 droite, 2 bas, 3 gauche ; -1 sinon
	return CROIX.find(e.button_index) if e is InputEventJoypadButton and e.pressed else -1


func vibrer(f: float, t := 0.16) -> void:
	if manette:
		for n in Input.get_connected_joypads():
			Input.start_joy_vibration(n, clampf(f * 0.35, 0.0, 0.6), clampf(f * 0.7, 0.0, 1.0), t)


func _ready() -> void:
	get_viewport().size_changed.connect(adapter)
	adapter()


func adapter() -> void:
	Allure.image(get_viewport(), float(DisplayServer.window_get_size().y))


func arg(n: String, d := "") -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(n + "="):
			return a.substr(n.length() + 1)
	return d


func charger() -> void:
	var c := ConfigFile.new()
	var la := c.load("user://reglages.cfg") == OK
	# un essai parle français, sauf si on lui demande une autre langue
	langue = arg("langue", "fr" if arg("essai") + arg("vue") != "" else c.get_value("r", "langue", Langue.du_mac()))
	Langue.choisir(langue)
	clavier = Langue.clavier()
	if arg("essai") + arg("langue") == "":
		clavier = c.get_value("r", "clavier", clavier)
	leger = arg("leger") == "1"
	Allure.choisir(leger)
	if not la:
		return
	sensibilite = c.get_value("r", "sens", 1.0)
	inverser = c.get_value("r", "inv", false)
	volume = c.get_value("r", "vol", 0.8)
	musique = c.get_value("r", "mus", 0.8)
	voix = c.get_value("r", "voix", 0.9)
	auto = c.get_value("r", "auto", true)
	plein = c.get_value("r", "plein", false)
	leger = leger or arg("essai") == "" and c.get_value("r", "leger", false)
	appliquer()


func enregistrer() -> void:
	var c := ConfigFile.new()
	c.set_value("r", "sens", sensibilite)
	c.set_value("r", "inv", inverser)
	c.set_value("r", "vol", volume)
	c.set_value("r", "mus", musique)
	c.set_value("r", "voix", voix)
	c.set_value("r", "auto", auto)
	c.set_value("r", "plein", plein)
	c.set_value("r", "leger", leger)
	c.set_value("r", "langue", langue)
	c.set_value("r", "clavier", clavier)
	if arg("essai") == "":  # un test ne touche jamais aux réglages du joueur
		c.save("user://reglages.cfg")
	appliquer()


func appliquer() -> void:
	Allure.choisir(leger)
	if is_inside_tree() and is_node_ready():
		adapter()
		allure_changee.emit()
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.0001)))
	Sons.regler(musique)
	if arg("essai") == "" and arg("vue") == "":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if plein else DisplayServer.WINDOW_MODE_WINDOWED)
