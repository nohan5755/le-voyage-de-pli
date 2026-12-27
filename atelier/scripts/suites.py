"""suites.py fichier… : montre ce qu'une boucle, un « si » ou une fonction anonyme écrits au milieu d'une ligne avalent jusqu'au bout de la ligne"""

import re, sys

for f in sys.argv[1:]:
    for n, l in enumerate(open(f), 1):
        d = 0
        q = None
        i = 0
        s = l.rstrip("\n")
        deb = len(s) - len(s.lstrip("\t"))
        st = deb
        parts = []
        while i < len(s):
            c = s[i]
            if q:
                q = None if c == q and s[i - 1] != "\\" else q
            elif c in "\"'":
                q = c
            elif c == "#":
                break
            elif c in "([{":
                d += 1
            elif c in ")]}":
                d -= 1
            elif c == ";" and d == 0:
                parts.append((st, s[st:i]))
                st = i + 1
            i += 1
        parts.append((st, s[st:i]))
        for k, (a, p) in enumerate(parts[:-1]):
            t = p.strip()
            if re.match(r"(for|if|while) .*:\s*\S", t) or re.search(r"= func\([^)]*\)[^:]*: ", t):
                print(f"{f}:{n}: {t[:70]} … AVALE → {' ; '.join(x[1].strip()[:45] for x in parts[k+1:])[:230]}")
                break
