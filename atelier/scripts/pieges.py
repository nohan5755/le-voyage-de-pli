"""Repère les conditions sur une ligne dont le « sinon » de la ligne suivante serait avalé par une condition interne"""

import re, sys, glob

n = 0
for p in sorted(glob.glob(sys.argv[1] + "/*.gd")):
    L = open(p).read().split("\n")
    for i, l in enumerate(L[:-1]):
        t = l.strip()
        ind = len(l) - len(l.lstrip("\t"))
        if not re.match(r"(if|elif|else|for|while)\b", t):
            continue
        corps = re.split(r":\s", t, maxsplit=1)
        if len(corps) < 2 or not re.search(r"(^|;\s*)(if|for|while)\b[^;]*:\s", corps[1]):
            continue
        s = L[i + 1]
        si = len(s) - len(s.lstrip("\t"))
        if si == ind and re.match(r"(else|elif)\b", s.strip()):
            n += 1
            print(f'{p.split("/")[-1]}:{i+1}: {t[:110]}')
print(n, "piège(s)")
sys.exit(n > 0)
