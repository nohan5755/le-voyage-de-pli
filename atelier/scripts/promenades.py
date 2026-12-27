"""Le réseau des promenades : tous les chemins des deux îles (traces.json) en un seul graphe, le long duquel marchent les habitants.
usage : promenades.py <dossier jeu>   ->   jeu/modeles/promenades.json"""

import json, os, sys
import numpy as np

ICI = os.path.dirname(os.path.abspath(__file__))
T = json.load(open(ICI + "/../blender/traces.json"))
N, L = [], set()


def noeud(p):
    N.append([round(float(p[0]), 2), round(float(p[1]), 2)])
    return len(N) - 1


def ligne(P, pas=2.4):
    P = np.array(P, float)
    l = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(P, axis=0).T))])
    n = max(2, int(round(l[-1] / pas)) + 1)
    s = np.linspace(0, l[-1], n)
    i = [noeud((np.interp(q, l, P[:, 0]), np.interp(q, l, P[:, 1]))) for q in s]
    L.update((a, b) for a, b in zip(i, i[1:]))
    return i


groupes = []
for ile, dz in (("edredon", 0), ("flanelle", 160)):
    for t in T[ile]:
        if "pts" in t:
            groupes.append(ligne([(x, dz - y) for x, y in t["pts"]]))
groupes.append(ligne([(0, 38.6), (0, 90)]))  # le pont entre les deux îles
groupes.append(ligne([(4.0 * np.sin(a), 132 + 4.0 * np.cos(a)) for a in np.linspace(0, 2 * np.pi, 17)], 1.6))  # le tour de la grande citrouille
# ce qui est dans un obstacle n'est pas un chemin : la citrouille de la place, la boîte aux lettres du Relais
OBSTACLES = [(0, 132, 3.1), (-5.3, -2.7, 0.7)]


def libre(a, b):
    A, B = np.array(N[a]), np.array(N[b])
    return all(min(np.hypot(*(A + (B - A) * t - (x, z))) for t in np.linspace(0, 1, 9)) > r for x, z, r in OBSTACLES)


# chaque bout de chemin rejoint le chemin le plus proche ; deux chemins qui se croisent se touchent
P = np.array(N)
de = np.concatenate([[k] * len(g) for k, g in enumerate(groupes)])
for k, g in enumerate(groupes):
    for i in (g[0], g[-1]):
        d = np.hypot(*(P - P[i]).T) + 1e3 * (de == k)
        for j in np.argsort(d)[:2]:
            if d[j] < 5.5:
                L.add((min(i, int(j)), max(i, int(j))))
for i in range(len(P)):
    d = np.hypot(*(P - P[i]).T) + 1e3 * (de == de[i])
    j = int(np.argmin(d))
    if d[j] < 1.6:
        L.add((min(i, j), max(i, j)))
L = {(a, b) for a, b in L if libre(a, b)}
# d'un seul tenant ?
vu, pile = {0}, [0]
V = {}
for a, b in L:
    V.setdefault(a, []).append(b)
    V.setdefault(b, []).append(a)
while pile:
    for j in V.get(pile.pop(), []):
        if j not in vu:
            vu.add(j)
            pile.append(j)
print("PROMENADES", len(N), "points,", len(L), "liens, reliés :", len(vu))
# les points isolés s'en vont
R = {a: i for i, a in enumerate(sorted(vu))}
N, L = [N[a] for a in sorted(vu)], {(R[a], R[b]) for a, b in L if a in R and b in R}
json.dump({"points": N, "liens": sorted([int(a), int(b)] for a, b in L)}, open(sys.argv[1] + "/modeles/promenades.json", "w"))
