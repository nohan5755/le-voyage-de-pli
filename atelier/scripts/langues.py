"""Fabrique jeu/langues/<code>.json à partir de textes/langues, et vérifie que rien ne manque.
langues.py [dossier jeu]
dialogues_<code>.txt : les scènes de dialogues.txt, une ligne par réplique, dans le même ordre ; *important* ~tremblé~ _chuchoté_
textes.txt : tout le reste, une ligne par texte, « français ¦ English ¦ Español ¦ Deutsch »"""

import json, re, os, sys, glob

ICI = os.path.dirname(os.path.abspath(__file__))
T = ICI + "/../textes/langues/"
JEU = sys.argv[1] if len(sys.argv) > 1 else ICI + "/../../jeu"
CODES = ("en", "es", "de")
TROU = re.compile(r"%s|%d|%\.1f")
soucis = []


def lire(t):
    """texte balisé → [texte nu, style de chaque lettre], comme voix.py ; un mot important peut être chuchoté ou tremblé autour"""
    nu = st = ""
    en = {"*": False, "~": False, "_": False}
    for c in t:
        if c in en:
            en[c] = not en[c]
            continue
        nu += c
        st += "1" if en["*"] else "2" if en["~"] else "3" if en["_"] else "0"
    if any(en.values()):
        soucis.append("balise ouverte : " + t)
    return [nu, st]


def repliques(D):
    R = []
    for k, S in D.items():
        L = []
        for l in S:
            if "options" in l:
                for o in l["options"]:
                    L += [o["ligne"]] + o["suite"]
            else:
                L.append(l)
        R.append((k, L))
    return R


def motif(fr):
    """« %d sur %s » → l'expression qui retrouve la phrase remplie"""
    r, a = "^", 0
    for m in TROU.finditer(fr):
        r += re.escape(fr[a : m.start()]) + {"%s": "(.+?)", "%d": r"(\d+)", "%.1f": r"(\d+\.\d)"}[m[0]]
        a = m.end()
    return r + re.escape(fr[a:]) + "$"


def places(t):
    n = iter(range(1, 9))
    return TROU.sub(lambda m: "{%d}" % next(n), t)


LIGNES = []
for l in open(T + "textes.txt", encoding="utf8"):
    l = l.rstrip("\n")
    if not l.strip() or l.startswith("//"):
        continue
    q = [x.replace("\\n", "\n") for x in l.split(" ¦ ")]
    if len(q) != 4:
        soucis.append("%d colonnes : %s" % (len(q), l[:80]))
        continue
    LIGNES.append(q)
vus = [q[0] for q in LIGNES]
soucis += ["en double : " + x for x in {x for x in vus if vus.count(x) > 1}]
D = repliques(json.load(open(JEU + "/voix/dialogues.json", encoding="utf8")))
# les lettres que la police sait dessiner
SIGNES = set("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .…,:;!?'\"-–—+=×/()«»°%áéíóúñüàèêëâäîïôöùûçœæÁÉÍÓÚÑÜÀÈÊËÂÄÎÏÔÖÙÛÇŒÆßẞ¿¡„“”’{}\n")

for i, c in enumerate(CODES, 1):
    R, k = {}, None
    B = {}
    for l in open(T + "dialogues_%s.txt" % c, encoding="utf8"):
        l = l.rstrip("\n")
        if l.startswith("# "):
            k = l[2:]
            B[k] = []
        elif l.strip() and not l.startswith("//"):
            B[k].append(l)
    for k, L in D:
        if len(B.get(k, [])) != len(L):
            soucis.append("%s, %s : %d répliques au lieu de %d" % (c, k, len(B.get(k, [])), len(L)))
            continue
        for l, t in zip(L, B[k]):
            q = lire(t)
            R[l["id"]] = q
            if ("1" in l["style"]) != ("1" in q[1]) or ("2" in l["style"]) != ("2" in q[1]) or ("3" in l["style"]) != ("3" in q[1]):
                soucis.append("%s, style différent : %s | %s" % (c, l["texte"], t))
            if len(q[0]) > len(l["texte"]) * 1.45 + 8:
                soucis.append("%s, bien plus long : %s | %s" % (c, l["texte"], t))
    soucis += ["%s, scène inconnue : %s" % (c, k) for k in B if k not in dict(D)]
    textes = {q[0]: q[i] for q in LIGNES if not TROU.search(q[0])}
    # les plus précis d'abord : celui qui a le plus de lettres fixes
    M = sorted((q for q in LIGNES if TROU.search(q[0])), key=lambda q: -len(TROU.sub("", q[0])))
    modeles = [[motif(q[0]), places(q[i])] for q in M]
    for q in LIGNES:
        if "{" not in q[i] and len(TROU.findall(q[0])) != len(TROU.findall(q[i])):
            soucis.append("%s, trous différents : %s" % (c, q[0]))
    for x in list(textes.values()) + [m[1] for m in modeles] + [q[0] for q in R.values()]:
        if set(x) - SIGNES:
            soucis.append("%s, signe absent de la police : %s (%s)" % (c, x, "".join(set(x) - SIGNES)))
    # une traduction qui est aussi un texte français serait traduite deux fois
    soucis += ["%s, traduit deux fois : %s → %s → %s" % (c, a, b, textes[b]) for a, b in textes.items() if b in textes and textes[b] != b]
    os.makedirs(JEU + "/langues", exist_ok=True)
    json.dump({"textes": textes, "modeles": modeles, "repliques": R}, open(JEU + "/langues/%s.json" % c, "w", encoding="utf8"), ensure_ascii=False, separators=(",", ":"))
    print(c, len(R), "répliques,", len(textes), "textes,", len(modeles), "phrases à trous")

# les textes du code qui n'ont pas de traduction
connus = set(vus)
morceaux = " ".join(vus)
for f in sorted(glob.glob(JEU + "/scripts/*.gd")):
    if os.path.basename(f) in ("essai.gd", "film.gd", "galerie.gd", "vues.gd", "icones.gd", "langue.gd"):
        continue
    for n, l in enumerate(open(f, encoding="utf8"), 1):
        l = re.sub(r"(^|\s)##? .*$", "", l)
        for x in re.findall(r'"((?:[^"\\]|\\.)*)"', l):
            x = x.replace("\\n", "\n")
            if not (re.search(r"[À-ÿœ]", x) or " " in x.strip() and re.search(r"[a-zà-ÿ]{2}", x)):
                continue
            for y in x.split("|"):
                y = y.strip()
                if len(y) > 2 and y not in connus and y.strip(" :,!") not in morceaux and not TROU.sub("%s", y) in TROU.sub("%s", morceaux):
                    soucis.append("pas traduit, %s:%d : %s" % (os.path.basename(f), n, y))
print("\n".join(soucis) if soucis else "rien ne manque")
