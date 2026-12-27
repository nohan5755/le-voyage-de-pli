// Le Voyage de Pli : tout ce qui se lit et se montre, hors de la page elle-même. C'est ici qu'on change un texte ou un extrait.
// Les autres langues (en.html, contenu-en.js…) se fabriquent : textes dans atelier/textes/langues/site.txt, puis atelier/scripts/site_langues.py.
// Les médias portent le nom écrit en premier : images/g-vol.webp, videos/g-vol.mp4… Ils sortent d'atelier/scripts/site.py.

// La galerie de l'accueil, dans l'ordre. ou : l'endroit où Pli se tient dans l'image, en largeur ; il sert aux écrans en hauteur.
const EXTRAITS = [
  { nom: "vol", texte: "Vole au-dessus des toits", ou: "82%" },
  { nom: "anneaux", texte: "Fonce d'anneau en anneau", ou: "64%" },
  { nom: "bataille", texte: "Renvoie les cauchemars au lit", ou: "72%" },
  { nom: "balade", texte: "Cours dans l'automne de Flanelle", ou: "56%" },
  { nom: "glisse", texte: "Dévale les collines sur ta cape", ou: "84%" },
  { nom: "boss", texte: "Tiens tête au Grand Cauchemar", ou: "62%" },
  { nom: "ballon", texte: "Prends un peu de hauteur", ou: "68%" },
];

// La carte. x et y : la pointe du repère, en pour cent de l'image. Le premier lieu est celui qu'on voit en arrivant.
const LIEUX = [
  { nom: "maison", titre: "Chez toi", texte: "Ta maison, à deux pas de la poste. Tes souvenirs s'y rangent tout seuls, et ton lit est une enveloppe.", x: 50.8, y: 32.9 },
  { nom: "village", titre: "Le village", texte: "Une poste, une mairie dans un coquillage, et toujours quelqu'un qui attend une lettre.", x: 44.7, y: 40.6 },
  { nom: "moulin", titre: "Le moulin", texte: "Zéphyrine attend ses ailes. En échange, elle t'apprend à planer.", x: 23.7, y: 28.8 },
  { nom: "porte", titre: "Sous la colline", texte: "Il y a une porte. Lichen jure que non.", x: 48.7, y: 21.9 },
  { nom: "phare", titre: "Le Phare", texte: "C'est lui qui chantait la berceuse. Quelqu'un l'a éteint.", x: 79.5, y: 6 },
  { nom: "lagon", titre: "Le lagon", texte: "On y pêche, on y dort debout, et la plage respire.", x: 75, y: 42.5 },
  { nom: "pont", titre: "Le pont", texte: "Il a des coussinets. Regarde mieux.", x: 46.9, y: 56.1 },
  { nom: "bourg", titre: "Nuit-Blanche", texte: "Un bourg de citrouilles où plus personne ne ferme l'œil.", x: 46.9, y: 71.6 },
  { nom: "orgues", titre: "Les Grandes Orgues", texte: "Une montagne qui joue de la musique. Il lui manque une note.", x: 47.3, y: 89.7 },
];

// Le clavier. Chaque geste a sa touche, son extrait, et les vraies touches qui le lancent (w et a : les claviers QWERTY).
const GESTES = {
  espace: { touche: "Espace", titre: "Plane", texte: "Garde la touche en l'air : la cape s'ouvre, et le vent te porte.", extrait: "plane", vraies: " " },
  marche: { touche: "Z Q S D", titre: "Cours", texte: "Ou les flèches, si tu préfères. Pli dérape dans les virages.", extrait: "course", vraies: "zqsdwa" },
  gentil: { touche: "E", titre: "Caresse", texte: "Ou parle, entre, pêche, assieds-toi. E sert à tout ce qui est gentil.", extrait: "mouton", vraies: "e" },
  calin: { touche: "X", titre: "Fais un câlin", texte: "Chaque habitant le reçoit à sa façon. Bernique trouve ça administratif.", extrait: "calin", vraies: "x" },
  glisse: { touche: "C", titre: "Glisse", texte: "La cape devient une luge. Les collines sont faites pour ça.", extrait: "glisse", vraies: "c" },
  rebond: { touche: "F", titre: "Rebondis", texte: "Saute à côté d'un tambour, appuie : il te renvoie plus haut.", extrait: "rebondis", vraies: "f" },
  clic: { touche: "Clic", titre: "Envoie-les au lit", texte: "Trois coups de cape, et les cauchemars éclatent en plumes.", extrait: "cauchemars", vraies: "" },
  droit: { touche: "Clic droit", titre: "Accroche-toi", texte: "Vise un anneau doré : la cape devient grappin.", extrait: "accroche", vraies: "" },
};
// Le clavier dessiné, rang par rang. « Z>marche » : cette touche lance ce geste. Les autres sont là pour le décor.
const RANGS = [
  "esc 1 2 3 4 5 6 7 8 9 0 ⌫",
  "tab A Z>marche E>gentil R T Y U I O P ↩",
  "maj Q>marche S>marche D>marche F>rebond G H J K L M ù",
  "⇧ W X>calin C>glisse V B N , ; : = ⇧",
  "fn ctrl ⌥ ⌘ Espace>espace ⌘ ⌥ ◂ ▾ ▸",
];

// L'avis des joueurs. question : le titre du champ ; oubli : ce qu'on répond s'il est vide.
const OBJETS = {
  avis: { question: "Ce que tu en as pensé", oubli: "Dis-nous un mot de ta partie." },
  idee: { question: "Ton idée", oubli: "Raconte ton idée." },
  bug: { question: "Ce qui s'est passé", oubli: "Raconte ce qui s'est passé." },
};
const NOTES = ["Pas du tout", "Un peu", "Bien", "Beaucoup", "Énormément"];

// Les petites phrases de script.js
const MOTS = {
  lancer: "Lancer la galerie",
  pause: "Mettre la galerie en pause",
  sur: "sur",
  ailleurs: "Pli se joue sur un Mac : ouvre cette page sur le tien pour le télécharger. Voici ce qui t'y attend.",
  quandMeme: "Télécharger quand même",
  part: "Ça part…",
  recu: "Bien reçu ! Merci, le courrier passe toujours.",
  rate: "Ton avis n'est pas parti. Il est gardé ici : réessaie dans un moment.",
};
