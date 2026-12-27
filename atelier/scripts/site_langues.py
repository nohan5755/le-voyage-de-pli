"""Fabrique les pages du site dans les autres langues : en.html et contenu-en.js, es, de, à partir d'index.html et contenu.js.
site_langues.py : à relancer après tout changement d'un texte du site ; dit ce qui n'a pas trouvé sa place, et le français qui reste"""

import os, re

ICI = os.path.dirname(os.path.abspath(__file__))
S = ICI + "/../../site/"
L = []
for l in open(ICI + "/../textes/langues/site.txt", encoding="utf8"):
    l = l.rstrip("\n")
    if l.strip() and not l.startswith("//"):
        q = l.split(" ¦ ")
        assert len(q) == 4, l
        L.append(q)
L.sort(key=lambda q: -len(q[0]))  # les plus longs d'abord : un mot court ne coupe pas une phrase
utiles = set()
for i, c in enumerate(("en", "es", "de"), 1):
    for src, dst in (("index.html", c + ".html"), ("contenu.js", "contenu-%s.js" % c)):
        t = open(S + src, encoding="utf8").read()
        t = re.sub(r"<!--.*?-->\n?", "", t, flags=re.S) if src.endswith("html") else re.sub(r"(?m)^//.*\n", "", t)
        for k, q in enumerate(L):
            if q[0] in t:
                utiles.add(k)
                t = t.replace(q[0], "\x00%d\x00" % k)
        reste = re.sub(r"\x00\d+\x00", "", t)
        t = re.sub(r"\x00(\d+)\x00", lambda m: L[int(m[1])][i], t)
        if src.endswith("html"):
            t = t.replace(' hreflang="fr" aria-current="true"', ' hreflang="fr"').replace('hreflang="%s"><img' % c, 'hreflang="%s" aria-current="true"><img' % c)
            assert t.count('aria-current="true"><img') == 1
            t = t.replace("<!doctype html>", "<!doctype html>\n<!-- Page fabriquée par atelier/scripts/site_langues.py : ne pas la corriger à la main -->")
        else:
            t = "// Fichier fabriqué par atelier/scripts/site_langues.py : ne pas le corriger à la main\n" + t
        open(S + dst, "w", encoding="utf8").write(t)
        if c == "en":
            for m in re.findall(r">[^<>\x00]*[À-ÿœ][^<>]*<|\"[^\"\n]*[À-ÿœ][^\"\n]*\"", reste):
                print("reste en français,", src, ":", m.strip()[:120])
print("jamais trouvé :", [L[k][0][:60] for k in range(len(L)) if k not in utiles])
