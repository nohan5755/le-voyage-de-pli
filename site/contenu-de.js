// Fichier fabriqué par atelier/scripts/site_langues.py : ne pas le corriger à la main

const EXTRAITS = [
  { nom: "vol", texte: "Flieg über die Dächer", ou: "82%" },
  { nom: "anneaux", texte: "Saus von Ring zu Ring", ou: "64%" },
  { nom: "bataille", texte: "Schick Albträume ins Bett", ou: "72%" },
  { nom: "balade", texte: "Lauf durch Flanelles Herbst", ou: "56%" },
  { nom: "glisse", texte: "Rutsch auf dem Umhang die Hügel hinab", ou: "84%" },
  { nom: "boss", texte: "Biete dem Großen Albtraum die Stirn", ou: "62%" },
  { nom: "ballon", texte: "Schau dir alles von oben an", ou: "68%" },
];

const LIEUX = [
  { nom: "maison", titre: "Dein Zuhause", texte: "Dein Haus, zwei Schritte von der Post. Deine Andenken räumen sich selbst ein, und dein Bett ist ein Briefumschlag.", x: 50.8, y: 32.9 },
  { nom: "village", titre: "Das Dorf", texte: "Eine Post, ein Rathaus in einer Muschel, und immer jemand, der auf einen Brief wartet.", x: 44.7, y: 40.6 },
  { nom: "moulin", titre: "Die Mühle", texte: "Zéphyrine wartet auf ihre Flügel. Zum Dank bringt sie dir das Gleiten bei.", x: 23.7, y: 28.8 },
  { nom: "porte", titre: "Unterm Hügel", texte: "Da ist eine Tür. Lichen schwört, da sei keine.", x: 48.7, y: 21.9 },
  { nom: "phare", titre: "Der Leuchtturm", texte: "Er sang das Schlaflied. Jemand hat ihn gelöscht.", x: 79.5, y: 6 },
  { nom: "lagon", titre: "Die Lagune", texte: "Hier wird geangelt und im Stehen geschlafen, und der Strand atmet.", x: 75, y: 42.5 },
  { nom: "pont", titre: "Die Brücke", texte: "Sie hat Pfotenballen. Schau genau hin.", x: 46.9, y: 56.1 },
  { nom: "bourg", titre: "Schlaflosingen", texte: "Ein Kürbisdorf, in dem niemand mehr ein Auge zumacht.", x: 46.9, y: 71.6 },
  { nom: "orgues", titre: "Die Große Orgel", texte: "Ein Berg, der Musik macht. Ihm fehlt ein Ton.", x: 47.3, y: 89.7 },
];

const GESTES = {
  espace: { touche: "Leertaste", titre: "Gleite", texte: "Halte sie in der Luft: Der Umhang geht auf, und der Wind trägt dich.", extrait: "plane", vraies: " " },
  marche: { touche: "W A S D", titre: "Lauf", texte: "Oder die Pfeiltasten, wenn du magst. In den Kurven schlittert Pli.", extrait: "course", vraies: "wasd" },
  gentil: { touche: "E", titre: "Streichle", texte: "Oder rede, tritt ein, angle, setz dich. E ist für alles, was nett ist.", extrait: "mouton", vraies: "e" },
  calin: { touche: "X", titre: "Umarme", texte: "Jeder nimmt das auf seine Art. Bernique fragt, ob das amtlich ist.", extrait: "calin", vraies: "x" },
  glisse: { touche: "C", titre: "Rutsch", texte: "Der Umhang wird zum Schlitten. Dafür sind Hügel da.", extrait: "glisse", vraies: "c" },
  rebond: { touche: "F", titre: "Prall ab", texte: "Spring neben eine Trommel und drück: Sie wirft dich noch höher.", extrait: "rebondis", vraies: "f" },
  clic: { touche: "Klick", titre: "Ab ins Bett", texte: "Dreimal mit dem Umhang, und die Albträume platzen zu Federn.", extrait: "cauchemars", vraies: "" },
  droit: { touche: "Rechtsklick", titre: "Hak dich ein", texte: "Ziel auf einen goldenen Ring: Der Umhang wird zum Enterhaken.", extrait: "accroche", vraies: "" },
};
const RANGS = [
  "esc 1 2 3 4 5 6 7 8 9 0 ⌫",
  "tab Q W>marche E>gentil R T Z U I O P ↩",
  "fest A>marche S>marche D>marche F>rebond G H J K L Ö Ä",
  "⇧ Y X>calin C>glisse V B N M , . - ⇧",
  "fn ctrl ⌥ ⌘ Leertaste>espace ⌘ ⌥ ◂ ▾ ▸",
];

const OBJETS = {
  avis: { question: "Wie fandest du es?", oubli: "Erzähl uns kurz von deinem Spiel." },
  idee: { question: "Deine Idee", oubli: "Erzähl uns deine Idee." },
  bug: { question: "Was ist passiert?", oubli: "Erzähl uns, was passiert ist." },
};
const NOTES = ["Gar nicht", "Ein bisschen", "Gut", "Sehr", "Riesig"];

const MOTS = {
  lancer: "Galerie abspielen",
  pause: "Galerie anhalten",
  sur: "von",
  ailleurs: "Pli läuft auf dem Mac: Öffne diese Seite dort, um es zu laden. Das erwartet dich.",
  quandMeme: "Trotzdem laden",
  part: "Wird verschickt…",
  recu: "Angekommen! Danke, die Post kommt immer an.",
  rate: "Deine Nachricht ging nicht raus. Sie bleibt hier gespeichert: Versuch es gleich noch mal.",
};
