// site_local.mjs : le site chez soi, comme il sera en ligne, avec sa vraie boîte à avis. Puis ouvrir http://127.0.0.1:8123
// node atelier/site_local.mjs [port] ; JEU=<adresse du jeu> CLE=<mot de passe de /courrier, 16 signes au moins> BASE=<fichier, sinon en mémoire>
import http from "node:http";
import fs from "node:fs";
import path from "node:path";
import { DatabaseSync } from "node:sqlite";

const D = path.join(import.meta.dirname, "../site");
const { default: guichet } = await import("data:text/javascript;base64," + fs.readFileSync(path.join(D, "_worker.js")).toString("base64"));
const base = new DatabaseSync(process.env.BASE || ":memory:");
// le peu de D1 dont le guichet se sert
const requete = (sql, v = []) => ({ bind: (...w) => requete(sql, w), run: async () => base.prepare(sql).run(...v), first: async () => base.prepare(sql).get(...v) ?? null, all: async () => ({ results: base.prepare(sql).all(...v) }) });
const TYPES = { html: "text/html; charset=utf-8", css: "text/css", js: "text/javascript", webp: "image/webp", svg: "image/svg+xml", png: "image/png", jpg: "image/jpeg", mp4: "video/mp4", m4a: "audio/mp4", ttf: "font/ttf", txt: "text/plain; charset=utf-8" };
const ASSETS = {
  async fetch(q) {
    const p = decodeURIComponent(new URL(q.url).pathname);
    let f = path.join(D, p.endsWith("/") ? p + "index.html" : p);
    if (!path.extname(f) && fs.existsSync(f + ".html")) f += ".html";  // comme Cloudflare : /en montre en.html
    if (!f.startsWith(D + path.sep) || path.basename(f).startsWith("_") || !fs.existsSync(f) || !fs.statSync(f).isFile()) return new Response("Introuvable", { status: 404 });
    const T = fs.statSync(f).size, h = { "Content-Type": TYPES[path.extname(f).slice(1)] || "application/octet-stream", "Accept-Ranges": "bytes", "Cache-Control": "no-cache" };
    const m = /^bytes=(\d+)-(\d*)$/.exec(q.headers.get("Range") || "");
    if (!m) return new Response(fs.readFileSync(f), { headers: h });
    const a = +m[1], b = Math.min(m[2] ? +m[2] : T - 1, T - 1);
    return new Response(fs.readFileSync(f).subarray(a, b + 1), { status: 206, headers: { ...h, "Content-Range": `bytes ${a}-${b}/${T}` } });
  },
};
const env = { ASSETS, JEU: process.env.JEU, CLE: process.env.CLE, BOITE: { prepare: (s) => requete(s) } };
const port = +(process.argv[2] || 8123);
http.createServer(async (q, r) => {
  const M = [];
  for await (const m of q) M.push(m);
  const x = await guichet.fetch(new Request(`http://${q.headers.host}${q.url}`, { method: q.method, headers: q.headers, body: M.length ? Buffer.concat(M) : undefined }), env, { waitUntil() {} });
  r.writeHead(x.status, Object.fromEntries(x.headers));
  r.end(Buffer.from(await x.arrayBuffer()));
}).listen(port, "127.0.0.1", () => console.log(`http://127.0.0.1:${port}`));
