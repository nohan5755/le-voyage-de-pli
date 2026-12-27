// Fichier fabriqué par atelier/scripts/site_langues.py : ne pas le corriger à la main

const EXTRAITS = [
  { nom: "vol", texte: "Fly over the rooftops", ou: "82%" },
  { nom: "anneaux", texte: "Race from ring to ring", ou: "64%" },
  { nom: "bataille", texte: "Send nightmares back to bed", ou: "72%" },
  { nom: "balade", texte: "Run through Flanelle's autumn", ou: "56%" },
  { nom: "glisse", texte: "Slide down hills on your cape", ou: "84%" },
  { nom: "boss", texte: "Stand up to the Great Nightmare", ou: "62%" },
  { nom: "ballon", texte: "Get a little perspective", ou: "68%" },
];

const LIEUX = [
  { nom: "maison", titre: "Your place", texte: "Your house, a stone's throw from the post office. Your keepsakes tidy themselves away, and your bed is an envelope.", x: 50.8, y: 32.9 },
  { nom: "village", titre: "The village", texte: "A post office, a town hall in a seashell, and always someone waiting for a letter.", x: 44.7, y: 40.6 },
  { nom: "moulin", titre: "The windmill", texte: "Zéphyrine is waiting for her sails. In return, she'll teach you to glide.", x: 23.7, y: 28.8 },
  { nom: "porte", titre: "Under the hill", texte: "There's a door. Lichen swears there isn't.", x: 48.7, y: 21.9 },
  { nom: "phare", titre: "The Lighthouse", texte: "It used to sing the lullaby. Somebody put it out.", x: 79.5, y: 6 },
  { nom: "lagon", titre: "The lagoon", texte: "People fish here, doze standing up, and the beach breathes.", x: 75, y: 42.5 },
  { nom: "pont", titre: "The bridge", texte: "It has paw pads. Look closer.", x: 46.9, y: 56.1 },
  { nom: "bourg", titre: "Wideawake", texte: "A pumpkin town where nobody sleeps a wink.", x: 46.9, y: 71.6 },
  { nom: "orgues", titre: "The Great Organ", texte: "A mountain that plays music. It's missing one note.", x: 47.3, y: 89.7 },
];

const GESTES = {
  espace: { touche: "Space", titre: "Glide", texte: "Hold it in mid-air: your cape opens and the wind carries you.", extrait: "plane", vraies: " " },
  marche: { touche: "W A S D", titre: "Run", texte: "Or the arrow keys, if you prefer. Pli skids round the bends.", extrait: "course", vraies: "wasd" },
  gentil: { touche: "E", titre: "Stroke", texte: "Or talk, go in, fish, sit down. E is for everything kind.", extrait: "mouton", vraies: "e" },
  calin: { touche: "X", titre: "Give a hug", texte: "Every villager takes it their own way. Bernique wonders if it's official.", extrait: "calin", vraies: "x" },
  glisse: { touche: "C", titre: "Slide", texte: "Your cape becomes a sledge. That's what hills are for.", extrait: "glisse", vraies: "c" },
  rebond: { touche: "F", titre: "Bounce", texte: "Jump next to a drum and press: it sends you even higher.", extrait: "rebondis", vraies: "f" },
  clic: { touche: "Click", titre: "Send them to bed", texte: "Three swishes of the cape, and nightmares burst into feathers.", extrait: "cauchemars", vraies: "" },
  droit: { touche: "Right-click", titre: "Hook on", texte: "Aim at a golden ring: your cape becomes a grappling hook.", extrait: "accroche", vraies: "" },
};
const RANGS = [
  "esc 1 2 3 4 5 6 7 8 9 0 ⌫",
  "tab Q W>marche E>gentil R T Y U I O P ↩",
  "caps A>marche S>marche D>marche F>rebond G H J K L ; '",
  "⇧ Z X>calin C>glisse V B N M , . / ⇧",
  "fn ctrl ⌥ ⌘ Space>espace ⌘ ⌥ ◂ ▾ ▸",
];

const OBJETS = {
  avis: { question: "What did you think?", oubli: "Tell us a little about your game." },
  idee: { question: "Your idea", oubli: "Tell us your idea." },
  bug: { question: "What happened", oubli: "Tell us what happened." },
};
const NOTES = ["Not at all", "A little", "I liked it", "A lot", "I loved it"];

const MOTS = {
  lancer: "Play the gallery",
  pause: "Pause the gallery",
  sur: "of",
  ailleurs: "Pli plays on a Mac: open this page on yours to download it. Here's what to expect.",
  quandMeme: "Download anyway",
  part: "Sending…",
  recu: "Got it! Thank you, the mail always gets through.",
  rate: "Your message didn't go through. It's saved here: try again in a moment.",
};
