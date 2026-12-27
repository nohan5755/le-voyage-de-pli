# The Journey of Pli · Le Voyage de Pli, 1.1.0

**A free little adventure for Mac.** You are Pli, fox and postman: two living islands, and nightmares to send back to bed. About one hour of story, two hours to see it all.

- **Play it**: get the game from [Releases](../../releases/latest). Mac with Apple silicon (M1 or newer), macOS 13 or newer.
- **Languages**: English, French, Spanish and German. Click a flag in the main menu.
- **Small Mac?** Settings, then "Performance mode".
- **Website**: https://le-voyage-de-pli.pages.dev/en

The code and its documentation are written in French.

---

*L'Archipel Endormi*

Une aventure gratuite pour Mac : Pli, renard et facteur, deux îles vivantes et des cauchemars à renvoyer au lit. Pour jouer, télécharger le jeu dans [Releases](../../releases/latest) : il faut un Mac M1 ou plus récent, et macOS 13 ou plus récent.

## Langues

Français, anglais, espagnol et allemand. Un clic sur un drapeau, en haut à droite du menu principal, change toute l'histoire, les menus, le titre et les panneaux du village. Au premier lancement, le jeu prend la langue du Mac.

Les touches de déplacement suivent la langue : Z Q S D en français, W A S D dans les autres. Si ton clavier est différent : Réglages, puis « Touches de déplacement ». Cela ne change que les lettres affichées, les touches restent à la même place sous les doigts.

## Commandes

| Action | Touche |
|---|---|
| Bouger | Z Q S D (W A S D sur un clavier QWERTY ou QWERTZ) ou flèches |
| Regarder | Souris, molette pour reculer |
| Sauter | Espace |
| Frapper | Clic gauche, trois fois de suite |
| Esquiver | Maj |
| Écraser | F en l'air |
| Parler, entrer, abréger une phrase | E |
| Câlin à un habitant ; adopter un mouton, le laisser partir, le rappeler | X |
| S'asseoir, pêcher, monter en montgolfière | E ; bouger ou sauter pour se relever |
| Choisir une réponse | Z et S, flèches ou molette, puis E |
| Passer une cinématique | E deux fois |
| Carnet : carte, tournée, timbres | Tab |
| Réglages | Échap |
| Planer (appris en mission 2) | Garder Espace en l'air |
| Glisser sur la cape, se relever (appris en mission 2) | C ; Espace pour sauter |
| S'accrocher (appris en mission 3) | Clic droit vers un anneau doré |
| Bourrasque (apprise en mission 7) | F |
| Bouclier (appris en mission 8) | Clic droit ; juste à temps, le tir repart |
| Bond sur un tambour (appris en mission 9) | Sauter à côté, puis F ; il te renvoie, F vers le suivant |
| Piqué libre | En planant, garder F ; lâcher pour remonter |
| Danser, saluer | 1 à 8 |
| Changer de tenue ou de cape | Tab, puis Garde-robe |

La partie s'enregistre toute seule, à chaque étape, toutes les 20 secondes et à la fermeture. La sauvegarde précédente est gardée en secours.

Si l'image n'est pas fluide, ou sur un petit Mac : Réglages, puis « Mode performance ». Les ombres, l'herbe lointaine et les détails s'allègent ; les couleurs et les animations ne changent pas.

Réglages des dialogues : Échap, puis « Voix des habitants » et « Dialogues qui s'enchaînent ».

## Contenu

- 2 îles reliées par un pont : Édredon et Flanelle, l'île d'automne
- 11 missions, 6 livraisons, 101 timbres rangés en collections, dont 12 à gagner en chassant les cauchemars, 6 aux veillées des temples, 3 sur les glissades et 7 avec les correspondances
- 8 tenues, 10 capes et 8 emotes à débloquer
- 2 temples et leurs boss ; une fois l'histoire passée, chaque visite devient une veillée : trois salles de cauchemars à calmer contre la montre, puis un feu de camp
- 12 cinématiques, et une grande fête des deux îles avec son générique dansé, après la dernière mission
- 7 correspondances après la fête : une lettre, une réponse, et le village change pour de bon
- 3 glissades à dévaler assis sur la cape
- Une vie de tous les jours après la fête : les habitants ont leurs occupations, se croisent, bavardent, rentrent la nuit ; on peut toquer à leur porte
- Un temps qui change : averses d'une minute au plus, arc-en-ciel, brume du matin, grand vent
- La maison de Pli, au village, ouverte dès le premier jour : 16 souvenirs s'y rangent tout seuls, on y dort jusqu'au matin ou jusqu'au soir, on s'y change
- Le courrier du jour : 16 petits mots écrits à Pli, un par jour, dans une boîte aux lettres qui frétille (à partir de la mission 2)
- Un mouton à adopter après trois caresses : on choisit son nom, il suit Pli partout. En vol, il sort sa cape (la même que celle de Pli) et ses lunettes d'aviateur, et fait des figures
- S'asseoir sur les 11 bancs des deux îles, seul ou à deux ; les passants saluent
- Un câlin différent pour chaque habitant
- La pêche au bout de la jetée, et au ponton de Flanelle : 6 prises, pas toutes des poissons (à partir de la mission 4)
- Cache-cache avec Puce, une minute (à partir de la mission 4)
- Un tour de Flanelle en montgolfière, d'où l'on peut sauter (à partir de la mission 8)
- 13 habitants qui parlent chacun leur langue inventée, et les deux îles
- D'une île à l'autre : à pied par le pont, ou d'anneau en anneau, juste à l'est
- 7 courses, qui s'ouvrent au fil de l'histoire et se corsent avec les pouvoirs de Pli (anneaux où s'accrocher, tambours où rebondir), une tournée du jour au kiosque, des événements la nuit

## Le dossier

- `jeu` : le projet Godot
- `atelier` : les scripts qui fabriquent l'île, les personnages, l'interface et les sons
- `site` : le site du jeu
- `licences` : ce qu'on peut faire du code et de l'univers

Pour ouvrir le jeu dans Godot 4.8 : importer `jeu/project.godot`. Les scripts d'atelier attendent Godot et Blender dans le dossier parent, et un environnement Python `atelier/venv` avec `pillow`, `numpy`, `scipy`, `imageio-ffmpeg` et `gdtoolkit`.

Pour modifier le jeu : `CODE.md` explique où se trouve chaque chose.

## Licences

Le code est sous licence MIT (`licences/LICENCE-CODE.txt`). L'univers, c'est-à-dire les personnages, l'histoire, les images, les modèles, les musiques et les voix, est sous licence CC BY-NC-SA 4.0 (`licences/LICENCE-UNIVERS.txt`). Le moteur Godot garde la sienne (`licences/LICENCE-GODOT.txt`).

## Crédits

Un jeu de Nohan. Modèles, animations, textures, sons et musiques : créés pour ce jeu. Police : Pliure, dessinée pour ce jeu ; quelques signes rares viennent de Baloo 2, licence libre OFL (`jeu/polices/Baloo2-OFL.txt`).
