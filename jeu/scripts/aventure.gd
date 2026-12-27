class_name Aventure extends Node3D
## L'histoire, les livraisons, la sauvegarde. Le monde, Pli et l'interface sont assemblés ici ; Flanelle et ses missions vivent dans chapitre2.gd
# temple : celui où l'on est, ou le dernier visité
var monde: Monde
var joueur: Joueur
var cam: CameraJeu
var ui: Interface
var temple: Temple
var persos: Node3D
var temple1: Temple
var orgues: Orgues
var flanelle: Flanelle
var ch2: Chapitre2
var courses: Courses
var tournees: Tournees
var mission := 1  ## mission en cours, de 1 à 12 (12 : tout est fini)
var etape := 0  ## étape dans la mission
var faits := {}  ## petites choses déjà faites, par nom
var livr := {"coquillages": 0, "lunettes": 0, "berceuse": 0, "colis": 0, "galette": 0, "chapeau": 0}  ## livraisons : 0 à demander, 1 en cours, 2 livrée
var timbres_pris: Array = []  ## numéros des timbres trouvés
var timbres_total := 0
var _portail: Portail
var veillee: Veillee
var meteo: Meteo
var journee: Journee
var courrier: Courrier
var pnj := {}  ## habitants, par nom
var objets: Array = []
var groupes := {}  ## groupes d'ennemis, par nom
var commence := false  ## la partie est lancée, l'écran titre est passé
var occupe := false  ## une scène ou un dialogue est en cours
var _t := 0.0
var dialogue: Dialogue
var cinema: Cinema3
var _visites := 0
var _pente_t := 0.0
var _trajet := 0.0
var _titre_t := 0.0
var _auto := 20.0  ## secondes avant la prochaine sauvegarde automatique
var _porte: Vector3
var _porte_u: Vector3
var _balises := {}
var _cerceaux: Array = []
var _courants: Array = []
var _faisceau: Node3D
var _chrono := -1.0  ## temps de la galette chaude, -1 si éteint
var _rafr := 0.0
var _anneaux_phare: Array = []
const MISSIONS := [  ## titre et sous-titre de chaque mission
	["Premier jour", "Trois lettres envolées, une tortue pressée"],
	["Le courrier du vent", "Rendre ses ailes au moulin de Zéphyrine"],
	["La plage qui respire", "D'île en île, chez Puce et chez Oscar"],
	["Le temple sous la colline", "Descendre là où naissent les cauchemars"],
	["La dernière lettre", "Grimper au Phare et trouver Aurore"],
	["La voix d'en dessous", "Porter une feuille d'automne à l'île elle-même"],
	["L'île qui ne dort pas", "Relancer les moulinets de Girolle"],
	["L'écharpe de Tricotin", "Reprendre trois pelotes aux voleurs"],
	["La course de Ficelle", "Apprendre à tomber, comme il faut"],
	["Les Grandes Orgues", "Lever l'Insomnie de la dernière note"],
	["La berceuse à deux voix", "Endormir Flanelle"]
]
const LIVR := {
	"coquillages": ["Le collier de Toufik", "i_coquillage", "La nacre"],
	"lunettes": ["Les lunettes d'Oscar", "i_lunettes", "Le savant"],
	"berceuse": ["La berceuse de Lichen", "i_melodie", "La berceuse"],
	"colis": ["Un colis pour Puce", "i_colis", "L'aventure"],
	"galette": ["Une galette encore chaude", "i_galette", "Le goûter"],
	"chapeau": ["Le chapeau du maire", "i_nid", "Le protocole"]
}
# cadeaux des collections, et ceux déjà annoncés
var acquis: Array = []
var _vus: Array = []


func chemin() -> String:
	return "user://partie.json" if Jeu.arg("essai") == "" else "user://essai_%s.json" % Jeu.arg("essai")


func pt(k: String, i := 0) -> Vector3:
	var v: Array = monde.plan[k][i]
	return Vector3(v[0], v[1], v[2])


func _ready() -> void:
	monde = Monde.new()
	add_child(monde)
	add_child(Effets.new(monde.mailles.Plume))
	add_child(Sons.new())
	persos = (load("res://modeles/persos.glb") as PackedScene).instantiate()
	persos.add_child((load("res://modeles/persos2.glb") as PackedScene).instantiate())
	joueur = Joueur.new()
	joueur.position = pt("Pli") + Vector3(0, 0.1, 0)
	cam = CameraJeu.new()
	cam.cible = joueur
	joueur.cam = cam
	joueur.bloque = true
	add_child(joueur)
	add_child(cam)
	ui = Interface.new()
	ui.joueur = joueur
	ui.cam = cam
	ui.source = self
	add_child(ui)
	dialogue = Dialogue.new()
	add_child(dialogue)
	dialogue.preparer(self)
	cinema = Cinema3.new()
	add_child(cinema)
	cinema.preparer(self)
	joueur.vie_changee.connect(func(): ui._vie_t = 0.0)
	joueur.retour.connect(
		func(_f):
			ui.voiler(1.0)
			get_tree().create_timer(0.95).timeout.connect(func(): ui.voiler(0.0))
	)
	ui.nouvelle.connect(nouvelle_partie)
	ui.continuer.connect(
		func():
			_lire()
			commencer(false)
	)
	ui.retour_titre.connect(
		func():
			sauver()
			get_tree().reload_current_scene()
	)
	joueur.champignons = monde.champignons
	joueur.respire = monde.souffle
	joueur.emote.connect(_emote)
	joueur.glissade.connect(
		func(depart):
			if depart:
				faits["glisses"] = int(faits.get("glisses", 0)) + 1
				if ui.astuce.begins_with("C|t'asseoir"):
					ui.dire_astuce("")
	)
	joueur.danse_finie.connect(_fin_emote)
	for a in monde.plan.Anneau:
		_anneau(Vector3(a[0], a[1], a[2]))
	flanelle = Flanelle.new(monde)
	add_child(flanelle)
	monde.tete.joueur = joueur
	flanelle.tete.joueur = joueur
	courses = Courses.new()
	courses.av = self
	add_child(courses)
	courses.finie.connect(_epreuve_finie)
	for k in Pnj.IRIS:
		var n := Pnj.new()
		var src: Node3D = monde.decor.find_child("CachetP", true, false) if k == "Cachet" else persos.find_child(k, true, false)
		add_child(n)
		if k == "Aurore":
			n.position = au_phare(17 * 38 + 95, 25.22, 3.9)
			n.rotation.y = atan2(n.position.x - pt("Phare").x, n.position.z - pt("Phare").z)
		elif k in Chapitre2.HABITANTS:
			n.position = flanelle.pt("PNJ_" + k)
			n.rotation.y = flanelle.cap("PNJ_" + k)
		else:
			n.position = pt("PNJ_" + k)
			n.rotation.y = deg_to_rad(monde.plan["PNJ_" + k][0][3])
		n.preparer(k, src, joueur)
		n.set_meta("p0", n.position)
		n.set_meta("cap0", n._cap)
		pnj[k] = n
	for q in [7.5, 13.5]:
		var a := _anneau(au_phare(q * 38, 0.9 + 1.35 * q + 3.9, 7.2))
		_anneaux_phare.append(a)
	for a in monde.plan.Ennemi:
		groupes.get_or_add(a[6], {"l": [], "vivants": [], "t": 0.0}).l.append(a)
	for a in flanelle.plan.Ennemi:
		var b: Array = a.duplicate()
		b[2] += Flanelle.PLACE.z
		var G: Dictionary = groupes.get_or_add(a[6], {"l": [], "vivants": [], "t": 0.0, "automne": true})
		G.l.append(b)
	# une fois Flanelle rencontrée, ses cousins à bogue et à butte passent le pont, en petit nombre
	for a in [
		["cracheur", 27, 20, "clairiere8"],
		["fouisseur", -38, -8, "bois8"],
		["cracheur", 78, -14, "plage8"],
		["fouisseur", 8, -57, "ruines8"],
		["cracheur", 44, -64, "nord8"],
		["fouisseur", -56, -70, "ouest8"]
	]:
		groupes[a[3]] = {"l": [[a[1], 0.0, a[2], 0.0, 1.0, a[0], a[3], 8]], "vivants": [], "t": 0.0, "sol": true}
	for g in groupes:
		_peupler(g)
	temple1 = Temple.new()
	orgues = Orgues.new()
	for t: Temple in [temple1, orgues]:
		add_child(t)
		t.preparer(monde, joueur, persos)
		t.etape_atteinte.connect(_temple_etape)
		t.boss_vu.connect(_rencontre_boss)
	temple = temple1
	ch2 = Chapitre2.new()
	add_child(ch2)
	ch2.preparer(self)
	tournees = Tournees.new()
	add_child(tournees)
	tournees.preparer(self)
	meteo = Meteo.new()
	add_child(meteo)
	meteo.preparer(self)
	courrier = Courrier.new()
	add_child(courrier)
	courrier.preparer(self)
	journee = Journee.new()
	add_child(journee)
	journee.preparer(self)
	veillee = Veillee.new()
	add_child(veillee)
	veillee.preparer(self)
	chez = ChezPli.new()
	ballon = EnBallon.new()
	mots = PetitsMots.new()
	peche = Peche.new()
	bancs = Bancs.new()
	cachette = Cachette.new()
	compagnon = Compagnon.new()
	calins = Calins.new()
	loisirs = [chez, ballon, mots, peche, bancs, cachette, compagnon, calins]
	for l in loisirs:
		add_child(l)
		l.preparer(self)
	for m: Mouton in get_tree().get_nodes_in_group("moutons"):
		m.caresse_finie.connect(compagnon.caresse)
	temple1.braise_prise.connect(_braise)
	orgues.braise_prise.connect(ch2.note_prise)
	for i in monde.plan.Timbre.size() + temple.plan.timbres.size():
		_timbre(i)
	for i in flanelle.plan.Timbre.size():
		_poser_timbre(1000 + i, flanelle.pt("Timbre", i), flanelle)
	for i in orgues.plan.timbres.size():
		_poser_timbre(1100 + i, orgues.g(orgues.plan.timbres[i]), orgues)
	var P := pt("Porte")
	_porte_u = Basis(Vector3.UP, deg_to_rad(monde.plan.Porte[0][3])) * Vector3.RIGHT
	_porte = P + _porte_u * 1.6
	# le portail de la colline : la même magie que celui des Orgues, en lagon et vert tendre, taillée pour une porte droite
	_portail = Portail.new(monde.bruit, Vector2(4.06, 6.06), 1.0, ["0b3f6b", "18a3b4", "a8f07a", "9ff5e4"], Color("d9ffc2"))
	_portail.position = P + Vector3(0, 3.17, 0) - _porte_u * 0.19
	_portail.rotation.y = deg_to_rad(monde.plan.Porte[0][3]) + PI / 2
	monde.add_child(_portail)
	var pe := CPUParticles3D.new()
	pe.mesh = Fabrique.feuille(Vector2(0.12, 0.07))
	pe.material_override = Effets._mat(Color("ffd3e0"), true)
	pe.amount = 60
	pe.lifetime = 9.0
	pe.preprocess = 9.0
	pe.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	pe.emission_box_extents = Vector3(17, 5, 17)
	pe.direction = Vector3(1, -0.2, 0.3)
	pe.spread = 25
	pe.gravity = Vector3(0.12, -0.14, 0.05)
	pe.initial_velocity_min = 0.4
	pe.initial_velocity_max = 1.1
	pe.angular_velocity_max = 160
	pe.angle_max = 360
	pe.particle_flag_rotate_y = true
	pe.position.y = 4.0
	joueur.add_child(pe)
	petales = pe
	cam.fixe = true
	cam._fx = 1.0
	monde.heure = 0.30
	monde.vitesse_jour = 0.0
	_appliquer()
	var suite := FileAccess.file_exists(chemin()) or FileAccess.file_exists(chemin() + ".secours")
	ui.b_continuer.visible = suite
	_ecriteaux()
	Jeu.langue_changee.connect(_ecriteaux)
	Allure.monde(monde)
	Jeu.allure_changee.connect(func(): Allure.monde(monde))
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	ui.premier_bouton.call_deferred()
	Sons.musique("musique")
	if Jeu.arg("essai") != "":
		add_child(load("res://scripts/film.gd" if Jeu.arg("essai").begins_with("film") else "res://scripts/essai.gd").new())


func _ecriteaux() -> void:
	monde.ecriteaux(monde.poses.Panneau, 0)
	monde.ecriteaux(flanelle.poses.Panneau, 5)
	monde.enseignes()


func _exit_tree() -> void:
	persos.queue_free()


# --- fabrique
func au_phare(deg: float, z: float, r: float) -> Vector3:
	var a := deg_to_rad(deg)
	return pt("Phare") + Basis(Vector3.UP, deg_to_rad(monde.plan.Phare[0][3])) * Vector3(r * cos(a), z, -r * sin(a))


func _anneau(p: Vector3) -> MeshInstance3D:
	var m := monde.piece("Anneau", p)
	Effets.halo(m, Color("ffcf5a"), 1.3, 0.35)
	joueur.anneaux.append(m)
	return m


func _balise(n: Node3D) -> void:
	var s := StandardMaterial3D.new()
	s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	s.albedo_color = Color(1.0, 0.86, 0.5, 0.20)
	s.disable_receive_shadows = true
	s.disable_fog = true
	_balises[n] = Fabrique.poser(monde, Fabrique.tube(0.10, 0.32, 34.0), s, n.position + Vector3(0, 17, 0))


func _objet(piece: String, p: Vector3, id: String, f: Callable, e := 1.0, balise := false, tourne := true) -> Node3D:
	var m := monde.piece(piece, p + Vector3(0, 0.25, 0), 0, e)
	Effets.halo(m, Color("fff0c0"), 0.9 / e, 0.55)
	objets.append({"n": m, "id": id, "f": f, "y": m.position.y, "tourne": tourne})
	if balise:
		_balise(m)
	return m


func _retirer(o: Dictionary) -> void:
	objets.erase(o)
	if _balises.has(o.n):
		_balises[o.n].queue_free()
		_balises.erase(o.n)
	o.n.queue_free()


func _timbre(i: int) -> void:
	## après ceux de l'île viennent ceux du temple
	var n: int = monde.plan.Timbre.size()
	var a: Array = monde.plan.Timbre[i] if i < n else temple.plan.timbres[i - n]
	_poser_timbre(i, Vector3(a[0], a[1], a[2]) + (Vector3.ZERO if i < n else Temple.ORIGINE), monde if i < n else temple1)


func _poser_timbre(i: int, p: Vector3, ou: Node3D) -> void:
	var m := monde.piece("Timbre", p, 0, 1.35)
	m.reparent(ou)
	Effets.halo(m, Color("ffc53d"), 0.62, 0.45)
	m.set_meta("i", i)
	m.add_to_group("timbres")
	m.visibility_range_end = 110.0


func _peupler(g: String) -> void:
	## certains groupes n'arrivent qu'une fois l'histoire bien avancée
	var G: Dictionary = groupes[g]
	G.vivants = []
	G.t = 0.0
	var m := int(G.l[0][7]) if G.l[0].size() > 7 else 0
	G.pret = mission >= m and (not G.get("automne", false) or mission >= 7)
	if not G.pret:
		return
	if G.has("sol"):
		for a in G.l:
			a[1] = cinema.sol(Vector3(a[0], 5.0, a[2])).y + 0.2
	for a in G.l:
		G.vivants.append(naitre(a[5], Vector3(a[0], a[1], a[2]), g, G.get("automne", false)))


func naitre(t: String, p: Vector3, g := "", automne := false) -> Ennemi:
	var e: Ennemi = {"cracheur": Cracheur, "fouisseur": Fouisseur, "chipeur": Chipeur}.get(t, Ennemi).new()
	if t in ["cracheur", "fouisseur"]:
		e.mat = monde.mat_decor
		e.set("bogue" if t == "cracheur" else "butte", monde.mailles["Bogue" if t == "cracheur" else "Butte"])
	e.vaincu.connect(_chasse)
	add_child(e)
	e.global_position = p
	e.groupe = g
	e.automne = automne
	e.preparer(Fabrique.cauchemar(persos, t), joueur, t)
	joueur.ennemis.append(e)
	if e is Chipeur:
		e.vole.connect(_vole)
		e.rendu.connect(_rendu)
		e.fatigue_vue.connect(func(_e): ui.dire_banniere("Il est à bout de souffle", "C'est le moment : tape-le !", "sceau_or"))
	return e


## --- la chasse aux cauchemars : un timbre à chaque palier, de plus en plus espacés ; au centième, la cape
const PALIERS := [3, 8, 14, 21, 29, 38, 48, 58, 69, 80, 90, 100]  ## cauchemars à vaincre pour chaque timbre de chasse


func _chasse(e: Node3D) -> void:
	var n := int(faits.get("chasse", 0)) + 1
	faits["chasse"] = n
	var k := PALIERS.find(n)
	var s := PALIERS.filter(func(x): return x > n)
	ui.montrer_chasse(n, s[0] if not s.is_empty() else 0)
	if k < 0 or 2030 + k in timbres_pris:
		return
	timbres_pris.append(2030 + k)
	Sons.jouer("timbre", -3, 1.0, 0.0)
	var t := monde.piece("Timbre", e.global_position + Vector3(0, 0.8, 0), 0, 1.3)
	await _vers_pli(t)
	ui.gagner_timbre(timbres_pris.size() - voles)
	ui.dire_banniere("Timbre de chasse, %d sur 12" % (k + 1), "%d cauchemars renvoyés au lit" % n, "sceau_or")
	_offrir()
	_maj()
	sauver()


func _vers_pli(t: Node3D, ou := Vector3.ZERO) -> void:
	## ou : l'origine du lieu où le timbre est posé
	var o := t.position
	var w := create_tween()
	w.tween_method(
		func(x: float):
			t.position = o.lerp(joueur.global_position - ou + Vector3(0, 0.8, 0), x * x) + Vector3(0, 2.4 * sin(x * PI), 0)
			t.rotation.y = x * 14.0,
		0.0,
		1.0,
		0.9
	)
	await w.finished
	t.queue_free()
	Effets.gerbe(joueur.global_position + Vector3(0, 0.9, 0), 18, Color("ffd86a"), 0.7, 4.0, Vector3.UP, 90, 1.5, 0.9, "petale")


var voles := 0  ## timbres dans la besace d'un Chipeur : toujours à Pli, seulement hors du compteur


func _vole(_e: Chipeur) -> void:
	if timbres_pris.size() > voles:
		voles += 1
		ui.timbres = timbres_pris.size() - voles
	ui.dire_astuce("Clic gauche|un Chipeur a pris un timbre : rattrape-le et tape-le")
	joueur.pli.visage.pendant("surpris", 1.0)


func _rendu(e: Chipeur) -> void:
	if e.has_meta("pelote"):
		ch2.pelote_rendue(e)
		return
	if e.has_meta("or"):
		tournees.or_rendu(e)
		return
	if not e.butin and not e.dore:
		return
	var t := monde.piece("Timbre", e.global_position + Vector3(0, 0.8, 0), 0, 1.3)
	var o := t.position
	var w := create_tween()
	w.tween_method(
		func(x: float):
			t.position = o.lerp(joueur.global_position + Vector3(0, 0.8, 0), x * x) + Vector3(0, 2.4 * sin(x * PI), 0)
			t.rotation.y = x * 14.0,
		0.0,
		1.0,
		0.9
	)
	await w.finished
	t.queue_free()
	voles = maxi(0, voles - 1)
	ui.gagner_timbre(timbres_pris.size() - voles)
	Sons.jouer("timbre", -3)
	joueur.soigner(1)
	Effets.gerbe(joueur.global_position + Vector3(0, 0.9, 0), 18, Color("ffd86a"), 0.7, 4.0, Vector3.UP, 90, 1.5, 0.9, "petale")


# --- partie : nouvelle, reprise, sauvegarde
func nouvelle_partie() -> void:
	mission = 1
	etape = 0
	faits = {}
	timbres_pris = []
	_vus = []
	joueur.pli.vetir("facteur", "facteur")
	for k in livr:
		livr[k] = 0
	commencer(true)


func sauver() -> void:
	if not commence:
		return
	var p := joueur._sur
	if temple.actif:
		p = ch2.porte() - Vector3(0, 0, 2.5) if temple == orgues else _porte + _porte_u * 3.0
	elif chez.dedans:
		p = chez.seuil()
	compagnon.noter()
	# écrite à côté puis mise en place : une coupure ne peut plus abîmer la partie, et la précédente sert de secours
	var c := chemin()
	var f := FileAccess.open(c + ".neuf", FileAccess.WRITE)
	if not f:
		return
	f.store_string(
		JSON.stringify(
			{
				"v": 1,
				"mission": mission,
				"etape": etape,
				"faits": faits,
				"livr": livr,
				"timbres": timbres_pris,
				"pos": [p.x, p.y, p.z],
				"heure": monde.heure,
				"temple": temple.etape if temple.actif and not temple.visite else -1,
				"tenue": joueur.pli.tenue,
				"cape": joueur.pli.drap,
				"vus": _vus
			}
		)
	)
	f.close()
	if FileAccess.file_exists(c):
		DirAccess.rename_absolute(c, c + ".secours")
	DirAccess.rename_absolute(c + ".neuf", c)


func _lire() -> void:
	var d = null
	for c: String in [chemin(), chemin() + ".secours"]:
		if not d is Dictionary and FileAccess.file_exists(c):
			d = JSON.parse_string(FileAccess.get_file_as_string(c))
	if not d is Dictionary:
		return
	mission = int(d.mission)
	etape = int(d.etape)
	faits = d.faits
	for k in d.livr:
		livr[k] = int(d.livr[k])
	timbres_pris = d.timbres.map(func(x): return int(x))
	joueur.position = Vector3(d.pos[0], d.pos[1] + 0.3, d.pos[2])
	monde.heure = d.heure
	_vus = d.get("vus", [])
	joueur.pli.vetir(d.get("tenue", "facteur"), d.get("cape", "facteur"))
	faits["_temple"] = int(d.temple)
	# partie quittée juste après les quatre cerceaux, ou la Braise en patte : on passe à la suite
	if (mission == 2 and etape == 3 and _compte("cerceau", 4) == 4) or (mission == 4 and etape == 3 and d.temple < 0):
		etape = 4


func _notification(q: int) -> void:
	if q == NOTIFICATION_WM_CLOSE_REQUEST:
		sauver()


func total() -> int:
	return GardeRobe.COLLECTIONS.keys().reduce(
		func(a, k):
			return (
				a
				+ (
					GardeRobe.COLLECTIONS[k][1].size()
					if (
						(GardeRobe.COLLECTIONS[k][4] == 1 and (k != "veillees" or mission > 4))
						or k == "monstres"
						or (k == "courses" and mission > 1)
						or connait_flanelle()
					)
					else 0
				)
			),
		0
	)


func _appliquer() -> void:
	## remet le monde dans l'état qui correspond à l'histoire
	joueur.peut_planer = mission > 2 or (mission == 2 and etape >= 3)
	joueur.peut_accrocher = mission > 3 or (mission == 3 and etape >= 1)
	joueur.peut_souffler = mission > 7 or (mission == 7 and etape >= 1)
	joueur.peut_parer = mission > 8 or (mission == 8 and etape >= 1)
	joueur.peut_piquer = mission > 9 or (mission == 9 and etape >= 1)
	joueur.peut_glisser = mission > 2 or (mission == 2 and etape >= 3)
	var n := livr.values().filter(func(x): return x == 2).size()
	joueur.vie_max = 5 + (1 if n >= 3 else 0) + (1 if n >= 6 else 0)
	joueur.vie = mini(joueur.vie, joueur.vie_max)
	ui.timbres = timbres_pris.size()
	timbres_total = total()
	ui.total = timbres_total
	var ai := mission > 2 or (mission == 2 and etape >= 3)
	for a in monde.ailes:
		a.visible = ai
	monde.moulin_marche = 1.0 if ai else 0.0
	var ouv := mission > 4 or (mission == 4 and etape >= 1)
	if ouv:
		_battants(1.0)
	pnj.Bernique.parties.Chapeau.visible = livr.chapeau == 2
	pnj.Oscar.parties.Lunettes.visible = livr.lunettes == 2
	if mission > 5:
		monde.lentille.material_override.set_shader_parameter("feu", 1.0)
		_allumer_faisceau()
		_oeil(1.0)
		monde.derive = 9.0
	for m in get_tree().get_nodes_in_group("timbres"):
		if m.get_meta("i") in timbres_pris:
			m.queue_free()
	for o in objets.duplicate():
		_retirer(o)
	if mission == 1 and etape == 1:
		for i in 3:
			if not faits.has("lettre%d" % i):
				_objet("Lettre", pt("Lettre", i), "lettre%d" % i, _prend_lettre, 1.6, true)
	if mission == 2 and etape == 1:
		for i in 3:
			if not faits.has("aile%d" % i):
				_objet("Aile", pt("Aile", i) + Vector3(0, 0.5, 0), "aile%d" % i, _prend_aile, 0.8, true)
	if livr.coquillages == 1:
		for i in 5:
			if not faits.has("coq%d" % i):
				_objet("Coquillage", pt("Coquillage", i), "coq%d" % i, _prend_coq, 1.3)
	for q in [["lunettes", "Lunettes", 1.2], ["berceuse", "Melodie", 1.3], ["chapeau", "Nid", 1.0]]:
		if livr[q[0]] == 1 and not faits.has("a_" + q[0]):
			_objet(q[1], pt(q[1]), "a_" + q[0], _prend_objet, q[2], false, q[1] != "Nid")
	ch2.appliquer()
	courses.accorder()
	if tournees:
		tournees.appliquer()
	if journee:
		courrier.appliquer()
		journee.appliquer()
	for l in loisirs:
		l.appliquer()
	_faire_cerceaux()
	_courants_monde()
	_maj()
	_offrir()


func connait_flanelle() -> bool:
	return mission >= 7


func _offrir() -> void:
	## une collection vient de se terminer : son cadeau rejoint la garde-robe
	acquis = GardeRobe.acquis(livr, timbres_pris, mission >= 12)
	if not commence:
		return
	for a in acquis:
		if a in _vus:
			continue
		_vus.append(a)
		if GardeRobe.provenance(a).begins_with("Tu l'as"):
			continue
		var q: String = a.split(":")[0]
		ui.dire_banniere(
			{"tenue": "Nouvelle tenue : ", "cape": "Nouvelle cape : ", "emote": "Nouvelle emote : "}[q] + GardeRobe.nom(a),
			GardeRobe.provenance(a),
			"sceau_or"
		)
		ui.dire_astuce(
			("%d|danser" % (GardeRobe.EMOTES.keys().find(a.split(":")[1]) + 1)) if q == "emote" else "Tab|garde-robe : se changer"
		)


func _emote(k: int) -> void:
	var n: String = GardeRobe.EMOTES.keys()[k]
	if occupe or joueur.bloque:
		return
	if not "emote:" + n in acquis:
		Sons.jouer("vide", -10)
		ui.dire_astuce("Tab|cette emote se gagne avec une collection de timbres")
		return
	var E: Array = GardeRobe.EMOTES[n]
	joueur.danser(E[1])
	joueur.pli.visage.pendant(E[2], 600.0 if E[4] else 2.2)
	_danse = E[3]
	for c in pnj:
		if pnj[c].visible and pnj[c].global_position.distance_to(joueur.global_position) < 6.0 and n in ["youpi", "coucou"]:
			mots.vu("emote", c)
	Sons.jouer("souffle", -12, 1.3)
	for q in pnj.values():
		if q.visible and q.global_position.distance_to(joueur.global_position) < 9.0:
			q.regarde = joueur.global_position
			q.acteur.jouer(["salue"] if n == "coucou" else (["joie_saute", "tape", "joie_saute"] if E[3] else ["curieux"]))


func _fin_emote() -> void:
	_danse = false
	joueur.pli.visage.humeur = "normal"
	joueur.pli.visage._h = 0.0


var _danse := false


func commencer(neuf: bool) -> void:
	if commence:
		return
	commence = true
	ui.titre_on = false
	if Jeu.arg("essai") == "":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	monde.vitesse_jour = 1.0
	_appliquer()
	joueur.vie = joueur.vie_max
	joueur.velocity = Vector3.ZERO
	cam._pos = joueur.position
	joueur._sur = joueur.position
	joueur.depart = pt("Pli") + Vector3(0, 0.1, 0)
	joueur.pli.cape.replacer()
	if neuf:
		monde.heure = 0.06
		await cinema.jouer("arrivee")
	else:
		cam.fixe = false
		await get_tree().create_timer(0.6).timeout
	joueur.bloque = false
	cam.lacet = 0.0
	joueur._cap = PI
	if faits.get("_temple", -1) >= 0 and mission in [4, 10]:
		temple = temple1 if mission == 4 else orgues
		entrer_temple(mini(faits._temple, 3))
	faits.erase("_temple")
	_maj()
	if neuf:
		ui.dire_banniere("Premier jour", "Mission 1")
		ui.dire_astuce("Z Q S D|bouger|Souris|regarder")
	sauver()


# --- commandes
func _unhandled_input(e: InputEvent) -> void:
	if not commence:
		return
	if cinema.actif:
		cinema.entree(e)
		get_viewport().set_input_as_handled()
	elif dialogue.actif:
		get_viewport().set_input_as_handled() if dialogue.entree(e) else null
	elif e.is_action_pressed("parler") and joueur.etat == "pose" and not occupe and not joueur.bloque:
		installe.agir_place()
	elif e.is_action_pressed("tendre") and _libre():
		for l in loisirs:
			if l.tendre() != "":
				l.cajoler()
				break
	elif e.is_action_pressed("parler") and _libre():
		var p := _proche_pnj()
		var l := _loisir()
		if l and (l.devant() or not p):
			l.agir()
		elif p:
			parler(p)
		elif ch2.appel() != "":
			ch2.appeler()
		elif journee.maison() != "":
			journee.toquer(journee.maison())
		elif tournees.invite() != "":
			tournees.agir()
		elif _mouton():
			_mouton().calin(joueur, cam)
			journee.noter("mouton")
			mots.vu("mouton", "")
		elif _a_la_porte():
			temple = temple1
			entrer_temple(0)
		elif ch2.a_la_porte():
			temple = orgues
			entrer_temple(0)
		elif _a_la_sortie():
			sortir_temple()


## les petites choses à faire : maison, ballon, courrier, pêche, bancs, cache-cache, mouton, câlins
var loisirs: Array[Loisir] = []
var petales: CPUParticles3D  ## ceux qui volent autour de Pli, dehors
var chez: ChezPli
var ballon: EnBallon
var mots: PetitsMots
var peche: Peche
var bancs: Bancs
var cachette: Cachette
var compagnon: Compagnon
var calins: Calins
var installe: Loisir  ## celui qui a fait asseoir Pli


func _loisir() -> Loisir:
	## ce que E propose ici ; ce qui passe avant « Parler » d'abord
	for l in loisirs:
		if l.devant():
			return l
	for l in loisirs:
		if l.invite() != "":
			return l
	return null


func _libre() -> bool:
	return commence and not occupe and not joueur.bloque and joueur.is_on_floor() and joueur.etat == "libre"


func _mouton() -> Mouton:
	for m: Mouton in get_tree().get_nodes_in_group("moutons"):
		if m.dispo() and m.global_position.distance_to(joueur.global_position) < 1.7 and m.is_visible_in_tree():
			return m
	return null


func _invite_libre() -> String:
	if journee.maison() != "":
		return "Toquer"
	var s := tournees.invite()
	return s if s != "" else ("Caresser" if _mouton() else "")


func _proche_pnj() -> Pnj:
	if cachette.en or chez.dedans:
		return null
	for k in pnj:
		var v: Vector3 = pnj[k].global_position - joueur.global_position
		if pnj[k].visible and Vector2(v.x, v.z).length() < (3.0 if k == "Bernique" else 2.6) and absf(v.y) < 1.5:
			return pnj[k]
	return null


func _a_la_porte() -> bool:
	return (
		(mission > 4 or (mission == 4 and etape in [1, 2]))
		and not temple.actif
		and joueur.global_position.distance_to(_porte) < 3.0
	)


func _dans_portail() -> bool:
	## comme aux Orgues : il suffit de marcher dans le tourbillon
	if not _a_la_porte() or not commence or occupe or joueur.bloque or joueur._retour or not ui.dialogue.is_empty():
		return false
	var v := joueur.global_position - pt("Porte")
	var x := v.dot(_porte_u)
	return x > -1.5 and x < 0.62 and (v - _porte_u * x).length() < 6.0 and absf(v.dot(_porte_u.cross(Vector3.UP))) < 1.9


func _a_la_sortie() -> bool:
	return (
		temple.actif
		and (
			joueur.global_position.distance_to(temple.origine + Vector3(0, 0, 4.4)) < 2.0
			or (veillee.finie and joueur.global_position.distance_to(veillee.foyer) < 2.4)
		)
	)


# --- dialogues : le texte et le jeu sont dans atelier/textes/dialogues.txt, ici seulement qui dit quoi, et ce que ça déclenche
func parler(q: Pnj) -> void:
	var c := _conversation(q.cle)
	await dialogue.jouer(c[0], q)
	if c[1].is_valid():
		c[1].call()


func _conversation(k: String) -> Array:
	var rien := Callable()
	var M := mission * 10 + etape
	var libre := k + (".libre" if mission < 6 else (".libre6" if mission == 6 else ".libre7"))
	var tc := tournees.conversation(k)
	if tc.is_empty():
		tc = courrier.conversation(k)
	if tc.is_empty() and k == "Cachet" and mission >= 12 and not faits.has("fete"):
		tc = ["Cachet.fete", func(): cinema.fete()]
	if tc.is_empty() and k == "Cachet" and faits.has("fete") and pnj[k].signe == "":
		_visites += 1
		if _visites % 3 == 2:
			tc = [
				"Cachet.revoir",
				func():
					if dialogue._choix == 0:
						cinema.fete()
			]
	if tc.is_empty() and pnj[k].signe == "":
		var vu := journee.propos(k)
		if vu != "":
			tc = [vu, rien]
	if tc.is_empty() and k == "Puce" and cachette.proposable():
		tc = [
			"Puce.cache" if not faits.has("cache_gagne") else "Puce.cache2",
			func():
				if dialogue._choix == 0:
					cachette.lancer()
		]
	if not tc.is_empty():
		return tc
	if k in Chapitre2.HABITANTS or (k == "Cachet" and mission >= 6 and (M == 60 or livr.colis > 0)):
		return ch2.conversation(k)
	match k:
		"Cachet":
			if M == 10:
				return [
					"Cachet.10",
					func():
						avancer()
						ui.dire_astuce("Espace|sauter|Clic gauche|frapper")
				]
			if M == 11:
				return ["Cachet.11", rien]
			if M == 12:
				return [
					"Cachet.epreuve",
					func():
						await lancer_epreuve()
						ui.dire_astuce("Espace|sauter dans les cerceaux hauts|Maj|plonger pour gagner du temps")
				]
			if M == 13:
				return ["Cachet.13", reprendre_epreuve]
			if M == 14:
				return [
					"Cachet.12",
					func():
						await cinema.jouer("secousse")
						await dialogue.jouer("Cachet.12b", pnj.Cachet)
						_finir_mission()
				]
			if livr.colis == 0 and mission >= 3:
				return [
					"Cachet.colis",
					func():
						livr.colis = 1
						faits["a_colis"] = 1
						_nouvelle_livraison("colis")
				]
			return ["Cachet.libre%d" % clampi(mission, 2, 6), rien]
		"Zephyrine":
			if M == 20:
				return ["Zephyrine.20", func(): avancer()]
			if M == 21:
				return ["Zephyrine.21", rien]
			if M == 22:
				return [
					"Zephyrine.22",
					func():
						await cinema.jouer("moulin")
						await dialogue.jouer("Zephyrine.22b", pnj.Zephyrine)
						avancer()
						Sons.jouer("enigme", -4, 1.0, 0.0)
						ui.dire_banniere("Ta cape sait planer !", "Garde Espace appuyé en l'air", "sceau_or")
						ui.dire_astuce("Espace|garder en l'air pour planer")
				]
			if M == 23:
				return ["Zephyrine.23", rien]
			if M == 24:
				return ["Zephyrine.24", func(): lancer_epreuve()]
			if M == 25:
				return ["Zephyrine.25", reprendre_epreuve]
			if livr.galette == 0 and mission >= 3:
				return [
					"Zephyrine.galette",
					func():
						livr.galette = 1
						_nouvelle_livraison("galette")
						_chrono = 40.0
				]
			if livr.galette == 1 and _chrono < 0.0:
				return ["Zephyrine.froide", func(): _chrono = 40.0]
		"Toufik":
			if M == 30:
				return [
					"Toufik.30",
					func():
						avancer()
						Sons.jouer("enigme", -4, 1.0, 0.0)
						ui.dire_banniere("Ta cape sait s'accrocher !", "Clic droit " + Jeu.PAVE + " vers un anneau doré", "sceau_or")
						ui.dire_astuce("Clic droit|s'accrocher à un anneau " + Jeu.PAVE)
				]
			if livr.coquillages == 0 and mission >= 3:
				return [
					"Toufik.coquillages",
					func():
						livr.coquillages = 1
						_nouvelle_livraison("coquillages")
				]
			if livr.coquillages == 1:
				return ["Toufik.coq%d" % _coq(), rien] if _coq() < 5 else ["Toufik.coqfin", func(): _livrer("coquillages")]
		"Puce":
			if M == 31:
				return ["Puce.31", func(): avancer()]
			if livr.colis == 1:
				return ["Puce.colis", func(): _livrer("colis")]
		"Oscar":
			if M == 32:
				return ["Oscar.32", func(): lancer_epreuve()]
			if M == 33:
				return ["Oscar.33", reprendre_epreuve]
			if livr.lunettes == 0 and mission >= 4:
				return [
					"Oscar.lunettes",
					func():
						livr.lunettes = 1
						_nouvelle_livraison("lunettes")
				]
			if livr.lunettes == 1 and faits.has("a_lunettes"):
				return ["Oscar.lunettesfin", func(): _livrer("lunettes")]
			if livr.lunettes == 1:
				return ["Oscar.lunettes1", rien]
		"Lichen":
			if M == 40:
				return ["Lichen.40", func(): _ouvrir_porte()]
			if M in [41, 42]:
				return ["Lichen.41", rien]
			if M == 44:
				return ["Lichen.44", reprendre_epreuve]
			if livr.berceuse == 0 and mission >= 3:
				return [
					"Lichen.berceuse",
					func():
						livr.berceuse = 1
						_nouvelle_livraison("berceuse")
				]
			if livr.berceuse == 1 and faits.has("a_berceuse"):
				return ["Lichen.berceusefin", func(): _livrer("berceuse")]
			if livr.berceuse == 1:
				return ["Lichen.berceuse1", rien]
		"Bernique":
			if livr.galette == 1 and _chrono >= 0.0:
				return [
					"Bernique.galettefin",
					func():
						_chrono = -1.0
						ui.minuteur = -1.0
						_livrer("galette")
				]
			if livr.chapeau == 0:
				return [
					"Bernique.chapeau",
					func():
						livr.chapeau = 1
						_nouvelle_livraison("chapeau")
				]
			if livr.chapeau == 1 and faits.has("a_chapeau"):
				return [
					"Bernique.chapeaufin",
					func():
						_livrer("chapeau")
						pnj.Bernique.parties.Chapeau.visible = true
				]
			if livr.chapeau == 1:
				return ["Bernique.chapeau1", rien]
		"Aurore":
			if mission == 5:
				return ["Aurore.50", _finale]
	return [libre, rien]


func _coq() -> int:
	return _compte("coq", 5)


# --- avancement
func avancer() -> void:
	etape += 1
	_appliquer()
	sauver()


## une course de l'histoire commence : les cerceaux apparaissent et Pli se retrouve sur la ligne
func lancer_epreuve(sur_place := false) -> void:
	## sur_place : Pli rejoint lui-même la ligne de départ
	avancer()
	var k := courses.du_moment()
	if k == "":
		return
	Sons.jouer("fanfare", -8, 1.3, 0.0)
	ui.dire_banniere(
		Courses.TRACES[k][0], "%d cerceaux en %d secondes" % [Courses.TRACES[k][3].size(), courses.duree(k)], "sceau_or"
	)
	ui.dire_astuce("Espace|garder en l'air ; le chrono part au premier cerceau")
	if not sur_place:
		await courses.au_depart(k)


func reprendre_epreuve() -> void:
	if courses.histoire():
		courses.tracer(courses.en)
		courses.au_depart(courses.en)


func _epreuve_finie(k: String, x: float) -> void:
	if k != courses.du_moment():
		tournees.course_finie(k, x)
		return
	faits["temps_" + k] = snappedf(x, 0.1)
	ui.dire_banniere(Courses.TRACES[k][0], "Réussi en %.1f secondes" % x, "sceau_ok")
	while not joueur.is_on_floor() or joueur._retour:
		await get_tree().process_frame
	if k in ["moulin", "iles", "temple", "cretes"]:
		_finir_mission()
	else:
		joueur.soigner()
		avancer()


func _finir_mission() -> void:
	ui.dire_banniere(MISSIONS[mission - 1][0], "Mission accomplie", "sceau_ok")
	mission += 1
	etape = 0
	_appliquer()
	_fete()
	if mission <= 11:
		ui.dire_banniere(MISSIONS[mission - 1][0], "Mission %d" % mission)
	sauver()


func _fete() -> void:
	joueur.soigner()
	joueur.forcee = "joie"
	_tenir(true)
	Sons.jouer("fanfare", -4, 1.0, 0.0)
	joueur.pli.visage.pendant("joie", 2.0)
	Effets.gerbe(joueur.global_position + Vector3(0, 1.4, 0), 40, Color("ffc53d"), 2.2, 5.0, Vector3.UP, 60, 3.0, 2.0, "petale")
	await get_tree().create_timer(1.8).timeout
	joueur.forcee = ""
	_tenir(false)


func _nouvelle_livraison(k: String) -> void:
	ui.dire_banniere(LIVR[k][0], "Nouvelle livraison", "sceau_or")
	_appliquer()
	sauver()


func _livrer(k: String) -> void:
	livr[k] = 2
	ui.dire_banniere("Timbre rare : " + LIVR[k][2], LIVR[k][0], "sceau_or")
	var v := joueur.vie_max
	_appliquer()
	if joueur.vie_max > v:
		ui.dire_banniere("Un cœur de plus !", "", "coeur")
	_fete()
	sauver()


func _eclat(n: Node3D, s := "lettre") -> void:
	Effets.gerbe(n.global_position, 18, Color("fff0c0"), 1.4, 4.0, Vector3.UP, 180, 1.0, 0.9, "petale")
	Effets.anneau(n.global_position, 1.8, Color("fff0c0"), 0.5, false)
	Sons.jouer(s, -3, 1.0, 0.0)
	joueur.pli.visage.pendant("joie", 1.4)


func _prend_lettre() -> void:
	joueur.soigner()
	var n := _compte("lettre", 3)
	ui.dire_banniere("Lettre retrouvée" if n < 3 else "Les trois lettres sont là !")
	if n == 3:
		avancer()


func _prend_aile() -> void:
	joueur.soigner()
	var n := _compte("aile", 3)
	ui.dire_banniere("Aile du moulin", "%d sur 3" % n)
	if n == 3:
		avancer()


func _prend_coq() -> void:
	if _coq() == 5:
		ui.dire_banniere("Les cinq coquillages !", "Toufik va être content", "sceau_or")


func _prend_objet() -> void:
	ui.dire_banniere("Trouvé !", "Il n'y a plus qu'à livrer", "sceau_or")


func _compte(k: String, m: int) -> int:
	var n := 0
	for i in m:
		if faits.has(k + str(i)):
			n += 1
	return n


func _faire_cerceaux() -> void:
	for c in _cerceaux:
		if is_instance_valid(c):
			c.queue_free()
	_cerceaux = []
	if mission != 2 or etape != 3:
		return
	var P := [Vector3(-55.5, 11.0, -29.0), Vector3(-46.0, 9.8, -26.0), Vector3(-37.0, 8.4, -22.5), Vector3(-28.0, 6.2, -19.0)]
	for i in 4:
		if not faits.has("cerceau%d" % i):
			var m := monde.piece("Anneau", P[i], 0, 3.0)
			var u: Vector3 = P[mini(i + 1, 3)] - P[mini(i, 2)]
			m.rotation.y = atan2(u.x, u.z)
			Effets.halo(m, Color("8fe3ff"), 1.4, 0.5)
			m.set_meta("i", i)
			_cerceaux.append(m)


func _courants_monde() -> void:
	## les colonnes d'air du moment ; celles qui restent ne bougent pas, une nouvelle se lève, une ancienne retombe
	var l := []
	if joueur.peut_planer:
		l = Monde.COURANTS.duplicate()
	if flanelle.presente:
		l.append_array(flanelle.courants(courses.en))
	var avant := _courants
	_courants = []
	for q in l:
		var deja := avant.filter(func(c): return c[0].is_equal_approx(q[0]))
		if deja:
			avant.erase(deja[0])
			_courants.append(deja[0])
			continue
		var c := Colonne.du_monde(monde, q)
		_courants.append([q[0], q[1], q[2], false, c])
		if courses.en != "":
			c.se_lever()
	for c in avant:
		c[4].retomber()
	if not temple.actif:
		joueur.courants = _courants


# l'histoire prend ou rend les commandes
func _tenir(b: bool) -> void:
	occupe = b
	joueur.bloque = b


# --- le temple
func _battants(k: float) -> void:
	for i in monde.battants.size():
		var b := monde.battants[i]
		if not b.has_meta("r"):
			b.set_meta("r", b.rotation.y)
	for i in monde.battants.size():
		monde.battants[i].rotation.y = monde.battants[i].get_meta("r") + (1.75 if i == 0 else -1.75) * k


func _ouvrir_porte() -> void:
	etape = 1
	await cinema.jouer("porte")
	_battants(1.0)
	_appliquer()
	sauver()


func entrer_temple(n: int) -> void:
	_tenir(true)
	ui.voiler(1.0)
	await get_tree().create_timer(0.6).timeout
	for g in groupes:
		for e in groupes[g].vivants:
			if is_instance_valid(e):
				e.visible = false
				e.process_mode = Node.PROCESS_MODE_DISABLED
	var autre := temple == orgues
	var fini := mission != (10 if autre else 4)
	if not fini:
		etape = 2
	temple.entrer(n, fini)
	Sons.musique("musique_orgues" if autre else "musique_temple")
	Sons.ambiance(0.0)
	await get_tree().create_timer(0.35).timeout
	ui.voiler(0.0)
	_tenir(false)
	_maj()
	sauver()
	if fini:
		veillee.ouvrir(temple)
		return
	ui.dire_banniere(
		"Les Grandes Orgues" if autre else "Le temple sous la colline",
		"Au cœur de l'insomnie" if autre else "Dans le rêve de l'île"
	)
	if n == 0:
		ui.dire_astuce(
			(
				"F|souffler sur les trois roues, sans traîner"
				if autre
				else "Clic gauche|réveiller les trois cristaux avant qu'ils ne se rendorment"
			)
		)


func sortir_temple() -> void:
	_tenir(true)
	ui.voiler(1.0)
	await get_tree().create_timer(0.6).timeout
	veillee.fermer()
	temple.sortir()
	flanelle.montrer(flanelle.presente)  # cachée avec le reste : absente, elle le reste, et son pont aussi
	cam.large = 1.0
	var po := ch2.porte() if temple == orgues else _porte
	var pu := Vector3(0, 0, -1) if temple == orgues else _porte_u
	joueur.global_position = po + pu * 2.6 + Vector3(0, 0.3, 0)
	joueur.velocity = Vector3.ZERO
	joueur._sur = joueur.global_position
	joueur.depart = pt("Pli")
	joueur._cap = atan2(pu.x, pu.z)
	cam.lacet = joueur._cap + PI
	cam._pos = joueur.global_position
	joueur.pli.cape.replacer()
	ui.boss_vie = -1.0
	Sons.ambiance(1.0)
	for g in groupes:
		for e in groupes[g].vivants:
			if is_instance_valid(e) and e.global_position.distance_to(po) < 17.0:
				e.mort = true
				e.queue_free()
				continue
			if is_instance_valid(e):
				e.visible = true
				e.process_mode = Node.PROCESS_MODE_INHERIT
	if mission in [4, 10] and etape == 2:
		etape = 1
	_courants_monde()
	await get_tree().create_timer(0.4).timeout
	ui.voiler(0.0)
	_tenir(false)
	_maj()
	sauver()


func _temple_etape(n: int) -> void:
	if temple == orgues and n < 4:
		ui.dire_astuce(
			[
				"",
				"Clic droit|juste à temps : rendre leur lueur aux hiboux " + Jeu.PAVE,
				"F|en l'air, près d'un tambour : bondir dessus, il te renvoie au suivant",
				""
			][n]
		)
	else:
		match n:
			1:
				ui.dire_astuce("Espace|garder dans le souffle doré pour monter")
			2:
				ui.dire_astuce("Espace|saute au-dessus d'une dalle, puis|F|écrase-la")
			3:
				ui.dire_astuce("")
			4:
				ui.boss_vie = 1.0
				ui._bv = 1.0
				cam.large = 1.65
				Sons.musique("musique_insomnie" if temple == orgues else "musique_boss")
				ui.boss_nom = "L'Insomnie" if temple == orgues else "Le Grand Cauchemar"
				ui.boss_image = "p_insomnie" if temple == orgues else "p_cauchemar"
				ui.dire_astuce(
					(
						"Clic droit|juste à temps : lui rendre ses lueurs " + Jeu.PAVE
						if temple == orgues
						else "Espace|sauter au-dessus des ondes|Maj|esquiver la charge"
					)
				)
				if not temple.boss.coup.is_connected(_coup_boss):
					temple.boss.coup.connect(_coup_boss)
					temple.boss.vaincu.connect(
						func():
							ui.boss_vie = -1.0
							cam.large = 1.0
							Sons.musique("musique_orgues" if temple == orgues else "musique_temple")
					)
	_maj()
	sauver()


func _coup_boss(r: int) -> void:
	ui.boss_vie = float(r) / Boss.PV
	if temple == orgues and r == Boss.SEUILS[1]:
		ui.dire_banniere("Elle se cache dans ses feuilles", "Approche, et souffle : quatre fois F", "sceau_or")
	if temple == orgues and r == Boss.SEUILS[2]:
		ui.dire_banniere("Elle prend son envol", "Monte dans un souffle, puis F quand la cible apparaît", "sceau_or")


var _conseil := ""


func _conseil_boss() -> String:
	## face à l'Insomnie, ce qu'il faut faire maintenant, tant qu'il faut le faire
	var b := orgues.boss as Insomnie
	if temple != orgues or not temple.actif or not b or not b.actif or b.mort:
		return ""
	if b.au_sol():
		return "Clic gauche|frappe son réveil, vite !"
	match b.manche:
		1:
			return "Clic droit|juste à temps : lui rendre ses lueurs " + Jeu.PAVE
		2:
			return (
				(
					"F|souffle ses feuilles : %s"
					% (["", "encore une fois !", "encore deux fois", "encore trois fois", "quatre couches à chasser"][b.feuilles])
				)
				if b.global_position.distance_to(joueur.global_position) < 11.0
				else "!|approche-toi d'elle, puis F pour souffler ses feuilles"
			)
	return (
		"F|la cible est là : pique sur elle !"
		if joueur.proie == b
		else (
			"Espace|garder : monte dans un des quatre souffles"
			if joueur.global_position.y < b.centre.y + 3.0
			else "Espace|garder : plane vers elle"
		)
	)


func _braise() -> void:
	Effets.gerbe(joueur.global_position + Vector3(0, 1.2, 0), 40, Color("ffd86a"), 2.0, 6.0, Vector3.UP, 180, 1.0, 1.6, "petale")
	etape = 3
	await _fete()
	_tenir(true)
	Sons.jouer("eveil", -4)
	joueur.pli.gestes.actif = true
	joueur.pli.acteur.jouer(["ecoute"], true)
	ui.bulles.recit(Langue.t("Tu tiens la Braise. Tout autour, le rêve s'apaise. L'île soupire."), "")
	ui.bulles.bandeau.n = 90.0
	await get_tree().create_timer(3.2).timeout
	joueur.pli.gestes.actif = false
	joueur.pli.acteur.cesser()
	ui.bulles.bandeau = {}
	await sortir_temple()
	# le soupir de l'île emporte la lettre pour Aurore : il faut la rattraper jusqu'au village
	_tenir(true)
	Sons.jouer("souffle", 0, 0.6)
	joueur.pli.cape.vent = Vector3(0, 6, 14)
	joueur.pli.visage.pendant("peur", 2.0)
	var s := Langue.t("L'île soupire d'aise… et la lettre pour Aurore s'envole en haut de la colline. Rattrape-la !")
	ui.bulles.recit(s, "0".repeat(s.length()))
	ui.bulles.bandeau.n = 400.0
	await get_tree().create_timer(3.4).timeout
	ui.bulles.bandeau = {}
	joueur.pli.cape.vent = Vector3.ZERO
	_tenir(false)
	await lancer_epreuve(true)


# --- la fin
func _allumer_faisceau() -> void:
	if _faisceau:
		return
	_faisceau = Node3D.new()
	monde.add_child(_faisceau)
	_faisceau.position = monde.lentille.position
	for s: float in [1.0, -1.0]:
		Fabrique.poser(_faisceau, Fabrique.tube(9.0, 0.7, 90.0), Fabrique.nuance("faisceau"), Vector3(s * 45.0, 0, 0)).rotation.z = (
			-s * PI / 2
		)
	Effets.halo(_faisceau, Color("ffd98a"), 6.0, 0.5)


var _boss_deja := false


func _rencontre_boss() -> void:
	## la scène d'entrée ne se joue qu'une fois : après une défaite, on repart droit au combat
	if not _boss_deja:
		_boss_deja = true
		await cinema.jouer("insomnie" if temple == orgues else "boss")
	temple.lancer_boss()


func _eteindre_faisceau() -> void:
	if _faisceau:
		_faisceau.queue_free()
		_faisceau = null


func _oeil(k: float) -> void:
	monde.paupiere.rotation.z = 1.45 * k


func _finale() -> void:
	mission = 6
	etape = 0
	var h0 := monde.heure
	monde.vitesse_jour = 0.0
	await cinema.jouer("reveil")
	monde.heure = maxf(h0, 0.05) if h0 < 0.8 else 0.06
	monde.vitesse_jour = 1.0
	ui.dire_banniere("La dernière lettre", "Mission accomplie", "sceau_ok")
	ui.dire_banniere("Fin du premier chapitre", "Merci d'avoir porté ces lettres", "sceau_or")
	await _fete()
	_appliquer()
	sauver()


# --- ce que lit le carnet
func _but() -> Array:
	if mission >= 6:
		return ch2.but()
	if temple.actif:
		return [
			(
				[
					"Réveille les trois cristaux",
					"Traverse le souffle de l'île",
					"Écrase les trois dalles",
					"Affronte le Grand Cauchemar"
				][mini(temple.etape, 3)]
				if etape == 2
				else ""
			),
			[]
		]
	var o := []
	for q in objets:
		if q.id.begins_with("lettre") or q.id.begins_with("aile"):
			o.append(q.n.position)
	match mission * 10 + etape:
		10:
			return ["Rejoins Madame Cachet devant le Relais", [pt("PNJ_Cachet")]]
		11:
			return ["Retrouve les lettres envolées : %d / 3" % _compte("lettre", 3), o]
		12:
			return ["Rapporte les lettres à Madame Cachet", [pt("PNJ_Cachet")]]
		13:
			return ["L'épreuve du facteur : fais le tour du village", courses.reperes()]
		14:
			return ["Retourne voir Madame Cachet", [pt("PNJ_Cachet")]]
		20:
			return ["Porte la lettre à Zéphyrine, au moulin", [pt("PNJ_Zephyrine")]]
		21:
			return ["Retrouve les ailes du moulin : %d / 3" % _compte("aile", 3), o]
		22:
			return ["Rapporte les ailes à Zéphyrine", [pt("PNJ_Zephyrine")]]
		23:
			return ["Plane à travers les cerceaux : %d / 4" % (4 - _cerceaux.size()), _cerceaux.map(func(c): return c.position)]
		24:
			return ["Retourne voir Zéphyrine, au moulin", [pt("PNJ_Zephyrine")]]
		25:
			return ["Descends du moulin, de cerceau en cerceau", courses.reperes()]
		30:
			return ["Trouve Toufik sur la plage, à l'est", [pt("PNJ_Toufik")]]
		31:
			return ["Accroche-toi aux anneaux jusqu'à l'île de Puce", [pt("PNJ_Puce")]]
		32:
			return ["Rejoins Oscar sur son île", [pt("PNJ_Oscar")]]
		33:
			return ["Rejoins la plage d'île en île", courses.reperes()]
		40:
			return ["Va voir Lichen, au terrier de la forêt", [pt("PNJ_Lichen")]]
		41, 42:
			return ["Entre dans le temple, au nord", [_porte]]
		44:
			return [
				(
					"Rattrape la lettre pour Aurore"
					if courses.lancee or joueur.global_position.distance_to(courses.depart("temple")) < 14.0
					else "Monte sur la colline, la lettre pour Aurore y tourne"
				),
				courses.reperes()
			]
		50:
			return [
				"Grimpe au sommet du Phare",
				[
					(
						pnj.Aurore.position
						if (
							Vector2(joueur.global_position.x - pt("Phare").x, joueur.global_position.z - pt("Phare").z).length()
							< 14.0
						)
						else pt("Phare") + Vector3(0, 2, 0)
					)
				]
			]
	return ["", []]


func _maj() -> void:
	var b := _but()
	ui.dire_objectif(b[0])
	ui.marqueurs = b[1].map(func(p): return {"p": p + Vector3(0, 2.4, 0)}) if commence else []
	if not temple.actif:
		for q in Quetes.liste(self):
			if q.lancee and q.qui != "":
				ui.marqueurs.append({"p": q.ou[0] + Vector3(0, 2.4, 0), "icone": "sceau_or"})
		ui.marqueurs.append_array(tournees.marqueurs())
		for l in loisirs:
			ui.marqueurs.append_array(l.marqueurs())
	if chez and chez.dedans:
		ui.marqueurs = []
	var pr: String = (
		ch2.demandeur()
		if mission >= 6
		else (
			{
				10: "Cachet",
				12: "Cachet",
				14: "Cachet",
				20: "Zephyrine",
				22: "Zephyrine",
				24: "Zephyrine",
				30: "Toufik",
				31: "Puce",
				32: "Oscar",
				40: "Lichen",
				50: "Aurore"
			}
			. get(mission * 10 + etape, "")
		)
	)
	var dem := Quetes.liste(self).map(func(q): return q.qui)
	for k in pnj:
		pnj[k].signe = "!" if k == pr else ("?" if k in dem else "")


func sur_ile() -> bool:
	return not temple.actif and not chez.dedans


func lieux() -> Array:
	return (
		(
			[
				["Nuit-Blanche", flanelle.pt("PNJ_Girolle") + Vector3(4, 0, 2)],
				["Bergerie", flanelle.pt("Bergerie")],
				["Orgues", flanelle.pt("Orgues")],
				["Citrouilles", flanelle.pt("PNJ_Marron") + Vector3(8, 0, 6)],
				["Piliers", flanelle.pt("Event", 1)]
			]
			if connait_flanelle()
			else []
		)
		+ [
			["Relais de poste", pt("Relais")],
			["Chez Pli", pt("MaisonPli")],
			["Moulin", pt("Moulin")],
			["Terrier", pt("Terrier")],
			["Lagon", Vector3(80, 0, 8)],
			["Temple", pt("Porte") + Vector3(0, 0, -6)],
			["Phare", pt("Phare") + Vector3(0, 0, 10)],
			["Île de Puce", Vector3(128, 0, -8)],
			["Île d'Oscar", Vector3(124, 0, 62)],
			["Belvédère", Vector3(-88, 0, -14)]
		]
	)


func moment() -> String:
	var h := monde.heure
	if meteo.temps != "beau":
		return Meteo.NOMS[meteo.temps]
	return (
		"Il fait nuit, le jour revient vite"
		if monde.est_nuit()
		else (
			"Petit matin"
			if h < 0.12
			else ("Matinée" if h < 0.32 else ("Plein midi" if h < 0.5 else ("Après-midi" if h < 0.7 else "Le soir tombe")))
		)
	)


func liste_missions() -> Array:
	var l := []
	for i in 5 if mission <= 5 else 11:
		l.append([MISSIONS[i][0], 2 if mission > i + 1 else (1 if mission == i + 1 else 0), MISSIONS[i][1]])
	return l


func liste_livraisons() -> Array:
	## [nom, état, ce qu'il faut faire, image]
	var quoi := {}
	for q in Quetes.liste(self):
		quoi[q.titre] = q.quoi
	return livr.keys().map(
		func(k): return [LIVR[k][0], livr[k], "Livré" if livr[k] == 2 else quoi.get(LIVR[k][0], ""), LIVR[k][1]]
	)


# --- chaque image
func _process(d: float) -> void:
	_t += d
	_rafr -= d
	if _faisceau:
		_faisceau.rotation.y = _t * 0.5
		if not cinema.actif:
			_faisceau.visible = monde.heure > 0.66
		if mission > 5 and not occupe:
			monde.lentille.material_override.set_shader_parameter("feu", 1.0 if _faisceau.visible else 0.35)
	if commence and _rafr < 0.0:
		_rafr = 0.5
		_maj()
	if not commence:
		_titre_t += d
		var a := -0.20 + 0.06 * sin(_titre_t * 0.16)
		var p0 := pt("Pli")
		var v := Vector3(sin(a), 0, cos(a)) * 4.6
		joueur._cap = a
		cam.filmer(p0 + v + Vector3(0, 1.0, 0), p0 + Vector3(0, 1.45, 0) + Vector3(-cos(a), 0, sin(a)) * 1.55)
		cam._fx = 1.0
		return
	var p := joueur.global_position + Vector3(0, 0.55, 0)
	_ramasse_timbres(d, p)
	for k in pnj:
		pnj[k]._bulle.visible = pnj[k].signe != "" and not pnj[k].scene and not (cachette.en and k == "Puce") and not ui.dialogue and not ui.cine
	joueur.abri = pnj.values().any(func(n): return n.visible and n.global_position.distance_to(joueur.global_position) < 5.5)
	if not temple.actif and not chez.dedans:
		_portail.ouvert = mission > 4 or (mission == 4 and etape in [1, 2])
		if _dans_portail():
			temple = temple1
			entrer_temple(0)
			Sons.jouer("souffle", -3, 0.6, 0.0)
		_monde_vivant(d, p)
	if _chrono >= 0.0 and not occupe and not ui.dialogue:
		_chrono -= d
		ui.minuteur = maxf(_chrono, 0.0)
		if _chrono < 0.0:
			ui.minuteur = -1.0
			_chrono = -1.0
			ui.dire_banniere("La galette est froide", "Retourne voir Zéphyrine", "sceau_or")
			_maj()
	var q := _proche_pnj() if _libre() else null
	var ap := ch2.appel() if _libre() else ""
	var lo := _loisir() if _libre() else null
	var assis := joueur.etat == "pose" and not occupe and not joueur.bloque
	if lo and q and not lo.devant():
		lo = null
	ui.invite2 = ""
	if _libre():
		for l in loisirs:
			if ui.invite2 == "":
				ui.invite2 = l.tendre()
	ui.invite = (
		installe.invite_place()
		if assis
		else lo.invite() if lo else
		"Parler"
		if q
		else (
			ap
			if ap != ""
			else (
				"Entrer dans le temple"
				if _libre() and _a_la_porte()
				else (
					"Entrer dans les Orgues"
					if _libre() and ch2.a_la_porte()
					else (
						("Rentrer au village" if veillee.finie else "Sortir")
						if _libre() and _a_la_sortie()
						else (_invite_libre() if _libre() else "")
					)
				)
			)
		)
	)
	ui.cible_ecran = (
		cam.unproject_position(joueur.anneau.global_position)
		if joueur.anneau and not joueur.bloque and joueur.etat in ["libre", "attaque"]
		else Vector2.INF
	)
	if not temple.actif and not occupe and not (chez.dedans and monde.est_nuit()):
		Sons.musique(
			(
				"musique_danse"
				if _danse or journee.concert()
				else (
					"musique_course"
					if courses.lancee
					else (
						"musique_nuit"
						if monde.est_nuit()
						else ("musique_automne" if joueur.global_position.z > 80.0 else "musique")
					)
				)
			)
		)
	var pr := joueur.proie
	var cb := _conseil_boss() if temple.actif else ch2.conseil_chasse()
	ui.cible_touche = "clic droit"
	if cb != "" and cb != ui.astuce:
		ui.dire_astuce(cb)
	if cb == "" and _conseil != "" and ui.astuce == _conseil:
		ui.dire_astuce("")
	_conseil = cb
	if not pr and temple == orgues and temple.actif and cb.begins_with("F|") and (orgues.boss as Insomnie).nuage():
		pr = orgues.boss
	if pr and not cam.is_position_behind(pr.global_position):
		ui.cible_touche = "F"
		ui.cible_ecran = cam.unproject_position(pr.global_position + Vector3(0, float(pr.get_meta("milieu", 1.0)), 0))
	_auto -= d
	if _auto < 0.0 and _libre():
		_auto = 20.0
		sauver()
	_astuces(d)


func _ramasse_timbres(d: float, p: Vector3) -> void:
	for m: Node3D in get_tree().get_nodes_in_group("timbres"):
		var v := p - m.global_position
		var l := v.length()
		if l > 60.0 or not m.is_visible_in_tree():
			continue
		m.rotation.y = _t * 2.0 + m.position.x
		if m.has_meta("garde"):
			continue
		if l < 2.0:
			m.global_position += v / maxf(l, 0.01) * minf(l, d * (9.0 - l * 3.0))
		if l < 0.75:
			timbres_pris.append(m.get_meta("i"))
			m.remove_from_group("timbres")
			ui.gagner_timbre(timbres_pris.size() - voles)
			Sons.jouer("timbre", -6, 1.0 + 0.012 * (timbres_pris.size() % 40), 0.0)
			Effets.gerbe(m.global_position, 12, Color("ffd86a"), 0.9, 3.0, Vector3.UP, 180, 1.0, 0.6, "petale")
			Effets.anneau(m.global_position, 0.9, Color("ffd86a"), 0.3, false)
			m.queue_free()
			_offrir()


func _monde_vivant(d: float, p: Vector3) -> void:
	for o in objets.duplicate():
		if not is_instance_valid(o.n):
			continue
		if o.tourne:
			o.n.rotation = Vector3(0, _t * 1.4, sin(_t * 2.0) * 0.12)
			o.n.position.y = o.y + 0.08 * sin(_t * 2.2)
		if p.distance_to(o.n.global_position) < 1.35:
			faits[o.id] = 1
			_eclat(o.n)
			_retirer(o)
			o.f.call()
			_maj()
			sauver()
	for c in _cerceaux.duplicate():
		c.rotation.z = _t * 0.6
		if p.distance_to(c.global_position) < 1.9:
			faits["cerceau%d" % c.get_meta("i")] = 1
			_cerceaux.erase(c)
			Effets.anneau(c.global_position, 3.6, Color("8fe3ff"), 0.6, false)
			Sons.jouer("cristal", -3, 1.0 + 0.12 * (4 - _cerceaux.size()), 0.0)
			c.queue_free()
			_maj()
			if _cerceaux.is_empty():
				_finir_cerceaux()
	for g in groupes:
		var G: Dictionary = groupes[g]
		G.vivants = G.vivants.filter(func(e): return is_instance_valid(e) and not e.mort)
		if not G.vivants.is_empty():
			continue
		if not G.pret:
			_peupler(g)
			continue
		G.t += d
		var a: Array = G.l[0]
		if G.t > 200.0 and Vector3(a[0], a[1], a[2]).distance_to(p) > 55.0:
			_peupler(g)
	joueur.ennemis = joueur.ennemis.filter(func(e): return is_instance_valid(e) and not e.mort)


func _finir_cerceaux() -> void:
	while not joueur.is_on_floor():
		await get_tree().process_frame
	ui.dire_banniere("Quatre cerceaux !", "Zéphyrine a une idée derrière la tête", "sceau_or")
	joueur.soigner()
	avancer()


func _astuces(d: float) -> void:
	_trajet += d * Vector2(joueur.velocity.x, joueur.velocity.z).length()
	if ui.astuce.begins_with("Z Q S D") and _trajet > 14.0:
		ui.dire_astuce("")
	# les premières fois : une pente sous ses pieds, et la cape fait luge
	if joueur.peut_glisser and int(faits.get("glisses", 0)) < 2 and ui.astuce == "" and _libre() and courses.en == "":
		var v := joueur.velocity
		_pente_t = (
			_pente_t + d
			if joueur.get_floor_normal().y < 0.95 and v.y < -0.8 and Vector2(v.x, v.z).length() > 3.0
			else minf(_pente_t, 0.0)
		)
		if _pente_t > 0.35:
			_pente_t = -45.0
			ui.dire_astuce("C|t'asseoir sur ta cape et dévaler la pente")
	elif _pente_t < 0.0:
		_pente_t = minf(_pente_t + d, 0.0)
	if meteo.rafale > 0.8 and joueur.peut_planer and ui.astuce == "" and not faits.has("vu_vent") and _libre():
		faits["vu_vent"] = 1
		ui.dire_astuce("Espace|garder en l'air : le grand vent te porte vers l'est")
	if joueur.plane and ui.astuce.contains("planer"):
		ui.dire_astuce("")
	if joueur.etat == "tracte" and ui.astuce.contains("anneau"):
		ui.dire_astuce("")
	if ui.astuce != "" and _conseil == "" and ui._ast_t > (30.0 if temple.actif else 16.0):
		ui.dire_astuce("")
	if not faits.has("vu_coup") and mission == 1 and etape == 1:
		for e in joueur.ennemis:
			if is_instance_valid(e) and e.global_position.distance_to(joueur.global_position) < 8.0:
				ui.dire_astuce("Clic gauche|frapper, trois fois de suite|Maj|esquiver")
				faits["vu_coup"] = 1
				break
	if mission == 7 and etape == 1 and ui.astuce == "":
		for k in 3:
			if not faits.has("moulinet%d" % k) and ch2.pt("Moulinet", k).distance_to(joueur.global_position) < 11.0:
				ui.dire_astuce("F|bourrasque : souffle devant le moulinet")
	if not faits.has("vu_ronfleur"):
		for e in joueur.ennemis:
			if (
				is_instance_valid(e)
				and e is Ennemi
				and e.type == "ronfleur"
				and e.global_position.distance_to(joueur.global_position) < 8.0
			):
				ui.dire_astuce("F|en l'air : écraser les Ronfleurs, ou frapper dans leur dos")
				faits["vu_ronfleur"] = 1
				break
