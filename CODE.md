# Le code du Voyage de Pli

Tout est écrit en français, dans `jeu/scripts`. Chaque fichier commence par une phrase qui dit à quoi il sert.

## Comment tout s'assemble

`aventure.gd` est le chef d'orchestre. Au lancement, il crée le monde, Pli, la caméra, l'interface et les habitants, puis il fait avancer l'histoire.

L'histoire tient en deux nombres : `mission` et `etape`. Le reste en découle :

- `_appliquer()` met le monde dans l'état voulu par ces deux nombres (qui est là, quel pouvoir est acquis) ;
- `_but()` donne l'objectif affiché et les repères à l'écran ;
- à partir de la mission 6, `aventure.gd` passe la main à `chapitre2.gd`.

## Qui fait quoi

| Sujet | Fichiers |
|---|---|
| Histoire, livraisons, sauvegarde | `aventure.gd`, `chapitre2.gd` |
| Missions secondaires (carte, « ? », repères) | `quetes.gd` : une seule liste pour tout |
| Courses, tournée du jour, nuits | `courses.gd`, `tournees.gd` |
| Correspondances (lettres entre habitants, et ce qu'elles changent) | `courrier.gd` |
| Journée des habitants : occupations, promenades, rencontres, portes où toquer | `journee.gd` |
| Petites choses à faire : la base commune (touche E, touche X, carte) | `loisir.gd` |
| La maison de Pli : la pièce, les souvenirs, dormir | `chez_pli.gd` |
| Le courrier du jour, écrit à Pli | `petits_mots.gd` |
| Bancs, câlins, pêche, cache-cache, montgolfière | `bancs.gd`, `calins.gd`, `peche.gd`, `cachette.gd`, `ballon.gd` |
| Le mouton adopté | `compagnon.gd` (sa conduite), `mouton.gd` (son corps, son visage, sa laine, ses figures en vol), `cape_mouton.gd` |
| Météo | `meteo.gd` |
| Pli : mouvements et pouvoirs | `joueur.gd` |
| Pli : corps, cape, visage, gestes | `pli.gd`, `cape.gd`, `visage.gd`, `ressorts.gd`, `gestes_pli.gd`, `acteur.gd`, `caresse.gd` |
| Caméra | `camera.gd` |
| Ennemis | `ennemi.gd` (base commune), `cracheur.gd`, `fouisseur.gd`, `chipeur.gd`, `hibou.gd`, `tir.gd` |
| Boss | `boss.gd`, puis `insomnie.gd` qui en hérite |
| Temples | `temple.gd`, puis `orgues.gd` qui en hérite ; `veillee.gd` (les visites après l'histoire), `portail.gd` (le tourbillon des portes) |
| Les îles | `terrain.gd` (base commune, eau, sol), `monde.gd` (Édredon, ciel, jour et nuit), `flanelle.gd` |
| La tête des deux îles : cou, yeux, regard, oreilles | `tete_ile.gd`, avec `tete_ile.gdshader` et `cou.gdshaderinc` |
| Vie des îles | `vie.gd` (papillons, lucioles, fumées, mouettes, canards, feu, traits de vent), `colonne.gd` (colonnes d'air), `ecume.gd` (pied de la cascade) |
| Habitants et moutons | `pnj.gd`, `mouton.gd` |
| Dialogues et bulles | `dialogue.gd`, `bulles.gd`, `repliques.gd` (fabriqué, ne pas modifier) |
| Cinématiques | `cinema.gd` (outils et chapitre 1), `cinema2.gd` (chapitre 2), `cinema3.gd` (la fête, les correspondances), `generique.gd` (les noms du générique) |
| Écran titre | `enseigne.gd` (le titre et le numéro du renard), `renard_plie.gd` (le renard en papier, ses poses), `ruban.gd` (le menu plié), `pan.gd` (un bouton seul) |
| Couleurs, tailles et formes de toute l'interface | `theme_pli.gd` ; les règles sont dans `DESIGN_SYSTEM.md`, à lire avant de toucher à un écran |
| Police et bandes de papier | `papier.gd` : toute l'écriture du jeu passe par lui |
| Carnet, carte, affichage en jeu | `interface.gd`, `garde_robe.gd` |
| Sons, effets, couleurs, petites briques | `sons.gd`, `effets.gd`, `palette.gd`, `fabrique.gd` |
| Commandes et réglages | `jeu.gd` |
| Langues : traduire un texte au moment de l'afficher | `langue.gd`, `jeu/langues/*.json` (fabriqués) ; les drapeaux du menu dans `drapeaux.gd` |
| Mode performance | `allure.gd` |
| Tests | `essai.gd` ; `film.gd` (les plans de la bande-annonce) |
| Vues de contrôle | `studio.gd`, `vues.gd`, `galerie.gd`, `icones.gd` |

## Changer quelque chose

| Je veux… | Où |
|---|---|
| Changer une réplique | `atelier/textes/dialogues.txt`, puis `atelier/venv/bin/python atelier/scripts/voix.py jeu` ; puis la même ligne dans `atelier/textes/langues/dialogues_en.txt`, `_es`, `_de`, et `atelier/venv/bin/python atelier/scripts/langues.py` |
| Changer ou ajouter un texte affiché | le français dans le code, sa ligne dans `atelier/textes/langues/textes.txt`, puis `langues.py`, qui dit ce qui manque |
| Changer un panneau du village traduit | `atelier/blender/panneaux.py`, puis `atelier/usiner.sh panneaux` |
| Changer un texte du site | `site/index.html` ou `site/contenu.js`, sa ligne dans `atelier/textes/langues/site.txt`, puis `python3 atelier/scripts/site_langues.py` |
| Régler le mode performance | `allure.gd` ; mesurer avec l'essai `allure` |
| Changer la course ou le saut de Pli | les constantes en haut de `joueur.gd` |
| Changer la vie d'un boss | `PV`, `SEUILS` et `COUPS` dans `boss.gd` |
| Changer le nombre de souffles sur la chouette | `COUCHES` dans `insomnie.gd` |
| Changer la vie d'un ennemi | `PV` dans `ennemi.gd` |
| Rendre le voleur plus ou moins rapide | `FUITE` et `FATIGUE` dans `chipeur.gd` |
| Déplacer un cerceau ou un départ | `TRACES` dans `courses.gd`, puis `atelier/scripts/departs.py` pour vérifier la place |
| Changer le temps d'une course obligatoire | `HISTOIRE` dans `courses.gd` ; celui de la course libre est le troisième nombre de `TRACES` |
| Déplacer les anneaux entre les deux îles | `GUE` dans `chapitre2.gd` ; l'essai `gue` les traverse dans les deux sens |
| Tourner plus ou moins la tête d'une île, changer la distance où elle s'occupe de Pli | `LARGE` et `PRES` dans `tete_ile.gd` ; l'essai `tetes` vérifie |
| Changer la peau, la mousse, les touffes d'une tête | `peau_ile.py` et `pousses_ile.py` (le modèle), `tete_ile.gdshader` (le dessin), les teintes dans `flanelle.gd` et `monde.gd` |
| Changer l'écharpe de Flanelle | `LAINE`, `TOURS`, `_bande_ech()` et `_bosse()` dans `flanelle.gd` ; les mailles dans `tricot.gdshader` |
| Changer le tronc des arbres | `_tronc()` dans `terrain.gd` |
| Changer le sommet du Phare | `phare_haut.py`, inclus par `decor2.py` |
| Changer la durée à garder pour passer la fête | `TENIR` dans `cinema.gd` |
| Changer le mot affiché après la fête | `dire_rappel` dans `cinema3.gd` |
| Mettre un anneau ou un tambour dans une course libre | `GESTES` dans `courses.gd` |
| Placer les portes d'une glissade | les trois `luge_…` de `TRACES` dans `courses.gd` ; elles se posent toutes seules sur le sol |
| Rendre la glissade plus ou moins rapide | la ligne `elan +=` de `_glisser()` dans `joueur.gd` |
| Changer la durée ou la fréquence de la pluie | `DUREES` et `REPOS` dans `meteo.gd` |
| Changer les occupations d'un habitant | `GENS` dans `journee.gd` ; ses gestes sont dans `acteur.gd`, ses objets dans `atelier/blender/decor6.py` |
| Changer ce que se disent deux voisins | `RENCONTRES` dans `journee.gd` |
| Ajouter une correspondance | `L`, `lieu()` et `poser()` dans `courrier.gd`, trois blocs `Nom.cle_a`, `_b`, `_c` dans `dialogues.txt`, un timbre dans `garde_robe.gd` |
| Ajouter un petit mot du courrier | `MOTS` dans `petits_mots.gd` : de qui, dès quelle mission, le texte, l'envie, l'événement attendu. L'événement est annoncé par `mots.vu("…", …)` |
| Ajouter un souvenir chez Pli | `SOUVENIRS` et `a()` dans `chez_pli.gd` |
| Changer un meuble ou la maison | `atelier/blender/decor7.py`, puis `atelier/usiner.sh "decor7"` |
| Changer la hauteur des marches devant une porte | `SEUILS` dans `atelier/blender/outils_decor.py`, à mesurer avec l'essai `seuils` ; l'essai `marches` vérifie qu'on y monte à pied |
| Changer la réaction à un câlin | `FACONS` dans `calins.gd` ; les gestes `calin…` sont dans `acteur.gd` |
| Changer le dessin d'un mouton | `atelier/blender/mouton.py`, puis `atelier/usiner.sh "mouton"` ; le mouvement de la laine est dans `laine.gdshaderinc` |
| Changer la distance à laquelle les moutons s'écartent | `_ecarter()` et `_ceder()` dans `mouton.gd` ; l'essai `ecarter` vérifie |
| Changer les figures du mouton en vol | `heros()` et `_pose_vol()` dans `mouton.gd` ; l'essai `heros` les photographie |
| Changer le nombre de caresses avant d'adopter | `CARESSES` dans `compagnon.gd` |
| Ajouter une prise, rendre la pêche plus facile | `PRISES` et `REFLEXE` dans `peche.gd` |
| Changer le temps ou les cachettes de Puce | `TEMPS` et `CACHES` dans `cachette.gd` |
| Changer le trajet ou la durée du ballon | `P` dans `preparer()` et `duree` dans `ballon.gd` |
| Changer un nom ou une phrase du générique | `ROLES` et `_farandole()` dans `cinema3.gd` |
| Changer le moment où une course s'ouvre | `OUVRE` dans `tournees.gd` |
| Changer les vagues ou les temps d'une veillée | `SALLES` et `TEMPS` dans `veillee.gd` |
| Écrire autre chose sur un panneau | les appels à `panneau()` dans `atelier/blender/decor.py` : 0 à 4 pour Édredon, 5 à 9 pour Flanelle |
| Ajouter une mission secondaire | `quetes.gd` |
| Changer la force des tremblements | la ligne `_secousse * 0.081` de `camera.gd` |
| Changer la durée du jour | `DUREE` dans `monde.gd` |
| Changer une couleur ou une taille de l'interface | `theme_pli.gd`, et la même valeur dans `DESIGN_SYSTEM.md` et `atelier/scripts/papier.py` |
| Changer le dessin d'un timbre | `S` dans `atelier/scripts/timbres.py`, puis `atelier/icones.sh` |
| Ajouter un réglage | une variable dans `jeu.gd`, une ligne dans `_reglages()` d'`interface.gd` |
| Déplacer un arbre, une maison, un banc | `atelier/blender/plan.py` (Édredon) ou `plan2.py` (Flanelle) |
| Tracer ou corriger un chemin | les points dans `atelier/blender/chemins.py`, puis `tracer.py` (il suit le relief), puis `atelier/usiner.sh "plan ile sols"` |
| Changer l'aspect du sol | `sol.gdshader` ; ce qui est chemin, pavé, sable ou rive vient de `sols.py` |
| Placer une colonne d'air | Édredon : `COURANTS` dans `monde.gd` ; Flanelle : `EV` dans `plan2.py`, et `VENTS` dans `flanelle.gd` dit lesquelles soufflent toujours et lesquelles attendent une course ; leur aspect est dans `colonne.gd` |
| Changer la fumée des cheminées | `fumee.gdshader` ; l'endroit d'où elle sort est dans `CHEMINEES` de `vie.gd` |
| Changer la forme des lettres | `atelier/blender/ossature.py` : la même ossature sert au titre et à la police ; puis `atelier/enseigne.sh` |
| Changer l'icône de l'application | `atelier/scripts/icone.py`, puis `atelier/enseigne.sh` |
| Changer le titre ou le menu | `atelier/blender/lettres.py` (les pliages) et `atelier/scripts/enseigne.py` (la composition), puis `atelier/enseigne.sh` |
| Changer le numéro du renard | `_numero()` dans `enseigne.gd` ; ses poses sont dans `POSES` de `renard_plie.gd` |
| Changer un modèle | `atelier/blender` : `persos*.py`, `decor*.py`, `temple*.py`, `ile*.py` ; Pli est dans `renard_corps.py` |

## L'atelier

Les fichiers `outils_*.py` contiennent ce que plusieurs générateurs partagent.

| Commande | Effet |
|---|---|
| `atelier/compile.sh` | vérifie que tout le code est valable |
| `atelier/ranger.sh` | remet le code au propre sans en changer un mot |
| `PARTIES="m1 boss" atelier/essai.sh` | joue ces parties toutes seules et vérifie chaque étape ; images dans `captures` |
| `ARGS="langue=de leger=1" PARTIES="m1" atelier/essai.sh` | la même chose en allemand et en mode performance ; « PAS TRADUIT » signale un texte oublié |
| `PARTIES=allure TAILLE=2560x1600 ARGS="lieu=village,foret" atelier/essai.sh` | mesure ce que chaque levier du mode performance fait gagner, avec une image avant et une après |
| `atelier/cine.sh col reveil` | photographie des cinématiques |
| `atelier/vues.sh "x/y/z/cap/tangage"` | photographie un endroit ; `OPT="tete=1 echarpe=1"` : têtes tournées vers le large, écharpe posée |
| `atelier/usiner.sh "plan ile sols"` | refait ces modèles, tous ensemble, et les importe |
| `atelier/film.sh "village course"`, puis `atelier/scripts/bande_annonce.py` | tourne des plans avec le jeu, image et son, puis les monte |
| `atelier/scripts/site.py <plans> <photos> <pli> <film ou -> site [parties]` | refait les images, vidéos et sons du site ; `galerie` ou `images` seuls si l'on veut |
| `atelier/venv/bin/python atelier/scripts/promenades.py jeu` | refait le réseau où marchent les habitants, après un changement de chemin |
| `atelier/enseigne.sh` | refait la police, le titre, les bandes du menu et l'icône |
| `OPT="titre=1.0,2.5" TAILLE=1280x900 atelier/galerie.sh x` | photographie le titre à ces secondes |
| `PARTIES=releve atelier/essai.sh`, puis `atelier/venv/bin/python atelier/scripts/acces.py` | vérifie que tous les timbres des îles peuvent être atteints |

Le tracé des chemins se recalcule à part (une minute), depuis ce dossier ; le second fichier garde le relief en mémoire :

```
../Blender.app/Contents/MacOS/Blender --background --python atelier/blender/tracer.py -- "$PWD/atelier/blender" captures/relief.npz
```

## Le site

Le dossier `site`, sans outil à installer. Mise en ligne : `MISE-EN-LIGNE.md`. Les médias sortent de `site.py`, jamais retouchés à la main.

| Fichier | Contient |
|---|---|
| `contenu.js` | les textes de la galerie, de la carte, du clavier et des avis : **c'est là qu'on modifie d'abord** |
| `index.html` | la page, ses titres et ses autres textes |
| `style.css` | les styles, en quinze parties numérotées ; chacune porte ses écrans étroits |
| `script.js` | ce qui bouge et répond, un bloc par partie de la page |
| `_worker.js` | le guichet : donne le jeu, reçoit et montre les avis |

| Pour | Où |
|---|---|
| Voir le site comme en ligne | `node atelier/site_local.mjs` |
| Adresse du jeu, clé des avis, base | réglages de l'hébergeur : `JEU`, `CLE`, `BOITE` |
| Ajouter un extrait à la galerie | un plan dans `film.gd`, une ligne dans `GALERIE` de `site.py`, une dans `EXTRAITS` de `contenu.js` |
| Changer un lieu de la carte, un geste du clavier | `LIEUX`, `GESTES` et `RANGS` dans `contenu.js` |
| Changer un titre | `index.html` ; les facettes de ses lettres suivent toutes seules (classe `plis`) |
| Changer les nuages entre le jour et la nuit | partie 7 de `style.css` : `--teinte`, `--soir` |
| Changer le trajet du bouton Télécharger | le bloc « Le bouton Télécharger » de `script.js` |
| Changer les rouleaux de timbres | `timbres()` dans `site.py` ; capes, tenues et danses : `icones.tscn -- que=c`, `t`, `e` |
| Refaire les photos | `essai=film_photos` (`etape=3` : Phare éteint ; `seules=clavier+ciel`), `essai=film_maison photos=<dossier>` |

Ce qui a quitté le site est gardé dans `direction-artistique/reserve-site` : la bande-annonce, les portraits des habitants et leurs voix, la vie de facteur.

Tourner sur une copie du jeu : `JEU=<copie> SORTIE=<dossier> IPS=30 atelier/film.sh "vol anneaux-moulin"`.

## À savoir

- Une pièce du décor porte dans ses sommets plus que sa couleur : l'alpha dit la matière (`MAT` dans `outils_decor.py`), le second jeu d'UV la lueur des fenêtres et l'ombre de contact ; `decor.gdshader` en tire le fil du bois, l'enduit, la pierre, l'intérieur des fenêtres.
- « Nom_dur » est la forme allégée que touchent les personnages, « Nom_feu0 » l'endroit d'une lanterne, allumée le soir par `terrain.gd`.
- La cape calculée n'a que 90 points ; `cape.gdshader` tend dessus une peau bien plus fine.
- `config/custom_user_dir_name`, dans `project.godot`, désigne le dossier des sauvegardes : le changer ferait perdre les parties.
- Les matières d'`Effets._mat` sont partagées : pour en modifier une, la dupliquer d'abord.
- Plan Blender (x, y vers le nord, z en haut) → jeu (x, z, −y). Flanelle est posée à (0, 0, 160).
