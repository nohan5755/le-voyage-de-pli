// Le Voyage de Pli : ce qui bouge et répond. Les textes et la liste des extraits sont dans contenu.js.
// Rien ne sort d'ici sauf un avis qu'on envoie : ni cookie, ni fichier venu d'ailleurs. Les visites se comptent dans _worker.js.
"use strict";

const $ = (s) => document.querySelector(s);
const $$ = (s) => [...document.querySelectorAll(s)];
const calme = matchMedia("(prefers-reduced-motion: reduce)").matches;  // « Réduire les animations »

/** Crée un élément : creer("button", { type: "button" }, "texte") */
const creer = (nom, reglages = {}, ...dedans) => { const e = Object.assign(document.createElement(nom), reglages); e.append(...dedans); return e; };
/** Rejoue une animation portée par une classe */
const rejouer = (e, classe) => { if (calme) return; e.classList.remove(classe); void e.offsetWidth; e.classList.add(classe); };
/** Prévient quand un élément entre à l'écran, et quand il en sort */
const guetter = (e, dire, reglages) => { const o = new IntersectionObserver((L) => dire(L.at(-1).isIntersecting, o), reglages); o.observe(e); };
/** Montre qu'un bouton est enfoncé, même si l'appui est très bref */
const appuyer = (b) => { b.classList.add("appui"); setTimeout(() => b.classList.remove("appui"), 120); };
const lancer = (media) => media.play().catch(() => {});  // le navigateur a le droit de refuser
const choisir = (boutons, n) => boutons.forEach((b, i) => { b.ariaPressed = i === n; });
const borner = (x) => Math.min(1, Math.max(0, x));
const lisse = (x) => { x = borner(x); return x * x * (3 - 2 * x); };

for (const t of $$(".plis")) t.dataset.t = t.textContent;
addEventListener("pointerdown", (e) => { const b = e.target.closest(".bande, .touche"); if (b && b.ariaDisabled !== "true") appuyer(b); });

// --- La galerie de l'accueil : chaque extrait appelle le suivant, un timbre fait venir le sien
{
  const scene = $("#scene"), planche = $("#planche"), legende = $("#legende"), pause = $("#pause");
  let video = scene.firstElementChild, ici = 0, arret = calme || !!navigator.connection?.saveData, vu = true;

  const tourner = () => { if (arret || !vu || document.hidden) video.pause(); else lancer(video); };
  const arreter = (oui) => { arret = oui; pause.ariaPressed = oui; pause.ariaLabel = oui ? MOTS.lancer : MOTS.pause; tourner(); };
  const preparer = (n) => {  // le suivant se charge d'avance ; rien si la galerie est arrêtée
    const href = `videos/g-${EXTRAITS[n % EXTRAITS.length].nom}.mp4`;
    if (!arret && !$(`link[href="${href}"]`)) document.head.append(creer("link", { rel: "prefetch", href }));
  };
  const montrer = (n) => {
    const { nom, texte, ou } = EXTRAITS[n], avant = video;
    video = creer("video", { muted: true, playsInline: true, tabIndex: -1, src: `videos/g-${nom}.mp4`, poster: `images/g-${nom}.webp`, className: calme ? "" : "entre", onended: suivre });
    video.style.setProperty("--ou", ou);
    scene.append(video);
    avant.onended = null;
    setTimeout(() => { avant.pause(); avant.remove(); }, calme ? 0 : 560);  // il reste dessous le temps d'être couvert
    ici = n;
    choisir(timbres, n);
    legende.textContent = texte;
    rejouer(legende, "vient");
    tourner();
    preparer(n + 1);
  };
  const suivre = () => montrer((ici + 1) % EXTRAITS.length);

  const timbres = EXTRAITS.map(({ nom, texte }, n) => creer("button", {
    type: "button", ariaLabel: texte,
    onclick: () => { if (n === ici) video.currentTime = 0; else montrer(n); arreter(false); },  // ce qu'on choisit se joue
  }, creer("div", { className: "timbre" }, creer("img", { src: `images/v-${nom}.webp`, alt: "", width: 220, height: 220 }))));
  planche.append(...timbres);

  // le premier extrait est déjà dans la page
  choisir(timbres, 0);
  legende.textContent = EXTRAITS[0].texte;
  video.style.setProperty("--ou", EXTRAITS[0].ou);
  video.onended = suivre;
  pause.onclick = () => arreter(!arret);
  document.addEventListener("visibilitychange", tourner);
  guetter(scene, (oui) => { vu = oui; tourner(); });
  arreter(arret);
  addEventListener("load", () => preparer(1));
}

// --- Le bouton Télécharger : il quitte l'accueil, suit dans le coin, et se pose à la fin
{
  const bouton = $("#dl"), plus = bouton.querySelector("em"), depart = $("#place-haut"), arrivee = $("#place-bas");
  let A, B, C, large, fin;       // ses trois places : accueil, fin (mesurées depuis le haut de la page), coin (depuis le haut de l'écran)
  let vol = scrollY > 8 ? 1 : 0; // 0 : à l'accueil ; 1 : dans le coin
  let image = 0, avant = 0;

  const place = (e) => {  // la bande est un peu penchée : sa vraie taille, posée au milieu du cadre qu'elle occupe
    const r = e.getBoundingClientRect(), l = e.offsetWidth, h = e.offsetHeight;
    return { x: r.left + (r.width - l) / 2, y: r.top + scrollY + (r.height - h) / 2, l, h, corps: parseFloat(getComputedStyle(e).fontSize) };
  };
  const mesurer = () => {
    const W = document.documentElement.clientWidth, petit = W <= 800, k = petit ? .82 : .86, marge = petit ? 14 : 26;
    A = place(depart); B = place(arrivee);
    large = depart.querySelector("em").offsetWidth;
    const l = (A.l - large) * k, h = A.h * k;  // dans le coin, il est plus petit et ne dit plus que « Télécharger »
    C = { x: W - l - marge, y: innerHeight - h - marge - 6, l, h, corps: A.corps * k };
    fin = document.documentElement.scrollHeight - innerHeight;
    poser();
  };
  const poser = () => {
    const t = lisse(vol);
    // il rejoint sa dernière place au fil de la descente, et y est un peu avant le bas de la page
    const y = B.y - scrollY, posee = B.y - fin + Math.min(120, innerHeight * .12), vue = Math.max(innerHeight * 1.02, posee + 160);
    let u = lisse((vue - y) / (vue - posee));
    if (calme) u = Math.round(u);
    for (const q of ["x", "y", "l", "h", "corps"]) {
      const haut = q === "y" ? scrollY : 0, a = A[q] - haut + (C[q] - A[q] + haut) * t;
      bouton.style.setProperty("--" + q, a + (B[q] - haut - a) * u + "px");
    }
    plus.style.opacity = borner(1 - 2 * t);
    plus.style.width = large * borner(1 - 2 * t) + "px";
  };
  const avancer = (t) => {
    const but = scrollY > 8 ? 1 : 0, d = avant ? Math.min(50, t - avant) : 0;
    vol = calme ? but : but ? borner(vol + d / 700) : borner(vol - d / 500);
    poser();
    avant = t;
    image = vol === but ? 0 : requestAnimationFrame(avancer);
  };
  const bouger = () => { if (!image) { avant = 0; image = requestAnimationFrame(avancer); } };

  mesurer();
  bouton.classList.add("mene");
  addEventListener("scroll", bouger, { passive: true });
  addEventListener("resize", mesurer);
  new ResizeObserver(mesurer).observe(document.body);  // la page change de hauteur : images, formulaire
  document.fonts.ready.then(mesurer);
}

// --- La première ouverture : le téléchargement part, et l'aide s'ouvre
const aide = $("#ouvrir");
{
  const surMac = /Mac/.test(navigator.platform) && navigator.maxTouchPoints < 2;  // un iPad se dit Mac, mais se touche
  if (!surMac) {
    $("#o-intro").textContent = MOTS.ailleurs;
    $("#o-lien").textContent = MOTS.quandMeme;
  }
  $("#dl").addEventListener("click", (e) => { if (!surMac) e.preventDefault(); aide.showModal(); });
  $("#aide").onclick = () => aide.showModal();
  $("#fermer").onclick = () => aide.close();
  aide.onclick = (e) => { if (e.target === aide) aide.close(); };  // un clic à côté de la feuille
}

// --- Les drapeaux : on retrouve l'autre langue au même endroit de la page
for (const a of $$(".langues a")) a.addEventListener("click", () => {
  const s = $$("main > section").findLast((q) => q.getBoundingClientRect().top < innerHeight * .5);
  a.hash = s && scrollY > 8 ? s.id : "";
});

// --- Le Phare : allumé quand on arrive, il s'éteint sous les yeux
if (!calme) {
  const histoire = $("#histoire");
  histoire.classList.add("veille");
  // quand son milieu passe celui de l'écran, quelle que soit la taille de l'un et de l'autre
  guetter($(".recit"), (oui, o) => { if (!oui) return; o.disconnect(); setTimeout(() => histoire.classList.replace("veille", "nuit"), 700); }, { rootMargin: "-35% 0px -35%" });
}

// --- La barre : où l'on est
{
  const liens = $$(".barre nav a");
  for (const s of $$("main > section")) guetter(s, (oui) => {
    if (oui) for (const a of liens) a.ariaCurrent = a.hash === "#" + s.id ? "true" : null;
  }, { rootMargin: "-45% 0px -50%" });
}

// --- La musique du jeu, seulement si on la demande
{
  const bouton = $("#musique"), musique = creer("audio", { loop: true, preload: "none", volume: .5, src: "sons/musique.m4a" });
  bouton.onclick = () => { if (musique.paused) musique.play().catch(() => { bouton.ariaPressed = false; }); else musique.pause(); };
  musique.onplay = () => { bouton.ariaPressed = true; };
  musique.onpause = () => { bouton.ariaPressed = false; };
}

// --- Les îles : un repère, une carte postale
{
  const carte = $("#carte"), postale = $("#postale"), vue = $("#c-vue"), affranchi = $("#c-timbre");
  let ici = 0, page = 0;

  const ecrire = () => {
    const { nom, titre, texte } = LIEUX[ici];
    vue.src = `images/lieu-${nom}.webp`;
    affranchi.src = `images/t-${nom}.webp`;
    $("#c-titre").textContent = titre;
    $("#c-texte").textContent = texte;
    $("#c-compte").textContent = `${ici + 1} ${MOTS.sur} ${LIEUX.length}`;
  };
  const aller = (n, sens = Math.sign(n - ici)) => {
    n = (n + LIEUX.length) % LIEUX.length;
    if (n === ici) return;
    ici = n;
    choisir(reperes, n);
    creer("img", { src: `images/lieu-${LIEUX[n].nom}.webp` });  // elle se charge pendant que la carte tourne
    clearTimeout(page);
    postale.style.setProperty("--sens", sens);
    rejouer(postale, "tourne-page");
    page = setTimeout(ecrire, calme ? 0 : 250);  // de profil, on ne voit pas l'échange
  };
  const reperes = LIEUX.map(({ titre, x, y }, n) => {
    const b = creer("button", { type: "button", className: n ? "" : "chez", onclick: () => aller(n) }, creer("span", {}, titre));
    b.style.left = x + "%"; b.style.top = y + "%";
    return b;
  });
  carte.append(...reperes);
  choisir(reperes, 0);
  ecrire();
  $("#c-avant").onclick = () => aller(ici - 1, -1);
  $("#c-apres").onclick = () => aller(ici + 1, 1);
}

// --- Le clavier : une touche, un geste, un extrait
{
  const portable = $(".portable"), clavier = $("#clavier"), feuille = $("#geste"), video = $("#g-video");
  let geste = "", vu = false, essaye = false;

  const deja = new Set();
  clavier.append(...RANGS.map((rang) => creer("div", { className: "rang" }, ...rang.split(" ").map((t) => {
    const [nom, k] = t.split(">");
    if (!k) return creer("i", { ariaHidden: "true" }, nom);
    const b = creer("button", { type: "button", className: "touche" }, nom);
    b.dataset.k = k;
    if (deja.has(k)) b.dataset.double = "";  // sur téléphone, une touche par geste suffit
    deja.add(k);
    return b;
  }))));
  const touches = $$(".portable .touche");

  const faire = (k) => {
    const { touche, titre, texte, extrait } = GESTES[k];
    if (k === geste) { video.currentTime = 0; return; }
    geste = k;
    for (const b of touches) b.ariaPressed = b.dataset.k === k;
    $("#g-touche").textContent = touche;
    $("#g-titre").textContent = titre;
    $("#g-texte").textContent = texte;
    video.poster = `images/${extrait}.webp`;
    video.src = `videos/${extrait}.mp4`;
    if (vu && !calme) lancer(video);
  };
  const jouer = (k) => { faire(k); for (const e of feuille.children) rejouer(e, "vient"); };

  faire("espace");
  video.controls = calme;
  portable.addEventListener("click", (e) => { const b = e.target.closest(".touche"); if (b) jouer(b.dataset.k); });
  guetter(video, (oui) => { vu = oui; if (oui && !calme) lancer(video); else video.pause(); });

  // le vrai clavier marche aussi, tant que l'ordinateur dessiné est à l'écran
  let devant = false;
  guetter(portable, (oui) => { devant = oui; if (!oui) essaye = false; }, { threshold: .7 });
  addEventListener("keydown", (e) => {
    if (!devant || aide.open || e.metaKey || e.ctrlKey || e.altKey || e.repeat || e.target.matches("input, textarea")) return;
    const frappe = e.key.toLowerCase(), k = Object.keys(GESTES).find((q) => GESTES[q].vraies.includes(frappe));
    if (!k) return;
    if (k === "espace") {  // Espace fait défiler la page : on ne le prend qu'après un premier essai, et jamais à un bouton
      if (!essaye || document.activeElement !== document.body) return;
      e.preventDefault();
    }
    essaye = true;
    appuyer(touches.find((b) => b.textContent.toLowerCase() === frappe) ?? touches.find((b) => b.dataset.k === k));
    jouer(k);
  });
}

// --- Ce qui ne tourne que sous les yeux : le rouleau de timbres, la fête de la fin
guetter($(".rouleau"), (oui) => $(".rouleau").classList.toggle("vu", oui));
if (!calme) guetter($("#fete"), (oui) => { if (oui) lancer($("#fete")); else $("#fete").pause(); }, { rootMargin: "60px" });

// --- L'avis des joueurs, reçu par _worker.js
{
  const lettre = $("#lettre"), champs = lettre.elements, erreur = $("#l-erreur"), etat = $("#l-etat"), poster = $("#l-poster"), mots = poster.firstElementChild;
  const ECRITS = ["mot", "nom", "ou", "mac"], envoyer = mots.textContent;
  let note = 0, enRoute = false;

  const coeurs = NOTES.map((n, i) => creer("button", {
    type: "button", ariaLabel: n, onclick: () => { note = note === i + 1 ? 0 : i + 1; battre(); garder(); },
  }, creer("img", { alt: "", width: 96, height: 96 })));
  $("#coeurs").append(...coeurs);
  const battre = () => { choisir(coeurs, note - 1); coeurs.forEach((b, i) => { b.firstChild.src = `images/coeur${i < note ? "" : "_vide"}.webp`; }); };
  const trier = () => {  // seules les questions de cet objet se montrent
    for (const c of $$("[data-pour]")) c.hidden = c.dataset.pour !== champs.objet.value;
    $("#l-question").textContent = OBJETS[champs.objet.value].question;
    erreur.textContent = "";
    champs.mot.ariaInvalid = null;
  };

  // le brouillon reste dans ce navigateur : on ne perd pas sa lettre en fermant la page
  const garder = () => { try { localStorage.setItem("lettre", JSON.stringify({ objet: champs.objet.value, note, ...Object.fromEntries(ECRITS.map((k) => [k, champs[k].value])) })); } catch {} };
  try {
    const b = JSON.parse(localStorage.getItem("lettre")) ?? {};
    if (b.objet in OBJETS) champs.objet.value = b.objet;
    for (const k of ECRITS) champs[k].value = b[k] ?? "";
    note = b.note || 0;
  } catch {}
  battre();
  trier();
  lettre.addEventListener("input", () => { trier(); garder(); });

  lettre.addEventListener("submit", async (e) => {
    e.preventDefault();
    if (enRoute) return;
    const objet = champs.objet.value;
    if (!champs.mot.value.trim()) { erreur.textContent = OBJETS[objet].oubli; champs.mot.ariaInvalid = "true"; champs.mot.focus(); return; }
    const avis = { objet, mot: champs.mot.value, nom: champs.nom.value, site: champs.site.value };
    if (objet === "avis") avis.note = note;
    if (objet === "bug") Object.assign(avis, { ou: champs.ou.value, mac: champs.mac.value });

    enRoute = true; poster.ariaDisabled = "true"; mots.textContent = MOTS.part; etat.textContent = "";
    try {
      const r = await fetch("avis", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(avis), signal: AbortSignal.timeout(15000) });
      if (!r.ok) throw new Error(r.status);
      if (!calme) { lettre.classList.add("partie"); await new Promise((f) => setTimeout(f, 640)); }
      try { localStorage.removeItem("lettre"); } catch {}
      lettre.reset(); note = 0; battre(); trier();
      lettre.classList.remove("partie");
      etat.textContent = MOTS.recu;
    } catch {
      etat.textContent = MOTS.rate;
    }
    enRoute = false; poster.ariaDisabled = "false"; mots.textContent = envoyer;
  });
}
