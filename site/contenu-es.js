// Fichier fabriqué par atelier/scripts/site_langues.py : ne pas le corriger à la main

const EXTRAITS = [
  { nom: "vol", texte: "Vuela sobre los tejados", ou: "82%" },
  { nom: "anneaux", texte: "Corre de aro en aro", ou: "64%" },
  { nom: "bataille", texte: "Manda las pesadillas a la cama", ou: "72%" },
  { nom: "balade", texte: "Corre por el otoño de Flanelle", ou: "56%" },
  { nom: "glisse", texte: "Baja las colinas en tu capa", ou: "84%" },
  { nom: "boss", texte: "Planta cara a la Gran Pesadilla", ou: "62%" },
  { nom: "ballon", texte: "Gana un poco de altura", ou: "68%" },
];

const LIEUX = [
  { nom: "maison", titre: "Tu casa", texte: "A dos pasos de Correos. Tus recuerdos se ordenan solos, y tu cama es un sobre.", x: 50.8, y: 32.9 },
  { nom: "village", titre: "El pueblo", texte: "Una oficina de Correos, un ayuntamiento en una caracola, y siempre alguien que espera una carta.", x: 44.7, y: 40.6 },
  { nom: "moulin", titre: "El molino", texte: "Zéphyrine espera sus aspas. A cambio, te enseña a planear.", x: 23.7, y: 28.8 },
  { nom: "porte", titre: "Bajo la colina", texte: "Hay una puerta. Lichen jura que no.", x: 48.7, y: 21.9 },
  { nom: "phare", titre: "El Faro", texte: "Él cantaba la nana. Alguien lo apagó.", x: 79.5, y: 6 },
  { nom: "lagon", titre: "La laguna", texte: "Aquí se pesca, se duerme de pie, y la playa respira.", x: 75, y: 42.5 },
  { nom: "pont", titre: "El puente", texte: "Tiene almohadillas. Fíjate bien.", x: 46.9, y: 56.1 },
  { nom: "bourg", titre: "Nochenvela", texte: "Un pueblo de calabazas donde ya nadie pega ojo.", x: 46.9, y: 71.6 },
  { nom: "orgues", titre: "El Gran Órgano", texte: "Una montaña que toca música. Le falta una nota.", x: 47.3, y: 89.7 },
];

const GESTES = {
  espace: { touche: "Espacio", titre: "Planea", texte: "Mantenla en el aire: la capa se abre y el viento te lleva.", extrait: "plane", vraies: " " },
  marche: { touche: "W A S D", titre: "Corre", texte: "O las flechas, si lo prefieres. Pli derrapa en las curvas.", extrait: "course", vraies: "wasd" },
  gentil: { touche: "E", titre: "Acaricia", texte: "O habla, entra, pesca, siéntate. La E sirve para todo lo amable.", extrait: "mouton", vraies: "e" },
  calin: { touche: "X", titre: "Da un abrazo", texte: "Cada vecino lo recibe a su manera. Bernique pregunta si es oficial.", extrait: "calin", vraies: "x" },
  glisse: { touche: "C", titre: "Deslízate", texte: "La capa se vuelve trineo. Las colinas están para eso.", extrait: "glisse", vraies: "c" },
  rebond: { touche: "F", titre: "Rebota", texte: "Salta junto a un tambor y pulsa: te lanza aún más alto.", extrait: "rebondis", vraies: "f" },
  clic: { touche: "Clic", titre: "Mándalas a la cama", texte: "Tres golpes de capa, y las pesadillas estallan en plumas.", extrait: "cauchemars", vraies: "" },
  droit: { touche: "Clic derecho", titre: "Engánchate", texte: "Apunta a una anilla dorada: la capa se vuelve gancho.", extrait: "accroche", vraies: "" },
};
const RANGS = [
  "esc 1 2 3 4 5 6 7 8 9 0 ⌫",
  "tab Q W>marche E>gentil R T Y U I O P ↩",
  "bloq A>marche S>marche D>marche F>rebond G H J K L Ñ Ç",
  "⇧ Z X>calin C>glisse V B N M , . - ⇧",
  "fn ctrl ⌥ ⌘ Espacio>espace ⌘ ⌥ ◂ ▾ ▸",
];

const OBJETS = {
  avis: { question: "Qué te ha parecido", oubli: "Cuéntanos algo de tu partida." },
  idee: { question: "Tu idea", oubli: "Cuéntanos tu idea." },
  bug: { question: "Qué ha pasado", oubli: "Cuéntanos qué ha pasado." },
};
const NOTES = ["Nada", "Un poco", "Bien", "Mucho", "Muchísimo"];

const MOTS = {
  lancer: "Reproducir la galería",
  pause: "Pausar la galería",
  sur: "de",
  ailleurs: "Pli se juega en un Mac: abre esta página en el tuyo para descargarlo. Esto es lo que te espera.",
  quandMeme: "Descargar de todos modos",
  part: "Enviando…",
  recu: "¡Recibido! Gracias, el correo siempre llega.",
  rate: "Tu opinión no se ha enviado. Está guardada aquí: inténtalo dentro de un rato.",
};
