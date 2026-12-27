// Le petit guichet du site, chez Cloudflare Pages. Il donne le jeu, reçoit les avis, compte les passages, et montre le tout à qui a la clé.
// Rien n'est écrit ici : trois réglages se remplissent dans le tableau de bord (MISE-EN-LIGNE.md).
//   JEU    l'adresse du fichier du jeu
//   CLE    le mot de passe pour lire les avis, sur /courrier : 16 signes au moins, sinon la page reste fermée
//   BOITE  la base D1 où avis et compteur sont rangés

const TABLE = "CREATE TABLE IF NOT EXISTS lettres (id INTEGER PRIMARY KEY, quand TEXT NOT NULL, objet TEXT NOT NULL, note INTEGER, mot TEXT NOT NULL, nom TEXT, ou TEXT, mac TEXT)";
const COMPTEUR = "CREATE TABLE IF NOT EXISTS compteur (jour TEXT NOT NULL, quoi TEXT NOT NULL, n INTEGER NOT NULL, PRIMARY KEY (jour, quoi))";
const OBJETS = { avis: "Avis", idee: "Idée", bug: "Bug" };
const PAR_HEURE = 120; // au-delà, c'est une machine qui écrit
const CLE_MINI = 16;   // un mot de passe plus court se devine

// Ce que le navigateur a le droit de faire : charger ce qui vient d'ici, et rien d'autre.
// Un script, une image ou une police pris ailleurs seront refusés tant que cette liste ne change pas.
const PROTECTIONS = {
  "Content-Security-Policy": "default-src 'none'; script-src 'self'; style-src 'self'; img-src 'self' data:; font-src 'self'; media-src 'self'; connect-src 'self'; form-action 'self'; base-uri 'none'; frame-ancestors 'none'",
  "Strict-Transport-Security": "max-age=31536000",
  "X-Content-Type-Options": "nosniff",
  "X-Frame-Options": "DENY",
  "Referrer-Policy": "same-origin",
  "Cross-Origin-Opener-Policy": "same-origin",
  "Permissions-Policy": "camera=(), microphone=(), geolocation=(), payment=(), usb=()",
};
/** Ajoute les protections à une réponse, sans remplacer celles qu'elle a déjà */
const proteger = (r) => {
  const p = new Response(r.body, r);
  for (const [k, v] of Object.entries(PROTECTIONS)) if (!p.headers.has(k)) p.headers.set(k, v);
  return p;
};

// Un visiteur qui insiste trop attend. Son adresse ne sert qu'à compter : elle reste en mémoire, jamais écrite.
// Chaque machine de Cloudflare compte de son côté : c'est un frein, pas un mur.
const passages = new Map();
const visiteur = (q, quoi) => quoi + (q.headers.get("CF-Connecting-IP") || "");
const recents = (k, minutes) => (passages.get(k) || []).filter((t) => t > Date.now() - minutes * 60e3);
const noter = (k, minutes) => { if (passages.size > 5000) passages.clear(); passages.set(k, [...recents(k, minutes), Date.now()]); };
const json = (s, o) => new Response(JSON.stringify(o), { status: s, headers: { "Content-Type": "application/json", "Cache-Control": "no-store" } });

// Le compteur : un nombre par jour, rien d'autre. Ni cookie, ni adresse, ni navigateur : on ne sait pas qui est venu.
const jour = (t) => new Date(t).toLocaleDateString("sv-SE", { timeZone: "Europe/Paris" });

/** Vrai si une personne ouvre cette page : les robots et les aperçus de liens n'envoient pas ces en-têtes */
const ouverture = (q) => q.method === "GET" && q.headers.get("Sec-Fetch-Mode") === "navigate" && q.headers.get("Sec-Fetch-Dest") === "document" && !q.headers.has("Sec-Purpose") && !/bot|crawl|spider|headless/i.test(q.headers.get("User-Agent") || "");

/** Ajoute un passage. Le même visiteur ne compte qu'une fois par demi-heure ; une panne ici ne gêne jamais la page. */
async function compter(q, env, quoi) {
  if (!env.BOITE || !ouverture(q)) return;
  const moi = visiteur(q, quoi + " ");
  if (recents(moi, 30).length) return;
  noter(moi, 30);
  try {
    await env.BOITE.prepare(COMPTEUR).run();
    await env.BOITE.prepare("INSERT INTO compteur (jour, quoi, n) VALUES (?, ?, 1) ON CONFLICT (jour, quoi) DO UPDATE SET n = n + 1").bind(jour(Date.now()), quoi).run();
  } catch (e) { console.error(e); }
}

/** Le tableau des passages, en haut de /courrier : le total, puis les quatorze derniers jours */
async function passagesParJour(env) {
  await env.BOITE.prepare(COMPTEUR).run();
  const { results: T } = await env.BOITE.prepare("SELECT quoi, SUM(n) AS n FROM compteur GROUP BY quoi").all();
  const { results: L } = await env.BOITE.prepare("SELECT jour, quoi, n FROM compteur WHERE jour > ?").bind(jour(Date.now() - 14 * 864e5)).all();
  const n = (R, quoi, j) => R.find((l) => l.quoi === quoi && (!j || l.jour === j))?.n ?? 0;
  const rang = (nom, R, j) => `<tr><th>${nom}</th><td>${n(R, "visite", j)}</td><td>${n(R, "jeu", j)}</td></tr>`;
  const jours = [...new Set(L.map((l) => l.jour))].sort().reverse();
  return `<table><tr><th></th><th>Visites</th><th>Téléchargements</th></tr>${rang("Depuis le début", T)}${jours.map((j) => rang(j.split("-").reverse().join("/"), L, j)).join("")}</table>`;
}

async function recevoir(q, env) {
  if (q.method !== "POST") return json(405, { erreur: "methode" });
  if (!env.BOITE) return json(503, { erreur: "boite" });
  const o = q.headers.get("Origin");
  if (o !== new URL(q.url).origin) return json(403, { erreur: "origine" }); // un navigateur la donne toujours
  if (!(q.headers.get("Content-Type") || "").startsWith("application/json")) return json(415, { erreur: "format" });
  if (+q.headers.get("Content-Length") > 12000) return json(413, { erreur: "taille" });
  const moi = visiteur(q, "avis ");
  if (recents(moi, 10).length >= 8) return json(429, { erreur: "trop" });
  const brut = await q.text();
  if (brut.length > 12000) return json(413, { erreur: "taille" });
  let l;
  try { l = JSON.parse(brut); } catch { return json(400, { erreur: "format" }); }
  if (!l || typeof l !== "object") return json(400, { erreur: "format" });
  if (l.site) return json(200, { ok: true }); // le champ caché : seul un robot le remplit
  const texte = (x, n) => (typeof x === "string" ? x.trim().slice(0, n) : "");
  const mot = texte(l.mot, 2000);
  if (!mot || !Object.hasOwn(OBJETS, l.objet)) return json(400, { erreur: "vide" });
  const note = Number.isInteger(l.note) && l.note >= 1 && l.note <= 5 ? l.note : null;
  noter(moi, 10);
  await env.BOITE.prepare(TABLE).run();
  const depuis = new Date(Date.now() - 3600e3).toISOString();
  const n = await env.BOITE.prepare("SELECT COUNT(*) AS n FROM lettres WHERE quand > ?").bind(depuis).first();
  if (n.n >= PAR_HEURE) return json(429, { erreur: "trop" });
  await env.BOITE.prepare("INSERT INTO lettres (quand, objet, note, mot, nom, ou, mac) VALUES (?, ?, ?, ?, ?, ?, ?)")
    .bind(new Date().toISOString(), l.objet, note, mot, texte(l.nom, 40), texte(l.ou, 120), texte(l.mac, 80)).run();
  return json(200, { ok: true });
}

async function empreinte(s) {
  return new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(s)));
}

async function permis(q, env) {
  // le nom est libre, seul le mot de passe compte ; on compare des empreintes, toujours en entier
  if (!env.CLE || env.CLE.length < CLE_MINI) return false;
  const h = q.headers.get("Authorization") || "";
  if (!h.startsWith("Basic ")) return false;
  let s;
  try { s = new TextDecoder().decode(Uint8Array.from(atob(h.slice(6)), (c) => c.charCodeAt(0))); } catch { return false; }
  const [a, b] = await Promise.all([empreinte(s.slice(s.indexOf(":") + 1)), empreinte(env.CLE)]);
  return a.reduce((d, x, i) => d | (x ^ b[i]), 0) === 0;
}

const net = (s) => String(s ?? "").replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);

async function courrier(q, env) {
  const moi = visiteur(q, "cle "), clair = { "Content-Type": "text/plain; charset=utf-8", "Cache-Control": "no-store" };
  if (recents(moi, 15).length >= 10) return new Response("Trop d'essais. Reviens dans un quart d'heure.", { status: 429, headers: clair });
  if (env.CLE && env.CLE.length < CLE_MINI) return new Response(`Le mot de passe CLE est trop court : ${CLE_MINI} signes au moins.`, { status: 503, headers: clair });
  if (!(await permis(q, env))) {
    if (q.headers.has("Authorization")) noter(moi, 15); // la première visite, sans mot de passe, ne compte pas
    return new Response("Réservé au facteur.", { status: 401, headers: { "WWW-Authenticate": 'Basic realm="Le courrier de Pli", charset="UTF-8"', ...clair } });
  }
  if (!env.BOITE) return new Response("La base BOITE n'est pas reliée.", { status: 503, headers: clair });
  await env.BOITE.prepare(TABLE).run();
  const f = new URL(q.url).searchParams.get("objet");
  const tri = Object.hasOwn(OBJETS, f ?? "") ? f : null;
  const { results: L } = await (tri ? env.BOITE.prepare("SELECT * FROM lettres WHERE objet = ? ORDER BY id DESC LIMIT 500").bind(tri) : env.BOITE.prepare("SELECT * FROM lettres ORDER BY id DESC LIMIT 500")).all();
  const chiffres = await passagesParJour(env);
  const date = (d) => new Date(d).toLocaleString("fr-FR", { timeZone: "Europe/Paris", dateStyle: "medium", timeStyle: "short" });
  const page = `<!doctype html><html lang="fr"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><meta name="robots" content="noindex"><title>Le courrier de Pli</title>
<style>body{font:18px/1.5 system-ui;margin:0 auto;max-width:760px;padding:32px 20px;background:#ffc53d;color:#3a2433}article{background:#fff6e2;border:4px solid;padding:16px 20px;margin:18px 0}p{white-space:pre-wrap;margin:.5em 0;overflow-wrap:anywhere}table{border-collapse:collapse;margin:0 0 24px}th,td{text-align:left;padding:4px 24px 4px 0;font-variant-numeric:tabular-nums}tr:nth-child(2){font-weight:700}th{font-weight:inherit}small{color:#6f5a50}a{color:inherit;margin-right:16px}a[aria-current]{font-weight:700}</style>
<h1>Le courrier de Pli</h1>${chiffres}<nav>${[[null, "Tout"], ...Object.entries(OBJETS)].map(([k, n]) => `<a href="/courrier${k ? "?objet=" + k : ""}"${k === tri ? ' aria-current="page"' : ""}>${n}</a>`).join("")}</nav>
${L.map((l) => `<article><b>${OBJETS[l.objet]}${l.note ? ` : ${l.note} sur 5` : ""}</b><p>${net(l.mot)}</p><small>${net([l.nom, date(l.quand), l.ou && "Où : " + l.ou, l.mac && "Mac : " + l.mac].filter(Boolean).join(", "))}</small></article>`).join("") || "<p>Rien pour l'instant.</p>"}</html>`;
  return new Response(page, { headers: { "Content-Type": "text/html; charset=utf-8", "Cache-Control": "no-store", "X-Robots-Tag": "noindex", "Content-Security-Policy": "default-src 'none'; style-src 'unsafe-inline'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'", "Referrer-Policy": "no-referrer" } });
}

// Une page par langue ; /fr et / montrent la même. L'adresse nue choisit d'après le navigateur, l'anglais si on ne parle pas sa langue.
const PAGES = ["/", "/fr", "/en", "/es", "/de"];
const langue = (q) => {
  const voulues = (q.headers.get("Accept-Language") || "fr").split(",").map((x) => { const [l, p] = x.trim().split(";q="); return [l.slice(0, 2).toLowerCase(), +(p ?? 1)]; }).sort((a, b) => b[1] - a[1]);
  return voulues.find(([l]) => PAGES.includes("/" + l))?.[0] ?? "en";
};

/** Safari ne lit une vidéo ou une musique que par morceaux, et Cloudflare Pages l'envoie toujours entière : on découpe ici */
async function morceau(q, env) {
  const m = /^bytes=(\d*)-(\d*)$/.exec(q.headers.get("Range") || "");
  const r = await env.ASSETS.fetch(new Request(q.url));
  const h = new Headers(r.headers);
  h.set("Accept-Ranges", "bytes");
  if (r.status !== 200 || !m || (!m[1] && !m[2])) return new Response(r.body, { status: r.status, headers: h });
  const tout = await r.arrayBuffer(), T = tout.byteLength;
  const a = m[1] ? +m[1] : Math.max(0, T - m[2]), b = m[1] && m[2] ? Math.min(+m[2], T - 1) : T - 1;
  if (a > b) return new Response(null, { status: 416, headers: { "Content-Range": `bytes */${T}` } });
  h.set("Content-Range", `bytes ${a}-${b}/${T}`);
  h.set("Content-Length", b - a + 1);
  h.delete("ETag");
  return new Response(tout.slice(a, b + 1), { status: 206, headers: h });
}

async function repondre(q, env, ctx) {
  const u = new URL(q.url);
  try {
    if (u.pathname === "/avis") return await recevoir(q, env);
    if (q.method !== "GET" && q.method !== "HEAD") return new Response(null, { status: 405, headers: { Allow: "GET, HEAD" } });
    if (u.pathname === "/courrier") return await courrier(q, env);
  } catch (e) {
    console.error(e);
    return json(500, { erreur: "guichet" });
  }
  if (u.pathname === "/telecharger") {
    if (env.JEU?.startsWith("https://")) {
      ctx.waitUntil(compter(q, env, "jeu"));
      return Response.redirect(env.JEU, 302);
    }
    return new Response("Le jeu n'est pas encore rangé ici. Reviens vite !", { status: 503, headers: { "Content-Type": "text/plain; charset=utf-8", "Cache-Control": "no-store" } });
  }
  if (q.method === "GET" && /^\/(videos|sons)\//.test(u.pathname)) return morceau(q, env);
  if (!PAGES.includes(u.pathname)) return env.ASSETS.fetch(q);
  if (u.pathname === "/") {
    const l = langue(q);
    if (l !== "fr") return new Response(null, { status: 302, headers: { Location: `/${l}${u.search}`, Vary: "Accept-Language", "Cache-Control": "no-store" } });
  }
  ctx.waitUntil(compter(q, env, "visite"));
  const r = await env.ASSETS.fetch(u.pathname === "/fr" ? new Request(new URL("/", u), q) : q);
  if (typeof HTMLRewriter === "undefined") return r;
  // l'image des liens partagés et les adresses des autres langues doivent être complètes
  const entiere = (a) => ({ element(e) { e.setAttribute(a, new URL(e.getAttribute(a), u.origin).href); } });
  return new HTMLRewriter().on('meta[property="og:image"]', entiere("content")).on('link[rel="alternate"]', entiere("href")).transform(r);
}

export default {
  async fetch(q, env, ctx) {
    return proteger(await repondre(q, env, ctx));
  },
};
