class_name Calins extends Loisir
## Un câlin pour chaque habitant, et chacun le reçoit à sa manière
## avant le câlin, pendant, humeur, ce qu'il souffle, distance entre eux
const FACONS := {
	"Cachet": [["ouvre"], ["calin"], "joie", ["Oh, mon petit Pli.", "Tu sens le papier timbré."], 0.60],
	"Bernique": [["cache"], ["calin_raide"], "peur", ["Hum. Bien. Très bien.", "C'est… administratif ?"], 0.70],
	"Zephyrine": [["ouvre"], ["calin_fort"], "joie", ["Allez, viens là !", "Costaud, le câlin !"], 0.62],
	"Toufik": [["baille"], ["calin", "dort"], "dort", ["Mmh… tiède…", "Bouge plus, je dors."], 0.62],
	"Lichen": [["regarde_ailleurs"], ["calin_raide"], "murmure", ["…Trois secondes.", "On n'en parle à personne."], 0.62],
	"Puce": [["joie_saute"], ["calin_saute"], "joie", ["CÂLIIIN !", "Encore ! Encore !"], 0.52],
	"Oscar": [["curieux"], ["calin"], "joie", ["Quel arbre affectueux !", "Très moelleux, ce tronc."], 0.62],
	"Aurore": [["ouvre"], ["calin"], "joie", ["Merci, petit facteur.", "Ça réchauffe la lampe."], 0.50],
	"Girolle": [["baille"], ["calin"], "joie", ["Attention, ça pique !", "Je pourrais… dormir là."], 0.72],
	"Tricotin": [["compte"], ["calin"], "joie", ["Une maille, deux mailles…", "Bien chaud. Bon point."], 0.66],
	"Ficelle": [["joie_saute"], ["calin_saute"], "joie", ["Câlin EXPRESS !", "Record battu !"], 0.56],
	"Seraphin": [["reverence"], ["calin"], "fier", ["Un accord parfait.", "En do majeur, je vous prie."], 0.62],
	"Marron": [["ecoute"], ["calin"], "joie", ["J'entends ton cœur.", "Tu es mûr à point."], 0.60]
}
var _n := {}


func _qui() -> Pnj:
	var p := av._proche_pnj()
	return p if p and FACONS.has(p.cle) and p.assis <= 0.0 and not av.cachette.en else null


func tendre() -> String:
	return "Câlin" if _qui() else ""


func cajoler() -> void:
	var p := _qui()
	if not p:
		return
	var F: Array = FACONS[p.cle]
	var pli := j.pli
	av._tenir(true)
	av.ui.invite = ""
	p.scene = true
	p.regarde = Vector3.INF
	p.acteur.cesser()
	var u := j.global_position - p.global_position
	u.y = 0.0
	u = u.normalized() if u.length() > 0.1 else Vector3(sin(p._cap), 0, cos(p._cap))
	var cote := u.cross(Vector3.UP)
	if cote.dot(av.cam.global_position - p.global_position) < 0.0:
		cote = -cote
	var mi := p.global_position + u * 0.35 + Vector3(0, minf(p.hauteur() * 0.62, 0.95) + 0.12, 0)
	var oeil := mi + cote * 2.7 + u * 0.7 + Vector3(0, 0.55, 0)
	var r := Fabrique.rayon(j, mi, oeil, 3, [p.corps.get_rid()])
	if r:
		oeil = mi.lerp(r.position, 0.85)
	av.cam.filmer(oeil, mi)
	av.cam.fixe_fov = 48.0
	av.cam.fondu = 2.2
	p.acteur.jouer(F[0])
	Sons.jouer("souffle", -18, 0.8)
	# deux pas l'un vers l'autre : le corps de l'habitant s'efface, la patte de Pli peut l'entourer
	var de := j.global_position
	var a := p.global_position + u * float(F[4])
	a.y = de.y
	var cap0 := j._cap
	var cap1 := cap0 + wrapf(atan2(-u.x, -u.z) - cap0, -PI, PI)
	p.corps.collision_layer = 0
	var t := 0.0
	var serre := false
	var coeurs := 0
	while t < 3.9:
		await get_tree().process_frame
		if not is_inside_tree():
			return
		var d := minf(get_process_delta_time(), 0.05)
		t += d
		var k := smoothstep(0.15, 0.95, t)
		j.velocity = Vector3.ZERO
		j.global_position = Vector3(lerpf(de.x, a.x, k), j.global_position.y, lerpf(de.z, a.z, k))
		j._cap = lerpf(cap0, cap1, smoothstep(0.0, 0.5, t))
		j.forcee = "marche" if t < 0.85 and de.distance_to(a) > 0.35 else ""
		if t > 0.75:
			pli.caresse.actif = t < 3.2
			var h := clampf(p.hauteur() * 0.42, 0.46, 0.72)
			var tape := 0.035 * sin(t * 9.0) * smoothstep(1.6, 1.9, t)
			for i in 2:
				var s := 1.0 if i == 0 else -1.0
				pli.caresse.buts[i] = (
					p.global_position
					+ pli.global_basis.x.normalized() * s * (0.20 if i == 0 else 0.24)
					+ u * (0.10 + (tape if i == 1 else 0.0))
					+ Vector3(0, h + 0.08 * i, 0)
				)
			pli.caresse.penche = 0.30
			pli.caresse.tourne = 0.35
		if t > 0.95 and not serre:
			serre = true
			p.acteur.parle = true
			p.acteur.jouer(F[1], true)
			p.visage.pendant(F[2], 2.4)
			pli.visage.pendant("joie", 2.6)
			j.pousser_ech(Vector3(0.88, 1.14, 0.88) if "calin_fort" in F[1] else Vector3(1.05, 0.95, 1.05))
			Sons.jouer("matelas", -13, 1.4)
			var n: int = _n.get(p.cle, 0)
			_n[p.cle] = n + 1
			av.journee.souffler(p.cle, F[3][n % 2], 2.3)
		if serre and coeurs < 4 and t > 1.2 + 0.42 * coeurs:
			coeurs += 1
			Mouton.coeur(av, mi + Vector3(0, 0.45, 0) + cote * randf_range(-0.1, 0.35), coeurs)
	pli.caresse.actif = false
	pli.caresse.penche = 0.0
	pli.caresse.tourne = 0.0
	j.forcee = ""
	p.acteur.parle = false
	p.rendre()
	# on s'écarte d'un pas, puis il redevient solide
	j.guide = p.global_position + u * 1.15
	av.cam.rendre(2.4)
	await att(0.45)
	j.guide = Vector3.INF
	p.corps.collision_layer = 1
	av._tenir(false)
	j.soigner(1)
	av.journee.noter("calin")
	av.mots.vu("calin", p.cle)
