class_name Quetes
## Tout ce qu'on peut faire à côté de l'histoire, au même endroit : la carte, les « ? » au-dessus des habitants et les repères à l'écran lisent cette liste.
## Une quête : titre, quoi (ce qu'il faut faire maintenant), ou (les endroits), icone, qui (l'habitant à qui parler, ou ""), lancee (déjà acceptée)

## les livraisons du premier chapitre. clé : [habitant qui demande, mission où il se décide]
const DEMANDEURS := {
	"chapeau": ["Bernique", 1],
	"coquillages": ["Toufik", 3],
	"berceuse": ["Lichen", 3],
	"colis": ["Cachet", 3],
	"galette": ["Zephyrine", 3],
	"lunettes": ["Oscar", 4]
}


static func liste(av: Aventure) -> Array:
	var l := []
	for k: String in DEMANDEURS:
		if av.livr[k] < 2 and av.mission >= DEMANDEURS[k][1]:
			l.append(_livraison(av, k))
	if av.connait_flanelle():
		l.append_array(_chapitre2(av))
	# les courses déjà ouvertes où il reste un timbre à prendre
	var reste := Tournees.ORDRE.filter(
		func(k): return av.tournees.libre(k) and Tournees.PRIX.courses + Tournees.ORDRE.find(k) not in av.timbres_pris
	)
	if not reste.is_empty():
		var n: int = Tournees.ORDRE.filter(func(k): return av.tournees.libre(k)).size()
		l.append(
			_quete(
				"Les courses libres",
				"Un timbre par course, aux anneaux dorés : %d sur %d" % [n - reste.size(), n],
				reste.map(func(k): return av.courses.depart(k)),
				"i_anneau"
			)
		)
	var pistes := Courses.LUGES.filter(
		func(k): return av.tournees.libre(k) and Tournees.PRIX.glissades + Courses.LUGES.find(k) not in av.timbres_pris
	)
	if not pistes.is_empty():
		l.append(
			_quete(
				"Les glissades",
				"Un timbre par piste, assis sur la cape : touche C",
				pistes.map(func(k): return av.courses.depart(k)),
				"i_anneau"
			)
		)
	l.append_array(av.courrier.quetes())
	for q in av.loisirs:
		l.append_array(q.quetes())
	return l


static func regrouper(l: Array) -> Array:
	## pour la page de la carte : une seule ligne pour plusieurs lettres en route, une seule pour celles à prendre
	var r := []
	var vus := {}
	for q in l:
		if not q.has("groupe"):
			r.append(q)
			continue
		var c := "%s%s" % [q.groupe, q.lancee]
		if not vus.has(c):
			vus[c] = q.duplicate(true)
			vus[c].noms = []
			r.append(vus[c])
		else:
			vus[c].ou.append_array(q.ou)
		vus[c].noms.append(Pnj.NOMS[q.qui].get_slice(",", 0))
	for c in vus:
		var q: Dictionary = vus[c]
		if q.noms.size() > 1:
			q.titre = q.groupe
			q.quoi = ("Va voir " if q.lancee else "Des lettres à prendre : ") + ", ".join(q.noms)
	return r


static func _quete(titre: String, quoi: String, ou: Array, icone: String, qui := "", lancee := false) -> Dictionary:
	return {"titre": titre, "quoi": quoi, "ou": ou, "icone": icone, "qui": qui, "lancee": lancee}


## un habitant à aller voir : son « ? » et le repère tombent toujours au même endroit
static func _voir(av: Aventure, titre: String, quoi: String, qui: String, icone: String, lancee := false) -> Dictionary:
	return _quete(titre, quoi, [av.pnj[qui].global_position], icone, qui, lancee)


static func _livraison(av: Aventure, k: String) -> Dictionary:
	var titre: String = Aventure.LIVR[k][0]
	var icone: String = Aventure.LIVR[k][1]
	var qui: String = DEMANDEURS[k][0]
	if av.livr[k] == 0:
		return _voir(av, titre, "%s a quelque chose à te demander" % Pnj.NOMS[qui].get_slice(",", 0), qui, icone)
	match k:
		"coquillages":
			if av._coq() == 5:
				return _voir(av, titre, "Rapporte-les à Toufik, sur la plage", qui, icone, true)
			var reste := (
				range(5).filter(func(i): return not av.faits.has("coq%d" % i)).map(func(i): return av.pt("Coquillage", i))
			)
			return _quete(titre, "Ramasse-les autour du lagon : %d sur 5" % av._coq(), reste, icone, "", true)
		"lunettes":
			if av.faits.has("a_lunettes"):
				return _voir(av, titre, "Rapporte-les à Oscar, sur son île", qui, icone, true)
			return _quete(titre, "Cherche dans la grotte tiède, au nord-ouest", [av.pt("Lunettes")], icone, "", true)
		"berceuse":
			if av.faits.has("a_berceuse"):
				return _voir(av, titre, "Rapporte la partition à Lichen", qui, icone, true)
			return _quete(titre, "La partition s'est envolée au nord-ouest", [av.pt("Melodie")], icone, "", true)
		"chapeau":
			if av.faits.has("a_chapeau"):
				return _voir(av, titre, "Rends-le au maire", qui, icone, true)
			return _quete(titre, "Il est tombé dans un nid, au nord-ouest", [av.pt("Nid")], icone, "", true)
		"colis":
			return _voir(av, titre, "Porte-le à Puce, sur son île", "Puce", icone, true)
	if av._chrono >= 0.0:
		return _voir(av, titre, "Vite, à la mairie, avant qu'elle refroidisse !", "Bernique", icone, true)
	return _voir(av, titre, "Elle a refroidi : Zéphyrine en a une autre", qui, icone)


static func _chapitre2(av: Aventure) -> Array:
	var l := []
	var T := av.tournees
	var c := T.cours
	if c.is_empty():
		l.append(_quete("La tournée du jour", "Prends un colis au kiosque du village", [T.kiosque()], "i_colis"))
	elif c.src == "kiosque":
		l.append(
			_quete(
				c.nom,
				"À livrer : " + ", ".join(c.qui.map(func(k): return Pnj.NOMS[k].get_slice(",", 0))),
				c.qui.map(func(k): return av.pnj[k].global_position),
				"i_colis",
				"",
				true
			)
		)
	else:
		l.append(_quete(c.nom, "Porte-la à Girolle, sans un seul choc", [av.pnj.Girolle.global_position], "i_colis", "", true))
	if av.mission >= 8 and not av.faits.has("citrouille") and c.is_empty():
		l.append(_voir(av, "La citrouille de Marron", "Marron cherche un porteur délicat", "Marron", "i_colis"))
	var orgues := av.mission >= 12
	var lunes := range(2050, 2056 if orgues else 2053).filter(func(k): return k in av.timbres_pris).size()
	if av.mission > 4 and lunes < (6 if orgues else 3):
		var ou := []
		for k in [2050, 2053] if orgues else [2050]:
			if range(k, k + 3).any(func(x): return x not in av.timbres_pris):
				ou.append(av._porte if k == 2050 else av.ch2.porte())
		l.append(
			_quete(
				"Les veillées",
				"Calmer les temples qui rêvent encore : %d lunes sur %d" % [lunes, 6 if orgues else 3],
				ou,
				"p_grognon"
			)
		)
	for q in T.trouvailles():
		l.append(q)
	return l
